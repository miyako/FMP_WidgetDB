// 入出庫を追加 — create a new stock move and open its detail form

var $move : cs.StockMovesEntity

$move:=ds.StockMoves.new()
$move.moveDate:=Current date
$move.typeID:=2  // 追加個数
OpenWindow("StockMoveDetail"; "入出庫を追加"; New object("move"; $move); True)
StockMoves_applyFilter()
