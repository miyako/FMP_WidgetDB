// list box: double click opens the part

If (FORM Event.code=On Double Clicked)
	If (Form.selectedPart#Null)
		OpenWindow("PartDetail"; String(Form.selectedPart.name); New object("part"; Form.selectedPart); True)
		Parts_applyFilter()
	End if 
End if 
