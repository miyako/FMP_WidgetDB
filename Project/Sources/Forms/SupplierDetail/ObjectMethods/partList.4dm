// parts list box: double click opens the part

If (FORM Event.code=On Double Clicked)
	If (Form.selectedLink#Null) && (Form.selectedLink.part#Null)
		OpenWindow("PartDetail"; String(Form.selectedLink.part.name); New object("part"; Form.selectedLink.part); True)
		Form.links:=Form.supplier.supplierLinks.orderBy("sortOrder asc")
	End if 
End if 
