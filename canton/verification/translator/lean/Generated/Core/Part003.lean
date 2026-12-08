import Generated.Core.Part002

set_option autoImplicit false
set_option linter.unusedVariables false
set_option maxHeartbeats 4000000
set_option maxRecDepth 100000

noncomputable section

mutual
/-- Daml-LF value Wormhole.Core.State:$$cshowList4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList4» (fuel : Nat) : DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee)
      fun (a'20761 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowChargeMessageFee» fuel)
        fun (a'20762 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee)) =>
        (a'20761 a'20762)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$fShowChargeMessageFee -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowChargeMessageFee» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow4» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList4» fuel)) (fun («_ᵥ» : Unit) =>
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowsPrec4») : (DamlLF.LFStruct.S13 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M String)) (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M (String → DamlLF.M String)))))))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$cshow4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow4» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee)
      fun (a'20763 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M String))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowChargeMessageFee» fuel)
        fun (a'20764 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee)) =>
        (a'20763 a'20764)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.State:$$cshowsPrec5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowsPrec5» : DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M (String → DamlLF.M String))) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$fShow$u0028$u002c$u0029» DamlLF.defaultFuel)
        fun (p'20765 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show b) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b))))))) =>
        (DamlLF.bindM
          (p'20765 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation))
          fun (g'20766 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show b) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) b)))))) =>
          (g'20766 LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)))
      fun (a'20768 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))))) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fShowContractId» DamlLF.defaultFuel)
          fun (p'20767 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (DamlLF.ContractId a)))) =>
          (p'20767 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation))
        fun (a'20769 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation))) =>
        (DamlLF.bindM
          (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.«$$fShowExtraArgs» DamlLF.defaultFuel)
          fun (a'20770 : (LF_daml_prim_0_0_0_54f85ebf.GHC.Show.Show LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) =>
          (DamlLF.bindM
            (a'20768 a'20769)
            fun (f'20771 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)))) =>
            (f'20771 a'20770)))))
    fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) =>
    (DamlLF.bindM
      (DamlLF.bindM
        (DamlLF.bindM
          (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$fShowOptional» DamlLF.defaultFuel)
          fun (p'20772 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (Option a))))) =>
          (p'20772 (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)))
        fun (a'20773 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))))) =>
        (a'20773 «$$dShowᵥ»))
      fun («$$dShow1ᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)))) =>
      (DamlLF.pureM (fun («aᵥ» : Int) =>
        (DamlLF.pureM (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) =>
          (let «b1ᵥ» : DamlLF.Party :=
            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.payer «dsᵥ»);
            (let «b2ᵥ» : Int :=
              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.fee «dsᵥ»);
              (let «b3ᵥ» : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
                (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.feeAllocation «dsᵥ»);
                (DamlLF.bindM
                  (DamlLF.Builtin.greaterEq (α := Int) «aᵥ» (11 : Int))
                  fun (a'20808 : Bool) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec5_4»
                      fun (a'20806 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                      (DamlLF.bindM
                        (DamlLF.bindM
                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec5_3»
                          fun (a'20804 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                          (DamlLF.bindM
                            (DamlLF.bindM
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                  fun (g'20774 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                  (g'20774 String))
                                fun (g'20775 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                (g'20775 String))
                              fun (a'20800 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_1»
                                  fun (a'20776 : (DamlLF.Party → DamlLF.M (String → DamlLF.M String))) =>
                                  (a'20776 «b1ᵥ»))
                                fun (a'20801 : (String → DamlLF.M String)) =>
                                (DamlLF.bindM
                                  (DamlLF.bindM
                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_5»
                                    fun (a'20798 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                    (DamlLF.bindM
                                      (DamlLF.bindM
                                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec5_2»
                                        fun (a'20796 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              (DamlLF.bindM
                                                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                fun (g'20777 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                (g'20777 String))
                                              fun (g'20778 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                              (g'20778 String))
                                            fun (a'20792 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                            (DamlLF.bindM
                                              (DamlLF.bindM
                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_2»
                                                fun (a'20779 : (Int → DamlLF.M (String → DamlLF.M String))) =>
                                                (a'20779 «b2ᵥ»))
                                              fun (a'20793 : (String → DamlLF.M String)) =>
                                              (DamlLF.bindM
                                                (DamlLF.bindM
                                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_5»
                                                  fun (a'20790 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                  (DamlLF.bindM
                                                    (DamlLF.bindM
                                                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec5_1»
                                                      fun (a'20788 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                      (DamlLF.bindM
                                                        (DamlLF.bindM
                                                          (DamlLF.bindM
                                                            (DamlLF.bindM
                                                              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                              fun (g'20780 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                              (g'20780 String))
                                                            fun (g'20781 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                            (g'20781 String))
                                                          fun (a'20784 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                          (DamlLF.bindM
                                                            (DamlLF.bindM
                                                              (DamlLF.bindM
                                                                ((DamlLF.LFStruct.S13.m_showsPrec «$$dShow1ᵥ») ())
                                                                fun (f'20782 : (Int → DamlLF.M ((Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                (f'20782 (0 : Int)))
                                                              fun (f'20783 : ((Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) → DamlLF.M (String → DamlLF.M String))) =>
                                                              (f'20783 «b3ᵥ»))
                                                            fun (a'20785 : (String → DamlLF.M String)) =>
                                                            (DamlLF.bindM
                                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_3»
                                                              fun (a'20786 : (String → DamlLF.M String)) =>
                                                              (DamlLF.bindM
                                                                (a'20784 a'20785)
                                                                fun (f'20787 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                (f'20787 a'20786)))))
                                                        fun (a'20789 : (String → DamlLF.M String)) =>
                                                        (a'20788 a'20789)))
                                                    fun (a'20791 : (String → DamlLF.M String)) =>
                                                    (a'20790 a'20791)))
                                                fun (a'20794 : (String → DamlLF.M String)) =>
                                                (DamlLF.bindM
                                                  (a'20792 a'20793)
                                                  fun (f'20795 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                  (f'20795 a'20794)))))
                                          fun (a'20797 : (String → DamlLF.M String)) =>
                                          (a'20796 a'20797)))
                                      fun (a'20799 : (String → DamlLF.M String)) =>
                                      (a'20798 a'20799)))
                                  fun (a'20802 : (String → DamlLF.M String)) =>
                                  (DamlLF.bindM
                                    (a'20800 a'20801)
                                    fun (f'20803 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                    (f'20803 a'20802)))))
                            fun (a'20805 : (String → DamlLF.M String)) =>
                            (a'20804 a'20805)))
                        fun (a'20807 : (String → DamlLF.M String)) =>
                        (a'20806 a'20807)))
                    fun (a'20809 : (String → DamlLF.M String)) =>
                    (DamlLF.bindM
                      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showParen a'20808)
                      fun (f'20810 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                      (f'20810 a'20809)))))))))))))

mutual
/-- Daml-LF value Wormhole.Core.State:$$cshowList5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList5» (fuel : Nat) : DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee)
      fun (a'20811 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowChargeFee» fuel)
        fun (a'20812 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee)) =>
        (a'20811 a'20812)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$fShowChargeFee -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowChargeFee» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow5» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList5» fuel)) (fun («_ᵥ» : Unit) =>
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowsPrec5») : (DamlLF.LFStruct.S13 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M String)) (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M (String → DamlLF.M String)))))))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$cshow5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow5» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee)
      fun (a'20813 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M String))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowChargeFee» fuel)
        fun (a'20814 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee)) =>
        (a'20813 a'20814)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.State:$$cshowsPrec6 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowsPrec6» : (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M (String → DamlLF.M String))) :=
  (fun («aᵥ» : Int) =>
    (DamlLF.pureM (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
      (let «b1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa :=
        (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.encodedVAA «dsᵥ»);
        (let «b2ᵥ» : DamlLF.Party :=
          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.consumer «dsᵥ»);
          (let «b3ᵥ» : String :=
            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.«namespace» «dsᵥ»);
            (let «b4ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode) :=
              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.replayNodeCid «dsᵥ»);
              (DamlLF.bindM
                (DamlLF.Builtin.greaterEq (α := Int) «aᵥ» (11 : Int))
                fun (a'20859 : Bool) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec6_3»
                    fun (a'20857 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                    (DamlLF.bindM
                      (DamlLF.bindM
                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec8_4»
                        fun (a'20855 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (DamlLF.bindM
                              (DamlLF.bindM
                                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                fun (g'20815 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                (g'20815 String))
                              fun (g'20816 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                              (g'20816 String))
                            fun (a'20851 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                            (DamlLF.bindM
                              (DamlLF.bindM
                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec8_1»
                                fun (a'20817 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa → DamlLF.M (String → DamlLF.M String))) =>
                                (a'20817 «b1ᵥ»))
                              fun (a'20852 : (String → DamlLF.M String)) =>
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_5»
                                  fun (a'20849 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                  (DamlLF.bindM
                                    (DamlLF.bindM
                                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec6_2»
                                      fun (a'20847 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                      (DamlLF.bindM
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                              fun (g'20818 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                              (g'20818 String))
                                            fun (g'20819 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                            (g'20819 String))
                                          fun (a'20843 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_1»
                                              fun (a'20820 : (DamlLF.Party → DamlLF.M (String → DamlLF.M String))) =>
                                              (a'20820 «b2ᵥ»))
                                            fun (a'20844 : (String → DamlLF.M String)) =>
                                            (DamlLF.bindM
                                              (DamlLF.bindM
                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_5»
                                                fun (a'20841 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                (DamlLF.bindM
                                                  (DamlLF.bindM
                                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec7_3»
                                                    fun (a'20839 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                    (DamlLF.bindM
                                                      (DamlLF.bindM
                                                        (DamlLF.bindM
                                                          (DamlLF.bindM
                                                            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                            fun (g'20821 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                            (g'20821 String))
                                                          fun (g'20822 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                          (g'20822 String))
                                                        fun (a'20835 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                        (DamlLF.bindM
                                                          (DamlLF.bindM
                                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec7_1»
                                                            fun (a'20823 : (String → DamlLF.M (String → DamlLF.M String))) =>
                                                            (a'20823 «b3ᵥ»))
                                                          fun (a'20836 : (String → DamlLF.M String)) =>
                                                          (DamlLF.bindM
                                                            (DamlLF.bindM
                                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_5»
                                                              fun (a'20833 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                              (DamlLF.bindM
                                                                (DamlLF.bindM
                                                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec7_2»
                                                                  fun (a'20831 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                  (DamlLF.bindM
                                                                    (DamlLF.bindM
                                                                      (DamlLF.bindM
                                                                        (DamlLF.bindM
                                                                          (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                          fun (g'20824 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                          (g'20824 String))
                                                                        fun (g'20825 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                        (g'20825 String))
                                                                      fun (a'20827 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                      (DamlLF.bindM
                                                                        (DamlLF.bindM
                                                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec6_1»
                                                                          fun (a'20826 : ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode) → DamlLF.M (String → DamlLF.M String))) =>
                                                                          (a'20826 «b4ᵥ»))
                                                                        fun (a'20828 : (String → DamlLF.M String)) =>
                                                                        (DamlLF.bindM
                                                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_3»
                                                                          fun (a'20829 : (String → DamlLF.M String)) =>
                                                                          (DamlLF.bindM
                                                                            (a'20827 a'20828)
                                                                            fun (f'20830 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                            (f'20830 a'20829)))))
                                                                    fun (a'20832 : (String → DamlLF.M String)) =>
                                                                    (a'20831 a'20832)))
                                                                fun (a'20834 : (String → DamlLF.M String)) =>
                                                                (a'20833 a'20834)))
                                                            fun (a'20837 : (String → DamlLF.M String)) =>
                                                            (DamlLF.bindM
                                                              (a'20835 a'20836)
                                                              fun (f'20838 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                              (f'20838 a'20837)))))
                                                      fun (a'20840 : (String → DamlLF.M String)) =>
                                                      (a'20839 a'20840)))
                                                  fun (a'20842 : (String → DamlLF.M String)) =>
                                                  (a'20841 a'20842)))
                                              fun (a'20845 : (String → DamlLF.M String)) =>
                                              (DamlLF.bindM
                                                (a'20843 a'20844)
                                                fun (f'20846 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                (f'20846 a'20845)))))
                                        fun (a'20848 : (String → DamlLF.M String)) =>
                                        (a'20847 a'20848)))
                                    fun (a'20850 : (String → DamlLF.M String)) =>
                                    (a'20849 a'20850)))
                                fun (a'20853 : (String → DamlLF.M String)) =>
                                (DamlLF.bindM
                                  (a'20851 a'20852)
                                  fun (f'20854 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                  (f'20854 a'20853)))))
                          fun (a'20856 : (String → DamlLF.M String)) =>
                          (a'20855 a'20856)))
                      fun (a'20858 : (String → DamlLF.M String)) =>
                      (a'20857 a'20858)))
                  fun (a'20860 : (String → DamlLF.M String)) =>
                  (DamlLF.bindM
                    (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showParen a'20859)
                    fun (f'20861 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                    (f'20861 a'20860)))))))))))

mutual
/-- Daml-LF value Wormhole.Core.State:$$cshowList6 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList6» (fuel : Nat) : DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA)
      fun (a'20862 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowVerifyAndConsumeVAA» fuel)
        fun (a'20863 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA)) =>
        (a'20862 a'20863)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$fShowVerifyAndConsumeVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowVerifyAndConsumeVAA» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow6» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList6» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowsPrec6»)) : (DamlLF.LFStruct.S13 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M String)) (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M (String → DamlLF.M String)))))))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$cshow6 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow6» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA)
      fun (a'20864 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M String))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowVerifyAndConsumeVAA» fuel)
        fun (a'20865 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA)) =>
        (a'20864 a'20865)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.State:$$cshowsPrec7 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowsPrec7» : (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M (String → DamlLF.M String))) :=
  (fun («aᵥ» : Int) =>
    (DamlLF.pureM (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) =>
      (let «b1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa :=
        (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.encodedVAA «dsᵥ»);
        (let «b2ᵥ» : String :=
          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.«namespace» «dsᵥ»);
          (let «b3ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) :=
            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.replayNodeCid «dsᵥ»);
            (DamlLF.bindM
              (DamlLF.Builtin.greaterEq (α := Int) «aᵥ» (11 : Int))
              fun (a'20899 : Bool) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec7_4»
                  fun (a'20897 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec8_4»
                      fun (a'20895 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (DamlLF.bindM
                              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                              fun (g'20866 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                              (g'20866 String))
                            fun (g'20867 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                            (g'20867 String))
                          fun (a'20891 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                          (DamlLF.bindM
                            (DamlLF.bindM
                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec8_1»
                              fun (a'20868 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa → DamlLF.M (String → DamlLF.M String))) =>
                              (a'20868 «b1ᵥ»))
                            fun (a'20892 : (String → DamlLF.M String)) =>
                            (DamlLF.bindM
                              (DamlLF.bindM
                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_5»
                                fun (a'20889 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                (DamlLF.bindM
                                  (DamlLF.bindM
                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec7_3»
                                    fun (a'20887 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                    (DamlLF.bindM
                                      (DamlLF.bindM
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                            fun (g'20869 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                            (g'20869 String))
                                          fun (g'20870 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                          (g'20870 String))
                                        fun (a'20883 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec7_1»
                                            fun (a'20871 : (String → DamlLF.M (String → DamlLF.M String))) =>
                                            (a'20871 «b2ᵥ»))
                                          fun (a'20884 : (String → DamlLF.M String)) =>
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_5»
                                              fun (a'20881 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                              (DamlLF.bindM
                                                (DamlLF.bindM
                                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec7_2»
                                                  fun (a'20879 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                  (DamlLF.bindM
                                                    (DamlLF.bindM
                                                      (DamlLF.bindM
                                                        (DamlLF.bindM
                                                          (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                          fun (g'20872 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                          (g'20872 String))
                                                        fun (g'20873 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                        (g'20873 String))
                                                      fun (a'20875 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                      (DamlLF.bindM
                                                        (DamlLF.bindM
                                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec8_2»
                                                          fun (a'20874 : ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (String → DamlLF.M String))) =>
                                                          (a'20874 «b3ᵥ»))
                                                        fun (a'20876 : (String → DamlLF.M String)) =>
                                                        (DamlLF.bindM
                                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_3»
                                                          fun (a'20877 : (String → DamlLF.M String)) =>
                                                          (DamlLF.bindM
                                                            (a'20875 a'20876)
                                                            fun (f'20878 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                            (f'20878 a'20877)))))
                                                    fun (a'20880 : (String → DamlLF.M String)) =>
                                                    (a'20879 a'20880)))
                                                fun (a'20882 : (String → DamlLF.M String)) =>
                                                (a'20881 a'20882)))
                                            fun (a'20885 : (String → DamlLF.M String)) =>
                                            (DamlLF.bindM
                                              (a'20883 a'20884)
                                              fun (f'20886 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                              (f'20886 a'20885)))))
                                      fun (a'20888 : (String → DamlLF.M String)) =>
                                      (a'20887 a'20888)))
                                  fun (a'20890 : (String → DamlLF.M String)) =>
                                  (a'20889 a'20890)))
                              fun (a'20893 : (String → DamlLF.M String)) =>
                              (DamlLF.bindM
                                (a'20891 a'20892)
                                fun (f'20894 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                (f'20894 a'20893)))))
                        fun (a'20896 : (String → DamlLF.M String)) =>
                        (a'20895 a'20896)))
                    fun (a'20898 : (String → DamlLF.M String)) =>
                    (a'20897 a'20898)))
                fun (a'20900 : (String → DamlLF.M String)) =>
                (DamlLF.bindM
                  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showParen a'20899)
                  fun (f'20901 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                  (f'20901 a'20900))))))))))

mutual
/-- Daml-LF value Wormhole.Core.State:$$cshowList7 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList7» (fuel : Nat) : DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA)
      fun (a'20902 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowVerifyAndConsumeGuardianGovernanceVAA» fuel)
        fun (a'20903 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA)) =>
        (a'20902 a'20903)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$fShowVerifyAndConsumeGuardianGovernanceVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowVerifyAndConsumeGuardianGovernanceVAA» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow7» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList7» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowsPrec7»)) : (DamlLF.LFStruct.S13 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M String)) (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M (String → DamlLF.M String)))))))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$cshow7 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow7» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA)
      fun (a'20904 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M String))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowVerifyAndConsumeGuardianGovernanceVAA» fuel)
        fun (a'20905 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA)) =>
        (a'20904 a'20905)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.State:$$cshowsPrec8 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowsPrec8» : (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M (String → DamlLF.M String))) :=
  (fun («aᵥ» : Int) =>
    (DamlLF.pureM (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) =>
      (let «b1ᵥ» : DamlLF.Party :=
        (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.submitter «dsᵥ»);
        (let «b2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa :=
          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.encodedVAA «dsᵥ»);
          (let «b3ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) :=
            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.governanceReplayNodeCid «dsᵥ»);
            (DamlLF.bindM
              (DamlLF.Builtin.greaterEq (α := Int) «aᵥ» (11 : Int))
              fun (a'20939 : Bool) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec8_5»
                  fun (a'20937 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_7»
                      fun (a'20935 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (DamlLF.bindM
                              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                              fun (g'20906 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                              (g'20906 String))
                            fun (g'20907 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                            (g'20907 String))
                          fun (a'20931 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                          (DamlLF.bindM
                            (DamlLF.bindM
                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_1»
                              fun (a'20908 : (DamlLF.Party → DamlLF.M (String → DamlLF.M String))) =>
                              (a'20908 «b1ᵥ»))
                            fun (a'20932 : (String → DamlLF.M String)) =>
                            (DamlLF.bindM
                              (DamlLF.bindM
                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_5»
                                fun (a'20929 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                (DamlLF.bindM
                                  (DamlLF.bindM
                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec8_4»
                                    fun (a'20927 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                    (DamlLF.bindM
                                      (DamlLF.bindM
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                            fun (g'20909 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                            (g'20909 String))
                                          fun (g'20910 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                          (g'20910 String))
                                        fun (a'20923 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec8_1»
                                            fun (a'20911 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa → DamlLF.M (String → DamlLF.M String))) =>
                                            (a'20911 «b2ᵥ»))
                                          fun (a'20924 : (String → DamlLF.M String)) =>
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_5»
                                              fun (a'20921 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                              (DamlLF.bindM
                                                (DamlLF.bindM
                                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec8_3»
                                                  fun (a'20919 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                  (DamlLF.bindM
                                                    (DamlLF.bindM
                                                      (DamlLF.bindM
                                                        (DamlLF.bindM
                                                          (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                          fun (g'20912 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                          (g'20912 String))
                                                        fun (g'20913 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                        (g'20913 String))
                                                      fun (a'20915 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                      (DamlLF.bindM
                                                        (DamlLF.bindM
                                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec8_2»
                                                          fun (a'20914 : ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (String → DamlLF.M String))) =>
                                                          (a'20914 «b3ᵥ»))
                                                        fun (a'20916 : (String → DamlLF.M String)) =>
                                                        (DamlLF.bindM
                                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_3»
                                                          fun (a'20917 : (String → DamlLF.M String)) =>
                                                          (DamlLF.bindM
                                                            (a'20915 a'20916)
                                                            fun (f'20918 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                            (f'20918 a'20917)))))
                                                    fun (a'20920 : (String → DamlLF.M String)) =>
                                                    (a'20919 a'20920)))
                                                fun (a'20922 : (String → DamlLF.M String)) =>
                                                (a'20921 a'20922)))
                                            fun (a'20925 : (String → DamlLF.M String)) =>
                                            (DamlLF.bindM
                                              (a'20923 a'20924)
                                              fun (f'20926 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                              (f'20926 a'20925)))))
                                      fun (a'20928 : (String → DamlLF.M String)) =>
                                      (a'20927 a'20928)))
                                  fun (a'20930 : (String → DamlLF.M String)) =>
                                  (a'20929 a'20930)))
                              fun (a'20933 : (String → DamlLF.M String)) =>
                              (DamlLF.bindM
                                (a'20931 a'20932)
                                fun (f'20934 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                (f'20934 a'20933)))))
                        fun (a'20936 : (String → DamlLF.M String)) =>
                        (a'20935 a'20936)))
                    fun (a'20938 : (String → DamlLF.M String)) =>
                    (a'20937 a'20938)))
                fun (a'20940 : (String → DamlLF.M String)) =>
                (DamlLF.bindM
                  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showParen a'20939)
                  fun (f'20941 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                  (f'20941 a'20940))))))))))

mutual
/-- Daml-LF value Wormhole.Core.State:$$cshowList8 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList8» (fuel : Nat) : DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA)
      fun (a'20942 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowSubmitGovernanceVAA» fuel)
        fun (a'20943 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA)) =>
        (a'20942 a'20943)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$fShowSubmitGovernanceVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowSubmitGovernanceVAA» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow8» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList8» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowsPrec8»)) : (DamlLF.LFStruct.S13 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M String)) (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M (String → DamlLF.M String)))))))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$cshow8 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow8» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA)
      fun (a'20944 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M String))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowSubmitGovernanceVAA» fuel)
        fun (a'20945 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA)) =>
        (a'20944 a'20945)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.State:$$cshowsPrec9 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowsPrec9» : DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M (String → DamlLF.M String))) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$fShow$u005b$u005d» DamlLF.defaultFuel)
        fun (p'20946 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a))))) =>
        (p'20946 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey))
      fun (a'20947 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fShowGuardianPublicKey» DamlLF.defaultFuel)
        fun (a'20948 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey)) =>
        (a'20947 a'20948)))
    fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey))) =>
    (DamlLF.pureM (fun («aᵥ» : Int) =>
      (DamlLF.pureM (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) =>
        (let «b1ᵥ» : DamlLF.Party :=
          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.submitter «dsᵥ»);
          (let «b2ᵥ» : Int :=
            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.targetGuardianSetIndex «dsᵥ»);
            (let «b3ᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey) :=
              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.guardianPublicKeys «dsᵥ»);
              (DamlLF.bindM
                (DamlLF.Builtin.greaterEq (α := Int) «aᵥ» (11 : Int))
                fun (a'20983 : Bool) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_8»
                    fun (a'20981 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                    (DamlLF.bindM
                      (DamlLF.bindM
                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_7»
                        fun (a'20979 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (DamlLF.bindM
                              (DamlLF.bindM
                                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                fun (g'20949 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                (g'20949 String))
                              fun (g'20950 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                              (g'20950 String))
                            fun (a'20975 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                            (DamlLF.bindM
                              (DamlLF.bindM
                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_1»
                                fun (a'20951 : (DamlLF.Party → DamlLF.M (String → DamlLF.M String))) =>
                                (a'20951 «b1ᵥ»))
                              fun (a'20976 : (String → DamlLF.M String)) =>
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_5»
                                  fun (a'20973 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                  (DamlLF.bindM
                                    (DamlLF.bindM
                                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_6»
                                      fun (a'20971 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                      (DamlLF.bindM
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                              fun (g'20952 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                              (g'20952 String))
                                            fun (g'20953 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                            (g'20953 String))
                                          fun (a'20967 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_2»
                                              fun (a'20954 : (Int → DamlLF.M (String → DamlLF.M String))) =>
                                              (a'20954 «b2ᵥ»))
                                            fun (a'20968 : (String → DamlLF.M String)) =>
                                            (DamlLF.bindM
                                              (DamlLF.bindM
                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_5»
                                                fun (a'20965 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                (DamlLF.bindM
                                                  (DamlLF.bindM
                                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_4»
                                                    fun (a'20963 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                    (DamlLF.bindM
                                                      (DamlLF.bindM
                                                        (DamlLF.bindM
                                                          (DamlLF.bindM
                                                            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                            fun (g'20955 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                            (g'20955 String))
                                                          fun (g'20956 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                          (g'20956 String))
                                                        fun (a'20959 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                        (DamlLF.bindM
                                                          (DamlLF.bindM
                                                            (DamlLF.bindM
                                                              ((DamlLF.LFStruct.S13.m_showsPrec «$$dShowᵥ») ())
                                                              fun (f'20957 : (Int → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey) → DamlLF.M (String → DamlLF.M String)))) =>
                                                              (f'20957 (0 : Int)))
                                                            fun (f'20958 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey) → DamlLF.M (String → DamlLF.M String))) =>
                                                            (f'20958 «b3ᵥ»))
                                                          fun (a'20960 : (String → DamlLF.M String)) =>
                                                          (DamlLF.bindM
                                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$cshowsPrec9_3»
                                                            fun (a'20961 : (String → DamlLF.M String)) =>
                                                            (DamlLF.bindM
                                                              (a'20959 a'20960)
                                                              fun (f'20962 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                              (f'20962 a'20961)))))
                                                      fun (a'20964 : (String → DamlLF.M String)) =>
                                                      (a'20963 a'20964)))
                                                  fun (a'20966 : (String → DamlLF.M String)) =>
                                                  (a'20965 a'20966)))
                                              fun (a'20969 : (String → DamlLF.M String)) =>
                                              (DamlLF.bindM
                                                (a'20967 a'20968)
                                                fun (f'20970 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                (f'20970 a'20969)))))
                                        fun (a'20972 : (String → DamlLF.M String)) =>
                                        (a'20971 a'20972)))
                                    fun (a'20974 : (String → DamlLF.M String)) =>
                                    (a'20973 a'20974)))
                                fun (a'20977 : (String → DamlLF.M String)) =>
                                (DamlLF.bindM
                                  (a'20975 a'20976)
                                  fun (f'20978 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                  (f'20978 a'20977)))))
                          fun (a'20980 : (String → DamlLF.M String)) =>
                          (a'20979 a'20980)))
                      fun (a'20982 : (String → DamlLF.M String)) =>
                      (a'20981 a'20982)))
                  fun (a'20984 : (String → DamlLF.M String)) =>
                  (DamlLF.bindM
                    (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showParen a'20983)
                    fun (f'20985 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                    (f'20985 a'20984))))))))))))

mutual
/-- Daml-LF value Wormhole.Core.State:$$cshowList9 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList9» (fuel : Nat) : DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys)
      fun (a'20986 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowAttachGuardianPublicKeys» fuel)
        fun (a'20987 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys)) =>
        (a'20986 a'20987)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$fShowAttachGuardianPublicKeys -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowAttachGuardianPublicKeys» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow9» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowList9» fuel)) (fun («_ᵥ» : Unit) =>
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshowsPrec9») : (DamlLF.LFStruct.S13 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M String)) (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M (String → DamlLF.M String)))))))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.State:$$cshow9 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cshow9» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys)
      fun (a'20988 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M String))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fShowAttachGuardianPublicKeys» fuel)
        fun (a'20989 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys)) =>
        (a'20988 a'20989)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.State:$$dEq -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$dEq» : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEq$u005b$u005d» DamlLF.defaultFuel)
      fun (p'20990 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List a))))) =>
      (p'20990 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress))
    fun (a'20991 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress)))) =>
    (DamlLF.bindM
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fEqGuardianAddress» DamlLF.defaultFuel)
      fun (a'20992 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress)) =>
      (a'20991 a'20992)))

/-- Daml-LF value Wormhole.Core.State:$$dEq1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$dEq1» : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option DamlLF.Timestamp)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$fEqOptional» DamlLF.defaultFuel)
      fun (p'20993 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option a))))) =>
      (p'20993 DamlLF.Timestamp))
    fun (a'20994 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Timestamp) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option DamlLF.Timestamp)))) =>
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fEqTime» DamlLF.defaultFuel)
      fun (a'20995 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Timestamp)) =>
      (a'20994 a'20995)))

/-- Daml-LF value Wormhole.Core.State:$$dEq2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$dEq2» : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option DamlLF.Timestamp)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$fEqOptional» DamlLF.defaultFuel)
      fun (p'20996 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option a))))) =>
      (p'20996 DamlLF.Timestamp))
    fun (a'20997 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Timestamp) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option DamlLF.Timestamp)))) =>
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fEqTime» DamlLF.defaultFuel)
      fun (a'20998 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Timestamp)) =>
      (a'20997 a'20998)))

/-- Daml-LF value Wormhole.Core.State:$$dEq3 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$dEq3» : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$fEqOptional» DamlLF.defaultFuel)
      fun (p'20999 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option a))))) =>
      (p'20999 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet))
    fun (a'21000 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)))) =>
    (DamlLF.bindM
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.«$$fEqGuardianSet» DamlLF.defaultFuel)
      fun (a'21001 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) =>
      (a'21000 a'21001)))

/-- Daml-LF value Wormhole.Core.State:$$dEq4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$dEq4» : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.«$$fEqMap» DamlLF.defaultFuel)
      fun (p'21002 : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq v) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (DamlLF.GenMap k v))))))) =>
      (DamlLF.bindM
        (p'21002 Int)
        fun (g'21003 : (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord Int) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq v) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (DamlLF.GenMap Int v)))))) =>
        (g'21003 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)))
    fun (a'21004 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord Int) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet))))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fOrdInt» DamlLF.defaultFuel)
      fun (a'21005 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord Int)) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.«$$fEqGuardianSet» DamlLF.defaultFuel)
        fun (a'21006 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) =>
        (DamlLF.bindM
          (a'21004 a'21005)
          fun (f'21007 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)))) =>
          (f'21007 a'21006)))))

/-- Daml-LF value Wormhole.Core.State:$$dEq5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$dEq5» : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List Int)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEq$u005b$u005d» DamlLF.defaultFuel)
      fun (p'21008 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List a))))) =>
      (p'21008 Int))
    fun (a'21009 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq Int) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List Int)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEqInt» DamlLF.defaultFuel)
      fun (a'21010 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq Int)) =>
      (a'21009 a'21010)))

/-- Daml-LF value Wormhole.Core.State:$$dEq6 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$dEq6» : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option Int)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$fEqOptional» DamlLF.defaultFuel)
      fun (p'21011 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option a))))) =>
      (p'21011 Int))
    fun (a'21012 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq Int) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (Option Int)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEqInt» DamlLF.defaultFuel)
      fun (a'21013 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq Int)) =>
      (a'21012 a'21013)))

/-- Daml-LF value Wormhole.Core.State:$$dEq7 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$dEq7» : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List Int)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEq$u005b$u005d» DamlLF.defaultFuel)
      fun (p'21014 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List a))))) =>
      (p'21014 Int))
    fun (a'21015 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq Int) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List Int)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEqInt» DamlLF.defaultFuel)
      fun (a'21016 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq Int)) =>
      (a'21015 a'21016)))

mutual
/-- Daml-LF value DA.Map:$$c$u003c$$ -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.«$$c$u003c$$» (fuel : Nat) : DamlLF.M (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.GenMap k b) → DamlLF.M (DamlLF.GenMap k a))))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (k : Type) [DamlLF.DamlType k] =>
      (DamlLF.pureM (fun («$$dOrdᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k)) =>
        (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
          (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$$dm$u003c$$» (DamlLF.GenMap k) (fun _ _ => inferInstance))
                fun (a'21019 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor (DamlLF.GenMap k)) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.GenMap k b) → DamlLF.M (DamlLF.GenMap k a))))))) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.«$$fFunctorMap» fuel)
                      fun (p'21017 : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor (DamlLF.GenMap k))))) =>
                      (p'21017 k))
                    fun (a'21018 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor (DamlLF.GenMap k)))) =>
                    (a'21018 «$$dOrdᵥ»))
                  fun (a'21020 : (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor (DamlLF.GenMap k))) =>
                  (a'21019 a'21020)))
              fun (p'21021 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.GenMap k b) → DamlLF.M (DamlLF.GenMap k a)))))) =>
              (DamlLF.bindM
                (p'21021 a)
                fun (g'21022 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.GenMap k b) → DamlLF.M (DamlLF.GenMap k a))))) =>
                (g'21022 b)))))))))))
termination_by structural fuel
/-- Daml-LF value DA.Map:$$fFunctorMap -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.«$$fFunctorMap» (fuel : Nat) : DamlLF.M (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor (DamlLF.GenMap k)))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (k : Type) [DamlLF.DamlType k] =>
      (DamlLF.pureM (fun («$$dOrdᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k)) =>
        (DamlLF.pureM (DamlLF.LFStruct.S595.mk (fun («_ᵥ» : Unit) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.«$$c$u003c$$» fuel)
              fun (p'21024 : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.GenMap k b) → DamlLF.M (DamlLF.GenMap k a)))))))) =>
              (p'21024 k))
            fun (a'21025 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.GenMap k b) → DamlLF.M (DamlLF.GenMap k a))))))) =>
            (a'21025 «$$dOrdᵥ»))) (fun («_ᵥ» : Unit) =>
          (DamlLF.bindM
            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.«$$cfmap» k)
            fun (a'21023 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((DamlLF.GenMap k a) → DamlLF.M (DamlLF.GenMap k b))))))) =>
            (a'21023 «$$dOrdᵥ»))) : (DamlLF.LFStruct.S595 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.GenMap k b) → DamlLF.M (DamlLF.GenMap k a)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((DamlLF.GenMap k a) → DamlLF.M (DamlLF.GenMap k b)))))))))))))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.State:$$dFunctor -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$dFunctor» : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor (DamlLF.GenMap Int)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.«$$fFunctorMap» DamlLF.defaultFuel)
      fun (p'21026 : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor (DamlLF.GenMap k))))) =>
      (p'21026 Int))
    fun (a'21027 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord Int) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor (DamlLF.GenMap Int)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fOrdInt» DamlLF.defaultFuel)
      fun (a'21028 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord Int)) =>
      (a'21027 a'21028)))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022amount$u0022FeeWithdrawalAuthorizationInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022amount$u0022FeeWithdrawalAuthorizationInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S154 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.amount «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022chainId$u0022CoreStateInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022chainId$u0022CoreStateInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S497 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022claimFee$u0022ReplayRootRegistryInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022claimFee$u0022ReplayRootRegistryInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S498 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.claimFee «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022claimedRootsNodeCid$u0022ClaimGuardianGovernanceReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022claimedRootsNodeCid$u0022ClaimGuardianGovernanceReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S499 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.claimedRootsNodeCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022claimedRootsNodeCid$u0022ClaimReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022claimedRootsNodeCid$u0022ClaimReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S499 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.claimedRootsNodeCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022claimedRootsNodeCid$u0022ReplayRootClaimContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022claimedRootsNodeCid$u0022ReplayRootClaimContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S499 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.claimedRootsNodeCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022consistencyLevel$u0022PublishMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022consistencyLevel$u0022PublishMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S500 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.consistencyLevel «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022consistencyLevel$u0022WormholeMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022consistencyLevel$u0022WormholeMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S500 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.consistencyLevel «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022consumer$u0022ClaimReplayRootParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022consumer$u0022ClaimReplayRootParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S261 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.consumer «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022consumer$u0022ReplayRootClaimParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022consumer$u0022ReplayRootClaimParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S261 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.consumer «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022consumer$u0022VerifyAndConsumeVAAParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022consumer$u0022VerifyAndConsumeVAAParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S261 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.consumer «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022coreStateCid$u0022ClaimGuardianGovernanceReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022coreStateCid$u0022ClaimGuardianGovernanceReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.coreStateCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022coreStateCid$u0022ClaimReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022coreStateCid$u0022ClaimReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.coreStateCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022coreStateCid$u0022GovernanceSubmissionContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022coreStateCid$u0022GovernanceSubmissionContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.coreStateCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022coreStateCid$u0022PublishMessageContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022coreStateCid$u0022PublishMessageContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.coreStateCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022coreStateCid$u0022RegisterEmitterContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022coreStateCid$u0022RegisterEmitterContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.coreStateCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022coreStateCid$u0022ReplayRootClaimContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022coreStateCid$u0022ReplayRootClaimContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.coreStateCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022emitterAddress$u0022EmitterEmitterAddress -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022emitterAddress$u0022EmitterEmitterAddress» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S502 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterAddress «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022emitterAddressToRetire$u0022RetireEmitterEmitterAddress -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022emitterAddressToRetire$u0022RetireEmitterEmitterAddress» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S503 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter.emitterAddressToRetire «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022emitterId$u0022EmitterInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022emitterId$u0022EmitterInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S504 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterId «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022emitterId$u0022WormholeMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022emitterId$u0022WormholeMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S504 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.emitterId «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022encodedVAA$u0022ParseAndVerifyVAAEncodedVaa -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022encodedVAA$u0022ParseAndVerifyVAAEncodedVaa» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S505 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.encodedVAA «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022encodedVAA$u0022SubmitGovernanceVAAEncodedVaa -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022encodedVAA$u0022SubmitGovernanceVAAEncodedVaa» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S505 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.encodedVAA «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022encodedVAA$u0022VerifyAndConsumeGuardianGovernanceVAAEncodedVaa -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022encodedVAA$u0022VerifyAndConsumeGuardianGovernanceVAAEncodedVaa» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S505 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.encodedVAA «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022encodedVAA$u0022VerifyAndConsumeVAAEncodedVaa -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022encodedVAA$u0022VerifyAndConsumeVAAEncodedVaa» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S505 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.encodedVAA «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022expectedGuardianGovernance$u0022ClaimGuardianGovernanceReplayRootParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022expectedGuardianGovernance$u0022ClaimGuardianGovernanceReplayRootParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S506 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.expectedGuardianGovernance «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022expectedGuardianGovernance$u0022ClaimReplayRootParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022expectedGuardianGovernance$u0022ClaimReplayRootParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S506 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.expectedGuardianGovernance «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022expectedGuardianGovernance$u0022RegisterEmitterParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022expectedGuardianGovernance$u0022RegisterEmitterParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S506 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.expectedGuardianGovernance «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022expectedGuardianGovernance$u0022ReplayRootClaimParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022expectedGuardianGovernance$u0022ReplayRootClaimParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S506 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.expectedGuardianGovernance «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022fee$u0022ChargeFeeInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022fee$u0022ChargeFeeInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S156 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.fee «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022feeAllocation$u0022ChargeFeeOptional -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022feeAllocation$u0022ChargeFeeOptional» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.feeAllocation «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022feeAllocation$u0022ChargeMessageFeeOptional -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022feeAllocation$u0022ChargeMessageFeeOptional» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.feeAllocation «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022feeAllocation$u0022ClaimGuardianGovernanceReplayRoot$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022feeAllocation$u0022ClaimGuardianGovernanceReplayRoot$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.feeAllocation «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022feeAllocation$u0022ClaimReplayRoot$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022feeAllocation$u0022ClaimReplayRoot$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.feeAllocation «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022feeAllocation$u0022PublishMessageOptional -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022feeAllocation$u0022PublishMessageOptional» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.feeAllocation «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022feeAllocation$u0022RegisterEmitter$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022feeAllocation$u0022RegisterEmitter$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.feeAllocation «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022feeAllocation$u0022ReplayRootClaim$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022feeAllocation$u0022ReplayRootClaim$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.feeAllocation «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022feeInstrument$u0022CoreStateInstrumentId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022feeInstrument$u0022CoreStateInstrumentId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S508 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022feeRecipient$u0022CoreStateParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022feeRecipient$u0022CoreStateParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S115 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022feeWithdrawal$u0022GovernanceOutcomeOptional -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022feeWithdrawal$u0022GovernanceOutcomeOptional» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S509 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.feeWithdrawal «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022genesisGuardianSetIndex$u0022CoreStateInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022genesisGuardianSetIndex$u0022CoreStateInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S510 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022governanceChainId$u0022CoreStateInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022governanceChainId$u0022CoreStateInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S511 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022governanceContract$u0022CoreStateEmitterAddress -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022governanceContract$u0022CoreStateEmitterAddress» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S512 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022governanceReplayNodeCid$u0022SubmitGovernanceVAAContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022governanceReplayNodeCid$u0022SubmitGovernanceVAAContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S513 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.governanceReplayNodeCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022guardianGovernance$u0022CoreStateParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022guardianGovernance$u0022CoreStateParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S116 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022guardianGovernance$u0022EmitterParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022guardianGovernance$u0022EmitterParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S116 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.guardianGovernance «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022guardianGovernance$u0022EmitterRegistryParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022guardianGovernance$u0022EmitterRegistryParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S116 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.guardianGovernance «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022guardianGovernance$u0022FeeWithdrawalAuthorizationParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022guardianGovernance$u0022FeeWithdrawalAuthorizationParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S116 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.guardianGovernance «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022guardianGovernance$u0022ReplayRootRegistryParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022guardianGovernance$u0022ReplayRootRegistryParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S116 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.guardianGovernance «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022guardianPublicKeys$u0022AttachGuardianPublicKeys$u005b$u005d -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022guardianPublicKeys$u0022AttachGuardianPublicKeys$u005b$u005d» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S514 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.guardianPublicKeys «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022guardianSetIndex$u0022CoreStateInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022guardianSetIndex$u0022CoreStateInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S291 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022guardianSetIndex$u0022RegenesisGuardianSetsInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022guardianSetIndex$u0022RegenesisGuardianSetsInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S291 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSetIndex «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022guardianSets$u0022CoreStateMap -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022guardianSets$u0022CoreStateMap» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S515 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022guardianSets$u0022RegenesisGuardianSetsMap -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022guardianSets$u0022RegenesisGuardianSetsMap» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S515 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSets «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets → DamlLF.M (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022messageFee$u0022CoreStateInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022messageFee$u0022CoreStateInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S516 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022messageFeeGovernanceTimestampSeconds$u0022CoreStateOptional -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022messageFeeGovernanceTimestampSeconds$u0022CoreStateOptional» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S517 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState (Option Int)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (Option Int)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022namespace$u0022ClaimGuardianGovernanceReplayRootText -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022namespace$u0022ClaimGuardianGovernanceReplayRootText» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S265 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot String) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.«namespace» «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M String))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022namespace$u0022ClaimReplayRootText -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022namespace$u0022ClaimReplayRootText» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S265 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot String) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.«namespace» «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M String))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022namespace$u0022ReplayRootClaimText -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022namespace$u0022ReplayRootClaimText» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S265 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim String) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.«namespace» «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M String))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022namespace$u0022VerifyAndConsumeGuardianGovernanceVAAText -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022namespace$u0022VerifyAndConsumeGuardianGovernanceVAAText» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S265 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA String) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.«namespace» «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M String))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022namespace$u0022VerifyAndConsumeVAAText -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022namespace$u0022VerifyAndConsumeVAAText» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S265 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA String) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.«namespace» «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M String))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022newClaimFee$u0022SetClaimFeeInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022newClaimFee$u0022SetClaimFeeInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S518 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee.newClaimFee «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022newOnboardingFeeAdmin$u0022ReplaceEmitterRegistryFeeAdminParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022newOnboardingFeeAdmin$u0022ReplaceEmitterRegistryFeeAdminParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S519 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin.newOnboardingFeeAdmin «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022newOnboardingFeeAdmin$u0022ReplaceReplayRootRegistryFeeAdminParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022newOnboardingFeeAdmin$u0022ReplaceReplayRootRegistryFeeAdminParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S519 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin.newOnboardingFeeAdmin «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022newRegistrationFee$u0022SetRegistrationFeeInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022newRegistrationFee$u0022SetRegistrationFeeInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S520 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee.newRegistrationFee «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022nextId$u0022EmitterRegistryInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022nextId$u0022EmitterRegistryInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S521 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.nextId «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022nonce$u0022PublishMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022nonce$u0022PublishMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S522 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.nonce «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022nonce$u0022WormholeMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022nonce$u0022WormholeMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S522 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.nonce «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022onboardingFeeAdmin$u0022EmitterRegistryParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022onboardingFeeAdmin$u0022EmitterRegistryParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S293 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.onboardingFeeAdmin «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022onboardingFeeAdmin$u0022ReplayRootRegistryParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022onboardingFeeAdmin$u0022ReplayRootRegistryParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S293 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.onboardingFeeAdmin «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022owner$u0022EmitterParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022owner$u0022EmitterParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S523 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.owner «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022owner$u0022WormholeMessageParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022owner$u0022WormholeMessageParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S523 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.owner «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022payer$u0022ChargeFeeParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022payer$u0022ChargeFeeParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.payer «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022payer$u0022ChargeMessageFeeParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022payer$u0022ChargeMessageFeeParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.payer «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022payer$u0022ClaimGuardianGovernanceReplayRootParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022payer$u0022ClaimGuardianGovernanceReplayRootParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.payer «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022payer$u0022ClaimReplayRootParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022payer$u0022ClaimReplayRootParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.payer «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022payer$u0022PublishMessageParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022payer$u0022PublishMessageParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payer «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022payer$u0022RegisterEmitterParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022payer$u0022RegisterEmitterParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.payer «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022payer$u0022ReplayRootClaimParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022payer$u0022ReplayRootClaimParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.payer «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022payload$u0022PublishMessageMessagePayload -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022payload$u0022PublishMessageMessagePayload» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S524 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payload «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022payload$u0022WormholeMessageMessagePayload -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022payload$u0022WormholeMessageMessagePayload» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S524 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.payload «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022reader$u0022GetGuardianGovernanceParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022reader$u0022GetGuardianGovernanceParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S525 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance.reader «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022recipient$u0022FeeWithdrawalAuthorizationUniversalAddress -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022recipient$u0022FeeWithdrawalAuthorizationUniversalAddress» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S160 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.recipient «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022recordingNodeCid$u0022GovernanceSubmissionContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022recordingNodeCid$u0022GovernanceSubmissionContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S526 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.recordingNodeCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022registrar$u0022WormholeMessageParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022registrar$u0022WormholeMessageParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S527 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.registrar «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022registrationFee$u0022EmitterRegistryInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022registrationFee$u0022EmitterRegistryInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S528 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.registrationFee «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022replayNodeCid$u0022VerifyAndConsumeGuardianGovernanceVAAContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022replayNodeCid$u0022VerifyAndConsumeGuardianGovernanceVAAContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S529 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.replayNodeCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022replayNodeCid$u0022VerifyAndConsumeVAAContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022replayNodeCid$u0022VerifyAndConsumeVAAContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S529 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.replayNodeCid «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode)))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022requester$u0022RegisterEmitterParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022requester$u0022RegisterEmitterParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S530 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.requester «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022sequence$u0022EmitterInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022sequence$u0022EmitterInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S531 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.sequence «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022sequence$u0022WormholeMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022sequence$u0022WormholeMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S531 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.sequence «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022submitter$u0022AttachGuardianPublicKeysParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022submitter$u0022AttachGuardianPublicKeysParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S532 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.submitter «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022submitter$u0022SubmitGovernanceVAAParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022submitter$u0022SubmitGovernanceVAAParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S532 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.submitter «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022successor$u0022GovernanceOutcomeCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022successor$u0022GovernanceOutcomeCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S533 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.successor «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022targetGuardianSetIndex$u0022AttachGuardianPublicKeysInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022targetGuardianSetIndex$u0022AttachGuardianPublicKeysInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S534 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.targetGuardianSetIndex «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022vaaDigest$u0022GovernanceOutcomeVaaDigest -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022vaaDigest$u0022GovernanceOutcomeVaaDigest» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S535 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.vaaDigest «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022vaaHash$u0022FeeWithdrawalAuthorizationVaaDigest -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022vaaHash$u0022FeeWithdrawalAuthorizationVaaDigest» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S536 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.vaaHash «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest))))

/-- Daml-LF value Wormhole.Core.State:$$fGetField$u0022verifier$u0022ParseAndVerifyVAAParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fGetField$u0022verifier$u0022ParseAndVerifyVAAParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S537 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA DamlLF.Party) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.verifier «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA → DamlLF.M DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.State:$$fHasArchiveCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasArchiveCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasArchive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S605.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$carchive»)) : (DamlLF.LFStruct.S605 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (DamlLF.Update Unit)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasArchiveEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasArchiveEmitter» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasArchive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) :=
  (DamlLF.LFStruct.S605.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$carchive4»)) : (DamlLF.LFStruct.S605 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M (DamlLF.Update Unit)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasArchiveEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasArchiveEmitterRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasArchive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) :=
  (DamlLF.LFStruct.S605.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$carchive2»)) : (DamlLF.LFStruct.S605 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (DamlLF.Update Unit)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasArchiveFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasArchiveFeeWithdrawalAuthorization» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasArchive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) :=
  (DamlLF.LFStruct.S605.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$carchive1»)) : (DamlLF.LFStruct.S605 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) → DamlLF.M (DamlLF.Update Unit)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasArchiveReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasArchiveReplayRootRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasArchive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) :=
  (DamlLF.LFStruct.S605.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$carchive3»)) : (DamlLF.LFStruct.S605 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (DamlLF.Update Unit)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasCreateCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasCreateCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasCreate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S598.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.«$create» «thisᵥ»))))) : (DamlLF.LFStruct.S598 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasCreateEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasCreateEmitter» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasCreate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) :=
  (DamlLF.LFStruct.S598.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
      (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.«$create» «thisᵥ»))))) : (DamlLF.LFStruct.S598 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasCreateEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasCreateEmitterRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasCreate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) :=
  (DamlLF.LFStruct.S598.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
      (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.«$create» «thisᵥ»))))) : (DamlLF.LFStruct.S598 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasCreateFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasCreateFeeWithdrawalAuthorization» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasCreate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) :=
  (DamlLF.LFStruct.S598.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
      (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.«$create» «thisᵥ»))))) : (DamlLF.LFStruct.S598 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasCreateReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasCreateReplayRootRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasCreate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) :=
  (DamlLF.LFStruct.S598.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) =>
      (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.«$create» «thisᵥ»))))) : (DamlLF.LFStruct.S598 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasEnsureCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasEnsureCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasEnsure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S606.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$censure4»)) : (DamlLF.LFStruct.S606 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M Bool))))

/-- Daml-LF value Wormhole.Core.State:$$fHasEnsureEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasEnsureEmitter» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasEnsure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) :=
  (DamlLF.LFStruct.S606.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$censure3»)) : (DamlLF.LFStruct.S606 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M Bool))))

/-- Daml-LF value Wormhole.Core.State:$$fHasEnsureEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasEnsureEmitterRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasEnsure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) :=
  (DamlLF.LFStruct.S606.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$censure2»)) : (DamlLF.LFStruct.S606 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M Bool))))

/-- Daml-LF value Wormhole.Core.State:$$fHasEnsureFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasEnsureFeeWithdrawalAuthorization» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasEnsure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) :=
  (DamlLF.LFStruct.S606.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$censure»)) : (DamlLF.LFStruct.S606 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M Bool))))

/-- Daml-LF value Wormhole.Core.State:$$fHasEnsureReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasEnsureReplayRootRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasEnsure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) :=
  (DamlLF.LFStruct.S606.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$censure1»)) : (DamlLF.LFStruct.S606 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M Bool))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseCoreStateArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseCoreStateArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.«$choice_Archive».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseCoreStateAttachGuardianPublicKeysContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseCoreStateAttachGuardianPublicKeysContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.«$choice_AttachGuardianPublicKeys».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseCoreStateChargeFeeParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseCoreStateChargeFeeParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee DamlLF.Party) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.«$choice_ChargeFee».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M (DamlLF.Update DamlLF.Party))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseCoreStateChargeMessageFeeParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseCoreStateChargeMessageFeeParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee DamlLF.Party) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.«$choice_ChargeMessageFee».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M (DamlLF.Update DamlLF.Party))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseCoreStateGetGuardianGovernanceParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseCoreStateGetGuardianGovernanceParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance DamlLF.Party) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.«$choice_GetGuardianGovernance».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance → DamlLF.M (DamlLF.Update DamlLF.Party))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseCoreStateParseAndVerifyVAAVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseCoreStateParseAndVerifyVAAVAA» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.«$choice_ParseAndVerifyVAA».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseCoreStateSubmitGovernanceVAAGovernanceSubmission -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseCoreStateSubmitGovernanceVAAGovernanceSubmission» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.«$choice_SubmitGovernanceVAA».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseCoreStateVerifyAndConsumeGuardianGovernanceVAA$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseCoreStateVerifyAndConsumeGuardianGovernanceVAA$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode))) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.«$choice_VerifyAndConsumeGuardianGovernanceVAA».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M (DamlLF.Update (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode))))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseCoreStateVerifyAndConsumeVAA$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseCoreStateVerifyAndConsumeVAA$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode))) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.«$choice_VerifyAndConsumeVAA».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M (DamlLF.Update (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode))))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseEmitterArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseEmitterArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.«$choice_Archive».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseEmitterPublishMessage$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseEmitterPublishMessage$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage)) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.«$choice_PublishMessage».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M (DamlLF.Update (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseEmitterRegistryArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseEmitterRegistryArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.«$choice_Archive».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseEmitterRegistryRegisterEmitter$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseEmitterRegistryRegisterEmitter$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter))) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.«$choice_RegisterEmitter».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M (DamlLF.Update (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter))))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseEmitterRegistryReplaceEmitterRegistryFeeAdminContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseEmitterRegistryReplaceEmitterRegistryFeeAdminContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.«$choice_ReplaceEmitterRegistryFeeAdmin».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseEmitterRegistrySetRegistrationFeeContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseEmitterRegistrySetRegistrationFeeContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.«$choice_SetRegistrationFee».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseEmitterRetireEmitter$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseEmitterRetireEmitter$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter Unit) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.«$choice_RetireEmitter».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter → DamlLF.M (DamlLF.Update Unit))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseFeeWithdrawalAuthorizationArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseFeeWithdrawalAuthorizationArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.«$choice_Archive».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseReplayRootRegistryArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseReplayRootRegistryArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.«$choice_Archive».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseReplayRootRegistryClaimGuardianGovernanceReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseReplayRootRegistryClaimGuardianGovernanceReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.«$choice_ClaimGuardianGovernanceReplayRoot».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseReplayRootRegistryClaimReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseReplayRootRegistryClaimReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode)) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.«$choice_ClaimReplayRoot».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseReplayRootRegistryReplaceReplayRootRegistryFeeAdminContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseReplayRootRegistryReplaceReplayRootRegistryFeeAdminContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.«$choice_ReplaceReplayRootRegistryFeeAdmin».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasExerciseReplayRootRegistrySetClaimFeeContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasExerciseReplayRootRegistrySetClaimFeeContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) :=
  (DamlLF.LFStruct.S599.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee) =>
        (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.«$choice_SetClaimFee».exercise «thisᵥ» «argᵥ»))))))) : (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFetchCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFetchCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFetch LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S607.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (DamlLF.Ledger.fetchTemplate "wormhole-core:Wormhole.Core.State:CoreState" «thisᵥ»))))) : (DamlLF.LFStruct.S607 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFetchEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFetchEmitter» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFetch LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) :=
  (DamlLF.LFStruct.S607.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)) =>
      (DamlLF.pureM (DamlLF.Ledger.fetchTemplate "wormhole-core:Wormhole.Core.State:Emitter" «thisᵥ»))))) : (DamlLF.LFStruct.S607 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFetchEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFetchEmitterRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFetch LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) :=
  (DamlLF.LFStruct.S607.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)) =>
      (DamlLF.pureM (DamlLF.Ledger.fetchTemplate "wormhole-core:Wormhole.Core.State:EmitterRegistry" «thisᵥ»))))) : (DamlLF.LFStruct.S607 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFetchFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFetchFeeWithdrawalAuthorization» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFetch LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) :=
  (DamlLF.LFStruct.S607.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)) =>
      (DamlLF.pureM (DamlLF.Ledger.fetchTemplate "wormhole-core:Wormhole.Core.State:FeeWithdrawalAuthorization" «thisᵥ»))))) : (DamlLF.LFStruct.S607 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFetchReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFetchReplayRootRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFetch LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) :=
  (DamlLF.LFStruct.S607.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) =>
      (DamlLF.pureM (DamlLF.Ledger.fetchTemplate "wormhole-core:Wormhole.Core.State:ReplayRootRegistry" «thisᵥ»))))) : (DamlLF.LFStruct.S607 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceCoreStateArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceCoreStateArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceCoreStateArchive$u0028$u0029_1»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceCoreStateAttachGuardianPublicKeysContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceCoreStateAttachGuardianPublicKeysContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceCoreStateAttachGuardianPublicKeysContractId_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceCoreStateChargeFeeParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceCoreStateChargeFeeParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee DamlLF.Party) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceCoreStateChargeFeeParty_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceCoreStateChargeMessageFeeParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceCoreStateChargeMessageFeeParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee DamlLF.Party) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceCoreStateChargeMessageFeeParty_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceCoreStateGetGuardianGovernanceParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceCoreStateGetGuardianGovernanceParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance DamlLF.Party) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceCoreStateGetGuardianGovernanceParty_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceCoreStateParseAndVerifyVAAVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceCoreStateParseAndVerifyVAAVAA» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceCoreStateParseAndVerifyVAAVAA_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceCoreStateSubmitGovernanceVAAGovernanceSubmission -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceCoreStateSubmitGovernanceVAAGovernanceSubmission» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceCoreStateSubmitGovernanceVAAGovernanceSubmission_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceCoreStateVerifyAndConsumeGuardianGovernanceVAA$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceCoreStateVerifyAndConsumeGuardianGovernanceVAA$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode))) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceCoreStateVerifyAndConsumeGuardianGovernanceVAA$u0028$u002c$u0029_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceCoreStateVerifyAndConsumeVAA$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceCoreStateVerifyAndConsumeVAA$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode))) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceCoreStateVerifyAndConsumeVAA$u0028$u002c$u0029_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceEmitterArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceEmitterArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceEmitterArchive$u0028$u0029_1»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceEmitterPublishMessage$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceEmitterPublishMessage$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage)) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceEmitterPublishMessage$u0028$u002c$u0029_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceEmitterRegistryArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceEmitterRegistryArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceEmitterRegistryArchive$u0028$u0029_1»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceEmitterRegistryRegisterEmitter$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceEmitterRegistryRegisterEmitter$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter))) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceEmitterRegistryRegisterEmitter$u0028$u002c$u0029_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceEmitterRegistryReplaceEmitterRegistryFeeAdminContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceEmitterRegistryReplaceEmitterRegistryFeeAdminContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceEmitterRegistryReplaceEmitterRegistryFeeAdminContractId_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceEmitterRegistrySetRegistrationFeeContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceEmitterRegistrySetRegistrationFeeContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceEmitterRegistrySetRegistrationFeeContractId_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceEmitterRetireEmitter$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceEmitterRetireEmitter$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter Unit) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceEmitterRetireEmitter$u0028$u0029_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceFeeWithdrawalAuthorizationArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceFeeWithdrawalAuthorizationArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceFeeWithdrawalAuthorizationArchive$u0028$u0029_1»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceReplayRootRegistryArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceReplayRootRegistryArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceReplayRootRegistryArchive$u0028$u0029_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceReplayRootRegistryClaimGuardianGovernanceReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceReplayRootRegistryClaimGuardianGovernanceReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceReplayRootRegistryClaimGuardianGovernanceReplayRootContractId_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceReplayRootRegistryClaimReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceReplayRootRegistryClaimReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode)) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceReplayRootRegistryClaimReplayRootContractId_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceReplayRootRegistryReplaceReplayRootRegistryFeeAdminContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceReplayRootRegistryReplaceReplayRootRegistryFeeAdminContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceReplayRootRegistryReplaceReplayRootRegistryFeeAdminContractId_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyChoiceReplayRootRegistrySetClaimFeeContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyChoiceReplayRootRegistrySetClaimFeeContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) :=
  (DamlLF.LFStruct.S608.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasFromAnyChoiceReplayRootRegistrySetClaimFeeContractId_2»)) : (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee)))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyTemplateCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyTemplateCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyTemplate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S609.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («anyᵥ» : DamlLF.AnyValue) =>
      (DamlLF.pureM (if «anyᵥ».typeRep == DamlLF.typeRepOf LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState then (DamlLF.DamlType.fromValue «anyᵥ».value : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) else none))))) : (DamlLF.LFStruct.S609 (Unit → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyTemplateEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyTemplateEmitter» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyTemplate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) :=
  (DamlLF.LFStruct.S609.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («anyᵥ» : DamlLF.AnyValue) =>
      (DamlLF.pureM (if «anyᵥ».typeRep == DamlLF.typeRepOf LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter then (DamlLF.DamlType.fromValue «anyᵥ».value : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) else none))))) : (DamlLF.LFStruct.S609 (Unit → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyTemplateEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyTemplateEmitterRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyTemplate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) :=
  (DamlLF.LFStruct.S609.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («anyᵥ» : DamlLF.AnyValue) =>
      (DamlLF.pureM (if «anyᵥ».typeRep == DamlLF.typeRepOf LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry then (DamlLF.DamlType.fromValue «anyᵥ».value : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) else none))))) : (DamlLF.LFStruct.S609 (Unit → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyTemplateFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyTemplateFeeWithdrawalAuthorization» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyTemplate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) :=
  (DamlLF.LFStruct.S609.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («anyᵥ» : DamlLF.AnyValue) =>
      (DamlLF.pureM (if «anyᵥ».typeRep == DamlLF.typeRepOf LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization then (DamlLF.DamlType.fromValue «anyᵥ».value : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) else none))))) : (DamlLF.LFStruct.S609 (Unit → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasFromAnyTemplateReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasFromAnyTemplateReplayRootRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyTemplate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) :=
  (DamlLF.LFStruct.S609.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («anyᵥ» : DamlLF.AnyValue) =>
      (DamlLF.pureM (if «anyᵥ».typeRep == DamlLF.typeRepOf LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry then (DamlLF.DamlType.fromValue «anyᵥ».value : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) else none))))) : (DamlLF.LFStruct.S609 (Unit → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasIsInterfaceTypeCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasIsInterfaceTypeCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Desugar.HasIsInterfaceType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S610.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$c_isInterfaceType»)) : (DamlLF.LFStruct.S610 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M Bool)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasIsInterfaceTypeEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasIsInterfaceTypeEmitter» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Desugar.HasIsInterfaceType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) :=
  (DamlLF.LFStruct.S610.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$c_isInterfaceType4»)) : (DamlLF.LFStruct.S610 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M Bool)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasIsInterfaceTypeEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasIsInterfaceTypeEmitterRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Desugar.HasIsInterfaceType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) :=
  (DamlLF.LFStruct.S610.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$c_isInterfaceType2»)) : (DamlLF.LFStruct.S610 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M Bool)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasIsInterfaceTypeFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasIsInterfaceTypeFeeWithdrawalAuthorization» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Desugar.HasIsInterfaceType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) :=
  (DamlLF.LFStruct.S610.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$c_isInterfaceType1»)) : (DamlLF.LFStruct.S610 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) → DamlLF.M Bool)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasIsInterfaceTypeReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasIsInterfaceTypeReplayRootRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Desugar.HasIsInterfaceType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) :=
  (DamlLF.LFStruct.S610.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$c_isInterfaceType3»)) : (DamlLF.LFStruct.S610 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M Bool)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasObserverCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasObserverCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasObserver LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S611.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cobserver»)) : (DamlLF.LFStruct.S611 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasObserverEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasObserverEmitter» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasObserver LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) :=
  (DamlLF.LFStruct.S611.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cobserver4»)) : (DamlLF.LFStruct.S611 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasObserverEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasObserverEmitterRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasObserver LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) :=
  (DamlLF.LFStruct.S611.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cobserver2»)) : (DamlLF.LFStruct.S611 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasObserverFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasObserverFeeWithdrawalAuthorization» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasObserver LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) :=
  (DamlLF.LFStruct.S611.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cobserver1»)) : (DamlLF.LFStruct.S611 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasObserverReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasObserverReplayRootRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasObserver LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) :=
  (DamlLF.LFStruct.S611.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$cobserver3»)) : (DamlLF.LFStruct.S611 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasSignatoryCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasSignatoryCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasSignatory LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S600.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$csignatory4»)) : (DamlLF.LFStruct.S600 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasSignatoryEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasSignatoryEmitter» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasSignatory LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) :=
  (DamlLF.LFStruct.S600.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$csignatory»)) : (DamlLF.LFStruct.S600 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasSignatoryEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasSignatoryEmitterRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasSignatory LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) :=
  (DamlLF.LFStruct.S600.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$csignatory2»)) : (DamlLF.LFStruct.S600 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasSignatoryFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasSignatoryFeeWithdrawalAuthorization» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasSignatory LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) :=
  (DamlLF.LFStruct.S600.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$csignatory3»)) : (DamlLF.LFStruct.S600 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasSignatoryReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasSignatoryReplayRootRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasSignatory LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) :=
  (DamlLF.LFStruct.S600.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$csignatory1»)) : (DamlLF.LFStruct.S600 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasTemplateTypeRepCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasTemplateTypeRepCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasTemplateTypeRep LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S612.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasTemplateTypeRepCoreState_1»)) : (DamlLF.LFStruct.S612 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M DamlLF.TypeRep)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasTemplateTypeRepEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasTemplateTypeRepEmitter» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasTemplateTypeRep LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) :=
  (DamlLF.LFStruct.S612.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasTemplateTypeRepEmitter_1»)) : (DamlLF.LFStruct.S612 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M DamlLF.TypeRep)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasTemplateTypeRepEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasTemplateTypeRepEmitterRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasTemplateTypeRep LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) :=
  (DamlLF.LFStruct.S612.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasTemplateTypeRepEmitterRegistry_1»)) : (DamlLF.LFStruct.S612 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M DamlLF.TypeRep)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasTemplateTypeRepFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasTemplateTypeRepFeeWithdrawalAuthorization» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasTemplateTypeRep LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) :=
  (DamlLF.LFStruct.S612.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasTemplateTypeRepFeeWithdrawalAuthorization_1»)) : (DamlLF.LFStruct.S612 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) → DamlLF.M DamlLF.TypeRep)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasTemplateTypeRepReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasTemplateTypeRepReplayRootRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasTemplateTypeRep LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) :=
  (DamlLF.LFStruct.S612.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasTemplateTypeRepReplayRootRegistry_1»)) : (DamlLF.LFStruct.S612 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M DamlLF.TypeRep)))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceCoreStateArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceCoreStateArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceCoreStateArchive$u0028$u0029_1»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceCoreStateAttachGuardianPublicKeysContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceCoreStateAttachGuardianPublicKeysContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceCoreStateAttachGuardianPublicKeysContractId_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceCoreStateChargeFeeParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceCoreStateChargeFeeParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee DamlLF.Party) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceCoreStateChargeFeeParty_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceCoreStateChargeMessageFeeParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceCoreStateChargeMessageFeeParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee DamlLF.Party) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceCoreStateChargeMessageFeeParty_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceCoreStateGetGuardianGovernanceParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceCoreStateGetGuardianGovernanceParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance DamlLF.Party) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceCoreStateGetGuardianGovernanceParty_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceCoreStateParseAndVerifyVAAVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceCoreStateParseAndVerifyVAAVAA» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceCoreStateParseAndVerifyVAAVAA_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceCoreStateSubmitGovernanceVAAGovernanceSubmission -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceCoreStateSubmitGovernanceVAAGovernanceSubmission» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceCoreStateSubmitGovernanceVAAGovernanceSubmission_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceCoreStateVerifyAndConsumeGuardianGovernanceVAA$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceCoreStateVerifyAndConsumeGuardianGovernanceVAA$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode))) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceCoreStateVerifyAndConsumeGuardianGovernanceVAA$u0028$u002c$u0029_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceCoreStateVerifyAndConsumeVAA$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceCoreStateVerifyAndConsumeVAA$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode))) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceCoreStateVerifyAndConsumeVAA$u0028$u002c$u0029_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceEmitterArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceEmitterArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceEmitterArchive$u0028$u0029_1»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceEmitterPublishMessage$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceEmitterPublishMessage$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage)) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceEmitterPublishMessage$u0028$u002c$u0029_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceEmitterRegistryArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceEmitterRegistryArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceEmitterRegistryArchive$u0028$u0029_1»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceEmitterRegistryRegisterEmitter$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceEmitterRegistryRegisterEmitter$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter))) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceEmitterRegistryRegisterEmitter$u0028$u002c$u0029_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceEmitterRegistryReplaceEmitterRegistryFeeAdminContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceEmitterRegistryReplaceEmitterRegistryFeeAdminContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceEmitterRegistryReplaceEmitterRegistryFeeAdminContractId_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceEmitterRegistrySetRegistrationFeeContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceEmitterRegistrySetRegistrationFeeContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceEmitterRegistrySetRegistrationFeeContractId_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceEmitterRetireEmitter$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceEmitterRetireEmitter$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter Unit) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceEmitterRetireEmitter$u0028$u0029_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceFeeWithdrawalAuthorizationArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceFeeWithdrawalAuthorizationArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceFeeWithdrawalAuthorizationArchive$u0028$u0029_1»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceReplayRootRegistryArchive$u0028$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceReplayRootRegistryArchive$u0028$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive Unit) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceReplayRootRegistryArchive$u0028$u0029_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceReplayRootRegistryClaimGuardianGovernanceReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceReplayRootRegistryClaimGuardianGovernanceReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceReplayRootRegistryClaimGuardianGovernanceReplayRootContractId_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceReplayRootRegistryClaimReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceReplayRootRegistryClaimReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode)) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceReplayRootRegistryClaimReplayRootContractId_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceReplayRootRegistryReplaceReplayRootRegistryFeeAdminContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceReplayRootRegistryReplaceReplayRootRegistryFeeAdminContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceReplayRootRegistryReplaceReplayRootRegistryFeeAdminContractId_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyChoiceReplayRootRegistrySetClaimFeeContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyChoiceReplayRootRegistrySetClaimFeeContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)) :=
  (DamlLF.LFStruct.S613.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_$$fHasToAnyChoiceReplayRootRegistrySetClaimFeeContractId_2»)) : (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee → DamlLF.M DamlLF.AnyValue))))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyTemplateCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyTemplateCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyTemplate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S614.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («templateᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.bindM (DamlLF.DamlType.toValue «templateᵥ») fun encoded => DamlLF.pureM ({ typeRep := DamlLF.typeRepOf LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState, value := encoded } : DamlLF.AnyValue))))) : (DamlLF.LFStruct.S614 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M DamlLF.AnyValue))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyTemplateEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyTemplateEmitter» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyTemplate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) :=
  (DamlLF.LFStruct.S614.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («templateᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
      (DamlLF.bindM (DamlLF.DamlType.toValue «templateᵥ») fun encoded => DamlLF.pureM ({ typeRep := DamlLF.typeRepOf LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter, value := encoded } : DamlLF.AnyValue))))) : (DamlLF.LFStruct.S614 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M DamlLF.AnyValue))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyTemplateEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyTemplateEmitterRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyTemplate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) :=
  (DamlLF.LFStruct.S614.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («templateᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
      (DamlLF.bindM (DamlLF.DamlType.toValue «templateᵥ») fun encoded => DamlLF.pureM ({ typeRep := DamlLF.typeRepOf LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry, value := encoded } : DamlLF.AnyValue))))) : (DamlLF.LFStruct.S614 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M DamlLF.AnyValue))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyTemplateFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyTemplateFeeWithdrawalAuthorization» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyTemplate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) :=
  (DamlLF.LFStruct.S614.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («templateᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
      (DamlLF.bindM (DamlLF.DamlType.toValue «templateᵥ») fun encoded => DamlLF.pureM ({ typeRep := DamlLF.typeRepOf LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization, value := encoded } : DamlLF.AnyValue))))) : (DamlLF.LFStruct.S614 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M DamlLF.AnyValue))))

/-- Daml-LF value Wormhole.Core.State:$$fHasToAnyTemplateReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fHasToAnyTemplateReplayRootRegistry» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyTemplate LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) :=
  (DamlLF.LFStruct.S614.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («templateᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) =>
      (DamlLF.bindM (DamlLF.DamlType.toValue «templateᵥ») fun encoded => DamlLF.pureM ({ typeRep := DamlLF.typeRepOf LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry, value := encoded } : DamlLF.AnyValue))))) : (DamlLF.LFStruct.S614 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M DamlLF.AnyValue))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022amount$u0022FeeWithdrawalAuthorizationInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022amount$u0022FeeWithdrawalAuthorizationInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S154 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.guardianGovernance «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.recipient «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.vaaHash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022chainId$u0022CoreStateInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022chainId$u0022CoreStateInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S497 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022claimFee$u0022ReplayRootRegistryInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022claimFee$u0022ReplayRootRegistryInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S498 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.onboardingFeeAdmin «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022claimedRootsNodeCid$u0022ClaimGuardianGovernanceReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022claimedRootsNodeCid$u0022ClaimGuardianGovernanceReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S499 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.expectedGuardianGovernance «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022claimedRootsNodeCid$u0022ClaimReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022claimedRootsNodeCid$u0022ClaimReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S499 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.expectedGuardianGovernance «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022claimedRootsNodeCid$u0022ReplayRootClaimContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022claimedRootsNodeCid$u0022ReplayRootClaimContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S499 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.expectedGuardianGovernance «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022consistencyLevel$u0022PublishMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022consistencyLevel$u0022PublishMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S500 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payload «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.feeAllocation «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022consistencyLevel$u0022WormholeMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022consistencyLevel$u0022WormholeMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S500 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.registrar «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.owner «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.emitterId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.nonce «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.payload «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022consumer$u0022ClaimReplayRootParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022consumer$u0022ClaimReplayRootParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S261 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022consumer$u0022ReplayRootClaimParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022consumer$u0022ReplayRootClaimParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S261 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022consumer$u0022VerifyAndConsumeVAAParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022consumer$u0022VerifyAndConsumeVAAParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S261 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.encodedVAA «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.replayNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022coreStateCid$u0022ClaimGuardianGovernanceReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022coreStateCid$u0022ClaimGuardianGovernanceReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.payer «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022coreStateCid$u0022ClaimReplayRootContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022coreStateCid$u0022ClaimReplayRootContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.payer «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022coreStateCid$u0022GovernanceSubmissionContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022coreStateCid$u0022GovernanceSubmissionContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.recordingNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022coreStateCid$u0022PublishMessageContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022coreStateCid$u0022PublishMessageContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.consistencyLevel «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.feeAllocation «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022coreStateCid$u0022RegisterEmitterContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022coreStateCid$u0022RegisterEmitterContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.requester «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.payer «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.expectedGuardianGovernance «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022coreStateCid$u0022ReplayRootClaimContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022coreStateCid$u0022ReplayRootClaimContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S501 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.payer «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022emitterAddress$u0022EmitterEmitterAddress -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022emitterAddress$u0022EmitterEmitterAddress» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S502 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.owner «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterId «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.sequence «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022emitterAddressToRetire$u0022RetireEmitterEmitterAddress -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022emitterAddressToRetire$u0022RetireEmitterEmitterAddress» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S503 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter.mk «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022emitterId$u0022EmitterInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022emitterId$u0022EmitterInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S504 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.owner «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.sequence «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022emitterId$u0022WormholeMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022emitterId$u0022WormholeMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S504 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.registrar «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.owner «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.payload «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022encodedVAA$u0022ParseAndVerifyVAAEncodedVaa -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022encodedVAA$u0022ParseAndVerifyVAAEncodedVaa» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S505 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.verifier «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022encodedVAA$u0022SubmitGovernanceVAAEncodedVaa -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022encodedVAA$u0022SubmitGovernanceVAAEncodedVaa» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S505 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.submitter «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.governanceReplayNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022encodedVAA$u0022VerifyAndConsumeGuardianGovernanceVAAEncodedVaa -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022encodedVAA$u0022VerifyAndConsumeGuardianGovernanceVAAEncodedVaa» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S505 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.replayNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022encodedVAA$u0022VerifyAndConsumeVAAEncodedVaa -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022encodedVAA$u0022VerifyAndConsumeVAAEncodedVaa» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S505 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.replayNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022expectedGuardianGovernance$u0022ClaimGuardianGovernanceReplayRootParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022expectedGuardianGovernance$u0022ClaimGuardianGovernanceReplayRootParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S506 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.feeAllocation «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022expectedGuardianGovernance$u0022ClaimReplayRootParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022expectedGuardianGovernance$u0022ClaimReplayRootParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S506 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.feeAllocation «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022expectedGuardianGovernance$u0022RegisterEmitterParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022expectedGuardianGovernance$u0022RegisterEmitterParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S506 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.requester «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.feeAllocation «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022expectedGuardianGovernance$u0022ReplayRootClaimParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022expectedGuardianGovernance$u0022ReplayRootClaimParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S506 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.feeAllocation «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022fee$u0022ChargeFeeInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022fee$u0022ChargeFeeInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S156 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.payer «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.feeAllocation «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022feeAllocation$u0022ChargeFeeOptional -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022feeAllocation$u0022ChargeFeeOptional» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.fee «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022feeAllocation$u0022ChargeMessageFeeOptional -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022feeAllocation$u0022ChargeMessageFeeOptional» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.payer «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022feeAllocation$u0022ClaimGuardianGovernanceReplayRoot$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022feeAllocation$u0022ClaimGuardianGovernanceReplayRoot$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.coreStateCid «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022feeAllocation$u0022ClaimReplayRoot$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022feeAllocation$u0022ClaimReplayRoot$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.coreStateCid «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022feeAllocation$u0022PublishMessageOptional -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022feeAllocation$u0022PublishMessageOptional» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payer «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022feeAllocation$u0022RegisterEmitter$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022feeAllocation$u0022RegisterEmitter$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.requester «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.coreStateCid «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.expectedGuardianGovernance «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022feeAllocation$u0022ReplayRootClaim$u0028$u002c$u0029 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022feeAllocation$u0022ReplayRootClaim$u0028$u002c$u0029» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S507 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.«namespace» «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.coreStateCid «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022feeInstrument$u0022CoreStateInstrumentId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022feeInstrument$u0022CoreStateInstrumentId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S508 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022feeRecipient$u0022CoreStateParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022feeRecipient$u0022CoreStateParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S115 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022feeWithdrawal$u0022GovernanceOutcomeOptional -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022feeWithdrawal$u0022GovernanceOutcomeOptional» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S509 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.successor «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.vaaDigest «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022genesisGuardianSetIndex$u0022CoreStateInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022genesisGuardianSetIndex$u0022CoreStateInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S510 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022governanceChainId$u0022CoreStateInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022governanceChainId$u0022CoreStateInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S511 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022governanceContract$u0022CoreStateEmitterAddress -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022governanceContract$u0022CoreStateEmitterAddress» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S512 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022governanceReplayNodeCid$u0022SubmitGovernanceVAAContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022governanceReplayNodeCid$u0022SubmitGovernanceVAAContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S513 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.submitter «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.encodedVAA «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022guardianGovernance$u0022CoreStateParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022guardianGovernance$u0022CoreStateParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S116 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022guardianGovernance$u0022EmitterParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022guardianGovernance$u0022EmitterParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S116 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.owner «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.sequence «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022guardianGovernance$u0022EmitterRegistryParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022guardianGovernance$u0022EmitterRegistryParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S116 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.onboardingFeeAdmin «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.registrationFee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.nextId «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022guardianGovernance$u0022FeeWithdrawalAuthorizationParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022guardianGovernance$u0022FeeWithdrawalAuthorizationParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S116 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.amount «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.recipient «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.vaaHash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022guardianGovernance$u0022ReplayRootRegistryParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022guardianGovernance$u0022ReplayRootRegistryParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S116 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.onboardingFeeAdmin «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.claimFee «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022guardianPublicKeys$u0022AttachGuardianPublicKeys$u005b$u005d -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022guardianPublicKeys$u0022AttachGuardianPublicKeys$u005b$u005d» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S514 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.submitter «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.targetGuardianSetIndex «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022guardianSetIndex$u0022CoreStateInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022guardianSetIndex$u0022CoreStateInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S291 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022guardianSetIndex$u0022RegenesisGuardianSetsInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022guardianSetIndex$u0022RegenesisGuardianSetsInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S291 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSets «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022guardianSets$u0022CoreStateMap -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022guardianSets$u0022CoreStateMap» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S515 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022guardianSets$u0022RegenesisGuardianSetsMap -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022guardianSets$u0022RegenesisGuardianSetsMap» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S515 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSetIndex «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022messageFee$u0022CoreStateInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022messageFee$u0022CoreStateInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S516 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022messageFeeGovernanceTimestampSeconds$u0022CoreStateOptional -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022messageFeeGovernanceTimestampSeconds$u0022CoreStateOptional» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S517 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState (Option Int)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (Option Int)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((Option Int) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022namespace$u0022ClaimGuardianGovernanceReplayRootText -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022namespace$u0022ClaimGuardianGovernanceReplayRootText» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S265 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot String) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : String) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (String → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022namespace$u0022ClaimReplayRootText -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022namespace$u0022ClaimReplayRootText» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S265 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot String) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : String) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.consumer «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (String → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022namespace$u0022ReplayRootClaimText -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022namespace$u0022ReplayRootClaimText» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S265 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim String) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : String) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.consumer «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (String → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022namespace$u0022VerifyAndConsumeGuardianGovernanceVAAText -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022namespace$u0022VerifyAndConsumeGuardianGovernanceVAAText» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S265 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA String) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : String) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.encodedVAA «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.replayNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (String → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022namespace$u0022VerifyAndConsumeVAAText -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022namespace$u0022VerifyAndConsumeVAAText» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S265 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA String) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : String) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.encodedVAA «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.consumer «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.replayNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (String → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022newClaimFee$u0022SetClaimFeeInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022newClaimFee$u0022SetClaimFeeInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S518 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee.mk «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022newOnboardingFeeAdmin$u0022ReplaceEmitterRegistryFeeAdminParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022newOnboardingFeeAdmin$u0022ReplaceEmitterRegistryFeeAdminParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S519 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin.mk «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022newOnboardingFeeAdmin$u0022ReplaceReplayRootRegistryFeeAdminParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022newOnboardingFeeAdmin$u0022ReplaceReplayRootRegistryFeeAdminParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S519 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin.mk «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022newRegistrationFee$u0022SetRegistrationFeeInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022newRegistrationFee$u0022SetRegistrationFeeInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S520 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee.mk «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022nextId$u0022EmitterRegistryInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022nextId$u0022EmitterRegistryInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S521 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.onboardingFeeAdmin «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.registrationFee «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022nonce$u0022PublishMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022nonce$u0022PublishMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S522 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.feeAllocation «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022nonce$u0022WormholeMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022nonce$u0022WormholeMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S522 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.registrar «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.owner «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.emitterId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.sequence «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.payload «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022onboardingFeeAdmin$u0022EmitterRegistryParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022onboardingFeeAdmin$u0022EmitterRegistryParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S293 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.guardianGovernance «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.registrationFee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.nextId «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022onboardingFeeAdmin$u0022ReplayRootRegistryParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022onboardingFeeAdmin$u0022ReplayRootRegistryParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S293 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.guardianGovernance «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.claimFee «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022owner$u0022EmitterParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022owner$u0022EmitterParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S523 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.guardianGovernance «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.sequence «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022owner$u0022WormholeMessageParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022owner$u0022WormholeMessageParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S523 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.registrar «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.emitterId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.payload «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022payer$u0022ChargeFeeParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022payer$u0022ChargeFeeParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.fee «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.feeAllocation «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022payer$u0022ChargeMessageFeeParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022payer$u0022ChargeMessageFeeParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.feeAllocation «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022payer$u0022ClaimGuardianGovernanceReplayRootParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022payer$u0022ClaimGuardianGovernanceReplayRootParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.«namespace» «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022payer$u0022ClaimReplayRootParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022payer$u0022ClaimReplayRootParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.«namespace» «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022payer$u0022PublishMessageParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022payer$u0022PublishMessageParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.coreStateCid «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.feeAllocation «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022payer$u0022RegisterEmitterParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022payer$u0022RegisterEmitterParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.requester «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.expectedGuardianGovernance «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022payer$u0022ReplayRootClaimParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022payer$u0022ReplayRootClaimParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S117 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.«namespace» «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.expectedGuardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.claimedRootsNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022payload$u0022PublishMessageMessagePayload -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022payload$u0022PublishMessageMessagePayload» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S524 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.nonce «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.feeAllocation «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022payload$u0022WormholeMessageMessagePayload -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022payload$u0022WormholeMessageMessagePayload» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S524 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.registrar «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.owner «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.emitterId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.consistencyLevel «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022reader$u0022GetGuardianGovernanceParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022reader$u0022GetGuardianGovernanceParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S525 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance.mk «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022recipient$u0022FeeWithdrawalAuthorizationUniversalAddress -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022recipient$u0022FeeWithdrawalAuthorizationUniversalAddress» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S160 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.amount «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.vaaHash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022recordingNodeCid$u0022GovernanceSubmissionContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022recordingNodeCid$u0022GovernanceSubmissionContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S526 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.coreStateCid «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022registrar$u0022WormholeMessageParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022registrar$u0022WormholeMessageParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S527 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.owner «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.emitterId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.payload «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022registrationFee$u0022EmitterRegistryInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022registrationFee$u0022EmitterRegistryInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S528 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.onboardingFeeAdmin «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.nextId «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022replayNodeCid$u0022VerifyAndConsumeGuardianGovernanceVAAContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022replayNodeCid$u0022VerifyAndConsumeGuardianGovernanceVAAContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S529 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.encodedVAA «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.«namespace» «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022replayNodeCid$u0022VerifyAndConsumeVAAContractId -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022replayNodeCid$u0022VerifyAndConsumeVAAContractId» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S529 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.encodedVAA «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.consumer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.«namespace» «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022requester$u0022RegisterEmitterParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022requester$u0022RegisterEmitterParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S530 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.payer «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.coreStateCid «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.feeAllocation «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.expectedGuardianGovernance «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022sequence$u0022EmitterInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022sequence$u0022EmitterInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S531 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.owner «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterId «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterAddress «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022sequence$u0022WormholeMessageInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022sequence$u0022WormholeMessageInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S531 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.registrar «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.owner «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.emitterId «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.payload «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022submitter$u0022AttachGuardianPublicKeysParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022submitter$u0022AttachGuardianPublicKeysParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S532 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.targetGuardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.guardianPublicKeys «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022submitter$u0022SubmitGovernanceVAAParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022submitter$u0022SubmitGovernanceVAAParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S532 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.encodedVAA «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.governanceReplayNodeCid «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022successor$u0022GovernanceOutcomeCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022successor$u0022GovernanceOutcomeCoreState» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S533 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.feeWithdrawal «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.vaaDigest «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022targetGuardianSetIndex$u0022AttachGuardianPublicKeysInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022targetGuardianSetIndex$u0022AttachGuardianPublicKeysInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S534 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.submitter «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.guardianPublicKeys «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022vaaDigest$u0022GovernanceOutcomeVaaDigest -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022vaaDigest$u0022GovernanceOutcomeVaaDigest» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S535 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.successor «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.feeWithdrawal «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022vaaHash$u0022FeeWithdrawalAuthorizationVaaDigest -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022vaaHash$u0022FeeWithdrawalAuthorizationVaaDigest» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S536 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.guardianGovernance «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.amount «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.recipient «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)))))

/-- Daml-LF value Wormhole.Core.State:$$fSetField$u0022verifier$u0022ParseAndVerifyVAAParty -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$fSetField$u0022verifier$u0022ParseAndVerifyVAAParty» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S537 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA DamlLF.Party) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : DamlLF.Party) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.encodedVAA «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA)))))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aamount$u003aFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aamount$u003aFeeWithdrawalAuthorization» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.amount «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003achainId$u003aCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003achainId$u003aCoreState» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aclaimFee$u003aReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aclaimFee$u003aReplayRootRegistry» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.claimFee «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aclaimedRootsNodeCid$u003aClaimGuardianGovernanceReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aclaimedRootsNodeCid$u003aClaimGuardianGovernanceReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.claimedRootsNodeCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aclaimedRootsNodeCid$u003aClaimReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aclaimedRootsNodeCid$u003aClaimReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.claimedRootsNodeCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aclaimedRootsNodeCid$u003aReplayRootClaim -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aclaimedRootsNodeCid$u003aReplayRootClaim» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.claimedRootsNodeCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aconsistencyLevel$u003aPublishMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aconsistencyLevel$u003aPublishMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.consistencyLevel «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aconsistencyLevel$u003aWormholeMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aconsistencyLevel$u003aWormholeMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.consistencyLevel «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aconsumer$u003aClaimReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aconsumer$u003aClaimReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.consumer «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aconsumer$u003aReplayRootClaim -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aconsumer$u003aReplayRootClaim» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.consumer «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aconsumer$u003aVerifyAndConsumeVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aconsumer$u003aVerifyAndConsumeVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.consumer «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003acoreStateCid$u003aClaimGuardianGovernanceReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003acoreStateCid$u003aClaimGuardianGovernanceReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.coreStateCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003acoreStateCid$u003aClaimReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003acoreStateCid$u003aClaimReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.coreStateCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003acoreStateCid$u003aGovernanceSubmission -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003acoreStateCid$u003aGovernanceSubmission» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.coreStateCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003acoreStateCid$u003aPublishMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003acoreStateCid$u003aPublishMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.coreStateCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003acoreStateCid$u003aRegisterEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003acoreStateCid$u003aRegisterEmitter» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.coreStateCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003acoreStateCid$u003aReplayRootClaim -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003acoreStateCid$u003aReplayRootClaim» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.coreStateCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aemitterAddress$u003aEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aemitterAddress$u003aEmitter» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterAddress «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aemitterAddressToRetire$u003aRetireEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aemitterAddressToRetire$u003aRetireEmitter» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter.emitterAddressToRetire «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aemitterId$u003aEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aemitterId$u003aEmitter» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterId «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aemitterId$u003aWormholeMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aemitterId$u003aWormholeMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.emitterId «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aencodedVAA$u003aParseAndVerifyVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aencodedVAA$u003aParseAndVerifyVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.encodedVAA «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aencodedVAA$u003aSubmitGovernanceVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aencodedVAA$u003aSubmitGovernanceVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.encodedVAA «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aencodedVAA$u003aVerifyAndConsumeGuardianGovernanceVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aencodedVAA$u003aVerifyAndConsumeGuardianGovernanceVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.encodedVAA «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aencodedVAA$u003aVerifyAndConsumeVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aencodedVAA$u003aVerifyAndConsumeVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.encodedVAA «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aexpectedGuardianGovernance$u003aClaimGuardianGovernanceReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aexpectedGuardianGovernance$u003aClaimGuardianGovernanceReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.expectedGuardianGovernance «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aexpectedGuardianGovernance$u003aClaimReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aexpectedGuardianGovernance$u003aClaimReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.expectedGuardianGovernance «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aexpectedGuardianGovernance$u003aRegisterEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aexpectedGuardianGovernance$u003aRegisterEmitter» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.expectedGuardianGovernance «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aexpectedGuardianGovernance$u003aReplayRootClaim -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aexpectedGuardianGovernance$u003aReplayRootClaim» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.expectedGuardianGovernance «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003afee$u003aChargeFee -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003afee$u003aChargeFee» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.fee «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003afeeAllocation$u003aChargeFee -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003afeeAllocation$u003aChargeFee» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.feeAllocation «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003afeeAllocation$u003aChargeMessageFee -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003afeeAllocation$u003aChargeMessageFee» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.feeAllocation «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003afeeAllocation$u003aClaimGuardianGovernanceReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003afeeAllocation$u003aClaimGuardianGovernanceReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.feeAllocation «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003afeeAllocation$u003aClaimReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003afeeAllocation$u003aClaimReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.feeAllocation «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003afeeAllocation$u003aPublishMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003afeeAllocation$u003aPublishMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.feeAllocation «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003afeeAllocation$u003aRegisterEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003afeeAllocation$u003aRegisterEmitter» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.feeAllocation «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003afeeAllocation$u003aReplayRootClaim -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003afeeAllocation$u003aReplayRootClaim» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.feeAllocation «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003afeeInstrument$u003aCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003afeeInstrument$u003aCoreState» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003afeeRecipient$u003aCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003afeeRecipient$u003aCoreState» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003afeeWithdrawal$u003aGovernanceOutcome -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003afeeWithdrawal$u003aGovernanceOutcome» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome → DamlLF.M (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.feeWithdrawal «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003agenesisGuardianSetIndex$u003aCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003agenesisGuardianSetIndex$u003aCoreState» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003agovernanceChainId$u003aCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003agovernanceChainId$u003aCoreState» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003agovernanceContract$u003aCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003agovernanceContract$u003aCoreState» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003agovernanceReplayNodeCid$u003aSubmitGovernanceVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003agovernanceReplayNodeCid$u003aSubmitGovernanceVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.governanceReplayNodeCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aguardianGovernance$u003aCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aguardianGovernance$u003aCoreState» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aguardianGovernance$u003aEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aguardianGovernance$u003aEmitter» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.guardianGovernance «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aguardianGovernance$u003aEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aguardianGovernance$u003aEmitterRegistry» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.guardianGovernance «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aguardianGovernance$u003aFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aguardianGovernance$u003aFeeWithdrawalAuthorization» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.guardianGovernance «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aguardianGovernance$u003aReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aguardianGovernance$u003aReplayRootRegistry» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.guardianGovernance «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aguardianPublicKeys$u003aAttachGuardianPublicKeys -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aguardianPublicKeys$u003aAttachGuardianPublicKeys» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.guardianPublicKeys «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aguardianSetIndex$u003aCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aguardianSetIndex$u003aCoreState» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aguardianSetIndex$u003aRegenesisGuardianSets -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aguardianSetIndex$u003aRegenesisGuardianSets» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSetIndex «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aguardianSets$u003aCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aguardianSets$u003aCoreState» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aguardianSets$u003aRegenesisGuardianSets -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aguardianSets$u003aRegenesisGuardianSets» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets → DamlLF.M (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSets «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003amessageFee$u003aCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003amessageFee$u003aCoreState» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003amessageFeeGovernanceTimestampSeconds$u003aCoreState -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003amessageFeeGovernanceTimestampSeconds$u003aCoreState» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (Option Int)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anamespace$u003aClaimGuardianGovernanceReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anamespace$u003aClaimGuardianGovernanceReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M String) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.«namespace» «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anamespace$u003aClaimReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anamespace$u003aClaimReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M String) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.«namespace» «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anamespace$u003aReplayRootClaim -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anamespace$u003aReplayRootClaim» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M String) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.«namespace» «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anamespace$u003aVerifyAndConsumeGuardianGovernanceVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anamespace$u003aVerifyAndConsumeGuardianGovernanceVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M String) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.«namespace» «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anamespace$u003aVerifyAndConsumeVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anamespace$u003aVerifyAndConsumeVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M String) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.«namespace» «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anewClaimFee$u003aSetClaimFee -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anewClaimFee$u003aSetClaimFee» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee.newClaimFee «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anewOnboardingFeeAdmin$u003aReplaceEmitterRegistryFeeAdmin -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anewOnboardingFeeAdmin$u003aReplaceEmitterRegistryFeeAdmin» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin.newOnboardingFeeAdmin «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anewOnboardingFeeAdmin$u003aReplaceReplayRootRegistryFeeAdmin -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anewOnboardingFeeAdmin$u003aReplaceReplayRootRegistryFeeAdmin» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin.newOnboardingFeeAdmin «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anewRegistrationFee$u003aSetRegistrationFee -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anewRegistrationFee$u003aSetRegistrationFee» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee.newRegistrationFee «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anextId$u003aEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anextId$u003aEmitterRegistry» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.nextId «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anonce$u003aPublishMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anonce$u003aPublishMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.nonce «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003anonce$u003aWormholeMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003anonce$u003aWormholeMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.nonce «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aonboardingFeeAdmin$u003aEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aonboardingFeeAdmin$u003aEmitterRegistry» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.onboardingFeeAdmin «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aonboardingFeeAdmin$u003aReplayRootRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aonboardingFeeAdmin$u003aReplayRootRegistry» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.onboardingFeeAdmin «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aowner$u003aEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aowner$u003aEmitter» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.owner «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aowner$u003aWormholeMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aowner$u003aWormholeMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.owner «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003apayer$u003aChargeFee -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003apayer$u003aChargeFee» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.payer «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003apayer$u003aChargeMessageFee -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003apayer$u003aChargeMessageFee» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.payer «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003apayer$u003aClaimGuardianGovernanceReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003apayer$u003aClaimGuardianGovernanceReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.payer «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003apayer$u003aClaimReplayRoot -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003apayer$u003aClaimReplayRoot» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.payer «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003apayer$u003aPublishMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003apayer$u003aPublishMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payer «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003apayer$u003aRegisterEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003apayer$u003aRegisterEmitter» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.payer «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003apayer$u003aReplayRootClaim -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003apayer$u003aReplayRootClaim» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.payer «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003apayload$u003aPublishMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003apayload$u003aPublishMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payload «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003apayload$u003aWormholeMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003apayload$u003aWormholeMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.payload «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003areader$u003aGetGuardianGovernance -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003areader$u003aGetGuardianGovernance» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance.reader «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003arecipient$u003aFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003arecipient$u003aFeeWithdrawalAuthorization» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.recipient «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003arecordingNodeCid$u003aGovernanceSubmission -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003arecordingNodeCid$u003aGovernanceSubmission» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.recordingNodeCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aregistrar$u003aWormholeMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aregistrar$u003aWormholeMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.registrar «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003aregistrationFee$u003aEmitterRegistry -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003aregistrationFee$u003aEmitterRegistry» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.registrationFee «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003areplayNodeCid$u003aVerifyAndConsumeGuardianGovernanceVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003areplayNodeCid$u003aVerifyAndConsumeGuardianGovernanceVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.replayNodeCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003areplayNodeCid$u003aVerifyAndConsumeVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003areplayNodeCid$u003aVerifyAndConsumeVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA → DamlLF.M (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.replayNodeCid «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003arequester$u003aRegisterEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003arequester$u003aRegisterEmitter» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.requester «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003asequence$u003aEmitter -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003asequence$u003aEmitter» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.sequence «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003asequence$u003aWormholeMessage -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003asequence$u003aWormholeMessage» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.sequence «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003asubmitter$u003aAttachGuardianPublicKeys -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003asubmitter$u003aAttachGuardianPublicKeys» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.submitter «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003asubmitter$u003aSubmitGovernanceVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003asubmitter$u003aSubmitGovernanceVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.submitter «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003asuccessor$u003aGovernanceOutcome -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003asuccessor$u003aGovernanceOutcome» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.successor «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003atargetGuardianSetIndex$u003aAttachGuardianPublicKeys -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003atargetGuardianSetIndex$u003aAttachGuardianPublicKeys» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.targetGuardianSetIndex «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003avaaDigest$u003aGovernanceOutcome -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003avaaDigest$u003aGovernanceOutcome» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.vaaDigest «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003avaaHash$u003aFeeWithdrawalAuthorization -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003avaaHash$u003aFeeWithdrawalAuthorization» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.vaaHash «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:$$sel$u003averifier$u003aParseAndVerifyVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$sel$u003averifier$u003aParseAndVerifyVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA → DamlLF.M DamlLF.Party) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.verifier «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.State:tryGenesisGuardianSetIndexForRegenesis -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.tryGenesisGuardianSetIndexForRegenesis : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Int)) :=
  (fun («earlierRootsᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
    (match «earlierRootsᵥ» with
      | [] =>
        (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGenesisGuardianSetIndexForRegenesis_3»)
      | «firstRootᵥ» :: «laterRootsᵥ» =>
        (DamlLF.bindM
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d1» String)
              fun (g'21029 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
              (g'21029 Unit))
            fun (g'21030 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b))))) =>
            (g'21030 Int))
          fun (a'21037 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Int)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Int)))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGenesisGuardianSetIndexForRegenesis_1»
              fun (a'21033 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)))) =>
              (DamlLF.bindM
                (a'21033 «laterRootsᵥ»)
                fun (f'21034 : ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit))) =>
                (f'21034 (fun («rootᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
                  (DamlLF.bindM
                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGenesisGuardianSetIndexForRegenesis_2»
                    fun (a'21031 : (Bool → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit))) =>
                    (DamlLF.bindM
                      (DamlLF.Builtin.equal (α := Int) (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «rootᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «firstRootᵥ»))
                      fun (a'21032 : Bool) =>
                      (a'21031 a'21032)))))))
            fun (a'21038 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) =>
            (DamlLF.bindM
              (a'21037 a'21038)
              fun (f'21039 : ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Int)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Int))) =>
              (f'21039 (fun («_ᵥ» : Unit) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.«$$WRight» String)
                    fun (g'21035 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (b → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))) =>
                    (g'21035 Int))
                  fun (a'21036 : (Int → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Int))) =>
                  (a'21036 (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex «firstRootᵥ»)))))))) : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Int)))

/-- Daml-LF value Wormhole.Core.State:genesisGuardianSetIndexForRegenesis -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.genesisGuardianSetIndexForRegenesis : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M Int) :=
  (fun («earlierRootsᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
    (DamlLF.bindM
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_genesisGuardianSetIndexForRegenesis_1»
      fun (a'21040 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Int) → DamlLF.M Int)) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.tryGenesisGuardianSetIndexForRegenesis «earlierRootsᵥ»)
        fun (a'21041 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Int)) =>
        (a'21040 a'21041))))

/-- Daml-LF value Wormhole.Core.State:tryGuardianSetsForRegenesis -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.tryGuardianSetsForRegenesis : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) :=
  (fun («earlierRootsᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
    (DamlLF.bindM
      (DamlLF.bindM
        (DamlLF.bindM
          (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d1» String)
          fun (g'21042 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
          (g'21042 Unit))
        fun (g'21043 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b))))) =>
        (g'21043 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))
      fun (a'21096 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)))) =>
      (DamlLF.bindM
        (DamlLF.bindM
          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGuardianSetsForRegenesis_1»
          fun (a'21046 : (Bool → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.null LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
                fun (a'21044 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M Bool)) =>
                (a'21044 «earlierRootsᵥ»))
              fun (a'21045 : Bool) =>
              (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.not a'21045))
            fun (a'21047 : Bool) =>
            (a'21046 a'21047)))
        fun (a'21097 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) =>
        (DamlLF.bindM
          (a'21096 a'21097)
          fun (f'21098 : ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))) =>
          (f'21098 (fun («_ᵥ» : Unit) =>
            (DamlLF.bindM
              (DamlLF.bindM
                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGuardianSetsForRegenesis_2»
                fun (a'21048 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)))) =>
                (a'21048 «earlierRootsᵥ»))
              fun («storedEntriesᵥ» : (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet))) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d1» String)
                    fun (g'21049 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
                    (g'21049 (DamlLF.GenMap Int (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress))))
                  fun (g'21050 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (DamlLF.GenMap Int (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress))) → DamlLF.M (((DamlLF.GenMap Int (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b))))) =>
                  (g'21050 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))
                fun (a'21093 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (DamlLF.GenMap Int (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress))) → DamlLF.M (((DamlLF.GenMap Int (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)))) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGuardianSetsForRegenesis_6»
                    fun (a'21051 : ((List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (DamlLF.GenMap Int (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress))))) =>
                    (a'21051 «storedEntriesᵥ»))
                  fun (a'21094 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (DamlLF.GenMap Int (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress)))) =>
                  (DamlLF.bindM
                    (a'21093 a'21094)
                    fun (f'21095 : (((DamlLF.GenMap Int (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))) =>
                    (f'21095 (fun («dsᵥ» : (DamlLF.GenMap Int (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress))) =>
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d1» String)
                            fun (g'21052 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
                            (g'21052 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState))
                          fun (g'21053 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b))))) =>
                          (g'21053 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))
                        fun (a'21090 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)))) =>
                        (DamlLF.bindM
                          (match «earlierRootsᵥ» with
                            | [] =>
                              (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGuardianSetsForRegenesis_8»)
                            | «firstRootᵥ» :: «laterRootsᵥ» =>
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGuardianSetsForRegenesis_7»
                                  fun (a'21054 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState))) =>
                                  (DamlLF.bindM
                                    (a'21054 «firstRootᵥ»)
                                    fun (f'21055 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
                                    (f'21055 «laterRootsᵥ»)))
                                fun (c'21056 : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
                                (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState c'21056))) : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState))
                          fun (a'21091 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
                          (DamlLF.bindM
                            (a'21090 a'21091)
                            fun (f'21092 : ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))) =>
                            (f'21092 (fun («highestRootᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGuardianSetsForRegenesis_9»
                                  fun (a'21057 : ((List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) → DamlLF.M (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet))) =>
                                  (a'21057 «storedEntriesᵥ»))
                                fun («earlierSetsᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) =>
                                (DamlLF.bindM
                                  (DamlLF.bindM
                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGuardianSetsForRegenesis_10»
                                    fun (a'21061 : ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M ((DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)))) =>
                                    (DamlLF.bindM
                                      (a'21061 (fun («storedSetᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) =>
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.guardianAddressesOf «storedSetᵥ»)
                                            fun (a'21058 : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress)) =>
                                            (DamlLF.bindM
                                              (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.guardianSetMembersWithKnownKeys «earlierSetsᵥ»)
                                              fun (f'21059 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress) → DamlLF.M (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember))) =>
                                              (f'21059 a'21058)))
                                          fun (r'21060 : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember)) =>
                                          (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet.mk r'21060 (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet.expirationTime «storedSetᵥ»))))))
                                      fun (f'21062 : ((DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet))) =>
                                      (f'21062 (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «highestRootᵥ»))))
                                  fun («regenesisSetsᵥ» : (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) =>
                                  (DamlLF.bindM
                                    (DamlLF.bindM
                                      (DamlLF.bindM
                                        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d1» String)
                                        fun (g'21063 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
                                        (g'21063 Unit))
                                      fun (g'21064 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b))))) =>
                                      (g'21064 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))
                                    fun (a'21087 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)))) =>
                                    (DamlLF.bindM
                                      (DamlLF.bindM
                                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGuardianSetsForRegenesis_12»
                                        fun (a'21073 : (Bool → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit))) =>
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGuardianSetsForRegenesis_11»
                                            fun (a'21069 : ((List Int) → DamlLF.M ((List Int) → DamlLF.M Bool))) =>
                                            (DamlLF.bindM
                                              (DamlLF.bindM
                                                (DamlLF.bindM
                                                  (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.keys Int)
                                                  fun (g'21065 : (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((DamlLF.GenMap Int v) → DamlLF.M (List Int)))) =>
                                                  (g'21065 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet))
                                                fun (a'21066 : ((DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M (List Int))) =>
                                                (a'21066 «regenesisSetsᵥ»))
                                              fun (a'21070 : (List Int)) =>
                                              (DamlLF.bindM
                                                (DamlLF.bindM
                                                  (DamlLF.bindM
                                                    (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.keys Int)
                                                    fun (g'21067 : (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((DamlLF.GenMap Int v) → DamlLF.M (List Int)))) =>
                                                    (g'21067 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet))
                                                  fun (a'21068 : ((DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M (List Int))) =>
                                                  (a'21068 (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets «highestRootᵥ»)))
                                                fun (a'21071 : (List Int)) =>
                                                (DamlLF.bindM
                                                  (a'21069 a'21070)
                                                  fun (f'21072 : ((List Int) → DamlLF.M Bool)) =>
                                                  (f'21072 a'21071)))))
                                          fun (a'21074 : Bool) =>
                                          (a'21073 a'21074)))
                                      fun (a'21088 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) =>
                                      (DamlLF.bindM
                                        (a'21087 a'21088)
                                        fun (f'21089 : ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))) =>
                                        (f'21089 (fun («_ᵥ» : Unit) =>
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              (DamlLF.bindM
                                                (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d1» String)
                                                fun (g'21075 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
                                                (g'21075 Unit))
                                              fun (g'21076 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b))))) =>
                                              (g'21076 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))
                                            fun (a'21084 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)))) =>
                                            (DamlLF.bindM
                                              (DamlLF.bindM
                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGuardianSetsForRegenesis_13»
                                                fun (a'21079 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)))) =>
                                                (DamlLF.bindM
                                                  (DamlLF.bindM
                                                    (DamlLF.bindM
                                                      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.values Int)
                                                      fun (g'21077 : (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((DamlLF.GenMap Int v) → DamlLF.M (List v)))) =>
                                                      (g'21077 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet))
                                                    fun (a'21078 : ((DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet) → DamlLF.M (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet))) =>
                                                    (a'21078 «regenesisSetsᵥ»))
                                                  fun (a'21080 : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)) =>
                                                  (DamlLF.bindM
                                                    (a'21079 a'21080)
                                                    fun (f'21081 : ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit))) =>
                                                    (f'21081 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGuardianSetsForRegenesis_14»))))
                                              fun (a'21085 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) =>
                                              (DamlLF.bindM
                                                (a'21084 a'21085)
                                                fun (f'21086 : ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))) =>
                                                (f'21086 (fun («_ᵥ» : Unit) =>
                                                  (DamlLF.bindM
                                                    (DamlLF.bindM
                                                      (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.«$$WRight» String)
                                                      fun (g'21082 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (b → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))) =>
                                                      (g'21082 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))
                                                    fun (a'21083 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets))) =>
                                                    (a'21083 (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex «highestRootᵥ») «regenesisSetsᵥ»))))))))))))))))))))))))))))))))

/-- Daml-LF value Wormhole.Core.State:guardianSetsForRegenesis -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.guardianSetsForRegenesis : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets) :=
  (fun («earlierRootsᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
    (DamlLF.bindM
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_guardianSetsForRegenesis_1»
      fun (a'21099 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets) → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.tryGuardianSetsForRegenesis «earlierRootsᵥ»)
        fun (a'21100 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets)) =>
        (a'21099 a'21100))))

/-- Daml-LF value Wormhole.Core.State:tryMessageFeeGovernanceTimestampForRegenesis -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.tryMessageFeeGovernanceTimestampForRegenesis : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int))) :=
  (fun («earlierRootsᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
    (DamlLF.bindM
      (DamlLF.bindM
        (DamlLF.bindM
          (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d1» String)
          fun (g'21101 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
          (g'21101 Unit))
        fun (g'21102 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b))))) =>
        (g'21102 (Option Int)))
      fun (a'21123 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int))) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int))))) =>
      (DamlLF.bindM
        (DamlLF.bindM
          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryMessageFeeGovernanceTimestampForRegenesis_1»
          fun (a'21105 : (Bool → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.null LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
                fun (a'21103 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M Bool)) =>
                (a'21103 «earlierRootsᵥ»))
              fun (a'21104 : Bool) =>
              (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.not a'21104))
            fun (a'21106 : Bool) =>
            (a'21105 a'21106)))
        fun (a'21124 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) =>
        (DamlLF.bindM
          (a'21123 a'21124)
          fun (f'21125 : ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int))) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int)))) =>
          (f'21125 (fun («_ᵥ» : Unit) =>
            (DamlLF.bindM
              (DamlLF.bindM
                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryMessageFeeGovernanceTimestampForRegenesis_3»
                fun (a'21108 : ((List (Option Int)) → DamlLF.M (Option Int))) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryMessageFeeGovernanceTimestampForRegenesis_2»
                    fun (a'21107 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (List (Option Int)))) =>
                    (a'21107 «earlierRootsᵥ»))
                  fun (a'21109 : (List (Option Int))) =>
                  (a'21108 a'21109)))
              fun («carriedTimestampSecondsᵥ» : (Option Int)) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d1» String)
                    fun (g'21110 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
                    (g'21110 Unit))
                  fun (g'21111 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b))))) =>
                  (g'21111 (Option Int)))
                fun (a'21120 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit) → DamlLF.M ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int))) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int))))) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryGenesisGuardianSetIndexForRegenesis_1»
                    fun (a'21116 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)))) =>
                    (DamlLF.bindM
                      (a'21116 «earlierRootsᵥ»)
                      fun (f'21117 : ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit))) =>
                      (f'21117 (fun («rootᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) =>
                        (DamlLF.bindM
                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryMessageFeeGovernanceTimestampForRegenesis_5»
                          fun (a'21114 : (Bool → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit))) =>
                          (DamlLF.bindM
                            (DamlLF.bindM
                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_tryMessageFeeGovernanceTimestampForRegenesis_4»
                              fun (a'21112 : ((Option Int) → DamlLF.M ((Option Int) → DamlLF.M Bool))) =>
                              (DamlLF.bindM
                                (a'21112 «carriedTimestampSecondsᵥ»)
                                fun (f'21113 : ((Option Int) → DamlLF.M Bool)) =>
                                (f'21113 (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds «rootᵥ»))))
                            fun (a'21115 : Bool) =>
                            (a'21114 a'21115)))))))
                  fun (a'21121 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String Unit)) =>
                  (DamlLF.bindM
                    (a'21120 a'21121)
                    fun (f'21122 : ((Unit → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int))) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int)))) =>
                    (f'21122 (fun («_ᵥ» : Unit) =>
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.«$$WRight» String)
                          fun (g'21118 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (b → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))) =>
                          (g'21118 (Option Int)))
                        fun (a'21119 : ((Option Int) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int)))) =>
                        (a'21119 «carriedTimestampSecondsᵥ»))))))))))))))

/-- Daml-LF value Wormhole.Core.State:messageFeeGovernanceTimestampForRegenesis -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.messageFeeGovernanceTimestampForRegenesis : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState) → DamlLF.M (Option Int)) :=
  (fun («earlierRootsᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)) =>
    (DamlLF.bindM
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.«$$$$sc_messageFeeGovernanceTimestampForRegenesis_1»
      fun (a'21126 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int)) → DamlLF.M (Option Int))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.tryMessageFeeGovernanceTimestampForRegenesis «earlierRootsᵥ»)
        fun (a'21127 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (Option Int))) =>
        (a'21126 a'21127))))

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport0 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport0» : DamlLF.M (DamlLF.LFStruct.S14 (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S20 Unit) (DamlLF.LFStruct.S538 Unit))) (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S23 Unit) (DamlLF.LFStruct.S538 Unit)))) (DamlLF.LFStruct.S290 (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S539 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S540 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S541 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S542 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S543 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S544 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S545 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S546 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S299 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S547 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S363 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S548 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S549 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S550 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S279 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S551 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S552 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S553 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S305 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S554 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S308 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S555 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S370 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S556 Unit))))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S14 (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S20 Unit) (DamlLF.LFStruct.S538 Unit))) (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S23 Unit) (DamlLF.LFStruct.S538 Unit)))) (DamlLF.LFStruct.S290 (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S539 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S540 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S541 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S542 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S543 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S544 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S545 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S546 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S299 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S547 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S363 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S548 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S549 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S550 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S279 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S551 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S552 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S553 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S305 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S554 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S308 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S555 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S370 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S556 Unit)))))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport1» : DamlLF.M (DamlLF.LFStruct.S14 (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S20 Unit) (DamlLF.LFStruct.S557 Unit))) (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S23 Unit) (DamlLF.LFStruct.S557 Unit)))) (DamlLF.LFStruct.S78 (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S558 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S559 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S560 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S561 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S562 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S563 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S564 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S565 Unit))))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S14 (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S20 Unit) (DamlLF.LFStruct.S557 Unit))) (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S23 Unit) (DamlLF.LFStruct.S557 Unit)))) (DamlLF.LFStruct.S78 (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S558 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S559 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S560 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S561 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S562 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S563 Unit)))) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S564 Unit) (DamlLF.LFStruct.S90 Unit) (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S565 Unit)))))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport10 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport10» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S566 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S566 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport11 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport11» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S567 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S567 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport12» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S568 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S568 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport13 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport13» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S569 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S569 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport14 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport14» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S570 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S570 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport15 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport15» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S571 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S571 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport2» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S572 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S572 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport3 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport3» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S573 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S573 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport4» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S574 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S574 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport5» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S575 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S575 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport6 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport6» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S576 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S576 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport7 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport7» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S577 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S577 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport8 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport8» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S578 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S578 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExport9 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExport9» : DamlLF.M (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S579 Unit))))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S39 (DamlLF.LFStruct.S22 (DamlLF.LFStruct.S15 Unit (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S16 Unit) (DamlLF.LFStruct.S17 Unit) (DamlLF.LFStruct.S538 Unit)) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S35 Unit) (DamlLF.LFStruct.S579 Unit)))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$explicitExports -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$explicitExports» : DamlLF.M Unit :=
  (DamlLF.Builtin.error (α := Unit) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$imports -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$imports» : DamlLF.M (DamlLF.LFStruct.S190 (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S191 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S192 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S111 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S76 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S77 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S78 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S79 Unit) (DamlLF.LFStruct.S80 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S81 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S78 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S82 Unit) (DamlLF.LFStruct.S83 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S78 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S84 Unit) (DamlLF.LFStruct.S85 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S193 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S109 Unit)))) :=
  (DamlLF.Builtin.error (α := (DamlLF.LFStruct.S190 (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S191 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S192 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S111 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S76 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S77 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S78 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S79 Unit) (DamlLF.LFStruct.S80 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S15 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S81 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S78 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S82 Unit) (DamlLF.LFStruct.S83 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S78 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S75 Unit) (DamlLF.LFStruct.S84 Unit) (DamlLF.LFStruct.S85 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S193 Unit))) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S73 Unit) (DamlLF.LFStruct.S19 (DamlLF.LFStruct.S74 Unit) (DamlLF.LFStruct.S109 Unit))))) "undefined")

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_1» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress → DamlLF.M (String → DamlLF.M String)) :=
  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowsPrec5» (0 : Int))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_10 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_10» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21128 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21128 String))
      fun (g'21129 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21129 String))
    fun (a'21130 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "sequence = ")
      fun (a'21131 : (String → DamlLF.M String)) =>
      (a'21130 a'21131)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_11 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_11» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21132 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21132 String))
      fun (g'21133 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21133 String))
    fun (a'21134 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "emitterAddress = ")
      fun (a'21135 : (String → DamlLF.M String)) =>
      (a'21134 a'21135)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_12» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21136 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21136 String))
      fun (g'21137 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21137 String))
    fun (a'21138 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "emitterChain = ")
      fun (a'21139 : (String → DamlLF.M String)) =>
      (a'21138 a'21139)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_13 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_13» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21140 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21140 String))
      fun (g'21141 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21141 String))
    fun (a'21142 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "nonce = ")
      fun (a'21143 : (String → DamlLF.M String)) =>
      (a'21142 a'21143)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_14 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_14» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21144 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21144 String))
      fun (g'21145 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21145 String))
    fun (a'21146 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "timestamp = ")
      fun (a'21147 : (String → DamlLF.M String)) =>
      (a'21146 a'21147)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_15 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_15» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21148 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21148 String))
      fun (g'21149 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21149 String))
    fun (a'21150 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "signatures = ")
      fun (a'21151 : (String → DamlLF.M String)) =>
      (a'21150 a'21151)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_16 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_16» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21152 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21152 String))
      fun (g'21153 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21153 String))
    fun (a'21154 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "guardianSetIndex = ")
      fun (a'21155 : (String → DamlLF.M String)) =>
      (a'21154 a'21155)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_17 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_17» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21156 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21156 String))
      fun (g'21157 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21157 String))
    fun (a'21158 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "version = ")
      fun (a'21159 : (String → DamlLF.M String)) =>
      (a'21158 a'21159)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_18 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_18» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21160 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21160 String))
      fun (g'21161 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21161 String))
    fun (a'21162 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "VAA {")
      fun (a'21163 : (String → DamlLF.M String)) =>
      (a'21162 a'21163)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_2» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence → DamlLF.M (String → DamlLF.M String)) :=
  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowsPrec4» (0 : Int))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_3 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_3» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload → DamlLF.M (String → DamlLF.M String)) :=
  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowsPrec2» (0 : Int))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_4» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes → DamlLF.M (String → DamlLF.M String)) :=
  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowsPrec» (0 : Int))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_5» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M (String → DamlLF.M String)) :=
  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowsPrec3» (0 : Int))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_6 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_6» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21164 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21164 String))
      fun (g'21165 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21165 String))
    fun (a'21166 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "hash = ")
      fun (a'21167 : (String → DamlLF.M String)) =>
      (a'21166 a'21167)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_7 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_7» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21168 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21168 String))
      fun (g'21169 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21169 String))
    fun (a'21170 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "body = ")
      fun (a'21171 : (String → DamlLF.M String)) =>
      (a'21170 a'21171)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_8 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_8» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21172 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21172 String))
      fun (g'21173 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21173 String))
    fun (a'21174 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "payload = ")
      fun (a'21175 : (String → DamlLF.M String)) =>
      (a'21174 a'21175)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec1_9 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_9» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21176 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21176 String))
      fun (g'21177 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21177 String))
    fun (a'21178 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "consistencyLevel = ")
      fun (a'21179 : (String → DamlLF.M String)) =>
      (a'21178 a'21179)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_1» : DamlLF.M (Int → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$cshowsPrec2» DamlLF.defaultFuel)
    fun (a'21180 : (Int → DamlLF.M (Int → DamlLF.M (String → DamlLF.M String)))) =>
    (a'21180 (0 : Int)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec_10 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_10» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21181 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21181 String))
      fun (g'21182 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21182 String))
    fun (a'21183 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "Signature {")
      fun (a'21184 : (String → DamlLF.M String)) =>
      (a'21183 a'21184)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec_2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_2» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR → DamlLF.M (String → DamlLF.M String)) :=
  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowsPrec9» (0 : Int))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec_3 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_3» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS → DamlLF.M (String → DamlLF.M String)) :=
  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowsPrec10» (0 : Int))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec_4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_4» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "}")

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec_5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_5» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21185 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21185 String))
      fun (g'21186 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21186 String))
    fun (a'21187 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "v = ")
      fun (a'21188 : (String → DamlLF.M String)) =>
      (a'21187 a'21188)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec_6 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21189 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21189 String))
      fun (g'21190 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21190 String))
    fun (a'21191 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      LF_daml_prim_0_0_0_c83d3218.GHC.Show.showCommaSpace
      fun (a'21192 : (String → DamlLF.M String)) =>
      (a'21191 a'21192)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec_7 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_7» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21193 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21193 String))
      fun (g'21194 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21194 String))
    fun (a'21195 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "s = ")
      fun (a'21196 : (String → DamlLF.M String)) =>
      (a'21195 a'21196)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec_8 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_8» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21197 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21197 String))
      fun (g'21198 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21198 String))
    fun (a'21199 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "r = ")
      fun (a'21200 : (String → DamlLF.M String)) =>
      (a'21199 a'21200)))

/-- Daml-LF value Wormhole.Core.VAA:$$$$sc_$$cshowsPrec_9 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_9» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'21201 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'21201 String))
      fun (g'21202 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'21202 String))
    fun (a'21203 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "guardianIndex = ")
      fun (a'21204 : (String → DamlLF.M String)) =>
      (a'21203 a'21204)))

/-- Daml-LF value Wormhole.Core.VAA:$$WSignature -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$WSignature» : (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS → DamlLF.M (Int → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)))) :=
  (fun («dt_a6aZᵥ» : Int) =>
    (DamlLF.pureM (fun («dt_a6b0ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR) =>
      (DamlLF.pureM (fun («dt_a6b1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS) =>
        (DamlLF.pureM (fun («dt_a6b2ᵥ» : Int) =>
          (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.mk «dt_a6aZᵥ» «dt_a6b0ᵥ» «dt_a6b1ᵥ» «dt_a6b2ᵥ»)))))))))

/-- Daml-LF value Wormhole.Core.VAA:$$WVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$WVAA» : (Int → DamlLF.M (Int → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M (Int → DamlLF.M (Int → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))))))))) :=
  (fun («dt_a6bXᵥ» : Int) =>
    (DamlLF.pureM (fun («dt_a6bYᵥ» : Int) =>
      (DamlLF.pureM (fun («dt_a6bZᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)) =>
        (DamlLF.pureM (fun («dt_a6c0ᵥ» : Int) =>
          (DamlLF.pureM (fun («dt_a6c1ᵥ» : Int) =>
            (DamlLF.pureM (fun («dt_a6c2ᵥ» : Int) =>
              (DamlLF.pureM (fun («dt_a6c3ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) =>
                (DamlLF.pureM (fun («dt_a6c4ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence) =>
                  (DamlLF.pureM (fun («dt_a6c5ᵥ» : Int) =>
                    (DamlLF.pureM (fun («dt_a6c6ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) =>
                      (DamlLF.pureM (fun («dt_a6c7ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes) =>
                        (DamlLF.pureM (fun («dt_a6c8ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) =>
                          (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk «dt_a6bXᵥ» «dt_a6bYᵥ» «dt_a6bZᵥ» «dt_a6c0ᵥ» «dt_a6c1ᵥ» «dt_a6c2ᵥ» «dt_a6c3ᵥ» «dt_a6c4ᵥ» «dt_a6c5ᵥ» «dt_a6c6ᵥ» «dt_a6c7ᵥ» «dt_a6c8ᵥ»)))))))))))))))))))))))))

/-- Daml-LF value Wormhole.Core.VAA:$$c$u003d$u003d -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$c$u003d$u003d» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M Bool)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
    (DamlLF.pureM (fun («ds1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
      (let «a1ᵥ» : Int :=
        (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.guardianIndex «dsᵥ»);
        (let «a2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR :=
          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.r «dsᵥ»);
          (let «a3ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS :=
            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.s «dsᵥ»);
            (let «a4ᵥ» : Int :=
              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.v «dsᵥ»);
              (let «b1ᵥ» : Int :=
                (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.guardianIndex «ds1ᵥ»);
                (let «b2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR :=
                  (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.r «ds1ᵥ»);
                  (let «b3ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS :=
                    (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.s «ds1ᵥ»);
                    (let «b4ᵥ» : Int :=
                      (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.v «ds1ᵥ»);
                      (DamlLF.bindM
                        (DamlLF.Builtin.equal (α := Int) «a1ᵥ» «b1ᵥ»)
                        fun (m'21205 : Bool) =>
                        (match m'21205 with
                          | true =>
                            (DamlLF.bindM
                              (DamlLF.bindM
                                (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d10» «a2ᵥ»)
                                fun (f'21206 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR → DamlLF.M Bool)) =>
                                (f'21206 «b2ᵥ»))
                              fun (m'21207 : Bool) =>
                              (match m'21207 with
                                | true =>
                                  (DamlLF.bindM
                                    (DamlLF.bindM
                                      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d11» «a3ᵥ»)
                                      fun (f'21208 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS → DamlLF.M Bool)) =>
                                      (f'21208 «b3ᵥ»))
                                    fun (m'21209 : Bool) =>
                                    (match m'21209 with
                                      | true =>
                                        (DamlLF.Builtin.equal (α := Int) «a4ᵥ» «b4ᵥ»)
                                      | false =>
                                        (DamlLF.pureM false) : DamlLF.M Bool))
                                | false =>
                                  (DamlLF.pureM false) : DamlLF.M Bool))
                          | false =>
                            (DamlLF.pureM false) : DamlLF.M Bool)))))))))))))

mutual
/-- Daml-LF value Wormhole.Core.VAA:$$fEqSignature -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fEqSignature» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S4.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$c$u002f$u003d» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$c$u003d$u003d»)) : (DamlLF.LFStruct.S4 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M Bool))) (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M Bool))))))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.VAA:$$c$u002f$u003d -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$c$u002f$u003d» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M Bool)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dm$u002f$u003d» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)
      fun (a'21210 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M Bool)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fEqSignature» fuel)
        fun (a'21211 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)) =>
        (a'21210 a'21211)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.VAA:$$c$u003d$u003d1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$c$u003d$u003d1» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Bool)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEq$u005b$u005d» DamlLF.defaultFuel)
        fun (p'21212 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List a))))) =>
        (p'21212 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature))
      fun (a'21213 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fEqSignature» DamlLF.defaultFuel)
        fun (a'21214 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)) =>
        (a'21213 a'21214)))
    fun («$$dEqᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature))) =>
    (DamlLF.pureM (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (fun («ds1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (let «a1ᵥ» : Int :=
          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «dsᵥ»);
          (let «a2ᵥ» : Int :=
            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «dsᵥ»);
            (let «a3ᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) :=
              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «dsᵥ»);
              (let «a4ᵥ» : Int :=
                (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «dsᵥ»);
                (let «a5ᵥ» : Int :=
                  (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «dsᵥ»);
                  (let «a6ᵥ» : Int :=
                    (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «dsᵥ»);
                    (let «a7ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress :=
                      (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «dsᵥ»);
                      (let «a8ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence :=
                        (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «dsᵥ»);
                        (let «a9ᵥ» : Int :=
                          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «dsᵥ»);
                          (let «a10ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload :=
                            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «dsᵥ»);
                            (let «a11ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes :=
                              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «dsᵥ»);
                              (let «a12ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest :=
                                (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «dsᵥ»);
                                (let «b1ᵥ» : Int :=
                                  (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «ds1ᵥ»);
                                  (let «b2ᵥ» : Int :=
                                    (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «ds1ᵥ»);
                                    (let «b3ᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) :=
                                      (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «ds1ᵥ»);
                                      (let «b4ᵥ» : Int :=
                                        (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «ds1ᵥ»);
                                        (let «b5ᵥ» : Int :=
                                          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «ds1ᵥ»);
                                          (let «b6ᵥ» : Int :=
                                            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «ds1ᵥ»);
                                            (let «b7ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress :=
                                              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «ds1ᵥ»);
                                              (let «b8ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence :=
                                                (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «ds1ᵥ»);
                                                (let «b9ᵥ» : Int :=
                                                  (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «ds1ᵥ»);
                                                  (let «b10ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload :=
                                                    (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «ds1ᵥ»);
                                                    (let «b11ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes :=
                                                      (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «ds1ᵥ»);
                                                      (let «b12ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest :=
                                                        (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «ds1ᵥ»);
                                                        (DamlLF.bindM
                                                          (DamlLF.Builtin.equal (α := Int) «a1ᵥ» «b1ᵥ»)
                                                          fun (m'21215 : Bool) =>
                                                          (match m'21215 with
                                                            | true =>
                                                              (DamlLF.bindM
                                                                (DamlLF.Builtin.equal (α := Int) «a2ᵥ» «b2ᵥ»)
                                                                fun (m'21216 : Bool) =>
                                                                (match m'21216 with
                                                                  | true =>
                                                                    (DamlLF.bindM
                                                                      (DamlLF.bindM
                                                                        (DamlLF.bindM
                                                                          ((DamlLF.LFStruct.S4.«m_$u003d$u003d» «$$dEqᵥ») ())
                                                                          fun (f'21217 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M Bool))) =>
                                                                          (f'21217 «a3ᵥ»))
                                                                        fun (f'21218 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M Bool)) =>
                                                                        (f'21218 «b3ᵥ»))
                                                                      fun (m'21219 : Bool) =>
                                                                      (match m'21219 with
                                                                        | true =>
                                                                          (DamlLF.bindM
                                                                            (DamlLF.Builtin.equal (α := Int) «a4ᵥ» «b4ᵥ»)
                                                                            fun (m'21220 : Bool) =>
                                                                            (match m'21220 with
                                                                              | true =>
                                                                                (DamlLF.bindM
                                                                                  (DamlLF.Builtin.equal (α := Int) «a5ᵥ» «b5ᵥ»)
                                                                                  fun (m'21221 : Bool) =>
                                                                                  (match m'21221 with
                                                                                    | true =>
                                                                                      (DamlLF.bindM
                                                                                        (DamlLF.Builtin.equal (α := Int) «a6ᵥ» «b6ᵥ»)
                                                                                        fun (m'21222 : Bool) =>
                                                                                        (match m'21222 with
                                                                                          | true =>
                                                                                            (DamlLF.bindM
                                                                                              (DamlLF.bindM
                                                                                                (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d6» «a7ᵥ»)
                                                                                                fun (f'21223 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress → DamlLF.M Bool)) =>
                                                                                                (f'21223 «b7ᵥ»))
                                                                                              fun (m'21224 : Bool) =>
                                                                                              (match m'21224 with
                                                                                                | true =>
                                                                                                  (DamlLF.bindM
                                                                                                    (DamlLF.bindM
                                                                                                      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d5» «a8ᵥ»)
                                                                                                      fun (f'21225 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence → DamlLF.M Bool)) =>
                                                                                                      (f'21225 «b8ᵥ»))
                                                                                                    fun (m'21226 : Bool) =>
                                                                                                    (match m'21226 with
                                                                                                      | true =>
                                                                                                        (DamlLF.bindM
                                                                                                          (DamlLF.Builtin.equal (α := Int) «a9ᵥ» «b9ᵥ»)
                                                                                                          fun (m'21227 : Bool) =>
                                                                                                          (match m'21227 with
                                                                                                            | true =>
                                                                                                              (DamlLF.bindM
                                                                                                                (DamlLF.bindM
                                                                                                                  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d3» «a10ᵥ»)
                                                                                                                  fun (f'21228 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload → DamlLF.M Bool)) =>
                                                                                                                  (f'21228 «b10ᵥ»))
                                                                                                                fun (m'21229 : Bool) =>
                                                                                                                (match m'21229 with
                                                                                                                  | true =>
                                                                                                                    (DamlLF.bindM
                                                                                                                      (DamlLF.bindM
                                                                                                                        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d» «a11ᵥ»)
                                                                                                                        fun (f'21230 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes → DamlLF.M Bool)) =>
                                                                                                                        (f'21230 «b11ᵥ»))
                                                                                                                      fun (m'21231 : Bool) =>
                                                                                                                      (match m'21231 with
                                                                                                                        | true =>
                                                                                                                          (DamlLF.bindM
                                                                                                                            (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d4» «a12ᵥ»)
                                                                                                                            fun (f'21232 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M Bool)) =>
                                                                                                                            (f'21232 «b12ᵥ»))
                                                                                                                        | false =>
                                                                                                                          (DamlLF.pureM false) : DamlLF.M Bool))
                                                                                                                  | false =>
                                                                                                                    (DamlLF.pureM false) : DamlLF.M Bool))
                                                                                                            | false =>
                                                                                                              (DamlLF.pureM false) : DamlLF.M Bool))
                                                                                                      | false =>
                                                                                                        (DamlLF.pureM false) : DamlLF.M Bool))
                                                                                                | false =>
                                                                                                  (DamlLF.pureM false) : DamlLF.M Bool))
                                                                                          | false =>
                                                                                            (DamlLF.pureM false) : DamlLF.M Bool))
                                                                                    | false =>
                                                                                      (DamlLF.pureM false) : DamlLF.M Bool))
                                                                              | false =>
                                                                                (DamlLF.pureM false) : DamlLF.M Bool))
                                                                        | false =>
                                                                          (DamlLF.pureM false) : DamlLF.M Bool))
                                                                  | false =>
                                                                    (DamlLF.pureM false) : DamlLF.M Bool))
                                                            | false =>
                                                              (DamlLF.pureM false) : DamlLF.M Bool)))))))))))))))))))))))))))))))

mutual
/-- Daml-LF value Wormhole.Core.VAA:$$fEqVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fEqVAA» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S4.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$c$u002f$u003d1» fuel)) (fun («_ᵥ» : Unit) =>
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$c$u003d$u003d1») : (DamlLF.LFStruct.S4 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Bool))) (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Bool))))))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.VAA:$$c$u002f$u003d1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$c$u002f$u003d1» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Bool)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dm$u002f$u003d» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)
      fun (a'21233 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Bool)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fEqVAA» fuel)
        fun (a'21234 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)) =>
        (a'21233 a'21234)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.VAA:$$cshowsPrec -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshowsPrec» : (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M (String → DamlLF.M String))) :=
  (fun («aᵥ» : Int) =>
    (DamlLF.pureM (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
      (let «b1ᵥ» : Int :=
        (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.guardianIndex «dsᵥ»);
        (let «b2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR :=
          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.r «dsᵥ»);
          (let «b3ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS :=
            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.s «dsᵥ»);
            (let «b4ᵥ» : Int :=
              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.v «dsᵥ»);
              (DamlLF.bindM
                (DamlLF.Builtin.greaterEq (α := Int) «aᵥ» (11 : Int))
                fun (a'21279 : Bool) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_10»
                    fun (a'21277 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                    (DamlLF.bindM
                      (DamlLF.bindM
                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_9»
                        fun (a'21275 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (DamlLF.bindM
                              (DamlLF.bindM
                                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                fun (g'21235 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                (g'21235 String))
                              fun (g'21236 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                              (g'21236 String))
                            fun (a'21271 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                            (DamlLF.bindM
                              (DamlLF.bindM
                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_1»
                                fun (a'21237 : (Int → DamlLF.M (String → DamlLF.M String))) =>
                                (a'21237 «b1ᵥ»))
                              fun (a'21272 : (String → DamlLF.M String)) =>
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                  fun (a'21269 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                  (DamlLF.bindM
                                    (DamlLF.bindM
                                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_8»
                                      fun (a'21267 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                      (DamlLF.bindM
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                              fun (g'21238 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                              (g'21238 String))
                                            fun (g'21239 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                            (g'21239 String))
                                          fun (a'21263 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_2»
                                              fun (a'21240 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR → DamlLF.M (String → DamlLF.M String))) =>
                                              (a'21240 «b2ᵥ»))
                                            fun (a'21264 : (String → DamlLF.M String)) =>
                                            (DamlLF.bindM
                                              (DamlLF.bindM
                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                fun (a'21261 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                (DamlLF.bindM
                                                  (DamlLF.bindM
                                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_7»
                                                    fun (a'21259 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                    (DamlLF.bindM
                                                      (DamlLF.bindM
                                                        (DamlLF.bindM
                                                          (DamlLF.bindM
                                                            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                            fun (g'21241 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                            (g'21241 String))
                                                          fun (g'21242 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                          (g'21242 String))
                                                        fun (a'21255 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                        (DamlLF.bindM
                                                          (DamlLF.bindM
                                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_3»
                                                            fun (a'21243 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS → DamlLF.M (String → DamlLF.M String))) =>
                                                            (a'21243 «b3ᵥ»))
                                                          fun (a'21256 : (String → DamlLF.M String)) =>
                                                          (DamlLF.bindM
                                                            (DamlLF.bindM
                                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                              fun (a'21253 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                              (DamlLF.bindM
                                                                (DamlLF.bindM
                                                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_5»
                                                                  fun (a'21251 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                  (DamlLF.bindM
                                                                    (DamlLF.bindM
                                                                      (DamlLF.bindM
                                                                        (DamlLF.bindM
                                                                          (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                          fun (g'21244 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                          (g'21244 String))
                                                                        fun (g'21245 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                        (g'21245 String))
                                                                      fun (a'21247 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                      (DamlLF.bindM
                                                                        (DamlLF.bindM
                                                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_1»
                                                                          fun (a'21246 : (Int → DamlLF.M (String → DamlLF.M String))) =>
                                                                          (a'21246 «b4ᵥ»))
                                                                        fun (a'21248 : (String → DamlLF.M String)) =>
                                                                        (DamlLF.bindM
                                                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_4»
                                                                          fun (a'21249 : (String → DamlLF.M String)) =>
                                                                          (DamlLF.bindM
                                                                            (a'21247 a'21248)
                                                                            fun (f'21250 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                            (f'21250 a'21249)))))
                                                                    fun (a'21252 : (String → DamlLF.M String)) =>
                                                                    (a'21251 a'21252)))
                                                                fun (a'21254 : (String → DamlLF.M String)) =>
                                                                (a'21253 a'21254)))
                                                            fun (a'21257 : (String → DamlLF.M String)) =>
                                                            (DamlLF.bindM
                                                              (a'21255 a'21256)
                                                              fun (f'21258 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                              (f'21258 a'21257)))))
                                                      fun (a'21260 : (String → DamlLF.M String)) =>
                                                      (a'21259 a'21260)))
                                                  fun (a'21262 : (String → DamlLF.M String)) =>
                                                  (a'21261 a'21262)))
                                              fun (a'21265 : (String → DamlLF.M String)) =>
                                              (DamlLF.bindM
                                                (a'21263 a'21264)
                                                fun (f'21266 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                (f'21266 a'21265)))))
                                        fun (a'21268 : (String → DamlLF.M String)) =>
                                        (a'21267 a'21268)))
                                    fun (a'21270 : (String → DamlLF.M String)) =>
                                    (a'21269 a'21270)))
                                fun (a'21273 : (String → DamlLF.M String)) =>
                                (DamlLF.bindM
                                  (a'21271 a'21272)
                                  fun (f'21274 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                  (f'21274 a'21273)))))
                          fun (a'21276 : (String → DamlLF.M String)) =>
                          (a'21275 a'21276)))
                      fun (a'21278 : (String → DamlLF.M String)) =>
                      (a'21277 a'21278)))
                  fun (a'21280 : (String → DamlLF.M String)) =>
                  (DamlLF.bindM
                    (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showParen a'21279)
                    fun (f'21281 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                    (f'21281 a'21280)))))))))))

mutual
/-- Daml-LF value Wormhole.Core.VAA:$$cshowList -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshowList» (fuel : Nat) : DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)
      fun (a'21282 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fShowSignature» fuel)
        fun (a'21283 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)) =>
        (a'21282 a'21283)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.VAA:$$fShowSignature -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fShowSignature» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshow» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshowList» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshowsPrec»)) : (DamlLF.LFStruct.S13 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M String)) (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M (String → DamlLF.M String)))))))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.VAA:$$cshow -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshow» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)
      fun (a'21284 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M String))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fShowSignature» fuel)
        fun (a'21285 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)) =>
        (a'21284 a'21285)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.VAA:$$cshowsPrec1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshowsPrec1» : DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M (String → DamlLF.M String))) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$fShow$u005b$u005d» DamlLF.defaultFuel)
        fun (p'21286 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a))))) =>
        (p'21286 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature))
      fun (a'21287 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fShowSignature» DamlLF.defaultFuel)
        fun (a'21288 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)) =>
        (a'21287 a'21288)))
    fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature))) =>
    (DamlLF.pureM (fun («aᵥ» : Int) =>
      (DamlLF.pureM (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (let «b1ᵥ» : Int :=
          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «dsᵥ»);
          (let «b2ᵥ» : Int :=
            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «dsᵥ»);
            (let «b3ᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) :=
              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «dsᵥ»);
              (let «b4ᵥ» : Int :=
                (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «dsᵥ»);
                (let «b5ᵥ» : Int :=
                  (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «dsᵥ»);
                  (let «b6ᵥ» : Int :=
                    (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «dsᵥ»);
                    (let «b7ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress :=
                      (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «dsᵥ»);
                      (let «b8ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence :=
                        (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «dsᵥ»);
                        (let «b9ᵥ» : Int :=
                          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «dsᵥ»);
                          (let «b10ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload :=
                            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «dsᵥ»);
                            (let «b11ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes :=
                              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «dsᵥ»);
                              (let «b12ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest :=
                                (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «dsᵥ»);
                                (DamlLF.bindM
                                  (DamlLF.Builtin.greaterEq (α := Int) «aᵥ» (11 : Int))
                                  fun (a'21422 : Bool) =>
                                  (DamlLF.bindM
                                    (DamlLF.bindM
                                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_18»
                                      fun (a'21420 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                      (DamlLF.bindM
                                        (DamlLF.bindM
                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_17»
                                          fun (a'21418 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              (DamlLF.bindM
                                                (DamlLF.bindM
                                                  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                  fun (g'21289 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                  (g'21289 String))
                                                fun (g'21290 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                (g'21290 String))
                                              fun (a'21414 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                              (DamlLF.bindM
                                                (DamlLF.bindM
                                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_1»
                                                  fun (a'21291 : (Int → DamlLF.M (String → DamlLF.M String))) =>
                                                  (a'21291 «b1ᵥ»))
                                                fun (a'21415 : (String → DamlLF.M String)) =>
                                                (DamlLF.bindM
                                                  (DamlLF.bindM
                                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                    fun (a'21412 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                    (DamlLF.bindM
                                                      (DamlLF.bindM
                                                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_16»
                                                        fun (a'21410 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                        (DamlLF.bindM
                                                          (DamlLF.bindM
                                                            (DamlLF.bindM
                                                              (DamlLF.bindM
                                                                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                fun (g'21292 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                (g'21292 String))
                                                              fun (g'21293 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                              (g'21293 String))
                                                            fun (a'21406 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                            (DamlLF.bindM
                                                              (DamlLF.bindM
                                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_1»
                                                                fun (a'21294 : (Int → DamlLF.M (String → DamlLF.M String))) =>
                                                                (a'21294 «b2ᵥ»))
                                                              fun (a'21407 : (String → DamlLF.M String)) =>
                                                              (DamlLF.bindM
                                                                (DamlLF.bindM
                                                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                                  fun (a'21404 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                  (DamlLF.bindM
                                                                    (DamlLF.bindM
                                                                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_15»
                                                                      fun (a'21402 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                      (DamlLF.bindM
                                                                        (DamlLF.bindM
                                                                          (DamlLF.bindM
                                                                            (DamlLF.bindM
                                                                              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                              fun (g'21295 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                              (g'21295 String))
                                                                            fun (g'21296 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                            (g'21296 String))
                                                                          fun (a'21398 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                          (DamlLF.bindM
                                                                            (DamlLF.bindM
                                                                              (DamlLF.bindM
                                                                                ((DamlLF.LFStruct.S13.m_showsPrec «$$dShowᵥ») ())
                                                                                fun (f'21297 : (Int → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                                (f'21297 (0 : Int)))
                                                                              fun (f'21298 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M (String → DamlLF.M String))) =>
                                                                              (f'21298 «b3ᵥ»))
                                                                            fun (a'21399 : (String → DamlLF.M String)) =>
                                                                            (DamlLF.bindM
                                                                              (DamlLF.bindM
                                                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                                                fun (a'21396 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                (DamlLF.bindM
                                                                                  (DamlLF.bindM
                                                                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_14»
                                                                                    fun (a'21394 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                    (DamlLF.bindM
                                                                                      (DamlLF.bindM
                                                                                        (DamlLF.bindM
                                                                                          (DamlLF.bindM
                                                                                            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                                            fun (g'21299 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                                            (g'21299 String))
                                                                                          fun (g'21300 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                                          (g'21300 String))
                                                                                        fun (a'21390 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                                        (DamlLF.bindM
                                                                                          (DamlLF.bindM
                                                                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_1»
                                                                                            fun (a'21301 : (Int → DamlLF.M (String → DamlLF.M String))) =>
                                                                                            (a'21301 «b4ᵥ»))
                                                                                          fun (a'21391 : (String → DamlLF.M String)) =>
                                                                                          (DamlLF.bindM
                                                                                            (DamlLF.bindM
                                                                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                                                              fun (a'21388 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                              (DamlLF.bindM
                                                                                                (DamlLF.bindM
                                                                                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_13»
                                                                                                  fun (a'21386 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                  (DamlLF.bindM
                                                                                                    (DamlLF.bindM
                                                                                                      (DamlLF.bindM
                                                                                                        (DamlLF.bindM
                                                                                                          (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                                                          fun (g'21302 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                                                          (g'21302 String))
                                                                                                        fun (g'21303 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                                                        (g'21303 String))
                                                                                                      fun (a'21382 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                                                      (DamlLF.bindM
                                                                                                        (DamlLF.bindM
                                                                                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_1»
                                                                                                          fun (a'21304 : (Int → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                          (a'21304 «b5ᵥ»))
                                                                                                        fun (a'21383 : (String → DamlLF.M String)) =>
                                                                                                        (DamlLF.bindM
                                                                                                          (DamlLF.bindM
                                                                                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                                                                            fun (a'21380 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                            (DamlLF.bindM
                                                                                                              (DamlLF.bindM
                                                                                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_12»
                                                                                                                fun (a'21378 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                (DamlLF.bindM
                                                                                                                  (DamlLF.bindM
                                                                                                                    (DamlLF.bindM
                                                                                                                      (DamlLF.bindM
                                                                                                                        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                                                                        fun (g'21305 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                                                                        (g'21305 String))
                                                                                                                      fun (g'21306 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                                                                      (g'21306 String))
                                                                                                                    fun (a'21374 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                                                                    (DamlLF.bindM
                                                                                                                      (DamlLF.bindM
                                                                                                                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_1»
                                                                                                                        fun (a'21307 : (Int → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                        (a'21307 «b6ᵥ»))
                                                                                                                      fun (a'21375 : (String → DamlLF.M String)) =>
                                                                                                                      (DamlLF.bindM
                                                                                                                        (DamlLF.bindM
                                                                                                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                                                                                          fun (a'21372 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                          (DamlLF.bindM
                                                                                                                            (DamlLF.bindM
                                                                                                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_11»
                                                                                                                              fun (a'21370 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                              (DamlLF.bindM
                                                                                                                                (DamlLF.bindM
                                                                                                                                  (DamlLF.bindM
                                                                                                                                    (DamlLF.bindM
                                                                                                                                      (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                                                                                      fun (g'21308 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                                                                                      (g'21308 String))
                                                                                                                                    fun (g'21309 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                                                                                    (g'21309 String))
                                                                                                                                  fun (a'21366 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                                                                                  (DamlLF.bindM
                                                                                                                                    (DamlLF.bindM
                                                                                                                                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_1»
                                                                                                                                      fun (a'21310 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                      (a'21310 «b7ᵥ»))
                                                                                                                                    fun (a'21367 : (String → DamlLF.M String)) =>
                                                                                                                                    (DamlLF.bindM
                                                                                                                                      (DamlLF.bindM
                                                                                                                                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                                                                                                        fun (a'21364 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                        (DamlLF.bindM
                                                                                                                                          (DamlLF.bindM
                                                                                                                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_10»
                                                                                                                                            fun (a'21362 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                            (DamlLF.bindM
                                                                                                                                              (DamlLF.bindM
                                                                                                                                                (DamlLF.bindM
                                                                                                                                                  (DamlLF.bindM
                                                                                                                                                    (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                                                                                                    fun (g'21311 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                                                                                                    (g'21311 String))
                                                                                                                                                  fun (g'21312 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                                                                                                  (g'21312 String))
                                                                                                                                                fun (a'21358 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                                                                                                (DamlLF.bindM
                                                                                                                                                  (DamlLF.bindM
                                                                                                                                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_2»
                                                                                                                                                    fun (a'21313 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                    (a'21313 «b8ᵥ»))
                                                                                                                                                  fun (a'21359 : (String → DamlLF.M String)) =>
                                                                                                                                                  (DamlLF.bindM
                                                                                                                                                    (DamlLF.bindM
                                                                                                                                                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                                                                                                                      fun (a'21356 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                      (DamlLF.bindM
                                                                                                                                                        (DamlLF.bindM
                                                                                                                                                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_9»
                                                                                                                                                          fun (a'21354 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                          (DamlLF.bindM
                                                                                                                                                            (DamlLF.bindM
                                                                                                                                                              (DamlLF.bindM
                                                                                                                                                                (DamlLF.bindM
                                                                                                                                                                  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                                                                                                                  fun (g'21314 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                                                                                                                  (g'21314 String))
                                                                                                                                                                fun (g'21315 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                                                                                                                (g'21315 String))
                                                                                                                                                              fun (a'21350 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                                                                                                              (DamlLF.bindM
                                                                                                                                                                (DamlLF.bindM
                                                                                                                                                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_1»
                                                                                                                                                                  fun (a'21316 : (Int → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                  (a'21316 «b9ᵥ»))
                                                                                                                                                                fun (a'21351 : (String → DamlLF.M String)) =>
                                                                                                                                                                (DamlLF.bindM
                                                                                                                                                                  (DamlLF.bindM
                                                                                                                                                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                                                                                                                                    fun (a'21348 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                    (DamlLF.bindM
                                                                                                                                                                      (DamlLF.bindM
                                                                                                                                                                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_8»
                                                                                                                                                                        fun (a'21346 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                        (DamlLF.bindM
                                                                                                                                                                          (DamlLF.bindM
                                                                                                                                                                            (DamlLF.bindM
                                                                                                                                                                              (DamlLF.bindM
                                                                                                                                                                                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                                                                                                                                fun (g'21317 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                                                                                                                                (g'21317 String))
                                                                                                                                                                              fun (g'21318 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                                                                                                                              (g'21318 String))
                                                                                                                                                                            fun (a'21342 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                                                                                                                            (DamlLF.bindM
                                                                                                                                                                              (DamlLF.bindM
                                                                                                                                                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_3»
                                                                                                                                                                                fun (a'21319 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                                (a'21319 «b10ᵥ»))
                                                                                                                                                                              fun (a'21343 : (String → DamlLF.M String)) =>
                                                                                                                                                                              (DamlLF.bindM
                                                                                                                                                                                (DamlLF.bindM
                                                                                                                                                                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                                                                                                                                                  fun (a'21340 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                                  (DamlLF.bindM
                                                                                                                                                                                    (DamlLF.bindM
                                                                                                                                                                                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_7»
                                                                                                                                                                                      fun (a'21338 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                                      (DamlLF.bindM
                                                                                                                                                                                        (DamlLF.bindM
                                                                                                                                                                                          (DamlLF.bindM
                                                                                                                                                                                            (DamlLF.bindM
                                                                                                                                                                                              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                                                                                                                                              fun (g'21320 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                                                                                                                                              (g'21320 String))
                                                                                                                                                                                            fun (g'21321 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                                                                                                                                            (g'21321 String))
                                                                                                                                                                                          fun (a'21334 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                                                                                                                                          (DamlLF.bindM
                                                                                                                                                                                            (DamlLF.bindM
                                                                                                                                                                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_4»
                                                                                                                                                                                              fun (a'21322 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                                              (a'21322 «b11ᵥ»))
                                                                                                                                                                                            fun (a'21335 : (String → DamlLF.M String)) =>
                                                                                                                                                                                            (DamlLF.bindM
                                                                                                                                                                                              (DamlLF.bindM
                                                                                                                                                                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_6»
                                                                                                                                                                                                fun (a'21332 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                                                (DamlLF.bindM
                                                                                                                                                                                                  (DamlLF.bindM
                                                                                                                                                                                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_6»
                                                                                                                                                                                                    fun (a'21330 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                                                    (DamlLF.bindM
                                                                                                                                                                                                      (DamlLF.bindM
                                                                                                                                                                                                        (DamlLF.bindM
                                                                                                                                                                                                          (DamlLF.bindM
                                                                                                                                                                                                            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                                                                                                                                                            fun (g'21323 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                                                                                                                                                            (g'21323 String))
                                                                                                                                                                                                          fun (g'21324 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                                                                                                                                                          (g'21324 String))
                                                                                                                                                                                                        fun (a'21326 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                                                                                                                                                        (DamlLF.bindM
                                                                                                                                                                                                          (DamlLF.bindM
                                                                                                                                                                                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec1_5»
                                                                                                                                                                                                            fun (a'21325 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                                                            (a'21325 «b12ᵥ»))
                                                                                                                                                                                                          fun (a'21327 : (String → DamlLF.M String)) =>
                                                                                                                                                                                                          (DamlLF.bindM
                                                                                                                                                                                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$$$sc_$$cshowsPrec_4»
                                                                                                                                                                                                            fun (a'21328 : (String → DamlLF.M String)) =>
                                                                                                                                                                                                            (DamlLF.bindM
                                                                                                                                                                                                              (a'21326 a'21327)
                                                                                                                                                                                                              fun (f'21329 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                                                              (f'21329 a'21328)))))
                                                                                                                                                                                                      fun (a'21331 : (String → DamlLF.M String)) =>
                                                                                                                                                                                                      (a'21330 a'21331)))
                                                                                                                                                                                                  fun (a'21333 : (String → DamlLF.M String)) =>
                                                                                                                                                                                                  (a'21332 a'21333)))
                                                                                                                                                                                              fun (a'21336 : (String → DamlLF.M String)) =>
                                                                                                                                                                                              (DamlLF.bindM
                                                                                                                                                                                                (a'21334 a'21335)
                                                                                                                                                                                                fun (f'21337 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                                                (f'21337 a'21336)))))
                                                                                                                                                                                        fun (a'21339 : (String → DamlLF.M String)) =>
                                                                                                                                                                                        (a'21338 a'21339)))
                                                                                                                                                                                    fun (a'21341 : (String → DamlLF.M String)) =>
                                                                                                                                                                                    (a'21340 a'21341)))
                                                                                                                                                                                fun (a'21344 : (String → DamlLF.M String)) =>
                                                                                                                                                                                (DamlLF.bindM
                                                                                                                                                                                  (a'21342 a'21343)
                                                                                                                                                                                  fun (f'21345 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                                  (f'21345 a'21344)))))
                                                                                                                                                                          fun (a'21347 : (String → DamlLF.M String)) =>
                                                                                                                                                                          (a'21346 a'21347)))
                                                                                                                                                                      fun (a'21349 : (String → DamlLF.M String)) =>
                                                                                                                                                                      (a'21348 a'21349)))
                                                                                                                                                                  fun (a'21352 : (String → DamlLF.M String)) =>
                                                                                                                                                                  (DamlLF.bindM
                                                                                                                                                                    (a'21350 a'21351)
                                                                                                                                                                    fun (f'21353 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                                    (f'21353 a'21352)))))
                                                                                                                                                            fun (a'21355 : (String → DamlLF.M String)) =>
                                                                                                                                                            (a'21354 a'21355)))
                                                                                                                                                        fun (a'21357 : (String → DamlLF.M String)) =>
                                                                                                                                                        (a'21356 a'21357)))
                                                                                                                                                    fun (a'21360 : (String → DamlLF.M String)) =>
                                                                                                                                                    (DamlLF.bindM
                                                                                                                                                      (a'21358 a'21359)
                                                                                                                                                      fun (f'21361 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                                      (f'21361 a'21360)))))
                                                                                                                                              fun (a'21363 : (String → DamlLF.M String)) =>
                                                                                                                                              (a'21362 a'21363)))
                                                                                                                                          fun (a'21365 : (String → DamlLF.M String)) =>
                                                                                                                                          (a'21364 a'21365)))
                                                                                                                                      fun (a'21368 : (String → DamlLF.M String)) =>
                                                                                                                                      (DamlLF.bindM
                                                                                                                                        (a'21366 a'21367)
                                                                                                                                        fun (f'21369 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                                        (f'21369 a'21368)))))
                                                                                                                                fun (a'21371 : (String → DamlLF.M String)) =>
                                                                                                                                (a'21370 a'21371)))
                                                                                                                            fun (a'21373 : (String → DamlLF.M String)) =>
                                                                                                                            (a'21372 a'21373)))
                                                                                                                        fun (a'21376 : (String → DamlLF.M String)) =>
                                                                                                                        (DamlLF.bindM
                                                                                                                          (a'21374 a'21375)
                                                                                                                          fun (f'21377 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                                          (f'21377 a'21376)))))
                                                                                                                  fun (a'21379 : (String → DamlLF.M String)) =>
                                                                                                                  (a'21378 a'21379)))
                                                                                                              fun (a'21381 : (String → DamlLF.M String)) =>
                                                                                                              (a'21380 a'21381)))
                                                                                                          fun (a'21384 : (String → DamlLF.M String)) =>
                                                                                                          (DamlLF.bindM
                                                                                                            (a'21382 a'21383)
                                                                                                            fun (f'21385 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                                            (f'21385 a'21384)))))
                                                                                                    fun (a'21387 : (String → DamlLF.M String)) =>
                                                                                                    (a'21386 a'21387)))
                                                                                                fun (a'21389 : (String → DamlLF.M String)) =>
                                                                                                (a'21388 a'21389)))
                                                                                            fun (a'21392 : (String → DamlLF.M String)) =>
                                                                                            (DamlLF.bindM
                                                                                              (a'21390 a'21391)
                                                                                              fun (f'21393 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                              (f'21393 a'21392)))))
                                                                                      fun (a'21395 : (String → DamlLF.M String)) =>
                                                                                      (a'21394 a'21395)))
                                                                                  fun (a'21397 : (String → DamlLF.M String)) =>
                                                                                  (a'21396 a'21397)))
                                                                              fun (a'21400 : (String → DamlLF.M String)) =>
                                                                              (DamlLF.bindM
                                                                                (a'21398 a'21399)
                                                                                fun (f'21401 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                                (f'21401 a'21400)))))
                                                                        fun (a'21403 : (String → DamlLF.M String)) =>
                                                                        (a'21402 a'21403)))
                                                                    fun (a'21405 : (String → DamlLF.M String)) =>
                                                                    (a'21404 a'21405)))
                                                                fun (a'21408 : (String → DamlLF.M String)) =>
                                                                (DamlLF.bindM
                                                                  (a'21406 a'21407)
                                                                  fun (f'21409 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                  (f'21409 a'21408)))))
                                                          fun (a'21411 : (String → DamlLF.M String)) =>
                                                          (a'21410 a'21411)))
                                                      fun (a'21413 : (String → DamlLF.M String)) =>
                                                      (a'21412 a'21413)))
                                                  fun (a'21416 : (String → DamlLF.M String)) =>
                                                  (DamlLF.bindM
                                                    (a'21414 a'21415)
                                                    fun (f'21417 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                    (f'21417 a'21416)))))
                                            fun (a'21419 : (String → DamlLF.M String)) =>
                                            (a'21418 a'21419)))
                                        fun (a'21421 : (String → DamlLF.M String)) =>
                                        (a'21420 a'21421)))
                                    fun (a'21423 : (String → DamlLF.M String)) =>
                                    (DamlLF.bindM
                                      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showParen a'21422)
                                      fun (f'21424 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                      (f'21424 a'21423)))))))))))))))))))))

mutual
/-- Daml-LF value Wormhole.Core.VAA:$$cshowList1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshowList1» (fuel : Nat) : DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)
      fun (a'21425 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fShowVAA» fuel)
        fun (a'21426 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)) =>
        (a'21425 a'21426)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.VAA:$$fShowVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fShowVAA» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshow1» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshowList1» fuel)) (fun («_ᵥ» : Unit) =>
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshowsPrec1») : (DamlLF.LFStruct.S13 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M String)) (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M (String → DamlLF.M String)))))))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.VAA:$$cshow1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$cshow1» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)
      fun (a'21427 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M String))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fShowVAA» fuel)
        fun (a'21428 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)) =>
        (a'21427 a'21428)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022body$u0022VAAHexBytes -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022body$u0022VAAHexBytes» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S580 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022consistencyLevel$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022consistencyLevel$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S500 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022emitterAddress$u0022VAAEmitterAddress -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022emitterAddress$u0022VAAEmitterAddress» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S502 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022emitterChain$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022emitterChain$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S581 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022guardianIndex$u0022SignatureInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022guardianIndex$u0022SignatureInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S582 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.guardianIndex «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022guardianSetIndex$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022guardianSetIndex$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S291 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022hash$u0022VAAVaaDigest -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022hash$u0022VAAVaaDigest» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S583 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022nonce$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022nonce$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S522 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022payload$u0022VAAMessagePayload -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022payload$u0022VAAMessagePayload» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S524 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022r$u0022SignatureEcdsaSignatureR -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022r$u0022SignatureEcdsaSignatureR» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S584 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.r «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022s$u0022SignatureEcdsaSignatureS -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022s$u0022SignatureEcdsaSignatureS» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S585 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.s «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022sequence$u0022VAAVaaSequence -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022sequence$u0022VAAVaaSequence» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S531 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022signatures$u0022VAA$u005b$u005d -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022signatures$u0022VAA$u005b$u005d» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S586 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022timestamp$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022timestamp$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S587 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022v$u0022SignatureInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022v$u0022SignatureInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S588 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.v «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.VAA:$$fGetField$u0022version$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fGetField$u0022version$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S589 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S604.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
      (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v1ᵥ»))))) : (DamlLF.LFStruct.S604 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022body$u0022VAAHexBytes -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022body$u0022VAAHexBytes» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S580 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022consistencyLevel$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022consistencyLevel$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S500 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022emitterAddress$u0022VAAEmitterAddress -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022emitterAddress$u0022VAAEmitterAddress» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S502 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022emitterChain$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022emitterChain$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S581 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022guardianIndex$u0022SignatureInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022guardianIndex$u0022SignatureInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S582 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.r «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.s «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.v «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022guardianSetIndex$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022guardianSetIndex$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S291 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022hash$u0022VAAVaaDigest -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022hash$u0022VAAVaaDigest» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S583 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022nonce$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022nonce$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S522 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022payload$u0022VAAMessagePayload -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022payload$u0022VAAMessagePayload» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S524 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022r$u0022SignatureEcdsaSignatureR -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022r$u0022SignatureEcdsaSignatureR» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S584 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.guardianIndex «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.s «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.v «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022s$u0022SignatureEcdsaSignatureS -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022s$u0022SignatureEcdsaSignatureS» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S585 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.guardianIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.r «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.v «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022sequence$u0022VAAVaaSequence -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022sequence$u0022VAAVaaSequence» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S531 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022signatures$u0022VAA$u005b$u005d -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022signatures$u0022VAA$u005b$u005d» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S586 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022timestamp$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022timestamp$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S587 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v2ᵥ») «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022v$u0022SignatureInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022v$u0022SignatureInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S588 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.mk (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.guardianIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.r «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.s «$$$$v2ᵥ») «$$$$v1ᵥ»))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)))))

/-- Daml-LF value Wormhole.Core.VAA:$$fSetField$u0022version$u0022VAAInt -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$fSetField$u0022version$u0022VAAInt» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (DamlLF.LFStruct.S589 Unit)) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA Int) :=
  (DamlLF.LFStruct.S615.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («$$$$v1ᵥ» : Int) =>
      (DamlLF.pureM (fun («$$$$v2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
        (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk «$$$$v1ᵥ» (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «$$$$v2ᵥ») (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «$$$$v2ᵥ»)))))))) : (DamlLF.LFStruct.S615 (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA)))))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003abody$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003abody$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003aconsistencyLevel$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003aconsistencyLevel$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003aemitterAddress$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003aemitterAddress$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003aemitterChain$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003aemitterChain$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003aguardianIndex$u003aSignature -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003aguardianIndex$u003aSignature» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.guardianIndex «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003aguardianSetIndex$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003aguardianSetIndex$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003ahash$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003ahash$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003anonce$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003anonce$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003apayload$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003apayload$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003ar$u003aSignature -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003ar$u003aSignature» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.r «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003as$u003aSignature -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003as$u003aSignature» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.s «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003asequence$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003asequence$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003asignatures$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003asignatures$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003atimestamp$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003atimestamp$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003av$u003aSignature -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003av$u003aSignature» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.v «dsᵥ»)))

/-- Daml-LF value Wormhole.Core.VAA:$$sel$u003aversion$u003aVAA -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.«$$sel$u003aversion$u003aVAA» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version «dsᵥ»)))

end
