#!/usr/bin/osascript

-- Configuration
-- IMPORTANT: Update these paths for your system
property scriptPath : "/path/to/todo_printer/bin/todo_printer" -- Or use "todo_printer" if installed as gem
property printerPath : "" -- Leave empty for automatic detection, or e.g. "/dev/cu.usbserial-12345"
property useRubyPath : "/usr/bin/ruby" -- Or your Ruby path, e.g. "/Users/yourname/.rbenv/shims/ruby"

on run
	-- Check clipboard
	set clipboardContent to ""
	try
		set clipboardContent to the clipboard as text
	on error
		set clipboardContent to ""
	end try
	
	-- Get todo text
	set todoText to ""
	
	if clipboardContent is not "" then
		-- Dialog with clipboard as suggestion
		set dialogResult to display dialog "Print todo item:" default answer clipboardContent buttons {"Cancel", "Print"} default button "Print" with title "Todo Printer"
		
		if button returned of dialogResult is "Print" then
			set todoText to text returned of dialogResult
		else
			return -- Cancelled
		end if
	else
		-- No text in clipboard, ask directly
		set dialogResult to display dialog "Enter todo text:" default answer "" buttons {"Cancel", "Print"} default button "Print" with title "Todo Printer"
		
		if button returned of dialogResult is "Print" then
			set todoText to text returned of dialogResult
		else
			return -- Cancelled
		end if
	end if
	
	-- Catch empty text
	if todoText is "" then
		display notification "No text entered" with title "Todo Printer"
		return
	end if
	
	-- Build shell command
	set shellCmd to useRubyPath & " " & quoted form of scriptPath
	if printerPath is not "" then
		set shellCmd to shellCmd & " -p " & quoted form of printerPath
	end if
	set shellCmd to shellCmd & " -t " & quoted form of todoText
	
	-- Execute command
	try
		do shell script shellCmd
		display notification "Todo printed: " & todoText with title "Todo Printer"
	on error errMsg
		display alert "Print error" message errMsg as critical
	end try
end run
