// 削除 — delete the part (and its stock moves and join rows)
// safe action on the OK/default button, destructive action on the cancel
// button (button position is platform dependent; the text carries the meaning)

var $link : cs.ProductPartsEntity
var $slink : cs.PartSuppliersEntity

CONFIRM("この部品と関連する入出庫履歴・製品・仕入先の関連をすべて削除しますか？"; "キャンセル"; "削除")
If (OK=0)
	// children first: FKs are reject / delete
	Form.part.stockMoves.drop().save()
	For each ($link; Form.part.partLinks)
		$link.drop()
	End for each 
	For each ($slink; Form.part.supplierLinks)
		$slink.drop()
	End for each 
	Form.part.drop()
	CANCEL
End if 
