// Suppliers entity class — computed attribute ported from the FileMaker
// 住所_連結 calculation (住所 + 番地以降, no separator, per the original dump)

Class extends Entity

Function get addressFull() : Text
	var $full : Text
	If (Not(This.address=Null))
		$full:=This.address
	End if 
	If (Not(This.addressMore=Null))
		$full:=$full+This.addressMore
	End if 
	return $full
