;=====================================================================
; everything that lives in the data segment (except the case texts)
;
;   1. GAME CONSTANTS            (EQU only, no memory used)
;   2. CASE RECORD LAYOUT        (EQU only, offsets inside one case record)
;   3. CORRECT SOLUTIONS         (fixed data, one value per case)
;   4. RUNTIME VARIABLES         (the only data that changes while the game runs)
;   5. STATUS TEXT TABLE AND COLOR TABLE
;   6. MESSAGES                  (grouped by the screen that prints them)
;
; text rules: every string ends with '$', never type a dollar sign inside a text,
; keep each line under about 78 characters, write an apostrophe as '' inside '...' strings
; colors: the bytes C_GOLD, C_CYAN, C_WHITE, C_GREY inside a string change the color, they are not printed
;=====================================================================


;----------1. GAME CONSTANTS-----------------
NUM_CASES      EQU 2          ; number of cases in the game (must match caseTable, the INCLUDEs and the sol lists)
NUM_CLUES      EQU 9          ; clue slots reserved per case
CONF_PAGES     EQU 3          ; screens the confession can be split into
CLUES_PER_PAGE EQU 3          ; clues shown before the screen pauses (lower it if your clues are long)
GROUP_SIZE     EQU 3          ; entries per group: 3 suspects, 3 weapons, 3 locations

NOTE_CHARS     EQU 400                  ; most characters the player can write per case
NOTE_BLOCK     EQU 2 + NOTE_CHARS + 1   ; bytes per case: length word + text + '$' (= 403)
NOTE_WIDTH     EQU 78         ; columns of a notes line before it wraps
NOTE_ROWS      EQU 20         ; rows of the notes area (screen rows 3 to 22)
NOTE_TOP       EQU 3          ; first screen row of the notes area (rows 0-2 hold the title and the help line)

KEY_NOTES      EQU 3Bh        ; scan code of F1, opens the notes from an information screen

ST_UNPLAYED    EQU 0          ; case status codes
ST_WON         EQU 1
ST_LOST        EQU 2

ATTR_GREY      EQU 07h        ; screen attributes on a black background
ATTR_WHITE     EQU 0Fh        ; white: readable content
ATTR_GOLD      EQU 0Eh        ; yellow: titles and important information
ATTR_CYAN      EQU 0Bh        ; cyan: selections and navigation

C_GOLD         EQU 01h        ; color codes used inside strings, PrintString turns them into an attribute
C_CYAN         EQU 02h
C_WHITE        EQU 03h
C_GREY         EQU 04h

detectiveName  DB 'Mr. Stark$'   ; story data only, the engine does not use it yet


;----------2. CASE RECORD LAYOUT (byte offsets inside one record, each field is a word)-----------------
F_TITLE   EQU 0              ; address of the title string
F_VICTIM  EQU 2
F_INTRO   EQU 4
F_SNAME   EQU 6              ; 3 words: suspect names
F_SINFO   EQU 12             ; 3 words: suspect infos
F_WNAME   EQU 18             ; 3 words: weapon names
F_WINFO   EQU 24             ; 3 words: weapon infos
F_LNAME   EQU 30             ; 3 words: location names
F_LINFO   EQU 36             ; 3 words: location infos
F_CLUES   EQU 42             ; NUM_CLUES words
F_CONF    EQU F_CLUES + NUM_CLUES*2     ; CONF_PAGES words (= 60)
REC_SIZE  EQU F_CONF + CONF_PAGES*2     ; total bytes per record (= 66), kept for reference
INFO_DIST EQU GROUP_SIZE*2   ; bytes from a name word to its info word


;----------3. CORRECT SOLUTIONS (1-3, 0 = case not written yet; one value per case, in case order)-----------------
solSuspect  DB 2,1
solWeapon   DB 3,3
solLocation DB 3,2


;----------4. RUNTIME VARIABLES-----------------
selSuspect       DB ?        ; the player's accusation: 1-3, 0 = nothing chosen
selWeapon        DB ?
selLocation      DB ?

resSuspect       DB ?        ; verdict flags: 1 = TRUE, 0 = FALSE
resWeapon        DB ?
resLocation      DB ?

caseStatus       DB NUM_CASES DUP(?)   ; one status byte per case, filled by InitializeCaseStatuses

currentCase      DB ?        ; index of the open case, 0 = case 1
accusationLocked DB 0        ; 1 once a confirmed accusation was made

noteArea         DB NUM_CASES*NOTE_BLOCK DUP(?)   ; player notes: per case a length word, then the text
noteSkip         DW ?        ; notes rows that are left out at the top of the screen (used by NoteWalk)
noteRows         DW ?        ; rows the notes text needs (set by NoteWalk)

textAttr         DB ATTR_GREY   ; the color PrintCharacter writes with (ClearScreen resets it)


;----------5. STATUS TEXT TABLE AND COLOR TABLE-----------------
msgStUnplayed DB 'Unplayed$'            ; order must match ST_UNPLAYED, ST_WON, ST_LOST = 0, 1, 2
msgStWon      DB 'Won$'
msgStLost     DB 'Lost$'
statusText    DW OFFSET msgStUnplayed, OFFSET msgStWon, OFFSET msgStLost

colorTable    DB ATTR_GREY, ATTR_GOLD, ATTR_CYAN, ATTR_WHITE, ATTR_GREY   ; index = color code (0 is not used)


;----------6. MESSAGES-----------------

;----- shared -----
msgAnyKey      DB C_CYAN,'Press any key to carry on, detective...',C_GREY,'$'
msgAnyKeyNotes DB C_CYAN,'Press any key to carry on, detective...   [F1] My Notes',C_GREY,'$'
msgBadYN       DB C_GOLD,'Hmm, that is not a Y or an N. Try again, detective.',C_GREY,'$'
msgBarOpen     DB C_GOLD,'=== $'      ; the title bar is printed as: msgBarOpen, title, msgBarClose
msgBarClose    DB ' ===',C_GREY,'$'
msgRule        DB '------------------------------------------------------------------------------$'

;----- main menu -----
msgMainMenu  DB C_GOLD,'   MURDER MYSTERY',C_GREY,13,10
             DB '------------------------------------------------------------------------------',13,10
             DB 13,10
             DB C_CYAN,'   1.',C_GREY,' Start Investigation',13,10
             DB C_CYAN,'   2.',C_GREY,' Case Records',13,10
             DB C_CYAN,'   3.',C_GREY,' Instructions',13,10
             DB C_CYAN,'   4.',C_GREY,' Exit',13,10
             DB 13,10
             DB '------------------------------------------------------------------------------',13,10
             DB C_CYAN,'Your move, detective (1-4): ',C_GREY,'$'
msgBadChoice DB C_GOLD,'That is not on the menu, detective! Press a key from 1 to 4.',C_GREY,'$'
msgConfirmExit DB C_CYAN,'Leaving so soon? The killer will be thrilled... (Y/N): ',C_GREY,'$'

;----- instructions -----
msgInstructions DB C_GOLD,'  INSTRUCTIONS',C_GREY,13,10
                DB '------------------------------------------------------------------------------',13,10
                DB 13,10
                DB C_WHITE,'Hello, Detective Stark.',C_GREY,13,10
                DB 'Your help is needed to uncover the murderer and bring justice to the dead.',13,10
                DB 13,10
                DB 'Choose your case, visit your crime scene, inspect your clues.',13,10
                DB 13,10
                DB C_GOLD,'Determine:',C_GREY,13,10
                DB C_CYAN,'  1 - ',C_GREY,'the killer',13,10
                DB C_CYAN,'  2 - ',C_GREY,'the crime location',13,10
                DB C_CYAN,'  3 - ',C_GREY,'the weapon',13,10
                DB 13,10
                DB 'Remember: the clues are not clear, the killer will not make it easy',13,10
                DB 'for you.',13,10
                DB 13,10
                DB C_WHITE,'You succeed if and only if you determine all 3 correctly,',13,10
                DB 'otherwise the killer escapes!!!',C_GREY,13,10
                DB 13,10
                DB 'Tip: press ',C_CYAN,'F1',C_GREY,' on a suspects, weapons, locations or clues screen to open',13,10
                DB 'your notebook.$'

;----- case selection and case records -----
msgSelectTitle   DB C_GOLD,'  SELECT A CASE',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'
msgSelectPrompt1 DB C_CYAN,'Pick your case (1-$'            ; the last case number is printed after this
msgSelectPrompt2 DB ') or 0 to go back: ',C_GREY,'$'
msgBadCase       DB C_GOLD,'No such case on the board! Choose a listed case number, or 0.',C_GREY,'$'
msgCaseDone      DB C_GOLD,'This case is closed, detective. No second chances here!',C_GREY,'$'
msgRecordsHead   DB C_GOLD,'  CASE RECORDS',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'
msgBracketOpen   DB C_GREY,'  [',C_WHITE,'$'                ; the status is printed as: msgBracketOpen, word, msgBracketClose
msgBracketClose  DB C_GREY,']$'

;----- investigation menu and review screens -----
msgVictim        DB C_GOLD,'Victim: ',C_WHITE,'$'
msgInvMenu       DB C_CYAN,'   1.',C_GREY,' View Suspects',13,10
                 DB C_CYAN,'   2.',C_GREY,' View Weapons',13,10
                 DB C_CYAN,'   3.',C_GREY,' View Locations',13,10
                 DB C_CYAN,'   4.',C_GREY,' View Clues',13,10
                 DB C_CYAN,'   5.',C_GREY,' My Notes',13,10
                 DB C_CYAN,'   6.',C_GREY,' Submit Accusation',13,10
                 DB C_CYAN,'   0.',C_GREY,' Abandon investigation',13,10
                 DB 13,10
                 DB '------------------------------------------------------------------------------',13,10
                 DB C_CYAN,'What is your next move? (0-6): ',C_GREY,'$'
msgBadInv        DB C_GOLD,'Nope, not an option! Press a key from 0 to 6.',C_GREY,'$'
msgConfirmAbandon DB C_CYAN,'Walk away from the crime scene? You can come back later. (Y/N): ',C_GREY,'$'
msgHeadSuspects  DB C_GOLD,'  SUSPECTS',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'
msgHeadWeapons   DB C_GOLD,'  WEAPONS',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'
msgHeadLocations DB C_GOLD,'  CRIME LOCATIONS',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'
msgHeadClues     DB C_GOLD,'  CLUES',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'

;----- my notes -----
msgNotesHead     DB C_GOLD,'  MY NOTES  -  CASE FILE',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'
msgNotesHelp     DB C_GREY,'Jot down your thoughts. This notebook is shared by every screen of the case.$'
msgNotesFoot     DB C_CYAN,' [Esc] Save and go back    [Backspace] Delete    [Enter] New line',C_GREY,'$'

;----- accusation -----
msgSelSuspect    DB C_GOLD,'  WHO DONE IT?',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'
msgSelWeapon     DB C_GOLD,'  WHAT DID THEY USE?',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'
msgSelLocation   DB C_GOLD,'  WHERE DID IT HAPPEN?',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'
msgOptPrompt     DB C_CYAN,'Make your call (1-3) or 0 to back out: ',C_GREY,'$'
msgBadOpt        DB C_GOLD,'Careful, detective! Press 1, 2, 3 or 0.',C_GREY,'$'
msgSummaryHead   DB C_GOLD,'  YOUR ACCUSATION',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'
msgSumSuspect    DB C_GOLD,'Murderer: ',C_WHITE,'$'     ; also used by the verdict screen
msgSumWeapon     DB C_GOLD,'Weapon:   ',C_WHITE,'$'
msgSumLocation   DB C_GOLD,'Location: ',C_WHITE,'$'
msgConfirmAccuse DB C_CYAN,'Ready to point the finger? Remember, ONE shot per case! (Y/N): ',C_GREY,'$'

;----- verdict -----
msgVerdictHead   DB C_GOLD,'  THE VERDICT',C_GREY,13,10
                 DB '------------------------------------------------------------------------------$'
msgDash          DB C_GREY,'  -  ',C_GOLD,'$'
msgTrue          DB 'TRUE$'
msgFalse         DB 'FALSE$'
msgBannerWin     DB C_GOLD,'YOUR ACCUSATIONS ARE CORRECT',C_GREY,'$'
msgBannerLose    DB C_GOLD,'YOUR ACCUSATIONS ARE INCORRECT',C_GREY,'$'
