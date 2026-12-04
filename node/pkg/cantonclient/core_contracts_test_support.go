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

// CollectActiveCoreContractsForTest applies the ReadActiveCoreContracts filter and limits to contracts in order.
// Do not call it outside tests.
func CollectActiveCoreContractsForTest(contracts []CreatedCoreContract, guardianGovernance PartyID, replayNodeLimit ReplayNodeSnapshotLimit) (ActiveCoreContracts, error) {
	collector, err := newActiveCoreContractCollector(guardianGovernance, replayNodeLimit, maxReceivedEntriesPerFullRead)
	if err != nil {
		return ActiveCoreContracts{}, err
	}
	for _, contract := range contracts {
		entryCeilingReached, err := collector.admitReceivedEntry()
		if err != nil {
			return ActiveCoreContracts{}, err
		}
		if entryCeilingReached {
			return collectSingletonContracts(contracts, guardianGovernance)
		}
		if err := collector.keepActiveContract(contract); err != nil {
			return ActiveCoreContracts{}, err
		}
	}
	return collector.collectedActiveCoreContracts(), nil
}

// CollectActiveCoreContractsWithEarlyFullReadEndForTest is CollectActiveCoreContractsForTest with a full read that ends
// after receivedEntryCount contracts with fullReadEnd. Do not call it outside tests.
func CollectActiveCoreContractsWithEarlyFullReadEndForTest(contracts []CreatedCoreContract, guardianGovernance PartyID, replayNodeLimit ReplayNodeSnapshotLimit, receivedEntryCount int, fullReadEnd ReplayNodeTruncation) (ActiveCoreContracts, error) {
	return collectSingletonContracts(contracts, guardianGovernance)
}

func collectSingletonContracts(contracts []CreatedCoreContract, guardianGovernance PartyID) (ActiveCoreContracts, error) {
	singletonCollector := newSingletonContractCollector(guardianGovernance)
	for _, contract := range contracts {
		if contract.TemplateID().Template() == CoreContractTemplateReplayNode {
			continue
		}
		if err := singletonCollector.keepActiveContract(contract); err != nil {
			return ActiveCoreContracts{}, err
		}
	}
	return singletonCollector.collectedActiveCoreContracts(), nil
}
