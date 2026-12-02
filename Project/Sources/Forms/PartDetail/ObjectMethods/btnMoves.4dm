// 入出庫履歴→ — open the stock move list filtered to this part

OpenWindow("StockMoves"; "入出庫履歴: "+String(Form.part.name); New object("filter"; New object("kind"; "part"; "part"; Form.part)); False)
