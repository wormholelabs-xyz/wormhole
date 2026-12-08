import Refinement.NttLedgerEmits
import Refinement.NttManagerEmits
import Refinement.NttPins

/-! Axiom audit of the NTT refinement theorems. The core and NTT generated trees share structure names, so one file
cannot import both. -/

#print axioms Refinement.UpdateRun.bindM_ok
#print axioms Refinement.UpdateRun.pureM_ok
#print axioms Refinement.UpdateRun.bind_ok
#print axioms Refinement.UpdateRun.ofM_join_ok
#print axioms Refinement.UpdateRun.createStored_ok
#print axioms Refinement.UpdateRun.createTemplate_ok
#print axioms Refinement.UpdateRun.assertUpdateMsg_run_keeps_state
#print axioms Refinement.NttLedger.ledgerSignatories
#print axioms Refinement.NttLedger.ledgerCreate_ok
#print axioms Refinement.NttLedger.recreation_within_emits
#print axioms Refinement.NttLedger.setAdmin_refines_emits
#print axioms Refinement.NttLedger.setCustodyHoldings_refines_emits
#print axioms Refinement.NttLedger.recordConsolidation_refines_emits
#print axioms Refinement.NttLedger.credit_refines_emits
#print axioms Refinement.NttLedger.debit_refines_emits
#print axioms Refinement.NttLedger.ledgerChoiceControllers
#print axioms Refinement.DirectChildren.bind_within
#print axioms Refinement.DirectChildren.withBodyAuthorizers_within
#print axioms Refinement.DirectChildren.createTemplate_within
#print axioms Refinement.DirectChildren.exerciseTemplate_within
#print axioms Refinement.DirectChildren.exerciseInterfaceChoice_within
#print axioms Refinement.DirectChildren.fetchTemplate_within
#print axioms Refinement.DirectChildren.fetchInterface_within
#print axioms Refinement.DirectChildren.assertion_computed
#print axioms Refinement.DirectChildren.within_of_weaker
#print axioms Refinement.NttManager.nextConfigurationOf_keeps
#print axioms Refinement.NttManager.setFactoryByVaa_children_within_emits
#print axioms Refinement.DirectChildren.foldr_computed
#print axioms Refinement.NttManager.mint_children_within_emits
#print axioms Refinement.NttManager.acceptAdminTransferByVaa_children_within_emits
#print axioms Refinement.NttManager.acceptAdminTransfer_children_within_emits
#print axioms Refinement.NttManager.setFactory_children_within_emits
#print axioms Refinement.NttManager.setPeer_children_within_emits
#print axioms Refinement.NttManager.deposit_children_within_emits
#print axioms Refinement.DirectChildren.assertion_message_computed
#print axioms Refinement.DirectChildren.failM_named_computed
#print axioms Refinement.NttManager.transfer_children_within_emits
#print axioms Refinement.NttManager.release_children_within_emits
#print axioms Refinement.NttManager.consolidateCustody_children_within_emits
#print axioms Refinement.NttManager.topUpCustody_children_within_emits
#print axioms Refinement.NttManager.replaceCustodyByDonation_children_within_emits
#print axioms Refinement.NttManager.replaceCustodyHoldings_children_within_emits
#print axioms Refinement.NttManager.adoptCustodyHoldings_children_within_emits
#print axioms Refinement.NttManager.transferAdmin_children_within_emits
#print axioms Refinement.NttManager.registerManager_children_within_emits
#print axioms Refinement.NttManager.registerManagerByVaa_children_within_emits
#print axioms Refinement.DirectChildren.bind_within_after
#print axioms Refinement.NttPins.ranOk_fetched
#print axioms Refinement.NttPins.ranOk_asserted
#print axioms Refinement.NttPins.setPeer_publishes_on_own_transceiver
#print axioms Refinement.NttPins.setPeerByVaa_publishes_on_own_transceiver
#print axioms Refinement.NttPins.transfer_publishes_on_own_transceiver
