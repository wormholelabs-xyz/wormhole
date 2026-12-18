package cantonindexerproxy

import (
	"github.com/certusone/wormhole/node/pkg/cantonclient"
)

// transactionShapeLedgerEffects is the only transaction shape that the proxy reads. It delivers ExercisedEvents, which
// carry the choice arguments and results that the indexer decodes.
const transactionShapeLedgerEffects = "TRANSACTION_SHAPE_LEDGER_EFFECTS"

// The upstream request bodies. The proxy writes each of them from its own configuration and the checked client values.

type upstreamUpdatesRequest struct {
	BeginExclusive int64                `json:"beginExclusive"`
	EndInclusive   int64                `json:"endInclusive"`
	UpdateFormat   upstreamUpdateFormat `json:"updateFormat"`
}

type upstreamUpdateByIDRequest struct {
	UpdateID     string               `json:"updateId"`
	UpdateFormat upstreamUpdateFormat `json:"updateFormat"`
}

type upstreamUpdateFormat struct {
	IncludeTransactions upstreamTransactionFormat `json:"includeTransactions"`
}

type upstreamTransactionFormat struct {
	EventFormat      upstreamEventFormat `json:"eventFormat"`
	TransactionShape string              `json:"transactionShape"`
}

type upstreamEventFormat struct {
	FiltersByParty map[string]upstreamFilters `json:"filtersByParty"`
	Verbose        bool                       `json:"verbose"`
}

type upstreamFilters struct {
	Cumulative []upstreamCumulativeFilter `json:"cumulative"`
}

type upstreamCumulativeFilter struct {
	IdentifierFilter upstreamIdentifierFilter `json:"identifierFilter"`
}

// upstreamIdentifierFilter is the JSON encoding of the IdentifierFilter one-of, with its TemplateFilter member.
// The proxy never sends a WildcardFilter.
type upstreamIdentifierFilter struct {
	TemplateFilter upstreamTemplateFilter `json:"TemplateFilter"`
}

type upstreamTemplateFilter struct {
	Value upstreamTemplateFilterValue `json:"value"`
}

type upstreamTemplateFilterValue struct {
	TemplateID              string `json:"templateId"`
	IncludeCreatedEventBlob bool   `json:"includeCreatedEventBlob"`
}

// newUpstreamUpdateFormat is the update format of every upstream read: transactions only, in the ledger-effects shape,
// as readAsParty, with record labels (verbose), for the templates of wormholeTemplateIDs only. The created event blobs
// are left out: the indexer does not submit.
func newUpstreamUpdateFormat(readAsParty cantonclient.PartyID) upstreamUpdateFormat {
	cumulative := make([]upstreamCumulativeFilter, 0, len(wormholeTemplateIDs))
	for _, templateID := range wormholeTemplateIDs {
		cumulative = append(cumulative, upstreamCumulativeFilter{IdentifierFilter: upstreamIdentifierFilter{
			TemplateFilter: upstreamTemplateFilter{Value: upstreamTemplateFilterValue{TemplateID: templateID}},
		}})
	}
	return upstreamUpdateFormat{IncludeTransactions: upstreamTransactionFormat{
		EventFormat: upstreamEventFormat{
			FiltersByParty: map[string]upstreamFilters{readAsParty.String(): {Cumulative: cumulative}},
			Verbose:        true,
		},
		TransactionShape: transactionShapeLedgerEffects,
	}}
}
