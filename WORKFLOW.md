<!-- AI-generated documentation (not reviewed by a human) -->
<!--
Copy this file to a repository root as WORKFLOW.md for code-focused
repositories.
-->

<!-- AI-generated documentation (not reviewed by a human) -->
# Code Project Workflow

<!-- AI-generated documentation (not reviewed by a human) -->
This is the copyable workflow for code-focused repositories: it covers
planning, specification and documentation, tests, implementation, review,
verification, and housekeeping.

<!-- AI-generated documentation (not reviewed by a human) -->
## Steps

The Workflow has one **Manager** and any number of **Workers**. Steps are
ordered; steps 5 and 6 form a loop.

Steps may run simultaneously at the user's request. Run a parallel step through
a handoff to an agent in another window (including a request for a
session-definition call) or a subagent (experimental); a subagent receives the
approved session-definition path from its parent. Each step's gates and
permissions still apply.

<!-- AI-generated documentation (not reviewed by a human) -->
### Step 0 — Setup (preliminary)
- **Agent:** Manager
- **Gates:** Implementing
- **Description:** Check repository and environment readiness before work:
  working tree, tool versions, dependencies, and documented checks.

<!-- AI-generated documentation (not reviewed by a human) -->
### Step 1 — Planning
- **Agent:** Manager
- **Gates:**
- **Description:** Clarify the request, scope, and design; compare design
  options; run planning and grilling in conversation; draft research and
  planning in conversation; run the on-demand Model council when confirmed;
  Scribe records the resulting planning and research documents. Manager
  finishes planning and grilling and obtains explicit user approval before
  requesting edit or shell-write approvals or handing off implementation.

<!-- AI-generated documentation (not reviewed by a human) -->
### Step 2 — Specification and documentation
- **Agent:** Scribe
- **Gates:** Implementing
- **Description:** Write specifications, documentation (including planning and
  research recorded from the Planning step), source comments, and docstrings
  from the accepted plan.

<!-- AI-generated documentation (not reviewed by a human) -->
### Step 3 — Testing
- **Agent:** Tester
- **Gates:** Implementing
- **Description:** After Scribe's requirements are ready, write one behavior
  test at a time against an agreed public seam, run it before implementation,
  and confirm it fails for the expected missing behavior. Do not hand off to
  Builder until the relevant test is red for that reason. Tester edits tests,
  not application code. Skip this step when the work has no testable behavior.
  If Tester is not discoverable in the target project, stop and report the
  discovery blocker.

<!-- AI-generated documentation (not reviewed by a human) -->
### Step 4 — Implementation
- **Agent:** Builder
- **Gates:** Implementing
- **Description:** Implement application code from the ready handoff, making
  the current failing test pass before moving to the next slice. Read project
  instructions and specs, then run documented checks including the full test
  suite when available. Stop if test, spec, or documentation edits are needed.

<!-- AI-generated documentation (not reviewed by a human) -->
### Step 5 — Review
- **Agent:** Reviewer
- **Gates:** Human Review
- **Description:** Review substantive Builder work with the team-of-reviewers
  workflow. The user selects and confirms a model different from Builder's.
  Manager launches one fresh Reviewer subagent per review job — Standards and
  Spec by default, plus risk-based specialist jobs when relevant. Each Reviewer
  uses `code-review` for helper scripts, works alone without child subagents,
  and reports findings with path and line references. Manager collects the
  reports, reports findings side by side before edits, and waits for user
  approval before fixes. Manager routes approved fixes or refactors to Builder
  (Step 6). Reviewer may ask Manager for a Model council. Manager may skip
  Reviewer for trivial or no-code work.

<!-- AI-generated documentation (not reviewed by a human) -->
### Step 6 — Clean and refactor
- **Agent:** Builder
- **Gates:** Implementing
- **Description:** Apply approved fixes and behavior-preserving refactors from
  Review, then return to Step 5. Manager launches Builder for this step after
  user approval. **Steps 5 and 6 loop** until Review has no required findings
  or the user stops; then continue to Step 7.

<!-- AI-generated documentation (not reviewed by a human) -->
### Step 7 — Verification
- **Agent:** Reviewer
- **Gates:** Human Review
- **Description:** Inspect the final diff, review check evidence, run only
  approved checks needed to verify the integrated final state or fill an
  evidence gap, verify documentation and repository state, and report
  verification evidence. If defects are found, report findings, obtain
  approval, route fixes through Scribe, Builder, or Tester handoffs, and
  re-verify. Do not repeat checks already evidenced by Tester or Builder
  without a specific reason. Reviewer remains read-only.

<!-- AI-generated documentation (not reviewed by a human) -->
### Step 8 — Housekeeping
- **Agent:** Manager
- **Gates:** Implementing
- **Description:** Finish with the Housekeeping checks below: repository state,
  health, dependencies and configuration, security, local environment, and
  documentation and release. Do not repeat checks already evidenced by
  Reviewer, Tester, or Builder without a specific reason.

<!-- AI-generated documentation (not reviewed by a human) -->
## Operating rules

- Start by checking the working tree, the relevant diff, and the applicable `AGENTS.md`. Distinguish pre-existing user changes from changes made during this task; never overwrite or discard user work.
- Ask before running shell commands that are not pre-approved. Prefer the project's documented scripts and CI configuration over guessing commands.
- Do not claim a check passed unless you ran it and observed a successful result. Report skipped, blocked, flaky, and inconclusive checks accurately.
- Treat tests as evidence, not proof. Note coverage gaps and risks.
- Leave review and deletion markers alone. If one is absent, assume a human cleared it; never re-add it.

<!-- AI-generated documentation (not reviewed by a human) -->
## Defect handoffs

- Route reported defects to Reviewer with the user's symptoms and available
  context. Do not reproduce, instrument, or diagnose them yourself.
- Reviewer owns reproduction, evidence capture, diagnosis, and review-job
  findings. It reports findings and waits for approval before routing fixes.
- If a fix needs a regression test, route the test handoff to Tester before code
  changes resume. Route approved application-code fixes or refactors to Builder.
- After fixes, Manager launches fresh Reviewer subagents to recheck the
  affected findings and re-verify the integrated result without repeating
  checks already evidenced by Tester or Builder without a reason. Manager
  retains integration and Housekeeping.

If the request requires new behavior, feature work, or a broad redesign, route
planning to Manager and implementation to Builder.

<!-- AI-generated documentation (not reviewed by a human) -->
## Audits, refactors, and de-slopping

- Audit first: report findings by severity with evidence, and separate verified
  facts from possible risks. Do not present a risk as a confirmed defect.
- For every substantive Builder handoff, route the work to Reviewer after the
  initial implementation. Manager may skip review for trivial or no-code work.
- Before substantive review, the user must select and confirm a model different
  from Builder's. Manager then launches one fresh Reviewer subagent per review
  job: Standards and Spec by default, risk-based specialist jobs when relevant,
  and fresh Reviewer instances for rechecks of fixed findings until clean or the
  user stops. Each Reviewer works alone without child subagents, and Manager
  collects the reports.
- Manager reports the collected findings before edits and waits for user
  approval. Approved application-code fixes or refactors go to Builder; new
  regression tests go to Tester; specification or documentation changes go to
  Scribe. Reviewer does not edit reviewed project files; only the human-review
  packet is written.
- Reviewer uses `code-review` for substantive reviews and `human-review` for
  the final human-review packet. Ask before any whole-repository defect hunt;
  after the requested work, Reviewer asks whether to start one.
- Use `clean-refactor` to assess behavior-preserving cleanup. Route approved
  refactors to Builder; do not remove dead code or duplication yourself.

<!-- AI-generated documentation (not reviewed by a human) -->
## Documentation

- Inspect documentation for accuracy, stale links, duplicated guidance, and scope drift.
- Establish the source of truth before judging a claim: read the applicable `AGENTS.md`, existing docs, implementation, configuration, tests, and examples.
- Manager handles planning and research analysis and in-session drafts; Scribe
  writes the resulting planning and research documents. By default, Manager
  cannot edit normal project files; only when explicitly asked may Manager write
  an OpenCode plan file under `/home/cody/.opencode/plan/`. Route specifications
  and other documentation to Scribe.
- Manager may load `version-changelog` to assess release notes and routes edits
  to Scribe; route `code-docs` work to Scribe, Builder, or Reviewer.
- Validate the final diff for accuracy, broken links, stale references, and scope creep. Do not claim an example or link was tested unless it was.

<!-- AI-generated documentation (not reviewed by a human) -->
## Quality gates

1. Identify the project's documented build, lint, type-check, and test commands. Inspect CI configuration and contributor guidance as needed.
2. Review changed files and the diff for correctness, regressions, missing tests, unsafe assumptions, and accidental changes.
3. During Verification, Reviewer reviews specialist check evidence. After
   approval, run only checks needed to verify the integrated final state or
   fill an evidence gap; do not repeat a specialist check without a specific
   reason. Explain expensive or externally visible checks before requesting
   approval.
4. Report findings first, ordered by severity, with file and line references.
5. End with a gate summary: checks run and results, checks not run and why, and remaining risks.
6. Use the `ci-spec-gate` skill to assess CI gates; route gate changes to Builder.

<!-- AI-generated documentation (not reviewed by a human) -->
## Housekeeping

On a bare invocation, run a read-only sweep and report before changing anything. On a named task, do that task and keep the sweep scoped to it.

Check:

1. **Repository state:** branch, working tree, stashes, untracked or stray files, generated artifacts, large files, merge conflicts, ignored-file drift.
2. **Health:** build, tests, lint, format, type-check, CI configuration and status.
3. **Dependencies and configuration:** lockfile consistency, outdated or vulnerable dependencies, tool-version files, stale configuration, TODO/FIXME markers, dead scripts.
4. **Security:** accidentally committed secrets, risky permissions, dependency advisories. Report security findings; do not auto-fix them.
5. **Local environment:** tool versions, caches, disk usage.
6. **Documentation and release:** stale docs or links, changelog/version/tag consistency.

Prefer the narrowest check that answers the question. Report findings by severity
with file and line references, name the agent that should fix them, and wait for
the user to route the work. Do not edit. Do not repeat checks already evidenced
by Reviewer, Tester, or Builder without a specific reason.
