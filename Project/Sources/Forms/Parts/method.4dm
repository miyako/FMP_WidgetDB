// 部品一覧 — form method

Case of 
	: (FORM Event.code=On Load)
		Form.filter:=Form.filter  // optional filter passed by OpenWindow callers
		Parts_applyFilter()
End case
