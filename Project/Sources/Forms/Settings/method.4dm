// 設定 — form method

Case of 
	: (FORM Event.code=On Load)
		Form.settings:=ds.AppSettings.all().first()
		If (Form.settings=Null)
			Form.settings:=ds.AppSettings.new()
		End if 
End case
