// 削除 — delete the supplier (and its 部品»»»仕入先 join rows; parts stay)
// safe action on the OK/default button, destructive action on the cancel
// button (button position is platform dependent; the text carries the meaning)

CONFIRM("この仕入先と取扱部品の関連付けをすべて削除しますか？（部品そのものは削除されません）"; "キャンセル"; "削除")
If (OK=0)
	Form.supplier.supplierLinks.drop().save()
	Form.supplier.drop()
	CANCEL
End if 
