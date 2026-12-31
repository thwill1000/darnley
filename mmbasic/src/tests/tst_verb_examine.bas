' Copyright (c) 2026 Thomas Hugo Williams
' License MIT <https://opensource.org/licenses/MIT>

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

Sub con.foreground(color$)
  Cat con_output$, "<" + color$ + ">"
End Sub

Sub con.print(s$)
  Cat con_output$, s$
End Sub

Sub con.flush()
  ' No-op in test environment
End Sub

Sub con.println(s$)
  Cat con_output$, s$ + sys.CRLF$
End Sub

Sub con.print_fail(s$)
  con.println("[[red:" + s$ + "]]")
End Sub

const EXAMINE_FAIL_MSG = "In this location you can examine:"

advdata.set_root(Mm.Info(Path))
advdata.init()

add_test("verb_examine() with no noun re-describes the location", "test_ex_gvn_no_noun")
add_test("verb_examine() finds an object present in the current room", "test_ex_gvn_found_present")
add_test("verb_examine() fails when object exists but is elsewhere", "test_ex_gvn_found_elsewhere")
add_test("verb_examine() fails when objects present but no object or exit matches", "test_ex_gvn_no_matches")
add_test("verb_examine() fails when no objects present and no exit matches", "test_ex_gvn_no_objects")
add_test("verb_examine() suggests GO when words match an exit instead", "test_ex_gvn_suggests_go")
add_test("verb_examine() suggests GO for a blocked exit", "test_ex_blocked_exit_go")
add_test("verb_examine() does not suggest GO when an object match exists elsewhere", "test_ex_no_go_when_obj_elsewhere")
add_test("verb_examine() always returns 1 (handled)", "test_ex_always_returns_handled")
add_test("verb_examine() fails when a mandatory '+' word is missing from the command", "test_ex_gvn_plus_missing")
add_test("verb_examine() succeeds when a mandatory '+' word is present", "test_ex_gvn_plus_present")
add_test("verb_examine() matches when a forbidden '-' word is absent", "test_ex_gvn_minus_absent")
add_test("verb_examine() fails to match when a forbidden '-' word is present", "test_ex_gvn_minus_present")
add_test("verb_examine() strips a leading 'The ' from listed object names", "test_ex_strips_the")

run_tests()
End

Sub setup_test()
  con_output$ = ""
  state.reset()
  r = 1 ' LOC001, exits LOC002 ("Room Two") and LOC003 ("Room Three")
End Sub

' No noun given - re-triggers the location description rather than failing
Sub test_ex_gvn_no_noun()
  Local result% = parse_common("examine")
  assert_int_equals(0, result%)

  describe% = 0
  Mid$(visited$, r, 1) = "1"

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_int_equals(1, describe%)
  assert_string_equals("0", Mid$(visited$, r, 1))
  assert_string_equals("", con_output$)
End Sub

' Object exists and is present in the current room - prints its description
Sub test_ex_gvn_found_present()
  Local result% = parse_common("examine door")
  assert_int_equals(0, result%)

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_string_equals("Description of object 1" + sys.CRLF$, con_output$)
End Sub

' Object exists but is in a different room - EXAMINE fails
Sub test_ex_gvn_found_elsewhere()
  ' "key" matches OBJ002/OBJ004, both located in LOC002, not the current room (LOC001)
  Local result% = parse_common("examine key")
  assert_int_equals(0, result%)

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_string_equals(EXAMINE_FAIL_MSG, Left$(con_output$, Len(EXAMINE_FAIL_MSG)))
End Sub

' Objects are present but not object or exit matches
Sub test_ex_gvn_no_matches()
  Local result% = parse_common("examine nonexistent")
  assert_int_equals(0, result%)

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_string_equals(EXAMINE_FAIL_MSG, Left$(con_output$, Len(EXAMINE_FAIL_MSG)))
End Sub

' No objects are present and no exit matches
Sub test_ex_gvn_no_objects()
  r = 5 ' LOC005, no objects
  Local result% = parse_common("examine banana")
  assert_int_equals(0, result%)

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_string_equals(EXAMINE_FAIL_MSG + " nothing." + sys.CRLF$, con_output$)
End Sub

' No object matches, but the words match an exit from the current room -
' suggests GO instead of the generic failure message
Sub test_ex_gvn_suggests_go()
  ' "two" doesn't match any object name, but matches exit LOC002 "Room Two"
  Local result% = parse_common("examine two")
  assert_int_equals(0, result%)

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_string_equals("[[red:Try `GO TWO`.]]" + sys.CRLF$, con_output$)
End Sub

' A blocked exit still matches as an exit, so suggest GO without printing
' the blocked message.
Sub test_ex_blocked_exit_go()
  r = 3 ' LOC003 has a blocked additional exit named "inside"
  Local result% = parse_common("examine inside")
  assert_int_equals(0, result%)

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_string_equals("[[red:Try `GO INSIDE`.]]" + sys.CRLF$, con_output$)
End Sub

' An object DOES match (elsewhere) - the GO suggestion should not kick in,
' since find_obj% found something even though it's not present
Sub test_ex_no_go_when_obj_elsewhere()
  ' "key" matches an object (elsewhere) but not any exit name
  Local result% = parse_common("examine key")
  assert_int_equals(0, result%)

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_string_equals(EXAMINE_FAIL_MSG, Left$(con_output$, Len(EXAMINE_FAIL_MSG)))
End Sub

' verb_examine() always returns 1 (i.e. "handled"), regardless of path taken
Sub test_ex_always_returns_handled()
  Local result% = parse_common("examine")
  assert_int_equals(1, verb_examine())

  result% = parse_common("examine door")
  assert_int_equals(1, verb_examine())

  result% = parse_common("examine nonexistent")
  assert_int_equals(1, verb_examine())

  result% = parse_common("examine two")
  assert_int_equals(1, verb_examine())
End Sub

' OBJ005 "+Secret Panel" requires "secret" - typing just "panel" doesn't match it
Sub test_ex_gvn_plus_missing()
  Local result% = parse_common("examine panel")
  assert_int_equals(0, result%)

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_string_equals(EXAMINE_FAIL_MSG, Left$(con_output$, Len(EXAMINE_FAIL_MSG)))
End Sub

' Including the mandatory word "secret" allows OBJ005 to match
Sub test_ex_gvn_plus_present()
  Local result% = parse_common("examine secret panel")
  assert_int_equals(0, result%)

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_string_equals("Description of secret panel" + sys.CRLF$, con_output$)
End Sub

' OBJ006 "Old Statue -broken" matches "statue" alone, since the forbidden
' word "broken" is absent from the command
Sub test_ex_gvn_minus_absent()
  Local result% = parse_common("examine statue")
  assert_int_equals(0, result%)

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_string_equals("Description of statue" + sys.CRLF$, con_output$)
End Sub

' Including the forbidden word "broken" alongside "statue" prevents OBJ006
' from matching at all
Sub test_ex_gvn_minus_present()
  Local result% = parse_common("examine broken statue")
  assert_int_equals(0, result%)

  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  assert_string_equals(EXAMINE_FAIL_MSG, Left$(con_output$, Len(EXAMINE_FAIL_MSG)))
End Sub

' A leading "The " is omitted when listing objects after an unsuccessful
' EXAMINE, while the underlying object name remains unchanged.
Sub test_ex_strips_the()
  Local original$ = objects$(1)
  objects$(1) = "OBJ001|The Green Door|green door|LOC001|0|100"

  Local result% = parse_common("examine nonexistent")
  assert_int_equals(0, result%)
  Local ret% = verb_examine()

  assert_int_equals(1, ret%)
  Const expected$ = EXAMINE_FAIL_MSG + " [[green:Green Door]]"
  assert_string_equals(expected$, Left$(con_output$, Len(expected$)))
  assert_string_equals("The Green Door", obj_name$(1))

  objects$(1) = original$
End Sub
