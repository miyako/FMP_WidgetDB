// Applies the current filter to the Suppliers list form.
// Must run inside the Suppliers form (uses Form.suppliers / Form.countText).
// Filter kinds: Null (all), "part" (suppliers joined to the given part entity).

var $filter : Object

$filter:=Form.filter

If ($filter=Null)
	Form.suppliers:=ds.Suppliers.all().orderBy("sortOrder asc")
Else 
	Case of 
		: ($filter.kind="part")
			Form.suppliers:=ds.Suppliers.query("supplierLinks.partID = :1"; $filter.part.getKey()).orderBy("sortOrder asc")
		Else 
			Form.suppliers:=ds.Suppliers.all().orderBy("sortOrder asc")
	End case 
End if 

Form.countText:=String(Form.suppliers.length)+" 社"
