# Plan: 0002_2026-12-12_review-fixes

Task: In words: component fixes from the test review | Shape: solo -- one area per item, one builder, one verifier | Status: running

## 1. Context

The fixes the user approved after reviewing the tests, with their tests, and the sweeps for three rules the review added. Nothing else changes. The previous session on the area is `Documentation/Sessions/0001_2026-12-12_tests/`, when the repo has one.

## 2. Decisions

The user answered "Sure" to each numbered item below, as worded here, unless a quote says otherwise.

- **D22 -- Rolling counter.** "The rolling counter shows nothing for a negative number. Suggest: show it."
- **D23 -- Compact page indicator.** "The compact page indicator's edge dots only reach full size at `edgeDotScale` 0.5. Suggest: fix." The scale runs evenly from `edgeDotScale` at the outermost dot to 1 at the first full-size one, so 0.5 draws as it does today.
- **D25 -- Negative counts.** "A negative total, code length, or group count crashes some components. Suggest: treat it as zero." The page indicators' `total`, the code entry view's length, and the carousel's `numberOfDuplicateGroups`.
- **D3 -- Where a component's types go.** A type only one component uses, such as `VBottomSheetDragEndAction` or `VSliderValueMath`, stays flat in its folder. One that several share, as `StaticPagerTabViewMath` and `NotificationPresentationMath`, stays in `Core/Utilities/`. Nothing moves. *Ruling.*
- **C1 -- Module qualifier.** "Swift.max should be Swift::max. [...] Do sweep if needed." -- every module qualifier in the repo's Swift, a type's included, such as `any Core::SessionManager`. A qualifier nothing clashes with is dropped instead. See `swift-idioms`.
- **C2 -- Caps comments.** "I had some comment with caps, such as "// CENTER". [...] we should probably use normal marks for them [...] All capps need to go everywhere!" -- every all-caps group label. `TODO`, `FIXME`, and acronyms stay. See `swift-code-organization`.
- **C3 -- Math out of views.** "I like this idea of "maths" or something, as it keeps logic out of views. [...] Plus, they are testable now." -- applies to math in a view this change touches anyway. No sweep for it.

Skill questions: none.

## 3. Contracts

None.

## 4. File Ownership

Every file the items touch, the builder's. `Documentation/Sessions/0002_2026-12-12_review-fixes/Plan.md`, the orchestrator's.

## 5. Units

One builder, alone in the tree.

## 6. Checks

- The commands in `CLAUDE.md` under Checks.
- End of change: the lint pass in `swift-lint` over the touched files, whole, and the build's warnings in them.

## Ledger

- Plan -- written -- `Plan.md`
- Build -- done -- `Handoffs/3-library.json`
- Verify -- seven findings, all applied -- `Handoffs/4-verify-library.json`
- Ruling: the minus sign takes the digit text configuration, and doesn't roll -- a look of its own would be new public API -- if wrong, the Appearance gains a `signTextConfiguration`
- Ruling: the changelog's version headings take `##` -- Markdown files here never take `###` -- one replacement
- The builder's other rulings are in its handoff
- Checks -- macOS 146 and iOS 146 tests passed, no warnings
