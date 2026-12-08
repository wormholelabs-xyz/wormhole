import Refinement.NttLedgerEmits
import Refinement.NttManagerEmits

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
