// 仕入先詳細 — form method

Case of 
	: (FORM Event.code=On Load)
		Form.links:=Form.supplier.supplierLinks.orderBy("sortOrder asc")
		Form.selectedLink:=Null
		Form.addressFullText:=Form.supplier.addressFull
End case
