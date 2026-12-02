// Products entity class — computed attributes ported from FileMaker 製品 calculations

Class extends Entity

Function get partCount() : Integer
	// 部品合計: number of resolving 製品»»»部品 join rows
	return This.partLinks.length

Function get displayName() : Text
	return This.name
