// 部品を追加 — create a new part and join it to this product

var $part : cs.PartsEntity
var $link : cs.ProductPartsEntity

// a new product must be saved first: the join row needs its id as foreign key
If (Form.product.getKey()=Null)
	Form.product.createdAt:=Stamp_Now()
	Form.product.modifiedAt:=Form.product.createdAt
	Form.product.fmId:=Replace string(Generate UUID; "-"; "")
	If (Not(Form.product.save().success))
		ALERT("製品を保存できませんでした。先に製品を保存してください。")
		return 
	End if 
End if 

$part:=ds.Parts.new()
$part.sortOrder:=ds.Parts.all().length+1
OpenWindow("PartDetail"; "部品を追加"; New object("part"; $part); True)
If ($part.getKey()=Null)
	return  // the part was not saved (window closed without 保存)
End if 

$link:=ds.ProductParts.new()
$link.productID:=Form.product.getKey()
$link.partID:=$part.getKey()
$link.sortOrder:=Form.product.partLinks.length+1
$link.fmId:=Replace string(Generate UUID; "-"; "")
$link.save()
Form.links:=Form.product.partLinks.orderBy("sortOrder asc")
