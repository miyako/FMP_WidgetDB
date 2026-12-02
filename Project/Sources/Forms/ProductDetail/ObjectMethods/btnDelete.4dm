// 削除 — delete the product (and its 製品»»»部品 join rows; parts stay)
// safe action on the OK/default button, destructive action on the cancel
// button (button position is platform dependent; the text carries the meaning)

var $link : cs.ProductPartsEntity

CONFIRM("この製品と構成部品の関連付けをすべて削除しますか？（部品そのものは削除されません）"; "キャンセル"; "削除")
If (OK=0)
	Form.product.partLinks.drop().save()
	Form.product.drop()
	CANCEL
End if 
