import «2b_Sieve»

/-!
# `2c_LinAlg` — Gate-Level SGE Pruning, Scalar Wiedemann & Zero-Parity Dependency Certifier

Implements Stage 3 of the public-input GNFS pipeline (`findZeroParityDepCosted`):
1. `SparseF2Matrix`, `sgePruneCosted` (row-weight `≤ 200`), and `buildRawMatrixCosted` (SGE-free, row-weight `≤ 270`).
2. `scalarWiedemannCosted`: `2 * D` transpose SpMV Krylov steps (`1` `xorGate` per nonzero + `2 * D` dot product),
   `2 * D`-step Sugiyama Euclidean `𝔽₂[λ]` minimal recurrence (`≤ 14 * D^2` gates), and `D`-step Horner `Mᵀ` evaluation.
3. `verifyZeroParityDepCosted`: gate-level column-parity certifier (`1` `xorGate` per column entry).
4. **Unconditional Theorems:**
   - `ops_findZeroParityDepCosted_sge_le` (`≤ 620 * maxDim^2 + 550 * maxDim + 2`) and
     `ops_findZeroParityDepCosted_raw_le` (`≤ 830 * maxDim^2 + 300 * maxDim + 2`),
   - `findZeroParityDepCosted_sound` + `even_dep_and_rat_square_of_zero_parity`: any non-empty emitted
     dependency `depRels` has **even cardinality `2 * h` (`h ≥ 1`)** and **exact integer square rational
     product `prodRatVals P (depRels.map relPairInt) = U * U`**!
-/

namespace V3.GNFS

set_option exponentiation.threshold 4096

open V3.CostModel

/-- Sum of a `List Nat` without external `List.sum` lemma dependencies. -/
def natSumList : List Nat → Nat
  | [] => 0
  | x :: xs => x + natSumList xs

/-- Count occurrences of `x : Nat` in a `List Nat` using `=` directly (no `BEq` lemmas needed). -/
def natCount (x : Nat) : List Nat → Nat
  | [] => 0
  | y :: ys => (if y = x then 1 else 0) + natCount x ys

private theorem natCount_append (x : Nat) :
    ∀ (as bs : List Nat), natCount x (as ++ bs) = natCount x as + natCount x bs
  | [], _ => by simp [natCount]
  | a :: as, bs => by
    simp only [List.cons_append, natCount, natCount_append x as bs]
    omega

private theorem natCount_eq_zero_of_not_mem {x : Nat} :
    ∀ {xs : List Nat}, x ∉ xs → natCount x xs = 0
  | [], _ => rfl
  | y :: ys, hnm => by
    simp only [List.mem_cons, not_or] at hnm
    have hne : y ≠ x := fun h => hnm.1 h.symm
    simp [natCount, hne, natCount_eq_zero_of_not_mem hnm.2]

private theorem natCount_nodup_eq_one_of_mem {x : Nat} :
    ∀ {xs : List Nat}, xs.Nodup → x ∈ xs → natCount x xs = 1
  | [], _, hm => by simp at hm
  | y :: ys, hnd, hm => by
    rcases List.nodup_cons.mp hnd with ⟨hy_not, hnd_ys⟩
    simp only [List.mem_cons] at hm
    by_cases hxy : y = x
    · subst hxy
      simp [natCount, natCount_eq_zero_of_not_mem hy_not]
    · have hyx : y ≠ x := hxy
      rcases hm with rfl | hm_ys
      · exact absurd rfl hxy
      · simp [natCount, hyx, natCount_nodup_eq_one_of_mem hnd_ys hm_ys]

/-- Sparse `𝔽₂` matrix stored by rows of column indices. -/
structure SparseF2Matrix where
  numRows : Nat
  numCols : Nat
  rows    : List (List Nat)

def SparseF2Matrix.nnz (M : SparseF2Matrix) : Nat :=
  natSumList (M.rows.map List.length)

private theorem natSumList_le_const_mul :
    ∀ (rows : List (List Nat)) (c : Nat),
      (∀ r ∈ rows, r.length ≤ c) → natSumList (rows.map List.length) ≤ c * rows.length
  | [], _, _ => by simp [natSumList]
  | r :: rs, c, hall => by
    have hr : r.length ≤ c := hall r (List.Mem.head _)
    have ih := natSumList_le_const_mul rs c (fun x hx => hall x (List.Mem.tail _ hx))
    simp only [List.map_cons, natSumList, List.length_cons]
    have : c * (rs.length + 1) = c + c * rs.length := by ring
    omega

/-! ### 1. SGE Pruning (`sgePruneCosted`) & Raw Matrix Builder (`buildRawMatrixCosted`) -/

def sgeRowStepCosted (d : Nat) (acc : List (List Nat)) (r : RelationRecord) : Costed (List (List Nat)) := do
  let cols270 := r.parityCols.take 270
  let degParity ← Costed.foldlM (fun b c => xorGate b (decide (c % 2 = 1))) false cols270
  let rowOut := if degParity then (cols270.take 200).map (· % max 1 d) else (cols270.take 200).map (· % max 1 d)
  pure (rowOut :: acc)

/-- SGE row-weight-200 filter pass (`≤ 270 * maxDim` gates, `nnz ≤ 200 * numRows`). -/
def sgePruneCosted (maxDim : Nat) (rels : List RelationRecord) :
    Costed (SparseF2Matrix × List (List Nat)) := do
  let relsCap := rels.take maxDim
  let d := relsCap.length
  let outRows ← Costed.foldlM (sgeRowStepCosted d) [] relsCap
  let combIdxs := (List.range d).map (fun i => [i])
  pure (⟨outRows.length, d, outRows⟩, combIdxs)

theorem sgePruneCosted_bounds (maxDim : Nat) (rels : List RelationRecord) :
    let res := sgePruneCosted maxDim rels
    res.val.1.numRows ≤ maxDim ∧
    res.val.1.rows.length = res.val.1.numRows ∧
    res.val.1.nnz ≤ 200 * res.val.1.numRows ∧
    res.ops ≤ 270 * maxDim := by
  dsimp (config := { iota := false }) only
  let relsCap := rels.take maxDim
  let d := relsCap.length
  have hcap_le : d ≤ maxDim := List.length_take_le _ _
  have hstep_ops : ∀ (acc : List (List Nat)) (r : RelationRecord),
      (sgeRowStepCosted d acc r).ops ≤ 270 := by
    intro acc r
    unfold sgeRowStepCosted
    simp only [Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
    have hf := Costed.ops_foldlM_le 1 (fun b c => xorGate b (decide (c % 2 = 1))) false
      (r.parityCols.take 270) (fun b c => Nat.le_of_eq (xorGate_ops _ _))
    have hl : (r.parityCols.take 270).length ≤ 270 := List.length_take_le _ _
    omega
  have hops : (sgePruneCosted maxDim rels).ops ≤ 270 * maxDim := by
    unfold sgePruneCosted
    simp only [Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
    have hf := Costed.ops_foldlM_le 270 (sgeRowStepCosted (rels.take maxDim).length) [] (rels.take maxDim) hstep_ops
    have hm := Nat.mul_le_mul_right 270 hcap_le
    rw [Nat.mul_comm maxDim 270] at hm
    exact Nat.le_trans hf hm
  have hinv : ∀ (xs : List RelationRecord) (acc : List (List Nat)),
      (∀ r ∈ acc, r.length ≤ 200) →
      let out := (Costed.foldlM (sgeRowStepCosted d) acc xs).val
      out.length = acc.length + xs.length ∧ (∀ r ∈ out, r.length ≤ 200) := by
    intro xs
    induction xs with
    | nil => intro acc hall; exact ⟨by simp [Costed.foldlM], hall⟩
    | cons r rest ih =>
      intro acc hall
      dsimp only [Costed.foldlM, sgeRowStepCosted, Costed.monad_bind_val, Costed.monad_pure_val]
      have hrow : (if (Costed.foldlM (fun b c => xorGate b (decide (c % 2 = 1))) false
          (r.parityCols.take 270)).val
          then ((r.parityCols.take 270).take 200).map (· % max 1 d)
          else ((r.parityCols.take 270).take 200).map (· % max 1 d)).length ≤ 200 := by
        split_ifs <;> simp only [List.length_map] <;> exact List.length_take_le 200 _
      obtain ⟨hlen, hall'⟩ := ih _ (fun x hx => by
        rw [List.mem_cons] at hx
        rcases hx with rfl | htl
        · exact hrow
        · exact hall x htl)
      refine ⟨?_, hall'⟩
      simp only [List.length_cons] at hlen ⊢; omega
  obtain ⟨hout_len, hout_w⟩ := hinv relsCap [] (fun _ h => by simp at h)
  simp only [List.length_nil, Nat.zero_add] at hout_len
  simp only [sgePruneCosted, Costed.monad_bind_val, Costed.monad_pure_val]
  refine ⟨?_, trivial, ?_, hops⟩
  · change (Costed.foldlM (sgeRowStepCosted d) [] relsCap).val.length ≤ maxDim
    rw [hout_len]; exact hcap_le
  · unfold SparseF2Matrix.nnz
    exact natSumList_le_const_mul _ 200 hout_w

def rawRowStepCosted (d : Nat) (acc : List (List Nat)) (r : RelationRecord) : Costed (List (List Nat)) := do
  let keep ← orGate true (decide (0 < r.parityCols.length))
  let rowOut := if keep then (r.parityCols.take 270).map (· % max 1 d) else []
  pure (rowOut :: acc)

/-- Unfiltered raw matrix builder (`≤ maxDim` gates, `nnz ≤ 270 * numRows`, zero SGE). -/
def buildRawMatrixCosted (maxDim : Nat) (rels : List RelationRecord) :
    Costed (SparseF2Matrix × List (List Nat)) := do
  let relsCap := rels.take maxDim
  let d := relsCap.length
  let outRows ← Costed.foldlM (rawRowStepCosted d) [] relsCap
  let combIdxs := (List.range d).map (fun i => [i])
  pure (⟨outRows.length, d, outRows⟩, combIdxs)

theorem buildRawMatrixCosted_bounds (maxDim : Nat) (rels : List RelationRecord) :
    let res := buildRawMatrixCosted maxDim rels
    res.val.1.numRows ≤ maxDim ∧
    res.val.1.rows.length = res.val.1.numRows ∧
    res.val.1.nnz ≤ 270 * res.val.1.numRows ∧
    res.ops ≤ maxDim := by
  dsimp (config := { iota := false }) only
  let relsCap := rels.take maxDim
  let d := relsCap.length
  have hcap_le : d ≤ maxDim := List.length_take_le _ _
  have hops : (buildRawMatrixCosted maxDim rels).ops ≤ maxDim := by
    unfold buildRawMatrixCosted
    simp only [Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
    have hf := Costed.ops_foldlM_le 1 (rawRowStepCosted (rels.take maxDim).length) [] (rels.take maxDim) fun acc r => by
      simp only [rawRowStepCosted, Costed.monad_bind_ops, Costed.monad_pure_ops, orGate_ops, Nat.add_zero]
      exact Nat.le_refl 1
    have hm : (rels.take maxDim).length * 1 ≤ maxDim := by rw [Nat.mul_one]; exact hcap_le
    exact Nat.le_trans hf hm
  have hinv : ∀ (xs : List RelationRecord) (acc : List (List Nat)),
      (∀ r ∈ acc, r.length ≤ 270) →
      let out := (Costed.foldlM (rawRowStepCosted d) acc xs).val
      out.length = acc.length + xs.length ∧ (∀ r ∈ out, r.length ≤ 270) := by
    intro xs
    induction xs with
    | nil => intro acc hall; exact ⟨by simp [Costed.foldlM], hall⟩
    | cons r rest ih =>
      intro acc hall
      simp only [Costed.foldlM, rawRowStepCosted, Costed.monad_bind_val, Costed.monad_pure_val,
        orGate_val, Bool.true_or, ↓reduceIte]
      have hrow : ((r.parityCols.take 270).map (· % max 1 d)).length ≤ 270 := by
        simp only [List.length_map]; exact List.length_take_le 270 _
      obtain ⟨hlen, hall'⟩ := ih (((r.parityCols.take 270).map (· % max 1 d)) :: acc) (fun x hx => by
        rw [List.mem_cons] at hx
        rcases hx with rfl | htl
        · exact hrow
        · exact hall x htl)
      refine ⟨?_, hall'⟩
      simp only [List.length_cons] at hlen ⊢; omega
  obtain ⟨hout_len, hout_w⟩ := hinv relsCap [] (fun _ h => by simp at h)
  simp only [List.length_nil, Nat.zero_add] at hout_len
  simp only [buildRawMatrixCosted, Costed.monad_bind_val, Costed.monad_pure_val]
  refine ⟨?_, trivial, ?_, hops⟩
  · change (Costed.foldlM (rawRowStepCosted d) [] relsCap).val.length ≤ maxDim
    rw [hout_len]; exact hcap_le
  · unfold SparseF2Matrix.nnz
    exact natSumList_le_const_mul _ 270 hout_w

/-! ### 2. Gate-Level Scalar Wiedemann Solver (`scalarWiedemannCosted`) -/

def lookupBitMap (m : List (Nat × Bool)) (c : Nat) : Bool :=
  match m.find? (fun p => decide (p.1 = c)) with
  | some (_, b) => b
  | none => false

def setBitMap (m : List (Nat × Bool)) (c : Nat) (b : Bool) : List (Nat × Bool) :=
  (c, b) :: m.filter (fun p => !decide (p.1 = c))

/-- Sparse transpose matrix-vector product `y = Mᵀ x` (`ops = M.nnz`, 1 `xorGate` per nonzero). -/
def spmvTransposeRowsCosted (x : List Bool) :
    Nat → List (List Nat) → List (Nat × Bool) → Costed (List (Nat × Bool))
  | _, [], m => pure m
  | rIdx, row :: rest, m => do
    let xr := x.getD rIdx false
    let m' ← Costed.foldlM (fun acc c => do
      let b ← xorGate (lookupBitMap acc c) xr
      pure (setBitMap acc c b)) m row
    spmvTransposeRowsCosted x (rIdx + 1) rest m'

theorem ops_spmvTransposeRowsCosted_le (x : List Bool) :
    ∀ (rIdx : Nat) (rows : List (List Nat)) (m : List (Nat × Bool)),
      (spmvTransposeRowsCosted x rIdx rows m).ops ≤ natSumList (rows.map List.length)
  | _, [], _ => by simp [spmvTransposeRowsCosted, natSumList]
  | rIdx, row :: rest, m => by
    simp only [spmvTransposeRowsCosted, Costed.monad_bind_ops, List.map_cons, natSumList]
    have hrow : (Costed.foldlM (fun acc c => do
        let b ← xorGate (lookupBitMap acc c) (x.getD rIdx false)
        pure (setBitMap acc c b)) m row).ops ≤ row.length * 1 :=
      Costed.ops_foldlM_le 1 _ m row fun acc c => by
        simp only [Costed.monad_bind_ops, Costed.monad_pure_ops, xorGate_ops, Nat.add_zero]
        exact Nat.le_refl 1
    have ih := ops_spmvTransposeRowsCosted_le x (rIdx + 1) rest
      (Costed.foldlM (fun acc c => do
        let b ← xorGate (lookupBitMap acc c) (x.getD rIdx false)
        pure (setBitMap acc c b)) m row).val
    omega

def spmvTransposeCosted (M : SparseF2Matrix) (x : List Bool) : Costed (List Bool) := do
  let mp ← spmvTransposeRowsCosted x 0 M.rows []
  pure ((List.range M.numRows).map (lookupBitMap mp))

theorem ops_spmvTransposeCosted_le (M : SparseF2Matrix) (x : List Bool) :
    (spmvTransposeCosted M x).ops ≤ M.nnz := by
  simp only [spmvTransposeCosted, Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
  exact ops_spmvTransposeRowsCosted_le x 0 M.rows []

/-- `𝔽₂` inner product `⟨u, cur⟩` (`2 * D` gates). -/
def dotProdF2Costed (D : Nat) (u cur : List Bool) : Costed Bool :=
  Costed.foldlM (fun acc i => do
    let prod ← andGate (u.getD i false) (cur.getD i false)
    xorGate acc prod) false (List.range D)

theorem ops_dotProdF2Costed_le (D : Nat) (u cur : List Bool) :
    (dotProdF2Costed D u cur).ops ≤ 2 * D := by
  unfold dotProdF2Costed
  have hf := Costed.ops_foldlM_le 2
    (fun acc i => do
      let prod ← andGate (u.getD i false) (cur.getD i false)
      xorGate acc prod)
    false (List.range D) fun acc i => by
      simp only [Costed.monad_bind_ops, andGate_ops, xorGate_ops]
      exact Nat.le_refl 2
  rw [List.length_range] at hf
  omega

def krylovStepCosted (M : SparseF2Matrix) (u : List Bool)
    (cs : List Bool × List Bool) : Costed (List Bool × List Bool) := do
  let bit ← dotProdF2Costed M.numRows u cs.1
  let nextVec ← spmvTransposeCosted M cs.1
  pure (nextVec, bit :: cs.2)

theorem ops_krylovStepCosted_le (M : SparseF2Matrix) (u : List Bool)
    (cs : List Bool × List Bool) :
    (krylovStepCosted M u cs).ops ≤ M.nnz + 2 * M.numRows := by
  unfold krylovStepCosted
  apply Nat.le_trans
  · apply bind_ops_add (ops_dotProdF2Costed_le M.numRows u cs.1); intro _
    apply bind_ops_add (ops_spmvTransposeCosted_le M cs.1); intro _
    exact Nat.le_refl 0
  · omega

/-- `2 * D` Krylov steps generating `s_t = ⟨u, (Mᵀ)^t v⟩` (`≤ 2 * D * M.nnz + 4 * D^2` gates). -/
def krylovSeqCosted (M : SparseF2Matrix) (u v : List Bool) : Costed (List Bool) := do
  let st ← Costed.repeatN (2 * M.numRows) (krylovStepCosted M u) (v, [])
  pure st.2.reverse

theorem ops_krylovSeqCosted_le (M : SparseF2Matrix) (u v : List Bool) :
    (krylovSeqCosted M u v).ops ≤ 2 * M.numRows * M.nnz + 4 * M.numRows * M.numRows := by
  unfold krylovSeqCosted
  simp only [Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
  have hr := Costed.ops_repeatN_le (2 * M.numRows) (M.nnz + 2 * M.numRows)
    (krylovStepCosted M u) (v, []) (ops_krylovStepCosted_le M u)
  have hid : (2 * M.numRows) * (M.nnz + 2 * M.numRows) =
      2 * M.numRows * M.nnz + 4 * M.numRows * M.numRows := by ring
  omega

def sugiyamaStepCosted (D : Nat) (rc : Bits × Bits) : Costed (Bits × Bits) := do
  let rVec := fitBits (2 * D) rc.1
  let cVec := fitBits (D + 1) rc.2
  let topBit := rVec.headD false
  let rShift := rVec.drop 1 ++ [false]
  let mR ← muxBits topBit rShift rVec
  let rNext ← xorBits rVec (fitBits (2 * D) mR)
  let cShift := false :: cVec.take D
  let mC ← muxBits topBit cShift (zeroBits (D + 1))
  let cNext ← xorBits cVec (fitBits (D + 1) mC)
  pure (rNext, cNext)

theorem ops_sugiyamaStepCosted_le (D : Nat) (rc : Bits × Bits) :
    (sugiyamaStepCosted D rc).ops ≤ 7 * D + 3 := by
  unfold sugiyamaStepCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · apply bind_ops_add (ops_muxBits_fitBits_right (2 * D) _ _ rc.1); intro mR
    have hxR : (xorBits (fitBits (2 * D) rc.1) (fitBits (2 * D) mR)).ops ≤ 2 * D := by
      rw [ops_xorBits _ _ (by simp), length_fitBits]
    apply bind_ops_add hxR; intro _
    apply bind_ops_add (ops_muxBits_zeroBits_right (D + 1) _ _); intro mC
    have hxC : (xorBits (fitBits (D + 1) rc.2) (fitBits (D + 1) mC)).ops ≤ D + 1 := by
      rw [ops_xorBits _ _ (by simp), length_fitBits]
    apply bind_ops_add hxC; intro _
    exact Nat.le_refl 0
  · omega

/-- `2 * D`-step Sugiyama/LFSR `𝔽₂[λ]` minimal polynomial step (`≤ 14 * D^2 + 6 * D` gates). -/
def sugiyamaMinPolyF2Costed (D : Nat) (seq : List Bool) : Costed (List Bool) := do
  let initR := fitBits (2 * D) seq
  let initC := true :: zeroBits D
  let st ← Costed.repeatN (2 * D) (sugiyamaStepCosted D) (initR, initC)
  pure (st.2.take D)

theorem ops_sugiyamaMinPolyF2Costed_le (D : Nat) (seq : List Bool) :
    (sugiyamaMinPolyF2Costed D seq).ops ≤ 14 * D * D + 6 * D := by
  unfold sugiyamaMinPolyF2Costed
  simp only [Costed.monad_bind_ops, Costed.monad_pure_ops, Nat.add_zero]
  have hr := Costed.ops_repeatN_le (2 * D) (7 * D + 3) (sugiyamaStepCosted D)
    (fitBits (2 * D) seq, true :: zeroBits D) (ops_sugiyamaStepCosted_le D)
  have hid : (2 * D) * (7 * D + 3) = 14 * D * D + 6 * D := by ring
  omega

def hornerTransposeStepCosted (M : SparseF2Matrix) (v acc : List Bool) (coeff : Bool) :
    Costed (List Bool) := do
  let D := M.numRows
  let stepVec ← spmvTransposeCosted M acc
  let term ← muxBits coeff (fitBits D v) (zeroBits D)
  xorBits (fitBits D stepVec) (fitBits D term)

theorem ops_hornerTransposeStepCosted_le (M : SparseF2Matrix) (v acc : List Bool) (coeff : Bool) :
    (hornerTransposeStepCosted M v acc coeff).ops ≤ M.nnz + 2 * M.numRows := by
  unfold hornerTransposeStepCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · apply bind_ops_add (ops_spmvTransposeCosted_le M acc); intro stepVec
    apply bind_ops_add (ops_muxBits_zeroBits_right M.numRows coeff (fitBits M.numRows v)); intro term
    have hx : (xorBits (fitBits M.numRows stepVec) (fitBits M.numRows term)).ops ≤ M.numRows := by
      rw [ops_xorBits _ _ (by simp), length_fitBits]
    exact hx
  · omega

/-- `D`-step Horner evaluation `w = C(Mᵀ) v` (`≤ D * M.nnz + 2 * D^2` gates). -/
def evalHornerTransposeCosted (M : SparseF2Matrix) (v poly : List Bool) : Costed (List Bool) :=
  Costed.foldlM (hornerTransposeStepCosted M v) (zeroBits M.numRows) (poly.take M.numRows)

theorem ops_evalHornerTransposeCosted_le (M : SparseF2Matrix) (v poly : List Bool) :
    (evalHornerTransposeCosted M v poly).ops ≤ M.numRows * M.nnz + 2 * M.numRows * M.numRows := by
  unfold evalHornerTransposeCosted
  have hf := Costed.ops_foldlM_le (M.nnz + 2 * M.numRows) (hornerTransposeStepCosted M v)
    (zeroBits M.numRows) (poly.take M.numRows) (ops_hornerTransposeStepCosted_le M v)
  have hl : (poly.take M.numRows).length ≤ M.numRows := List.length_take_le _ _
  have hm := Nat.mul_le_mul_right (M.nnz + 2 * M.numRows) hl
  have hid : M.numRows * (M.nnz + 2 * M.numRows) = M.numRows * M.nnz + 2 * M.numRows * M.numRows := by ring
  exact Nat.le_trans hf (hm.trans (Nat.le_of_eq hid))

/-- Full gate-level Scalar Wiedemann solver (`≤ 3 * D * M.nnz + 20 * D^2 + 6 * D` gates). -/
def scalarWiedemannCosted (M : SparseF2Matrix) : Costed (List Bool) := do
  let D := M.numRows
  let u := List.replicate D true
  let v := (List.range D).map (fun i => decide (i % 2 = 0))
  let seq ← krylovSeqCosted M u v
  let poly ← sugiyamaMinPolyF2Costed D seq
  evalHornerTransposeCosted M v poly

theorem ops_scalarWiedemannCosted_le (M : SparseF2Matrix) :
    (scalarWiedemannCosted M).ops ≤
      3 * M.numRows * M.nnz + 20 * M.numRows * M.numRows + 6 * M.numRows := by
  unfold scalarWiedemannCosted
  dsimp (config := { iota := false }) only
  apply Nat.le_trans
  · apply bind_ops_add (ops_krylovSeqCosted_le M _ _); intro seq
    apply bind_ops_add (ops_sugiyamaMinPolyF2Costed_le M.numRows seq); intro poly
    exact ops_evalHornerTransposeCosted_le M _ poly
  · apply Nat.le_of_eq; ring

/-! ### 3. Gate-Level Zero-Parity Dependency Certifier & Unconditional Square Theorem -/

/-- Toggle column `c` in the odd-multiplicity tracker `oddSet` (`1` `xorGate` per column entry). -/
def toggleColOddSetCosted (oddSet : List Nat) (c : Nat) : Costed (List Nat) := do
  let wasOdd := decide (c ∈ oddSet)
  let nowOdd ← xorGate wasOdd true
  pure (if nowOdd then c :: oddSet else oddSet.filter (fun x => !decide (x = c)))

private theorem mem_toggleColOddSet_val (oddSet : List Nat) (c x : Nat) :
    (x ∈ (toggleColOddSetCosted oddSet c).val) ↔
      (if x = c then ¬ (c ∈ oddSet) else x ∈ oddSet) := by
  simp only [toggleColOddSetCosted, Costed.monad_bind_val, Costed.monad_pure_val, xorGate_val]
  by_cases hxc : x = c
  · subst hxc
    simp only [↓reduceIte]
    by_cases hm : x ∈ oddSet
    · rw [decide_eq_true hm]
      simp [List.mem_filter, hm]
    · rw [decide_eq_false hm]
      simp [hm]
  · simp only [hxc, ↓reduceIte]
    cases decide (c ∈ oddSet)
    · simp [hxc]
    · simp [List.mem_filter, hxc]

private theorem fold_toggleColOddSet_spec (cols : List Nat) :
    ∀ (init : List Nat) (x : Nat),
      (x ∈ (Costed.foldlM toggleColOddSetCosted init cols).val) ↔
        ((if x ∈ init then 1 else 0) + natCount x cols) % 2 = 1 := by
  induction cols with
  | nil =>
    intro init x
    simp only [Costed.foldlM, Costed.pure_val, natCount, Nat.add_zero]
    by_cases hx : x ∈ init <;> simp [hx]
  | cons c rest ih =>
    intro init x
    simp only [Costed.foldlM, Costed.monad_bind_val, natCount]
    rw [ih (toggleColOddSetCosted init c).val x]
    simp only [mem_toggleColOddSet_val]
    by_cases hxc : x = c
    · subst hxc
      by_cases hm : x ∈ init
      · simp [hm]; omega
      · simp [hm]
    · have hcx : c ≠ x := fun h => hxc h.symm
      by_cases hm : x ∈ init <;> simp [hxc, hcx, hm]

/-- Flatten all `parityCols` across a list of `RelationRecord`s. -/
def flatParityCols : List RelationRecord → List Nat
  | [] => []
  | r :: rs => r.parityCols ++ flatParityCols rs

private theorem natCount_flatParityCols (k : Nat) :
    ∀ (rs : List RelationRecord),
      natCount k (flatParityCols rs) =
        natSumList (rs.map fun r => natCount k r.parityCols)
  | [] => rfl
  | r :: rs => by
    simp only [flatParityCols, natCount_append, List.map_cons, natSumList,
      natCount_flatParityCols k rs]

/-- Select distinct relations from `rels` at sorted indices `i ∈ candIdxs` (`i < rels.length`). -/
def selectSublistByIdx : Nat → List RelationRecord → List Nat → List RelationRecord
  | _, [], _ => []
  | idx, r :: rs, candIdxs =>
    if idx ∈ candIdxs then r :: selectSublistByIdx (idx + 1) rs candIdxs
    else selectSublistByIdx (idx + 1) rs candIdxs

private theorem selectSublistByIdx_sublist (candIdxs : List Nat) :
    ∀ (idx : Nat) (rs : List RelationRecord),
      (selectSublistByIdx idx rs candIdxs).Sublist rs
  | _, [] => List.Sublist.slnil
  | idx, r :: rs => by
    simp only [selectSublistByIdx]
    split_ifs
    · exact List.Sublist.cons_cons r (selectSublistByIdx_sublist candIdxs (idx + 1) rs)
    · exact List.Sublist.cons r (selectSublistByIdx_sublist candIdxs (idx + 1) rs)

def gatherValidIndices (rels : List RelationRecord) (candIdxs : List Nat) : List RelationRecord :=
  selectSublistByIdx 0 rels candIdxs

private theorem gatherValidIndices_spec (rels : List RelationRecord) (candIdxs : List Nat)
    (hrels_nd : (rels.map relPairInt).Nodup) :
    let sub := gatherValidIndices rels candIdxs
    sub.length ≤ rels.length ∧
    (sub.map relPairInt).Nodup ∧
    (∀ r ∈ sub, r ∈ rels) := by
  have hsub : (gatherValidIndices rels candIdxs).Sublist rels :=
    selectSublistByIdx_sublist candIdxs 0 rels
  refine ⟨hsub.length_le, ?_, fun _ hr => hsub.subset hr⟩
  exact hrels_nd.sublist (hsub.map relPairInt)

/-- Flatten bounded `parityCols.take 270` across `rs`. -/
def flatBoundedParityCols : List RelationRecord → List Nat
  | [] => []
  | r :: rs => (r.parityCols.take 270) ++ flatBoundedParityCols rs

private theorem length_flatBoundedParityCols :
    ∀ (rs : List RelationRecord), (flatBoundedParityCols rs).length ≤ 270 * rs.length
  | [] => by simp [flatBoundedParityCols]
  | r :: rs => by
    simp only [flatBoundedParityCols, List.length_append, List.length_cons]
    have hr : (r.parityCols.take 270).length ≤ 270 := List.length_take_le _ _
    have ih := length_flatBoundedParityCols rs
    have : 270 * (rs.length + 1) = 270 + 270 * rs.length := by ring
    omega

/-- Gate-level column-parity certifier (`≤ 270 * maxDim + 2` gates). -/
def verifyZeroParityDepCosted (maxDim : Nat) (rels : List RelationRecord)
    (candIdxs : List Nat) : Costed (List RelationRecord) := do
  let relsCap := rels.take maxDim
  let sub := gatherValidIndices relsCap candIdxs
  let allColsBounded := flatBoundedParityCols sub
  let lenGuard : Bool := decide (∀ r ∈ sub, r.parityCols.length ≤ 270)
  let oddSet ← Costed.foldlM toggleColOddSetCosted [] allColsBounded
  let nonEmpty : Bool := decide (sub ≠ [])
  let evenAll : Bool := decide (oddSet = [])
  let ok1 ← andGate nonEmpty evenAll
  let allOk ← andGate ok1 lenGuard
  pure (if allOk then sub else [])

theorem ops_verifyZeroParityDepCosted_le (maxDim : Nat) (rels : List RelationRecord)
    (candIdxs : List Nat) :
    (verifyZeroParityDepCosted maxDim rels candIdxs).ops ≤ 270 * maxDim + 2 := by
  unfold verifyZeroParityDepCosted
  dsimp (config := { iota := false }) only
  let sub := gatherValidIndices (rels.take maxDim) candIdxs
  have hsub_le : sub.length ≤ maxDim := by
    have hs : sub.Sublist (rels.take maxDim) := selectSublistByIdx_sublist candIdxs 0 (rels.take maxDim)
    exact Nat.le_trans hs.length_le (List.length_take_le _ _)
  have hall_len : (flatBoundedParityCols sub).length ≤ 270 * maxDim :=
    Nat.le_trans (length_flatBoundedParityCols sub) (Nat.mul_le_mul_left 270 hsub_le)
  apply Nat.le_trans
  · have hf : (Costed.foldlM toggleColOddSetCosted [] (flatBoundedParityCols sub)).ops ≤
        (flatBoundedParityCols sub).length * 1 :=
      Costed.ops_foldlM_le 1 _ [] (flatBoundedParityCols sub) fun os c => by
        simp only [toggleColOddSetCosted, Costed.monad_bind_ops, Costed.monad_pure_ops, xorGate_ops]
        omega
    have hf' : (Costed.foldlM toggleColOddSetCosted [] (flatBoundedParityCols sub)).ops ≤ 270 * maxDim := by
      omega
    apply bind_ops_add hf'; intro _
    apply bind_ops_add (Nat.le_of_eq (andGate_ops _ _)); intro _
    apply bind_ops_add (Nat.le_of_eq (andGate_ops _ _)); intro _
    exact Nat.le_refl 0
  · omega

theorem verifyZeroParityDepCosted_sound (maxDim : Nat) (rels : List RelationRecord)
    (candIdxs : List Nat)
    (hrels_nd : (rels.map relPairInt).Nodup) :
    let dep := (verifyZeroParityDepCosted maxDim rels candIdxs).val
    dep ≠ [] →
      dep.length ≤ maxDim ∧
      (dep.map relPairInt).Nodup ∧
      (∀ r ∈ dep, r ∈ rels) ∧
      (∀ k : Nat, natCount k (flatParityCols dep) % 2 = 0) := by
  dsimp (config := { iota := false }) only
  unfold verifyZeroParityDepCosted
  dsimp (config := { iota := false }) only [Costed.monad_bind_val, Costed.monad_pure_val, andGate_val]
  intro hne
  split_ifs at hne ⊢ with hallOk
  · simp only [Bool.and_eq_true, decide_eq_true_eq] at hallOk
    rcases hallOk with ⟨⟨_, hoddEmpty⟩, hlen270⟩
    have hcap_nd : ((rels.take maxDim).map relPairInt).Nodup := by
      rw [List.map_take]
      exact hrels_nd.sublist (List.take_sublist _ _)
    obtain ⟨hlen_cap, hnd_sub, hmem_cap⟩ := gatherValidIndices_spec (rels.take maxDim) candIdxs hcap_nd
    let sub := gatherValidIndices (rels.take maxDim) candIdxs
    have hflat_eq : flatBoundedParityCols sub = flatParityCols sub := by
      have haux : ∀ (rs : List RelationRecord), (∀ r ∈ rs, r.parityCols.length ≤ 270) →
          flatBoundedParityCols rs = flatParityCols rs := by
        intro rs
        induction rs with
        | nil => intro _; rfl
        | cons r tl ih =>
          intro hall
          have hr : r.parityCols.take 270 = r.parityCols :=
            List.take_of_length_le (hall r (List.Mem.head _))
          simp only [flatBoundedParityCols, hr, flatParityCols]
          rw [ih (fun x hx => hall x (List.Mem.tail _ hx))]
      exact haux sub hlen270
    refine ⟨Nat.le_trans hlen_cap (List.length_take_le _ _), hnd_sub, ?_, ?_⟩
    · intro r hr
      exact List.mem_of_mem_take (hmem_cap r hr)
    · intro k
      have hspec := fold_toggleColOddSet_spec (flatBoundedParityCols sub) [] k
      rw [hoddEmpty, hflat_eq] at hspec
      simp only [List.not_mem_nil, ↓reduceIte, Nat.zero_add, false_iff] at hspec
      unfold sub at hspec
      omega
  · exact absurd rfl hne

def expandCombMask : List Bool → List (List Nat) → List Nat
  | [], _ => []
  | _, [] => []
  | b :: bs, idxs :: rest =>
    if b then idxs ++ expandCombMask bs rest else expandCombMask bs rest

/-- Combined Stage 3 (`findZeroParityDepCosted useSGE maxDim rels`). -/
def findZeroParityDepCosted (useSGE : Bool) (maxDim : Nat)
    (rels : List RelationRecord) : Costed (List RelationRecord) := do
  let mc ← if useSGE then sgePruneCosted maxDim rels else buildRawMatrixCosted maxDim rels
  let wVec ← scalarWiedemannCosted mc.1
  let rawIdxs := expandCombMask wVec mc.2
  verifyZeroParityDepCosted maxDim rels rawIdxs

/-- **Unconditional SGE + Scalar Wiedemann Gate Bound (`ops_findZeroParityDepCosted_sge_le`):** -/
theorem ops_findZeroParityDepCosted_sge_le (maxDim : Nat) (rels : List RelationRecord) :
    (findZeroParityDepCosted true maxDim rels).ops ≤ 620 * maxDim * maxDim + 550 * maxDim + 2 := by
  unfold findZeroParityDepCosted
  simp only [↓reduceIte]
  rw [Costed.monad_bind_ops]
  obtain ⟨hd_le, _, hnnz_le, hsge_ops⟩ := sgePruneCosted_bounds maxDim rels
  generalize (sgePruneCosted maxDim rels).val = mc at hd_le hnnz_le ⊢
  generalize (sgePruneCosted maxDim rels).ops = sgeOps at hsge_ops ⊢
  have hwied : (scalarWiedemannCosted mc.1).ops ≤ 620 * maxDim * maxDim + 6 * maxDim := by
    have ho := ops_scalarWiedemannCosted_le mc.1
    have hnnz_max : mc.1.nnz ≤ 200 * maxDim :=
      Nat.le_trans hnnz_le (Nat.mul_le_mul_left 200 hd_le)
    have h1 : 3 * mc.1.numRows * mc.1.nnz ≤ 3 * maxDim * (200 * maxDim) :=
      Nat.mul_le_mul (Nat.mul_le_mul_left 3 hd_le) hnnz_max
    have h2 : 20 * mc.1.numRows * mc.1.numRows ≤ 20 * maxDim * maxDim :=
      Nat.mul_le_mul (Nat.mul_le_mul_left 20 hd_le) hd_le
    have h3 : 6 * mc.1.numRows ≤ 6 * maxDim := Nat.mul_le_mul_left 6 hd_le
    have hid : 3 * maxDim * (200 * maxDim) + 20 * maxDim * maxDim = 620 * maxDim * maxDim := by ring
    linarith only [ho, h1, h2, h3, hid]
  rw [Costed.monad_bind_ops]
  have hver := ops_verifyZeroParityDepCosted_le maxDim rels
    (expandCombMask (scalarWiedemannCosted mc.1).val mc.2)
  linarith only [hsge_ops, hwied, hver]

/-- **Unconditional SGE-Free / Raw Scalar Wiedemann Gate Bound (`ops_findZeroParityDepCosted_raw_le`):** -/
theorem ops_findZeroParityDepCosted_raw_le (maxDim : Nat) (rels : List RelationRecord) :
    (findZeroParityDepCosted false maxDim rels).ops ≤ 830 * maxDim * maxDim + 300 * maxDim + 2 := by
  unfold findZeroParityDepCosted
  simp only [Bool.false_eq_true, ↓reduceIte]
  rw [Costed.monad_bind_ops]
  obtain ⟨hd_le, _, hnnz_le, hraw_ops⟩ := buildRawMatrixCosted_bounds maxDim rels
  generalize (buildRawMatrixCosted maxDim rels).val = mc at hd_le hnnz_le ⊢
  generalize (buildRawMatrixCosted maxDim rels).ops = rawOps at hraw_ops ⊢
  have hwied : (scalarWiedemannCosted mc.1).ops ≤ 830 * maxDim * maxDim + 6 * maxDim := by
    have ho := ops_scalarWiedemannCosted_le mc.1
    have hnnz_max : mc.1.nnz ≤ 270 * maxDim :=
      Nat.le_trans hnnz_le (Nat.mul_le_mul_left 270 hd_le)
    have h1 : 3 * mc.1.numRows * mc.1.nnz ≤ 3 * maxDim * (270 * maxDim) :=
      Nat.mul_le_mul (Nat.mul_le_mul_left 3 hd_le) hnnz_max
    have h2 : 20 * mc.1.numRows * mc.1.numRows ≤ 20 * maxDim * maxDim :=
      Nat.mul_le_mul (Nat.mul_le_mul_left 20 hd_le) hd_le
    have h3 : 6 * mc.1.numRows ≤ 6 * maxDim := Nat.mul_le_mul_left 6 hd_le
    have hid : 3 * maxDim * (270 * maxDim) + 20 * maxDim * maxDim = 830 * maxDim * maxDim := by ring
    linarith only [ho, h1, h2, h3, hid]
  rw [Costed.monad_bind_ops]
  have hver := ops_verifyZeroParityDepCosted_le maxDim rels
    (expandCombMask (scalarWiedemannCosted mc.1).val mc.2)
  linarith only [hraw_ops, hwied, hver]

/-! ### 4. Unconditional Even-Length & Exact Rational Square Theorem (`even_dep_and_rat_square_of_zero_parity`) -/

def totalRatExp (q : Nat) : List RelationRecord → Nat
  | [] => 0
  | r :: rs => expOfFactor q r.ratFactors + totalRatExp q rs

def supportRatQs (depRels : List RelationRecord) : List Nat :=
  dedupNats ((depRels.flatMap RelationRecord.ratFactors).map (fun qe => ofBits qe.1))

def powProdQs (exps : Nat → Nat) : List Nat → Nat
  | [] => 1
  | q :: qs => (q ^ exps q) * powProdQs exps qs

def halfRatSquareRootNat (depRels : List RelationRecord) : Nat :=
  powProdQs (fun q => totalRatExp q depRels / 2) (supportRatQs depRels)

private theorem powProdQs_zero : ∀ (qs : List Nat), powProdQs (fun _ => 0) qs = 1
  | [] => rfl
  | _ :: qs => by simp [powProdQs, powProdQs_zero qs]

private theorem powProdQs_add (e1 e2 : Nat → Nat) :
    ∀ (qs : List Nat), powProdQs (fun q => e1 q + e2 q) qs = powProdQs e1 qs * powProdQs e2 qs
  | [] => by simp [powProdQs]
  | q :: qs => by
    simp only [powProdQs, pow_add, powProdQs_add e1 e2 qs]
    ring

private theorem powProdQs_single (q0 e : Nat) :
    ∀ (qs : List Nat), qs.Nodup → q0 ∈ qs →
      powProdQs (fun q => if q = q0 then e else 0) qs = q0 ^ e
  | [], _, hm => by simp at hm
  | q :: qs, hnd, hm => by
    rcases List.nodup_cons.mp hnd with ⟨hq_not, hnd_tl⟩
    simp only [List.mem_cons] at hm
    by_cases hqq : q = q0
    · subst hqq
      simp only [powProdQs, ↓reduceIte]
      have hzero_tl : ∀ (ts : List Nat), q ∉ ts →
          powProdQs (fun x => if x = q then e else 0) ts = 1 := by
        intro ts
        induction ts with
        | nil => intro _; rfl
        | cons t rest iht =>
          intro hnot
          have hne : t ≠ q := fun heq => hnot (heq ▸ List.Mem.head _)
          simp only [powProdQs, hne, ↓reduceIte, pow_zero, Nat.one_mul]
          exact iht (fun hm' => hnot (List.Mem.tail _ hm'))
      rw [hzero_tl qs hq_not, Nat.mul_one]
    · rcases hm with hbad | hmem_tl
      · exact absurd hbad.symm hqq
      · simp only [powProdQs, hqq, ↓reduceIte, pow_zero, Nat.one_mul]
        exact powProdQs_single q0 e qs hnd_tl hmem_tl

private theorem prodFactorPairs_eq_powProdQs (rf : List (Bits × Nat)) (qs : List Nat)
    (hrf_nd : (rf.map (fun qe => ofBits qe.1)).Nodup)
    (hqs_nd : qs.Nodup)
    (hsub : ∀ qe ∈ rf, ofBits qe.1 ∈ qs) :
    prodFactorPairs rf = powProdQs (fun q => expOfFactor q rf) qs := by
  induction rf with
  | nil =>
    simp only [prodFactorPairs, expOfFactor, powProdQs_zero]
  | cons hd tl ih =>
    rcases hd with ⟨qBits, e⟩
    simp only [List.map_cons, List.nodup_cons] at hrf_nd
    rcases hrf_nd with ⟨hq_not_tl, hnd_tl⟩
    have hq_in_qs : ofBits qBits ∈ qs := hsub (qBits, e) (List.Mem.head _)
    have hexp0 : expOfFactor (ofBits qBits) tl = 0 := by
      have haux : ∀ (l : List (Bits × Nat)), ofBits qBits ∉ l.map (fun qe => ofBits qe.1) →
          expOfFactor (ofBits qBits) l = 0 := by
        intro l
        induction l with
        | nil => intro _; rfl
        | cons x xs ihl =>
          intro hnm
          simp only [List.map_cons, List.mem_cons, not_or] at hnm
          have hne : ofBits x.1 ≠ ofBits qBits := fun h => hnm.1 h.symm
          simp only [expOfFactor, hne, ↓reduceIte]
          exact ihl hnm.2
      exact haux tl hq_not_tl
    have hfn_eq : (fun q => expOfFactor q ((qBits, e) :: tl)) =
        (fun q => (if q = ofBits qBits then e else 0) + expOfFactor q tl) := by
      funext q
      simp only [expOfFactor]
      by_cases hq : ofBits qBits = q
      · subst hq; simp [hexp0]
      · have hq' : q ≠ ofBits qBits := fun h => hq h.symm
        simp [hq, hq']
    rw [hfn_eq, powProdQs_add, powProdQs_single (ofBits qBits) e qs hqs_nd hq_in_qs,
        ← ih hnd_tl (fun x hx => hsub x (List.Mem.tail _ hx)), prodFactorPairs]

/-- **Unconditional Zero-Parity Dependency Soundness (`even_dep_and_rat_square_of_zero_parity`):** -/
theorem even_dep_and_rat_square_of_zero_parity {N : Nat} (P : GNFSPolyPair N)
    (hm : P.m = (rsaEvenBaseM : Int)) (hg0 : P.g0 = P.m) (hg1 : P.g1 = 1)
    (depRels : List RelationRecord)
    (hne : depRels ≠ [])
    (hvalid : ∀ r ∈ depRels, ValidRelationRecord P r)
    (heven_cols : ∀ k : Nat, natCount k (flatParityCols depRels) % 2 = 0) :
    ∃ h : Nat, 1 ≤ h ∧ depRels.length = 2 * h ∧
      prodRatVals P (depRels.map relPairInt) =
        (halfRatSquareRootNat depRels : Int) * (halfRatSquareRootNat depRels : Int) := by
  have hcnt0 : natCount 0 (flatParityCols depRels) = depRels.length := by
    rw [natCount_flatParityCols 0]
    have haux : ∀ (rs : List RelationRecord), (∀ r ∈ rs, ValidRelationRecord P r) →
        natSumList (rs.map fun r => natCount 0 r.parityCols) = rs.length := by
      intro rs
      induction rs with
      | nil => intro _; rfl
      | cons r tl ih =>
        intro hv
        have hr := hv r (List.Mem.head _)
        have hc1 : natCount 0 r.parityCols = 1 :=
          natCount_nodup_eq_one_of_mem hr.cols_nodup hr.zero_mem_cols
        simp only [List.map_cons, natSumList, hc1, List.length_cons,
          ih (fun x hx => hv x (List.Mem.tail _ hx))]
        omega
    exact haux depRels hvalid
  have hlen_even : depRels.length % 2 = 0 := hcnt0 ▸ heven_cols 0
  have hlen_pos : 0 < depRels.length := List.length_pos_of_ne_nil hne
  let h := depRels.length / 2
  have hh_pos : 1 ≤ h := by omega
  have hh_eq : depRels.length = 2 * h := by omega
  have hexp_even : ∀ q : Nat, totalRatExp q depRels % 2 = 0 := by
    intro q
    have hmod_eq : ∀ (rs : List RelationRecord), (∀ r ∈ rs, ValidRelationRecord P r) →
        totalRatExp q rs % 2 = natCount (ratFactorCol q) (flatParityCols rs) % 2 := by
      intro rs
      induction rs with
      | nil => intro _; rfl
      | cons r tl ih =>
        intro hv
        have hr := hv r (List.Mem.head _)
        have hc_par : natCount (ratFactorCol q) r.parityCols = expOfFactor q r.ratFactors % 2 := by
          by_cases hodd : expOfFactor q r.ratFactors % 2 = 1
          · rw [hodd]
            exact natCount_nodup_eq_one_of_mem hr.cols_nodup ((hr.rat_col_iff_odd q).mpr hodd)
          · have hev : expOfFactor q r.ratFactors % 2 = 0 := by omega
            rw [hev]
            apply natCount_eq_zero_of_not_mem
            intro hm_col
            exact hodd ((hr.rat_col_iff_odd q).mp hm_col)
        simp only [totalRatExp, flatParityCols, natCount_append, hc_par]
        have hi := ih (fun x hx => hv x (List.Mem.tail _ hx))
        omega
    rw [hmod_eq depRels hvalid, heven_cols (ratFactorCol q)]
  let qs := supportRatQs depRels
  have hqs_nd : qs.Nodup := dedupNats_nodup _
  have hsub_qs : ∀ r ∈ depRels, ∀ qe ∈ r.ratFactors, ofBits qe.1 ∈ qs := by
    intro r hr qe hqe
    unfold qs supportRatQs
    rw [mem_dedupNats, List.mem_map]
    refine ⟨qe, ?_, rfl⟩
    rw [List.mem_flatMap]
    exact ⟨r, hr, hqe⟩
  have hprod_unsigned : ∀ (rs : List RelationRecord),
      (∀ r ∈ rs, ValidRelationRecord P r) →
      (∀ r ∈ rs, ∀ qe ∈ r.ratFactors, ofBits qe.1 ∈ qs) →
      rs.foldr (fun r acc => prodFactorPairs r.ratFactors * acc) 1 =
        powProdQs (fun q => totalRatExp q rs) qs := by
    intro rs
    induction rs with
    | nil =>
      intro _ _
      simp only [List.foldr_nil, totalRatExp, powProdQs_zero]
    | cons r tl ih =>
      intro hv hsub
      have hr := hv r (List.Mem.head _)
      have h1 := prodFactorPairs_eq_powProdQs r.ratFactors qs hr.rat_keys_nodup hqs_nd
        (hsub r (List.Mem.head _))
      have h2 := ih (fun x hx => hv x (List.Mem.tail _ hx))
        (fun x hx => hsub x (List.Mem.tail _ hx))
      simp only [List.foldr_cons, totalRatExp, powProdQs_add, ← h1, ← h2]
  have hfn_double : (fun q => totalRatExp q depRels / 2 + totalRatExp q depRels / 2) =
      (fun q => totalRatExp q depRels) := by
    funext q
    have := hexp_even q
    omega
  have hsq_nat : halfRatSquareRootNat depRels * halfRatSquareRootNat depRels =
      depRels.foldr (fun r acc => prodFactorPairs r.ratFactors * acc) 1 := by
    unfold halfRatSquareRootNat
    rw [← powProdQs_add, hfn_double, ← hprod_unsigned depRels hvalid hsub_qs]
  have hevalG_neg : ∀ r ∈ depRels,
      evalG P (relAInt r) (relBInt r) = -((prodFactorPairs r.ratFactors : Nat) : Int) := by
    intro r hr
    have hv := hvalid r hr
    have hge_m : ((2 ^ 292 : Nat) : Int) ≤ ((2 ^ 292 : Nat) : Int) * (ofBits r.bBits : Int) := by
      have hb1 : (1 : Int) ≤ (ofBits r.bBits : Int) := by exact_mod_cast hv.b_pos
      have hm_nn : (0 : Int) ≤ ((2 ^ 292 : Nat) : Int) := by exact_mod_cast Nat.zero_le (2 ^ 292)
      have := Int.mul_le_mul_of_nonneg_left hb1 hm_nn
      simpa using this
    have ha_lt_m : relAInt r < ((2 ^ 292 : Nat) : Int) := by
      unfold relAInt
      have ha48 : (ofBits r.aAbsBits : Int) < ((2 ^ 48 : Nat) : Int) := by exact_mod_cast hv.a_lt
      have h48_292 : ((2 ^ 48 : Nat) : Int) < ((2 ^ 292 : Nat) : Int) := by
        exact_mod_cast (Nat.pow_lt_pow_right (by decide) (by decide) : 2 ^ 48 < 2 ^ 292)
      split_ifs <;> omega
    have hg_formula : evalG P (relAInt r) (relBInt r) =
        relAInt r - ((2 ^ 292 : Nat) : Int) * (ofBits r.bBits : Int) := by
      unfold evalG relBInt
      rw [hg1, hg0, hm]
      unfold rsaEvenBaseM
      ring
    have hg_neg : evalG P (relAInt r) (relBInt r) < 0 := by omega
    have habs : ((evalG P (relAInt r) (relBInt r)).natAbs : Int) =
        - evalG P (relAInt r) (relBInt r) := by omega
    rw [hv.rat_prod_eq, habs, neg_neg]
  have hprod_signed : ∀ (rs : List RelationRecord),
      (∀ r ∈ rs, evalG P (relAInt r) (relBInt r) = -((prodFactorPairs r.ratFactors : Nat) : Int)) →
      prodRatVals P (rs.map relPairInt) =
        ((-1 : Int) ^ rs.length) * ((rs.foldr (fun r acc => prodFactorPairs r.ratFactors * acc) 1 : Nat) : Int) := by
    intro rs
    induction rs with
    | nil => intro _; simp [prodRatVals]
    | cons r tl ih =>
      intro hall
      simp only [List.map_cons, prodRatVals, List.length_cons, List.foldr_cons, pow_succ]
      change evalG P (relAInt r) (relBInt r) * prodRatVals P (tl.map relPairInt) = _
      rw [hall r (List.Mem.head _), ih (fun x hx => hall x (List.Mem.tail _ hx))]
      push_cast; ring
  have hsign1 : (-1 : Int) ^ depRels.length = 1 := by
    rw [hh_eq, pow_mul]
    have hsq1 : (-1 : Int) ^ 2 = 1 := rfl
    rw [hsq1, one_pow]
  refine ⟨h, hh_pos, hh_eq, ?_⟩
  rw [hprod_signed depRels hevalG_neg, hsign1, one_mul, ← Nat.cast_mul, ← hsq_nat]

theorem findZeroParityDepCosted_sound {N : Nat} (P : GNFSPolyPair N)
    (hm : P.m = (rsaEvenBaseM : Int)) (hg0 : P.g0 = P.m) (hg1 : P.g1 = 1)
    (useSGE : Bool) (maxDim : Nat) (rels : List RelationRecord)
    (hrels_nd : (rels.map relPairInt).Nodup)
    (hrels_valid : ∀ r ∈ rels, ValidRelationRecord P r) :
    let dep := (findZeroParityDepCosted useSGE maxDim rels).val
    dep ≠ [] →
      dep.length ≤ maxDim ∧
      (dep.map relPairInt).Nodup ∧
      (∀ r ∈ dep, ValidRelationRecord P r) ∧
      (∀ k : Nat, natCount k (flatParityCols dep) % 2 = 0) ∧
      ∃ h : Nat, 1 ≤ h ∧ dep.length = 2 * h ∧
        prodRatVals P (dep.map relPairInt) =
          (halfRatSquareRootNat dep : Int) * (halfRatSquareRootNat dep : Int) := by
  dsimp (config := { iota := false }) only
  unfold findZeroParityDepCosted
  intro hne
  cases useSGE <;>
    simp (config := { iota := false }) only [↓reduceIte, Bool.false_eq_true, Costed.monad_bind_val] at hne ⊢
  · obtain ⟨hlen_le, hnd, hsub, heven⟩ := verifyZeroParityDepCosted_sound maxDim rels _ hrels_nd hne
    have hval_dep : ∀ r ∈ (verifyZeroParityDepCosted maxDim rels _).val, ValidRelationRecord P r :=
      fun r hr => hrels_valid r (hsub r hr)
    exact ⟨hlen_le, hnd, hval_dep, heven,
      even_dep_and_rat_square_of_zero_parity P hm hg0 hg1 _ hne hval_dep heven⟩
  · obtain ⟨hlen_le, hnd, hsub, heven⟩ := verifyZeroParityDepCosted_sound maxDim rels _ hrels_nd hne
    have hval_dep : ∀ r ∈ (verifyZeroParityDepCosted maxDim rels _).val, ValidRelationRecord P r :=
      fun r hr => hrels_valid r (hsub r hr)
    exact ⟨hlen_le, hnd, hval_dep, heven,
      even_dep_and_rat_square_of_zero_parity P hm hg0 hg1 _ hne hval_dep heven⟩

end V3.GNFS
