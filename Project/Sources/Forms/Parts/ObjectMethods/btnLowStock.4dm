// 在庫不足 — list parts whose computed stock is at or below the minimum

Form.searchText:=""
Form.filter:=New object("kind"; "lowStock")
Parts_applyFilter()
