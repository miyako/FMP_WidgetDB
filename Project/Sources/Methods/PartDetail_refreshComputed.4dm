// Refreshes the computed displays of the PartDetail form
// (現在数量 / 最終追加日 / 最終使用日). Must run inside the form.
// Weekday suffix (月火水木金土日) is composed explicitly to match the original
// FileMaker display "2023/09/05（火）" regardless of the ICU locale.

var $d : Variant
var $names : Collection

$names:=New collection("日"; "月"; "火"; "水"; "木"; "金"; "土")

Form.stockQtyText:=String(Form.part.stockQty)

$d:=Form.part.lastAddedDate
If ($d=!00-00-00!)
	Form.lastAddedText:=""
Else 
	Form.lastAddedText:=String($d; "yyyy/MM/dd")+"（"+$names[Day number($d)-1]+"）"
End if 

$d:=Form.part.lastUsedDate
If ($d=!00-00-00!)
	Form.lastUsedText:=""
Else 
	Form.lastUsedText:=String($d; "yyyy/MM/dd")+"（"+$names[Day number($d)-1]+"）"
End if 
