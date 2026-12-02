// list box: double click opens the product

If (FORM Event.code=On Double Clicked)
	If (Form.selectedProduct#Null)
		OpenWindow("ProductDetail"; String(Form.selectedProduct.name); New object("product"; Form.selectedProduct); True)
		Products_applyFilter()
	End if 
End if 
