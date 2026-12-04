# SKILLS PR proposal — edits proposed to miyako/skills

Findings from porting Claris sample app 0124 (部品管理) to 4D 21.2 that are
**not** yet covered by the skillset, with the exact edits applied on the PR
branch:

## 1. `4dlang` → `references/pitfalls.md` — `String(date; "yyyy/mm/dd")`

Lowercase `mm` in a date picture is minutes, not months, on 21.2:
`String(!2023-09-05!; "yyyy/mm/dd")` → `2023/00/05`. Month is `MM`.
Caught by a headless port assertion on the first full test run.

*Row added to the "Number Formatting, File API and Commands That Look Like
Procedures" table, next to the other `String` picture rows.*

## 2. `4dlang` → `references/pitfalls.md` — `For each` over an entity selection

The existing row covers a nested collection iterated into a `Text` variable
(`[54] Argument types are incompatible`). The same failure hits entity
selections: `For each ($types; ds.MoveTypes.all().orderBy("id asc"))` with
`$types` declared `Collection` raises the same `[54]` because the item is an
entity. Declared `Object`, everything works. In GUI mode the uncaught error
is a modal dialog that blocks the process — this hung a form-capture run of
this port for 10 minutes before the headless probe isolated it.

*Sentence appended to the existing `For each ($t : Text; $nested)` row.*

## 3. `4dorda` → `SKILL.md` — computed getters cannot return `Variant`

`Function get lastAddedDate() : Variant` is rejected by check-syntax
(`Getter function 'PartsEntity.get lastAddedDate' has invalid return type`).
Since `EntitySelection.max()` / `.sum()` return Null for an empty selection,
the workable pattern is: declare the scalar type (`Date`), funnel the
Variant through a local variable, and return the type's empty value
(`!00-00-00!`) — callers then test `$d=!00-00-00!`, not `$d=Null`.

*Bullet added after "Make getters Null-safe" in "Entity Classes and
Computed Attributes".*

## 7. `4dlang` → `references/pitfalls.md` — `PICTURE FROM FILE` does not exist on 21.2

The pitfalls table row that contrasts `READ PICTURE FILE` (statement) with
`PICTURE FROM FILE` (function) is wrong for 21.2 LTS: the parser resolves
`PICTURE FROM FILE($path)` as a call to a **project method**
(`[-10508] Project method not found`, the same failure shape as the
`DateTime(...)` row), and check-syntax reports a bare `Syntax error`
(measured on 100695, runtime + LSP). `READ PICTURE FILE` is the only
working form. Related trap when probing: an unassigned `Picture` variable
reads as a picture, not Null, so `Value type(...)#Is null` reports success
even after the failed load — check the error, or use `PICTURE PROPERTIES`.

*Row corrected; note added that the LSP does flag the bad form as a syntax
error, so check-syntax catches it before runtime.*

## 8. `4dform` → `references/objects/listbox.md` — (already covered, confirmed)

The "minWidths plus the ≈ 15 px scroll bar must fit" rule is already
documented; this port hit the *width* variant (column `width`s 710 px in a
720 px list box → permanent horizontal scroll bar). No edit proposed —
the existing row covers it once `width` is read as including `minWidth`.

## Already covered (no edit needed)

- `ds.Table.first()` does not exist on a dataclass — `4dorda/SKILL.md`
  documents it ("Go through `.all()` first"); the LSP warning 550.2 caught
  all three occurrences in this port before the first run.
- Relations on text-UUID endpoints silently dropped at catalog import —
  already documented in `4dcatalog`; this port used the recommended
  longint-PK + `fmId` provenance hybrid from the start.
- `CONFIRM` is a procedure setting `OK`; destructive-button order — already
  in `4dlang/references/pitfalls.md`; the port's delete buttons follow it.

## 4. `4dstartup` → `SKILL.md` — seed (or any side effect) before the hop

`CALL WORKER(1; Current method name; {})` from process 1 is a self-queue.
GUI 4D does run the queued task once `On Startup` returns and process 1
idles, but **tool4d never does** — a startup method that only queues and
returns leaves the task unexecuted forever. Anything that must happen at
startup regardless of the hop (seeding an empty database) belongs *before*
the `CALL WORKER`, guarded so it is idempotent
(`If (ds.Parts.all().length=0) …`). Measured on 21.2 LTS 100695: fresh
data file + tool4d → 0 records with the hop-only pattern, seeded records
with the seed-before-hop pattern; GUI 4D seeded in both.

*Short paragraph appended to the "`--startup-method` runs in process 1"
section, which already documents the starvation symptom.*

## 5. `4dcss` → `references/dark-mode.md` — button captions adapt, faces do not

On macOS a regular button with no `stroke` renders a **white face in both
schemes** while its caption follows the color scheme — white-on-white in
dark mode. `fill` cannot recolor the face (only `style:custom` +
`borderFillColor`), so the practical rule is: give every button an explicit
scheme-independent `stroke` (e.g. `#1A1A1A`) unless the face is also
pinned. Same for inputs pinned to a light `fill` (`#ECF0F1`): without an
explicit `stroke` their caption turns white in dark mode. And inputs with
no `fill` at all patch **black** in dark mode — decorative overlays over a
colored banner need `"fill": "transparent"`.

*New subsection "Controls without explicit colours" next to the
`prefers-color-scheme` section.*

## 6. `4dcli` → `SKILL.md` — capture-chain gotchas

- The screenshot endpoints `QUIT 4D` silently when `--user-param` has
  fewer `:`-separated segments than the endpoint parses — a 4-segment
  `Form:Page:lang:path` (factory forgotten) exits in ~3 s with no output.
  Always pass the full `Form:Page:lang:factory:path`, empty segments
  included.
- `FORM SCREENSHOT` output is **RGBA**: the form margin strip outside the
  rightmost object has alpha 0 (shows the window background at runtime).
  Pixel checks must use the alpha channel, or they misread the margin as
  black.
- New endpoint shipped in this port: `dialog_screenshot_scheme` — same
  chain plus a `SET APPLICATION COLOR SCHEME(scheme)` segment, because
  processes launched from agents/CI do not reliably follow a System Events
  dark-mode toggle (byte-identical captures despite
  `AppleInterfaceStyle=Dark`); the 4D-level scheme switch always renders.

## 9. `4dform` — turn the layout check into a done-gate step (process)

Every geometry failure in this port was already documented in the
skillset — the "check every adjacent pair" pitfall, the ≈ 15 px scroll
bar reserve in `listbox.md`, `rowHeight` as a string — yet the shipped
forms still overlapped (the menu button left behind by a batch footer
move) and still showed a horizontal scroll bar (column widths 710 px in
a 720 px list box). Reading the rule once does not prevent violating it
two rounds later; only a mechanical gate does. Committed to the PR
branch (`fa695ec`):

- `form_layout_calc.py` now also checks list box column width/minWidth
  sums against width − ~15 px (skipped when `scrollbarHorizontal` is
  `"hidden"`), exiting non-zero like the overlap check; verified against
  both historical mistakes in this repository's git history
  (`partList x btnMenu: 100px horizontally, 32px vertically` and
  `column widths sum 710 > 705`).
- `SKILL.md` Definition of Done gains step 4: run the layout check for
  every form whose geometry changed.
- `layout.md` gains a "Scripted geometry edits" section: select batch
  targets by geometric extent, never by a hand-written predicate; print
  the selected set; re-run the checker after every scripted edit;
  verify capture size = content extent + margins.

The general lesson recorded here: when a mistake matches a documented
rule, the fix is not another paragraph — it is wiring the rule into the
gate that runs unconditionally.

## Not proposed (project-specific, documented in FINDINGS.md instead)

- The orphan-FK handling (`*FmRef` verbatim token columns) — a porting
  decision, not a general rule.
- The `ON ERR CALL(""); ek local` bare `Syntax error` from check-syntax in
  one context while passing in another — single observation, needs a
  minimal repro before it belongs in a skill.
