// 削除 — delete this stock move
// safe action on the OK/default button, destructive action on the cancel
// button (button position is platform dependent; the text carries the meaning)

CONFIRM("この入出庫履歴を削除しますか？"; "キャンセル"; "削除")
If (OK=0)
	Form.move.drop()
	CANCEL
End if 
