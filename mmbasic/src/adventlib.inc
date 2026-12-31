' Adventure Game Library v2
' Copyright (c) 2025-2026 Thomas Hugo Williams

'!if !defined(NO_INCLUDE_GUARDS)
On Error Skip 1 : Dim sys.VERSION = -1
If sys.VERSION = -1 Then Error "'system.inc' not included"
sys.requires("advdata", "console", "inifile", "script", "state", "string", "words")
sys.provides("advent")
If sys.err$ <> "" Then Error sys.err$
'!endif

If Mm.Info$(Device X) = "MMB4L" And Mm.Info(Version) < 80000000 Then Option Resolution Pixel

Const INVENTORY = -1
Const HIDDEN_ROOM = -2
Const LIMBO = -3
Const MAX_TAKEABLE_WEIGHT = 99
Const WILDCARD_MATCH = 100

Dim advent.name$ = "unset-name"
Dim advent.title$ = "unset-title"
Dim advent.hires% = 0
Dim advent.has_gfx%
Dim DEBUG = 0
Dim words$(MAX_WORDS) Length MAX_WORD_LENGTH
Dim noun$, verb$
Dim advent.options$(map.new%(10)) Length 32

Function FAILED(i%) As Integer
  FAILED = i%
End Function

Function SUCCEEDED(i%) As Integer
  SUCCEEDED = Not i%
End Function

Sub advent.init(f$, no_gfx%, no_colour%, script$)
  advent.has_gfx% = Not no_gfx%
  map.init(advent.options$())

  If script$ <> "" Then
    If Not file.exists%(script$, "file") Then Error "Script file not found: " + f$
    con.batch% = 1
    con.more = 0
    con.open_in(script.FD_IN%, script$)
  EndIf

  init_console(no_colour%)

  advdata.init(f$)
  Local i%, key$, value$
  For i% = Bound(metadata$(), 0) To Bound(metadata$(), 1)
    key$ = Field$(metadata$(i%), 1, "|")
    value$ = Field$(metadata$(i%), 2, "|")
    Select Case key$
      Case "name"
        advent.name$ = value$
      Case "title"
        advent.title$ = value$
      Case Else
        Error "Unknown metadata: " + key$
    End Select
  Next

  advent.read_inifile()
  If FAILED(advent.set_font%(map.get$(advent.options$(), "font"))) Then
    Error "Failed to set font: " + map.get$(advent.options$(), "font")
  EndIf

  state.reset()
End Sub

' Initialises and clears console/terminal
Sub init_console(no_colour%)
  Local w%, h%
  If con.batch% Then
    w% = 80 : h% = 50 ' No screen to measure.
  Else
    w% = Mm.HRes \ Mm.Info(FontWidth)
    h% = Mm.VRes \ Mm.Info(FontHeight)
  EndIf
  con.init(w%, h%, no_colour%, 0)
  con.prompt_colour$ = "yellow"
  If Mm.Info(Device X) = "MMB4L" And Not con.batch% Then
    On Error Skip
    Console Resize con.WIDTH, con.HEIGHT
  EndIf
  con.clear()
  If InStr(Mm.Device$, "PicoMite") Then con.println("Loading, please wait...")
End Sub

Function advent.set_font%(font_name$)
  Local new_font$ = LCase$(font_name$)
  If new_font$ = "" Then new_font$ = "default"
  Select Case new_font$
    Case "default"
      con.set_font(Choice(advent.hires%, 1, 7))
    Case "large"
      con.set_font(2)
    Case "medium"
      con.set_font(1)
    Case "serif"
      con.set_font(10)
    Case "small"
      con.set_font(7)
    Case "tiny"
      con.set_font(8)
    Case Else
      advent.set_font% = 1
      Exit Function
  End Select

  If new_font$ <> map.get$(advent.options$(), "font") Then
    map.put(advent.options$(), "font", new_font$)
    advent.write_inifile()
  EndIf
End Function

' Count the number of data entries
Function count_data%(label$)
  Local s$
  Restore label$
  Do
    Read s$
    If s$ = "" Then Exit Do
    Inc count_data%
  Loop
End Function

Sub show_screen(fname$)
  If Not advent.has_gfx% Then Exit Sub

  con.clear()
  Const fh% = Mm.Info(FontHeight)
  Const dither% = Choice(InStr(Mm.Device$, "PicoMiteVGA"), 4, -1)
  Const scale% = 1 + (1 - advent.hires%)
  Load Jpg adv.game_root$ + "/images/" + fname$, 0, 0, dither%, 0, 0, scale%

  Local msg$(4) Length 32
  msg$(1) = "(c) 1987-2026 Tom & Jim Williams"
  msg$(2) = "   www.sockpuppetstudios.com    "
  msg$(3) = "          v" + sys.format_version$(VERSION) + "          "
  msg$(4) = "          PRESS A KEY           "
  Local col%(4) = (Rgb(White), Rgb(Cyan), Rgb(Green), Rgb(Yellow))

  Const y% = 227 * (1 + advent.hires%))
  Local i% = Bound(msg$(), 0), key$
  Do While key$ = "" And Not sys.break_flag%
    Colour col%(i%)
    Text Mm.HRes / 2, y%, msg$(i%), CM
    Inc i%
    If i% = Bound(msg$(), 1) + 1 Then i% = Bound(msg$(), 0)
    key$ = con.wait_for_key$(2000)
  Loop

  con.clear()
End Sub

Sub show_help(new_screen%)
  If new_screen% Then con.clear()
  print_message_or_fail(Choice(con.WIDTH <= 40, "HELP_TEXT_40", "HELP_TEXT"))
  If new_screen% Then
    con.println()
    con.show_more_prompt(1)
  EndIf
End Sub

Sub show_intro(new_screen%)
  If new_screen% Then con.clear()
  con.println("[[green:" + advent.title$ + "]]")
  con.println()
  print_message_or_fail(Choice(con.WIDTH <= 40, "INTRO_40", "INTRO"))
  If new_screen% Then
    con.println()
    con.show_more_prompt(1)
  EndIf
End Sub

' Describe the current location
Sub describe_loc()
  If DEBUG Then con.print("(" + Str$(r) + ") ")

  Const show_gfx% = advent.has_gfx% And (Mid$(visited$, r, 1) = "0")

  ' During non-batch file replay show a [MORE] prompt before clearing and displaying graphics.
  If show_gfx% And (con.fd_in <> 0) And Not con.batch% Then con.show_more_prompt()

  If show_gfx% Then con.clear()

  con.foreground("green")
  con.println(sanitize_name$(Field$(rooms$(r), 2, "|"), 1))
  con.foreground("reset")

  Const loc_tag$ = Field$(rooms$(r), 1, "|")

  If show_gfx% Then
    Const x% = 40 * (1 + advent.hires%)
    Const y% = con.image_placeholder%(160 * (1 + advent.hires%) + Mm.Info(FontHeight)) + Int(Mm.Info(FontHeight) / 2)
    Const dither% = Choice(InStr(Mm.Device$, "PicoMiteVGA"), 4, -1)
    Const scale% = 1 + (1 - advent.hires%)
    Load Jpg adv.game_root$ + "/images/" + loc_tag$ + ".jpg", x%, y%, dither%, 0, 0, scale%
    Mid$(visited$, r, 1) = "1"
  Else
    con.println()
  EndIf

  print_message_or_fail(loc_tag$)

  ' ' Iterate through objects to find those at the current location
  ' con.print("You can see: ")
  ' Local count%, i%, oloc%
  ' For i% = Bound(objects$(), 0) To Bound(objects$(), 1)
  '   oloc% = find_loc%(obj_loc%(i%), 1)
  '   If oloc% = r Then
  '     If count% > 0 Then con.print(", ")
  '     con.print(obj_name$(i%))
  '     If DEBUG Then con.print(" (" + Str$(i%) + ")")
  '     Inc count%
  '   EndIf
  ' Next
  ' If count% = 0 Then con.print("Nothing of interest")
  ' con.println()
  ' con.println()

  ' ' Iterate through exits for the current location
  ' con.print("Exits: ")
  ' Const num_exits% = Val(Field$(rooms$(r), 4, "|"))
  ' count% = 0
  ' Local exit_label$
  ' For i% = 1 To num_exits%
  '   If count% > 0 Then con.print(", ")
  '   exit_label$ = Field$(rooms$(r), 4 + i%, "|")
  '   con.print(Field$(rooms$(find_loc%(exit_label$)), 2, "|"))
  '   Inc count%
  ' Next
  ' If count% = 0 Then con.print("No way out")
  ' con.println()

  describe% = 0
End Sub

' Prompt the user for input
Function get_input$(prompt$)
  If prompt$ = "" Then
    get_input$ = con.in$("What would you like to do? ", 1)
  Else
    get_input$ = con.in$(prompt$, 1)
  EndIf
End Function

' Reads zero or more directive lines ("!requires ..." / "!provides ...")
' immediately following a keyword line that has already been read by the
' caller. At most one "!requires" and one "!provides" line are recognised,
' in either order; any other line is treated as the first line of the
' response body.
'
' On return the file is positioned immediately after the first message
' line (i.e. one Line Input has always been performed to find it), and
' lines_consumed% reports how many lines in total were read by this call
' (directives plus the one message line), so callers tracking a running
' line count can stay in sync.
'
' Directive lines ("!requires "/"!provides ") are never obfuscated (see
' advdata.decode_line$()'s doc comment), so the Left$(s$,10) prefix tests
' below work correctly against the raw line with no decode needed.
' first_line$, however, is returned to the caller and may hold an
' obfuscated response-body line, so it is decoded on both paths that set
' it (the non-directive branch below, and the final read after the
' directive loop) - this is the single point at which read_directives()
' hands a line's content on to callers such as print_body().
'
' @param[in]  fnbr%             File number, already positioned after the
'                               keyword line.
' @param[out]  requires$()      Tokens from "!requires", cleared first.
' @param[out]  provides$()      Tokens from "!provides", cleared first.
' @param[out]  first_line$      The first line of the message body.
' @param[out]  lines_consumed%  Number of lines read by this call.
Sub read_directives(fnbr%, requires$(), provides$(), first_line$, lines_consumed%)
  Local i%, result%, s$

  For i% = Bound(requires$(), 0) To Bound(requires$(), 1) : requires$(i%) = "" : Next
  For i% = Bound(provides$(), 0) To Bound(provides$(), 1) : provides$(i%) = "" : Next
  first_line$ = ""
  lines_consumed% = 0

  Local directives_seen%
  Do While directives_seen% < 2
    Line Input #fnbr%, s$
    Inc lines_consumed%
    If Left$(s$, 10) = "!requires " Then
      result% = split_words%(Mid$(s$, 11), requires$())
      Inc directives_seen%
    ElseIf Left$(s$, 10) = "!provides " Then
      result% = split_words%(Mid$(s$, 11), provides$())
      Inc directives_seen%
    Else
      first_line$ = advdata.decode_line$(s$)
      Exit Sub
    EndIf
  Loop

  Line Input #fnbr%, s$
  Inc lines_consumed%
  first_line$ = advdata.decode_line$(s$)
End Sub

' Perform common parsing into verb$ and noun$
Function parse_common(cmd$)

  ' Split command into array of words
  Select Case split_words%(cmd$, words$())
    Case 1
      con.print_fail("Too many words.")
      parse_common = 1
    Case 2
      con.print_fail("Word too long.")
      parse_common = 1
  End Select
  If parse_common Then Exit Function

  ' Remove "padding" words that don't add meaning
  Local remove$(3) = ("of", "the", "to")
  remove_words(words$(), remove$())

  ' Remove leading * from verb
  If Left$(words$(1), 1) = "*" Then words$(1) = Mid$(words$(1), 2)

  ' Handle verb synonyms
  verb$ = ""
  Select Case words$(1)
    Case "d", "down", "e", "east", "n", "north", "s", "south", "u", "up", "w", "west"
      con.print_fail("Try `GO location`.")
      parse_common = 1
      Exit Function
    Case "die", "end", "exit", "q", "restart", "reset", "start"
      verb$ = "quit"
    Case "check", "ex", "look", "search", "x"
      verb$ = "examine"
    Case "enter", "g", "walk"
      verb$ = "go"
    Case "grab", "get", "pick"
      verb$ = "take"
    Case "how"
      verb$ = "help"
    Case "characters", "intro", "introduction", "plot", "what", "who"
      verb$ = "recap"
    Case "i", "inv"
      verb$ = "inventory"
    Case "kill"
      con.print_fail("This is not that sort of game.")
      parse_common = 1
      Exit Function
    Case Chr$(34)
      verb$ = "say"
    Case "ask", "speak", "tell"
      verb$ = "talk"
    Case Else
      verb$ = words$(1)
  End Select

  noun$ = words$(2)
End Function

' Handles the SAY verb
'!dynamic_call verb_say
Function verb_say()
  verb_say = 1

  ' Extract target of the conversation.
  Local target_idx% = words.find_first%(words$(), ",") + 1
  Local obj_idx% = 0
  If target_idx% Then
    obj_idx% = resolve_say_target%(2, target_idx% - 2)
    If obj_idx% = -1 Then Exit Function
  EndIf

  ' If no target then direct conversation to first person in the current location.
  If obj_idx% = 0 Then
    obj_idx% = find_person_in_room%(r)
    Select Case obj_idx%
      Case > 0
        target_idx% = 1
      Case -2
        print_message_or_fail("MULTIPLE_SAY_TARGETS")
        Exit Function
      Case Else
        con.println("There is no-one here to speak to.")
        Exit Function
    End Select
  EndIf

  ' Identify the .msg file containing the target's dialogue.
  ' If it doesn't exist then use a fixed response from 'messages.dat'.
  Const target$ = obj_id$(obj_idx%)
  Const filename$ = LCase$(target$) + ".msg"
  If Not Mm.Info(Exists File adv.data_root$ + filename$) Then
    print_message_or_fail(UCase$(target$) + "_SAY_RESPONSE", 0, 1)
    Exit Function
  EndIf

  ' Extract topic of the conversation
  Local topic_words$(MAX_WORDS) Length MAX_WORD_LENGTH
  Local i%, j% = Bound(topic_words$(), 0)
  For i% = target_idx% To Bound(words$(), 1)
    If words$(i%) = "" Then Exit For
    topic_words$(j%) = words$(i%)
    Inc j%
  Next

  Const match_line% = find_response%(filename$, topic_words$())
  print_response(filename$, match_line%)
End Function

' Handles the TALK verb
'!dynamic_call verb_talk
Function verb_talk()
  verb_talk = 1
  print_message_or_fail("TALK_TEXT", 0, 0)
End Function

' Resolves the direct object of ("target name, topic words) printing
' failure message and returning 0 if it can't be found, isn't present,
' or isn't a person.
Function resolve_say_target%(first%, last%)
  ' The target must exist (person/object)
  resolve_say_target% = find_obj%(words$(), first%, last%)
  If Not resolve_say_target% Then Exit Function

  ' Unless "cheating" the target must be in the current location
  If Not state.cheat% And obj_loc%(resolve_say_target%) <> r Then
    Local msg$ = sanitize_name$(obj_name$(resolve_say_target%))
    If Not obj_is_person%(resolve_say_target%) Then msg$ = "The " + LCase$(msg$)
    Cat msg$, Choice(Right$(msg$, 1) = "s", " are", " is") + " not here."
    msg$ = UCase$(Left$(msg$, 1)) + Mid$(msg$, 2)
    con.println(msg$)
    resolve_say_target% = -1
    Exit Function
  EndIf

  ' The target must be a person
  If Not obj_is_person%(resolve_say_target%) Then
    Local msg$ = "The " + LCase$(sanitize_name$(obj_name$(resolve_say_target%)))
    Cat msg$, Choice(Right$(msg$, 1) = "s", " do", " does") + " not answer."
    con.println(msg$)
    resolve_say_target% = -1
    Exit Function
  EndIf
End Function

' Finds the "person" object in a location.
'
' @param  loc%  Index into rooms$() of the location to search.
' @return       Index into objects$() of the first matching person,
'               -1 if no-one is in the location,
'               -2 if multiple persons are in the location.
Function find_person_in_room%(loc%)
  find_person_in_room% = -1
  Local i%
  For i% = Bound(objects$(), 0) To Bound(objects$(), 1)
    If obj_is_person%(i%) And obj_loc%(i%) = loc% Then
      If find_person_in_room% <> - 1 Then
        find_person_in_room% = -2
        Exit For
      EndIf
      find_person_in_room% = i%
    EndIf
  Next
End Function

' Sanitizes name fields to remove anything after # and trim any whitespace.
Function sanitize_name$(name$, ucase_first%)
  Local p% = InStr(name$, "#")
  If p% > 1 Then
    sanitize_name$ = Left$(name$, p% - 1)
  Else
    sanitize_name$ = name$
  EndIf
  sanitize_name$ = str.trim$(sanitize_name$)
  If ucase_first% Then sanitize_name$ = UCase$(Left$(sanitize_name$, 1)) + Mid$(sanitize_name$, 2)
End Function

' Scans filename$ for the response whose pattern best matches
' topic_words$(), respecting !requires eligibility. Returns the best
' matching line number, or -1 if none.
'
' Keyword lines (and the "*" wildcard) are never obfuscated (see
' advdata.decode_line$()'s doc comment), so the "s$ = "*"" and blank/"#"
' checks below work correctly against the raw line with no decode
' needed. read_directives() already decodes the one line it hands back
' (first_line$) - here that value is only used to detect whether the
' body was empty and to prime the "skip past this entry" loop, so no
' further decode is required. The inner skip loop discards an
' ineligible entry's body unread and must NOT decode - that content is
' never used.
Function find_response%(filename$, topic_words$())
  Open adv.data_root$ + filename$ For Input As #1

  Local best_num_matches%, line_num%, num_matches%, s$
  Local requires$(MAX_WORDS) Length MAX_WORD_LENGTH
  Local provides$(MAX_WORDS) Length MAX_WORD_LENGTH
  Local first_line$, lines_consumed%, eligible%, result%

  find_response% = -1

  Const match_in$ = make_match_input$(topic_words$())

  Do
    Line Input #1, s$
    If Eof(#1) Then Exit Do

    ' Ignore blank lines outside of an entry (e.g. before the first entry,
    ' between leading comments and the first keyword)
    If s$ = "" Then
      Inc line_num%
      Continue Do
    EndIf

    ' Ignore comment lines between entries
    If Left$(s$, 1) = "#" Then
      Inc line_num%
      Continue Do
    EndIf

    If s$ = "*" Then
      If best_num_matches% = 0 Then
        best_num_matches% = WILDCARD_MATCH
        find_response% = line_num%
      EndIf
    Else
      read_directives(1, requires$(), provides$(), first_line$, lines_consumed%)
      Inc line_num%, lines_consumed%

      eligible% = state.has_flags%(requires$())
      If eligible% Then
        num_matches% = find_matches%(s$, match_in$)
        If num_matches% > best_num_matches% Then
          best_num_matches% = num_matches%
          find_response% = line_num% - lines_consumed%
        EndIf
      EndIf

      s$ = first_line$
    EndIf

    Do While s$ <> ""
      Line Input #1, s$
      Inc line_num%
    Loop
    Inc line_num%
  Loop
  Close #1
End Function

' Prints the winning response from find_response%(),
' or a generic fallback if line% = -1.
'
' The Line Input here only counts lines to locate line%; no content is
' consumed until print_message_lines() (via read_directives()) reads and
' decodes it, so no decode is needed in this function.
Sub print_response(filename$, line%)
  If line% = -1 Then
    con.println("[[speech:" + str.quote$("I don't know what you are talking about.") + "]]")
    Exit Sub
  EndIf

  Open adv.data_root$ + filename$ For Input As #1
  Local i%, s$
  Do
    Line Input #1, s$
    If i% = line% Then
      print_message_lines(1)
      con.println()
      Exit Do
    EndIf
    Inc i%
  Loop
  Close #1
End Sub

' Handles the DROP verb
'!dynamic_call verb_drop
Function verb_drop()
  verb_drop = 1
  Local msg$ = "This game does not require you to TAKE, DROP or otherwise "
  Cat msg$, "manipulate objects. Just explore your surroundings, search for "
  Cat msg$, "and EXAMINE the clues and talk to the suspects."
  con.print_fail(msg$)
End Function

' Finds the best matching exit location from the current room (r) for the
' given words, using the same word-matching approach as verb_go().
'
' @param words$()  Array of words to match against exit location names.
' @param suppress_blocked%  If nonzero, do not print a blocked-exit message.
' @return          Index into rooms$() of the best matching exit,
'                  -1 if none,
'                  -2 if exists but "blocked"
Function find_exit%(words$(), suppress_blocked%)
  Local exits$(8) Length 127

  Const match_in$ = make_match_input$(words$(), 2)
  Const num_exits% = get_exits%(r, exits$())

  Local i%, best_exit% = -1, best_num_matches%, pattern$, num_matches%, to_id$
  For i% = 1 To num_exits%
    to_id$ = Field$(exits$(i%), 1, "|")
    pattern$ = Field$(exits$(i%), 2, "|")
    num_matches% = find_matches%(pattern$, match_in$)
    If num_matches% > best_num_matches% Then
      best_num_matches% = num_matches%
      best_exit% = i%
    EndIf
  Next

  If best_exit% = -1 Then
    find_exit% = -1
    Exit Function
  EndIf

  Const blocked$ = Field$(exits$(best_exit%), 3, "|")
  If blocked$ <> "" Then
    If Not suppress_blocked% Then print_message_or_fail(blocked$)
    find_exit% = -2
    Exit Function
  EndIf

  find_exit% = find_loc%(Field$(exits$(best_exit%), 1, "|"))
End Function

' Finds the best matching object for the given words.
'
' Iterates all objects and scores each by counting how many of the words
' in the range [first%, last%] match words in the object name. The object
' with the highest score is returned, with ties broken in favour of objects
' in the current room (r).
'
' @param words$()  Array of words to match against object names.
' @param first%    Index of first word to consider (default 0 = start from 1).
' @param last%     Index of last word to consider (default 0 = use full range).
' @return          Index into objects$() of the best match, or 0 if not found.
Function find_obj%(words$(), first%, last%)
  Local i%, match_loc%, max_num_matches%, num_matches%, oloc%

  Const match_in$ = make_match_input$(words$(), first%, last%)

  For i% = Bound(objects$(), 0) To Bound(objects$(), 1)
    num_matches% = find_matches%(obj_pattern$(i%), match_in$)
    If Not num_matches% Then Continue For
    oloc% = obj_loc%(i%)
    If num_matches% > max_num_matches% Then
      ' Prefer best match
      find_obj% = i%
      match_loc% = oloc%
      max_num_matches% = num_matches%
    ElseIf num_matches% = max_num_matches% And match_loc% <> r And oloc% = r Then
      ' If matches are of same quality, prefer first match in current location
      find_obj% = i%
      match_loc% = oloc%
      max_num_matches% = num_matches%
    EndIf
  Next
End Function

' Handles the EXAMINE verb
'!dynamic_call verb_examine
Function verb_examine()
  verb_examine = 1

  ' EXAMINE on its own redescribes the current location
  If words$(2) = "" Then
    Mid$(visited$, r, 1) = "0"
    describe% = 1
    Exit Function
  EndIf

  Const obj% = find_obj%(words$())
  Const oloc% = Choice(obj%, obj_loc%(obj%), 0)
  If oloc% = r Then ' Object exists and is present
    If SUCCEEDED(print_message%(obj_id$(obj%))) Then Exit Function
  EndIf

  ' If we match an exit rather than an object then suggest the GO command.
  Const exit_loc% = find_exit%(words$(), 1)
  If exit_loc% <> -1 Then
    con.print_fail("Try `GO " + UCase$(words.join$(words$(), " ", "", 2)) + "`.")
    Exit Function
  EndIf

  ' Unknown object, so list the objects in this location.
  con.print("In this location you can examine: ")
  Local i%, visible%, obj_in_loc%(10), num_obj%, display_name$
  Local requires$(MAX_WORDS) Length MAX_WORD_LENGTH
  Local provides$(MAX_WORDS) Length MAX_WORD_LENGTH
  Local first_line$
  For i% = Bound(objects$(), 0) To Bound(objects$(), 1)
    visible% = 0
    If obj_loc%(i%) = r Then
      ' Check the object is not hidden (i.e. it has a matchable message)
      visible% = SUCCEEDED(find_message%(obj_id$(i%), requires$(), provides$(), first_line$))
      If visible% Then Close #1
      If Not visible% Then Continue For
      Inc num_obj%
      obj_in_loc%(num_obj%) = i%
    EndIf
  Next
  For i% = 1 To num_obj%
    If i% > 1 Then
      If i% = num_obj% Then con.print(" or ") Else con.print(", ")
    EndIf
    display_name$ = obj_name$(obj_in_loc%(i%))
    If LCase$(Left$(display_name$, 4)) = "the " Then display_name$ = Mid$(display_name$, 5)
    con.print("[[green:" + display_name$ + "]]")
  Next
  If num_obj% = 0 Then con.print("nothing")
  con.println(".")
End Function

' Builds a lower-case, pipe-delimited match string from words$(), applying
' replacements in place first. The result is wrapped in "|" characters;
' if the selected range contains no words, the result is just "|".
'
' @param  words$()  The words to normalize and join; modified in place.
' @param  first%    First index to include; 0 defaults to the array's lower bound.
' @param  last%     Last index to include; 0 defaults to the array's upper bound.
' @return           A lower-case, pipe-delimited match string.
Function make_match_input$(words$(), first%, last%)
  words.replace_multiple(words$(), adv.replacements$())
  Local s$ = words.join$(words$(), "|", "|", first%, last%)
  If s$ = "||" Then s$ = "|" ' May not be necessary
  make_match_input$ = LCase$(s$) ' LCase$() may not be necessary
End Function

' Matches user-input (in lower-case and delimited by | rather than space)
' against a pattern.
'
' Each word of pattern$ (or of one of its '|'-separated alternatives) may
' only be matched once; duplicate words in match_in$ are ignored/redundant.
'
' A word of pattern$ may carry a '+' or '-' prefix (not part of the word
' for matching purposes, stripped before comparison), evaluated
' independently within each alternative:
'   '+' - the word is MANDATORY: if it is not matched by any word then
'         that alternative's match count is 0, regardless of other matches
'         found within it. A matched '+' word still counts towards the total.
'   '-' - the word is FORBIDDEN: if it IS matched by any word then that
'         alternative's match count is 0, regardless of other matches found
'         within it.
'
' A word of pattern$ may instead be a '/'-separated OR-group, written as
' "(word1/word2/.../wordN)". This matches if ANY one of the inner words is
' present in match_in$; however many of them are present, the group still
' contributes at most 1 to that alternative's match count, same as a single
' plain word would. An OR-group may itself carry a '+' or '-' prefix, with
' the same MANDATORY/FORBIDDEN semantics as for a plain word - e.g.
' "+(a/b)" requires at least one of "a" or "b" to be present, and
' "-(a/b)" forbids both. OR-groups do not nest and may not themselves
' contain '|', since that would collide with the outer alternative
' separator.
'
' @param pattern$    A space-separated pattern to match, or several such
'                    patterns separated by '|', each treated as an
'                    alternative. Any word may be prefixed with '+'
'                    (mandatory) or '-' (forbidden), and may instead be an
'                    OR-group "(word1/word2/...)" (itself optionally
'                    prefixed with '+' or '-'). All the words in the
'                    pattern will be compared as if lower-case.
' @param match_in$   The words to match, in lower-case separated by pipes,
'                    e.g. |bird|cat|dog|
' @return            The highest number of words matched by any single
'                    alternative in pattern$, or 0 if every alternative
'                    either matched nothing, left a '+' word/group
'                    unmatched, or matched a '-' word/group.
Function find_matches%(pattern$, match_in$)
  Local h$, matched%, num_matches%, p%, padded$, pattern_idx%, prefix$, sp%, sub_pattern$

  Do
    ' Process next sub-pattern, separated by "|"
    Inc pattern_idx%
    sub_pattern$ = Field$(pattern$, pattern_idx%, "|")
    If sub_pattern$ = "" Then Exit Do
    num_matches% = 0

    ' Trailing space guarantees the final word is always terminated by a
    ' found InStr() match, so no separate "last word" case is needed.
    padded$ = LCase$(sub_pattern$ + " ")
    p% = 1
    Do
      sp% = InStr(p%, padded$, " ")
      If sp% = 0 Then Exit Do
      h$ = Mid$(padded$, p%, sp% - p%)
      p% = sp% + 1
      If h$ = "" Then Continue Do ' collapse any repeated spaces

      prefix$ = ""
      Select Case Left$(h$, 1)
        Case "+", "-"
          prefix$ = Left$(h$, 1)
          h$ = Mid$(h$, 2)
      End Select

      If Left$(h$, 1) = "(" And Right$(h$, 1) = ")" Then
        matched% = group_matches%(Mid$(h$, 2, Len(h$) - 2), match_in$)
      Else
        matched% = (InStr(match_in$, "|" + h$ + "|") <> 0)
      EndIf

      Select Case prefix$
        Case "+"
          If matched% Then
            Inc num_matches%
          Else
            num_matches% = 0
            Exit Do
          EndIf
        Case "-"
          If matched% Then num_matches% = 0 : Exit Do
        Case Else
          If matched% Then Inc num_matches%
      End Select
    Loop

    find_matches% = Max(find_matches%, num_matches%)
  Loop
End Function

' Checks whether any '/'-separated word in group$ is present in match_in$.
' Used by find_matches%() to evaluate an OR-group "(word1/word2/...)".
'
' @param  group$     The words inside an OR-group, separated by '/'
'                    (parens already stripped by the caller).
' @param  match_in$  The words to match, in lower-case separated by pipes.
' @return            1 if any word in group$ is present in match_in$,
'                    otherwise 0.
Function group_matches%(group$, match_in$)
  Local idx% = 1, w$
  Do
    w$ = Field$(group$, idx%, "/")
    If w$ = "" Then Exit Do
    If InStr(match_in$, "|" + w$ + "|") Then group_matches% = 1 : Exit Function
    Inc idx%
  Loop
End Function

' Handles the GO verb, setting `r` to the best matching exit location.
'
' Iterates the exits of the current room (r) and scores each by counting how
' many of the player's words (from index 2 onwards) match words in the exit's
' location name. The exit with the highest score is chosen.
'
' On success, `r` is set to the index of the destination room.
' On failure, `r` is set to r (no movement) and an error message is printed.
'
' Note: `r` is a global that must be acted on by the caller after this
' function returns. It is not updated by any other verb handler.
'
' @return  1 always (indicating the verb was handled).
'!dynamic_call verb_go
Function verb_go()
  verb_go = 1
  Const r_new% = find_exit%(words$())
  If r_new% > -1 Then
    r = r_new%
    Exit Function
  ElseIf r_new% = -2 Then ' Blocked
    Exit Function
  EndIf

  ' Unknown exit, so list the exits from this location.
  con.print("From this location you can go to: ")
  Local i%, exits$(8) Length 127, loc%, loc_name$
  Const num_exits% = get_exits%(r, exits$())
  For i% = 1 To num_exits%
    loc% = find_loc%(Field$(exits$(i%), 1, "|"))
    loc_name$ = Field$(rooms$(loc%), 2, "|")
    If i% > 1 Then
      If i% = num_exits% Then con.print(" or ") Else con.print(", ")
    EndIf
    con.print("[[green:" + loc_name$ + "]]")
    If i% = num_exits% Then con.println(".")
  Next
End Function

' Handles the INVENTORY verb
'!dynamic_call verb_inventory
Function verb_inventory()
  verb_inventory = verb_drop()
End Function

' Handles the TAKE verb
'!dynamic_call verb_take
Function verb_take()
  verb_take = verb_drop()

  ' ' Check object exists
  ' Const o% = find_obj%(words$(), 2)
  ' If Not o% Then
  '   Local msg$ = "I do not understand the word"
  '   If count_words%(words$()) > 2 Then Cat msg$, "s"
  '   Cat msg$, " " + Chr$(39) + words.join$(words$(), " ", "", 2) + Chr$(39) + "."
  '   con.print_fail(msg$)
  '   Exit Function
  ' EndIf

  ' ' Check object is present
  ' If obj_loc%(o%) <> r Then
  '   Local msg$ = obj_name$(o%)
  '   If Not obj_is_person%(o%) Then msg$ = "The " + LCase$(msg$)
  '   If Right$(msg$, 1) = "s" Then Cat msg$, " are not here." Else Cat msg$, " is not here."
  '   con.print_fail(msg$)
  '   Exit Function
  ' EndIf

  ' ' Check if the object is not a person
  ' If obj_is_person%(o%) Then
  '   con.print_fail("That would be inappropriate.")
  '   Exit Function
  ' EndIf

  ' ' Check if the object is too heavy
  ' If obj_weight%(o%) > MAX_TAKEABLE_WEIGHT Then
  '   Local msg$ = "The " + LCase$(obj_name$(o%))
  '   If Right$(msg$, 1) = "s" Then Cat msg$, " are too heavy." Else Cat msg$, " is too heavy."
  '   con.print_fail(msg$)
  '   Exit Function
  ' EndIf

  ' ' Check if the object is takeable
  ' If Not obj_is_takeable%(o%) Then
  '   con.print_fail("You cannot take the " + LCase$(obj_name$(o%)) + ".")
  '   Exit Function
  ' EndIf

  ' ' For the moment nothing can be taken
  ' con.print_fail("There is no need to carry the " + LCase$(obj_name$(o%)) + " around with you.")
End Function

' Handles the QUIT verb
'!dynamic_call verb_quit
Function verb_quit()
  verb_quit = 1
  con.foreground("yellow")
  con.println("Please choose [[green:(Q)]]uit, [[green:(R)]]estart or [[green:(C)]]ancel?")
  con.foreground("reset")
  Local key$ = LCase$(con.wait_for_key$())
  If sys.break_flag% Then key$ = "q"
  Select Case key$
    Case "q"
      con.println()
      con.println("Goodbye!")
      con.println()
      End
    Case "r"
      state.restart% = 1
    Case Else
      con.println()
      con.println("Cancelled.")
  End Select
End Function

' Finds the first entry in the message file matching tag$.
'
' If any% is 0 then only an entry whose !requires (if any) is currently
' satisfied counts as a match; entries matching tag$ but failing their
' !requires are skipped, and scanning continues for a later entry with
' the same tag. If any% is not 0 then the first entry matching tag$ is
' returned regardless of !requires.
'
' This is a pure lookup - it has no side effects, e.g. it does NOT apply
' any !provides tokens to the flags set, nor does it print anything.
' Callers that want those side effects (e.g. print_message%()) must
' apply them themselves based on the returned out-parameters.
'
' File lifecycle: on success (return 0) file #1 is left OPEN, positioned
' immediately after the matching entry's first body line, ready for a
' caller such as print_body() to continue reading the rest of the body
' from #1 - the caller owns closing it once done. On failure (return 1)
' the file has already been closed by this function.
'
' Tag/keyword lines are never obfuscated (see advdata.decode_line$()'s
' doc comment), so the "s$ = tag$" comparison below works correctly
' against the raw line - no decode needed. On a match, read_directives()
' decodes first_line$ as it is produced. The ineligible-entry skip loop
' below discards a body the caller will never see and must NOT decode
' that content.
'
' @param tag$         The tag to search for in the message file.
' @param requires$()  [out] Tokens from the matching entry's "!requires".
' @param provides$()  [out] Tokens from the matching entry's "!provides".
' @param first_line$  [out] The first line of the matching entry's body.
' @param any%          If not 0 then match the first entry with tag$
'                       regardless of !requires; otherwise only an entry
'                       whose !requires is satisfied counts as a match.
' @return              0 on success, 1 if no matching entry was found.
Function find_message%(tag$, requires$(), provides$(), first_line$, any%)
  Const fnbr% = 1
  Local s$, lines_consumed%

  Open adv.data_root$ + "messages.dat" For Input As #1
  Do While Not Eof(fnbr%)
    Line Input #fnbr%, s$
    If s$ = tag$ Then
      read_directives(fnbr%, requires$(), provides$(), first_line$, lines_consumed%)

      If any% Or state.has_flags%(requires$()) Then
        find_message% = 0 ' success
        Exit Function
      Else
        ' Ineligible - skip past the rest of this entry's body and keep scanning.
        Do While first_line$ <> ""
          Line Input #fnbr%, first_line$
        Loop
      EndIf
    EndIf
  Loop
  Close fnbr%

  find_message% = 1 ' failure
End Function

' Prints the first entry in the message file matching tag$ whose !requires
' (if any) is currently satisfied. Any !provides tokens on the winning
' entry are applied to the flags set.
'
' @param tag$     The tag to search for in the message file.
' @param no_eol%  If not 0 then don't print EOL at end of message.
' @param speech%  If not 0 then render the body as SAY speech.
' @return         0 on success, 1 if no eligible entry was found.
Function print_message%(tag$, no_eol%, speech%)
  Local requires$(MAX_WORDS) Length MAX_WORD_LENGTH
  Local provides$(MAX_WORDS) Length MAX_WORD_LENGTH
  Local first_line$

  print_message% = find_message%(tag$, requires$(), provides$(), first_line$, 0)

  If SUCCEEDED(print_message%) Then
    state.add_flags(provides$())
    print_body(first_line$, speech%)
    If Not no_eol% Then con.println()
    Close #1
  EndIf
End Function

' As print_message%(), but raises an error if no eligible entry is found.
' For use by callers that treat a missing/ineligible message as a data bug
' rather than a normal game-state outcome.
Sub print_message_or_fail(tag$, no_eol%, speech%)
  If print_message%(tag$, no_eol%, speech%) Then
    con.print_fail("ERROR: message " + UCase$(tag$) + " not found.")
  EndIf
End Sub

' Reads directives and prints the body for the entry positioned immediately
' after the keyword line, applying any "!provides" tokens unconditionally.
' Used by callers (e.g. print_say_response()) that have already picked an
' eligible entry and don't need print_message%()'s scanning/gating.
Sub print_message_lines(speech%)
  Local requires$(MAX_WORDS) Length MAX_WORD_LENGTH
  Local provides$(MAX_WORDS) Length MAX_WORD_LENGTH
  Local s$, lines_consumed%

  read_directives(1, requires$(), provides$(), s$, lines_consumed%)
  state.add_flags(provides$())
  print_body(s$, speech%)
End Sub

' Prints the response body lines for the current message entry.
'
' The file must be positioned immediately after any directive lines, with
' s$ holding the first line of the body (which may be "" for an empty
' body). On return the file is positioned at the blank line terminating
' the entry (or EOF).
'
' s$ is the primary consumer of obfuscated body text: the first line
' passed in has already been decoded by whichever read_directives()
' caller produced it (so it is not double-decoded here), but every
' subsequent line re-read via Line Input within this loop is decoded
' immediately, since each is printed/used directly.
' @param  speech%  If not 0 then the body is SAY speech, see speech_markup().
Sub print_body(s$, speech%)
  Local first% = 1, in_quote%
  Do
    If s$ = "" Then Exit Do
    If speech% Then speech_markup(s$, in_quote%)
    If first% Then first% = 0 Else s$ = " " + s$
    If Right$(s$, 1) = "@" Then
      con.println(Left$(s$, Len(s$) - 1))
      first% = 1
    Else
      con.print(s$)
    EndIf
    Line Input #1, s$
    s$ = advdata.decode_line$(s$)
  Loop
  If in_quote% Then con.print("]]")
End Sub

' Rewrites one line of SAY response text so that speech is highlighted,
' by wrapping each pair of double-quotes, and the text between them, in a
' [[speech:...]] span.
'
' Assumes s$ contains no [[colour: markers of its own (nesting of spans is not
' supported by con.parse_markup()).
'
' @param[in,out]  s$         the line to rewrite.
' @param[in,out]  in_quote%  1 if inside speech; carried between lines so
'                            that speech may span "@" paragraph breaks.
Sub speech_markup(s$, in_quote%)
  Local c$, i%, out$
  For i% = 1 To Len(s$)
    c$ = Mid$(s$, i%, 1)
    If c$ = Chr$(34) Then
      Cat out$, Choice(in_quote%, Chr$(34) + "]]", "[[speech:" + Chr$(34))
      in_quote% = Not in_quote%
    Else
      Cat out$, c$
    EndIf
  Next
  s$ = out$
End Sub

' Handles the DUMP verb
'!dynamic_call verb_dump
Function verb_dump()
  verb_dump = 1
  con.println("ROOM      = " + Str$(r))
  con.println("VISITED   = " + visited$)
  Local num_flags% = 0, p%, p_old% = 2
  If LLen(flags%()) > 1 Then
    con.print("FLAGS     = ")
    Do
      p% = LInStr(flags%(), "|", p_old%)
      If p% < 1 Then Exit Do
      If num_flags% > 0 Then con.print(Space$(Len("FLAGS     = ")))
      con.println(LGetStr$(flags%(), p_old%, p% - p_old%))
      p_old% = p% + 1
      Inc num_flags%
    Loop
  EndIf
  con.println("NUM FLAGS = " + Str$(num_flags%))
  con.print("COUNTERS  =")
  Local i%
  For i% = Bound(state.counters%(), 0) To Bound(state.counters%(), 1)
    con.print(" " + Str$(state.counters%(i%)))
  Next
  con.println()
End Function

' Handles the FONT verb
'!dynamic_call verb_font
Function verb_font()
  If count_words%(words$()) <> 2 Then words$(2) = ""
  verb_font = 1
  If SUCCEEDED(advent.set_font%(words$(2))) Then
    con.println("OK.")
  Else
    con.print_fail("Try `FONT DEFAULT`, `FONT TINY`, `FONT SMALL`, `FONT MEDIUM`, `FONT LARGE` or `FONT SERIF`.")
  EndIf
End Function

' Handles the HELP verb
'!dynamic_call verb_help
Function verb_help()
  verb_help = 1
  show_help()
End Function

' Handles the RECAP verb
'!dynamic_call verb_recap
Function verb_recap()
  verb_recap = 1
  show_intro()
End Function

' Handles the RECORD verb
'!dynamic_call verb_record
Function verb_record()
  verb_record = 1
  Select Case words$(2)
    Case "", "on", "start"
      script.record_on()
    Case "off", "stop"
      script.record_off()
    Case Else
      con.print_fail("Did you mean RECORD " + Choice(con.fd_out, "OFF", "ON") + "?")
  End Select
End Function

' Handles the REPLAY verb
'!dynamic_call verb_replay
Function verb_replay()
  verb_replay = 1
  Select Case words$(2)
    Case "", "on", "start"
      script.replay_on()
    Case "off", "stop"
      script.replay_off()
    Case Else
      con.print_fail("Did you mean REPLAY " + Choice(con.fd_in, "OFF", "ON") + "?")
  End Select
End Function

' Handles the RESTORE verb
'!dynamic_call verb_restore
Function verb_restore()
  verb_restore = 1
  Const ok% = state.restore%()
  If ok% = 1 Then describe% = 1
End Function

' Handles the SAVE verb
'!dynamic_call verb_save
Function verb_save()
  verb_save = 1
  Const dummy% = state.save%()
End Function

' Reads contents of advent.options$() map from .ini file.
Sub advent.read_inifile()
  map.clear(advent.options$())

  Const inifile$ = adv.game_root$ + advent.name$ + ".ini"
  If file.exists%(inifile$) Then
    Open inifile$ For Input As #1
    Local ok% = inifile.read%(1, advent.options$())
    Close #1
    If Not ok% Then Error "read_inifile: " + sys.err$
  EndIf

  Local s$ = map.get$(advent.options$(), "font")
  If s$ = sys.NO_DATA$ Then map.put(advent.options$(), "font", "default")

  s$ = map.get$(advent.options$(), "more")
  Select Case s$
    Case "0", "1" : ' the value is valid so do nothing.
    Case Else     : map.put(advent.options$(), "more", "1")
  End Select
End Sub

' Writes contents of advent.options$() map to .ini file.
Sub advent.write_inifile()
  map.put(advent.options$(), "more", Str$(con.more))

  Const inifile$ = adv.game_root$ + advent.name$ + ".ini"
  Open inifile$ For Output As #1
  Local ok% = inifile.write%(1, advent.options$())
  Close #1
  If Not ok% Then Error "write_inifile: " + sys.err$
End Sub
