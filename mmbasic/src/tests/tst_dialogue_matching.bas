' Copyright (c) 2026 Thomas Hugo Williams
' License MIT <https://opensource.org/licenses/MIT>
'
' Exercises verb_say() against 'template_suspect.msg' to verify that
' natural-language input resolves to the canonical entry a reader would
' expect - not merely that the matching mechanics work in isolation (that is
' covered by tst_verb_say.bas against the smaller test_suspect.msg fixture).

Option Base 1
Option Explicit On
Option Default Integer

Const ut.MAX_TESTS% = 150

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

add_test("Good morning.", "test_greeting")
add_test("Who are you? / What's your name?", "test_who_are_you")
add_test("Who am I? / What's my name?", "test_who_am_i")
add_test("When did it snow?", "test_weather")
add_test("What happened last night?", "test_events")
add_test("Why are you here?", "test_why_here")
add_test("What were you doing at the time of the murder?", "test_alibi")
add_test("Can anyone confirm your alibi?", "test_alibi_confirm")
add_test("Where did Redvers sleep?", "test_redvers_sleeping")
add_test("Where did Arthur sleep?", "test_arthur_sleeping")
add_test("Tell me about these slippers.", "test_slippers")
add_test("Whose boots are these?", "test_boots")
add_test("What size are the muddy boots?", "test_boots_size")
add_test("Whose knife is this?", "test_knife")
add_test("Who smokes cigarettes?", "test_smoking")
add_test("What guns are there in the house?", "test_revolver")
add_test("What do you know about this revolver I found in the pond?", "test_revolver_pond_found")
add_test("What do you know about the missing revolver?", "test_revolver_gunrack_examined")
add_test("What do you know about the revolver? (after revolver and gun rack examined)", "test_revolver_both_found")
add_test("Who was the tramp?", "test_tramp")
add_test("Could the tramp have murdered him?", "test_tramp_suspect")
add_test("Were there poachers about?", "test_poacher")
add_test("What happened to the missing statue?", "test_missing_statue")
add_test("Tell me about the marble statues", "test_statues")
add_test("Was anyone playing the gramophone?", "test_gramophone")
add_test("Was the piano being played last night?", "test_piano")
add_test("Who owns these lady's shoes?", "test_ladys_shoes")
add_test("Did you read the newspaper? (before the newspaper is found)", "test_newspaper_blocked")
add_test("Did you read the newspaper? (after the newspaper is found)", "test_newspaper_unlocked")
add_test("What do you know about the letter on the Colonel's desk?", "test_letter")
add_test("Who had the keys to the study?", "test_keys")
add_test("Who dropped this handkerchief?", "test_handkerchief")
add_test("Tell me about the perfume.", "test_perfume")
add_test("Tell me about the perfume. (once the perfume and handkerchief are found)", "test_perfume_both")
add_test("What did you think of Colonel Darnley?", "test_opinion_colonel")
add_test("What do you think of Sarah Darnley?", "test_opinion_sarah")
add_test("What do you think of Millicent Darnley?", "test_opinion_millicent")
add_test("What do you think of Arthur Coniston?", "test_opinion_arthur")
add_test("What do you think of Sir Redvers Slingsby?", "test_opinion_redvers")
add_test("What do you think of Arnold Billingsgate?", "test_opinion_billingsgate")
add_test("What do you think of Mildred Goodbody?", "test_opinion_goodbody")
add_test("What do you think of Norah Bagsby?", "test_opinion_bagsby")
add_test("What do you think of Ronald Mellors?", "test_opinion_mellors")
add_test("What did the Colonel think of Arthur?", "test_colonel_opinion_arthur")
add_test("Tell me about the ginger cat.", "test_opinion_ginger_cat")
add_test("What do you think of the Police Constable?", "test_opinion_constable")
add_test("What do you know about the horse?", "test_horse")
add_test("Tell me about the Daimler.", "test_daimler")
add_test("Tell me about the police car.", "test_police_car")
add_test("What do you know about the flat-footed bootprints?", "test_flatfooted")
add_test("What do you know about the hobnailed bootprints?", "test_hobnailed")
add_test("What do you know about the slipper prints?", "test_slipper_prints")
add_test("What do you know about the men's shoe prints?", "test_mens_shoeprints")
add_test("What do you know about the women's shoe prints?", "test_womens_shoeprints")
add_test("Tell me about the footprints.", "test_footprints")
add_test("What do you know about the pond?", "test_pond")
add_test("Tell me about the pipe in the servants' quarters.", "test_pipe")
add_test("Whose books are these?", "test_bookshelf")
add_test("Tell me about the correspondence and photographs.", "test_correspondence")
add_test("What do you know about about the cheroot butt found in the pond?", "test_cheroot_pond")
add_test("Tell me about the suit found in the servants' quarters.", "test_suit")
add_test("Why is their furniture stacked in the hall?", "test_stacked_furniture")
add_test("Why is the kitchen passage blocked?", "test_kitchen_passage")
add_test("Why is Sir Redvers not staying in the west guest room?", "test_west_guest_room")
add_test("What about the Schubert sheet music on the upstairs piano?", "test_schubert")
add_test("Who played duets on the piano?", "test_piano_duets")
add_test("Who played Chopin on the piano?", "test_piano_chopin")
add_test("Who played records in the morning room?", "test_records")
add_test("Who had drinks in the study?", "test_study_drinks")
add_test("Who played billiards after dinner?", "test_billiard_glasses")
add_test("Whose is the stub in the ashtray?", "test_ashtray")
add_test("Can you corroborate Arthur's alibi?", "test_confirm_arthur")
add_test("Can you corroborate Millicent's alibi?", "test_confirm_millicent")
add_test("Can you corroborate Sarah's alibi?", "test_confirm_sarah")
add_test("Can you corroborate Redvers' alibi?", "test_confirm_redvers")
add_test("Can you corroborate the Servants' alibi?", "test_confirm_servants")
add_test("Can you corroborate Mellors' alibi?", "test_confirm_mellors")
add_test("Who had a motive?", "test_motive")
add_test("Who stands to inherit?", "test_inheritance")
add_test("Was Mellors about to be dismissed?", "test_dismissal")
add_test("Who do you think is the murderer?", "test_who_did_it")
add_test("Were the Colonel and Sarah happy?", "test_marriage")
add_test("Have you considered remarrying?", "test_remarriage")
add_test("When did Arthur and Millicent get engaged?", "test_engagement")
add_test("When did Arthur and Millicent get engaged? (after the letter is found)", "test_engagement_letter")
add_test("How was the study locked?", "test_locked_study")
add_test("What do you know about the broken french window?", "test_broken_window")
add_test("Who threw the stone through the study window?", "test_stone")
add_test("What clues have you found?", "test_evidence")
add_test("Where is the body?", "test_body")
add_test("Was there something going on between Sarah and Mellors?", "test_affair_blocked")
add_test("Was there something going on between Sarah and Mellors? (once handkerchief and cigarettes are found)", "test_affair_unlocked")
add_test("Tell me about the Colonel's finances", "test_money_blocked")
add_test("Tell me about the Colonel's finances (after the newspaper is found)", "test_money_unlocked")
add_test("What do you know about the bangs last night?", "test_bang")
add_test("Did you argue with the colonel? (before the newspaper is found)", "test_argument_blocked")
add_test("Did you argue with the colonel? (after the newspaper is found)", "test_argument_unlocked")
add_test("What do you think of the police investigation?", "test_investigation")
add_test("How did the Colonel die?", "test_cause_of_death")
add_test("When did he die?", "test_time_of_death")
add_test("Tell me about the master bedroom", "test_master_bedroom")
add_test("Tell me about the summer house", "test_summer_house")
add_test("Tell me about the gamekeeper's cottage", "test_gamekeepers_cottage")
add_test("What happened at dinner?", "test_dinner")
add_test("When did you last see/speak with the Colonel?", "test_last_see_colonel")
add_test("What size shoes do you wear?", "test_shoes_wear")
add_test("Did you slam the door?", "test_door_slam")
add_test("Who is Millicent's mother?", "test_millicent_mother")
add_test("Were you in the music room last night?", "test_were_you_in_room")
add_test("Did you see anything suspicious?", "test_suspicious")
add_test("Where is Sarah? (and the other suspects)", "test_where_is_suspect")
add_test("Where is a suspect this suspect knows nothing about?", "test_where_is_unknown")
add_test("Where is something that isn't a suspect?", "test_where_is_non_suspect")
add_test("Where is the butler's pantry? (place names are excluded)", "test_where_is_pantry")
add_test("Where was Arthur? (still the vouch response)", "test_where_was_vouches")
add_test("Where is the suspect themselves? (self answer)", "test_where_is_self")
add_test("Billingsgate knows where everyone is", "test_where_is_butler_knows")
add_test("Did Arthur ask you to open the study door?", "test_arthur_study")
add_test("Tell me about the orchard gate", "test_orchard_gate")
add_test("Was the kitchen door open or locked?", "test_kitchen_door")
add_test("Did anyone come through the pantry?", "test_pantry_passage")
add_test("What time did you go to bed?", "test_bedtime")
add_test("Who found the body?", "test_who_found_body")
add_test("I accuse you! (but don't have all the clues)", "test_premature_accusation")
add_test("I accuse you! (the first time)", "test_first_accusation")
add_test("I accuse you! (subsequent times)", "test_subsequent_accusation")
add_test("Goodbye", "test_goodbye")
add_test("INTERNAL: Test successful accusation response", "test_accuse_success")
add_test("INTERNAL: Test failed accusation response", "test_accuse_fail")
add_test("What do you mean?", "test_clarification")
add_test("Unhandled question falls back to the question wildcard", "test_question_fallback")
add_test("Something nonsensical falls back to the non-question wildcard", "test_wildcard_fallback")

run_tests()
End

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
  End Select

  ' Replace object 9, the pond, with our template suspect.
  objects$(9) = s$ + "|LOC001_BATHROOM|2|100"
End Sub

Sub setup_test()
  r = 1
  state.reset()
  target_suspect("template")
End Sub

Sub reset_flags(flag1$, flag2$, flag3$, flag4$)
  LongString Clear flags%()
  LongString Append flags%(), "|"
  If Len(flag1$) Then state.set_flag(flag1$)
  If Len(flag2$) Then state.set_flag(flag2$)
  If Len(flag3$) Then state.set_flag(flag3$)
  If Len(flag4$) Then state.set_flag(flag4$)
End Sub

' Runs "say <cmd$>" against the template suspect and asserts the printed
' response body matches expected$ exactly.
Sub assert_response(cmd$, expected$, partial%, narration%)
  con_output$ = ""

  Local result% = parse_common("say " + cmd$)
  assert_int_equals(0, result%)

  result% = verb_say()
  assert_int_equals(1, result%)

  If partial% Then
    If narration% Then
      Const wanted$ = expected$
    Else
      ' Speech-first expectations start "[[speech:".
      Const wanted$ = Choice(Left$(expected$, 1) = "[", str.replace$(Mid$(expected$, 9), "]]", ""), "[[speech:" + Chr$(34) + expected$)
    EndIf
    assert_string_equals(wanted$, Left$(con_output$, Len(wanted$)))
  Else
    Const wanted$ = "[[speech:" + str.quote$(expected$) + "]]" + sys.CRLF$
    assert_string_equals(wanted$, con_output$)
  EndIf
End Sub

Sub assert_response_exact_equals(cmd$, expected$)
  con_output$ = ""

  Local result% = parse_common("say " + cmd$)
  assert_int_equals(0, result%)

  result% = verb_say()
  assert_int_equals(1, result%)

  Local expected_len% = Len(expected$), actual_len% = Len(con_output$)
  assert_int_equals(expected_len%, actual_len%)

  Const chunk_size% = 60
  Local i% = 1, n%
  Do While i% <= expected_len%
    n% = Min(chunk_size%, expected_len% - i% + 1)
    assert_string_equals(Mid$(expected$, i%, n%), Mid$(con_output$, i%, n%))
    Inc i%, chunk_size%
  Loop
End Sub

Sub test_greeting()
  assert_response("hello", "greeting response")
  assert_response("hi there", "greeting response")
  assert_response("good morning", "greeting response")
  assert_response("afternoon", "greeting response")
  assert_response("evening", "greeting response")
  assert_response("warm greetings", "greeting response")

  ' Use of time words that shouldn't trigger the greeting
  ' - they are questions about events, not greetings.
  assert_response("Did you see anything this morning?", "unhandled question response")
  assert_response("Did you see anything this afternoon?", "unhandled question response")
  assert_response("Did you see anything this evening?", "unhandled question response")
End Sub

Sub test_who_are_you()
  assert_response("who are you", "who are you response")
  assert_response("Who are you?", "who are you response")
  assert_response("what's your name", "who are you response")
  assert_response("what is your name", "who are you response")
  assert_response("what are you called", "who are you response")
  assert_response("what do they call you", "who are you response")

  ' A real suspect gives their own self-introduction rather than the
  ' generic question fallback.
  target_suspect("arthur")
  assert_response("who are you", "Arthur Coniston, old boy", 1)
  assert_response("what's your name", "Arthur Coniston, old boy", 1)
End Sub

Sub test_who_am_i()
  assert_response("who am I", "who am i response")
  assert_response("Who am I?", "who am i response")
  assert_response("do you know who I am", "who am i response")
  assert_response("what's my name", "who am i response")
  assert_response("what is my name", "who am i response")
  assert_response("do you know my name", "who am i response")

  target_suspect("arthur")
  assert_response("who am I", "The chap they sent to sort this out", 1)
  assert_response("what's my name", "The chap they sent to sort this out", 1)
End Sub

Sub test_weather()
  assert_response("When did it snow?", "weather response")
  assert_response("When did the snow start?", "weather response")
  assert_response("When did the snow end?", "weather response")
  assert_response("When did the snow begin?", "weather response")
  assert_response("When did the snow finish?", "weather response")
  assert_response("When did it start snowing?", "weather response")
  assert_response("When did it stop snowing?", "weather response")
  assert_response("What time did it snow?", "weather response")
  assert_response("What time did the snow start?", "weather response")
  assert_response("Did it snow yesterday?", "weather response")
  assert_response("Did it snow last night?", "weather response")
  assert_response("Did it snow yesterday evening?", "weather response")
  assert_response("Did it snow yesterday afternoon?", "weather response")
  assert_response("Did you see anything suspicious in the snow last night?", "weather response")
  assert_response("it's cold today", "weather response")
  assert_response("bit cold isn't it", "weather response")
  assert_response("what dreadful weather", "weather response")
  assert_response("all this snow", "weather response")
  assert_response("freezing cold out there", "weather response")
  assert_response("some weather we're having", "weather response")

  target_suspect("arthur")
  assert_response("When did it snow?", "Beastly cold, isn't it. It started coming down", 1)
  target_suspect("sarah")
  assert_response("When did it snow?", "Dreadfully cold. It snowed heavily from about the middle of the afternoon", 1)
  target_suspect("millicent")
  assert_response("When did it snow?", "Isn't it awful? It began snowing soon after Arthur and I came in", 1)
  target_suspect("redvers")
  assert_response("When did it snow?", "Damnable. It was coming down when I arrived", 1)
  target_suspect("billingsgate")
  assert_response("When did it snow?", "Bitter, sir, quite bitter. It began to snow a little after 3:00 pm", 1)
  target_suspect("goodbody")
  assert_response("When did it snow?", "Cold enough to freeze the milk, dear. It came down thick", 1)
  target_suspect("bagsby")
  assert_response("When did it snow?", "Ever so cold, sir. It snowed ever so hard", 1)
  target_suspect("mellors")
  assert_response("When did it snow?", "Cold. Came on about three yesterday", 1)
  target_suspect("constable")
  assert_response("When did it snow?", "Bitter, sir. It was lying thick", 1)
End Sub

Sub test_events()
  assert_response("tell me about last night", "events response")
  assert_response("what happened last night", "events response")
  assert_response("describe what happened yesterday", "events response")
  assert_response("walk me through the events of that night", "events response")
  assert_response("run me through the events of the murder", "events response")
  assert_response("Did you see anything last night?", "events response")
  assert_response("Redvers what happened", "events response")
End Sub

Sub test_why_here()
  assert_response("why are you here", "why here response")
  assert_response("why are you visiting", "why here response")
  assert_response("what brings you here", "why here response")

  ' Ask Arthur directly - his own file gives his actual reason (the proposal)
  target_suspect("arthur")
  assert_response("why are you here", "I was down for the weekend to ask the old boy", 1)

  ' Ask Redvers directly - he stonewalls, whether or not the newspaper
  ' clue has been found, since that's a separate gated topic
  target_suspect("redvers")
  assert_response("why are you here", "Business. Damned inconvenient business", 1)

  reset_flags("x_newspaper")
  assert_response("why are you here", "Business. Damned inconvenient business", 1)
End Sub

Sub test_alibi()
  assert_response("alibi", "alibi response")
  assert_response("What's your alibi?", "alibi response")
  assert_response("Give me your alibi", "alibi response")
  assert_response("Do you have an alibi?", "alibi response")
  assert_response("What alibi can you give me?", "alibi response")
  assert_response("What were you doing at the time of the murder?", "alibi response")
  assert_response("Where were you at the time of the murder?", "alibi response")
  assert_response("What did you do yesterday evening?", "alibi response")
  assert_response("Where were you at 10:30?", "alibi response")
  assert_response("Did you sleep well?", "alibi response")
  assert_response("Where were you last night?", "alibi response")
  assert_response("Where were you yesterday evening?", "alibi response")
  assert_response("When did you go to bed?", "alibi response")

  target_suspect("billingsgate")
  assert_response("Where were you at 10:30?", "I was with Mrs. Goodbody and young Norah, in the kitchen", 1)

  target_suspect("goodbody")
  assert_response("Where were you at the time of the murder?", "We was all three together", 1)
End Sub

Sub test_alibi_confirm()
  assert_response("Can anyone confirm your alibi?", "alibi confirm response")
  assert_response("Did anyone see you at 11:30?", "alibi confirm response")
  assert_response("Can anyone corroborate that?", "alibi confirm response")
  assert_response("Is there a witness to confirm it?", "alibi confirm response")
  assert_response("Were you alone the whole time?", "alibi confirm response")
End Sub

Sub test_redvers_sleeping()
  assert_response("Where did Redvers sleep?", "redvers sleeping response")
  assert_response("Where is Slingsby staying?", "redvers sleeping response")
  assert_response("Did Redvers sleep well?", "redvers sleeping response")

  target_suspect("redvers")
  assert_response("Where did Redvers sleep?", "The servants' quarters, damn it.", 1)
  target_suspect("billingsgate")
  assert_response("Where did Redvers sleep?", "In the servants' quarters, sir", 1)
  target_suspect("goodbody")
  assert_response("Where did Redvers sleep?", "In our room, dear", 1)
  target_suspect("bagsby")
  assert_response("Where did Redvers sleep?", "In our room, sir.", 1)
  target_suspect("sarah")
  assert_response("Where did Redvers sleep?", "In the servants' quarters, I'm afraid.", 1)
  target_suspect("millicent")
  assert_response("Where did Redvers sleep?", "The servants' quarters, I think", 1)
  target_suspect("arthur")
  assert_response("Where did Redvers sleep?", "The servants' quarters, poor chap.", 1)
End Sub

Sub test_arthur_sleeping()
  assert_response("Where did Arthur sleep?", "arthur sleeping response")
  assert_response("Where is Coniston staying?", "arthur sleeping response")

  target_suspect("arthur")
  assert_response("Where did Arthur sleep?", "The east guest room, old boy.", 1)
  target_suspect("redvers")
  assert_response("Where did Arthur sleep?", "The young pup has the east guest room.", 1)
  target_suspect("billingsgate")
  assert_response("Where did Arthur sleep?", "Mr. Coniston has the east guest room, sir.", 1)
  target_suspect("goodbody")
  assert_response("Where did Arthur sleep?", "In the east guest room, dear", 1)
  target_suspect("bagsby")
  assert_response("Where did Arthur sleep?", "In the east guest room, sir.", 1)
  target_suspect("sarah")
  assert_response("Where did Arthur sleep?", "In the east guest room, I believe.", 1)
  target_suspect("millicent")
  assert_response("Where did Arthur sleep?", "In the east guest room - the blue one.", 1)

  ' Regressions: "you" still reaches the alibi entry, and "room" alone does not
  ' trigger the sleeping answer.
  target_suspect("template")
  assert_response("Where did you sleep?", "alibi response")
  assert_response("Was Arthur in the music room?", "arthur response")
End Sub

Sub test_slippers()
  assert_response("ask about slippers", "slippers response")
  assert_response("whose slippers are these", "slippers response")
  assert_response("tell me about the slippers", "slippers response")
  assert_response("what do you know about the slippers", "slippers response")
End Sub

Sub test_boots()
  assert_response("ask about the boots", "boots response")
  assert_response("who do these boots belong to", "boots response")
  assert_response("tell me about the muddy boots", "boots response")
  assert_response("whose boots are these", "boots response")
  assert_response("Who owns the muddy boots?", "boots response")
End Sub

Sub test_boots_size()
    assert_response("What size are the muddy boots?", "boots size response")
End Sub

Sub test_knife()
  assert_response("ask about the knife", "knife response")
  assert_response("what about the kitchen knife", "knife response")
  assert_response("tell me about the bloody knife", "knife response")
  assert_response("whose knife is this", "knife response")
End Sub

Sub test_smoking()
  assert_response("cheroot", "smoking response")
  assert_response("cigar", "smoking response")
  assert_response("cigarette", "smoking response")
  assert_response("smoking", "smoking response")
  assert_response("smokes", "smoking response")
  assert_response("Do you smoke cigarettes?", "smoking response")
  assert_response("Did you see anyone smoking by the pond?", "smoking response")
  assert_response("Who smokes a cigar?", "smoking response")
  assert_response("Who smokes cheroots?", "smoking response")
  assert_response("Who in the family smoked?", "smoking response")
  assert_response("Do you smoke?", "smoking response")
  assert_response("Does he smoke?", "smoking response")
End Sub

Sub test_revolver()
  assert_response("revolver", "guns in the house response")
  assert_response("pistol", "guns in the house response")
  assert_response("Tell me about the revolver", "guns in the house response")
  assert_response("Whose revolver is this?", "guns in the house response")
  assert_response("Do you recognise this revolver?", "guns in the house response")
  assert_response("What guns are there in the house?", "guns in the house response")
  assert_response("Does anyone own a shotgun?", "guns in the house response")
  assert_response("Are there any rifles here?", "guns in the house response")
  assert_response("Do you shoot?", "guns in the house response")
End Sub

' Once the pond revolver has been found (x_revolver), asking specifically
' about "revolver" resolves to the more specific gated entry rather than
' the generic fallback - but the broader gun/shotgun/rifle words still
' fall through to the fallback, since only the gated entries' keyword
' line is narrowed to "revolver" alone.
Sub test_revolver_pond_found()
  reset_flags("x_revolver")

  ' Questions specifically about the revolver
  assert_response("revolver", "revolver response given pond revolver")
  assert_response("What do you know about this revolver I found in the pond?", "revolver response given pond revolver")

  ' General gun questions
  assert_response("What guns are there in the house?", "guns in the house response")
End Sub

' Once the gun rack has been examined (x_gunrack), asking specifically
' about "revolver" resolves to that gated entry.
Sub test_revolver_gunrack_examined()
  reset_flags("x_gunrack")

  ' Questions specifically about the revolver
  assert_response("revolver", "revolver response given gun rack")
  assert_response("What do you know about the missing revolver?", "revolver response given gun rack")

  ' General gun questions
  assert_response("What guns are there in the house?", "guns in the house response")
End Sub

' With both x_revolver and x_gunrack set, the most specific ("both") entry
' wins over either single-flag entry, since it appears first in the file
' and find_response%() favours the earliest eligible entry on a tie -
' though here it isn't even a tie, since matching against the mandatory
' entry-selection logic just needs it to be eligible and appear first.
Sub test_revolver_both_found()
  reset_flags("x_revolver", "x_gunrack")

  assert_response("revolver", "revolver response given pond revolver and gun rack")
  assert_response("What do you know about this revolver I found in the pond?", "revolver response given pond revolver and gun rack")
  assert_response("What do you know about the missing revolver?", "revolver response given pond revolver and gun rack")

  ' General gun questions
  assert_response("What guns are there in the house?", "guns in the house response")
End Sub

Sub test_tramp()
  assert_response("tramp", "tramp response")
  assert_response("Who was the tramp?", "tramp response")
  assert_response("tell me about the beggar", "tramp response")
  assert_response("was there a vagrant here?", "tramp response")
  assert_response("what did the tramp do to the statue", "tramp response")
End Sub

Sub test_tramp_suspect()
  assert_response("could the tramp have murdered him", "tramp suspect response")
  assert_response("was the tramp the killer", "tramp suspect response")
  assert_response("is the tramp a suspect", "tramp suspect response")
  assert_response("what did the tramp do to the statue", "tramp response")

  reset_flags("x_gunrack")
  assert_response("could the tramp have murdered him", "tramp suspect response given gun rack")

  target_suspect("billingsgate")
  reset_flags("x_gunrack")
  assert_response("could the tramp have murdered him", "A revolver is missing from the Colonel's own gun rack, sir.", 1)

  ' Without the gun rack clue the ungated answer is used.
  reset_flags("")
  assert_response("could the tramp have murdered him", "I should be very surprised, sir.", 1)
End Sub

Sub test_poacher()
  assert_response("poachers", "poachers response")
  assert_response("poaching", "poachers response")
  assert_response("Was it a poacher?", "poachers response")
  assert_response("Were there poachers about?", "poachers response")
 
  ' Ask Mellors and Millicent directly
  target_suspect("mellors")
  assert_response("Mellors, were there poachers about?", "Not this weather.", 1)
 
  target_suspect("millicent")
  assert_response("Millicent, did you hear poachers?", "I assumed the first bang was a poacher", 1)
End Sub

Sub test_missing_statue()
  assert_response("ask about the missing statue", "missing statue response")
  assert_response("what happened to the missing statue", "missing statue response")
  assert_response("tell me about the statue that's gone", "missing statue response")
  assert_response("where's the fourth statue", "missing statue response")
End Sub

Sub test_statues()
  assert_response("statues", "statues response")
  assert_response("statue", "statues response")
  assert_response("Tell me about the marble statues", "statues response")
  assert_response("Who made the statues round the pond?", "statues response")

  target_suspect("billingsgate")
  assert_response("tell me about the statues", "The Four Seasons, sir - Italian marble", 1)

  target_suspect("sarah")
  assert_response("tell me about the statues", "Italian marble - the Four Seasons", 1)

  target_suspect("mellors")
  assert_response("tell me about the statues", "Four of 'em round the pond", 1)

  target_suspect("bagsby")
  assert_response("tell me about the statues", "I don't go near them, sir", 1)
End Sub

Sub test_gramophone()
  assert_response("ask about the gramophone", "gramophone response")
  assert_response("what about the gramophone", "gramophone response")
  assert_response("tell me about the gramophone", "gramophone response")
  assert_response("was anyone playing the gramophone", "gramophone response")
  assert_response("Tell me about the gramophone in the morning room", "gramophone response")

  ' Test misspelling of "gramophone" as "gramaphone"
  assert_response("tell me about the gramaphone", "gramophone response")
  assert_response("gramaphone", "gramophone response")
  assert_response("that gramaphone record", "gramophone response")
End Sub

Sub test_piano()
  assert_response("ask about the piano", "piano response")
  assert_response("who was playing the piano", "piano response")
  assert_response("tell me about the piano", "piano response")
  assert_response("was the piano being played last night", "piano response")
End Sub

Sub test_ladys_shoes()
  assert_response("ask about the ladys shoes", "ladys shoes response")
  assert_response("whose womens shoes are these", "ladys shoes response")
  assert_response("tell me about the woman's shoes", "ladys shoes response")
  assert_response("who owns these lady's shoes", "ladys shoes response")
End Sub

Sub test_newspaper_blocked()
  assert_response("ask about the newspaper", "newspaper response")
  assert_response("what about the newspaper", "newspaper response")
  assert_response("tell me about the newspaper", "newspaper response")
  assert_response("did you read the newspaper", "newspaper response")

  ' With the "x_newspaper" flag unset, all three suspects who hold gated
  ' knowledge of the mining-shares collapse must fall back to their
  ' evasive, unconditional entry rather than leaking the collapse/motive
  ' detail early.
  target_suspect("redvers")
  assert_response("did you read the newspaper", "Can't say I've had much leisure for reading", 1)

  target_suspect("arthur")
  assert_response("did you read the newspaper", "Can't say I get much further than the sporting pages", 1)

  target_suspect("sarah")
  assert_response("did you read the newspaper", "I really couldn't say - Sebastian read the paper over breakfast, not I.", 1)
End Sub

Sub test_newspaper_unlocked()
  reset_flags("x_newspaper") ' Player has found and examined newspaper

  assert_response("ask about the newspaper", "newspaper response given newspaper found")
  assert_response("what about the newspaper", "newspaper response given newspaper found")
  assert_response("tell me about the newspaper", "newspaper response given newspaper found")
  assert_response("did you read the newspaper", "newspaper response given newspaper found")

  ' Once the "x_newspaper" flag is set the same keywords against the same three
  ' suspects should give the more revealing entry.
  target_suspect("redvers")
  assert_response("did you read the newspaper", "[[reset:He stiffens slightly", 1)

  target_suspect("arthur")
  assert_response("did you read the newspaper", "I heard that old Slingsby had plunged into mining shares", 1)

  target_suspect("sarah")
  assert_response("did you read the newspaper", "[[reset:She hesitates, choosing her words", 1)
End Sub

Sub test_letter()
  assert_response("ask about the letter", "letter response")
  assert_response("what about the unfinished letter", "letter response")
  assert_response("tell me about the letter on the desk", "letter response")
  assert_response("who was the letter addressed to", "letter response")
End Sub

Sub test_keys()
  assert_response("key", "key response")
  assert_response("who had the keys to the study", "key response")
  assert_response("did billingsgate have keys", "key response")
  assert_response("whose key was in the lock", "key response")

  ' The locked-study topic must still win when asking how it was locked
  assert_response("how was the study locked", "locked study response")

  target_suspect("billingsgate")
  assert_response("tell me about the keys", "The Colonel kept the study keys on his person, sir", 1)

  target_suspect("arthur")
  assert_response("tell me about the keys", "Billingsgate has a set of his own", 1)
End Sub

Sub test_handkerchief()
  assert_response("ask about the handkerchief", "handkerchief response")
  assert_response("whose handkerchief is this", "handkerchief response")
  assert_response("tell me about the handkerchief", "handkerchief response")
  assert_response("who dropped this handkerchief", "handkerchief response")
  assert_response("who dropped this hankerchief", "handkerchief response")
  assert_response("who dropped this hanky", "handkerchief response")
  assert_response("who dropped these handkerchiefs", "handkerchief response")
  assert_response("who dropped these hankerchiefs", "handkerchief response")
  assert_response("who dropped these hankys", "handkerchief response")

  ' Both objects examined: the template gives its cross-referencing answer,
  ' but either flag on its own is not enough.
  reset_flags("x_handkerchief")
  assert_response("whose handkerchief is this", "handkerchief response")
  reset_flags("x_perfume")
  assert_response("whose handkerchief is this", "handkerchief response")
  reset_flags("x_handkerchief", "x_perfume")
  assert_response("whose handkerchief is this", "handkerchief response given handkerchief and perfume")

  ' Sarah is certain until both objects have been found, then she hedges.
  reset_flags("")
  target_suspect("sarah")
  assert_response("whose handkerchief is this", "You found it in the summer house?", 1)
  reset_flags("x_handkerchief")
  assert_response("whose handkerchief is this", "You found it in the summer house?", 1)
  reset_flags("x_perfume")
  assert_response("whose handkerchief is this", "You found it in the summer house?", 1)
  reset_flags("x_handkerchief", "x_perfume")
  assert_response("whose handkerchief is this", "[[reset:She does not answer at once", 1)
End Sub

Sub test_perfume()
  assert_response("perfume", "perfume response")
  assert_response("scent", "perfume response")
  assert_response("Tell me about the perfume", "perfume response")
  assert_response("Whose scent is this?", "perfume response")
  assert_response("What about the perfume bottle on the dressing table?", "perfume response")

  ' Either flag on its own is not enough to unlock the gated entry.
  reset_flags("x_handkerchief")
  assert_response("Tell me about the perfume", "perfume response")
  reset_flags("x_perfume")
  assert_response("Tell me about the perfume", "perfume response")

  reset_flags("")
  target_suspect("sarah")
  assert_response("tell me about the perfume", "That is mine, Inspector.", 1)

  target_suspect("millicent")
  assert_response("tell me about the perfume", "I don't go into that room", 1)

  target_suspect("bagsby")
  assert_response("tell me about the perfume", "I dust that table, sir", 1)

  target_suspect("goodbody")
  assert_response("tell me about the perfume", "Upstairs business, dear.", 1)

  target_suspect("billingsgate")
  assert_response("tell me about the perfume", "The ladies' toilet articles", 1)

  target_suspect("arthur")
  assert_response("tell me about the perfume", "Scent, old boy?", 1)

  target_suspect("redvers")
  assert_response("tell me about the perfume", "Scent? I've no use for it", 1)

  target_suspect("mellors")
  assert_response("tell me about the perfume", "Do I look like I'd know anything about scent?", 1)

  target_suspect("chester")
  assert_response("tell me about the perfume", "[[reset:The cat sniffs the air", 1)

  target_suspect("constable")
  assert_response("tell me about the perfume", "Not much I can say to that", 1)
End Sub

Sub test_perfume_both()
  reset_flags("x_handkerchief", "x_perfume")
  assert_response("perfume", "perfume response given handkerchief and perfume")
  assert_response("scent", "perfume response given handkerchief and perfume")
  assert_response("Whose scent is this?", "perfume response given handkerchief and perfume")

  target_suspect("sarah")
  assert_response("tell me about the perfume", "It is my scent, yes.", 1)

  target_suspect("millicent")
  assert_response("tell me about the perfume", "I couldn't swear that a handkerchief smelt", 1)

  target_suspect("bagsby")
  assert_response("tell me about the perfume", "It's Mrs. Sarah's, sir", 1)

  target_suspect("goodbody")
  assert_response("tell me about the perfume", "Scent, dear?", 1)

  target_suspect("billingsgate")
  assert_response("tell me about the perfume", "It is not my place to comment on the ladies' toilet articles", 1)

  target_suspect("arthur")
  assert_response("tell me about the perfume", "Same scent, you say?", 1)

  target_suspect("redvers")
  assert_response("tell me about the perfume", "Same scent? Damned if I could tell you.", 1)

  target_suspect("mellors")
  assert_response("tell me about the perfume", "Don't know anything about scent", 1)
End Sub

Sub test_opinion_colonel()
  assert_response("colonel", "colonel darnley opinion response")
  assert_response("sebastian", "colonel darnley opinion response")
  assert_response("Mr. Darnley", "colonel darnley opinion response")
  assert_response("darnley", "colonel darnley opinion response")
  assert_response("What did you think of Colonel Darnley?", "colonel darnley opinion response")
  assert_response("What was the Colonel like", "colonel darnley opinion response")
  assert_response("Tell me about Colonel Darnley", "colonel darnley opinion response")
  assert_response("What did you make of Sebastian Darnley", "colonel darnley opinion response")
  assert_response("What was the victim like?", "colonel darnley opinion response")

  target_suspect("millicent")
  assert_response("What did you think of your father?", "Daddy was a tyrant", 1)

  target_suspect("sarah")
  assert_response("What did you think of your husband?", "He was somewhat strict", 1)
End Sub

Sub test_opinion_sarah()
  assert_response("sarah", "sarah response")
  assert_response("sarah darnley", "sarah response")
  assert_response("Mrs. Darnley", "sarah response")
  assert_response("what do you think of sarah", "sarah response")
  assert_response("what do you make of sarah", "sarah response")
  assert_response("tell me about sarah", "sarah response")
  assert_response("what's sarah like", "sarah response")
  assert_response("your impression of sarah", "sarah response")
  assert_response("how do you get on with sarah", "sarah response")
  assert_response("What do you think of Sarah Darnley?", "sarah response")
  assert_response("What does Sarah Darnley think of Arthur?", "sarah response")

  target_suspect("sarah")
  assert_response("What did the Colonel think of you?", "He was somewhat strict", 1)

  target_suspect("millicent")
  assert_response("What do you think of your mother?", "We got on well enough", 1)
End Sub

Sub test_opinion_millicent()
  assert_response("millicent", "millicent response")
  assert_response("millicent darnley", "millicent response")
  assert_response("Miss Darnley", "millicent response")
  assert_response("what do you think of millicent", "millicent response")
  assert_response("what do you make of millicent", "millicent response")
  assert_response("tell me about millicent", "millicent response")
  assert_response("what's millicent like", "millicent response")
  assert_response("your impression of millicent", "millicent response")
  assert_response("how do you get on with millicent", "millicent response")
  assert_response("What do you think of Millicent Darnley?", "millicent response")

  target_suspect("sarah")
  assert_response("What do you think of your daughter?", "Her father spoiled her", 1)
End Sub

Sub test_opinion_arthur()
  assert_response("What do you think of Arthur Coniston?", "arthur response")
  assert_response("what do you make of arthur coniston", "arthur response")
  assert_response("tell me about arthur coniston", "arthur response")
  assert_response("what's arthur coniston like", "arthur response")
  assert_response("your impression of arthur coniston", "arthur response")
  assert_response("how do you get on with arthur coniston", "arthur response")
End Sub

Sub test_opinion_redvers()
  assert_response("what do you think of redvers slingsby", "redvers response")
  assert_response("what do you make of redvers slingsby", "redvers response")
  assert_response("tell me about redvers slingsby", "redvers response")
  assert_response("what's redvers slingsby like", "redvers response")
  assert_response("your impression of redvers slingsby", "redvers response")
  assert_response("how do you get on with redvers slingsby", "redvers response")

  ' Ask Millicent about Redvers.
  ' - the presence of "you" in the input will cause "millicent" to be added to the subject words
  target_suspect("millicent")
  assert_response("Millicent, what do you think about sir redvers?", "I didn't know him before last night.")
End Sub

Sub test_opinion_billingsgate()
  assert_response("what do you think of arnold billingsgate", "arnold response")
  assert_response("what do you make of arnold billingsgate", "arnold response")
  assert_response("tell me about arnold billingsgate", "arnold response")
  assert_response("what's arnold billingsgate like", "arnold response")
  assert_response("your impression of arnold billingsgate", "arnold response")
  assert_response("how do you get on with arnold billingsgate", "arnold response")
End Sub

Sub test_opinion_goodbody()
  assert_response("what do you think of mildred goodbody", "mildred response")
  assert_response("what do you make of mildred goodbody", "mildred response")
  assert_response("tell me about mildred goodbody", "mildred response")
  assert_response("what's mildred goodbody like", "mildred response")
  assert_response("your impression of mildred goodbody", "mildred response")
  assert_response("how do you get on with mildred goodbody", "mildred response")
End Sub

Sub test_opinion_bagsby()
  assert_response("what do you think of norah bagsby", "norah response")
  assert_response("what do you make of norah bagsby", "norah response")
  assert_response("tell me about norah bagsby", "norah response")
  assert_response("what's norah bagsby like", "norah response")
  assert_response("your impression of norah bagsby", "norah response")
  assert_response("how do you get on with norah bagsby", "norah response")
End Sub

Sub test_opinion_mellors()
  assert_response("what do you think of ronald mellors", "mellors response")
  assert_response("what do you make of ronald mellors", "mellors response")
  assert_response("tell me about ronald mellors", "mellors response")
  assert_response("what's ronald mellors like", "mellors response")
  assert_response("your impression of ronald mellors", "mellors response")
  assert_response("how do you get on with ronald mellors", "mellors response")
End Sub

Sub test_colonel_opinion_arthur()
  assert_response("What did the Colonel think of Arthur?", "colonel opinion of arthur response")
  assert_response("Did Mr Darnley like Arthur?", "colonel opinion of arthur response")
  assert_response("What was the Colonel's opinion of Arthur Coniston?", "colonel opinion of arthur response")
  assert_response("Did Sebastian approve of Arthur?", "colonel opinion of arthur response")
  assert_response("What was Darnley's impression of Arthur?", "colonel opinion of arthur response")
  assert_response("Did the deceased trust Arthur?", "colonel opinion of arthur response")
  assert_response("Did the Colonel approve of Arthur marrying Millicent?", "colonel opinion of arthur response")
  assert_response("Did the Colonel and Arthur get along?", "colonel opinion of arthur response")
  assert_response("Were the Colonel and Arthur friends?", "colonel opinion of arthur response")
  assert_response("Were the Colonel and Arthur friendly?", "colonel opinion of arthur response")

  target_suspect("sarah")
  assert_response("What did your husband think of Arthur?", "I couldn't tell you what Sebastian thought of him", 1)

  target_suspect("millicent")
  assert_response("What did your father think of Arthur?", "He must have thought well enough of him", 1)

  ' Arthur answers about himself, including the "you" form.
  target_suspect("arthur")
  assert_response("What did the Colonel think of Arthur?", "Decent old buffer.", 1)
  assert_response("What did the Colonel think of you?", "Decent old buffer.", 1)

  target_suspect("redvers")
  assert_response("What did the Colonel think of Arthur?", "No idea. Darnley never mentioned the fellow", 1)

  target_suspect("billingsgate")
  assert_response("What did the Colonel think of Arthur?", "It is not my place to say what the master thought", 1)

  target_suspect("goodbody")
  assert_response("What did the Colonel think of Arthur?", "He can't have thought badly of him, dear", 1)

  target_suspect("bagsby")
  assert_response("What did the Colonel think of Arthur?", "He must've liked him, sir", 1)

  target_suspect("mellors")
  assert_response("What did the Colonel think of Arthur?", "Never saw the two of them together.", 1)

  target_suspect("constable")
  assert_response("What did the Colonel think of Arthur?", "Never met the Colonel, sir", 1)

  target_suspect("chester")
  assert_response("What did the Colonel think of Arthur?", "[[reset:The cat's ears flick at the question", 1)
End Sub

Sub test_opinion_ginger_cat()
  assert_response("cat", "chester cat response")
  assert_response("Tell me about the ginger cat", "chester cat response")
End Sub

Sub test_opinion_constable()
  assert_response("What do you think of the police constable?", "police constable response")
  assert_response("What do you make of the officer at the gate?", "police constable response")
  assert_response("What do you make of Pegg?", "police constable response")
  assert_response("Tell me about the constable.", "police constable response")
  assert_response("What's the policeman like?", "police constable response")
  assert_response("Your impression of the officer.", "police constable response")
  assert_response("How do you get on with the constable?", "police constable response")

  ' Ask the Police Constable about himself directly
  target_suspect("constable")
  assert_response("What do you make of yourself, constable?", "Me, sir? Not much to tell", 1)
  assert_response("How long have you been on duty here?", "Me, sir? Not much to tell", 1)
  assert_response("Were you posted here at the gate?", "Me, sir? Not much to tell", 1)
  assert_response("What are your orders at the drive?", "Me, sir? Not much to tell", 1)
End Sub

Sub test_daimler()
  assert_response("daimler", "daimler response")
  assert_response("motor car", "daimler response")
  assert_response("Tell me about the daimler", "daimler response")
  assert_response("What do you know about the family car?", "daimler response")
  assert_response("What about the saloon in the garage?", "daimler response")
End Sub

Sub test_police_car()
  assert_response("police car", "police car response")
  assert_response("Tell me about the police car", "police car response")
  assert_response("What is that police saloon doing on the drive?", "police car response")
  assert_response("Whose police car is that?", "police car response")

  ' Ask the Police Constable directly - his own file confirms it's the
  ' detective's car, not a station vehicle, and that he arrived by bicycle
  target_suspect("constable")
  assert_response("Is this your police car?", "That's yours, sir", 1)
End Sub

Sub test_horse()
  assert_response("horse", "horse response")
  assert_response("bay hunter", "horse response")
  assert_response("Tell me about the horse", "horse response")
  assert_response("What do you know about the horse?", "horse response")
  assert_response("Ask about the Colonel's bay hunter", "horse response")
End Sub

Sub test_flatfooted()
  assert_response("ask about flatfooted bootprints", "flatfooted bootprints response")
  assert_response("tell me about the flat-footed marks", "flatfooted bootprints response")
  assert_response("tell me about the flat footed prints", "flatfooted bootprints response")
  assert_response("what about those odd bootprints", "flatfooted bootprints response")
End Sub

Sub test_hobnailed()
  assert_response("Ask about hobnailed bootprints", "hobnailed bootprints response")
  assert_response("What about the hobnailed marks", "hobnailed bootprints response")
  assert_response("Tell me about the hobnailed boot tracks", "hobnailed bootprints response")
  assert_response("Tell me about the hob-nailed boot-prints", "hobnailed bootprints response")
End Sub

Sub test_slipper_prints()
  assert_response("ask about slipper prints", "slipper prints response")
  assert_response("what about the slipper tracks", "slipper prints response")
  assert_response("tell me about those slipper marks", "slipper prints response")
End Sub

Sub test_mens_shoeprints()
  assert_response("ask about mens shoe prints", "mens shoeprints response")
  assert_response("what about the men's shoe tracks", "mens shoeprints response")
  assert_response("whose men's shoe prints are these", "mens shoeprints response")
End Sub

Sub test_womens_shoeprints()
  assert_response("ask about womens shoe prints", "womens shoeprints response")
  assert_response("what about the women's shoe tracks", "womens shoeprints response")
  assert_response("whose women's footprints are these", "womens shoeprints response")
End Sub

Sub test_footprints()
  assert_response("Tell me about the footprints", "footprints response")
  assert_response("Tell me about the foot prints", "footprints response")
  assert_response("Tell me about the foot-prints", "footprints response")
  assert_response("Tell me about the footprints in the snow", "footprints response")
  assert_response("Tell me about the foot prints in the snow", "footprints response")
  assert_response("Tell me about the prints", "footprints response")
  assert_response("Tell me about the prints in the snow", "footprints response")
  assert_response("Tell me about the bootprints", "footprints response")
  assert_response("What about the bootprints?", "footprints response")
  assert_response("What about the boot-prints?", "footprints response")
  assert_response("What about the boot tracks?", "footprints response")
  assert_response("Tell me about the shoeprints", "footprints response")
  assert_response("Tell me about the shoe prints", "footprints response")
  assert_response("What about the shoe-prints?", "footprints response")
  assert_response("What about the shoe tracks?", "footprints response")

  ' Test singular forms of footprint terms.
  assert_response("footprint", "footprints response")
  assert_response("bootprint", "footprints response")
  assert_response("shoeprint", "footprints response")
  assert_response("foot print", "footprints response")
  assert_response("boot print", "footprints response")
  assert_response("shoe print", "footprints response")
  assert_response("foot-print", "footprints response")
  assert_response("boot-print", "footprints response")
  assert_response("shoe-print", "footprints response")
End Sub

Sub test_pond()
  assert_response("pond", "pond response")
  assert_response("Tell me about the ornamental pond", "pond response")
  assert_response("What about the pond?", "pond response")
End Sub

Sub test_cheroot_pond()
  assert_response("ask about the cheroot in the pond", "cheroot in the pond response")
  assert_response("what about the cigar end found in the pond", "cheroot in the pond response")
  assert_response("tell me about the cheroot found in the pond", "cheroot in the pond response")
End Sub

Sub test_pipe()
  assert_response("pipe", "pipe response")
  assert_response("ask about the pipe", "pipe response")
  assert_response("whose pipe is this", "pipe response")
  assert_response("tell me about the pipe in the servants' quarters", "pipe response")
End Sub

Sub test_bookshelf()
  assert_response("bookshelf", "bookshelf response")
  assert_response("books", "bookshelf response")
  assert_response("Tell me about the bookshelf", "bookshelf response")
  assert_response("Whose books are these?", "bookshelf response")
End Sub

Sub test_correspondence()
  assert_response("correspondence", "correspondence response")
  assert_response("photographs", "correspondence response")
  assert_response("Tell me about the correspondence and photographs", "correspondence response")
  assert_response("Whose letters are these that I found in the servants' quarters?", "correspondence response")
End Sub

Sub test_suit()
  assert_response("suit", "suit response")
  assert_response("country-suit", "suit response")
  assert_response("countrysuit", "suit response")
  assert_response("Ask about the suit in the servants' quarters", "suit response")
  assert_response("What about the suit I found in the servants' quarters", "suit response")
  assert_response("Tell me about the suit found in the servants' quarters", "suit response")
End Sub

Sub test_stacked_furniture()
  assert_response("stacked furniture", "stacked furniture response")
  assert_response("Tell me about the stacked furtniture in the hall", "stacked furniture response")
  assert_response("Why is their furniture stacked in the hall?", "stacked furniture response")
End Sub

Sub test_kitchen_passage()
  assert_response("kitchen passage", "kitchen passage response")
  assert_response("blocked door", "kitchen passage response")
  assert_response("Why is the kitchen passage blocked?", "kitchen passage response")
End Sub

Sub test_west_guest_room()
  assert_response("spare room", "west guest room response")
  assert_response("west guest room", "west guest room response")
  assert_response("Why is Sir Redvers not staying in the west guest room?", "west guest room response")
End Sub

Sub test_schubert()
  assert_response("schubert", "schubert response")
  assert_response("What about the Schubert sheet music on the upstairs piano?", "schubert response")
  assert_response("What is the schubert on the piano?", "schubert response")

  target_suspect("sarah")
  assert_response("What about the Schubert sheet music on the upstairs piano?", "Schubert? I played Chopin, Inspector", 1)
End Sub

Sub test_piano_duets()
  assert_response("duets", "wildcard response")
  assert_response("Who played duets on the piano?", "piano response")

  target_suspect("sarah")
  assert_response("duets", "I'm not sure what you'd have me say to that", 1)

  target_suspect("millicent")
  assert_response("duets", "Which piano?", 1)

  target_suspect("arthur")
  assert_response("duets", "After dinner Millicent and I played duets on the piano", 1)
End Sub

Sub test_piano_chopin()
  assert_response("Chopin", "chopin response")
  assert_response("nocturne", "chopin response")
  assert_response("Who likes Chopin?", "chopin response")
  assert_response("Who played Chopin on the piano?", "piano response")

  target_suspect("sarah")
  assert_response("Chopin", "If you mean the morning room piano", 1)
  assert_response("nocturne", "If you mean the morning room piano", 1)

  target_suspect("millicent")
  assert_response("Chopin", "Which piano?", 1)

  target_suspect("arthur")
  assert_response("Chopin", "When I went to bed", 1)

  target_suspect("redvers")
  assert_response("Chopin", "Chopin? I'm no judge of music", 1)
  target_suspect("billingsgate")
  assert_response("Chopin", "I heard no music last night, sir", 1)
  target_suspect("goodbody")
  assert_response("Chopin", "Music, dear?", 1)
  target_suspect("bagsby")
  assert_response("Chopin", "I never heard any music, sir", 1)
  target_suspect("mellors")
  assert_response("Chopin", "Never heard it", 1)
  target_suspect("chester")
  assert_response("Chopin", "[[reset:The cat's ears twitch at the word", 1)
End Sub

Sub test_records()
  assert_response("record", "gramophone response")
  assert_response("records", "gramophone response")
  assert_response("Who played records in the morning room?", "gramophone response")

  target_suspect("sarah")
  assert_response("records", "The gramophone?", 1)

  target_suspect("millicent")
  assert_response("records", "We have a gramophone in the morning room.", 1)

  target_suspect("arthur")
  assert_response("records", "When I went to bed at 11:00", 1)

  target_suspect("redvers")
  assert_response("records", "The Darnleys have a gramophone", 1)
End Sub

Sub test_study_drinks()
  assert_response("Did the Colonel drink?", "study drinks response")
  assert_response("tantalus", "study drinks response")
  assert_response("Tell me about the decanter", "study drinks response")
  assert_response("Tell me about the tantalus", "study drinks response")
  assert_response("What about the decanters?", "study drinks response")
  assert_response("Whose is this port glass?", "study drinks response")
  assert_response("Who drank the brandy?", "study drinks response")
  assert_response("Who had drinks in the study?", "study drinks response")
  assert_response("Had the Colonel been drinking?", "study drinks response")
  assert_response("Was he drunk?", "study drinks response")
  assert_response("Did he drink much last night?", "study drinks response")

  target_suspect("billingsgate")
  assert_response("Did the Colonel drink?", "The Colonel took a glass of port of an evening", 1)

  target_suspect("sarah")
  assert_response("Did the Colonel drink?", "Sebastian liked a glass of port", 1)

  target_suspect("arthur")
  assert_response("Did the Colonel drink?", "Port in the billiard room, same as everyone.", 1)
End Sub

Sub test_billiard_glasses()
  assert_response("billiards", "billiard room response")
  assert_response("Who played billiards after dinner?", "billiard room response")
  assert_response("What was the conversation in the billiard room?", "billiard room response")
  assert_response("Who left the port glasses on the bookcase?", "billiard room response")

  target_suspect("billingsgate")
  assert_response("Who played billiards after dinner?", "I served port to the gentlemen in the billiard room", 1)

  target_suspect("millicent")
  assert_response("Who played billiards after dinner?", "The gentlemen went off to billiards after dinner", 1)

  target_suspect("sarah")
  assert_response("Who played billiards after dinner?", "The gentlemen went off to billiards over their port", 1)

  target_suspect("arthur")
  assert_response("Who played billiards after dinner?", "We had a frame or two after dinner", 1)

  target_suspect("redvers")
  assert_response("Who played billiards after dinner?", "A game of billiards and some port.", 1)

  target_suspect("goodbody")
  assert_response("Who played billiards after dinner?", "Mr. B. took the port through to the billiard room", 1)

  target_suspect("bagsby")
  assert_response("Who played billiards after dinner?", "The master, Sir Redvers and Mr. Coniston had their port", 1)
End Sub

Sub test_ashtray()
  assert_response("ashtray", "ashtray response")
  assert_response("brass ashtray", "ashtray response")
  assert_response("Tell me about the ashtray", "ashtray response")
  assert_response("Tell me about the cigar stub in the ashtray", "ashtray response")
  assert_response("Tell me about the cheroot stub in the ashtray", "ashtray response")
  assert_response("Whose is the stub in the ashtray?", "ashtray response")

  target_suspect("arthur")
  assert_response("Whose is the stub in the ashtray?", "The brass one in the music room?", 1)

  target_suspect("redvers")
  assert_response("Whose is the stub in the ashtray?", "I smoke my pipe and the occasional Havana.", 1)
End Sub

Sub test_confirm_arthur()
  assert_response("confirm arthur", "vouch for arthur response")
  assert_response("Can you corroborate Arthur's alibi?", "vouch for arthur response")
  assert_response("Was Arthur with you?", "vouch for arthur response")
  assert_response("Can you vouch for Coniston?", "vouch for arthur response")
  assert_response("Where was Arthur yesterday evening?", "vouch for arthur response")
  assert_response("Where was Arthur last night?", "vouch for arthur response")
End Sub

Sub test_confirm_millicent()
  assert_response("confirm millicent", "vouch for millicent response")
  assert_response("Can you corroborate Millicent's alibi?", "vouch for millicent response")
  assert_response("Was Millicent with you?", "vouch for millicent response")
  assert_response("Can you vouch for Millicent?", "vouch for millicent response")
  assert_response("Where was Millicent yesterday evening?", "vouch for millicent response")
  assert_response("Where was Millicent last night?", "vouch for millicent response")

  target_suspect("sarah")
  assert_response("Can you vouch for your daughter?", "I saw Millicent only briefly", 1)
End Sub

Sub test_confirm_sarah()
  assert_response("confirm sarah", "vouch for sarah response")
  assert_response("Can you corroborate Sarah's alibi?", "vouch for sarah response")
  assert_response("Was Sarah with you?", "vouch for sarah response")
  assert_response("Can you vouch for Sarah?", "vouch for sarah response")
  assert_response("Who was Sarah with in the Morning Room?", "vouch for sarah response")
  assert_response("Where was Sarah yesterday evening?", "vouch for sarah response")
  assert_response("Where was Sarah last night?", "vouch for sarah response")

  target_suspect("millicent")
  assert_response("Can you vouch for your mother?", "I fell asleep listening to her playing", 1)

  ' With no flags set, Mellors' corroboration of Sarah falls to the unconditional entry
  target_suspect("mellors")
  assert_response("confirm sarah", "Don't know anything about Mrs. Darnley's evening.", 1)

  ' Once both gating flags are set, the more specific (still evasive) entry wins
  target_suspect("mellors")
  reset_flags("x_handkerchief", "x_cigarette_ends_gc")
  assert_response("confirm sarah", "[[reset:Something flickers behind his flat stare.]]", 1)
End Sub

Sub test_confirm_redvers()
  assert_response("confirm redvers", "vouch for redvers response")
  assert_response("Can you corroborate Redvers' alibi?", "vouch for redvers response")
  assert_response("Was Redvers with you?", "vouch for redvers response")
  assert_response("Can you vouch for Slingsby?", "vouch for redvers response")
  assert_response("Where was Sir Redvers yesterday evening?", "vouch for redvers response")
  assert_response("Where was Slingsby last night?", "vouch for redvers response")
End Sub

Sub test_confirm_servants()
  assert_response("confirm servants", "vouch for servants response")
  assert_response("Can you corroborate the Servants' alibi?", "vouch for servants response")
  assert_response("Was Billingsgate with you?", "vouch for servants response")
  assert_response("Can you vouch for Norah?", "vouch for servants response")
  assert_response("Where was the cook yesterday evening?", "vouch for servants response")
  assert_response("Where was the butler last night?", "vouch for servants response")
  assert_response("Where was the maid last night?", "vouch for servants response")
End Sub

Sub test_confirm_mellors()
  assert_response("confirm mellors", "vouch for mellors response")
  assert_response("Can you corroborate Mellors' alibi?", "vouch for mellors response")
  assert_response("Was Ronald with you?", "vouch for mellors response")
  assert_response("Can you vouch for the Gamekeeper?", "vouch for mellors response")
  assert_response("Can you vouch for the Game keeper?", "vouch for mellors response")
  assert_response("Can you vouch for the Game-keeper?", "vouch for mellors response")
  assert_response("Where was Mellors yesterday evening?", "vouch for mellors response")
  assert_response("Where was Mellors last night?", "vouch for mellors response")
End Sub

Sub test_motive()
  assert_response("motive", "motive response")
  assert_response("Who had a motive?", "motive response")
  assert_response("why would someone murder him", "motive response")
  assert_response("why would anyone want him dead", "motive response")
  assert_response("what reason would someone have", "motive response")
  assert_response("what would be the motive", "motive response")
End Sub

Sub test_inheritance()
  assert_response("inheritance", "inheritance response")
  assert_response("Who stands to inherit?", "inheritance response")
  assert_response("What happens to the inheritance?", "inheritance response")
  assert_response("Who inherits the estate?", "inheritance response")
  assert_response("What did he leave in his will?", "inheritance response")
  assert_response("Tell me about the will?", "inheritance response")
  assert_response("Who gets his money?", "inheritance response")

  target_suspect("billingsgate")
  assert_response("who stands to inherit", "There is a will, sir, drawn up through the family's solicitors.", 1)
End Sub

Sub test_dismissal()
  assert_response("Was Mellors about to be dismissed?", "mellors' dismissal response")
  assert_response("Tell me about Mellors warning letter", "mellors' dismissal response")
  assert_response("Was Mellors given notice", "mellors' dismissal response")
  assert_response("Was Mellors going to be fired", "mellors' dismissal response")
  assert_response("Was Mellors going to be sacked", "mellors' dismissal response")
  assert_response("Was Mellors job in danger", "mellors' dismissal response")
  assert_response("Was Mellors position at risk", "mellors' dismissal response")
  assert_response("Did the colonel give Mellors notice?", "mellors' dismissal response")

  target_suspect("mellors")
  assert_response("Mellors, did the Colonel threaten your position?", "Who told you that? ...", 1)

  target_suspect("sarah")
  assert_response("Did your husband give Mellors notice?", "I heard nothing of any letter.", 1)

  target_suspect("millicent")
  assert_response("Did your father give Mellors notice?", "I only know I told Daddy to get rid of him", 1)
End Sub

Sub test_who_did_it()
  assert_response("who do you think did it?", "who did it response")
  assert_response("who is the murderer?", "who did it response")
  assert_response("who is the killer?", "who did it response")
  assert_response("who would you accuse?", "who did it response")
  assert_response("who do you think murdered colonel darnley?", "who did it response")
  assert_response("who killed him", "who did it response")
  assert_response("who do you suspect", "who did it response")
  assert_response("any idea who did this", "who did it response")
  assert_response("who would want to kill him", "who did it response")
  assert_response("Who do you think shot Mr Darnley?", "who did it response")
End Sub

Sub test_marriage()
  assert_response("Were the colonel and sarah happy?", "colonel's marriage response")
  assert_response("Were they a happy couple?", "colonel's marriage response")
  assert_response("How was the marriage?", "colonel's marriage response")
  assert_response("Did sarah and the colonel get on?", "colonel's marriage response")
  assert_response("Who was the Colonel's friend?", "colonel's marriage response")
  assert_response("Was Mr Darnley a jealous man?", "colonel's marriage response")

  ' "husband" matches for Sarah
  target_suspect("sarah")
  assert_response("Was your husband a jealous man?", "We married two years ago", 1)

  ' "father" and "mother" matches for Millicent
  target_suspect("millicent")
  assert_response("Was your father a jealous man?", "Daddy was thirty years older than Sarah", 1)
  assert_response("Dod your mother and father get on?", "Daddy was thirty years older than Sarah", 1)
End Sub

Sub test_remarriage()
  assert_response("remarriage", "sarah's remarriage response")
  assert_response("remarry", "sarah's remarriage response")
  assert_response("remarrying", "sarah's remarriage response")
  assert_response("marry again", "sarah's remarriage response")
  assert_response("Have you considered remarrying?", "sarah's remarriage response")
End Sub

Sub test_engagement()
  assert_response("tell me about the engagement", "millicent's engagement response")
  assert_response("tell me about millicent's engagement", "millicent's engagement response")
  assert_response("when did they get engaged", "millicent's engagement response")
  assert_response("how did arthur propose to millicent", "millicent's engagement response")

  target_suspect("arthur")
  assert_response("What time did you ask Colonel Darnley for Millicent's hand in marriage?" , "Happiest news of my life, old boy!", 1)

  target_suspect("sarah")
  assert_response("Tell me about your daughter's engagement", "Sebastian only agreed to it yesterday afternoon", 1)

  target_suspect("millicent")
  assert_response("What time did Arthur tell you your father said yes?", "Late yesterday afternoon, before dinner", 1)
End Sub

Sub test_engagement_letter()
  reset_flags("x_letter")
  assert_response("tell me about the engagement", "millicent's engagement given letter response")
  assert_response("when did they get engaged", "millicent's engagement given letter response")

  ' Only Arthur gets a gated variant; others still give their ungated answer.
  target_suspect("arthur")
  assert_response("tell me about the engagement", "I don't know what you're getting at, old boy", 1)

  target_suspect("sarah")
  assert_response("tell me about the engagement", "Sebastian only agreed to it yesterday afternoon", 1)

  target_suspect("millicent")
  assert_response("What time did Arthur tell you your father said yes?", "Late yesterday afternoon, before dinner", 1)
End Sub

Sub test_locked_study()
  assert_response("how was the study locked", "locked study response")
  assert_response("how was the study sealed", "locked study response")
  assert_response("how could someone have gotten into the study", "locked study response")
  assert_response("explain the locked door on the study", "locked study response")
End Sub

Sub test_broken_window()
  assert_response("what do you know about the broken window", "broken window response")
  assert_response("tell me about the smashed glass", "broken window response")
  assert_response("how was the french window broken", "broken window response")
  assert_response("what about the shattered pane", "broken window response")
  assert_response("tell me about the broken glass", "broken window response")
  assert_response("Who broke the glass in the door?", "broken window response")

  ' Billingsgate and Arthur were present at the break-in and give
  ' first-person accounts.
  target_suspect("billingsgate")
  assert_response("tell me about the broken window", "I broke it myself, sir", 1)

  target_suspect("arthur")
  assert_response("tell me about the broken window", "That was me, old boy", 1)
End Sub

Sub test_stone()
  assert_response("stone", "stone response")
  assert_response("rock", "stone response")
  assert_response("Who threw the stone through the study window?", "stone response")
  assert_response("What can you tell me about this stone I found in the study?", "stone response")
End Sub

Sub test_body()
  assert_response("Where is the body?", "body location response")
  assert_response("Where's the body?", "body location response")
  assert_response("Where did you find the body?", "body location response")
  assert_response("Where was the colonel found?", "body location response")
  assert_response("Where is the deceased?", "body location response")

  ' "husband" matches for Sarah
  target_suspect("sarah")
  assert_response("Where is your husband?", "In his study, I'm told", 1)

  ' "father" matches for Millicent
  target_suspect("millicent")
  assert_response("Where is your father?", "In the study, on that dreadful rug.", 1)
End Sub

Sub test_evidence()
  assert_response("what clues have you found", "evidence response")
  assert_response("what have you found so far", "evidence response")
  assert_response("any clues yet", "evidence response")
  assert_response("what's the evidence", "evidence response")
End Sub

' With no flags set, the affair keyword falls to the unconditional entry
' rather than the one gated on "!requires handkerchief cigarettes"
Sub test_affair_blocked()
  assert_response("ask about the affair", "affair response")
  assert_response("was there something going on between sarah and mellors", "affair response")
  assert_response("was sarah having a secret affair with the gamekeeper", "affair response")
  assert_response("Are you having an affair with Mrs Darnley?", "affair response")
  assert_response("Is he your lover?", "affair response")
  assert_response("Does Sarah have a lover?", "affair response")

  target_suspect("millicent")
  assert_response("Does your mother have a lover?", "Goodness, what a thing to ask.", 1)
End Sub

' Once both gating flags are set, the more specific entry wins (it
' appears first in the file and is now eligible)
Sub test_affair_unlocked()
  reset_flags("x_handkerchief", "x_cigarette_ends_gc")

  assert_response("ask about the affair", "affair response given handkerchief and cigarettes")
  assert_response("was there something going on between sarah and mellors", "affair response given handkerchief and cigarettes")
  assert_response("was sarah having a secret affair with the gamekeeper", "affair response given handkerchief and cigarettes")
  assert_response("Are you having an affair with Mrs Darnley?", "affair response given handkerchief and cigarettes")
  assert_response("Is he your lover?", "affair response given handkerchief and cigarettes")
  assert_response("Does Sarah have a lover?", "affair response given handkerchief and cigarettes")

  target_suspect("millicent")
  assert_response("Does your mother have a lover?", "She goes quite still", 1, 1)
End Sub

' With no "x_newspaper" flag set, falls to the unconditional finance entry
Sub test_money_blocked()
  assert_response("tell me about the colonel's finances", "finance response")
  assert_response("tell me about redvers' debts", "finance response")
  assert_response("tell me about redvers' money troubles", "finance response")
  assert_response("tell me about redvers's money troubles", "finance response")
  assert_response("what about slingsby's debts", "finance response")
  assert_response("did redvers lose money", "finance response")
  assert_response("Did Mr Darnley agree to the loan?", "finance response")
  assert_response("How much did you lose?", "finance response")
  assert_response("How much money did you ask for?", "finance response")

  ' "husband" matches for Sarah
  target_suspect("sarah")
  assert_response("Tell me about your husbands finances", "I really couldn't say.", 1)

  ' "father" matches for Millicent
  target_suspect("millicent")
  assert_response("Tell me about your fathers finances", "I really don't know anything about finance.", 1)
End Sub

' Once "x_newspaper" is set, the gated entry wins
Sub test_money_unlocked()
  reset_flags("x_newspaper")

  assert_response("tell me about redvers' debts", "finance response given newspaper and redvers")
  assert_response("tell me about slingsby' debts", "finance response given newspaper and redvers")
  assert_response("tell me about redvers' money troubles", "finance response given newspaper and redvers")
  assert_response("tell me about redvers's money troubles", "finance response given newspaper and redvers")
  assert_response("what about slingsby' debts", "finance response given newspaper and redvers")

  ' Without "redvers" being mentioned, the response should still be the generic finance response
  assert_response("tell me about the colonel's finances", "finance response")

  ' Ask Redvers directly without referencing him by name in the subject.
  target_suspect("redvers")
  assert_response("Redvers, did you have money troubles?", "[[reset:He goes rather grey about the gills.", 1)
  assert_response("How much did you lose?", "[[reset:He goes rather grey about the gills.", 1)

  ' Redvers' finance reveal is not triggered by 'lost' alone.
  assert_response("Have you lost a handkerchief?", "Not mine, obviously.", 1)
  assert_response("Have you lost a cat?", "The cat?", 1)
End Sub

Sub test_bang()
  assert_response("bang", "bang/shot timeline response")
  assert_response("shot", "bang/shot timeline response")
  assert_response("What about the bang?", "bang/shot timeline response")
  assert_response("What about the shot?", "bang/shot timeline response")
  assert_response("What time was the bang?", "bang/shot timeline response")
  assert_response("What time was the shot?", "bang/shot timeline response")
  assert_response("What time did you hear the bang?", "bang/shot timeline response")
  assert_response("What time did you hear the shot?", "bang/shot timeline response")
  assert_response("When did you hear the bang?", "bang/shot timeline response")
  assert_response("When did you hear the shot?", "bang/shot timeline response")
  assert_response("Tell me about the bang?", "bang/shot timeline response")
  assert_response("Tell me about the shot?", "bang/shot timeline response")
  assert_response("Did you hear a bang?", "bang/shot timeline response")
  assert_response("Did you hear the gunshot?", "bang/shot timeline response")
  assert_response("What time exactly did you hear the shot?", "bang/shot timeline response")
  assert_response("Who heard the gunshot?", "bang/shot timeline response")
  assert_response("Where were you when you heard the gunshot?", "bang/shot timeline response")
End Sub

' With no "x_newspaper" flag set, Redvers falls to the unconditional,
' vague argument entry - same as everyone else's generic response
Sub test_argument_blocked()
  assert_response("did you argue with the colonel", "argument with colonel response")
  assert_response("did you have an argument with the colonel", "argument with colonel response")
  assert_response("was there a row with the colonel", "argument with colonel response")
  assert_response("did you quarrel with the colonel", "argument with colonel response")

  ' "husband" matches for Sarah
  target_suspect("sarah")
  assert_response("did you argue with your husband", "I heard raised voices from the study", 1)

  ' "father" matches for Millicent
  target_suspect("millicent")
  assert_response("did you argue with your father", "Not that I heard", 1)

  ' Ask Redvers directly without the newspaper flag - he stonewalls
  target_suspect("redvers")
  assert_response("did you argue with the colonel", "Argue? Good God, no.", 1)
  assert_response("did you have an argument with the colonel", "Argue? Good God, no.", 1)
End Sub

' Once "x_newspaper" is set, Redvers' gated entry wins and he admits the
' substance of the argument (still stopping short of a confession)
Sub test_argument_unlocked()
  reset_flags("x_newspaper")
  assert_response("did you argue with the colonel", "argument with colonel given newspaper response")
  assert_response("did you have an argument with the colonel", "argument with colonel given newspaper response")
  assert_response("was there a row with the colonel", "argument with colonel given newspaper response")
  assert_response("did you quarrel with the colonel", "argument with colonel given newspaper response")

  target_suspect("redvers")
  assert_response("did you argue with the colonel", "[[reset:He exhales slowly, some of the bluster gone out of him.", 1)
  assert_response("did you have an argument with the colonel", "[[reset:He exhales slowly, some of the bluster gone out of him.", 1)
End Sub

Sub test_investigation()
  assert_response("what do you think of the police investigation", "investigation response")
  assert_response("what do you think of the police being here", "investigation response")
  assert_response("how do you feel about the police investigation", "investigation response")
End Sub

Sub test_cause_of_death()
  assert_response("bullet", "cause of death response")
  assert_response("wound", "cause of death response")
  assert_response("How did he die?", "cause of death response")
  assert_response("How did the colonel die?", "cause of death response")
  assert_response("What was the cause of death?", "cause of death response")
  assert_response("Tell me about the bullet wound?", "cause of death response")
  assert_response("How was he killed?", "cause of death response")

  target_suspect("billingsgate")
  assert_response("How did the colonel die?", "He was shot, sir", 1)

  target_suspect("arthur")
  assert_response("How did the colonel die?", "Shot, old boy.", 1)
End Sub

Sub test_time_of_death()
  assert_response("When did he die?", "time of death response")
  assert_response("What time did he die?", "time of death response")
  assert_response("What was the time of death?", "time of death response")
  assert_response("When was he killed?", "time of death response")
  assert_response("When was the murder?", "time of death response")
  assert_response("When was he found dead?", "time of death response")
  assert_response("bullet", "cause of death response")
  assert_response("wound", "cause of death response")
  assert_response("What time did he die last night?", "time of death response")

  target_suspect("billingsgate")
  assert_response("When did the colonel die?", "I couldn't say, sir. Mr. Coniston woke me", 1)

  target_suspect("arthur")
  assert_response("When did the colonel die?", "Couldn't say exactly, old boy", 1)

  target_suspect("goodbody")
  assert_response("When did the colonel die?", "I couldn't tell you, dear. A bang woke me at 11:20", 1)
End Sub

Sub test_master_bedroom()
  assert_response("Tell me about the master bedroom", "master bedroom response")
  assert_response("Tell me about the dressing table", "master bedroom response")
  assert_response("What about the master bedroom?", "master bedroom response")
  assert_response("What about the Colonel's bedroom?", "master bedroom response")
  assert_response("bed", "wildcard response")
  assert_response("Tell me about the bed", "wildcard response")
  assert_response("wardrobe", "wildcard response")

  target_suspect("sarah")
  assert_response("Tell me about the master bedroom", "I don't see what my bedroom has to do with anything", 1)
  assert_response("What about your husband's bedroom?", "I don't see what my bedroom has to do with anything", 1)

  target_suspect("millicent")
  assert_response("Tell me about the master bedroom", "I don't often go into Daddy's room,", 1)
  assert_response("Tell me about your father's bedroom", "I don't often go into Daddy's room,", 1)

  target_suspect("bagsby")
  assert_response("Tell me about the master bedroom", "Only one side of the bed had been slept in", 1)
End Sub

Sub test_summer_house()
  assert_response("summer house", "summer house response")
  assert_response("summerhouse", "summer house response")
  assert_response("Tell me about the summer house", "summer house response")
  assert_response("When did you visit the summer house?", "summer house response")

  ' Topic questions that merely mention the place keep their own answers
  assert_response("Who dropped the handkerchief in the summer house?", "handkerchief response")
  assert_response("Tell me about the cigarette in the summer house", "smoking response")

  ' The affair is still the affair, with the explicit affair words
  assert_response("was sarah having a secret affair with the gamekeeper", "affair response")

  reset_flags("x_handkerchief", "x_cigarette_ends_gc")
  assert_response("Tell me about the summer house", "summer house response")
  assert_response("ask about the affair", "affair response given handkerchief and cigarettes")

  ' Suspect specific answeers
  target_suspect("billingsgate")
  assert_response("tell me about the summer house", "The summer house, sir? I could not say.", 1)

  target_suspect("sarah")
  assert_response("tell me about the summer house", "I haven't been down there since the summer", 1)

  target_suspect("millicent")
  assert_response("tell me about the summer house", "We use it for croquet, in summer.", 1)

  target_suspect("bagsby")
  assert_response("tell me about the summer house", "Oh, the summer house, sir?", 1)

  target_suspect("arthur")
  assert_response("tell me about the summer house", "Haven't set foot in it, old boy.", 1)

  target_suspect("redvers")
  assert_response("tell me about the summer house", "Never been near it.", 1)

  target_suspect("goodbody")
  assert_response("tell me about the summer house", "That's out on the lawn, dear", 1)

  target_suspect("mellors")
  assert_response("tell me about the summer house", "No reason for me to go in there.", 1)
End Sub

Sub test_gamekeepers_cottage()
  assert_response("cottage", "gamekeepers cottage response")
  assert_response("Tell me about your cottage", "gamekeepers cottage response")
  assert_response("Tell me about the gamekeeper's cottage", "gamekeepers cottage response")

  target_suspect("mellors")
  assert_response("tell me about the cottage", "This is my cottage. Door's open to anyone", 1)
  assert_response("tell me about your cottage", "This is my cottage. Door's open to anyone", 1)
  assert_response("what about the maze", "Do I look like I'd know anything about that?", 1)
End Sub

Sub test_dinner()
  assert_response("dinner", "dinner response")
  assert_response("What happened at dinner?", "dinner response")
  assert_response("Tell me about supper", "dinner response")
  assert_response("Who had coffee in the lounge?", "dinner response")
  assert_response("What was for dinner last night?", "dinner response")

  target_suspect("billingsgate")
  assert_response("What happened at dinner?", "I waited on the family, Sir Redvers", 1)

  target_suspect("sarah")
  assert_response("What happened at dinner", "We all dined together. Afterwards the men took port", 1)

  target_suspect("millicent")
  assert_response("What happened at dinner", "We all dined together. Sarah and I took coffee", 1)

  target_suspect("bagsby")
  assert_response("What happened at dinner", "I helped Mrs. Goodbody with dinner, sir", 1)

  target_suspect("arthur")
  assert_response("What happened at dinner?", "Dinner with the family, and Slingsby.", 1)

  target_suspect("redvers")
  assert_response("What happened at dinner?", "Dinner with the family and young Coniston.", 1)

  target_suspect("goodbody")
  assert_response("What happened at dinner?", "I cooked, dear, and Norah and I washed up.", 1)
  assert_response("What was for dinner last night?", "I cooked, dear, and Norah and I washed up.", 1)

  target_suspect("mellors")
  assert_response("What happened at dinner?", "Wasn't at the house for dinner.", 1)
End Sub

Sub test_last_see_colonel()
  assert_response("When was the last time you spoke to the deceased?", "last saw colonel response")
  assert_response("When did you last see the Colonel?", "last saw colonel response")
  assert_response("When did you last speak with him?", "last saw colonel response")

  target_suspect("sarah")
  assert_response("When did you last see your husband?", "I last saw Sebastian when he went into the study", 1)

  target_suspect("redvers")
  assert_response("When did you last see Darnley?", "10:30, when I left the study.", 1)
End Sub

Sub test_shoes_wear()
  assert_response("Do you always wear those shoes?", "shoes wear response")
  assert_response("What size shoes do you wear?", "shoes wear response")
  assert_response("What sized shoes do you wear?", "shoes wear response")
  assert_response("Tell me about your shoes", "shoes wear response")
  assert_response("What boots do you wear?", "shoes wear response")

  target_suspect("arthur")
  assert_response("Do you always wear those shoes?", "Eights, old boy - black patent. A fellow dresses for dinner.", 1)

  target_suspect("billingsgate")
  assert_response("What size shoes do you wear?", "Nines, sir, in plain black shoes kept polished as the position requires.", 1)
End Sub

Sub test_door_slam()
  assert_response("Did you slam the door?", "door slam response")
  assert_response("Did you slam the door at 10:30?", "door slam response")
  assert_response("Did you hear a door slam?", "door slam response")

  target_suspect("redvers")
  assert_response("Did you slam the door at 10:30?", "The one at 10:30?", 1)
End Sub

Sub test_millicent_mother()
  assert_response("Who is Millicent's mother?", "millicent's mother response")
  assert_response("Who was Millicent's natural mother?", "millicent's mother response")
  assert_response("When did Millicent's mother die?", "millicent's mother response")
  assert_response("Who was the Colonel's first wife?", "millicent's mother response")

  target_suspect("millicent")
  assert_response("Who is your mother?", "My own mother died when I was very small", 1)
End Sub

Sub test_were_you_in_room()
  assert_response("Were you in the music room last night?", "were you in room response")
  assert_response("Were you in the study?", "were you in room response")
  assert_response("Were you in the kitchen at 11:30?", "were you in room response")
  assert_response("Were you on the terrace?", "were you in room response")
  assert_response("Were you at the pond?", "were you in room response")
  assert_response("Were you in the garden?", "were you in room response")
  assert_response("Were you in the grounds last night?", "were you in room response")
  assert_response("Were you on the lawn?", "were you in room response")
  assert_response("Were you at the cottage?", "were you in room response")
  assert_response("Were you out on the terrace at 11:30?", "were you in room response")
  assert_response("Were you outside at 11:30?", "were you in room response")

  ' Neighbouring topics keep their own answers.
  assert_response("Where were you at 10:30?", "alibi response")
  assert_response("Were you with Millicent in the music room?", "vouch for millicent response")
  assert_response("Did you hear a bang in the music room?", "bang/shot timeline response")
  assert_response("Was Arthur in the music room?", "arthur response")
  assert_response("Were you outside?", "unhandled question response")

  ' "-with" zeroes the were-you entry, so the vouching entry wins.
  assert_response("Were you on the terrace with Millicent?", "vouch for millicent response")
  assert_response("Were you with Arthur at the pond?", "vouch for arthur response")

  ' "Where were you at <time>" has no place word, so alibi is unchanged.
  assert_response("Where were you at 10:30?", "alibi response")
  assert_response("Where were you last night?", "alibi response")

  ' A place word, a preposition and "were you" score 4, beating alibi's 3.
  assert_response("Where were you at the pond?", "were you in room response")

  ' Other topics that mention outdoor places keep their own answers.
  assert_response("Tell me about the pond", "pond response")
  assert_response("Tell me about the terrace gate", "orchard gate response")
  assert_response("Did you hear a bang on the terrace?", "bang/shot timeline response")

  target_suspect("arthur")
  assert_response("Were you in the music room last night?", "Which room, old boy?", 1)
  assert_response("Were you on the terrace?", "Which room, old boy?", 1)

  target_suspect("millicent")
  assert_response("Were you in the music room last night?", "Which room do you mean?", 1)
  assert_response("Were you at the pond?", "Which room do you mean?", 1)

  target_suspect("sarah")
  assert_response("Were you in the music room last night?", "After dinner I was in the lounge", 1)
  assert_response("Were you on the terrace?", "After dinner I was in the lounge", 1)

  target_suspect("redvers")
  assert_response("Were you in the music room last night?", "Rooms? The billiard room", 1)
  assert_response("Were you in the garden?", "Rooms? The billiard room", 1)

  target_suspect("billingsgate")
  assert_response("Were you in the music room last night?", "The dining room and the billiard room, sir", 1)
  assert_response("Were you on the terrace?", "The dining room and the billiard room, sir", 1)

  target_suspect("goodbody")
  assert_response("Were you in the music room last night?", "The kitchen, dear, all evening", 1)
  assert_response("Were you in the grounds?", "The kitchen, dear, all evening", 1)

  target_suspect("bagsby")
  assert_response("Were you in the music room last night?", "Only the kitchen, sir", 1)
  assert_response("Were you at the pond?", "Only the kitchen, sir", 1)

  target_suspect("mellors")
  assert_response("Were you in the music room last night?", "Not the house.", 1)
  assert_response("Were you on the lawn?", "Not the house.", 1)
End Sub

Sub test_suspicious()
  assert_response("did you see anything suspicious", "suspicious response")
  assert_response("did you notice anything unusual", "suspicious response")
  assert_response("did you hear anything strange", "suspicious response")
  assert_response("did you see anything out of the ordinary", "suspicious response")
  assert_response("has anyone been acting suspiciously", "suspicious response")
  assert_response("did you see anything suspicious last night", "suspicious response")

  ' Neighbouring topics keep their own answers.
  assert_response("did you see anything last night", "events response")
  assert_response("is there anything odd about the boots", "boots response")

  target_suspect("sarah")
  assert_response("did you see anything suspicious", "Nothing, Inspector. The only things out of the ordinary", 1)
  target_suspect("millicent")
  assert_response("did you see anything suspicious", "Nothing I'd call suspicious.", 1)
  target_suspect("arthur")
  assert_response("did you see anything suspicious", "Nothing at the time, old boy.", 1)
  target_suspect("redvers")
  assert_response("did you see anything suspicious", "Nothing. I left Darnley at 10:30", 1)
  target_suspect("billingsgate")
  assert_response("did you see anything suspicious", "Nothing, sir, until Mr. Coniston woke me.", 1)
  target_suspect("goodbody")
  assert_response("did you see anything suspicious", "Nothing, dear. I was asleep till a shot", 1)
  target_suspect("bagsby")
  assert_response("did you see anything suspicious", "Nothing, sir, honest.", 1)
  target_suspect("mellors")
  assert_response("did you see anything suspicious", "Saw nothing, and I'd have seen it.", 1)
  target_suspect("chester")
  assert_response("did you see anything suspicious", "[[reset:The cat blinks slowly.", 1)
  target_suspect("constable")
  assert_response("did you see anything suspicious", "Nothing I could tell you, sir.", 1)
End Sub

Sub test_where_is_suspect()
  assert_response("where is sarah", "where is sarah response")
  assert_response("Where's Sarah?", "where is sarah response")
  assert_response("where can I find Sarah", "where is sarah response")
  assert_response("where is millicent", "where is millicent response")
  assert_response("where is arthur", "where is arthur response")
  assert_response("where is redvers", "where is redvers response")
  assert_response("where is the butler", "where is butler response")
  assert_response("where is the cook", "where is cook response")
  assert_response("where is the maid", "where is maid response")
  assert_response("where is the gamekeeper", "where is mellors response")
  assert_response("where is the cat", "where is cat response")
  assert_response("where is the constable", "where is constable response")

  ' Topical entries that tie at 2 keep priority.
  assert_response("Where is Slingsby staying?", "redvers sleeping response")
  assert_response("Where is Coniston staying?", "arthur sleeping response")
End Sub

Sub test_where_is_unknown()
  target_suspect("redvers")
  assert_response("where is sarah", "No idea. Do I look like a hall porter?")
  assert_response("where is the cook", "No idea. Do I look like a hall porter?")
End Sub

Sub test_where_is_non_suspect()
  assert_response("where", "unhandled question response")
  assert_response("where is the library", "unhandled question response")

  ' Topical entries keep priority over the generic where fallback.
  assert_response("where is the handkerchief", "handkerchief response")
  assert_response("Where's your handkerchief?", "handkerchief response")
End Sub

Sub test_where_is_pantry()
  assert_response("where is the butler's pantry", "arnold response")
  assert_response("where is mellors cottage", "gamekeepers cottage response")
End Sub

Sub test_where_was_vouches()
  assert_response("where was arthur last night", "vouch for arthur response")
  assert_response("where did redvers sleep", "redvers sleeping response")
  assert_response("where were you at 10:30", "alibi response")
End Sub

Sub test_where_is_self()
  target_suspect("arthur")
  assert_response("where is arthur", "Right here, old boy.", 1)
  target_suspect("mellors")
  assert_response("where is mellors", "Where d'you think? My cottage.", 1)
  target_suspect("millicent")
  assert_response("where is your stepmother", "Upstairs in the morning room, I believe.", 1)
End Sub

Sub test_where_is_butler_knows()
  target_suspect("billingsgate")
  assert_response("where is sarah", "Mrs. Darnley is in the morning room, sir.")
  assert_response("where is millicent", "Miss Millicent is in the lounge, sir.")
  assert_response("where is arthur", "Mr. Coniston is in the music room, sir.")
  assert_response("where is redvers", "Sir Redvers is in the billiard room, sir.")
  assert_response("where is the cook", "Mrs. Goodbody is in the kitchen, sir.")
  assert_response("where is the maid", "Norah is upstairs in the servants' quarters, sir, seeing to the beds.")
  assert_response("where is mellors", "Mr. Mellors keeps to the grounds, sir.", 1)
  assert_response("where is the constable", "The constable is at the gate on the drive, sir.")
End Sub

Sub test_arthur_study()
  assert_response("Did Arthur ask you to open the study door?", "arthur study response")
  assert_response("What time did Arthur go to the study?", "arthur study response")

  target_suspect("billingsgate")
  assert_response("Did Arthur ask you to open the study door?", "Mr. Coniston woke me at about 11:40, sir.", 1)

  target_suspect("arthur")
  assert_response("What time did you go to the study?", "About 11:35, old boy", 1)
End Sub

Sub test_orchard_gate()
  assert_response("tell me about the orchard door", "orchard gate response")
  assert_response("what about the terrace door", "orchard gate response")
  assert_response("is the door in the wall stuck", "orchard gate response")
  assert_response("why is the door rusted", "orchard gate response")
  assert_response("tell me about the orchard gate", "orchard gate response")
  assert_response("what about the wall door", "orchard gate response")
  assert_response("Tell me about the rusty door in the orchard wall", "orchard gate response")

  ' The "door/gate" word alone, or with the wrong companion words, must not trigger it.
  assert_response("did arthur ask you to open the study door", "arthur study response")
  assert_response("who broke the glass in the door", "broken window response")
  assert_response("kitchen passage door", "kitchen passage response")
  assert_response("who came through the gate", "unhandled question response")

  target_suspect("mellors")
  assert_response("tell me about the orchard gate", "That gate? Stuck solid since the first frost.", 1)

  target_suspect("billingsgate")
  assert_response("tell me about the orchard gate", "The gate in the orchard wall, sir?", 1)

  target_suspect("goodbody")
  assert_response("tell me about the orchard gate", "That old gate, dear?", 1)

  target_suspect("sarah")
  assert_response("tell me about the orchard gate", "I believe it has been stuck since the autumn", 1)

  target_suspect("millicent")
  assert_response("tell me about the orchard gate", "That old gate? It has been stuck for months", 1)

  target_suspect("arthur")
  assert_response("tell me about the orchard gate", "The gate in the orchard wall?", 1)

  target_suspect("bagsby")
  assert_response("tell me about the orchard gate", "Nobody goes through it, sir.", 1)

  target_suspect("redvers")
  assert_response("tell me about the orchard gate", "A gate in a wall? Never noticed it.", 1)

  target_suspect("constable")
  assert_response("tell me about the orchard gate", "Not been round that side, sir.", 1)
End Sub

Sub test_kitchen_door()
  assert_response("Was the kitchen door open or locked?", "kitchen door response")
  assert_response("Is the back door locked?", "kitchen door response")
  assert_response("Were the kitchen doors left open?", "kitchen door response")

  ' Neighbouring topics keep their own answers.
  assert_response("Was the kitchen passage door blocked?", "kitchen passage response")
  assert_response("Was the study door locked?", "locked study response")
  assert_response("Was the study door locked from the outside?", "locked study response")

  target_suspect("goodbody")
  assert_response("Was the kitchen door open or locked?", "Open, dear - the outside doors are left open all hours", 1)
  target_suspect("billingsgate")
  assert_response("Was the kitchen door open or locked?", "Unlocked, sir, by long custom.", 1)
  target_suspect("bagsby")
  assert_response("Was the kitchen door open or locked?", "It's never locked, sir", 1)
  target_suspect("arthur")
  assert_response("Was the kitchen door open or locked?", "Open, old boy - the bootprints led right up to it", 1)
  target_suspect("mellors")
  assert_response("Was the kitchen door open or locked?", "Never locked, far as I've seen.", 1)
  target_suspect("sarah")
  assert_response("Was the kitchen door open or locked?", "I couldn't say, Inspector. I don't go into the kitchen.", 1)
  target_suspect("millicent")
  assert_response("Was the kitchen door open or locked?", "I've no idea - I never go through the kitchen.", 1)
  target_suspect("redvers")
  assert_response("Was the kitchen door open or locked?", "No idea. I haven't set foot in the kitchen", 1)
  target_suspect("constable")
  assert_response("Was the kitchen door open or locked?", "Couldn't say, sir - I've kept to the drive.", 1)
End Sub

Sub test_bedtime()
  assert_response("What time did you go to bed?", "alibi response")
  assert_response("When did you go to bed?", "alibi response")
  assert_response("Did you go to bed early?", "alibi response")
  assert_response("What time did you retire?", "alibi response")

  ' Without "you" the bed is still just the wildcard object topic.
  assert_response("Tell me about the bed", "wildcard response")

  target_suspect("arthur")
  assert_response("What time did you go to bed?", "Millicent and I were together in the music room at 10:30, and I turned in", 1)
  target_suspect("sarah")
  assert_response("What time did you go to bed?", "At 10:30 I was reading", 1)
  target_suspect("mellors")
  assert_response("What time did you go to bed?", "I was in my cottage alone all evening, and in bed by 10:00", 1)
End Sub

Sub test_pantry_passage()
  assert_response("Did anyone come through the pantry?", "pantry passage response")
  assert_response("Did anyone pass through the pantry?", "pantry passage response")
  assert_response("Did anybody walk through the pantry?", "pantry passage response")
  assert_response("Could someone have crossed the pantry?", "pantry passage response")

  ' Place-name questions keep their existing answers.
  assert_response("where is the butler's pantry", "arnold response")
  assert_response("Tell me about the pantry", "wildcard response")

  target_suspect("goodbody")
  assert_response("Did anyone come through the pantry?", "Nobody, dear. The shot woke me at 11:20", 1)

  target_suspect("bagsby")
  assert_response("Did anyone come through the pantry?", "I was asleep, sir, so I couldn't say.", 1)

  target_suspect("billingsgate")
  assert_response("Did anyone come through the pantry?", "I was asleep until Mr. Coniston woke me, sir.", 1)

  target_suspect("arthur")
  assert_response("Did anyone come through the pantry?", "I went in to wake Billingsgate", 1)

  ' Suspects with no vantage point on the pantry fall back to their closest
  ' entry, or wildcard.
  target_suspect("sarah")
  assert_response("Did anyone come through the pantry", "No - I was quite alone in the morning room the entire time.", 1)
End Sub

Sub test_who_found_body()
  assert_response("Who found the body?", "who found the body response")
  assert_response("Who discovered the body?", "who found the body response")
  assert_response("Who found the Colonel?", "who found the body response")
  assert_response("Who found him?", "who found the body response")
  assert_response("Who found the victim?", "who found the body response")
  assert_response("Who was it that first found the body?", "who found the body response")

  ' Neighbouring topics keep their own answers.
  assert_response("Where did you find the body?", "body location response")
  assert_response("Where was the colonel found?", "body location response")
  assert_response("When was he found dead?", "time of death response")
  assert_response("What have you found so far?", "evidence response")
  assert_response("Who discovered", "evidence response")

  target_suspect("arthur")
  assert_response("Who found the body?", "Billingsgate and I, old boy.", 1)

  target_suspect("billingsgate")
  assert_response("Who found the body?", "Mr. Coniston and myself, sir.", 1)

  target_suspect("millicent")
  assert_response("Who found your father?", "Arthur and Billingsgate, I'm told.", 1)

  target_suspect("sarah")
  assert_response("Who found your husband?", "Arthur and Billingsgate, I understand.", 1)

  target_suspect("redvers")
  assert_response("Who found the body?", "The young pup and the butler, so I'm told.", 1)

  target_suspect("goodbody")
  assert_response("Who found the body?", "Mr. Coniston and Mr. B., dear.", 1)

  target_suspect("bagsby")
  assert_response("Who found the body?", "Mr. Coniston and Mr. B., sir.", 1)

  target_suspect("mellors")
  assert_response("Who found the body?", "The young gentleman and the butler, so I was told.", 1)

  target_suspect("constable")
  assert_response("Who found the body?", "The young gentleman and the butler, sir", 1)

  ' Chester has no dedicated entry and uses the question wildcard.
  target_suspect("chester")
  assert_response("Who found the body?", "The cat regards the question with total indifference.", 1, 1)
End Sub

Sub test_premature_accusation()
  assert_response("accuse", "premature accusation response")
  assert_response("guilty", "premature accusation response")
  assert_response("I accuse you!", "premature accusation response")
  assert_response("You did it", "premature accusation response")
  assert_response("You are the murderer", "premature accusation response")
  assert_response("You are the killer", "premature accusation response")
  assert_response("You killed the colonel", "premature accusation response")
  assert_response("You murdered the colonel", "premature accusation response")
  assert_response("J'accuse!", "premature accusation response")
  assert_response("I accuse you of murder", "premature accusation response")
  assert_response("I accuse you, confess!", "premature accusation response")
  assert_response("You are guilty!", "premature accusation response")
  assert_response("Did you shoot him?", "premature accusation response")

  target_suspect("sarah")
  assert_response("Did you shoot your husband?", "You mustn't say such things without evidence", 1)

  target_suspect("millicent")
  assert_response("Did you shoot your father?", "That is a wicked thing to say without proof", 1)
End Sub

Sub test_first_accusation()
  reset_flags("all_clues")
  assert_response("accuse", "first accusation response")

  reset_flags("all_clues")
  assert_response("guilty", "first accusation response")

  reset_flags("all_clues")
  assert_response("I accuse you!", "first accusation response")

  reset_flags("all_clues")
  assert_response("You did it", "first accusation response")

  reset_flags("all_clues")
  assert_response("You are the murderer", "first accusation response")

  reset_flags("all_clues")
  assert_response("You are the killer", "first accusation response")

  reset_flags("all_clues")
  assert_response("You killed the colonel", "first accusation response")

  reset_flags("all_clues")
  assert_response("You murdered the colonel", "first accusation response")

  reset_flags("all_clues")
  assert_response("J'accuse!", "first accusation response")

  reset_flags("all_clues")
  assert_response("I accuse you of murder", "first accusation response")

  reset_flags("all_clues")
  assert_response("I accuse you, confess!", "first accusation response")

  reset_flags("all_clues")
  assert_response("You are guilty!", "first accusation response")

  reset_flags("all_clues")
  assert_response("Did you shoot him?", "first accusation response")

  target_suspect("sarah")
  reset_flags("all_clues")
  assert_response("Did you shoot your husband?", "Sarah's hand goes to her throat", 1, 1)

  target_suspect("millicent")
  reset_flags("all_clues")
  assert_response("Did you shoot your father?", "Millicent's composure cracks for the first time", 1, 1)
End Sub

Sub test_subsequent_accusation()
  reset_flags("all_clues", "accuse_b4_tag")

  assert_response("accuse", "subsequent accusation response")
  assert_response("guilty", "subsequent accusation response")
  assert_response("I accuse you!", "subsequent accusation response")
  assert_response("You did it", "subsequent accusation response")
  assert_response("You are the murderer", "subsequent accusation response")
  assert_response("You are the killer", "subsequent accusation response")
  assert_response("You killed the colonel", "subsequent accusation response")
  assert_response("You murdered the colonel", "subsequent accusation response")
  assert_response("J'accuse!", "subsequent accusation response")
  assert_response("I accuse you of murder", "subsequent accusation response")
  assert_response("I accuse you, confess!", "subsequent accusation response")
  assert_response("You are guilty!", "subsequent accusation response")
  assert_response("Did you shoot him?", "subsequent accusation response")

  target_suspect("sarah")
  reset_flags("all_clues", "accuse_b4_sarah")
  assert_response("Did you shoot your husband?", "She looks at you steadily now, some of the shock worn off", 1, 1)

  target_suspect("millicent")
  reset_flags("all_clues", "accuse_b4_millicent")
  assert_response("Did you shoot your father?", "Her jaw sets and she regards you with cold, level eyes.", 1, 1)
End Sub

Sub test_goodbye()
  assert_response("goodbye", "goodbye response")
  assert_response("bye", "goodbye response")
  assert_response("well, goodbye then", "goodbye response")
  assert_response("thanks for your time", "goodbye response")
  assert_response("thank you very much", "goodbye response")
End Sub

Sub test_accuse_success()
  ' With flag unset fallsback to wildcard response
  assert_response("accuse_succeed", "wildcard response")

  ' But with flag set writes the response
  state.set_flag("accuse_succeed")
  assert_response("accuse_succeed", "successful accusation response")
End Sub

Sub test_accuse_fail()
  ' With flag unset fallsback to wildcard response
  assert_response("accuse_fail", "wildcard response")

  ' But with flag set writes the response
  state.set_flag("accuse_fail")
  assert_response("accuse_fail", "failed accusation response")
End Sub

Sub test_clarification()
  assert_response("Explain what you mean", "clarification response")
  assert_response("What do you mean?", "clarification response")
  assert_response("Can you repeat that?", "clarification response")

  target_suspect("sarah")
  assert_response("Explain what you mean", "I'm afraid I can't be any clearer", 1)
End Sub

Sub test_question_fallback()
  assert_response("?", "unhandled question response")
  assert_response("who", "unhandled question response")
  assert_response("whose", "unhandled question response")
  assert_response("whom", "unhandled question response")
  assert_response("why", "unhandled question response")
  assert_response("what", "unhandled question response")
  assert_response("where", "unhandled question response")
  assert_response("when", "unhandled question response")
  assert_response("how", "unhandled question response")
  assert_response("which", "unhandled question response")
  assert_response("Whose shoes are these?", "unhandled question response")

  target_suspect("sarah")
  Local expected$ = "[[speech:"
  Cat expected$, str.quote$("I'm afraid I really couldn't say. This has all been such a terrible shock.") + "]]"
  Cat expected$, sys.CRLF$
  Cat expected$, sys.CRLF$
  Cat expected$, "[[red:That wasn't recognised. Try rephrasing it, or ask about a person, place, object or clue.]]"
  Cat expected$, sys.CRLF$
  assert_response_exact_equals("What colour is the moon?", expected$)

  reset_flags("x_newspaper")
  target_suspect("redvers")
  assert_response("Do you like soup?", "No idea whatsoever. Can we stick to the point?", 1)
End Sub

' No keyword line matches - falls through to "*"
Sub test_wildcard_fallback()
  assert_response("xyzzy plugh", "wildcard response")
  assert_response("doormat", "wildcard response")
  assert_response("door-mat", "wildcard response")
  assert_response("Tell me about the sleeping draught", "wildcard response")

  target_suspect("sarah")
  Local expected$ = "[[speech:" + str.quote$("I'm not sure what you'd have me say to that, Inspector.") + "]]"
  Cat expected$, sys.CRLF$
  Cat expected$, sys.CRLF$
  Cat expected$, "[[red:That wasn't recognised. Try rephrasing it, or ask about a person, place, object or clue.]]"
  Cat expected$, sys.CRLF$
  assert_response_exact_equals("Arsenic and old lace", expected$)
End Sub
