# FINDINGS — porting Claris sample app 0124 (部品管理) to 4D 21.2

Environment: 4D 21.2 LTS build 100695 (tool4d + full 4D), macOS.
Skillset: miyako/skills (dist), mounted as `.agents`.

## What went smoothly

- `fmp2sqlite` recovered the full schema, all records and the FK graph of
  `部品管理.fmp12` (11.1 MB) without FileMaker Pro. The dump even exposed
  the template's framework columns (作成_*, 有効_*, check, clipboard,
  タイトル_*, ---- dividers), which made the "what not to port" decision
  mechanical.
- The longint-PK + `fmId` provenance-column hybrid worked first try: declared
  relations (all six) resolved at runtime, `fromCollection` imported every
  table, and orphan FKs map cleanly to 0 → Null relations.
- All 17 headless assertions passed on the first full run after one date
  format fix (below): counts, verbatim UUIDs, 1toN/Nto1 traversal, computed
  attributes (現在数量 900, 部品合計 3/2, 住所_連結), orphan handling, date
  typing.
- The 4dcli screenshot chain (dialog_screenshot_with_data →
  goto_page_then_screenshot → screenshot_and_accept) captured all 11 forms
  with `FORM SCREENSHOT` — no desktop interference, one process per capture.

## Chokepoints and fixes

1. **`String(date; "yyyy/mm/dd")` renders `2023/00/05`.** In 4D 21.2 the
   ICU-style pattern treats lowercase `mm` as **minutes**, not months —
   `yyyy/MM/dd` is required. The headless test caught it immediately
   (`FAIL weekday format=2023/00/05（火）`). Documented here because both
   `String` docs and muscle memory suggest `mm`.
2. **`ds.Table.first()` does not exist** — `first()` is an EntitySelection
   method; on a dataclass you need `ds.Table.all().first()`. The 4D LSP
   (tool4d-lsp-stdio check-syntax, warning 550.2) caught all three
   occurrences before the first run.
3. **Variant-returning computed getters are rejected** (`Getter function
   'PartsEntity.get lastAddedDate' has invalid return type`). Getters that
   may be "empty" must declare a scalar type and return the empty date
   `!00-00-00!` instead of Null; `EntitySelection.max()` returns Null for an
   empty selection, so the getter funnels it through a local `Variant`.
4. **`.4DForm` schema strictness**: `multiline` is an enum
   (`automatic`/`yes`/`no`), not a boolean, and a multiline `input` rejects
   `wordwrap` — the schema validation pass caught both before runtime.
5. **`ON ERR CALL(""); ek local`** inside the top-level test method raised a
   bare `Syntax error` from the LSP, while the identical line inside
   `dump_on_err.4dm` passed. Workaround: do not clear the error handler in
   the test method (the process quits right after anyway).

## Source-file limitations (accepted)

- Layouts, scripts and value lists are compressed inside the .fmp12 and not
  recoverable without FileMaker Pro. The UI was rebuilt from the two official
  product screenshots (OCR'd) plus field/calculation names from the dump.
- Container data (画像 / 写真 / ロゴ) is not exported by fmptools; the
  picture fields exist and display, but seed empty.
- The 分類 (category) value list lives in the .fmp12; the port feeds the
  dropdown from the distinct values present in the data instead.

## Data archaeology

The orphan FKs tell the sample's history: deleted product A1A4A5A7… appears
as a *living record* in the sibling sample 機械点検システム (app0141) — the
two samples share a template, and 部品管理's distributed copy had already
deleted the test products/parts while keeping their join and ledger rows.
Ports should expect this and keep the rows (blank related field, verbatim
token preserved), exactly like FileMaker does.
