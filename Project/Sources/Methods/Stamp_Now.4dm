// Current local timestamp as sortable "YYYY-MM-DD HH:MM:SS" text.
// The original FileMaker app stored local timestamps (作成情報タイムスタンプ);
// Timestamp() returns UTC, so compose the local stamp instead.

#DECLARE() : Text

return String(Current date; "yyyy-MM-dd")+" "+String(Current time; HH MM SS)
