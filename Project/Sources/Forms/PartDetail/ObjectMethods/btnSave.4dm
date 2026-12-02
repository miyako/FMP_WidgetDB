// 保存 — save the part

var $status : Object

Form.part.modifiedAt:=Stamp_Now()
If (Form.part.createdAt="")
	Form.part.createdAt:=Form.part.modifiedAt
End if 
If (Form.part.fmId="")
	Form.part.fmId:=Replace string(Generate UUID; "-"; "")
End if 
$status:=Form.part.save()
If (Not($status.success))
	ALERT("保存に失敗しました: "+$status.errors[0].message)
	return 
End if 
PartDetail_refreshComputed()
