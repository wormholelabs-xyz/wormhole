import DamlLedger

open DamlLedger DamlLedger.Ntt

#print axioms DamlLedger.authority_provenance
#print axioms DamlLedger.required_authorizer_provenance
#print axioms DamlLedger.interpret_wellAuthorized
#print axioms DamlLedger.submit_of_abort
#print axioms DamlLedger.create_then_abort_commits_nothing
#print axioms DamlLedger.nested_abort_aborts
#print axioms DamlLedger.consuming_exercise_archives
#print axioms DamlLedger.Ntt.Valid.wellAuthorized
#print axioms DamlLedger.Ntt.create_inv
#print axioms DamlLedger.Ntt.argsOK_of_emits
#print axioms DamlLedger.Ntt.unvetted_actors_clean_of_emits
#print axioms DamlLedger.Ntt.pinnedOpaqueTarget_of_emits
#print axioms DamlLedger.Ntt.hyp_children
#print axioms DamlLedger.Ntt.reach_hyp
#print axioms DamlLedger.Ntt.authority_flow
#print axioms DamlLedger.Ntt.storeInv_of_history
#print axioms DamlLedger.Ntt.authority_flow_of_history
#print axioms DamlLedger.Ntt.unvetted_code_never_holds_protected_authority
#print axioms DamlLedger.Ntt.ledger_write_stays_in_deployment
#print axioms DamlLedger.Ntt.publish_stays_on_own_transceiver
#print axioms DamlLedger.Ntt.custody_authority_reaches_only_vetted_factory
#print axioms DamlLedger.Ntt.deploymentKey_of_managerAddress
#print axioms DamlLedger.Ntt.governance_consume_stays_in_own_namespace
#print axioms DamlLedger.Ntt.Mutation.rotation_pin_is_load_bearing
#print axioms DamlLedger.Ntt.Mutation.rotation_rejected_with_pin
#print axioms DamlLedger.Ntt.Witness.BurnMint.mint_satisfies_authority_flow_hypotheses
#print axioms DamlLedger.Ntt.Witness.Acceptance.acceptance_satisfies_authority_flow_hypotheses
#print axioms DamlLedger.Ntt.Witness.unscoped_quorum_rule_is_vacuous
#print axioms DamlLedger.Ntt.Witness.acceptance_world_violates_unscoped_rule
#print axioms DamlLedger.Ntt.Witness.QuorumSetFactory.rotated_manager_satisfies_inv
