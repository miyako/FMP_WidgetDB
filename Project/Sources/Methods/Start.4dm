// FMP_WidgetDB — 部品管理 (4D port of Claris sample app 0124)
// Startup entry point. See the 4dstartup skill for the pattern.

#DECLARE($params : Object)

var $title : Text
var $window; $left; $top; $right; $bottom : Integer

If (Count parameters=0)
	// Seed before the hop: CALL WORKER to process 1 from process 1 is a
	// self-queue that never runs while the process is busy — and in tool4d
	// (or any context where process 1 does not idle back into its queue)
	// the queued task is lost, which would leave an empty database.
	// SeedData is silent and skips itself when the database already has data.
	SeedData(True)
	// always hop to the application process first
	CALL WORKER(1; Current method name; {})
	return 
End if 

// worker 1 from here on: already open? bring it to the front instead of opening a duplicate
$title:="部品管理"

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
var $i : Integer
For ($i; 1; Size of array($windows))
	$window:=$windows{$i}
	If (Window process($window)=Current process) && (Get window title($window)=$title)
		GET WINDOW RECT($left; $top; $right; $bottom; $window)
		SET WINDOW RECT($left; $top; $right; $bottom; $window)
		return 
	End if 
End for 

// first launch: seed the sample data from the original FileMaker dump
SeedData(True)

SET MENU BAR(1)
$window:=Open form window("Menu"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("Menu"; $params; *)
