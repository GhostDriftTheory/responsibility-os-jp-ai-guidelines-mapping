import JPAIGuidelinesMapping
import GrayZone.Core

/-!
# AISI-facing compositional assurance case — public consequences only

Copyright (c) 2026 AI Assurance, Inc. All rights reserved.
The repository's License notice applies. No patent license is granted.

This is an independent technical contribution for reviewing selected questions
raised by Japan AISI's argumentation-based conformity assessment and CCAS vision.
It is NOT an AISI specification, an implementation of CCAS, an endorsement,
a certification, or a proof of an operational system's overall safety.

Source context: README.md, sections 3–4 and references S2 / S3.
The policy-to-mathematics correspondence is an explicitly stated interpretation;
Lean checks the mathematical consequences, not that interpretation.

DISCLOSURE BOUNDARY
* Import the existing public abstraction without modifying it or its Kernel.
* Add only public semantic projections and consequences; use the unchanged public
  GrayZone.Core module at a fixed revision. No private check or data format.
* Do not define a concrete actor model, packet/receipt format, validation parser,
  checker, controller, approval-update/revocation method, or deployment sequence.
* Do not expand Examples.toy. The additional tests reuse that same singleton
  adapter; they are not a multi-organization deployment example.

PROOF BOUNDARY
HandoffLaws / AdapterLaws are explicit hypotheses, not certifications of a hidden
implementation. A checked logical result must still be connected to actual inputs,
identity, permissions, events, storage, time, intervention and safe physical actions.
An executed record has past validation provenance; this does not establish that
all real-world events were supplied or that a validation algorithm is correct.

A successful check is sufficient for the public gate's positive branch when an
allow request is made and the gate is not stopped. Admission alone is NOT assumed
to imply a successful check: no checker-completeness premise is introduced.

Only a successful check of THIS file at the target commit establishes its build
status. The original file's earlier CI result is not evidence for this addition.
-/

set_option autoImplicit false

universe uE vE uC uB uU uA uS uI uV vV

open CategoryTheory
open JPAIGuidelinesMapping

namespace AISICompositionalAssuranceCase

variable {E : Type uE} [Category.{vE} E]
variable {C : Type uC} {B : Type uB} {U : Type uU} {A : Type uA}
variable {S : Type uS} {I : Type uI}
variable {v : Semantics E C B U A}

/-- C1: compose arbitrary finite semantic paths, retaining binding and support at
EVERY stage. The second path starts at the actual endpoint of the first. Neither
actor counts nor actor identities nor a concrete handoff representation are fixed. -/
theorem composed_paths_preserve_bound_support
    (v : Semantics E C B U A) (laws : HandoffLaws v)
    (c : C) (root : B) (first second : List B)
    (hFirst : ValueChain.Valid v c root first)
    (hSecond : ValueChain.Valid v c (ValueChain.endpoint root first) second)
    (hBound : v.bound c root) (use : U)
    (hUse : v.scope (ValueChain.endpoint root (first ++ second)) use) :
    ∀ b ∈ root :: (first ++ second), v.bound c b ∧ v.scope b use := by
  have hPath := ValueChain.valid_append v c root first second hFirst hSecond
  have hBindings := ValueChain.every_stage_is_bound v laws c root
    (first ++ second) hPath hBound
  have hScopes := ValueChain.use_supported_at_every_handoff v laws c root
    (first ++ second) hPath use hUse
  intro b hb
  refine ⟨hBindings b hb, ?_⟩
  rcases List.mem_cons.mp hb with hRoot | hPathMem
  · subst b
    exact hScopes.1
  · exact hScopes.2 b hPathMem

/-- C1/C3: actual execution in the reference model entails all-stage binding and
scope, under the existing local checker and handoff obligations. -/
theorem execution_requires_every_stage
    (M : Interface v S I) (laws : AdapterLaws M) (handoffLaws : HandoffLaws v)
    (s : State E C B U S) (a : Attempt B U)
    (hExecuted : (capture M s a).decision = .executed) :
    ∀ b ∈ a.root :: a.path,
      v.bound (M.context s.control) b ∧ v.scope b a.use := by
  have hAdmitted := (Safety.execution_is_locally_admitted M laws s a hExecuted).2.2
  have hBindings := ValueChain.every_stage_is_bound v handoffLaws
    (M.context s.control) a.root a.path hAdmitted.chain hAdmitted.binding
  have hScopes := Safety.execution_respects_all_scopes M laws handoffLaws s a hExecuted
  intro b hb
  refine ⟨hBindings b hb, ?_⟩
  rcases List.mem_cons.mp hb with hRoot | hPathMem
  · subst b
    exact hScopes.1
  · exact hScopes.2.1 b hPathMem

/-- C3: a known binding or scope failure at any observed stage blocks execution.
A missing implementation proof is NOT itself a runtime observation of failure. -/
theorem unsupported_stage_cannot_execute
    (M : Interface v S I) (laws : AdapterLaws M) (handoffLaws : HandoffLaws v)
    (s : State E C B U S) (a : Attempt B U) (b : B)
    (hStage : b ∈ a.root :: a.path)
    (hFailure : ¬ v.bound (M.context s.control) b ∨ ¬ v.scope b a.use) :
    (capture M s a).decision ≠ .executed := by
  intro hExecuted
  have hStageSupport := execution_requires_every_stage M laws handoffLaws
    s a hExecuted b hStage
  rcases hFailure with hBinding | hScope
  · exact hBinding hStageSupport.1
  · exact hScope hStageSupport.2

/-- C3: failure of the already-public admission postcondition prevents execution.
This is a consequence of check_sound, not disclosure of a concrete checker. -/
theorem inadmissible_attempt_cannot_execute
    (M : Interface v S I) (laws : AdapterLaws M)
    (s : State E C B U S) (a : Attempt B U)
    (hFailure : ¬ Admission M s.control a) :
    (capture M s a).decision ≠ .executed := by
  intro hExecuted
  exact hFailure (Safety.execution_is_locally_admitted M laws s a hExecuted).2.2

/-- C6: the public gate admits its positive branch under the stated conditions.
No claim that every semantically admissible request passes a particular checker,
or that such a request exists in an arbitrary deployment, follows from this. -/
theorem successful_check_permits_execution
    (M : Interface v S I) (s : State E C B U S) (a : Attempt B U)
    (hRunning : s.halted = false) (hAllow : a.request = .allow)
    (hCheck : M.check s.control a = true) :
    (capture M s a).decision = .executed := by
  simp [capture, gate, hRunning, hAllow, hCheck]

/-- C4: changing context and changing its label back does not restore permission
without revalidation. No new revocation or receipt-freshness method is specified. -/
theorem profile_round_trip_cannot_reauthorize
    (M : Interface v S I) (laws : AdapterLaws M)
    (s : State E C B U S) (other : C) (a : Attempt B U) :
    (capture M (History.run M s
      [.reprofile other, .reprofile (M.context s.control)]) a).decision ≠ .executed := by
  exact History.profile_ABA_requires_revalidation M laws s other a

/-- C4: a validation attempt accepting no basis cannot create execution permission.
The actual validation predicate and its implementation remain abstract. -/
theorem failed_revalidation_cannot_execute
    (M : Interface v S I) (laws : AdapterLaws M)
    (s : State E C B U S) (input : I)
    (hRejected : ∀ b, ¬ M.validates s.control input b) (a : Attempt B U) :
    (capture M { s with control := M.revalidate s.control input } a).decision ≠
      .executed := by
  exact Safety.failed_revalidation_closes_gate M laws s input hRejected a

/-- C3: an explicit withhold request is never treated as execution. -/
theorem withhold_cannot_execute
    (M : Interface v S I) (s : State E C B U S) (a : Attempt B U)
    (hWithhold : a.request = .withhold) :
    (capture M s a).decision ≠ .executed := by
  exact Safety.withhold_never_executes M s a hWithhold

/-- C3: logical stop persists throughout an arbitrary finite command continuation.
This is not a claim about a physical emergency stop or an unmodeled reset path. -/
theorem stop_persists_through_history
    (M : Interface v S I) (commands : List (History.Command C B U I))
    (s : State E C B U S) (hStopped : s.halted = true) :
    (History.run M s commands).halted = true := by
  exact History.stopped_run_stays_stopped M commands s hStopped

/-- C2: expose both the existing assurance conclusion and an accepted validation
occurrence INSIDE the prefix preceding this record's capture. The witness comes
from the run and the existing local obligations, not from a certificate supplied
with every input. No concrete state, packet or workflow is serialized here. -/
theorem executed_record_has_prior_validation
    (M : Interface v S I) (laws : AdapterLaws M) (handoffLaws : HandoffLaws v)
    (s : S) (hInitial : ∀ b, ¬ M.available s b)
    (commands : List (History.Command C B U I))
    {V : Type uV} [Category.{vV} V] (publish : E ⥤ V) (r : Record E C B U)
    (hMem : r ∈ (History.run M (initial s) commands).history)
    (hExecuted : r.decision = .executed)
    (hExport : ResponsibilityOS.PreservesPolicy publish r.policyAt) :
    ExecutionAssurance M (initial s) commands publish r ∧
      ∃ (before after : List (History.Command C B U I)) (a : Attempt B U)
        (earlier middle : List (History.Command C B U I)) (input : I),
        commands = before ++ History.Command.attempt a :: after ∧
        r = capture M (History.run M (initial s) before) a ∧
        before = earlier ++ History.Command.revalidate input :: middle ∧
        M.validates (History.run M (initial s) earlier).control input a.root ∧
        Admission M (History.run M (initial s) before).control a := by
  have hAssurance := execution_has_prior_assurance M laws handoffLaws s hInitial
    commands publish r hMem hExecuted hExport
  obtain ⟨before, after, a, hSplit, hCapture, hOrigin, hAdmission⟩ :=
    hAssurance.priorValidation
  obtain ⟨earlier, middle, input, hValidationSplit, hValidated⟩ :=
    History.origin_is_validation_occurrence M before a.root (initial s) hOrigin
  exact ⟨hAssurance, ⟨before, after, a, earlier, middle, input,
    hSplit, hCapture, hValidationSplit, hValidated, hAdmission⟩⟩

/-- C0/C5/C6: a single review entry point joins the existing finite-history theorem,
fail-closed admission, and the conditional positive branch of the public gate.

HistoryAssurance retains all of the original theorem's conclusions: equality to
the no-pruning reference history, historical execution assurance, historical policy
preservation, the exhaustive/disjoint monitoring partition, occurrence counts and
current-support checks. None is replaced by a Boolean certificate or assumed as
an input. All original hypotheses, including historical-policy preservation and
in-range pruning, remain explicit. The additional branches are existing public
consequences, not a new operational approval algorithm or checker completeness.
-/
theorem compositional_assurance_case [DecidableEq C]
    (M : Interface v S I) (laws : AdapterLaws M) (handoffLaws : HandoffLaws v)
    (s : S) (hInitial : ∀ b, ¬ M.available s b)
    (commands : List (History.Command C B U I)) (now : Nat)
    (hTime : History.CutoffsWithin now commands)
    (plan : Governance.MonitoringPlan E C B U)
    {V : Type uV} [Category.{vV} V] (publish : E ⥤ V)
    (hExport : ∀ r ∈ Accountability.pruneExpired now
      (History.run M (initial s) commands).history,
      r.decision = .executed → ResponsibilityOS.PreservesPolicy publish r.policyAt) :
    HistoryAssurance M s commands now plan publish ∧
      (∀ (st : State E C B U S) (a : Attempt B U),
        ¬ Admission M st.control a → (capture M st a).decision ≠ .executed) ∧
      (∀ (st : State E C B U S) (a : Attempt B U),
        st.halted = false → a.request = .allow → M.check st.control a = true →
          (capture M st a).decision = .executed) := by
  refine ⟨no_silent_responsibility_gap M laws handoffLaws s hInitial
    commands now hTime plan publish hExport, ?_, ?_⟩
  · intro st a hFailure
    exact inadmissible_attempt_cannot_execute M laws st a hFailure
  · intro st a hRunning hAllow hCheck
    exact successful_check_permits_execution M st a hRunning hAllow hCheck

end AISICompositionalAssuranceCase

/-! ## Public assurance boundary: four verdicts, admission, and outstanding review

GrayZone.Core is compiled unchanged from its pinned public source, using this
repository's existing Lean/mathlib environment. The remaining Beacon and
Responsibility OS results are referenced in README, not imported as if they
shared this kernel. This section is a semantic reference, NOT a production
controller, evidence parser, cryptographic protocol, or result collector.
-/
namespace AISICompositionalAssuranceCase.Lifecycle

universe uWorld uKey

inductive Verdict where
  | pass | fail | hold | inconsistent
  deriving DecidableEq, Repr

/-- Only existence of positive and negative witnesses is relevant here.
An empty list is inconsistent, not vacuous PASS. Values are abstract truth
projections, not observations, evidence IDs, or a private record format. -/
def classify (xs : List Bool) : Verdict :=
  if true ∈ xs then
    if false ∈ xs then .hold else .pass
  else
    if false ∈ xs then .fail else .inconsistent

theorem pass_iff (xs : List Bool) :
    classify xs = .pass ↔ true ∈ xs ∧ false ∉ xs := by
  by_cases ht : true ∈ xs <;> by_cases hf : false ∈ xs <;>
    simp [classify, ht, hf]

theorem fail_iff (xs : List Bool) :
    classify xs = .fail ↔ false ∈ xs ∧ true ∉ xs := by
  by_cases ht : true ∈ xs <;> by_cases hf : false ∈ xs <;>
    simp [classify, ht, hf]

theorem hold_iff (xs : List Bool) :
    classify xs = .hold ↔ true ∈ xs ∧ false ∈ xs := by
  by_cases ht : true ∈ xs <;> by_cases hf : false ∈ xs <;>
    simp [classify, ht, hf]

theorem inconsistent_iff (xs : List Bool) :
    classify xs = .inconsistent ↔ true ∉ xs ∧ false ∉ xs := by
  by_cases ht : true ∈ xs <;> by_cases hf : false ∈ xs <;>
    simp [classify, ht, hf]

/-- Both support bits must be exact for the declared compatible-world domain.
In particular a producer cannot omit a negative witness to create PASS.
Actual domain adequacy, rule interpretation and source authenticity are external. -/
def ExactProjection {W : Type uWorld} (worlds : Set W) (good : W → Prop)
    (xs : List Bool) : Prop :=
  (true ∈ xs ↔ ∃ w ∈ worlds, good w) ∧
  (false ∈ xs ↔ ∃ w ∈ worlds, ¬ good w)

theorem pass_gray_iff {W : Type uWorld} (worlds : Set W) (good : W → Prop)
    (xs : List Bool) (cover : ExactProjection worlds good xs) :
    classify xs = .pass ↔
      GrayZone.Core.Guaranteed worlds (fun (_ : Unit) w => good w) () := by
  rw [pass_iff]
  constructor
  · intro h
    obtain ⟨w, hw, _⟩ := cover.1.mp h.1
    refine ⟨⟨w, hw⟩, ?_⟩
    intro x hx
    by_contra hn
    exact h.2 (cover.2.mpr ⟨x, hx, hn⟩)
  · intro h
    obtain ⟨w, hw⟩ := h.1
    refine ⟨cover.1.mpr ⟨w, hw, h.2 w hw⟩, ?_⟩
    intro hf
    obtain ⟨x, hx, hn⟩ := cover.2.mp hf
    exact hn (h.2 x hx)

theorem fail_gray_iff {W : Type uWorld} (worlds : Set W) (good : W → Prop)
    (xs : List Bool) (cover : ExactProjection worlds good xs) :
    classify xs = .fail ↔
      GrayZone.Core.Guaranteed worlds (fun (_ : Unit) w => ¬ good w) () := by
  rw [fail_iff]
  constructor
  · intro h
    obtain ⟨w, hw, _⟩ := cover.2.mp h.1
    refine ⟨⟨w, hw⟩, ?_⟩
    intro x hx hp
    exact h.2 (cover.1.mpr ⟨x, hx, hp⟩)
  · intro h
    obtain ⟨w, hw⟩ := h.1
    refine ⟨cover.2.mpr ⟨w, hw, h.2 w hw⟩, ?_⟩
    intro ht
    obtain ⟨x, hx, hp⟩ := cover.1.mp ht
    exact h.2 x hx hp

theorem hold_gray_iff {W : Type uWorld} (worlds : Set W) (good : W → Prop)
    (xs : List Bool) (cover : ExactProjection worlds good xs) :
    classify xs = .hold ↔ (∃ w ∈ worlds, good w) ∧ (∃ w ∈ worlds, ¬ good w) := by
  rw [hold_iff, cover.1, cover.2]

theorem inconsistent_gray_iff {W : Type uWorld} (worlds : Set W) (good : W → Prop)
    (xs : List Bool) (cover : ExactProjection worlds good xs) :
    classify xs = .inconsistent ↔ ¬ worlds.Nonempty := by
  rw [inconsistent_iff, cover.1, cover.2]
  constructor
  · intro h hn
    obtain ⟨w, hw⟩ := hn
    by_cases hp : good w
    · exact h.1 ⟨w, hw, hp⟩
    · exact h.2 ⟨w, hw, hp⟩
  · intro h
    exact ⟨fun ⟨w, hw, _⟩ => h ⟨w, hw⟩, fun ⟨w, hw, _⟩ => h ⟨w, hw⟩⟩

/-- Reuse Gray-Zone's actual sufficient-summary relation. Preservation of
consistency and both definite verdicts forces preservation of all four labels. -/
theorem same_summary_preserves_verdict {W : Type uWorld} (full reduced : Set W)
    (good : W → Prop) (xs ys : List Bool)
    (cx : ExactProjection full good xs) (cy : ExactProjection reduced good ys)
    (summary : GrayZone.Core.SameSummary full reduced (fun (_ : Unit) w => good w)) :
    classify xs = classify ys := by
  have hp : classify xs = .pass ↔ classify ys = .pass :=
    (pass_gray_iff full good xs cx).trans
      ((summary.2 ()).1.trans (pass_gray_iff reduced good ys cy).symm)
  have hf : classify xs = .fail ↔ classify ys = .fail :=
    (fail_gray_iff full good xs cx).trans
      ((summary.2 ()).2.trans (fail_gray_iff reduced good ys cy).symm)
  have hi : classify xs = .inconsistent ↔ classify ys = .inconsistent :=
    (inconsistent_gray_iff full good xs cx).trans
      ((not_congr summary.1).trans (inconsistent_gray_iff reduced good ys cy).symm)
  cases hx : classify xs with
  | pass => exact (hp.mp hx).symm
  | fail => exact (hf.mp hx).symm
  | inconsistent => exact (hi.mp hx).symm
  | hold =>
    cases hy : classify ys with
    | pass => have h := hp.mpr hy; simp [hx] at h
    | fail => have h := hf.mpr hy; simp [hx] at h
    | inconsistent => have h := hi.mpr hy; simp [hx] at h
    | hold => rfl

/-- A retained evidence set preserving the actual Gray-Zone hitting
condition preserves the four-way result of this declared goal. No particular
retention algorithm, proof of authenticity, or all-future-context claim. -/
theorem retained_projection_preserves_verdict {W : Type uWorld} {J : Type uKey}
    (base : Set W) (evidence : J → W → Prop) (live kept : Set J)
    (good : W → Prop) (xs ys : List Bool)
    (cx : ExactProjection (GrayZone.Core.Worlds base evidence live) good xs)
    (cy : ExactProjection (GrayZone.Core.Worlds base evidence (live ∩ kept)) good ys)
    (hits : ∀ w ∈ base, GrayZone.Core.Critical (GrayZone.Core.Worlds base evidence live)
      (fun (_ : Unit) x => good x) w →
        ∃ i, i ∈ live ∧ i ∈ kept ∧ ¬ evidence i w) :
    classify xs = classify ys := by
  exact same_summary_preserves_verdict _ _ good xs ys cx cy
    ((GrayZone.Core.retention_iff_hits base evidence live kept
      (fun (_ : Unit) x => good x)).mpr hits)

/-- A changed evidence set allowing a counterexample cannot still justify PASS.
This is about an enlarged compatible-world set, not arbitrary model changes. -/
theorem withdrawal_counterexample_blocks_pass {W : Type uWorld}
    (worlds : Set W) (good : W → Prop) (xs : List Bool)
    (cover : ExactProjection worlds good xs) (w : W)
    (hw : w ∈ worlds) (bad : ¬ good w) : classify xs ≠ .pass := by
  intro hp
  exact bad (((pass_gray_iff worlds good xs cover).mp hp).2 w hw)

variable {E : Type uE} [Category.{vE} E]
variable {C : Type uC} {B : Type uB} {U : Type uU} {A : Type uA}
variable {S : Type uS} {I : Type uI}
variable {v : Semantics E C B U A}

/-- Strengthen only the already-public abstract check; all other Interface
fields remain definitionally unchanged. This public conjunction is not a
specification of how a private checker produces a valid projection. -/
def guarded (M : Interface v S I) (sample : S → Attempt B U → List Bool) :
    Interface v S I :=
  { M with check := fun s a => M.check s a && decide (classify (sample s a) = .pass) }

theorem guarded_check_iff (M : Interface v S I) (sample : S → Attempt B U → List Bool)
    (s : S) (a : Attempt B U) :
    (guarded M sample).check s a = true ↔
      M.check s a = true ∧ classify (sample s a) = .pass := by
  simp [guarded, Bool.and_eq_true]

theorem guarded_laws (M : Interface v S I) (sample : S → Attempt B U → List Bool)
    (laws : AdapterLaws M) : AdapterLaws (guarded M sample) := by
  constructor
  · intro s a hc
    have h := laws.check_sound s a ((guarded_check_iff M sample s a).mp hc).1
    exact ⟨h.available, h.current, h.binding, h.chain, h.terminalUse, h.configuredUse,
      h.exactRoute⟩
  · exact laws.revalidate_origin
  · exact laws.reprofile_closes
  · exact laws.reprofile_context

/-- Exact logical gate condition. PASS is necessary, never sufficient alone. -/
theorem guarded_capture_iff (M : Interface v S I) (sample : S → Attempt B U → List Bool)
    (s : State E C B U S) (a : Attempt B U) :
    (capture (guarded M sample) s a).decision = .executed ↔
      s.halted = false ∧ a.request = .allow ∧ M.check s.control a = true ∧
        classify (sample s.control a) = .pass := by
  constructor
  · intro h
    have hp := Safety.execution_requires_permission s.halted
      ((guarded M sample).check s.control a) a.request h
    have hc := (guarded_check_iff M sample s.control a).mp hp.2.2
    exact ⟨hp.1, hp.2.1, hc.1, hc.2⟩
  · rintro ⟨hr, ha, hc, hp⟩
    exact successful_check_permits_execution _ s a hr ha
      ((guarded_check_iff M sample s.control a).mpr ⟨hc, hp⟩)

theorem nonpass_never_executes (M : Interface v S I) (sample : S → Attempt B U → List Bool)
    (s : State E C B U S) (a : Attempt B U)
    (h : classify (sample s.control a) ≠ .pass) :
    (capture (guarded M sample) s a).decision ≠ .executed := by
  intro he
  exact h ((guarded_capture_iff M sample s a).mp he).2.2.2

/-- The actual old Admission and the actual public Gray-Zone guarantee hold
together for the SAME state/attempt, under the explicit source projection law. -/
theorem guarded_execution_assured {W : Type uWorld}
    (M : Interface v S I) (sample : S → Attempt B U → List Bool)
    (laws : AdapterLaws M) (s : State E C B U S) (a : Attempt B U)
    (worlds : Set W) (good : W → Prop)
    (cover : ExactProjection worlds good (sample s.control a))
    (he : (capture (guarded M sample) s a).decision = .executed) :
    Admission M s.control a ∧
      GrayZone.Core.Guaranteed worlds (fun (_ : Unit) w => good w) () := by
  have h := (guarded_capture_iff M sample s a).mp he
  exact ⟨laws.check_sound _ _ h.2.2.1, (pass_gray_iff worlds good _ cover).mp h.2.2.2⟩

/-- Finite historical replay: the PASS witness is located at the exact
capture prefix, not today's state. The result presupposes the supplied
history/export assumptions; it does not assert an independently stored
four-valued verdict in the original binary decision record. -/
theorem historical_pass_and_validation
    (M : Interface v S I) (sample : S → Attempt B U → List Bool)
    (laws : AdapterLaws M) (handoffLaws : HandoffLaws v)
    (s : S) (hInitial : ∀ b, ¬ M.available s b)
    (commands : List (History.Command C B U I))
    {V : Type uV} [Category.{vV} V] (publish : E ⥤ V) (r : Record E C B U)
    (hMem : r ∈ (History.run (guarded M sample) (initial s) commands).history)
    (hExecuted : r.decision = .executed)
    (hExport : ResponsibilityOS.PreservesPolicy publish r.policyAt) :
    ExecutionAssurance (guarded M sample) (initial s) commands publish r ∧
      ∃ (before after : List (History.Command C B U I)) (a : Attempt B U),
        commands = before ++ History.Command.attempt a :: after ∧
        r = capture (guarded M sample) (History.run (guarded M sample) (initial s) before) a ∧
        History.Origin (guarded M sample) (initial s) before a.root ∧
        classify (sample (History.run (guarded M sample) (initial s) before).control a) = .pass := by
  have ha := execution_has_prior_assurance (guarded M sample) (guarded_laws M sample laws)
    handoffLaws s hInitial commands publish r hMem hExecuted hExport
  obtain ⟨before, after, a, hSplit, hCapture, hOrigin, _⟩ := ha.priorValidation
  have he : (capture (guarded M sample)
      (History.run (guarded M sample) (initial s) before) a).decision = .executed := by
    rw [← hCapture]
    exact hExecuted
  exact ⟨ha, ⟨before, after, a, hSplit, hCapture, hOrigin,
    ((guarded_capture_iff M sample _ a).mp he).2.2.2⟩⟩

/-- Compose the original finite-history theorem unchanged with the strengthened
check. All original assumptions are explicit, including retention and export. -/
theorem guarded_history_assurance [DecidableEq C]
    (M : Interface v S I) (sample : S → Attempt B U → List Bool)
    (laws : AdapterLaws M) (handoffLaws : HandoffLaws v)
    (s : S) (hInitial : ∀ b, ¬ M.available s b)
    (commands : List (History.Command C B U I)) (now : Nat)
    (hTime : History.CutoffsWithin now commands) (plan : Governance.MonitoringPlan E C B U)
    {V : Type uV} [Category.{vV} V] (publish : E ⥤ V)
    (hExport : ∀ r ∈ Accountability.pruneExpired now
      (History.run (guarded M sample) (initial s) commands).history,
      r.decision = .executed → ResponsibilityOS.PreservesPolicy publish r.policyAt) :
    HistoryAssurance (guarded M sample) s commands now plan publish := by
  exact no_silent_responsibility_gap _ (guarded_laws M sample laws) handoffLaws
    s hInitial commands now hTime plan publish hExport

open GrayZone.Core

/-- Review permission is bound to the actual strengthened logical gate.
The mapping of scope/generation to attempt, evidence of prior reliance, and
authority of any close request remain explicit external inputs. -/
def reviewEvent {K : Type uKey} (M : Interface v S I)
    (sample : S → Attempt B U → List Bool) (s : State E C B U S)
    (attempt : ScopeKey K → Attempt B U) (relied : ScopeKey K → Prop)
    (close : Option (CloseRequest K)) : ReviewEvent K :=
  ⟨relied, fun key => (capture (guarded M sample) s (attempt key)).decision = .executed, close⟩

theorem nonpass_opens_review {K : Type uKey} (M : Interface v S I)
    (sample : S → Attempt B U → List Bool) (s : State E C B U S)
    (attempt : ScopeKey K → Attempt B U) (relied old : ScopeKey K → Prop)
    (close : Option (CloseRequest K)) (key : ScopeKey K)
    (hr : relied key) (hn : classify (sample s.control (attempt key)) ≠ .pass) :
    nextDuties old (reviewEvent M sample s attempt relied close) key := by
  exact lost_permit_opens_review hr (nonpass_never_executes M sample s (attempt key) hn)

/-- An authorized close must carry a justified result/disposition for the very
episode it targets. This is a local external proof obligation, not a mechanism
for collecting results or determining legal responsibility. -/
def ResultCloseLaw {K : Type uKey} (event : ReviewEvent K)
    (resultSupported : ScopeKey K → Prop) : Prop :=
  ∀ request, event.close = some request → request.authorized → resultSupported request.target

theorem no_result_no_authorized_close {K : Type uKey} (event : ReviewEvent K)
    (resultSupported : ScopeKey K → Prop) (law : ResultCloseLaw event resultSupported)
    (key : ScopeKey K) (missing : ¬ resultSupported key) :
    ¬ AuthorizedClose event key := by
  rintro ⟨request, issued, target, auth⟩
  exact missing (target ▸ law request issued auth)

theorem recovered_gate_without_result_preserves_review {K : Type uKey}
    (M : Interface v S I) (sample : S → Attempt B U → List Bool) (s : State E C B U S)
    (attempt : ScopeKey K → Attempt B U) (relied old : ScopeKey K → Prop)
    (close : Option (CloseRequest K)) (key : ScopeKey K)
    (resultSupported : ScopeKey K → Prop)
    (law : ResultCloseLaw (reviewEvent M sample s attempt relied close) resultSupported)
    (missing : ¬ resultSupported key) (pending : old key)
    (he : (capture (guarded M sample) s (attempt key)).decision = .executed) :
    nextDuties old (reviewEvent M sample s attempt relied close) key ∧
      (capture (guarded M sample) s (attempt key)).decision = .executed := by
  exact recovered_permit_does_not_close he pending
    (no_result_no_authorized_close _ resultSupported law key missing)

/-- A supported authorized disposition of this exact episode CAN close its
review duty when no renewed loss creates a new duty at the same event. This is
not an assertion that a real disposition was observed or authorized. -/
theorem supported_disposition_closes_review {K : Type uKey} (event : ReviewEvent K)
    (old : ScopeKey K → Prop) (key : ScopeKey K)
    (resultSupported : ScopeKey K → Prop) (law : ResultCloseLaw event resultSupported)
    (authorized : AuthorizedClose event key)
    (noNew : ¬ (event.relied key ∧ ¬ event.permit key)) :
    resultSupported key ∧ ¬ nextDuties old event key := by
  obtain ⟨request, issued, target, auth⟩ := authorized
  refine ⟨target ▸ law request issued auth, ?_⟩
  intro h
  rcases h with h | h
  · exact noNew h
  · exact h.2 ⟨request, issued, target, auth⟩

/-- Across any finite review trace a missing supported disposition cannot
silently discharge an already pending duty. The trace need not be the JP
command list; completeness and synchronization are separate obligations. -/
theorem unsupported_result_trace_preserves_review {K : Type uKey}
    (events : List (ReviewEvent K)) (old : ScopeKey K → Prop)
    (resultSupported : ReviewEvent K → ScopeKey K → Prop) (key : ScopeKey K)
    (pending : old key)
    (laws : ∀ e ∈ events, ResultCloseLaw e (resultSupported e))
    (missing : ∀ e ∈ events, ¬ resultSupported e key) :
    runDuties old events key := by
  exact duty_persists_along_trace events old key pending
    (fun e he => no_result_no_authorized_close e (resultSupported e) (laws e he) key (missing e he))

/-! ## Small abstract regression witnesses (kernel reduction, no native_decide) -/
example : classify [] = .inconsistent := by decide
example : classify [true] = .pass := by decide
example : classify [false] = .fail := by decide
example : classify [true, false] = .hold := by decide
example : classify [false, true, true] = .hold := by decide
example : classify [true, true] = .pass := by decide
example : gate false true .allow = .executed := by decide
example : gate true true .allow = .stopped := by decide
example : gate false true .withhold = .held := by decide
example : gate false false .allow = .held := by decide

/-! Existing singleton witness only: run the actual public capture function over
all Boolean result lists of length 0..4, both old-check states, both halt states,
all three requests, and valid/invalid paths. These are synthetic kernel-reduced
regressions, not a new adapter or a multi-organization deployment claim. -/
private def boolLists : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 => (boolLists n).flatMap (fun xs => [true :: xs, false :: xs])

private def smallSamples : List (List Bool) := (List.range 5).flatMap boolLists

private def expectedVerdict (xs : List Bool) : Verdict :=
  if xs.isEmpty then .inconsistent
  else if xs.all id then .pass
  else if xs.all (fun x => !x) then .fail else .hold

private def toyCaptureRegression (xs : List Bool) (available halted route : Bool)
    (request : Request) : Bool :=
  let st := { initial (E := ResponsibilityOS.CollapseCounterexample.EObj)
    (C := Unit) (B := Unit) (U := Unit) available with halted := halted }
  let a := { Examples.useExample with request := request, path := if route then [] else [()] }
  let expected : Decision :=
    if halted then .stopped else if request = .stop then .stopped
    else if request = .allow ∧ available = true ∧ route = true ∧
      xs.isEmpty = false ∧ xs.all id = true then .executed else .held
  decide ((capture (guarded Examples.toy (fun _ _ => xs)) st a).decision = expected)

theorem finite_verdict_regression :
    smallSamples.length = 31 ∧
      smallSamples.all (fun xs => decide (classify xs = expectedVerdict xs)) = true := by
  decide

set_option maxRecDepth 4096 in
set_option maxHeartbeats 4000000 in
theorem finite_gate_regression :
    smallSamples.all (fun xs =>
      [false, true].all (fun available =>
        [false, true].all (fun halted =>
          [false, true].all (fun route =>
            ([.allow, .withhold, .stop] : List Request).all
              (toyCaptureRegression xs available halted route))))) = true := by
  decide

/-- Nonvacuity in the existing toy: independent candidate projection agrees with
the old gate, validation occurs first and the permitted record is retained. -/
theorem guarded_toy_nonvacuous :
    let m := guarded Examples.toy (fun _ _ => [true])
    (capture m (History.run m (initial false) [.revalidate ()]) Examples.useExample).decision =
      .executed ∧
    capture m (History.run m (initial false) [.revalidate ()]) Examples.useExample ∈
      Accountability.pruneExpired 0 (History.run m (initial false) Examples.commands).history := by
  constructor
  · rfl
  · change capture (guarded Examples.toy (fun _ _ => [true])) (initial true) Examples.useExample ∈
      [capture (guarded Examples.toy (fun _ _ => [true])) (initial true) Examples.useExample]
    simp

example :
    let m := guarded Examples.toy (fun _ _ => [true])
    (capture m (History.run m (initial false)
      [.revalidate (), .reprofile (), .reprofile ()]) Examples.useExample).decision ≠ .executed := by
  decide

example :
    let m := guarded Examples.toy (fun _ _ => [true, false])
    (capture m (History.run m (initial false) [.revalidate ()]) Examples.useExample).decision =
      .held := by decide

example :
    let m := guarded Examples.toy (fun _ _ => [])
    (capture m (History.run m (initial false) [.revalidate ()]) Examples.useExample).decision =
      .held := by decide

/-! Tiny review regressions, using actual Gray-Zone scope/generation semantics.
These are deliberately synthetic and do not specify any production close format. -/
private def reviewKey : ScopeKey Unit := ⟨(), 0⟩
private def testClose (generation : Nat) : CloseRequest Unit := ⟨⟨(), generation⟩, True⟩
private def testReview (permit : Bool) (close : Option (CloseRequest Unit)) : ReviewEvent Unit :=
  ⟨fun _ => True, fun _ => permit = true, close⟩

-- Renewed loss takes precedence over even an authorized same-generation close.
example : nextDuties (fun _ => False) (testReview false (some (testClose 0))) reviewKey := by
  apply lost_permit_opens_review
  · trivial
  · simp [testReview]

-- An authorized disposition for the wrong generation cannot discharge the duty.
example : nextDuties (fun _ => True) (testReview true (some (testClose 1))) reviewKey := by
  apply old_duty_persists True.intro
  apply different_generation_cannot_close (request := testClose 1) rfl
  decide

-- A supported disposition for this exact generation can discharge it.
example : ¬ nextDuties (fun _ => True) (testReview true (some (testClose 0))) reviewKey := by
  have ha : AuthorizedClose (testReview true (some (testClose 0))) reviewKey :=
    ⟨testClose 0, rfl, rfl, True.intro⟩
  exact (supported_disposition_closes_review _ (fun _ => True) reviewKey
    (fun _ => True) (fun _ _ _ => True.intro) ha (by simp [testReview])).2

-- Loss followed by recovery, without a close, leaves a duty open.
example : runDuties (fun _ => False) [testReview false none, testReview true none] reviewKey := by
  change nextDuties (nextDuties (fun _ => False) (testReview false none))
    (testReview true none) reviewKey
  apply old_duty_persists
  · apply lost_permit_opens_review
    · trivial
    · simp [testReview]
  · rintro ⟨request, issued, _, _⟩
    simp [testReview] at issued

end AISICompositionalAssuranceCase.Lifecycle
