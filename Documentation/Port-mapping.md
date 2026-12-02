# Port mapping — 部品管理.fmp12 → FMP_WidgetDB (4D 21.2)

Source: `Source/部品管理.fmp12` (Claris sample app 0124, 株式会社データファーム).
Dumped with `fmp2json` / `fmp2sqlite` (4dfmp12 skill). Layouts, scripts and
value lists are not recoverable from the .fmp12 without FileMaker Pro; the UI
was reconstructed from the two official screenshots and the dump's field
names/calculations.

## Tables

| FileMaker | 4D | Notes |
|---|---|---|
| 製品 | Products | 2 records |
| 部品 | Parts | 5 records |
| 入出庫 | StockMoves | 6 records |
| 入出庫_種類 | MoveTypes | 2 records (1=使用個数, 2=追加個数) |
| 仕入先 | Suppliers | 2 records |
| 製品»»»部品 | ProductParts | 9 records (join table) |
| 部品»»»仕入先 | PartSuppliers | 10 records (join table) |
| 設定 | AppSettings | 1 record |
| ----, top | not ported | 0 records |

## Primary keys and foreign keys

The FileMaker primary key column 主キー (UUID text) is kept **verbatim** in
each table's `fmId` column (provenance). 4D longint `id` (autosequence) is
the actual primary key, because on 4D 21.2 a `<relation>` whose endpoint is a
text UUID field is silently dropped at catalog import — only longint
endpoints carry declared relations (see 4dcatalog skill, "Primary Keys").

Foreign keys (主キー_部品, 主キー_製品, 主キー_仕入先, ステータス_id) are
resolved to longint ids at import (`SeedData.4dm`, fmId→id maps). The
verbatim foreign-key tokens are additionally kept in `partFmRef` /
`productFmRef` / `supplierFmRef` columns.

**Orphan foreign keys (7 rows):** the dump contains rows pointing at records
that were deleted from the distributed sample:

- 製品»»»部品: 4 of 9 rows reference deleted products (A1A4A5A7…, D83A805D…)
- 部品»»»仕入先: 2 of 10 rows reference deleted parts (E34F22A2…, 6F35E66E…)
- 入出庫: 1 of 6 rows (Id 47) references deleted part 6F35E66E…

FileMaker keeps these rows; their related fields simply display blank. The
port keeps them too: the FK is set to 0, the ORDA relation stays Null, and
the verbatim token survives in the `*FmRef` column.

## Fields (selected mappings)

| FileMaker field | 4D field | Type / rule |
|---|---|---|
| 製品.製品名 / 型番 / 備考 | Products.name / model / notes | text |
| 製品.画像 / 画像名 | Products.image / imageName | picture / text |
| 製品.部品合計 | ProductsEntity.partCount | computed: `partLinks.length` |
| 部品.部品名 / 品目 / 型番 | Parts.name / item / model | text |
| 部品.最低在庫数 | Parts.minStock | longint |
| 部品.材質 / 図番 / メーカー名 / 仕様 | Parts.material / drawingNo / manufacturer / spec | text |
| 部品.単価 | Parts.unitPrice | real |
| 部品.分類 | Parts.category | text (value list not extractable; dropdown fed by distinct values) |
| 部品.写真 | Parts.photo | picture |
| 部品.現在数量 | PartsEntity.stockQty | computed: Σ balance |
| 部品.最終追加日 / 最終使用日 | PartsEntity.lastAddedDate / lastUsedDate | computed: max(実行日) per type |
| 入出庫.実行日 | StockMoves.moveDate | date ("2023/08/30" → 2023-08-30) |
| 入出庫.追加個数 / 使用個数 | StockMoves.qtyAdded / qtyUsed | longint |
| 入出庫.個数残高 | StockMoves.balance | longint (per-row delta, see below) |
| 入出庫.担当者 / 備考 | StockMoves.handler / notes | text |
| 入出庫.点検実行タイムスタンプ | StockMoves.executedAt | text |
| 入出庫.追加日 / 使用日 | StockMoves.addedDate / usedDate | date (empty in the dump) |
| 仕入先.仕入先名 / 郵便番号 / 住所 / 番地以降 / 建物 | Suppliers.name / zip / address / addressMore / building | text |
| 仕入先.電話番号 / ファックス番号 / 携帯電話 / メールアドレス / 担当者 / 備考 | Suppliers.phone / fax / mobile / email / contact / notes | text |
| 仕入先.住所_連結 | SuppliersEntity.addressFull | computed: address + addressMore |
| 設定.会社名 / 郵便番号 / 住所 / 番地以降 / 建物 / 電話番号 / ファックス番号 / ウェブサイト / メールアドレス / ロゴ | AppSettings.* | same shapes |

Framework columns not ported (present in every table of the template):
作成_ip / 作成_環境 / 作成_持続IP, 有効_* (soft-delete), check / check_global,
clipboard, タイトル_* (window-title helpers), ---- / ----- / ------
(dividers), 設定.保存用：* and カードウインドウ_マイナス値_* (window-position
scratch), 部品.主キー_製品 (empty), 入出庫.契約名欄 (title helper). All were
verified empty or non-business in the dump.

## Calculations (verified against the original screenshots)

- **個数残高** is a per-row signed delta (追加個数 − 使用個数), **not** a
  running balance: dump rows show 300, 500, −30, −50, 1000, −100.
- **現在数量** = Σ個数残高 per part → ネジ = 900 (matches the original card).
- **最終追加日 / 最終使用日** = latest 実行日 among 追加 / 使用 rows →
  ネジ = 2023/09/05（火） / 2023/09/11（月）.
- **部品合計** = number of resolving 製品»»»部品 rows → ホースバンド 3,
  ベアリング 2.

## Timestamps

作成情報タイムスタンプ / 修正情報タイムスタンプ are stored as text
("2023-08-23 17:23:46"), like the original (local FileMaker timestamps).
New records get `Stamp_Now()`-style local stamps.

## Not ported

- Container pictures: fmptools does not export container data; the 画像 /
  写真 / ロゴ fields exist but seed empty.
- 分類 value list: the list definition is inside the .fmp12 and not
  extractable; the dropdown is fed with the distinct values found in the data.
- FileMaker navigation (最初へ/前へ/次へ/最後へ record arrows): replaced by
  list forms + detail windows.
