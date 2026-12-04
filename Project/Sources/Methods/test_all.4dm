#DECLARE($params : Object) -> $out : Text
// headless test suite: seed + assertions; prints PASS/FAIL lines, ends with QUIT 4D
ON ERR CALL("dump_on_err"; ek local)

var $pass; $fail : Integer
var $log : Text

SeedData(True)

// --- counts
var $c : Object
$c:=New object()
$c.products:=ds.Products.all().length
$c.parts:=ds.Parts.all().length
$c.moves:=ds.StockMoves.all().length
$c.moveTypes:=ds.MoveTypes.all().length
$c.suppliers:=ds.Suppliers.all().length
$c.productParts:=ds.ProductParts.all().length
$c.partSuppliers:=ds.PartSuppliers.all().length
$c.settings:=ds.AppSettings.all().length
If (($c.products=2) & ($c.parts=5) & ($c.moves=6) & ($c.moveTypes=2) & ($c.suppliers=2) & ($c.productParts=9) & ($c.partSuppliers=10) & ($c.settings=1))
	$pass+=1
	$log:="PASS counts "+JSON Stringify($c)
Else
	$fail+=1
	$log:="FAIL counts "+JSON Stringify($c)
End if
LOG EVENT(Into system standard outputs; $log)

// --- provenance: original FileMaker UUIDs kept verbatim
var $p : cs.PartsEntity
$p:=ds.Parts.query("name = :1"; "ネジ").first()
If ($p#Null)
	If ($p.fmId="73F08275-0654-4BB9-9566-F5E7AB68B069")
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS fmId verbatim")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL fmId="+$p.fmId)
	End if
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL part ネジ not found")
End if

// --- sample photos (container data is not in the fmp12 dump; generated
// placeholders keyed by fmId are backfilled by LoadSamplePhotos)
var $pe : Object
var $withPhoto : Integer
For each ($pe; ds.Parts.all())
	If (Value type(New object("v"; $pe.photo).v)#Is null)
		$withPhoto+=1
	End if
End for each
If ($withPhoto=5)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS sample photos "+String($withPhoto)+"/5")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL sample photos "+String($withPhoto)+"/5")
End if

// --- relation traversal 1toN + computed attributes (FileMaker calculations)
If ($p#Null)
	If ($p.stockMoves.length>0)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS 1toN stockMoves="+String($p.stockMoves.length))
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL 1toN stockMoves="+String($p.stockMoves.length))
	End if
	// 現在数量 = Σ個数残高 = 1000-100 = 900 (matches the original FileMaker card)
	If ($p.stockQty=900)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS stockQty=900")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL stockQty="+String($p.stockQty))
	End if
	// 最終追加日 2023/09/05（火）/ 最終使用日 2023/09/11（月）per the original card
	var $d : Variant
	$d:=$p.lastAddedDate
	If ($d=!00-00-00!)
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL lastAddedDate empty")
	Else
		If (String($d; "yyyy-MM-dd")="2023-09-05")
			$pass+=1
			LOG EVENT(Into system standard outputs; "PASS lastAddedDate")
		Else
			$fail+=1
			LOG EVENT(Into system standard outputs; "FAIL lastAddedDate="+String($d))
		End if
	End if
	$d:=$p.lastUsedDate
	If ($d=!00-00-00!)
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL lastUsedDate empty")
	Else
		If (String($d; "yyyy-MM-dd")="2023-09-11")
			$pass+=1
			LOG EVENT(Into system standard outputs; "PASS lastUsedDate")
		Else
			$fail+=1
			LOG EVENT(Into system standard outputs; "FAIL lastUsedDate="+String($d))
		End if
	End if
End if

// --- weekday suffix composition (matches the original "2023/09/05（火）")
var $names : Collection
$names:=New collection("日"; "月"; "火"; "水"; "木"; "金"; "土")
If (String(!2023-09-05!; "yyyy/MM/dd")+"（"+$names[Day number(!2023-09-05!)-1]+"）"="2023/09/05（火）")
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS weekday format")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL weekday format="+String(!2023-09-05!; "yyyy/MM/dd")+"（"+$names[Day number(!2023-09-05!)-1]+"）")
End if

// --- relation traversal Nto1 + MoveTypes labels
var $mv : cs.StockMovesEntity
$mv:=ds.StockMoves.query("part.name = :1"; "ネジ").first()
If ($mv#Null)
	If ($mv.part.name="ネジ")
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS Nto1 part.name")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL Nto1 part.name="+String($mv.part.name))
	End if
	If ($mv.type.label#"")
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS Nto1 type.label="+$mv.type.label)
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL Nto1 type.label empty")
	End if
	// fromCollection date parsing: 実行日 must be a real date
	If (Value type($mv.moveDate)=Is date)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS moveDate is date")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL moveDate type="+String(Value type($mv.moveDate)))
	End if
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL move for ネジ not found")
End if

// --- orphan foreign keys: relation stays Null, verbatim token preserved
var $orph : cs.StockMovesEntity
$orph:=ds.StockMoves.query("partID = 0").first()
If ($orph#Null)
	If ($orph.part=Null)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS orphan move relation Null")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL orphan move relation not Null")
	End if
	If ($orph.partFmRef="6F35E66E-FC9C-450C-8A9B-477839604A05")
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS orphan partFmRef verbatim")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL orphan partFmRef="+$orph.partFmRef)
	End if
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL orphan move not found")
End if

// --- Products: 部品合計 (partCount) = 3 / 2 per the original screenshots
var $prod : cs.ProductsEntity
$prod:=ds.Products.query("name = :1"; "ホースバンド").first()
If ($prod#Null)
	If ($prod.partCount=3)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS partCount ホースバンド=3")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL partCount ホースバンド="+String($prod.partCount))
	End if
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL product ホースバンド not found")
End if
$prod:=ds.Products.query("name = :1"; "ベアリング").first()
If ($prod#Null)
	If ($prod.partCount=2)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS partCount ベアリング=2")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL partCount ベアリング="+String($prod.partCount))
	End if
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL product ベアリング not found")
End if

// --- Suppliers: 住所_連結 computed attribute
var $sup : cs.SuppliersEntity
$sup:=ds.Suppliers.all().first()
If ($sup#Null)
	If ($sup.addressFull="静岡県富士市久沢55")
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS addressFull")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL addressFull="+$sup.addressFull)
	End if
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL supplier not found")
End if

// --- unitPrice stored as real (単価 1000 / 500)
If ($p#Null)
	If ($p.unitPrice=1000)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS unitPrice")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL unitPrice="+String($p.unitPrice))
	End if
End if

// --- filter helpers run inside form context are covered by the UI pass;
//     here verify the queries they are built on
If (ds.Parts.query("partLinks.product.name = :1"; "ホースバンド").length=3)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS query partLinks.product.name")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL query partLinks.product.name="+String(ds.Parts.query("partLinks.product.name = :1"; "ホースバンド").length))
End if

LOG EVENT(Into system standard outputs; "RESULT pass="+String($pass)+" fail="+String($fail))
If ($params#Null)
	If ($params.logFile#Null)
		TEXT TO DOCUMENT($params.logFile; $log)
	End if
End if
QUIT 4D
