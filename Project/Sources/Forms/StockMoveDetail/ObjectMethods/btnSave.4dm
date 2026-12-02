// 保存 — resolve the dropdowns, recompute 個数残高 and save

var $status : Object

If (Form.partDrop.index>0)
	Form.move.partID:=Form.partEntities[Form.partDrop.index-1].getKey()
Else 
	Form.move.partID:=0
End if 
// 種類: the MoveTypes ids are 1/2 in ds order
Form.move.typeID:=ds.MoveTypes.all().orderBy("id asc")[Form.typeDrop.index].id
Form.move.balance:=Form.move.qtyAdded-Form.move.qtyUsed
Form.move.modifiedAt:=Stamp_Now()
If (Form.move.createdAt="")
	Form.move.createdAt:=Form.move.modifiedAt
End if 
If (Form.move.fmId="")
	Form.move.fmId:=Replace string(Generate UUID; "-"; "")
End if 
$status:=Form.move.save()
If (Not($status.success))
	ALERT("保存に失敗しました: "+$status.errors[0].message)
	return 
End if 
StockMoveDetail_refreshComputed()
