// Applies the current filter to the Parts list form.
// Must run inside the Parts form (uses Form.parts / Form.countText).
// Filter kinds: Null (all), "search" (text across name/item/model/manufacturer),
// "lowStock" (computed stockQty at or below minStock).

var $filter : Object
var $t : Text

$filter:=Form.filter

If ($filter=Null)
	Form.parts:=ds.Parts.all().orderBy("sortOrder asc")
Else 
	Case of 
		: ($filter.kind="search")
			$t:="@"+$filter.value+"@"
			Form.parts:=ds.Parts.query("name = :1 or item = :2 or model = :3 or manufacturer = :4 or drawingNo = :5"; $t; $t; $t; $t; $t)
		: ($filter.kind="lowStock")
			Form.parts:=ds.Parts.all().query("eval(This.stockQty <= This.minStock) = :1"; True).orderBy("sortOrder asc")
		Else 
			Form.parts:=ds.Parts.all().orderBy("sortOrder asc")
	End case 
End if 

Form.countText:=String(Form.parts.length)+" 点"
