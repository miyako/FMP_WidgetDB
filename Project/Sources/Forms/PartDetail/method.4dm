// 部品詳細 — form method

var $categories : Collection
var $c : Collection
var $i : Integer

Case of 
	: (FORM Event.code=On Load)
		// 分類 dropdown: distinct values from the data plus the current value
		$categories:=ds.Parts.all().distinct("category").orderBy("asc")
		If ($categories.indexOf(Form.part.category)<0) && (Form.part.category#"")
			$categories.unshift(Form.part.category)
		End if 
		$categories.unshift("")
		Form.categoryDrop:=New object("values"; $categories; "index"; 0)
		PartDetail_refreshComputed()
End case
