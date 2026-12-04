# FMP_WidgetDB — 部品管理 (Parts Management)

A 4D 21.2 port of Claris sample app **0124 部品管理**
(https://content.claris.com/jpapps/0124), built with the
[miyako/skills](https://github.com/miyako/skills) skillset.

The original FileMaker application manages parts (部品), the products
(製品) that use them, stock in/out movements (入出庫) and suppliers
(仕入先), plus a company settings record (設定).

## Running

Open `Project/FMP_WidgetDB.4DProject` with 4D 21.2 (or run
`tool4d --create-data --startup-method=test_all`). On first start the
database is seeded from `Resources/sampleData.json`, which was generated
from the original `部品管理.fmp12` with `fmp2sqlite` — all records,
including rows whose related record was already deleted in the source.
Seeding runs whenever the database is empty, before the startup window
opens, so it also works under `tool4d` (where the `CALL WORKER` hop to the
application process never executes).

The UI follows the macOS color scheme (light and dark); buttons and
banner overlays carry explicit colors so they stay readable in both.
The original FileMaker container pictures are not recoverable from the
`.fmp12`, so `Resources/samplePhotos/` ships generated placeholder images
(one per part, keyed by the original FileMaker UUID) that are loaded into
empty `Parts.photo` fields on start.

## Structure

| Form | Purpose |
|---|---|
| Menu | hub (部品一覧 / 製品一覧 / 入出庫一覧 / 仕入先一覧 / 設定 / About) |
| Parts / PartDetail | part list (search, low-stock filter) and detail with computed 現在数量 / 最終追加日 / 最終使用日 |
| Products / ProductDetail | product list (部品合計) and detail with its 構成部品 |
| StockMoves / StockMoveDetail | stock ledger and entry form (種類 = 追加個数 / 使用個数) |
| Suppliers / SupplierDetail | supplier list and detail with 取扱部品 |
| Settings / About | company settings / about box |

ORDA entity classes `PartsEntity`, `ProductsEntity` and
`SuppliersEntity` carry the calculations that were unstored calculations
in FileMaker.

## Documentation

- `Documentation/Port-mapping.md` — table/field mapping FileMaker → 4D
- `FINDINGS.md` — chokepoints, failures and findings of the port
- `SKILLS-PR-PROPOSAL.md` — proposed edits to the miyako/skills skillset

## Credits

Original application by 株式会社データファーム, distributed by Claris
Japan as sample app 0124. This repository ports it to 4D for
demonstration purposes.
