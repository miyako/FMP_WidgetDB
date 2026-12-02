// 製品詳細 — form method

Case of 
	: (FORM Event.code=On Load)
		Form.links:=Form.product.partLinks.orderBy("sortOrder asc")
		Form.selectedLink:=Null
End case
