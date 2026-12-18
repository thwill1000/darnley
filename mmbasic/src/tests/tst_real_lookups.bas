' Copyright (c) 2026 Thomas Hugo Williams
' License MIT <https://opensource.org/licenses/MIT>
'
' Exercises verb_go() and verb_examine() against the REAL game assets:
' the orchard/terrace gates, the study glass and the cottage cigarette ends.

Option Base 1
Option Explicit On
Option Default Integer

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

Dim con_output$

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

' Use the real assets.
advdata.set_root(Mm.Info(Path) + "../../")
advdata.init()

Const DATA_FILE$ = adv.game_root$ + "data/advent.dat"
Const NUM_CLUES% = count_advent_section%(DATA_FILE$, "!clues")
Dim clues$(Max(NUM_CLUES%, 2)) Length MAX_WORD_LENGTH
If read_advent_section%(DATA_FILE$, "!clues", clues$()) <> NUM_CLUES% Then Error "Clue data mismatch"

Const ORCHARD$ = "LOC002_ORCHARD"
Const TERRACE$ = "LOC006_TERRACE"
Const STUDY$ = "LOC007_COLONELS_STUDY"
Const PANTRY$ = "LOC010_BUTLERS_PANTRY"
Const COTTAGE$ = "LOC023_GAMEKEEPERS_COTTAGE"
Const MASTER_BEDROOM$ = "LOC027_MASTER_BEDROOM"

Const ORCHARD_BLOCKED$ = "A weathered gate in the old stone wall leads through to the terrace"
Const TERRACE_BLOCKED$ = "A weathered gate in the orchard wall stands shut."
Const ORCHARD_GATE$ = "A weathered gate set into the high stone wall"
Const TERRACE_GATE$ = "A gate in the high stone wall at the northern edge of the terrace"
Const SHARDS$ = "This is the glass from the broken french window pane."
Const PORT_GLASS$ = "The port glass is one of a set engraved"
Const STUDY_WINDOW$ = "The french window has a jagged hole where one pane has been broken."
Const PANTRY_CURTAIN$ = "A curtain on a rail screens off part of the room."
Const MASTER_BED$ = "The bed is large and ornate"

add_test("verb_go() 'go gate' from the orchard gives the blocked-gate message", "test_go_gate_orchard_blocked")
add_test("verb_go() 'go gate' from the terrace gives the blocked-gate message", "test_go_gate_terrace_blocked")
add_test("verb_examine() 'examine gate' in the orchard describes the gate", "test_ex_gate_orchard")
add_test("verb_examine() 'examine gate' on the terrace describes the gate", "test_ex_gate_terrace")
add_test("verb_examine() 'examine wall' in the orchard describes the gate", "test_ex_wall_orchard")
add_test("verb_examine() 'examine broken glass' in the study gives the shards", "test_ex_broken_glass_shards")
add_test("verb_examine() 'examine shattered pane' in the study gives french window", "test_ex_shattered_pane_shards")
add_test("verb_examine() 'examine port glass' still gives the port glass", "test_ex_port_glass_unchanged")
add_test("verb_examine() 'examine broken window' gives the french window", "test_ex_broken_window_frame")
add_test("verb_examine() 'examine hole' gives the french window", "test_ex_hole_french_window")
add_test("verb_examine() 'examine curtain' in the pantry describes the sleeping arrangements", "test_ex_pantry_curtain")
add_test("verb_examine() 'examine bed' in the pantry gives the curtain, not the master bed", "test_ex_pantry_bed")
add_test("verb_examine() 'examine bed' in the master bedroom is unchanged", "test_ex_master_bed_same")
add_test("Examining the cottage cigarette ends sets the clue flags", "test_cottage_ends_clue")
add_test("There are 11 clues and the cottage cigarettes are one of them", "test_clue_count_and_list")

run_tests()
End

Sub setup_test()
  con_output$ = ""
  state.reset()
End Sub

' Runs 'cmd$' (GO or EXAMINE only) from location 'loc$'.
Sub run_verb(loc$, cmd$)
  con_output$ = ""
  r = find_loc%(loc$)
  Local result% = parse_common(cmd$)
  assert_int_equals(0, result%)
  Select Case verb$
    Case "go"
      result% = verb_go()
    Case "examine"
      result% = verb_examine()
    Case Else
      Error "Unsupported verb: " + verb$
  End Select
  assert_int_equals(1, result%)
End Sub

Sub assert_output_starts(expected$)
  assert_string_equals(expected$, Left$(con_output$, Len(expected$)))
End Sub

Sub test_go_gate_orchard_blocked()
  run_verb(ORCHARD$, "go gate")
  assert_int_equals(find_loc%(ORCHARD$), r) ' did not move
  assert_output_starts(ORCHARD_BLOCKED$)
End Sub

Sub test_go_gate_terrace_blocked()
  run_verb(TERRACE$, "go gate")
  assert_int_equals(find_loc%(TERRACE$), r)
  assert_output_starts(TERRACE_BLOCKED$)
End Sub

Sub test_ex_gate_orchard()
  run_verb(ORCHARD$, "examine gate")
  assert_output_starts(ORCHARD_GATE$)
End Sub

Sub test_ex_gate_terrace()
  run_verb(TERRACE$, "examine gate")
  assert_output_starts(TERRACE_GATE$)
End Sub

Sub test_ex_wall_orchard()
  run_verb(ORCHARD$, "examine wall")
  assert_output_starts(ORCHARD_GATE$)
End Sub

Sub test_ex_broken_glass_shards()
  run_verb(STUDY$, "examine broken glass")
  assert_output_starts(SHARDS$)
  assert_int_equals(1, state.has_flag%("x_shattered_glass"))
End Sub

Sub test_ex_shattered_pane_shards()
  run_verb(STUDY$, "examine shattered pane")
  assert_output_starts(STUDY_WINDOW$)
End Sub

Sub test_ex_port_glass_unchanged()
  run_verb(STUDY$, "examine port glass")
  assert_output_starts(PORT_GLASS$)
End Sub

' "window" scores 1 for the french window and "broken" scores 1 for the
' shards; on the tie the earlier-listed object (the window) wins.
Sub test_ex_broken_window_frame()
  run_verb(STUDY$, "examine broken window")
  assert_output_starts(STUDY_WINDOW$)
End Sub

Sub test_ex_hole_french_window()
  run_verb(STUDY$, "examine hole")
  assert_output_starts(STUDY_WINDOW$)
End Sub

Sub test_ex_pantry_curtain()
  run_verb(PANTRY$, "examine curtain")
  assert_output_starts(PANTRY_CURTAIN$)
End Sub

Sub test_ex_pantry_bed()
  run_verb(PANTRY$, "examine bed")
  assert_output_starts(PANTRY_CURTAIN$)
End Sub

Sub test_ex_master_bed_same()
  run_verb(MASTER_BEDROOM$, "examine bed")
  assert_output_starts(MASTER_BED$)
End Sub

Sub test_cottage_ends_clue()
  run_verb(COTTAGE$, "examine cigarette ends")
  assert_int_equals(1, state.has_flag%("x_cigarette_ends_gc"))
  assert_int_equals(1, state.has_flag%("new_clue"))
End Sub

Sub test_clue_count_and_list()
  assert_int_equals(11, NUM_CLUES%)
  assert_int_equals(1, words.find_first%(clues$(), "x_cigarette_ends_gc") <> -1)
End Sub
