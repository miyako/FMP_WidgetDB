// 保存 — save the product

var $status : Object

Form.product.modifiedAt:=Stamp_Now()
If (Form.product.createdAt="")
	Form.product.createdAt:=Form.product.modifiedAt
End if 
If (Form.product.fmId="")
	Form.product.fmId:=Replace string(Generate UUID; "-"; "")
End if 
$status:=Form.product.save()
If (Not($status.success))
	ALERT("保存に失敗しました: "+$status.errors[0].message)
	return 
End if 
Form.links:=Form.product.partLinks.orderBy("sortOrder asc")
