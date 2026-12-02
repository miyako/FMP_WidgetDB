// search input: live filter while typing

If (FORM Event.code=On Data Change)
	Form.filter:=New object("kind"; "search"; "value"; Form.searchText)
	Parts_applyFilter()
End if 
