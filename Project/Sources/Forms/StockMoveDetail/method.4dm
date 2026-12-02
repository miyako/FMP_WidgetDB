// 入出庫詳細 — form method

var $parts : Object
var $types : Object
var $values : Collection
var $entities : Collection
var $i : Integer

Case of 
	: (FORM Event.code=On Load)
		// 部品 dropdown: "" placeholder + part names, parallel entity collection
		$values:=New collection("")
		$entities:=New collection()
		For each ($parts; ds.Parts.all().orderBy("name asc"))
			$values.push($parts.name)
			$entities.push($parts)
		End for each 
		Form.partDrop:=New object("values"; $values; "index"; 0)
		Form.partEntities:=$entities
		Form.partDrop.index:=$values.indexOf(Form.move.part.name)
		If (Form.partDrop.index<0)
			Form.partDrop.index:=0
		End if 
		
		// 種類 dropdown
		$values:=New collection()
		For each ($types; ds.MoveTypes.all().orderBy("id asc"))
			$values.push($types.label)
		End for each 
		Form.typeDrop:=New object("values"; $values; "index"; 0)
		For ($i; 0; $values.length-1)
			If (Form.move.type.label=$values[$i])
				Form.typeDrop.index:=$i
			End if 
		End for 
		
		StockMoveDetail_refreshComputed()
End case
