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

## Follow-up round — dark mode, polish and seeding

6. **Buttons: the caption adapts to the color scheme, the face does not.**
   With no `stroke` in the form JSON, a macOS regular button renders a
   white face in *both* schemes while the caption follows the scheme —
   white-on-white in dark mode. `fill` cannot fix the face (only
   `style:custom` + `borderFillColor` can), so the robust fix is an
   explicit `stroke` on every button: `"stroke": "#1A1A1A"` is readable on
   the white face in light *and* dark mode. The same applies to read-only
   inputs pinned to a light fill (`#ECF0F1`): give them an explicit dark
   `stroke` or their caption turns white in dark mode.
7. **The form margin strip is unpainted, not white.** `FORM SCREENSHOT`
   returns RGBA; the area right of the rightmost object (the form's
   `rightMargin`) has alpha 0 — in a real window it shows the window
   background, which is why the banner "has a right margin". Widening the
   banner by the margin only moves the gap (the margin strip is always
   outside the rightmost object). The fix is `rightMargin: 0` on banner
   forms so the window hugs the banner; the banner overhangs the list box
   by the old margin instead.
8. **Non-enterable inputs have no default fill — they patch black in dark
   mode.** Inputs over the banner need `"fill": "transparent"` to let the
   banner show through (verified by pixel check: the input area renders
   exactly `#2C3E50` in the dark capture).
9. **`CALL WORKER(1; …)` from process 1 never runs the queued task in
   tool4d.** GUI 4D processes the self-queued task once `On Startup`
   returns and process 1 idles (verified: seeding ran), but tool4d never
   does — a fresh data file stayed empty. Fix: run `SeedData(True)`
   *before* the hop in `Start` (it is silent and self-skipping), so
   seeding no longer depends on the hop executing.
10. **Agent-launched 4D does not follow a System Events dark-mode toggle.**
    Toggling `appearance preferences` (and confirming
    `AppleInterfaceStyle=Dark`) still produced byte-identical light
    captures. The reliable lever is 4D's own
    `SET APPLICATION COLOR SCHEME("dark")` — added as the
    `dialog_screenshot_scheme` CLI endpoint
    (`--user-param "Form:Page:lang:factory:scheme:/path.png"`), which
    renders the real dark theme regardless of the launch context.
11. **A short `--user-param` silently quits 4D.** The screenshot endpoints
    `QUIT 4D` when the parameter has fewer segments than expected —
    `Form:1::path` (4 segments, factory forgotten) exits in ~3 s with no
    output at all. Count the colons.

## Second follow-up round — list boxes, photos

12. **`PICTURE FROM FILE` does not exist on 21.2 LTS.** The parser
    resolves it as a call to a *project method* (`[-10508] Project method
    not found`, the same failure shape as `DateTime(...)`), and
    check-syntax reports a bare `Syntax error`. Use the statement form
    `READ PICTURE FILE(path; $pic)` — validated and working. An unassigned
    `Picture` variable reads as a picture (not Null), so a "did it load?"
    probe must check the command's error, not `Value type`.
13. **List box geometry: the vertical scroll bar reserve.** With the
    banner dictating the form width, the content below it must end at
    banner width − 20 (the left margin), or the right side shows a double
    margin. Column widths must additionally respect the ≈ 15 px vertical
    scroll bar: `Parts`/`StockMoves` had column sums of 710 px in a
    720 px list box — a permanent horizontal scroll bar. Widening the
    list box to 740 px fixed both the symmetry and the scroll.
14. **`rowHeight` is a string with a unit** (`"64px"`); a bare JSON number
    fails the schema. The photo list box got `rowHeight: "64px"`,
    `verticalAlign: "middle"` (the default aligns text to the row bottom,
    which looks broken in tall rows), and the photo column got an explicit
    `pictureFormat: "proportionalCenter"` — the same scale-to-fit the
    detail form's photo input already used.
15. **Sample photos**: fmptools does not export container data, so the
    port seeded empty pictures. Generated placeholder PNGs now live in
    `Resources/samplePhotos/<fmId>.png` and `LoadSamplePhotos` backfills
    any part whose photo is empty on every start (fresh seeds and existing
    databases alike). Empty-picture detection: a never-set picture field
    reads as `Null` through ORDA — check with
    `Value type(New object("v"; $e.photo).v)#Is null`.

## Source-file limitations (accepted)

- Layouts, scripts and value lists are compressed inside the .fmp12 and not
  recoverable without FileMaker Pro. The UI was rebuilt from the two official
  product screenshots (OCR'd) plus field/calculation names from the dump.
- Container data (画像 / 写真 / ロゴ) is not exported by fmptools; the
  picture fields existed and displayed empty until the second follow-up
  round added generated placeholder photos (`Resources/samplePhotos/`,
  backfilled by `LoadSamplePhotos`).
- The 分類 (category) value list lives in the .fmp12; the port feeds the
  dropdown from the distinct values present in the data instead.

## Data archaeology

The orphan FKs tell the sample's history: deleted product A1A4A5A7… appears
as a *living record* in the sibling sample 機械点検システム (app0141) — the
two samples share a template, and 部品管理's distributed copy had already
deleted the test products/parts while keeping their join and ledger rows.
Ports should expect this and keep the rows (blank related field, verbatim
token preserved), exactly like FileMaker does.
