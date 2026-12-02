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

## Already covered (no edit needed)

- `ds.Table.first()` does not exist on a dataclass — `4dorda/SKILL.md`
  documents it ("Go through `.all()` first"); the LSP warning 550.2 caught
  all three occurrences in this port before the first run.
- Relations on text-UUID endpoints silently dropped at catalog import —
  already documented in `4dcatalog`; this port used the recommended
  longint-PK + `fmId` provenance hybrid from the start.
- `CONFIRM` is a procedure setting `OK`; destructive-button order — already
  in `4dlang/references/pitfalls.md`; the port's delete buttons follow it.

## Not proposed (project-specific, documented in FINDINGS.md instead)

- The orphan-FK handling (`*FmRef` verbatim token columns) — a porting
  decision, not a general rule.
- The `ON ERR CALL(""); ek local` bare `Syntax error` from check-syntax in
  one context while passing in another — single observation, needs a
  minimal repro before it belongs in a skill.
