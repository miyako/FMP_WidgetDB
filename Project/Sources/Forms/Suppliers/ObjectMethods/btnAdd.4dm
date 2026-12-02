// 仕入先を追加 — create a new supplier and open its detail form

var $supplier : cs.SuppliersEntity

$supplier:=ds.Suppliers.new()
$supplier.sortOrder:=ds.Suppliers.all().length+1
OpenWindow("SupplierDetail"; "仕入先を追加"; New object("supplier"; $supplier); True)
Suppliers_applyFilter()
