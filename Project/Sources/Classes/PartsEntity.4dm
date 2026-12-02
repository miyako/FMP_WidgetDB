// Parts entity class — computed attributes ported from FileMaker 部品 calculations
// (現在数量 / 最終追加日 / 最終使用日). FileMaker semantics verified against the
// original dump: 個数残高 is a per-row signed delta (追加個数 − 使用個数), not a
// running balance; 現在数量 is the sum of the deltas; 最終追加日/最終使用日 are the
// latest 実行日 per type. Getters typed Date return the empty date (!00-00-00!)
// when the part has no matching move — EntitySelection.max() returns Null for
// an empty selection, and a Date-typed function must not return Null.

Class extends Entity

Function get stockQty() : Integer
	var $sum : Variant
	$sum:=This.stockMoves.sum("balance")
	If ($sum=Null)
		return 0
	End if 
	return $sum

Function get lastAddedDate() : Date
	// 最終追加日: latest 実行日 among 追加 (typeID=2) rows
	var $last : Variant
	var $out : Date
	$last:=This.stockMoves.query("typeID = :1"; 2).max("moveDate")
	If ($last#Null)
		$out:=$last
	End if 
	return $out

Function get lastUsedDate() : Date
	// 最終使用日: latest 実行日 among 使用 (typeID=1) rows
	var $last : Variant
	var $out : Date
	$last:=This.stockMoves.query("typeID = :1"; 1).max("moveDate")
	If ($last#Null)
		$out:=$last
	End if 
	return $out

Function get isLowStock() : Boolean
	return (This.stockQty<=This.minStock)
