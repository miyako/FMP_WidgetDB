// list box: double click opens the stock move

If (FORM Event.code=On Double Clicked)
	If (Form.selectedMove#Null)
		OpenWindow("StockMoveDetail"; String(Form.selectedMove.moveDate); New object("move"; Form.selectedMove); True)
		StockMoves_applyFilter()
	End if 
End if 
