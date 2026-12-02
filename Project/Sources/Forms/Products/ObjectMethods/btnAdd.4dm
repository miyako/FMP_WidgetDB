// 製品を追加 — create a new product and open its detail form

var $product : cs.ProductsEntity

$product:=ds.Products.new()
$product.sortOrder:=ds.Products.all().length+1
OpenWindow("ProductDetail"; "製品を追加"; New object("product"; $product); True)
Products_applyFilter()
