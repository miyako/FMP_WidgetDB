// 部品を追加 — create a new part and open its detail form

var $part : cs.PartsEntity

$part:=ds.Parts.new()
$part.sortOrder:=ds.Parts.all().length+1
OpenWindow("PartDetail"; "部品を追加"; New object("part"; $part); True)
Parts_applyFilter()
