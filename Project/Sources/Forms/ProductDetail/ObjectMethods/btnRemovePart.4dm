// 関連付けを削除 — remove the selected 製品»»»部品 join row (the part itself stays)

CONFIRM("選択した部品とこの製品の関連付けを削除しますか？（部品そのものは削除されません）"; "キャンセル"; "削除")
If (OK=0)
	If (Form.selectedLink#Null)
		Form.selectedLink.drop()
		Form.links:=Form.product.partLinks.orderBy("sortOrder asc")
		Form.selectedLink:=Null
	End if 
End if 
