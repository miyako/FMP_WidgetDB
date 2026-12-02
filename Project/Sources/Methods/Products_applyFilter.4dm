// Applies the current filter to the Products list form.
// Must run inside the Products form (uses Form.products / Form.countText).
// Filter kinds: Null (all), "part" (products whose 製品»»»部品 join resolves
// to the given part entity).

var $filter : Object

$filter:=Form.filter

If ($filter=Null)
	Form.products:=ds.Products.all().orderBy("sortOrder asc")
Else 
	Case of 
		: ($filter.kind="part")
			Form.products:=ds.Products.query("partLinks.partID = :1"; $filter.part.getKey()).orderBy("sortOrder asc")
		Else 
			Form.products:=ds.Products.all().orderBy("sortOrder asc")
	End case 
End if 

Form.countText:=String(Form.products.length)+" 点"
