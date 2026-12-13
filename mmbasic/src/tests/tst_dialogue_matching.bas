' Copyright (c) 2026 Thomas Hugo Williams
' License MIT <https://opensource.org/licenses/MIT>
'
' Runs the shared dialogue matching fixture against the real MMBasic assets.

Option Base 1
Option Explicit On
Option Default Integer

Const ut.MAX_TESTS% = 150
Const MAX_DIALOGUE_GROUPS% = 150
Const MAX_DIALOGUE_CASES% = 2000
Const FIXTURE_FD% = 4
Const TAB$ = Chr$(9)
Const NO_FLAGS$ = "<no flags>"

#Include "splib/system.inc"
#Include "splib/array.inc"
#Include "splib/bits.inc"
#Include "splib/list.inc"
#Include "splib/string.inc"
#Include "splib/file.inc"
#Include "splib/map.inc"
#Include "splib/math.inc"
#Include "splib/set.inc"
#Include "splib/vt100.inc"
#Include "sptest/unittest.inc"

sys.provides("console")

#Include "../script.inc"
#Include "../words.inc"
#Include "../advdata.inc"
#Include "../state.inc"
#Include "../adventlib.inc"
#Include "../darnley_xtra.inc"

Dim con_output$
Dim fixture_path$
Dim fixture_groups$(MAX_DIALOGUE_GROUPS%) Length 127
Dim fixture_case_groups%(MAX_DIALOGUE_CASES%)
Dim fixture_case_lines$(MAX_DIALOGUE_CASES%) Length 255
Dim fixture_case_line_numbers%(MAX_DIALOGUE_CASES%)
Dim fixture_group_count%
Dim fixture_case_count%
Dim fixture_group_idx%

Sub con.print(s$)
  Cat con_output$, Left$(s$, 255 - Len(con_output$))
End Sub

Sub con.flush()
  ' No-op in test environment
End Sub

Sub con.println(s$)
  con.print(s$ + sys.CRLF$)
End Sub

Sub con.print_fail(s$)
  con.println("[[red:" + s$ + "]]")
End Sub

advdata.set_root(Mm.Info(Path) + "../../")
advdata.init()
fixture_path$ = Mm.Info(Path) + "../../../testdata/dialogue-matching.tsv"
register_fixture_groups()
run_tests()
End

Sub register_fixture_groups()
  Local line$, found%, i%, line_number%, current_group_idx%

  Open fixture_path$ For Input As #FIXTURE_FD%
  Do While Not Eof(#FIXTURE_FD%)
    read_fixture_line(line$)
    Inc line_number%
    If line$ <> "" Then
      If Left$(line$, 1) <> "#" Then
        If InStr(line$, Chr$(9)) = 0 Then
          found% = 0
          For i% = 1 To fixture_group_count%
            If fixture_groups$(i%) = line$ Then found% = i% : Exit For
          Next
          If Not found% Then
            If fixture_group_count% = MAX_DIALOGUE_GROUPS% Then
              Close #FIXTURE_FD%
              Error "Too many dialogue fixture groups"
            EndIf
            Inc fixture_group_count%
            found% = fixture_group_count%
            fixture_groups$(found%) = line$
          EndIf
          current_group_idx% = found%
        Else
          If current_group_idx% = 0 Then
            Close #FIXTURE_FD%
            Error "Dialogue fixture case precedes its group on line " + Str$(line_number%)
          EndIf
          If fixture_case_count% = MAX_DIALOGUE_CASES% Then
            Close #FIXTURE_FD%
            Error "Too many dialogue fixture cases"
          EndIf
          Inc fixture_case_count%
          fixture_case_groups%(fixture_case_count%) = current_group_idx%
          fixture_case_lines$(fixture_case_count%) = line$
          fixture_case_line_numbers%(fixture_case_count%) = line_number%
        EndIf
      EndIf
    EndIf
  Loop
  Close #FIXTURE_FD%

  For i% = 1 To fixture_group_count%
    add_test(fixture_groups$(i%), "test_dialogue_group")
  Next
End Sub

Sub read_fixture_line(fixture_line$)
  Local ch$
  fixture_line$ = ""
  Do While Not Eof(#FIXTURE_FD%)
    ch$ = Input$(1, #FIXTURE_FD%)
    If ch$ = Chr$(10) Then Exit Do
    If ch$ <> Chr$(13) Then fixture_line$ = fixture_line$ + ch$
  Loop
End Sub

Sub setup_test()
  Inc fixture_group_idx%
  setup_dialogue_case()
End Sub

Sub setup_dialogue_case()
  r = 1
  state.reset()
  target_suspect("template")
  con_output$ = ""
End Sub

Sub target_suspect(name$)
  Local s$
  Select Case name$
    Case "template": s$ = "P_TEMPLATE_SUSPECT|Template Suspect|template suspect"
    Case "arthur": s$ = "P_ARTHUR_CONISTON|Arthur Coniston|arthur"
    Case "bagsby": s$ = "P_NORAH_BAGSBY|Norah Bagsby|bagsby maid"
    Case "billingsgate": s$ = "P_ARNOLD_BILLINGSGATE|Arnold Billingsgate|billingsgate butler"
    Case "chester": s$ = "P_CHESTER_CAT|Chester|cat ginger chester"
    Case "constable": s$ = "P_POLICE_CONSTABLE|Police Constable|officer police policeman"
    Case "goodbody": s$ = "P_MILDRED_GOODBODY|Mildred Goodbody|goodbody cook"
    Case "mellors": s$ = "P_RONALD_MELLORS|Ronald Mellors|mellors gamekeeper"
    Case "millicent": s$ = "P_MILLICENT_DARNLEY|Millicent Darnley|millicent"
    Case "redvers": s$ = "P_REDVERS_SLINGSBY|Redvers Slingsby|redvers"
    Case "sarah": s$ = "P_SARAH_DARNLEY|Sarah Darnley|sarah"
    Case Else: Error "Unknown dialogue fixture speaker '" + name$ + "'"
  End Select

  objects$(9) = s$ + "|LOC001_BATHROOM|2|100"
End Sub

Sub test_dialogue_group()
  Local i%, matched%

  If fixture_group_idx% < 1 Or fixture_group_idx% > fixture_group_count% Then
    assert_fail("Dialogue fixture group index out of range: " + Str$(fixture_group_idx%))
    Exit Sub
  EndIf

  For i% = 1 To fixture_case_count%
    If fixture_case_groups%(i%) = fixture_group_idx% Then
      Inc matched%
      run_dialogue_case(fixture_case_lines$(i%), fixture_case_line_numbers%(i%))
    EndIf
  Next

  If matched% <= 0 Then assert_fail("No cases found for dialogue fixture group " + fixture_groups$(fixture_group_idx%))
End Sub

Sub run_dialogue_case(line$, line_number%)
  Local id$, speaker$, flags$, command$, match_type$, expected$
  Local flag_idx%, flag$
  Local parse_result%, result%

  id$ = Field$(line$, 1, TAB$)
  speaker$ = Field$(line$, 2, TAB$)
  flags$ = Field$(line$, 3, TAB$)
  command$ = Field$(line$, 4, TAB$)
  match_type$ = Field$(line$, 5, TAB$)
  expected$ = Field$(line$, 6, TAB$)

  If InStr(expected$, TAB$) Then
    assert_fail("Fixture line " + Str$(line_number%) + ": expected 6 tab-separated fields")
    Exit Sub
  EndIf
  If id$ = "" Or speaker$ = "" Or flags$ = "" Or command$ = "" Or match_type$ = "" Or expected$ = "" Then
    assert_fail("Fixture line " + Str$(line_number%) + ": required field is empty")
    Exit Sub
  EndIf
  If Not fixture_speaker_valid%(speaker$) Then
    assert_fail("Fixture case " + id$ + ": unknown speaker " + str.quote$(speaker$))
    Exit Sub
  EndIf
  If match_type$ <> "exact" And match_type$ <> "prefix" And match_type$ <> "contains" Then
    assert_fail("Fixture case " + id$ + ": unknown match mode " + str.quote$(match_type$))
    Exit Sub
  EndIf
  If flags$ = NO_FLAGS$ Then
    ' No flags to apply.
  ElseIf Left$(flags$, 1) = "," Or Right$(flags$, 1) = "," Or InStr(flags$, ",,") Then
    assert_fail("Fixture case " + id$ + ": malformed comma-separated flags")
    Exit Sub
  EndIf

  setup_dialogue_case()
  target_suspect(speaker$)
  If flags$ <> NO_FLAGS$ Then
    flag_idx% = 1
    Do
      flag$ = Field$(flags$, flag_idx%, ",")
      If flag$ = "" Then Exit Do
      state.set_flag(flag$)
      Inc flag_idx%
    Loop
  EndIf

  parse_result% = parse_common("say " + command$)
  If parse_result% <> 0 Then
    assert_fail("Fixture case " + id$ + ": command did not parse")
    Exit Sub
  EndIf
  result% = verb_say()
  If result% <> 1 Then
    assert_fail("Fixture case " + id$ + ": dialogue command failed")
    Exit Sub
  EndIf

  assert_dialogue_match(id$, match_type$, expected$, normalize_dialogue_output$(con_output$))
End Sub

Sub assert_dialogue_match(id$, mode$, expected$, actual$)
  Local matched%, msg$

  Select Case mode$
    Case "exact"
      matched% = actual$ = expected$
    Case "prefix"
      matched% = Left$(actual$, Len(expected$)) = expected$
    Case "contains"
      matched% = InStr(actual$, expected$) > 0
    Case Else
      assert_fail("Fixture case " + id$ + ": unsupported match mode " + str.quote$(mode$))
      Exit Sub
  End Select

  If matched% Then
    assert_true(1) ' So test still gets counted
    Exit Sub
  EndIf

  msg$ = "Fixture case " + id$ + " (" + mode$ + ") expected "
  Cat msg$, str.quote$(expected$)
  Cat msg$, " but actual was "
  Cat msg$, str.quote$(Left$(actual$, 120))
  assert_fail(msg$)
End Sub

Function fixture_speaker_valid%(speaker$)
  Select Case speaker$
    Case "template", "arthur", "bagsby", "billingsgate", "chester", "constable"
    Case "goodbody", "mellors", "millicent", "redvers", "sarah"
    Case Else: Exit Function
  End Select
  fixture_speaker_valid% = 1
End Function

Function normalize_dialogue_output$(raw$)
  Local i%, normalized$
  i% = 1
  Do While i% <= Len(raw$)
    If Mid$(raw$, i%, 9) = "[[speech:" Then
      Inc i%, 9
      If Mid$(raw$, i%, 1) = Chr$(34) Then Inc i%
    ElseIf Mid$(raw$, i%, 6) = "[[red:" Then
      Inc i%, 6
    ElseIf Mid$(raw$, i%, 3) = Chr$(34) + "]]" Then
      Inc i%, 3
    ElseIf Mid$(raw$, i%, 2) = "]]" Then
      Inc i%, 2
    ElseIf Mid$(raw$, i%, Len(sys.CRLF$)) = sys.CRLF$ Then
      Cat normalized$, Chr$(10)
      Inc i%, Len(sys.CRLF$)
    Else
      Cat normalized$, Mid$(raw$, i%, 1)
      Inc i%
    EndIf
  Loop

  Do While Len(normalized$) > 0 And (Right$(normalized$, 1) = Chr$(10) Or Right$(normalized$, 1) = Chr$(13))
    normalized$ = Left$(normalized$, Len(normalized$) - 1)
  Loop
  normalize_dialogue_output$ = normalized$
End Function
