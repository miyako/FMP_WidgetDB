// Seeds the database from Resources/sampleData.json, which was generated from
// the original 部品管理.fmp12 dump (fmp2sqlite; see Documentation/Port-mapping.md).
// The original FileMaker UUID primary keys are kept verbatim in each table's
// fmId column (provenance); 4D longint ids are assigned by autosequence and
// foreign keys are resolved here through fmId→id maps. Rows whose related
// record was already deleted in the source (orphan foreign keys, 7 rows in the
// dump) keep the verbatim token in a *FmRef column and get a 0 foreign key,
// which leaves the ORDA relation Null at runtime — the same blank related
// field FileMaker shows. Seeds only when the database is empty.

#DECLARE($silent : Boolean)

var $data : Object
var $file : 4D.File

// container data is not exported by fmptools; fill photos from the
// generated placeholders (also backfills databases seeded before this
// existed, so it runs before the empty-database guard below)
LoadSamplePhotos($silent)

If (ds.Parts.all().length>0)
	If (Not($silent))
		ALERT("サンプルデータは既に登録されています。")
	End if 
	return 
End if 

$file:=File("/RESOURCES/sampleData.json")
If (Not($file.exists))
	If (Not($silent))
		ALERT("sampleData.json が見つかりません。")
	End if
	return
End if

$data:=JSON Parse($file.getText())

// --- pass 1: parents (no foreign keys)
ds.MoveTypes.fromCollection($data.moveTypes)
ds.Products.fromCollection($data.products)
ds.Parts.fromCollection($data.parts)
ds.Suppliers.fromCollection($data.suppliers)
ds.AppSettings.fromCollection($data.appSettings)

// fmId → id lookup maps
var $productIds; $partIds; $supplierIds : Object
$productIds:=New object()
$partIds:=New object()
$supplierIds:=New object()

var $e : Object
For each ($e; ds.Products.all())
	$productIds[$e.fmId]:=$e.id
End for each 
For each ($e; ds.Parts.all())
	$partIds[$e.fmId]:=$e.id
End for each 
For each ($e; ds.Suppliers.all())
	$supplierIds[$e.fmId]:=$e.id
End for each 

// --- pass 2: children (foreign keys resolved from the fmId maps)
var $rows : Collection
var $row : Object

$rows:=New collection()
For each ($row; $data.stockMoves)
	$rows.push(New object("fmId"; $row.fmId; \
		"partID"; Num($partIds[$row.partFmId]); \
		"typeID"; $row.typeId; \
		"moveDate"; $row.moveDate; \
		"qtyAdded"; $row.qtyAdded; \
		"qtyUsed"; $row.qtyUsed; \
		"balance"; $row.balance; \
		"handler"; $row.handler; \
		"notes"; $row.notes; \
		"executedAt"; $row.executedAt; \
		"addedDate"; $row.addedDate; \
		"usedDate"; $row.usedDate; \
		"partFmRef"; $row.partFmId; \
		"createdAt"; $row.createdAt; \
		"modifiedAt"; $row.modifiedAt))
End for each 
ds.StockMoves.fromCollection($rows)

$rows:=New collection()
For each ($row; $data.productParts)
	$rows.push(New object("fmId"; $row.fmId; \
		"productID"; Num($productIds[$row.productFmId]); \
		"partID"; Num($partIds[$row.partFmId]); \
		"sortOrder"; $row.sortOrder; \
		"productFmRef"; $row.productFmId; \
		"partFmRef"; $row.partFmId; \
		"createdAt"; $row.createdAt; \
		"modifiedAt"; $row.modifiedAt))
End for each 
ds.ProductParts.fromCollection($rows)

$rows:=New collection()
For each ($row; $data.partSuppliers)
	$rows.push(New object("fmId"; $row.fmId; \
		"partID"; Num($partIds[$row.partFmId]); \
		"supplierID"; Num($supplierIds[$row.supplierFmId]); \
		"sortOrder"; $row.sortOrder; \
		"partFmRef"; $row.partFmId; \
		"supplierFmRef"; $row.supplierFmId; \
		"createdAt"; $row.createdAt; \
		"modifiedAt"; $row.modifiedAt))
End for each 
ds.PartSuppliers.fromCollection($rows)

If (Not($silent))
	ALERT("サンプルデータを登録しました。")
End if 
