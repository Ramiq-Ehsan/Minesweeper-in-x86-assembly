INCLUDE irvine32.inc

;========================================================================================;
;																						 ;
;									DATA SEGMENT										 ;
;																						 ;
;========================================================================================;

.data
; Minecount = 8
DBOARD BYTE 8 Dup (8 DUP('.'))
TBOARD BYTE 8 Dup(8 DUP(0))

DisplayMessage BYTE "   MINESWEEPER - Ramiq Ehsan 25K-0863",0
ForCenteringmsg BYTE "                     ",0
ForCenteringBoard BYTE "                  ",0
ForCenteringBoard2 BYTE "   ", 0
 
InputPrompt BYTE "Enter coordinates [row col]: ",0
InputPrompt2 BYTE "Enter command [R/F]: ",0
row DWORD ?
col DWORD ?
cmd DWORD ?

LoseMessage BYTE "YOU LOSE", 0
winMessage BYTE " YOU WIN",0

;========================================================================================;
;																						 ;
;									CODE SEGMENT										 ;
;																						 ;
;========================================================================================;
.code

;===========INITIALIZE BOARD==============================
;Receives: Nothing
;Returns: Places Mines and Clues on TBOARD using helper functions


initializeBoard PROC 
	call PlaceMines
	call PlaceClues
	ret
initializeBoard ENDP

;=====================PlaceMines==========================
;Recieves: Nothing
;Does: Places 8 mines on TBOARD randomly

PlaceMines PROC
	push ecx
    push eax
    mov ecx, 8

	L1: 
        mov eax, 64
        call RandomRange
        CMP TBoard[eax], 'M'
        je L1
        mov TBoard[eax],'M'
    loop L1

    pop eax
    pop ecx
    ret
PlaceMines ENDP

;====================PLACECLUES FUNCTION==================
;Recieves: Nothing
;Does: Iterates through Array, calls checkAdjacentMines, 
;	   then replaces TBOARD value with return value

PlaceClues PROC USES ecx esi
	

	mov ecx, 64
	mov esi, 0
	l1:
		push esi	
		call checkAdjacentMines 
		cmp eax, 0
		je skip
		mov TBOARD[esi], al

		skip: inc esi
	loop l1

	
	ret
PlaceClues ENDP

;===================CHECK_ADJACENT_MINES FUNCTION==========
;Receives: 1D index pf a cell in stack
;DOES: checks all adjacent cells for the mines
;Returns: EAX = number of adjacent mines

index EQU [ebp+8]

checkAdjacentMines PROC USES edx ebx
	Local OY: SDWORD, OX: SDWORD, Curr: SDWORD
	
	mov OY, -2
	mov eax, 0
	mov edx, index
	Cmp TBOARD[edx], 'M'
	je Stop

	mov ebx, edx	
	AND ebx, 00000111b
	
	Outer:
		inc OY
		CMP OY, 1
		jg Stop
		
		mov OX, -2

		mov edx, OY
		shl edx, 3
		add edx, index
		mov curr, edx     ; curr = index + OY*8

		cmp curr, 0
		jl outer

		cmp curr, 63
		jg outer

		

		inner:
			inc OX
			cmp OX, 1
			jg Outer

			mov edx, ebx
			add edx, OX
			CMP edx, 0
			jl inner
			CMP edx, 7
			jg inner

			mov edx, curr
			add edx, OX

			cmp TBOARD[edx], 'M'
			jne NotTrue
			inc eax	

			NotTrue:

			cmp OX, 1
			jl inner

		cmp OY, 1
		jl Outer

	STOP: 
		ret 4
checkAdjacentMines ENDP


;=====================GETVALUE FUNCTION====================
;Recieves: Variables row and col
;Returns: 1D Array[index] equivalent to 2D Array[row, col] 


getValue PROC 
	mov eax, row
	shl eax, 3
	add eax, col
	ret
getValue ENDP

;=================DISPLAYBOARD FUNCTION (D-BOARD)===============
;Recieves: Nothing
;Returns: Displays DBOARD'


displayBoard PROC
	push edx
	push ecx
	push esi
	push eax
	mov ecx, 8
	mov esi, offset DBoard
	mov eax, 0
	mov edx, offset forCenteringmsg
		call writestring
	mov edx, offset displaymessage
	call writestring
	call crlf
	call crlf

	mov edx, offset forCenteringmsg
	call writestring
	
	push ecx
	push eax
	mov ecx, 8
	mov eax, 0
	l1:
		push eax	
		mov al, ' '
		call writechar
		pop eax
		
		call writedec
		
		inc eax

	loop l1
	call crlf
	pop eax
	pop ecx

	mov eax, 0

	displayCol:
		
		
		mov edx, offset forCenteringBoard
		call writestring
		call writedec
		inc eax
		push eax
		mov edx, offset forCenteringBoard2
		call writestring
		push ecx
		mov ecx, 8
		displayRow:
			mov al, [esi]
			CMP al, '.'
			je ischar
			CMP al, 'F'
			je ischar
			CMP al, 'M'
			je ischar

			cmp al, 0
			jne isNotEmpty

			mov al, ' '
			call writechar

			jmp next
			isNotEmpty:
			call writedec
			
			jmp next
			ischar:
			call writechar

			next:
			mov al, " "
			call writechar
			inc esi
		loop displayRow
		pop ecx
		pop eax
		call crlf
	loop displayCol
	call crlf
	pop eax
	pop esi
	pop ecx
	pop edx
	ret
displayBoard ENDP

;==========================HANDLEINPUT FUNCTION========================
;recieves: nothing
;returns: row, col, cmd

handleInput PROC USES eax edx
	
	mov edx, offset inputPrompt
	call writestring
	call readchar
	movzx eax, al
	
	call writechar
	sub al, '0'
	mov row, eax
	
	cmp row, 0
	jl stop

	cmp row, 7
	jg stop

	mov al, ' '
	call writechar
	call readchar
	movzx eax, al
	call writechar
	sub al, '0'
	mov col, eax
	

	cmp col, 0
	jl stop

	cmp col, 7
	jg stop
	
	call crlf
	

	mov edx, offset InputPrompt2
	call writestring
	call readchar
	movzx eax, al
	call writechar
	mov cmd, eax
	mov eax ,500
	call delay

	AND cmd, 0DFh
	cmp cmd, 'W'
	je winscreen

	cmp cmd, 'Q'
	je stop

	cmp cmd, 'L'
	je losescreen

	cmp cmd, 'R'
	jne flag
	call reveal
	ret

	flag:
	cmp cmd, 'F'
	jne stop
	call ToggleFlag

	stop:
	ret
handleInput ENDP

;==================TOGGLEFLAG FUNCTION=============
;recieves: row, col
;Does: Toggles Flag on the display board
;
toggleflag PROC USES eax

	call getValue
	

	CMP DBOARD[eax], '.'
	je toggleon

	CMP DBOARD[eax], 'F'
	je toggleoff
	jne stop


	toggleon: 
	mov DBOARD[eax], 'F'

	jmp stop
	toggleoff:
	mov DBOARD[eax], '.'

	stop:
	ret
toggleflag ENDP

;===================REVEAL FUNCTION================
; Receives: row, col
; Does: copies relative value of TBOARD into DBOARD
reveal PROC USES eax edx ecx ebx
	call getValue

	cmp DBOARD[eax], 'F'
	je stop

	cmp DBOARD[eax], 0
	je stop

	cmp TBOARD[eax], 0
	je recursive

	mov dl, TBOARD[eax]
	mov DBOARD[eax], dl
	jmp stop

	recursive:
	mov dl, TBOARD[eax]
	mov DBOARD[eax], dl

	mov ecx, -1
	outer:
	push row
	
	push ecx
	add row, ecx

	cmp row, 0
	jl skipouter
	cmp row, 7
	jg skipouter

	mov ecx, -1	
		inner:
			push col
			add col, ecx
			
			cmp col, 0
			jl skipInner
			cmp col, 7
			jg skipInner

			call reveal

			skipInner:
			pop col
			inc ecx
			cmp ecx, 1
			jle inner

	skipOuter:
	pop ecx
	pop row
	inc ecx
	cmp ecx,1
	jle outer
		

	stop:
	ret
reveal ENDP

;==================CHECK_END_CONDITIONS FUNCTION=================
;receives: nothing
;Does: checks for win/loss conditions then prints relevant screen
checkEndConditions PROC USES ecx esi eax
	
	mov ecx, 64
	mov esi, 0
	mov eax, 0
	
	l1:
		cmp DBOARD[esi], 'M'
		je loseScreen

		cmp DBOARD[esi], '.'
		je next

		cmp DBOARD[esi], 'F'
		je next

		inc eax

		next:
		inc esi
	loop l1

	cmp eax, 56
	jne stop

	winscreen::
		call clrscr
		mov ecx, 150
		MessageLoop2:
		mov edx, offset forCenteringBoard
		call writestring
		mov edx, offset Winmessage
		call writestring
		loop MessageLoop2
		jmp inf
		
	
	jmp stop
	loseScreen::
		call clrscr

		mov ecx, 150
		MessageLoop:
		mov edx, offset forCenteringBoard
		call writestring
		mov edx, offset losemessage
		call writestring
		loop MessageLoop

		inf:
		mov eax, 0FFFFFFFFh
		call delay

	stop:
	ret
checkEndConditions ENDP


;==========================MAIN FUNCTION================================
; Game Initialization: Calls initializeBoard 
; GameLoop: Calls displayBoard, calls handleinput, calls CheckEndConditions.

main PROC
		
		call Randomize
		call initializeBoard

	Gameloop:
		call clrscr
		call displayBoard
		call handleInput
		call checkEndConditions
		
		cmp cmd, 'Q'
		je stopGameloop
		jmp Gameloop	
	stopGameloop:
	exit
main ENDP


END main