// list box: double click opens the supplier

If (FORM Event.code=On Double Clicked)
	If (Form.selectedSupplier#Null)
		OpenWindow("SupplierDetail"; String(Form.selectedSupplier.name); New object("supplier"; Form.selectedSupplier); True)
		Suppliers_applyFilter()
	End if 
End if 
