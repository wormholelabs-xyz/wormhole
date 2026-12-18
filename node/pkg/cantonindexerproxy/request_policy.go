package cantonindexerproxy

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"mime"
	"net/http"
	"net/url"
	"strconv"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/common"
)

// Bounds of a client request.
const (
	maxRequestBodyBytes = 64 << 10
	maxRequestURIBytes  = 4096
	// Query parameters of POST /v2/updates, as the JSON Ledger API names them.
	queryParameterLimit             = "limit"
	queryParameterStreamIdleTimeout = "stream_idle_timeout_ms"
	contentTypeJSON                 = "application/json"
)

// requestRejection is a refused client request: the status and the fixed public cause.
type requestRejection struct {
	statusCode int
	code       string
	cause      string
}

func (rejection *requestRejection) Error() string {
	return fmt.Sprintf("%d %s: %s", rejection.statusCode, rejection.code, rejection.cause)
}

func badRequest(cause string) *requestRejection {
	return &requestRejection{statusCode: http.StatusBadRequest, code: errorCodeBadRequest, cause: cause}
}

func forbiddenParty() *requestRejection {
	return &requestRejection{statusCode: http.StatusForbidden, code: errorCodeForbidden, cause: "the request must read as the configured party only"}
}

// The client request bodies. Each field is a pointer or a raw value so that a missing field differs from a zero value.

type clientUpdatesRequest struct {
	BeginExclusive *int64              `json:"beginExclusive"`
	EndInclusive   *int64              `json:"endInclusive"`
	UpdateFormat   *clientUpdateFormat `json:"updateFormat"`
}

type clientUpdateByIDRequest struct {
	UpdateID     *string             `json:"updateId"`
	UpdateFormat *clientUpdateFormat `json:"updateFormat"`
}

type clientUpdateFormat struct {
	IncludeTransactions *clientTransactionFormat `json:"includeTransactions"`
}

type clientTransactionFormat struct {
	EventFormat      *clientEventFormat `json:"eventFormat"`
	TransactionShape *string            `json:"transactionShape"`
}

// clientEventFormat keeps the filters raw: the proxy reads only their party keys and sends its own filters upstream.
type clientEventFormat struct {
	FiltersByParty     map[string]json.RawMessage `json:"filtersByParty"`
	FiltersForAnyParty json.RawMessage            `json:"filtersForAnyParty"`
	Verbose            *bool                      `json:"verbose"`
}

// offsetRange is the checked range of one POST /v2/updates.
type offsetRange struct {
	beginExclusive int64
	endInclusive   int64
}

// updatesQuery is the checked query of one POST /v2/updates. streamIdleTimeoutMillis is 0 when the client sent none.
type updatesQuery struct {
	limit                   int
	streamIdleTimeoutMillis int64
}

// readRequestBody reads a JSON body of at most maxRequestBodyBytes.
func readRequestBody(request *http.Request) ([]byte, *requestRejection) {
	if contentType := request.Header.Get("Content-Type"); contentType != "" {
		mediaType, _, err := mime.ParseMediaType(contentType)
		if err != nil || mediaType != contentTypeJSON {
			return nil, &requestRejection{statusCode: http.StatusUnsupportedMediaType, code: errorCodeUnsupportedMediaType, cause: "the request body must be application/json"}
		}
	}
	body, err := common.SafeReadN(request.Body, maxRequestBodyBytes)
	if errors.Is(err, common.ErrInputTooLarge) {
		return nil, badRequest(fmt.Sprintf("the request body is larger than %d bytes", maxRequestBodyBytes))
	}
	if err != nil {
		return nil, badRequest("the request body could not be read")
	}
	if len(body) == 0 {
		return nil, badRequest("the request body is empty")
	}
	return body, nil
}

// requireNoBody refuses a body on a GET endpoint.
func requireNoBody(request *http.Request) *requestRejection {
	if request.ContentLength != 0 || len(request.TransferEncoding) != 0 {
		return badRequest("the request must not have a body")
	}
	return nil
}

// requireNoQuery refuses a query on an endpoint without query parameters.
func requireNoQuery(request *http.Request) *requestRejection {
	if request.URL.RawQuery != "" || request.URL.ForceQuery {
		return badRequest("the request must not have a query")
	}
	return nil
}

// decodeStrictJSON decodes exactly one JSON value into target. Unknown fields and trailing data are refused.
func decodeStrictJSON(body []byte, target any) error {
	decoder := json.NewDecoder(bytes.NewReader(body))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(target); err != nil {
		return err
	}
	var trailing json.RawMessage
	if err := decoder.Decode(&trailing); !errors.Is(err, io.EOF) {
		return errors.New("trailing data after the JSON value")
	}
	return nil
}

// parseUpdatesQuery checks the query of POST /v2/updates. A missing limit is maxPageLimit: the participant's own list
// limit can be much higher, so the proxy always sends one. maxStreamIdleTimeoutMillis is Limits.maxStreamIdleTimeout.
func parseUpdatesQuery(rawQuery string, maxPageLimit int, maxStreamIdleTimeoutMillis int64) (updatesQuery, *requestRejection) {
	values, err := url.ParseQuery(rawQuery)
	if err != nil {
		return updatesQuery{}, badRequest("the query does not parse")
	}
	query := updatesQuery{limit: maxPageLimit}
	for name, parameterValues := range values {
		if len(parameterValues) != 1 {
			return updatesQuery{}, badRequest(fmt.Sprintf("the query parameter %s is repeated", strconv.Quote(truncateForCause(name))))
		}
		value := parameterValues[0]
		switch name {
		case queryParameterLimit:
			limit, parseErr := strconv.ParseInt(value, 10, 64)
			if parseErr != nil || limit < 1 || limit > int64(maxPageLimit) {
				return updatesQuery{}, badRequest(fmt.Sprintf("limit must be an integer in [1, %d]", maxPageLimit))
			}
			query.limit = int(limit)
		case queryParameterStreamIdleTimeout:
			timeoutMillis, parseErr := strconv.ParseInt(value, 10, 64)
			if parseErr != nil || timeoutMillis < 1 || timeoutMillis > maxStreamIdleTimeoutMillis {
				return updatesQuery{}, badRequest(fmt.Sprintf("stream_idle_timeout_ms must be an integer in [1, %d]", maxStreamIdleTimeoutMillis))
			}
			query.streamIdleTimeoutMillis = timeoutMillis
		default:
			return updatesQuery{}, badRequest(fmt.Sprintf("unknown query parameter %s", strconv.Quote(truncateForCause(name))))
		}
	}
	return query, nil
}

// upstreamQuery is the query that the proxy sends upstream.
func (query updatesQuery) upstreamQuery() url.Values {
	values := url.Values{queryParameterLimit: {strconv.Itoa(query.limit)}}
	if query.streamIdleTimeoutMillis > 0 {
		values.Set(queryParameterStreamIdleTimeout, strconv.FormatInt(query.streamIdleTimeoutMillis, 10))
	}
	return values
}

// parseUpdatesRequest checks the body of POST /v2/updates and returns its offset range. A range wider than
// maxRangeOffsets is refused, not shortened: an indexer that gets fewer updates than its limit can take the answer as
// the complete range and move its cursor to endInclusive.
func parseUpdatesRequest(body []byte, readAsParty cantonclient.PartyID, maxRangeOffsets int64) (offsetRange, *requestRejection) {
	var request clientUpdatesRequest
	if err := decodeStrictJSON(body, &request); err != nil {
		return offsetRange{}, badRequest("the request body is not a valid updates request")
	}
	if request.BeginExclusive == nil || request.EndInclusive == nil {
		return offsetRange{}, badRequest("beginExclusive and endInclusive are required")
	}
	// An empty range (endInclusive equal to beginExclusive) is valid: the participant answers [] (LocalNet, 2026-12-17).
	// An indexer at the ledger end sends it.
	if *request.BeginExclusive < 0 || *request.EndInclusive < *request.BeginExclusive {
		return offsetRange{}, badRequest("the offsets must satisfy 0 <= beginExclusive <= endInclusive")
	}
	// Both offsets are at least 0, so the difference does not overflow.
	if *request.EndInclusive-*request.BeginExclusive > maxRangeOffsets {
		return offsetRange{}, badRequest(fmt.Sprintf("endInclusive - beginExclusive must be at most %d", maxRangeOffsets))
	}
	if rejection := checkClientUpdateFormat(request.UpdateFormat, readAsParty); rejection != nil {
		return offsetRange{}, rejection
	}
	return offsetRange{beginExclusive: *request.BeginExclusive, endInclusive: *request.EndInclusive}, nil
}

// parseUpdateByIDRequest checks the body of POST /v2/updates/update-by-id and returns its update id.
func parseUpdateByIDRequest(body []byte, readAsParty cantonclient.PartyID) (cantonclient.UpdateID, *requestRejection) {
	var request clientUpdateByIDRequest
	if err := decodeStrictJSON(body, &request); err != nil {
		return cantonclient.UpdateID{}, badRequest("the request body is not a valid update-by-id request")
	}
	if request.UpdateID == nil {
		return cantonclient.UpdateID{}, badRequest("updateId is required")
	}
	updateID, err := cantonclient.ParseUpdateID(*request.UpdateID)
	if err != nil {
		return cantonclient.UpdateID{}, badRequest("updateId must be 68 lowercase hexadecimal characters that start with 1220")
	}
	if rejection := checkClientUpdateFormat(request.UpdateFormat, readAsParty); rejection != nil {
		return cantonclient.UpdateID{}, rejection
	}
	return updateID, nil
}

// checkClientUpdateFormat requires transactions in the ledger-effects shape, verbose, read as readAsParty only.
// The proxy sends its own update format upstream, so these checks make a client misconfiguration visible: a client
// that asks for another party or another shape would otherwise get an answer that it does not expect.
func checkClientUpdateFormat(format *clientUpdateFormat, readAsParty cantonclient.PartyID) *requestRejection {
	if format == nil || format.IncludeTransactions == nil {
		return badRequest("updateFormat.includeTransactions is required")
	}
	transactionFormat := format.IncludeTransactions
	if transactionFormat.TransactionShape == nil || *transactionFormat.TransactionShape != transactionShapeLedgerEffects {
		return badRequest("transactionShape must be " + transactionShapeLedgerEffects)
	}
	eventFormat := transactionFormat.EventFormat
	if eventFormat == nil {
		return badRequest("eventFormat is required")
	}
	if eventFormat.Verbose == nil || !*eventFormat.Verbose {
		return badRequest("eventFormat.verbose must be true")
	}
	if len(eventFormat.FiltersForAnyParty) != 0 && !bytes.Equal(bytes.TrimSpace(eventFormat.FiltersForAnyParty), []byte("null")) {
		return forbiddenParty()
	}
	if len(eventFormat.FiltersByParty) != 1 {
		return forbiddenParty()
	}
	if _, readsAsParty := eventFormat.FiltersByParty[readAsParty.String()]; !readsAsParty {
		return forbiddenParty()
	}
	return nil
}

// truncateForCause bounds a client value that a public cause repeats.
func truncateForCause(clientValue string) string {
	const maxCauseValueBytes = 64
	if len(clientValue) <= maxCauseValueBytes {
		return clientValue
	}
	return clientValue[:maxCauseValueBytes] + "..."
}
