// returns the form data object for dialog_screenshot_with_data captures

#DECLARE($formName : Text) : Object

Case of 
	: ($formName="PartDetail")
		return New object("part"; ds.Parts.query("name = :1"; "ネジ").first())
	: ($formName="ProductDetail")
		return New object("product"; ds.Products.query("name = :1"; "ホースバンド").first())
	: ($formName="StockMoveDetail")
		return New object("move"; ds.StockMoves.query("part.name = :1"; "ネジ").orderBy("moveDate desc").first())
	: ($formName="SupplierDetail")
		return New object("supplier"; ds.Suppliers.all().first())
End case 
return {}
