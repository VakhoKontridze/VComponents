# Open Items

Shape: solo. The user: "Fix everything that needs fixing."

- **G4. A rolling counter never shows a negative zero.** A value that rounds to zero at the shown fraction digits reads as `0.00`, with no minus sign, for every value type and both transitions into and out of it.
- **G5. No public count traps on a negative value.** The earlier session's handoff lists the ones left, such as `visibleDots`, `centerDots`, `minFractionDigits`, and `maxFractionDigits`. Each reads as zero, or as the smallest value that draws something where zero has no meaning, in the way the counts fixed before do it. A pair of limits given in the wrong order doesn't trap either.

## Ledger

- Plan -- written -- `Plan.md`
- Build -- done -- `Handoffs/3-library.json`
- Verify -- one regression and three smaller points, fixed -- `Handoffs/4-verify-library.json`
- Ruling: `VPageIndicator` selects the nearest dot too -- the compact one hands small totals to it, so both draw the same -- a caller that passes -1 to select nothing now gets the first dot
