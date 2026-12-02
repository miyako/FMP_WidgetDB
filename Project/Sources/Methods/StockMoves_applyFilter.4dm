// Applies the current filter to the StockMoves list form.
// Must run inside the StockMoves form (uses Form.moves / Form.countText).
// Filter kinds: Null (all), "part" (the moves of the given part entity).

var $filter : Object

$filter:=Form.filter

If ($filter=Null)
	Form.moves:=ds.StockMoves.all().orderBy("moveDate asc")
Else 
	Case of 
		: ($filter.kind="part")
			Form.moves:=ds.StockMoves.query("partID = :1"; $filter.part.getKey()).orderBy("moveDate asc")
		Else 
			Form.moves:=ds.StockMoves.all().orderBy("moveDate asc")
	End case 
End if 

Form.countText:=String(Form.moves.length)+" 件"
