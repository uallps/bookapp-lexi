-- Busca un control de la ventana de la app por su papel y su nombre, y lo usa.
-- Así la prueba de Mac no depende de las posiciones: sirve aunque cambie el diseño.
--   osascript macos-ax.applescript <proceso> press <papel> <nombre>          pulsa un botón o un interruptor
--   osascript macos-ax.applescript <proceso> click <papel> <nombre>          clic en el centro del control
--   osascript macos-ax.applescript <proceso> type AXTextField <marcador> <texto>   escribe en el campo
--   osascript macos-ax.applescript <proceso> dump x x                         lista los controles (diagnóstico)
--   osascript macos-ax.applescript <proceso> nth <papel> <ancla> <n>          pulsa el control n.º n (desde 0) de ese papel
--        bajo el texto <ancla>; con n negativo cuenta desde el final de la pantalla (-1, el último)
-- SwiftUI no da el nombre de los botones del contenido a la accesibilidad: se buscan por su sitio,
-- debajo de un texto que sí se ve (el título de su sección).
-- El nombre se compara con el título, la descripción o el valor; en un campo, con su texto de ayuda.
-- Un nombre acabado en * vale para todo lo que empiece así (una fila: «1984*»).

property found : missing value
property listing : ""
property pool : {}
property anchorY : missing value

on sameName(candidate, target)
	if candidate is missing value then return false
	try
		set candidate to candidate as text
	on error
		return false
	end try
	if target ends with "*" then
		return candidate starts with (text 1 thru -2 of target)
	end if
	return candidate is target
end sameName

on attr(e, attrName)
	tell application "System Events"
		try
			return value of attribute attrName of e
		on error
			return missing value
		end try
	end tell
end attr

on txt(v)
	if v is missing value then return ""
	try
		return v as text
	on error
		return "?"
	end try
end txt

-- Recorre el árbol de controles en profundidad hasta encontrar el que coincide.
on search(e, roleName, target, depth)
	if depth > 40 then return
	set kids to {}
	tell application "System Events"
		try
			set kids to UI elements of e
		end try
	end tell
	repeat with k in kids
		if found is not missing value then return
		set r to my attr(k, "AXRole")
		if roleName is "dump" then
			set listing to listing & depth & " " & my txt(r) & " | " & my txt(my attr(k, "AXTitle")) & " | " & my txt(my attr(k, "AXDescription")) & " | " & my txt(my attr(k, "AXValue")) & " | " & my txt(my attr(k, "AXPlaceholderValue")) & " | " & my txt(my attr(k, "AXIdentifier")) & " | " & my txt(my attr(k, "AXHelp")) & linefeed
			if r is "AXButton" then
				tell application "System Events"
					try
						repeat with a in attributes of k
							try
								set listing to listing & "      " & (name of a) & " = " & my txt(value of a) & linefeed
							end try
						end repeat
					end try
				end tell
			end if
		else if r is roleName then
			if roleName is "AXTextField" then
				if my sameName(my attr(k, "AXPlaceholderValue"), target) then set found to k
			else
				if my sameName(my attr(k, "AXTitle"), target) or my sameName(my attr(k, "AXDescription"), target) or my sameName(my attr(k, "AXValue"), target) then set found to k
			end if
		end if
		if found is missing value then my search(k, roleName, target, depth + 1)
	end repeat
end search


-- Reúne, en orden, los controles de un papel que están en el contenido (dentro de un ScrollView:
-- no los de la barra de la ventana) y la altura del texto ancla.
on collect(e, roleName, anchorText, depth, inScroll)
	if depth > 40 then return
	set kids to {}
	tell application "System Events"
		try
			set kids to UI elements of e
		end try
	end tell
	repeat with k in kids
		set r to my attr(k, "AXRole")
		if r is roleName and inScroll then
			set end of pool to (contents of k)
		else if r is "AXStaticText" and anchorY is missing value then
			if my sameName(my attr(k, "AXValue"), anchorText) then set anchorY to item 2 of (my attr(k, "AXPosition"))
		end if
		if r is not "AXScrollBar" and r is not "AXToolbar" then my collect(k, roleName, anchorText, depth + 1, inScroll or r is "AXScrollArea")
	end repeat
end collect

on nthBelow(win, roleName, anchorText, n)
	set pool to {}
	set anchorY to missing value
	my collect(win, roleName, anchorText, 0, false)
	set picked to {}
	if n < 0 then
		set picked to pool
	else
		if anchorY is missing value then error "No está el texto «" & anchorText & "»" number 1
		repeat with e in pool
			if item 2 of (my attr(e, "AXPosition")) > anchorY then set end of picked to (contents of e)
		end repeat
	end if
	set c to count of picked
	if n < 0 then
		set i to c + n + 1
	else
		set i to n + 1
	end if
	if i < 1 or i > c then error "Hay " & c & " " & roleName & " bajo «" & anchorText & "»; falta el " & n number 1
	return item i of picked
end nthBelow

on run argv
	set procName to item 1 of argv
	set act to item 2 of argv
	set roleName to item 3 of argv
	set target to item 4 of argv
	set extra to ""
	if (count of argv) > 4 then set extra to item 5 of argv
	set found to missing value
	set listing to ""
	tell application "System Events" to tell process procName
		set frontmost to true
		set win to window 1
	end tell
	if act is "dump" then
		my search(win, "dump", "", 0)
		return listing
	end if
	if act is "nth" then
		set found to my nthBelow(win, roleName, target, extra as integer)
		set act to "press"
	else
		my search(win, roleName, target, 0)
	end if
	if found is missing value then error "No está " & roleName & " «" & target & "»" number 1
	set e to found
	tell application "System Events"
		try
			perform action "AXScrollToVisible" of e
		end try
		delay 0.5
		if act is "press" then
			perform action "AXPress" of e
		else
			set p to position of e
			set s to size of e
			click at {(item 1 of p) + (item 1 of s) div 2, (item 2 of p) + (item 2 of s) div 2}
			if act is "type" then
				delay 0.5
				try
					set focused of e to true
				end try
				delay 0.5
				keystroke extra
			end if
		end if
	end tell
	delay 1.5
	return "ok"
end run
