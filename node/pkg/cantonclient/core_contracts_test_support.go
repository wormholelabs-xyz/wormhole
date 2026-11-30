package cantonclient

import (
	apiv2 "github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2"
)

// DecodeCreatedCoreContractForTest decodes event with the production decoder. Do not call it outside tests.
func DecodeCreatedCoreContractForTest(readScope ReadScope, approved ApprovedCorePackages, event *apiv2.CreatedEvent, synchronizerIDText string) (CreatedCoreContract, error) {
	decoder, err := newCoreContractDecoder(readScope, approved)
	if err != nil {
		return CreatedCoreContract{}, err
	}
	return decoder.decodeCreatedCoreContract(event, synchronizerIDText)
}

// DecodeCoreContractUpdatesResponseForTest decodes one GetUpdates response with the production decoder. Do not call it outside tests.
func DecodeCoreContractUpdatesResponseForTest(readScope ReadScope, approved ApprovedCorePackages, response *apiv2.GetUpdatesResponse, previousOffset int64) (advance CoreContractLedgerAdvance, movesTheOffset bool, err error) {
	decoder, err := newCoreContractDecoder(readScope, approved)
	if err != nil {
		return CoreContractLedgerAdvance{}, false, err
	}
	return decoder.decodeUpdatesResponse(response, previousOffset)
}

// CollectActiveCoreContractsForTest applies the ReadActiveCoreContracts limits to contracts in order.
// Do not call it outside tests.
func CollectActiveCoreContractsForTest(contracts []CreatedCoreContract, replayNodeLimit ReplayNodeSnapshotLimit) (ActiveCoreContracts, error) {
	collector, err := newActiveCoreContractCollector(replayNodeLimit)
	if err != nil {
		return ActiveCoreContracts{}, err
	}
	for _, contract := range contracts {
		replayNodeLimitExceeded, err := collector.keepActiveContract(contract)
		if err != nil {
			return ActiveCoreContracts{}, err
		}
		if replayNodeLimitExceeded {
			return collectSingletonContracts(contracts)
		}
	}
	return collector.collectedActiveCoreContracts(), nil
}

func collectSingletonContracts(contracts []CreatedCoreContract) (ActiveCoreContracts, error) {
	singletonCollector := newSingletonContractCollector()
	for _, contract := range contracts {
		if contract.TemplateID().Template() == CoreContractTemplateReplayNode {
			continue
		}
		if _, err := singletonCollector.keepActiveContract(contract); err != nil {
			return ActiveCoreContracts{}, err
		}
	}
	return singletonCollector.collectedActiveCoreContracts(), nil
}
