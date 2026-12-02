// 保存 — save the supplier

var $status : Object

Form.supplier.modifiedAt:=Stamp_Now()
If (Form.supplier.createdAt="")
	Form.supplier.createdAt:=Form.supplier.modifiedAt
End if 
If (Form.supplier.fmId="")
	Form.supplier.fmId:=Replace string(Generate UUID; "-"; "")
End if 
$status:=Form.supplier.save()
If (Not($status.success))
	ALERT("保存に失敗しました: "+$status.errors[0].message)
	return 
End if 
Form.addressFullText:=Form.supplier.addressFull
Form.links:=Form.supplier.supplierLinks.orderBy("sortOrder asc")
