// Fills empty part photos from Resources/samplePhotos/<fmId>.png.
// fmptools does not export container (picture) data from the original
// 部品管理.fmp12, so the sample photos are generated placeholder images
// keyed by the verbatim FileMaker fmId. Runs on every start: a freshly
// seeded database gets its photos during seeding, and an existing
// database is backfilled on the next launch.

#DECLARE($silent : Boolean)

var $folder : 4D.Folder
var $e : Object
var $f : 4D.File
var $v : Variant
var $pic : Picture
var $filled : Integer

$folder:=Folder("/RESOURCES/samplePhotos")
If (Not($folder.exists))
	return
End if

For each ($e; ds.Parts.all())
	$v:=$e.photo
	If (Value type($v)=Is null)
		$f:=$folder.file($e.fmId+".png")
		If ($f.exists)
			READ PICTURE FILE($f.platformPath; $pic)
			$e.photo:=$pic
			$e.save()
			$filled+=1
		End if
	End if
End for each

If (Not($silent)) && ($filled>0)
	ALERT(String($filled)+" 件のサンプル写真を登録しました。")
End if
