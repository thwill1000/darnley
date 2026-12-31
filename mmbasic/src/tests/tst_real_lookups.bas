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
#Include "splib/inifile.inc"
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

Const DATA_FILE$ = adv.data_root$ + "advent.dat"
Const NUM_CLUES% = count_advent_section%(DATA_FILE$, "!clues")
Dim clues$(Max(NUM_CLUES%, 2)) Length MAX_WORD_LENGTH
If read_advent_section%(DATA_FILE$, "!clues", clues$()) <> NUM_CLUES% Then Error "Clue data mismatch"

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
add_test("verb_examine() 'examine doors' in the study describes the doors", "test_ex_study_doors")
add_test("verb_examine() 'examine key' in the study describes the doors", "test_ex_study_key")
add_test("verb_examine() 'examine door' in the kitchen describes the outside door", "test_ex_kitchen_door")
add_test("verb_examine() 'examine dust' in the west guest room describes the dust", "test_ex_west_guest_dust")
add_test("verb_examine() 'examine letters' in the servants' quarters gives the correspondence", "test_ex_servants_letters")
add_test("verb_examine() 'examine door' in the hall is still the front door", "test_ex_hall_door_unchanged")
add_test("verb_examine() 'examine outside' in the kitchen still suggests GO", "test_ex_kitchen_outside_go")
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
  run_verb("LOC002_ORCHARD", "go gate")
  assert_int_equals(find_loc%("LOC002_ORCHARD"), r) ' did not move
  assert_output_starts("A weathered gate in the old stone wall leads through to the terrace")
End Sub

Sub test_go_gate_terrace_blocked()
  run_verb("LOC006_TERRACE", "go gate")
  assert_int_equals(find_loc%("LOC006_TERRACE"), r)
  assert_output_starts("A weathered gate in the orchard wall stands shut.")
End Sub

Sub test_ex_gate_orchard()
  run_verb("LOC002_ORCHARD", "examine gate")
  assert_output_starts("A weathered gate set into the high stone wall")
End Sub

Sub test_ex_gate_terrace()
  run_verb("LOC006_TERRACE", "examine gate")
  assert_output_starts("A gate in the high stone wall at the northern edge of the terrace")
End Sub

Sub test_ex_wall_orchard()
  run_verb("LOC002_ORCHARD", "examine wall")
  assert_output_starts("A weathered gate set into the high stone wall")
End Sub

Sub test_ex_broken_glass_shards()
  run_verb("LOC007_COLONELS_STUDY", "examine broken glass")
  assert_output_starts("This is the glass from the broken french window pane.")
  assert_int_equals(1, state.has_flag%("x_shattered_glass"))
End Sub

Sub test_ex_shattered_pane_shards()
  run_verb("LOC007_COLONELS_STUDY", "examine shattered pane")
  assert_output_starts("The french window has a jagged hole where one pane has been broken.")
End Sub

Sub test_ex_port_glass_unchanged()
  run_verb("LOC007_COLONELS_STUDY", "examine port glass")
  assert_output_starts("The port glass is one of a set engraved")
End Sub

' "window" scores 1 for the french window and "broken" scores 1 for the
' shards; on the tie the earlier-listed object (the window) wins.
Sub test_ex_broken_window_frame()
  run_verb("LOC007_COLONELS_STUDY", "examine broken window")
  assert_output_starts("The french window has a jagged hole where one pane has been broken.")
End Sub

Sub test_ex_hole_french_window()
  run_verb("LOC007_COLONELS_STUDY", "examine hole")
  assert_output_starts("The french window has a jagged hole where one pane has been broken.")
End Sub

Sub test_ex_pantry_curtain()
  run_verb("LOC010_BUTLERS_PANTRY", "examine curtain")
  assert_output_starts("A curtain on a rail screens off part of the room.")
End Sub

Sub test_ex_pantry_bed()
  run_verb("LOC010_BUTLERS_PANTRY", "examine bed")
  assert_output_starts("A curtain on a rail screens off part of the room.")
End Sub

Sub test_ex_master_bed_same()
  run_verb("LOC027_MASTER_BEDROOM", "examine bed")
  assert_output_starts("The bed is large and ornate")
End Sub

Sub test_ex_study_doors()
  run_verb("LOC007_COLONELS_STUDY", "examine doors")
  assert_output_starts("Two heavy mahogany doors lead out of the study")
End Sub

Sub test_ex_study_key()
  run_verb("LOC007_COLONELS_STUDY", "examine key")
  assert_output_starts("Two heavy mahogany doors lead out of the study")
End Sub

Sub test_ex_kitchen_door()
  run_verb("LOC009_KITCHEN", "examine door")
  assert_output_starts("A plain, solid door of weathered planks")
End Sub

Sub test_ex_west_guest_dust()
  run_verb("LOC030_WEST_GUEST_ROOM", "examine dust")
  assert_output_starts("The dust lies thick and even")
End Sub

Sub test_ex_servants_letters()
  run_verb("LOC026_SERVANTS_QUARTERS", "examine letters")
  assert_output_starts("These letters are all from Mrs. Goodbody's nephew.")
End Sub

Sub test_ex_hall_door_unchanged()
  run_verb("LOC008_HALL", "examine door")
  assert_output_starts("A heavy oak door with polished brass fittings")
End Sub

Sub test_ex_kitchen_outside_go()
  run_verb("LOC009_KITCHEN", "examine outside")
  assert_output_starts("[[red:Try `GO OUTSIDE`.]]")
End Sub

Sub test_cottage_ends_clue()
  run_verb("LOC023_GAMEKEEPERS_COTTAGE", "examine cigarette ends")
  assert_int_equals(1, state.has_flag%("x_cigarette_ends_gc"))
  assert_int_equals(1, state.has_flag%("new_clue"))
End Sub

Sub test_clue_count_and_list()
  assert_int_equals(12, NUM_CLUES%)
  assert_int_equals(1, words.find_first%(clues$(), "x_cigarette_ends_gc") <> -1)
End Sub
