
INCLUDE Irvine32.inc

.data

titleMsg BYTE "========== WHACK A MOLE ==========",0
menuMsg BYTE 0Dh,0Ah,"1. Start Game",0Dh,0Ah,
             "2. Exit",0Dh,0Ah,
             "Enter choice: ",0

difficultyMsg BYTE 0Dh,0Ah,"Select Difficulty",0Dh,0Ah,
                   "1. Easy",0Dh,0Ah,
                   "2. Medium",0Dh,0Ah,
                   "3. Hard",0Dh,0Ah,
                   "4. Back to Menu",0Dh,0Ah,
                   "Enter choice: ",0

scoreMsg BYTE "Score: ",0
livesMsg BYTE "     Lives: ",0
boardMsg BYTE 0Dh,0Ah,"Hit the mole using keys 1 to 9!",0Dh,0Ah,0

moleText BYTE "[M] ",0
normalText BYTE "[",0
endText BYTE "] ",0

gameOverMsg BYTE 0Dh,0Ah,"========== GAME OVER ==========",0
finalScoreMsg BYTE 0Dh,0Ah,"Final Score: ",0
replayMsg BYTE 0Dh,0Ah,"1. Play Again",0Dh,0Ah,
               "2. Main Menu",0Dh,0Ah,
               "3. Exit",0Dh,0Ah,
               "Enter choice: ",0

score DWORD 0
lives DWORD 3

molePos DWORD 0
previousPos DWORD 0

cellNum DWORD 1
rowCount DWORD 0

moveInterval DWORD 0

startTime DWORD 0
lastMoveTime DWORD 0
currentTime DWORD 0

.code

; =================================================
; MAIN
; =================================================

main PROC

    call Randomize

MainMenu:

    call Clrscr

    mov edx, OFFSET titleMsg
    call WriteString

    mov edx, OFFSET menuMsg
    call WriteString

    call ReadInt

    cmp eax, 1
    je SelectDifficulty

    cmp eax, 2
    je ExitProgram

    jmp MainMenu

SelectDifficulty:

    call DifficultyMenu

    cmp eax, 0
    je MainMenu

StartGame:

    call InitializeGame
    call GameLoop

    call GameOver

    cmp eax, 1
    je StartGame

    cmp eax, 2
    je MainMenu

    jmp ExitProgram

ExitProgram:

    exit

main ENDP


; =================================================
; DIFFICULTY MENU
; =================================================

DifficultyMenu PROC

DifficultyAgain:

    call Clrscr

    mov edx, OFFSET difficultyMsg
    call WriteString

    call ReadInt

    cmp eax, 1
    je EasyMode

    cmp eax, 2
    je MediumMode

    cmp eax, 3
    je HardMode

    cmp eax, 4
    je BackMenu

    jmp DifficultyAgain

EasyMode:

    mov moveInterval, 1600
    mov eax, 1
    ret

MediumMode:

    mov moveInterval, 1200
    mov eax, 1
    ret

HardMode:

    mov moveInterval, 800
    mov eax, 1
    ret

BackMenu:

    mov eax, 0
    ret

DifficultyMenu ENDP


; =================================================
; INITIALIZE GAME
; =================================================

InitializeGame PROC

    mov score, 0
    mov lives, 3
    mov previousPos, 0

    ret

InitializeGame ENDP


; =================================================
; GENERATE RANDOM MOLE POSITION
; =================================================

GenerateMole PROC

GenerateAgain:

    mov eax, 9
    call RandomRange

    inc eax

    cmp eax, previousPos
    je GenerateAgain

    mov molePos, eax
    mov previousPos, eax

    ret

GenerateMole ENDP


; =================================================
; DISPLAY SCORE AND LIVES
; =================================================

DisplayStatus PROC

    mov edx, OFFSET scoreMsg
    call WriteString

    mov eax, score
    call WriteDec

    mov edx, OFFSET livesMsg
    call WriteString

    mov eax, lives
    call WriteDec

    call Crlf

    ret

DisplayStatus ENDP


; =================================================
; DISPLAY ONE CELL
; =================================================

DisplayCell PROC

    mov eax, cellNum

    cmp eax, molePos
    je ShowMole

    mov edx, OFFSET normalText
    call WriteString

    mov eax, cellNum
    call WriteDec

    mov edx, OFFSET endText
    call WriteString

    ret

ShowMole:

    mov edx, OFFSET moleText
    call WriteString

    ret

DisplayCell ENDP


; =================================================
; DISPLAY BOARD
; =================================================

DisplayBoard PROC

    mov cellNum, 1
    mov rowCount, 0

BoardLoop:

    call DisplayCell

    inc rowCount

    cmp rowCount, 3
    jne NextCell

    call Crlf
    mov rowCount, 0

NextCell:

    inc cellNum

    cmp cellNum, 10
    jl BoardLoop

    ret

DisplayBoard ENDP


; =================================================
; REFRESH GAME SCREEN
; =================================================

RefreshScreen PROC

    call Clrscr

    call DisplayStatus

    mov edx, OFFSET boardMsg
    call WriteString

    call DisplayBoard

    ret

RefreshScreen ENDP


; =================================================
; GAME LOOP
; =================================================

GameLoop PROC

RoundStart:

    cmp lives, 0
    je EndGame

    ; Generate first mole of this round

    call GenerateMole

    ; Start the 15-second timer

    call GetMseconds

    mov startTime, eax
    mov lastMoveTime, eax

    call RefreshScreen


GameCheck:

    ; Check keyboard continuously

    call ReadKey

    ; No key pressed

    jz CheckTime

    ; Accept only keys 1 to 9

    cmp al, '1'
    jb CheckTime

    cmp al, '9'
    ja CheckTime

    ; Convert ASCII to number

    sub al, '0'
    movzx eax, al

    ; Compare key with current mole position

    cmp eax, molePos
    je CorrectHit

    ; Wrong position: lose one life

    dec lives

    ; Reset timer after wrong move

    call GetMseconds
    mov startTime, eax
    mov lastMoveTime, eax

    call RefreshScreen

    jmp RoundStart


CorrectHit:

    ; Add 10 points

    add score, 10

    ; Reset timer after correct move

    call GetMseconds
    mov startTime, eax
    mov lastMoveTime, eax

    ; Generate a new mole position

    call GenerateMole

    ; Update screen

    call RefreshScreen

    jmp GameCheck


CheckTime:

    call GetMseconds

    mov currentTime, eax

    ; Check whether 15 seconds have passed

    mov eax, currentTime
    sub eax, startTime

    cmp eax, 15000
    jae MoleEscaped

    ; Check whether mole should move

    mov eax, currentTime
    sub eax, lastMoveTime

    cmp eax, moveInterval
    jb GameCheck

    ; Update last movement time

    mov eax, currentTime
    mov lastMoveTime, eax

    ; Generate next mole position

    call GenerateMole

    call RefreshScreen

    jmp GameCheck


MoleEscaped:

    ; Player did not make a valid move within 15 seconds

    dec lives

    jmp RoundStart


EndGame:

    ret

GameLoop ENDP


; =================================================
; GAME OVER
; =================================================

GameOver PROC

    call Clrscr

    mov edx, OFFSET gameOverMsg
    call WriteString

    mov edx, OFFSET finalScoreMsg
    call WriteString

    mov eax, score
    call WriteDec

    mov edx, OFFSET replayMsg
    call WriteString

    call ReadInt

    cmp eax, 1
    je PlayAgain

    cmp eax, 2
    je MainMenuChoice

    mov eax, 3
    ret

PlayAgain:

    mov eax, 1
    ret

MainMenuChoice:

    mov eax, 2
    ret

GameOver ENDP

END main
