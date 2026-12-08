import Refinement.VerifyVaa

/-! Axiom audit of the refinement theorems. Run with `lake env lean AxiomAudit.lean`. -/

#print axioms Refinement.mapConstEither_eq
#print axioms Refinement.thenEither_eq
#print axioms Refinement.foldr_forEachEither
#print axioms Refinement.forA_signatures_eq
#print axioms Refinement.checkIsStrictlyAscending_refines
#print axioms Refinement.assertMsg_either
#print axioms Refinement.addInt64_ok
#print axioms Refinement.subInt64_ok
#print axioms Refinement.foldl_count
#print axioms Refinement.length_eq
#print axioms Refinement.totalIndex_eq
#print axioms Refinement.assertMsgEither_eq
#print axioms Refinement.assertMsgEitherWithMessage_eq
#print axioms Refinement.guardianSetMemberAt_eq
#print axioms Refinement.handListElementAt_map
#print axioms Refinement.handGuardianAddress_generated
#print axioms Refinement.handGuardianAddress_eq_iff
#print axioms Refinement.generatedSignatureCheck_agrees
#print axioms Refinement.unixEpoch_eq
#print axioms Refinement.flooredRemainder_eq
#print axioms Refinement.truncateToWholeSecond_eq
#print axioms Refinement.isActiveAt_eq
#print axioms Refinement.quorum_eq
#print axioms Refinement.forEachEither_agrees
#print axioms Refinement.foldr_mapPure
#print axioms Refinement.signatureIndices_eq
#print axioms Refinement.verifyGuardianSignature_eq
#print axioms Refinement.verifyVAA_refines
#print axioms DamlLF.Builtin.equal_string
#print axioms DamlLF.Builtin.lessEq_timestamp
