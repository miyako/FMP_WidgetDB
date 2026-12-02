// 保存 — save the settings (single row)

var $status : Object

Form.settings.modifiedAt:=Stamp_Now()
If (Form.settings.createdAt="")
	Form.settings.createdAt:=Form.settings.modifiedAt
End if 
If (Form.settings.fmId="")
	Form.settings.fmId:=Replace string(Generate UUID; "-"; "")
End if 
$status:=Form.settings.save()
If (Not($status.success))
	ALERT("保存に失敗しました: "+$status.errors[0].message)
End if 
