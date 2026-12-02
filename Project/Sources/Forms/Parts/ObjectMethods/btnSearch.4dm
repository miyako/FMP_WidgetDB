// 部品検索 — ask for the search term (FileMaker find mode equivalent) and filter

var $t : Text

$t:=Request("検索する語を入力してください。（部品名・品目・型番・メーカー名・図番）")
If (OK=1)
	Form.searchText:=$t
	Form.filter:=New object("kind"; "search"; "value"; $t)
	Parts_applyFilter()
End if 
