# Canonical entry order for per-suspect .msg files, validated against by
# 'tst_msgorder.bas'. Real suspect files may omit entries listed here
# but must not reorder the ones they do include, and must end with the
# wildcard "*" entry. Bodies below are placeholders only - this file is
# not loaded by the game itself.
#
# The twelve-entry "opinion of each suspect" block below (colonel darnley
# .. ronald mellors) has each suspect's own slot replaced IN PLACE by a
# self-description entry (e.g. "arthur coniston | yourself") in their
# own file. This is validated the same way as any other entry: the
# template's alternative-set ("arthur coniston") only has to be a subset
# of the file's ("arthur coniston | yourself"), per msgorder.entry_matches%().
# The three "+accuse" entries' !requires tokens are likewise
# suspect-specific (accuse_b4_<tag>) and are normalized to a common
# placeholder for comparison (see msgorder.normalize_token$()).

(hello/hi/greetings) | +(morning/afternoon/evening) -(room/you/did/where/what/why/how/who)
"greeting response"

+who +are +you | +name +(your/yourself) | +(call/called) +you
"who are you response"

+who +am +i | +my +name
"who am i response"

slippers
"slippers response"

boots
"boots response"

knife | rm | +r +m
"knife response"

(cigarette/cigar/cheroot/smoke/humidor)
"smoking response"

+(revolver/gun) +last (see/there) when
"revolver last seen response"

revolver
!requires x_revolver x_gunrack
"revolver response given pond revolver and gun rack"

revolver
!requires x_revolver
"revolver response given pond revolver"

revolver
!requires x_gunrack
"revolver response given gun rack"

(revolver/gun) | shoot shooting
"guns in the house response"

tramp
"tramp response"

+tramp (murder/murderer/suspect/done)
!requires x_gunrack
"tramp suspect response given gun rack"

+tramp (murder/murderer/suspect/done)
"tramp suspect response"

poacher
"poachers response"

+(statue/statues) +(missing/sunken/fourth/gone)
"missing statue response"

(statue/statues)
"statues response"

schubert
"schubert response"

gramophone | (record/records)
"gramophone response"

piano
"piano response"

chopin | +music -room | +music +morning
"chopin response"

+womens shoes
"ladys shoes response"

+boots +(size/sized) -(you/your/wear/wearing/wore)
"boots size response"

+(shoes/boots) +(you/your) (wear/wearing/wore/size)
"shoes wear response"

+newspaper read
!requires x_newspaper
"newspaper response given newspaper found"

+newspaper read
"newspaper response"

letter
"letter response"

study +(tantalus/brandy/port/drinks) glass colonel
"study drinks response"

billiards bookcase port (glass/glasses)
"billiard room response"

+(ashtray/ashtrays) (cigar/cheroot)
"ashtray response"

key
"key response"

handkerchief
!requires x_handkerchief x_perfume
"handkerchief response given handkerchief and perfume"

handkerchief
"handkerchief response"

perfume
!requires x_handkerchief x_perfume
"perfume response given handkerchief and perfume"

perfume
"perfume response"

+(colonel/hear) +(argue/shout/voices)
!requires x_newspaper
"argument with colonel given newspaper response"

+(colonel/hear) +(argue/shout/voices)
"argument with colonel response"

+(die/bullet/bullets/wound/cause) | +how +murder
"cause of death response"

+last +(see/speak) +(colonel/him) -(night/evening/yesterday)
"last saw colonel response"

+colonel +arthur +opinion
"colonel opinion of arthur response"

+colonel -who opinion
"colonel darnley opinion response"

+sarah -affair opinion
"sarah response"

+millicent opinion
"millicent response"

+arthur opinion
"arthur response"

+redvers opinion
"redvers response"

+(billingsgate/butler) opinion
"arnold response"

+(goodbody/cook) opinion
"mildred response"

+(bagsby/maid) opinion
"norah response"

+(mellors/gamekeeper) opinion
"mellors response"

+(cat/chester/ginger) opinion
"chester cat response"

+(officer/policeman/police) opinion
"police constable response"

+(flatfooted/flat/odd) (bootprints/footprints/prints)
"flatfooted bootprints response"

+hobnailed +(bootprints/prints) boots
"hobnailed bootprints response"

+slippers +(footprints/prints)
"slipper prints response"

+mens +(shoeprints/footprints/prints) shoes
"mens shoeprints response"

+womens +(shoeprints/footprints/prints) shoes
"womens shoeprints response"

+(footprints/shoeprints/bootprints/prints) foot boots shoes
"footprints response"

(pond/ice/frozen)
"pond response"

pipe
"pipe response"

(bookshelf/books)
"bookshelf response"

+(correspondence/photographs/letters) servant
"correspondence response"

+(cheroot/cigar) +pond
"cheroot in the pond response"

+suit servant
"suit response"

stacked furniture
"stacked furniture response"

+(guest/spare) west room
"west guest room response"

+redvers +(sleep/stay/stayed/staying)
"redvers sleeping response"

+arthur +(sleep/stay/stayed/staying)
"arthur sleeping response"

+arthur +(bed/retire/retired)
"arthur bedtime response"

+millicent +(bed/retire/retired)
"millicent bedtime response"

+sarah +(bed/retire/retired)
"sarah bedtime response"

+redvers +(bed/retire/retired)
"redvers bedtime response"

+dressing +gown | +dressinggown
"dressing gown response"

+wake who (you/billingsgate/butler)
"waking response"

+servant +(sleep/stay/stayed/staying) | +(camp/curtain) (bed/beds) | +(bed/beds) +pantry
"servants sleeping response"

+(blocked/passage) door kitchen
"kitchen passage response"

horse | +bay +hunter
"horse response"

daimler car motor saloon garage
"daimler response"

+police +(car/saloon)
"police car response"

+(master/colonel) +bedroom | -perfume +dressing +table | (bed/coverlet/nightshirt)
"master bedroom response"

+were +you +(in/on/at) -with +(room/study/lounge/hall/kitchen/pantry/terrace/pond/garden/grounds/outside/lawn/cottage)
"were you in room response"

+you +(outside/outdoors) -(see/hear/anyone) | +you +(go/went/step/stepped/leave/left) +(out/house)
"outside response"

(dinner/supper/coffee)
"dinner response"

(suspicious/suspiciously/unusual/strange/peculiar/ordinary/odd)
"suspicious response"

# "happened" deliberately scores 2
-dinner events yesterday murder last happened happened statement
"events response"

+(afternoon/lunch) +(afternoon/lunch) +(yesterday/after) -(snow/cold/weather/arrive/engagement/marriage) you (do/did/doing/go/went/happened)
"afternoon response"

+arrive +arrive
"arrival response"

+why +(here/visiting/visit) | +here what brings
"why here response"

+(bang/bangs/shot) when hear
"bang/shot timeline response"

+door +(slam/slammed/slamming/slams)
"door slam response"

-you +(time/when) +(die/murder)
"time of death response"

+arthur +(confirm/corroborate/vouch/alibi/with) you | +arthur +where +was
"vouch for arthur response"

+millicent +(confirm/corroborate/vouch/alibi/with) you | +millicent +where +was
"vouch for millicent response"

+sarah -affair +(confirm/corroborate/vouch/alibi/with) you | +sarah -affair +where +was
!requires x_handkerchief x_cigarette_ends_gc
"vouch for sarah given hanky + cigs response"

+sarah -affair +(confirm/corroborate/vouch/alibi/with) you | +sarah -affair +where +was
"vouch for sarah response"

+redvers +(confirm/corroborate/vouch/alibi/with) you | +redvers +where +was
"vouch for redvers response"

+servant +(confirm/corroborate/vouch/alibi/with) you | +servant +where +was
"vouch for servants response"

+(mellors/gamekeeper) +(confirm/corroborate/vouch/alibi/with) you | +(mellors/gamekeeper) +where +was
"vouch for mellors response"

+mother +millicent (natural/real/birth/die) when | +wife +(first/previous) +colonel
"millicent's mother response"

-thanks alibi | -thanks +murder +(time/when) | +yesterday you evening | +where +were +you | +(bed/retire/retired/sleep) +you
"alibi response"

-thanks alone (confirm/confirmed) corroborate witness anyone time
"alibi confirm response"

(suicide/suicidal/accident/accidental/accidentally) | +himself +himself +(shoot/shot/murder)
"suicide response"

+(motive/reason/would) why murder anyone | +enemy +enemy
"motive response"

inheritance will estate money (left/leave)
"inheritance response"

+mellors +(dismissal/warning/letter/job/position) colonel
"mellors' dismissal response"

-again marriage (colonel/husband) (sarah/wife) happy get jealous
"colonel's marriage response"

+(remarriage/remarry/remarrying/marriage) again
"sarah's remarriage response"

+arthur +arthur +(money/income/rich/poor/wealthy/fortune/prospects/job/work/occupation/profession/living)
"arthur money response"

+(engagement/marriage) +(announce/mention/nobody/secret/quiet) millicent arthur dinner
"announcement response"

+(engagement/marriage) millicent arthur when
!requires x_letter
"millicent's engagement given letter response"

+(engagement/marriage) millicent arthur when | +arthur +colonel +(yes/agree/agreed/consent/permission/blessing)
"millicent's engagement response"

+who +(accuse/murder/murderer/suspect) him | +who +did +(it/this) | +who +shot
"who did it response"

+(stone/rock)
"stone response"

+catch (window/study/french)
"window catch response"

+arthur +study (ask/asked/open/door/window/key/knock/knocked/broken/find/found/go/went/when)
"arthur study response"

+study -drinks (locked/sealed) anyone door
"locked study response"

+(window/glass) +(broken/hole/locked/study) -(stone/rock/kitchen/gate/orchard) | +bullet +hole
"broken window response"

intruder | +anyone +(outside/outdoors)
"intruder response"

+door +(front/main/entrance)
"front door response"

+gate | +door +(orchard/terrace/wall/rusted/rust/bolt/stuck) -(study/window/glass/kitchen)
"orchard gate response"

+door +(kitchen/back/outside)
"kitchen door response"

+pantry +(through/past/pass/passed/passing/walk/walked/cross/crossed/anyone)
"pantry passage response"

+(body/colonel) where
"body location response"

+who +(found/find/discovered/discover) +(body/colonel/him)
"who found the body response"

+where +sarah -(bedroom/room)
"where is sarah response"

+where +millicent -(bedroom/room)
"where is millicent response"

+where +arthur
"where is arthur response"

+where +redvers
"where is redvers response"

+where +(billingsgate/butler) -pantry
"where is butler response"

+where +(goodbody/cook)
"where is cook response"

+where +(bagsby/maid)
"where is maid response"

+where +(mellors/gamekeeper) -cottage
"where is mellors response"

+where +(cat/chester/ginger)
"where is cat response"

+where +(officer/policeman)
"where is constable response"

+where +(sarah/millicent/arthur/redvers/servant/mellors/gamekeeper/chester/cat/policeman) -(bedroom/room/pantry/cottage)
"where is suspect unknown response"

clues evidence found discovered proof
"evidence response"

+summerhouse -handkerchief -cigarette
"summer house response"

(gamekeeper/mellors) cottage
"gamekeepers cottage response"

# Double count 'affair' for 2 points
+affair +affair sarah mellors summerhouse
!requires x_handkerchief x_cigarette_ends_gc
"affair response given handkerchief and cigarettes"

+affair +affair sarah mellors summerhouse
"affair response"

+redvers +(money/mining/business/much) ask troubles colonel
!requires x_newspaper
"finance response given newspaper and redvers"

+(money/mining/business/much) ask troubles redvers colonel
"finance response"

-policeman +(police/scotland/yard/inspector/detective) investigation opinion here
"investigation response"

+(cold/snow/weather) yesterday (evening/last/night)
"weather response"

+meet +(arthur/millicent/they/them/fiance/fiancee) (how/where/when)
"how they met response"

+(goodbye/bye/farewell/thanks/thank) very
"goodbye response"

# Response when accused of the murder for a second (or subsequent) time
-who +(accuse/jaccuse/murder/murderer) you | -who +you +(did/are) +(it/guilty) | guilty | -who +you +shoot +(him/colonel)
!requires all_clues accuse_b4_tag
!provides new_accuse accuse_tag
"subsequent accusation response"

# Response when accused of the murder
-who +(accuse/jaccuse/murder/murderer) you | -who +you +(did/are) +(it/guilty) | guilty | -who +you +shoot +(him/colonel)
!requires all_clues
!provides new_accuse accuse_tag accuse_b4_tag
"first accusation response"

# Response when accused when insufficient clues have been gathered
-who +(accuse/jaccuse/murder/murderer) you | -who +you +(did/are) +(it/guilty) | guilty | -who +you +shoot +(him/colonel)
!provides new_accuse accuse_tag
"premature accusation response"

# Response after accusation questions have been answered correctly
accuse_succeed
!requires accuse_succeed
"successful accusation response"

# Response after accusation questions have been answered incorrectly
accuse_fail
!requires accuse_fail
"failed accusation response"

explain mean meant repeat clarify elaborate
"clarification response"

(who/whose/whom/why/what/where/when/how/which/?)
"unhandled question response"

*
"wildcard response"
