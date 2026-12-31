' Copyright (c) 2025-2026 Thomas Hugo Williams

'!if !defined(NO_INCLUDE_GUARDS)
On Error Skip 1 : Dim sys.VERSION = -1
If sys.VERSION = -1 Then Error "'system.inc' not included"
sys.requires("console", "file", "words")
sys.provides("advdata")
If sys.err$ <> "" Then Error sys.err$
'!endif

Dim adv.game_root$
Dim adv.data_root$

advdata.set_root(Mm.Info(Path))

Sub advdata.set_root(d$)
  Local d_$ = d$, use_local_data%, use_shared_data%
  If Right$(d_$, 1) = "/" Or Right$(d_$, 1) = "\" Then d$ = Left$(d_$, Len(d_$) - 1)
  Do
    use_local_data% = file.exists%(d_$ + "/data", "dir")
    use_shared_data% = file.exists%(d_$ + "/images", "dir") And file.exists%(d_$ + "/../shared/data", "dir")
    If use_local_data% Or use_shared_data% Then Exit Do
    d_$ = file.get_parent$(d_$)
    If d_$ = "" Then Error "Failed to set game root: " + d$
  Loop
  adv.game_root$ = d_$ + "/"
  adv.data_root$ = d_$ + "/" + Choice(use_local_data%, "", "../shared/") + "data/"
End Sub

Sub advdata.init(f$)
  Local f_$ = Choice(f$ = "", adv.data_root$ + "advent.dat", f$)
  read_metadata(f_$)
  read_rooms(f_$)
  read_additional_exits(f_$)
  read_objects(f_$)
  read_replacements(f_$)
End Sub

Sub advdata.clear()
  Erase metadata$(), rooms$(), additional_exits$(), objects$(), adv.replacements$()
End Sub

' Read the metadata
Sub read_metadata(f$)
  Const num_entries% = count_advent_section%(f$, "!metadata")
  Dim metadata$(Max(num_entries%, 2)) Length 64
  If read_advent_section%(f$, "!metadata", metadata$()) <> num_entries% Then Error "Metadata data mismatch"
End Sub

' Read the room data
Sub read_rooms(f$)
  Const num_rooms% = count_advent_section%(f$, "!locations")
  Dim rooms$(Max(num_rooms%, 2)) Length 192
  If read_advent_section%(f$, "!locations", rooms$()) <> num_rooms% Then Error "Location data mismatch"

  Local error_count%, exit_tag$, loc_tag$, num_exits%, i%, j%
  For i% = Bound(rooms$(), 0) To num_rooms%
    loc_tag$ = Field$(rooms$(i%), 1, "|")

    ' Check location has >= 0 exits
    num_exits% = Val(Field$(rooms$(i%), 4, "|"))
    If num_exits% < 0 Then
      con.println("Location " + loc_tag$ + " has " + Str$(num_exits%) + " exits")
      Inc error_count%
    EndIf

    ' Check all exits are valid
    For j% = 1 To num_exits%
      exit_tag$ = Field$(rooms$(i%), 4 + j%, "|")
      If Not find_loc%(exit_tag$, 1) Then
        con.println("Location " + loc_tag$ + " has invalid exit: " + exit_tag$)
        Inc error_count%
      EndIf
    Next

    ' Check room has a message entry (for LOOK verb)
    If Not message_exists%(loc_tag$) Then
      con.println("Location " + loc_tag$ + " has no message file entry")
      Inc error_count%
    EndIf
  Next

  If error_count% Then
    con.println(Str$(error_count%) + " location data errors found!")
    End
  EndIf
End Sub

' Counts the data lines in a named section of an advent.dat-style file.
' Blank lines and lines starting with "#" are skipped; the count stops at
' EOF or the next line starting with "!".
'
' Section-header and "#" comment lines are never obfuscated (see
' advdata.decode_line$()'s doc comment), so the "!"/"#" prefix checks
' below work correctly against the raw line - no decode call needed here,
' since only the count (not the content) of each data line is kept.
'
' @param  f$        Path to the file.
' @param  section$  Section header to find, e.g. "!locations".
' @param  optional% If 0 (default) then Error if the section is not found.
'                   If 1 then return 0 if the section is not found.
' @return           Number of data lines found in the section.
Function count_advent_section%(f$, section$, optional%)
  Local s$, found%
  Const fnbr% = 1
  Open f$ For Input As #fnbr%

  Do While Not Eof(fnbr%)
    Line Input #fnbr%, s$
    If s$ = section$ Then found% = 1 : Exit Do
  Loop

  If Not found% Then
    Close #fnbr%
    If optional% Then Exit Function
    Error "Section not found: " + section$
    Exit Function
  EndIf

  Do While Not Eof(fnbr%)
    Line Input #fnbr%, s$
    If Left$(s$, 1) = "!" Then Exit Do
    If s$ <> "" And Left$(s$, 1) <> "#" Then Inc count_advent_section%
  Loop

  Close #fnbr%
End Function

' Reads all data lines belonging to !section from an advent.dat-style file
' into dout$(), starting at dout$(1). Blank lines and lines
' beginning "#" are skipped; reading stops at EOF or the next "!" line.
'
' Section-header lines and the "next section" check are matched against
' the raw (unobfuscated - see advdata.decode_line$()) line, so no decode
' is needed for those comparisons. Every actual data line that is kept is
' decoded immediately before being stored into dout$(), since that is the
' point at which its content becomes an output value.
'
' @param  f$        Path to the file.
' @param  section$  Section header to find, e.g. "!locations".
' @param  dout$()   Output array, populated from index 1, cleared first.
' @return           Number of data lines read into dout$().
Function read_advent_section%(f$, section$, dout$())
  Local i%, s$, found%
  Const fnbr% = 1
  Open f$ For Input As #fnbr%

  clear_words(dout$())

  Seek #fnbr%, 1
  Do While Not Eof(fnbr%)
    Line Input #fnbr%, s$
    If s$ = section$ Then found% = 1 : Exit Do
  Loop
  If Not found% Then Error "Section not found: " + section$

  Do While Not Eof(fnbr%)
    Line Input #fnbr%, s$
    If Left$(s$, 1) = "!" Then Exit Do
    If s$ = "" Or Left$(s$, 1) = "#" Then Continue Do
    Inc read_advent_section%
    If read_advent_section% > Bound(dout$(), 1) Then Error "Section has too many entries: " + section$
    dout$(read_advent_section%) = advdata.decode_line$(s$)
  Loop

  Close #fnbr%
End Function

' Read the additional-exits data.
'
' Each entry is "pattern|from_loc_id|to_loc_id" and defines an extra way to
' reach to_loc_id from from_loc_id, on top of that location's own listed
' exits. The section is optional - if absent, additional_exits$() ends up
' as an empty (zero-entry) array and find_exit%() simply has nothing
' extra to scan.
Sub read_additional_exits(f$)
  Const num% = count_advent_section%(f$, "!additional_exits", 1)
  Dim additional_exits$(Max(num%, 2)) Length 127
  If num% = 0 Then Exit Sub

  If read_advent_section%(f$, "!additional_exits", additional_exits$()) <> num% Then
    Error "Additional exit data mismatch"
  EndIf

  Local error_count%, from_id$, i%, to_id$
  For i% = Bound(additional_exits$(), 0) To num%
    from_id$ = Field$(additional_exits$(i%), 1, "|")
    to_id$   = Field$(additional_exits$(i%), 3, "|")
    If Not find_loc%(from_id$, 1) Then
      con.println("Additional exit has invalid from-location: " + from_id$)
      Inc error_count%
    EndIf
    If Not find_loc%(to_id$, 1) Then
      con.println("Additional exit has invalid to-location: " + to_id$)
      Inc error_count%
    EndIf
  Next

  If error_count% Then
    con.println(Str$(error_count%) + " additional exit data errors found!")
    End
  EndIf
End Sub

' Read the objects data
Sub read_objects(f$)
  Const num_objects% = count_advent_section%(f$, "!objects")
  Dim objects$(Max(num_objects%, 2)) Length 127
  If read_advent_section%(f$, "!objects", objects$()) <> num_objects% Then Error "Object data mismatch"

  Local error_count%, loc_tag$, obj_tag$, i%
  For i% = Bound(objects$(), 0) To num_objects%
    obj_tag$ = Field$(objects$(i%), 1, "|")
    loc_tag$ = Field$(objects$(i%), 4, "|")

    ' Check object is in a valid location
    If Not find_loc%(loc_tag$, 1) Then
      con.println("Object " + obj_tag$ + " has invalid location: " + loc_tag$)
      Inc error_count%
    EndIf

    ' Check object has a message entry (for EXAMINE verb)
    If Not message_exists%(obj_tag$) Then
      con.println("Object " + obj_tag$ + " has no message file entry")
      Inc error_count%
    EndIf
  Next

  If error_count% Then
    con.println(Str$(error_count%) + " object data errors found!")
    End
  EndIf
End Sub

Function find_loc%(tag$, no_error%)
  Local i%
  For i% = Bound(rooms$(), 0) To Bound(rooms$(), 1)
    If Field$(rooms$(i%), 1, "|") = tag$ Then
      find_loc% = i%
      Exit For
    EndIf
  Next
  If Not no_error% And Not find_loc% Then
    Error "Location not found: " + tag$
  EndIf
End Function

' Checks that a given message exists in the message file.
'
' Tag lines in messages.dat (e.g. "PLAIN_MSG") are never obfuscated (see
' advdata.decode_line$()'s doc comment) so the Field$(s$, 1, "|")
' comparison below works correctly against the raw line - no decode call
' needed.
Function message_exists%(tag$)
  Local s$
  Open adv.data_root$ + "messages.dat" For Input As #1
  Do While Not Eof(#1)
    Input #1, s$
    If Field$(s$, 1, "|") = tag$ Then
      message_exists% = 1
      Exit Do
    EndIf
  Loop
  Close #1
End Function

' Read the replacements data
Sub read_replacements(f$)
  Const num_replacements% = count_advent_section%(f$, "!replacements")
  Dim adv.replacements$(Max(num_replacements%, 2)) Length 127
  If read_advent_section%(f$, "!replacements", adv.replacements$()) <> num_replacements% Then Error "Replacements data mismatch"

  ' Process to add a pipe to the front and end of each replacements list
  Local i%
  For i% = Bound(adv.replacements$(), 0) To Bound(adv.replacements$(), 1)
    adv.replacements$(i%) = "|" + adv.replacements$(i%) + "|"
  Next
End Sub

Function obj_id$(obj_idx%)
  obj_id$ = Field$(objects$(obj_idx%), 1, "|")
End Function

Function obj_name$(obj_idx%)
  obj_name$ = Field$(objects$(obj_idx%), 2, "|")
End Function

Function obj_pattern$(obj_idx%)
  obj_pattern$ = Field$(objects$(obj_idx%), 3, "|")
End Function

Function obj_loc%(obj_idx%)
  obj_loc% = find_loc%(Field$(objects$(obj_idx%), 4, "|"))
End Function

Function obj_is_takeable%(obj_idx%)
  obj_is_takeable% = Field$(objects$(obj_idx%), 5, "|") = "1"
End Function

Function obj_is_person%(obj_idx%)
  obj_is_person% = Field$(objects$(obj_idx%), 5, "|") = "2"
End Function

Function obj_weight%(obj_idx%)
  obj_weight% = Val(Field$(objects$(obj_idx%), 6, "|"))
End Function

' Gets exits from a location.
'
' @param       loc%       The location index.
' @param[out]  exits$     On exit an array of exit records: "id|pattern|blocked"
' @return                 The number of exits.
Function get_exits%(loc%, exits$())
  clear_words(exits$())

  ' Process standard exits.
  Const num_exits% = Val(Field$(rooms$(loc%), 4, "|"))
  Local exit_id$, exit_idx%
  Do While get_exits% < num_exits%
    Inc get_exits%
    exit_id$ = Field$(rooms$(loc%), 4 + get_exits%, "|")
    exit_idx% = find_loc%(exit_id$)
    exits$(get_exits%) = exit_id$ + "|" + Field$(rooms$(exit_idx%), 3, "|") + "|"
  Loop

  ' Process additional exits.
  Const from_id$ = Field$(rooms$(loc%), 1, "|")
  Local i%, j%, blocked$, ex$, found%, pattern$, to_id$
  For i% = Bound(additional_exits$(), 0) To Bound(additional_exits$(), 1)
    ex$ = additional_exits$(i%)
    If Field$(ex$, 1, "|") = from_id$ Then
      pattern$ = Field$(ex$, 2, "|")
      to_id$ = Field$(ex$, 3, "|")
      blocked$ = Field$(ex$, 4, "|")
      found% = 0
      For j% = 1 To get_exits%
        If Field$(exits$(j%), 1, "|") = to_id$ Then
          found% = j%
          Exit For
        EndIf
      Next
      If found% Then
        pattern$ = Field$(exits$(found%), 2, "|") + " " + pattern$
      Else
        Inc get_exits%
        found% = get_exits%
      EndIf
      exits$(found%) = to_id$ + "|" + pattern$ + "|" + blocked$
    EndIf
  Next
End Function

' Decodes a line read from a .dat/.msg file. Lines not beginning with "$" are
' returned unchanged (passthrough) - this makes decoding safe to call
' unconditionally on every line read from a file, regardless of whether that
' particular line was obfuscated at build time.
'
' Obfuscation scheme: "$" + shift-byte + body, where the body has each character
' of the original line Caesar-shifted forward by shift% positions over the
' printable ASCII range 32..126 (95 values), wrapping (e.g. "~" + 1 -> space).
' The shift-byte encodes shift% (1..25) as Chr$(Asc("a") + shift% - 1).
'
' This is NOT cryptographically strong - it's a casual "don't spoil it by
' grepping the file" deterrent, applied at build time only.
' See obfuscate_build.bas for the tool that obfuscates the files.
'
' @param  s$  The raw line as read from the file.
' @return     The original plaintext line.
Function advdata.decode_line$(s$)
  If Left$(s$, 1) <> "$" Then advdata.decode_line$ = s$ : Exit Function
  Local shift% = Asc(Mid$(s$, 2, 1)) - Asc("a") + 1
  advdata.decode_line$ = Mid$(s$, 3)
  Local i%, ch%
  For i% = 1 To Len(advdata.decode_line$)
    ch% = Peek(Var advdata.decode_line$, i%) - 32
    ch% = (ch% - shift% + 950) Mod 95
    Poke Var advdata.decode_line$, i%, ch% + 32
  Next
End Function

' Encodes a single line for obfuscation. Used by the build-time obfuscation tool
' (obfuscate_build.bas) and by tests; never called at normal game runtime.
'
' @param  s$      The plaintext line (must not already start with "$").
' @param  shift%  Shift amount, 1..25.
' @return         The obfuscated line ("$" + shift-byte + shifted body).
Function advdata.encode_line$(s$, shift%)
  If Left$(s$, 1) = "$" Then Error "Line starts with $"
  If shift% < 1 Or shift% > 25 Then Error "Invalid shift"
  advdata.encode_line$ = s$
  Local i%, ch%
  For i% = 1 To Len(advdata.encode_line$)
    ch% = Peek(Var advdata.encode_line$, i%) - 32
    ch% = (ch% + shift%) Mod 95
    Poke Var advdata.encode_line$, i%, ch% + 32
  Next
  advdata.encode_line$ = "$" + Chr$(Asc("a") + shift% - 1) + advdata.encode_line$
End Function

