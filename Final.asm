.8086

.MODEL SMALL
.STACK 200h

.DATA
INCLUDE DFinal.INC       
INCLUDE CASE1.INC
INCLUDE CASE2.INC
caseTable DW OFFSET case1Record, OFFSET case2Record   


.CODE

main PROC far
   .STARTUP
     call InitializeCaseStatuses   ; set every case's status to Unplayed
     call InitializeNotes          ; empty every case's notes
     ;both to reset the game at every launch
     call MainLoop                 ; the whole game runs inside 
   .EXIT
main ENDP
     
;this is the 2nd version with a slight look adj(Text UI), changes made:
;INT 10h instead of INT 21h (BIOS vs DOS), INT 10h is the video service & allows an extra byte for each cell(color att)
;att byte: 4 high bits for background(black so 0) & 4 low bits for the text which i choose to be 4 colors
;changes in procs (PrintCharacter,PrintString) ,and color codes in DATA3.INC

   



;----------BASIC OPERATIONS-----------------
PrintCharacter PROC near 
;prints the single character stored in DL at the cursor using the color in textAttr
;CR & LF only move the cursor, the bell only beeps, any other character is drawn using BIOS
    push ax  ;preserving reg            
    push bx
    push cx
    push dx
    push si

    cmp  dl, 07h        ; is it the bell?
    je   pc_bell
    mov  si, dx         ;SI keeps the char(low byte) because the BIOS calls below change AX & DL
    mov  bh, 0          ; display page 0 (default active page)
    mov  ah, 03h        ; ah = 03h:Read Cursor Position => DH = row, DL = column
    int  10h                   ; actually reads the cursor
    mov  ax, si         ; AL = the char again
    cmp  al, 0Dh               ; Carriage Return?
    je   pc_cr          ;carriage return
    cmp  al, 0Ah               ; Line Feed?
    je   pc_down        ;line feed
    mov  bl, textAttr   ; BL = current color
    mov  ah, 09h        ; ah = 09h:Write Character & Attribute at the cursor (the cursor does not move)
    mov  cx, 1          ; CX = 1 => print one copy
    int  10h                   ; actually draws the colored char
    inc  dl             ; so we move the cursor ourselves: next column
    cmp  dl, 80                ; passed the last column? (columns are 0-79)
    jb   pc_move               ; no: just move the cursor
    xor  dl, dl         ; yes: DL=0 aka start of the next row
pc_down:
    inc  dh             ; next row
    cmp  dh, 25                ; still on the screen? (rows are 0-24)
    jb   pc_move
    dec  dh             ; already on the last row: stay there & scroll the screen up instead
    push dx                    ;preserving the cursor position because DX is reused for scrolling
    mov  ax, 0601h      ; ah = 06h:Scroll Up Window ,al = 01h:one line
    mov  bh, ATTR_GREY  ; color of the new blank row
    xor  cx, cx         ; CX=0000h => top-left corner
    mov  dx, 184Fh      ; bottom-right corner
    int  10h                   ; actually performs scrolling
    pop  dx
    jmp  pc_move
pc_cr:
    xor  dl, dl         ; DL=0 => back to col 0
pc_move:
    mov  bh, 0
    mov  ah, 02h        ; ah = 02h:Set Cursor Position (DH = row, DL = column)
    int  10h                   ; actually moves the cursor
    jmp  pc_done
pc_bell:
    mov  ah, 02h        ;normal DOS print char, for the bell it only beeps & draws nothing
    int  21h
pc_done:
    pop  si             
    pop  dx
    pop  cx
    pop  bx
    pop  ax ;put it back            
    ret   ;return to main or any other caller              
PrintCharacter ENDP


NewLine PROC near
;prints new line (empty line)
    push dx             ;preserving reg
    mov  dl, 0Dh        ;to move the cursor back to col 0 of the current line(Carriage Return)
    call PrintCharacter ;actually performs puttin the cursor back at col 0 OF THE CURRENT LINE not down yet
    mov  dl, 0Ah        ; to move the cursor down one line (line feed)
    call PrintCharacter ; actually performs going down
    pop  dx            
    ret 
NewLine ENDP



PrintString PROC near
; prints a string stored at the address in DX, it ends at the $
; the bytes 01h-04h (C_GOLD, C_CYAN, C_WHITE, C_GREY) are not printed, they just change the color in textAttr
    push ax  ;preserving reg           
    push dx
    push si

    mov  si, dx         ; SI = address of the current byte, used to walk through the string
ps_next:
    mov  al, [si]       ; AL = current byte
    cmp  al, '$'               ; reached the $ ?
    je   ps_done               ; yes: the string is over
    inc  si                    ; SI points to the next byte
    cmp  al, 04h
    ja   ps_print       ; above 04h: a normal character
    cmp  al, 01h
    jb   ps_print       ; below 01h: a normal character
    push bx             ;01h-04h => it is a color code, look its attribute up in colorTable
    mov  bl, al
    xor  bh, bh         ; BH=00, BX = the color code
    mov  al, colorTable[bx]    ; AL = the attribute of that color
    mov  textAttr, al   ; the next characters are printed with this color
    pop  bx
    jmp  ps_next               ; go to the next byte (the code itself is not printed)
ps_print:
    mov  dl, al
    call PrintCharacter ;actually prints the character
    jmp  ps_next
ps_done:
    pop  si
    pop  dx
    pop  ax             
    ret                 
PrintString ENDP



ReadKey PROC near
;Read a user's action(single key press) no echo &stores it in AL
;extended keys (arrows, F1-F10) arrive as 2 codes : 00h then the scan code
;reads both & returns AL = 0 with the scan code in AH, so nothing is left in the keyboard buffer
    mov  ah, 08h        
    int  21h          
    cmp  al, 0          ; first half of an extended key?
    jne  rk_done               ; no: normal key, we are done
    mov  ah, 08h        ; yes: read again to get the scan code
    int  21h
    mov  ah, al         ; AH = scan code
    xor  al, al         ; AL = 0 marks an extended key
rk_done:
    ret
ReadKey ENDP



ClearScreen PROC near
; clears the entire screen and resets the cursor to the top-left corner 
    push ax             ;preserving reg 
    push bx
    push cx
    push dx

    mov  textAttr, ATTR_GREY   ; every screen starts with the normal text color

    ; Step 1: Wipe the screen (blank the 80x25 window)
    mov  ax, 0600h      ; ah = 06h:Scroll Up Window ,al = 00h:Specifies the number of lines to scroll(00 means all)
    mov  bh, 07h        ; set screen color 
    mov  cx, 0000h      ; set top-left corner to row 0, column 0
    mov  dx, 184Fh      ; Sets the coordinates for the bottom-right corner 
    int  10h            ; actually performs clearing 

    ; Step 2: Move cursor back to the start 
    mov  ah, 02h        ;02h (Set Cursor Position).
    mov  bh, 00h        ;display page number (00h is the default active screen page in text mode).

    mov  dx, 0000h   ;Sets the target coordinates for the cursor.  
    int  10h            

    pop  dx             
    pop  cx
    pop  bx
    pop  ax
    ret                 
ClearScreen ENDP        



SetCursor PROC near
;moves the cursor to row DH, column DL (using BIOS)
    push ax             ;preserving reg
    push bx
    mov  bh, 00h        ; display page 0
    mov  ah, 02h        ; ah = 02h:Set Cursor Position
    int  10h                   ; actually moves the cursor
    pop  bx
    pop  ax
    ret
SetCursor ENDP



WaitForKey PROC near
; displays a "press any key" message and pauses the program until the user presses a key
;using ReadKey from basic ops
    push ax             ;preserving reg 
    push dx             

    lea  dx, msgAnyKey  
    call PrintString    
    call ReadKey        ; pauses and waits for any key press (stores it in AL, then ignores it)

    pop  dx             
    pop  ax             
    ret                 
WaitForKey ENDP



WaitForKeyNotes PROC near
; same as WaitForKey but F1 opens the notes, used by the information screens
; returns CF = 1 if the notes were opened & closed (the caller redraws its screen), CF = 0 for any other key
    push ax             ;preserving reg 
    push dx             

    lea  dx, msgAnyKeyNotes
    call PrintString    
    call ReadKey        ; AL = key, if extended: AL = 0 & AH = scan code
    cmp  al, 0          ; extended key?
    jne  wn_other              ; no: just continue
    cmp  ah, KEY_NOTES  ; is it F1?
    jne  wn_other              ; no: just continue
    call EditNotes      ; yes: the notes replace this screen until Esc
    stc                 ; CF = 1: tell the caller to draw its screen again
    jmp  wn_done
wn_other:
    clc                 ; CF = 0: any other key just continues
wn_done:
    pop  dx             ; POP does not change any flag, so CF survives
    pop  ax             
    ret                 
WaitForKeyNotes ENDP



ValidateChoice PROC near
; checks if the character in AL falls between BL (min) and BH (max); returns CF=0 if valid, CF=1 if invalid
    cmp  al, bl         ; compare user's key (AL) with the minimum allowed character
    jb   vc_bad         ; Jump if Below to invalid label
    cmp  al, bh         ; compare user's key (AL) with the maximum allowed character (BH)
    ja   vc_bad         ; Jump if Above to invalid label

    clc                 ; valid choice: Clear Carry Flag (sets CF = 0, meaning "success / no error")
    ret                 

vc_bad:
    stc                 ; invalid choice: Set Carry Flag (sets CF = 1, meaning "error / out of range")
    ret                 
ValidateChoice ENDP
;----------BASIC OPERATIONS PROC-----------------


;----------MAIN MENU -----------------
DisplayMainMenu PROC near
; clears the screen and prints the four main menu options
    push dx                    ;preserving reg 
    call ClearScreen           ; start from a blank screen
    lea  dx, msgMainMenu       
    call PrintString           

    pop  dx                    
    ret
DisplayMainMenu ENDP


MainLoop PROC near
;Games Main loop
;shows the main menu and repeats until the player chooses Exit &confirm

ml_top:
    call DisplayMainMenu  
    
    call ReadKey               ;Giving player a chance for first decision
    mov  bl, '1'               ; lowest allowed key
    mov  bh, '4'               ; highest allowed key 
    call ValidateChoice        
    jnc  ml_valid              ; Jump if No Carry: the key is fine

    ;telling playe to re-enter a correct input
    call NewLine               ; invalid: move below the prompt line
    lea  dx, msgBadChoice      
    call PrintString           ; actually prints the error message
    call NewLine
    call WaitForKey            ; for delay 
    jmp  ml_top                ; show the menu again 
    
;enter when valid
ml_valid:
    call ProcessMainMenuChoice ; act on the key; CF = 1 means "exit"
    jnc  ml_top                ; CF = 0: show the menu again
    ret                        ; CF = 1: back to main, which exits to DOS
MainLoop ENDP



ProcessMainMenuChoice PROC near
;react to player's decision
;AL =x validated menu key
;returns CF = 1 if the player confirmed Exit, CF = 0 otherwise
    push dx                    ;preserving reg 

    cmp  al, '1'
    je   pm_start
    cmp  al, '2'
    je   pm_records
    cmp  al, '3'
    je   pm_instr

    pop  dx                    ; only '4' is left: restore DX
    call ConfirmExit           ; CF = 1 if confirmed, CF = 0 if cancelled
    ret                        ; hand that CF straight to MainLoop

    pm_start:;when 1
    call SelectCase            ; the real screen: it does its own clear, input and return
    jmp  pm_done
    pm_records:;when 2
    call DisplayCaseRecords    ; the real screen: it does its own clear, print and wait
    jmp  pm_done
    pm_instr:;when 3 
    call ShowInstructions      ; the real screen: it does its own clear, print and wait
    pm_done:;when done with case 
    pop  dx                    
    clc                        ; CF = 0 tells MainLoop "show the menu again"
    ret
ProcessMainMenuChoice ENDP


AskYesNo PROC near ;aked when ex:exit
; DX = address of the question; repeats until the player presses Y or N
; returns CF = 1 if the answer is Y, CF = 0 if N; 
    push ax                    ;preserving reg 
    push bx
    push dx

    mov  bx, dx                ; BX keeps the question's address, because DX is reused below
yn_ask:
    call NewLine               
    mov  dx, bx                ; DX = the question
    call PrintString           
    call ReadKey               

    and  al, 0DFh              ; force a lowercase letter to uppercase 
    cmp  al, 'Y'
    je   yn_yes
    cmp  al, 'N'
    je   yn_no

    ; unexpected input: report it and ask again
    call NewLine               
    lea  dx, msgBadYN
    call PrintString           
    call NewLine
    jmp  yn_ask                 

yn_yes:
    stc                        ; CF = 1: the player said Yes
    jmp  yn_done
yn_no:
    clc                        ; CF = 0: the player said No
yn_done:
    pop  dx                    
    pop  bx
    pop  ax
    ret
AskYesNo ENDP


ConfirmExit PROC near
; asks "Are you sure you want to exit?"; returns CF = 1 if Yes, CF = 0 if No; DX is preserved
    push dx ;preserving reg 
    lea  dx, msgConfirmExit    
    call AskYesNo
    pop  dx                   
    ret
ConfirmExit ENDP


ConfirmAbandon PROC near
; asks "Abandon this investigation?"; returns CF = 1 if Yes, CF = 0 if No; DX is preserved
    push dx
    lea  dx, msgConfirmAbandon
    call AskYesNo
    pop  dx
    ret
ConfirmAbandon ENDP

ShowInstructions PROC near
; clears the screen, prints the rules, and waits for a key
    push dx                    ; we load DX with the text address, so save the caller's DX

    call ClearScreen           
    lea  dx, msgInstructions   
    call PrintString           
    call NewLine
    call NewLine               ; blank row before the wait message
    call WaitForKey            ; let the player read

    pop  dx                    
    ret
ShowInstructions ENDP

GetCaseRecord PROC near
; AL = case index (0 = case 1, must be below NUM_CASES)
; returns BX = address of that case's record

    mov  bl, al                ; BL = the case index
    xor  bh, bh                ; BH = 0, so BX holds the index as a full 16-bit number
    ;shl destination, count =>shift left or *2
    shl  bx, 1                 ; MADVENT reference: double the index, because caseTable holds words
    ;shl bx, 1 multiplies the index in BX by 2 (by shifting its bits one position to the left) 
    ;so that it points to the correct memory byte offset in caseTable.
    mov  bx, caseTable[bx]     ; BX = the word stored in the table, which is the record's address
    ret
GetCaseRecord ENDP


InitializeCaseStatuses PROC near
; sets every case's status byte to ST_UNPLAYED initailly
    push bx                    ;preserving reg 
    push cx

    xor  bx, bx                ; making bx==0
    mov  cx, NUM_CASES         ; to loop on all cases and make them unplayed 
    
ic_loop:
    mov  caseStatus[bx], ST_UNPLAYED   ; store 0 in this case's status byte
    inc  bx                    ; move to the next case
    loop ic_loop
    
    pop  cx                    
    pop  bx
    ret
InitializeCaseStatuses ENDP


DisplayCaseStatus PROC near
; AL = case index given before call (like an argument)
; prints that case's status word
    push bx                    ;preserving reg 
    push dx

    mov  bl, al                ; setting bl to case index (pregiven)
    xor  bh, bh                ; setting bh==0
    mov  bl, caseStatus[bx]    ; BL = that case's status code (0, 1 or 2)& BH is still 0
    shl  bx, 1                 ; shift left , because statusText is dw so 2 bytes 
    mov  dx, statusText[bx]    ; load dx with the messge offset
    call PrintString           ; prints Unplayed, Won or Lost

    pop  dx
    pop  bx
    ret
DisplayCaseStatus ENDP


DisplayCaseList PROC near
; prints one line per case: number, title and status in a readable format 
;shown when user asks for case records
    push ax                    ;preserving reg 
    push bx
    push cx
    push dx

    mov  cl, 0                 ; CL = index of the current case, starting at case 1, like an arrray 
dcl_loop:
    mov  al, cl                ; AL = the case index for GetCaseRecord
    call GetCaseRecord         ; BX = address of this case's record

    mov  dl, cl                ; DL = the index
    add  dl, '1'               ; index 0 becomes the character '1' so it is ready to print 
    call PrintCharacter       
    mov  dl, '.'
    call PrintCharacter
    mov  dl, ' '
    call PrintCharacter

    mov  textAttr, ATTR_GOLD   ; case titles are gold (msgBracketOpen sets the color back)
    mov  dx, [bx+F_TITLE]      ; DX = address of the case  title 
    call PrintString           

    lea  dx, msgBracketOpen
    call PrintString           
    mov  al, cl                ; AL = the index again, for the gaem status 
    call DisplayCaseStatus     ; prints Unplayed, Won or Lost
    lea  dx, msgBracketClose
    call PrintString           
    call NewLine

    inc  cl                    ; next case
    cmp  cl, NUM_CASES         ; cheching are we done 
    jb   dcl_loop              ; Jump if Below: we are not done 

    pop  dx                    
    pop  cx
    pop  bx
    pop  ax
    ret
DisplayCaseList ENDP



SelectCase PROC near
; shows the case list, reads a case number, and opens the chosen case
; a finished case can't be reopened
    push ax                    ;preserving reg 
    push bx
    push dx

sc_top:
    call ClearScreen
    lea  dx, msgSelectTitle
    call PrintString           
    call NewLine
    call NewLine
    call DisplayCaseList       ; one line per case with its status
    call NewLine
    lea  dx, msgSelectPrompt1; prints "Choose a case"
    call PrintString           
    mov  dl, NUM_CASES + '0'   ; turns the case count into its ASCII representation
    ;because PrintCharacter expects an ASCII character code in DL
    call PrintCharacter        
    lea  dx, msgSelectPrompt2
    call PrintString           
    call ReadKey               ; AL = the key pressed

    mov  bl, '0'               ; lowest allowed key (0 = go back)
    mov  bh, NUM_CASES + '0'   ; highest allowed key
    call ValidateChoice        ; CF = 0 valid, CF = 1 invalid
    jnc  sc_valid ; is valid

    ;CF = 1 invalid
    call NewLine               ; invalid: report it and show the screen again
    lea  dx, msgBadCase
    call PrintString
    call NewLine
    call WaitForKey
    jmp  sc_top                

sc_valid:; CF = 0 valid
    cmp  al, '0'
    je   sc_done               ; 0 = go back to the main menu

    
    
    sub  al, '1'               ; AL = case index ,not the represented the actaul index 
    mov  bl, al
    xor  bh, bh                ; BX = the index as a 16-bit number
    ;ex: case num=2 AL = 1 BL = 1 BH = 0 BX = 0001h
    cmp  caseStatus[bx], ST_UNPLAYED   ; compare that case's status byte with Unplayed
    je   sc_open               ; unplayed: we can open it

    call NewLine               ; finished(either won or lost ): refuse to open
    lea  dx, msgCaseDone
    call PrintString
    call NewLine
    call WaitForKey
    jmp  sc_top

sc_open:
    mov  currentCase, al       ; remember which case is open
    mov  accusationLocked, 0   ; a fresh case has no accusation yet
    mov  selSuspect, 0         ; 0 means "nothing chosen"
    mov  selWeapon, 0
    mov  selLocation, 0
    call ShowCaseIntroduction  ; the opening screen
    call InvestigationLoop     ; the investigation menu,returns when the investigation ends
    cmp  accusationLocked, 0   ; did the player confirm an accusation 
    ;1- accusationLocked != 0
    jne  sc_done               ; yes: the case is finished, go back to the main menu
    ;2- accusationLocked == 0
    jmp  sc_top                ; no (abandoned): back to the case list

sc_done:
    pop  dx                    
    pop  bx
    pop  ax
    ret
SelectCase ENDP
;----------MAIN MENU -----------------



;----------INVESTIGATION-----------------
ShowCaseIntroduction PROC near
; shows the open case's title, victim and introduction, then waits for a key
    push ax                    ;preserving reg 
    push bx
    push dx

    ;currentcase is saved since select case
    call ClearScreen
    mov  al, currentCase       ; AL = index of the open case
    call GetCaseRecord        ;responsible for locating the selected case's record
   ; BX = address of its record,aka the inc ile

    lea  dx, msgBarOpen; prints "=== "
    call PrintString           
    mov  dx, [bx+F_TITLE]; prints the title
    call PrintString           
    lea  dx, msgBarClose
    call PrintString           
    call NewLine
    call NewLine

    lea  dx, msgVictim; prints "Victim: "
    call PrintString           
    mov  dx, [bx+F_VICTIM]; prints the victim's name
    call PrintString           
    call NewLine
    call NewLine

    mov  dx, [bx+F_INTRO] ; prints the introduction
    call PrintString          
    call NewLine
    call NewLine
    call WaitForKey            ; let the player read, when done press any key to enter next stage 

    pop  dx                    
    pop  bx
    pop  ax
    ret
ShowCaseIntroduction ENDP



DisplayInvestigationMenu PROC near
; clears the screen and shows the open case's title and the investigation options; all registers are preserved
    push ax                   ;preserving reg
    push bx
    push dx

    call ClearScreen
    mov  al, currentCase       ; AL = index of the open case
    call GetCaseRecord         ; BX = address of its record
    lea  dx, msgBarOpen; prints "=== "
    call PrintString           
    mov  dx, [bx+F_TITLE]; prints the title
    call PrintString           
    lea  dx, msgBarClose ; prints " ==="
    call PrintString          
    call NewLine
    call NewLine
    lea  dx, msgInvMenu; actually prints the options and the prompt
    call PrintString           

    pop  dx                    
    pop  bx
    pop  ax
    ret
DisplayInvestigationMenu ENDP


ProcessInvestigationChoice PROC near
; AL = a validated key ('0'-'6')from DisplayInvestigationMenu
; returns CF = 1 if the investigation ends aka player made accusation, CF = 0 to show the menu again

    cmp  al, '0'
    je   pi_abandon            ; 0 = abandon
    cmp  al, '1'
    je   pi_suspects           ; 1 = view suspects
    cmp  al, '2'
    je   pi_weapons            ; 2 = view weapons
    cmp  al, '3'
    je   pi_locations          ; 3 = view locations
    cmp  al, '4'
    je   pi_clues              ; 4 = view clues
    cmp  al, '5'
    je   pi_notes              ; 5 = my notes

    call StartAccusation       ; '6': CF = 1 if confirmed and locked
    ;the game only calculates the verdict after the player confirms the accusation
    jnc  pi_stay               ; cancelled: show the menu again (the verdict is not confirmed)

    push ax                    ; the accusation is locked: AL is reused below, so save AX
    call VerdictEngine         ; compute accusations (murder,crime scence,weapon)
    call DisplayVerdict        ;Displays the accusation results
    ; show the verdict and wait,CF = 1 for a win
    mov  al, ST_LOST           ; assume a loss ?case status code=2
    ;CF = 0 => the player lost =>jump to pi_record, keeping AL =2
    jnc  pi_record             ; CF = 0: keep it
    ;CF = 1 => the player won => continue to the next instruction
    mov  al, ST_WON   ;AL=1         
    
pi_record:
    call UpdateCaseStatus      ; store Won or Lost for this case, AL is preserved
    cmp  al, ST_WON            ; was it a win?
    jne  pi_over               ; no: nothing more to show
    call ShowConfession        ; yes: the murderer confesses, page by page
pi_over:
    pop  ax
    stc                        ; CF = 1: the investigation is over
    ret

pi_stay:
    clc                        ; CF = 0: show the menu again
    ret

pi_suspects:
    call ShowSuspects
    clc
    ret

pi_weapons:
    call ShowWeapons
    clc
    ret

pi_locations:
    call ShowLocations
    clc
    ret

pi_clues:
    call ShowClues
    clc
    ret

pi_notes:
    call EditNotes             ; the notepad: it returns when the player presses Esc
    clc
    ret

pi_abandon:
    call ConfirmAbandon        ; CF = 1 if Yes (leave), CF = 0 if No (stay)
    ret                        ; hand that CF straight to InvestigationLoop
ProcessInvestigationChoice ENDP





InvestigationLoop PROC near
; shows the investigation menu and repeats until the investigation ends
    push ax                    ;preserving reg
    push bx
    push dx

il_top:
    call DisplayInvestigationMenu
    call ReadKey               ; AL = the key pressed ,giving rhe player a chance to choose 

    mov  bl, '0'               ; lowest allowed key
    mov  bh, '6'               ; highest allowed key
    call ValidateChoice        ; CF = 0 valid, CF = 1 invalid
    jnc  il_valid;cf=0

    call NewLine               ; cf=1: report it and show the menu again
    lea  dx, msgBadInv
    call PrintString
    call NewLine
    call WaitForKey
    jmp  il_top                ; the attempt costs nothing

il_valid:
    call ProcessInvestigationChoice   ; CF = 1 means "the investigation ended"
    jnc  il_top                ; CF = 0: show the menu again

    pop  dx                    ; leaving: restore in reverse order
    pop  bx
    pop  ax
    ret
InvestigationLoop ENDP


ShowGroup PROC near
;prints a group of three related entries(Suspects,Weapons,Locations)&thier info
;F1 opens the notes, when closed the same screen is drawn again
;args:
;DX = address of the heading text
;SI = record offset of the group's first NAME word,Determines which group to display


    push ax                   ;preserving reg
    push bx
    push cx
    push dx
    push si
    push di

    mov  di, dx                ; DI keeps the heading address, because DX is reused below
sg_top:
    call ClearScreen
    mov  dx, di                ; DX = the heading
    call PrintString           ; print what is in DX= address of the heading text
    call NewLine
    call NewLine

    mov  al, currentCase       ; AL = index of the open case
    call GetCaseRecord         ; BX = address of its record
    mov  al, '1'               
    mov  cx, GROUP_SIZE        ; CX = entries left to print; LOOP counts it down
sg_loop:
    mov  dl, al
    call PrintCharacter        ; prints the entry number
    mov  dl, '.'
    call PrintCharacter
    mov  dl, ' '
    call PrintCharacter

    mov  dx, [bx+si]           ; DX =actual address of this entry's name string
    call PrintString           ; actually prints the name
    call NewLine
    mov  dx, [bx+si+INFO_DIST] ; DX = address of this entry's info string
    call PrintString           ; actually prints the info
    call NewLine
    call NewLine               

    inc  al                    ; next entry number character
    add  si, 2                 ; next word in the group(+2, not shl because it is *2)
    loop sg_loop               
    sub  si, GROUP_SIZE*2      ; put SI back on the first name word, in case the screen is redrawn
    
    call WaitForKeyNotes       ; F1 opens the notes, any other key leaves the screen
    jc   sg_top                ; CF = 1: back from the notes, draw the same screen again

    pop  di
    pop  si                    
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret
ShowGroup ENDP
;ShowGroup is used below to save duplicating unnecessary code 

ShowSuspects PROC near
; shows the open case's three suspects
    push dx;preserving reg
    push si
    lea  dx, msgHeadSuspects   ; DX = the heading for ShowGroup
    mov  si, F_SNAME           ; SI = where the suspect names start in the record
    call ShowGroup
    pop  si
    pop  dx
    ret
ShowSuspects ENDP


ShowWeapons PROC near
; shows the open case's three weapons
    push dx;preserving reg
    push si
    lea  dx, msgHeadWeapons    ; DX = the heading for ShowGroup
    mov  si, F_WNAME           ; SI = where the weapon names start in the record
    call ShowGroup
    pop  si
    pop  dx
    ret
ShowWeapons ENDP


ShowLocations PROC near
; shows the open case's three crime locations; all registers are preserved
    push dx;preserving reg
    push si
    lea  dx, msgHeadLocations  ; DX = the heading for ShowGroup
    mov  si, F_LNAME           ; SI = where the location names start in the record
    call ShowGroup
    pop  si
    pop  dx
    ret
ShowLocations ENDP


ShowClues PROC near
; shows the open case's clues a page at a time, numbered; stops at the first empty slot
; F1 opens the notes, when closed the same page is drawn again
;args
; AL = clue number character, AH = clues shown on this page, CX = slots left, SI = offset of the current slot

    push ax                    ;preserving reg
    push bx
    push cx
    push dx
    push si
    push di

    mov  al, currentCase       ; AL = index of the open case
    call GetCaseRecord         ; BX = address of its record
    mov  al, '1'               ; AL = the clue number character
    mov  si, F_CLUES           ; SI = where the clue words start in the record
    mov  cx, NUM_CLUES         ; CX = slots left to look at

cl_page:
    call ClearScreen           ; start of a page
    lea  dx, msgHeadClues
    call PrintString           
    call NewLine
    call NewLine
    mov  ah, 0                 
    ; no clues shown on this page yet

cl_loop:
    mov  di, [bx+si]           ; DI =actual address of this slot's clue string
    cmp  byte ptr [di], '$'    ; is the string empty (its first byte is the $)
    je   cl_end                ; yes: there are no more clues

    mov  dl, al;al=lue num
    call PrintCharacter        
    mov  dl, '.'
    call PrintCharacter
    mov  dl, ' '
    call PrintCharacter
    mov  dx, di                ; DX = the clue's address
    call PrintString           
    call NewLine
    call NewLine               

    inc  al                    ; next clue number
    inc  ah                    ; one more clue on this page
    add  si, 2                 ; next word in the record 
    dec  cx                    ; one slot used
    jz   cl_end                ;cx=0=> no slots left: all clues were shown cx=0

    cmp  ah, CLUES_PER_PAGE    ; is the page full? (CLUES_PER_PAGE=4)
    jb   cl_loop               ; no: go back up and print next clue

    ;page is full
    mov  di, [bx+si]           ;peek at the next slot
    cmp  byte ptr [di], '$'    ; is it empty(its first byte is the $)
    je   cl_end                ; it is empty, so there is no need for another page
    call WaitForKeyNotes       ; either ways let the player read this page (F1 = notes)
    jc   cl_again              ; CF = 1: back from the notes, draw this same page again
    jmp  cl_page               ;CF = 0: it is not empty aka clues are not done go make a new page

cl_end:
    call WaitForKeyNotes       ; last page (F1 = notes)
    jnc  cl_exit               ; any other key: leave the screen

cl_again:
    ;back from the notes: go back to the first clue of this page, then draw it again
    mov  dl, ah                ; DL = clues shown on this page, aka how many steps back
cl_back:
    cmp  dl, 0                 ; any steps left?
    jne  cl_step               ; yes: take one step back
    jmp  cl_page               ;no: we are at the start of the page
cl_step:
    dec  al                    ; previous clue number
    sub  si, 2                 ; previous word in the record (-2)
    inc  cx                    ; one more slot left to look at
    dec  dl                    ; one step less
    jmp  cl_back               ; loop back & check again

cl_exit:
    pop  di                    
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret
ShowClues ENDP
;----------INVESTIGATION-----------------


;----------NOTES-----------------
GetNoteBlock PROC near
;calculates the memory address of the notes block belonging to the currently open case
;Block Address=noteArea Address+currentCase*NOTEBLOCK(403 bytes)
; returns BX = address of the open case's notes block 

    push ax                    ;preserving reg
    push dx

    mov  al, currentCase       ; AL = index of the open case
    xor  ah, ah                ;AH=00, AX = the index as a 16-bit number
    mov  bx, NOTE_BLOCK        ; BX = bytes per block
    mul  bx                    ; AX * BX, which is the distance to this case's block
    lea  bx, noteArea          ; BX = address of the first block
    add  bx, ax                ; BX = address of this case's block (DX is 0 here, so only AX is needed)

    pop  dx                    
    pop  ax
    ret
GetNoteBlock ENDP


InitializeNotes PROC near
; empties every case's notes at every launch : length 0 and an empty string
    push bx                    ;preserving reg
    push cx

    lea  bx, noteArea          ; BX = address of the first block
    mov  cx, NUM_CASES         ; CX = blocks left to empty 
in_loop:
    mov  word ptr [bx], 0      ; the length word becomes 0
    mov  byte ptr [bx+2], '$'  ; the text starts with the '$', so it is an empty string
    add  bx, NOTE_BLOCK        ; move to the next case's block
    loop in_loop               

    pop  cx                    
    pop  bx
    ret
InitializeNotes ENDP


NoteRowDown PROC near
;helper of NoteWalk: leaves the current row & starts the next one
;DI = current row, AH = current column (both get updated)
    cmp  di, noteSkip          ; is the row we are leaving on the screen?
    jb   nr_skip               ; Jump if Below: it is scrolled out, nothing to print
    call NewLine               ; yes: actually move the cursor down
nr_skip:
    inc  di                    ; next row
    xor  ah, ah                ; AH=0 => back to column 0
    ret
NoteRowDown ENDP


NoteWalk PROC near
;walks through the notes text & wraps it at NOTE_WIDTH columns
;rows before noteSkip are only counted, the rest are printed at the cursor
;args:
;BX = address of the notes block, noteSkip = rows to leave out
;returns noteRows = rows the text needs (including the row of the insertion point aka the cursor)
    push ax                    ;preserving reg
    push cx
    push dx
    push si
    push di

    mov  cx, [bx]              ; CX = characters left to look at (the saved length)
    xor  si, si                ; SI = index of the current char
    xor  di, di                ; DI = current row
    xor  ah, ah                ; AH = current column
nw_next:
    jcxz nw_end                ; Jump if CX==0: no characters left
    mov  al, [bx+si+2]         ; AL = current char, +2 to skip the length word
    inc  si                    ; next index
    dec  cx                    ; one char less
    cmp  al, 0Dh               ; Carriage Return?
    je   nw_next               ; yes: skip it, the line feed starts the new row
    cmp  al, 0Ah               ; Line Feed?
    je   nw_break
    cmp  ah, NOTE_WIDTH        ; is the row already full?
    jb   nw_put                ; no: put the char on it
    call NoteRowDown           ; yes: wrap to the next row
nw_put:
    cmp  di, noteSkip          ; is this row scrolled out?
    jb   nw_count              ; yes: only count it
    mov  dl, al
    call PrintCharacter        ; actually prints the char
nw_count:
    inc  ah                    ; one more column used
    jmp  nw_next
nw_break:
    call NoteRowDown           ; Enter: start a new row
    jmp  nw_next
nw_end:
    cmp  ah, NOTE_WIDTH        ; is the last row full?
    jb   nw_done               ; no: we are good
    call NoteRowDown           ; yes: the cursor goes to the next row
nw_done:
    inc  di                    ; rows = index of the last row + 1
    mov  noteRows, di          ; save it for DrawNotes

    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  ax
    ret
NoteWalk ENDP


ClearNoteArea PROC near
;blanks only the rows of the notes area, the rest of the screen stays
    push ax                    ;preserving reg
    push bx
    push cx
    push dx

    mov  ax, 0600h             ; ah = 06h:Scroll Up Window ,al = 00h:blank the whole window
    mov  bh, ATTR_GREY         ; set screen color
    mov  cx, NOTE_TOP*256      ; CH = first row of the area, CL = column 0 (*256 puts the row in CH)
    mov  dx, (NOTE_TOP+NOTE_ROWS-1)*256+79   ; DH = last row of the area, DL = column 79
    int  10h                   ; actually performs clearing

    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret
ClearNoteArea ENDP


DrawNotes PROC near
;redraws the notes area, if the text needs more than NOTE_ROWS rows only the last ones are shown
;so the cursor is always visible & ends right after the last char
;args:
;BX = address of the notes block (stays untouched)
    push ax                    ;preserving reg
    push dx

    mov  noteSkip, 0FFFFh      ; 1st pass: FFFFh => every row is skipped, only counting
    call NoteWalk
    mov  ax, noteRows          ; AX = rows the whole text needs
    mov  noteSkip, 0           ; assume everything fits
    cmp  ax, NOTE_ROWS         ; does it fit?
    jbe  dn_draw               ; Jump if Below or Equal: yes
    sub  ax, NOTE_ROWS         ; no: AX = rows scrolled out at the top
    mov  noteSkip, ax
dn_draw:
    call ClearNoteArea         ; erase the old text
    mov  dh, NOTE_TOP          ; DH = first row of the notes area
    xor  dl, dl                ; DL = column 0
    call SetCursor
    mov  textAttr, ATTR_WHITE  ; notes are written in white
    call NoteWalk              ; 2nd pass: actually prints the rows that are left

    pop  dx
    pop  ax
    ret
DrawNotes ENDP


EditNotes PROC near
; the notes screen: shows the open case's saved notes, then lets the player type until Esc
; notes are stored after every key, so Esc has nothing left to save
;args:
; BX = address of the notes block, SI = number of characters stored so far
    push ax                    ;preserving reg
    push bx
    push dx
    push si
    
    ;print the title, help line & footer, the notes area is between them
    call ClearScreen
    lea  dx, msgNotesHead
    call PrintString           
    call NewLine
    lea  dx, msgNotesHelp
    call PrintString           
    mov  dh, NOTE_TOP+NOTE_ROWS ; DH = the row under the notes area
    xor  dl, dl
    call SetCursor
    lea  dx, msgRule
    call PrintString           ; prints the separator line
    mov  dh, 24                ; DH = 24 aka last screen row
    xor  dl, dl
    call SetCursor
    lea  dx, msgNotesFoot
    call PrintString           

    call GetNoteBlock          ; BX = block of the open case
    mov  si, [bx]              ; SI = the saved length, so new text continues after the old
    call DrawNotes             ; shows the saved text (only the end of it if it is long)

;we have 4 types of keybod input (Esc ,Enter & Backspace ,printable ASCII characters ,everything else)
ed_key:
    call ReadKey               ; AL = the key pressed, extended keys come as AL = 0
    cmp  al, 1Bh               ; Esc?
    je   ed_done
    cmp  al, 0Dh               ; Enter?
    je   ed_enter              ; new line
   ;enter in dos 0Dh = Carriage Return   0Ah = Line Feed
    cmp  al, 08h               ; Backspace?
    je   ed_back
    cmp  al, 0                 ; extended key(arrows, function keys)? ReadKey already read its 2nd code
    je   ed_bad
    cmp  al, 20h
    jb   ed_bad                ; below a space: a control key we don't accept
    cmp  al, 7Eh
    ja   ed_bad                ; above '~': not a plain character
    cmp  al, '$'
    je   ed_bad                ; '$' would end the string, so it can't be stored

    cmp  si, NOTE_CHARS        ; is there room for one more character?
    jae  ed_bad                ; no: the notes are full
    mov  [bx+si+2], al         ; store the character at the end of the text
    inc  si                    ; the text is one character longer
    jmp  ed_store              ; save & redraw

ed_enter:
    cmp  si, NOTE_CHARS-1      ; a line break needs 2 bytes so check if we still have space 
    jae  ed_bad
    mov  byte ptr [bx+si+2], 0Dh   ; carriage return
    mov  byte ptr [bx+si+3], 0Ah   ; line feed
    add  si, 2                 ; the text is two bytes longer
    jmp  ed_store              ; save & redraw

ed_back:
    cmp  si, 0                 ; check if there is anything to delete
    je   ed_key                ; nothing to delete: wait for another key
    dec  si                    ; remove the last char
    cmp  byte ptr [bx+si+2], 0Ah   ; was it the line feed of an Enter?
    jne  ed_store              ; no: only one byte to remove
    dec  si                    ; yes: remove its carriage return too
    jmp  ed_store

ed_bad:
    mov  dl, 07h               ; 07h = bell
    call PrintCharacter        ; actually beeps, nothing is stored or drawn
    jmp  ed_key

ed_store:
    mov  [bx], si              ; save the new length
    mov  byte ptr [bx+si+2], '$'   ; end the text with the $ in the memory ,that's why an extra bytr was saved
    call DrawNotes             ; actually shows the change
    jmp  ed_key

ed_done:
    mov  textAttr, ATTR_GREY   ; back to the normal text color

    pop  si                   
    pop  dx
    pop  bx
    pop  ax
    ret
EditNotes ENDP
;----------NOTES-----------------


;----------ACCUSATION-----------------
SelectOption PROC near
; shows "n. name" for each entry and reads 1-3(accusations), or 0 to cancel
;so first like ShowGroup 
; returns CF = 0 and AL = the choice (1-3), or CF = 1 if cancelled
;args:
; DX = address of the heading; SI = record offset of the group's first NAME word


    push bx                   ;preserving reg
    push cx
    push dx
    push si
    push di

    mov  di, dx                ; DI keeps the heading address, because DX is reused below
so_top:
    call ClearScreen
    mov  dx, di                ; DX = the heading
    call PrintString           ; prints the heading
    call NewLine
    call NewLine

    mov  al, currentCase       ; AL = index of the open case
    call GetCaseRecord         ; BX = address of its record
    mov  al, '1'               ; AL = the entry number character
    ; the calls below preserve AL
    mov  cx, GROUP_SIZE        ; CX = entries left to print
so_loop:
    mov  textAttr, ATTR_CYAN   ; the number is a selection, so it is cyan
    mov  dl, al
    call PrintCharacter        
    mov  dl, '.'
    call PrintCharacter
    mov  dl, ' '
    call PrintCharacter
    mov  textAttr, ATTR_WHITE  ; the name is white
    mov  dx, [bx+si]           ; DX =actaul address of this entry's name string
    call PrintString           
    call NewLine
    inc  al                    ; next entry number character
    add  si, 2                 ; next word in the group
    loop so_loop               
    sub  si, GROUP_SIZE*2      ; put SI back on the first name word, in case the menu is redrawn
    ;taking accusation
    call NewLine
    lea  dx, msgOptPrompt
    call PrintString           
    call ReadKey               ; AL = the key pressed aka the accustaion

    mov  bl, '0'               ; lowest allowed key (0 = cancel)
    mov  bh, GROUP_SIZE + '0'  ; highest allowed key in this case 3 
    call ValidateChoice        ; CF = 0 valid, CF = 1 invalid
    jnc  so_valid
    ; invalid: report it and show the menu again
    call NewLine               
    lea  dx, msgBadOpt
    call PrintString
    call NewLine
    call WaitForKey
    jmp  so_top                ;print and take accusation again

so_valid:
    ;AL currently contains an ASCII character(the input format)
    cmp  al, '0'
    je   so_cancel
    ;did not enter 0
    sub  al, '0'               ; to extract the int out of the char
    clc                        ; CF = 0: a choice was made
    jmp  so_done
so_cancel:
    stc                        ; CF = 1: the player cancelled
so_done:
    pop  di                    
    pop  si
    pop  dx
    pop  cx
    pop  bx
    ret
SelectOption ENDP


PrintChoiceName PROC near
;to print the accusation 
; AL = a choice (1-3)
; SI = record offset of the group's first NAME word

    push ax                    ;preserving reg
    push bx
    push dx
    push si

    mov  dl, al                ;kep the choive safe because AL is reused next
    mov  al, currentCase       ; AL = index of the open case
    call GetCaseRecord         ; BX = address of its record
    xor  dh, dh                ; DH=00,DX = the choice as a 16-bit number
    dec  dx                    ; DX = choice - 1 (the first entry is at distance 0 because it is an arrat)
    shl  dx, 1                 ; DX = distance in bytes, because each word is 2 bytes
    add  si, dx                ; SI = offset of the chosen name word
    mov  dx, [bx+si]           ; DX = address of the chosen name string
    call PrintString           ; actually prints the name

    pop  si                    
    pop  dx
    pop  bx
    pop  ax
    ret
PrintChoiceName ENDP


ShowAccusationSummary PROC near
; shows the three chosen names, one per line; all registers are preserved
    push ax                    ; save everything we change
    push dx
    push si

    call ClearScreen
    lea  dx, msgSummaryHead
    call PrintString           ; prints the heading
    call NewLine
    call NewLine

    lea  dx, msgSumSuspect
    call PrintString           ; prints "Murderer: "
    mov  al, selSuspect        ; AL = the chosen suspect number
    mov  si, F_SNAME
    call PrintChoiceName       ; prints the suspect's name
    call NewLine

    lea  dx, msgSumWeapon
    call PrintString           ; prints "Weapon:   "
    mov  al, selWeapon
    mov  si, F_WNAME
    call PrintChoiceName
    call NewLine

    lea  dx, msgSumLocation
    call PrintString           ; prints "Location: "
    mov  al, selLocation
    mov  si, F_LNAME
    call PrintChoiceName
    call NewLine

    pop  si                    ; restore in reverse order
    pop  dx
    pop  ax
    ret
ShowAccusationSummary ENDP


StartAccusation PROC near
; runs the three selections, shows a summary and asks for confirmation
; returns CF = 1 if the accusation was confirmed and locked, CF = 0 if cancelled at any step
; AX, DX and SI are preserved
    push ax                    ; save the caller's registers
    push dx
    push si

    lea  dx, msgSelSuspect     ; step 1: the suspect
    mov  si, F_SNAME
    call SelectOption          ; CF = 1 if cancelled, else AL = 1-3
    jc   sa_cancel             ; nothing between the call and the jump can change CF
    mov  selSuspect, al        ; store the choice 

    lea  dx, msgSelWeapon      ; step 2: the weapon
    mov  si, F_WNAME
    call SelectOption
    jc   sa_cancel
    mov  selWeapon, al

    lea  dx, msgSelLocation    ; step 3: the location
    mov  si, F_LNAME
    call SelectOption
    jc   sa_cancel
    mov  selLocation, al

    call ShowAccusationSummary ; show what was chosen
    lea  dx, msgConfirmAccuse
    call AskYesNo              ; CF = 1 if Yes, CF = 0 if No
    jnc  sa_cancel             ; No: cancel

    mov  accusationLocked, 1   ; confirmed: from now on there is no second attempt
    stc                        ; CF = 1: locked
    jmp  sa_done

sa_cancel:
    mov  selSuspect, 0         ; forget the choices: 0 means "nothing chosen"
    mov  selWeapon, 0
    mov  selLocation, 0
    clc                        ; CF = 0: cancelled, nothing was consumed

sa_done:
    pop  si                    ; POP does not change any flag, so CF survives
    pop  dx
    pop  ax
    ret
StartAccusation ENDP
;----------ACCUSATION-----------------


;----------VERDICT-----------------
CheckSuspect PROC near
; compares selSuspect with the open case's correct suspect; resSuspect = 1 (TRUE) or 0 (FALSE)
; all registers are preserved
    push ax                    ;preserving reg
    push bx

    mov  bl, currentCase       ; BL = index of the open case
    xor  bh, bh                ; BH=00,BX = the index as a 16-bit number
    mov  al, solSuspect[bx]    ; MADVENT reference: AL = the stored answer for this case
    cmp  al, selSuspect        ; compare it with the player's choice; the flags remember the result
    mov  resSuspect, 0         ; assume FALSE
    jne  cs_done               ; not equal: FALSE is already stored
    mov  resSuspect, 1         ; equal: TRUE
cs_done:
    pop  bx                    
    pop  ax
    ret
CheckSuspect ENDP


CheckWeapon PROC near
; compares selWeapon with the open case's correct weapon, resWeapon = 1 (TRUE) or 0 (FALSE)

    push ax
    push bx

    mov  bl, currentCase
    xor  bh, bh
    mov  al, solWeapon[bx]     ; AL = the stored answer for this case
    cmp  al, selWeapon
    mov  resWeapon, 0          ; assume FALSE
    jne  cw_done
    mov  resWeapon, 1          ; equal: TRUE
cw_done:
    pop  bx
    pop  ax
    ret
CheckWeapon ENDP


CheckLocation PROC near
; compares selLocation with the open case's correct location, resLocation = 1 (TRUE) or 0 (FALSE)

    push ax
    push bx

    mov  bl, currentCase
    xor  bh, bh
    mov  al, solLocation[bx]   ; AL = the stored answer for this case
    cmp  al, selLocation
    mov  resLocation, 0        ; assume FALSE
    jne  cl2_done
    mov  resLocation, 1        ; equal: TRUE
cl2_done:
    pop  bx
    pop  ax
    ret
CheckLocation ENDP


VerdictEngine PROC near
; runs all three comparisons, always all three, and leaves the flags in resSuspect, resWeapon, resLocation

    call CheckSuspect          ; each check preserves its registers and ignores the others' results
    call CheckWeapon
    call CheckLocation
    ret
VerdictEngine ENDP


DetermineOutcome PROC near
; reads the three flags; returns CF = 1 if all are TRUE (win), CF = 0 otherwise
    push ax                    
    
    mov  al, resSuspect        ; AL = 1 or 0
    and  al, resWeapon         ; bit 0 stays 1 only if both are 1
    and  al, resLocation       ; bit 0 stays 1 only if all three are 1
    shr  al, 1                 ; shift bit 0 out into the carry flag: CF = 1 only if all three were TRUE

    pop  ax                    
    ret
DetermineOutcome ENDP


PrintTrueFalse PROC near
; AL = a result flag (1 or 0); prints TRUE or FALSE; all registers are preserved
    push dx

    lea  dx, msgFalse          ; assume FALSE (LEA does not change flags)
    cmp  al, 0
    je   ptf_show              ; the flag is 0: keep FALSE
    lea  dx, msgTrue           ; otherwise TRUE
ptf_show:
    call PrintString           ; actually prints the word

    pop  dx
    ret
PrintTrueFalse ENDP


DisplayVerdict PROC near
; shows the three TRUE/FALSE lines and the CORRECT/INCORRECT banner, then waits for a key
; returns CF = 1 if all three were TRUE (a win), CF = 0 otherwise
    push ax  ;preserving reg                  
    push dx
    push si

    call ClearScreen
    lea  dx, msgVerdictHead
    call PrintString           ; prints the heading
    call NewLine
    call NewLine

    lea  dx, msgSumSuspect
    call PrintString           ; prints "Murderer: "
    mov  al, selSuspect        ; AL = the player's choice
    mov  si, F_SNAME
    call PrintChoiceName       ; prints the name the player chose
    lea  dx, msgDash
    call PrintString           ; prints "  -  "
    mov  al, resSuspect        ; AL = 1 or 0
    call PrintTrueFalse        ; prints TRUE or FALSE
    call NewLine

    lea  dx, msgSumWeapon
    call PrintString           ; prints "Weapon:   "
    mov  al, selWeapon
    mov  si, F_WNAME
    call PrintChoiceName
    lea  dx, msgDash
    call PrintString
    mov  al, resWeapon
    call PrintTrueFalse
    call NewLine

    lea  dx, msgSumLocation
    call PrintString           ; prints "Location: "
    mov  al, selLocation
    mov  si, F_LNAME
    call PrintChoiceName
    lea  dx, msgDash
    call PrintString
    mov  al, resLocation
    call PrintTrueFalse
    call NewLine
    call NewLine

    call DetermineOutcome      ; CF = 1 for a win
    lea  dx, msgBannerLose     ; assume the loss banner (LEA does not change flags)
    jnc  dv_banner             ; CF = 0: keep it
    lea  dx, msgBannerWin      ; otherwise the win banner
dv_banner:
    call PrintString           ; actually prints the banner
    call NewLine
    call NewLine
    call WaitForKey            ; let the player read

    call DetermineOutcome      ; the flags above were lost during printing, so ask again: CF = 1 for a win

    pop  si                    
    pop  dx
    pop  ax
    ret
DisplayVerdict ENDP


UpdateCaseStatus PROC near
; AL = the new status code (ST_WON or ST_LOST); stores it for the open case; all registers are preserved
    push bx

    mov  bl, currentCase       ; BL = index of the open case
    xor  bh, bh                ; BX = the index as a 16-bit number
    mov  caseStatus[bx], al    ; store the status byte for this case

    pop  bx
    ret
UpdateCaseStatus ENDP
;----------VERDICT-----------------


;----------REPORTS-----------------
ShowConfession PROC near
; shows the open case's confession one page at a time; stops at the first empty page

    push ax;preserving reg                    
    push bx
    push cx
    push dx
    push si
    push di

    mov  al, currentCase       ; AL = index of the open case
    call GetCaseRecord         ; BX = address of its record, kept for the whole procedure
    mov  si, F_CONF            ; SI = where the confession page words start in the record
    mov  cx, CONF_PAGES        ; CX = pages left to look at
conf_page:
    mov  di, [bx+si]           ; DI = address of this page's string
    cmp  byte ptr [di], '$'    ; is the page empty (its first byte is the terminator)?
    je   conf_end              ; yes: the confession is over

    call ClearScreen
    mov  dx, di                ; DX = the page text
    call PrintString           ; actually prints the page
    call NewLine
    call NewLine
    call WaitForKey            ; let the player read

    add  si, 2                 ; next page word (each word is 2 bytes)
    loop conf_page             ; CX = CX - 1, jump back while CX is not 0

conf_end:
    pop  di                    ; restore in reverse order
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret
ShowConfession ENDP


DisplayCaseRecords PROC near
; shows every case with its status (Unplayed, Won or Lost), then waits for a key; all registers are preserved
    push dx                    

    call ClearScreen
    lea  dx, msgRecordsHead
    call PrintString           ; actually prints the heading
    call NewLine
    call NewLine
    call DisplayCaseList       ; reused: one line per case with its status
    call NewLine
    call WaitForKey            ; let the player read

    pop  dx                   
    ret
DisplayCaseRecords ENDP
;----------REPORTS-----------------


END main