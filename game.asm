;24L-0726
;24L-0507
[org 0x0100]
jmp start
input: db 'Press SPACE to start'
lin1: db '  BBB   U   U BBBB  BBBB  L     EEEE  PPPP   OOO  PPPP '
lin2: db ' B   B  U   U B   B B   B L     E     P   P O   O P   P'
lin3: db ' BBBB   U   U BBBB  BBBB  L     EEE   PPPP  O   O PPPP '
lin4: db ' B   B  U   U B   B B   B L     E     P     O   O P    '
lin5: db ' BBBB    UUU  BBBB  BBBB  LLLL  EEEE  P      OOO  P    '
keypress: db 0;will be used to store the keypress
colors: db 0x30, 0x38, 0x36, 0x31, 0x35
end: db 'Game Over'
res: db 'Press Space to restart the game' 
gamepaused: db 0
statebeforepause: dw 0,0,0; we will IP, cs and flags in it
oldisr : dd 0 
wrongmsg: db 'Wrong Balloons Popped : ',0
msg : db 'Press keys to pop balloons',0
scoremsg: db'score : ',0
score : dw 0
reset_timer: db 0
timestr : db 'time:    seconds',0
pausemsg:db 'PAUSED',0
time : dw 60
msgR : dw 1;y pos
msgC : dw 26;x pos
scoreR: dw 1
scoreC : dw 10
timestrR : dw 01
timestrC : dw 62
timeR : dw 1
timeC : dw 68
scoremsgR : dw 1
scoremsgC : dw 2
wrongmsgR: dw 2
wrongmsgC: dw 2
WrongBalloonsR: dw 2 
WrongBalloonsC:dw 26

mistakethreshold: dw 20
atrrWrongBalloons:dw 0x30
attrwrong: dw 0x30
attrmsg : dw 0x31
attrscoremsg : dw 0x30
attrscore :  dw 0x30
attrtimestr : dw 0x30
attrtime: dw 0x30
attrPause : dw 0xB4
; balloons positions
bx1: dw 40
by1: dw 25
balloon_flag1: db 1 
letter1: db'a'

bx2: dw 20
by2: dw 25
balloon_flag2: db 1 
letter2: db'b'

bx3: dw 55
by3: dw 25
balloon_flag3: db 1 
letter3: db'c'


last_tick: dw 0
game_over: db 0

wrong_balloons: dw 0
random_val: db 1
wing : db 'v'

timeroldisr: dd 0 
time_count : db 0


instructionmsg: db'=====INSTRUCTIONS=====',0
instruction1:db'1-Balloons appear randomly on the screen and start moving upward',0 
instruction2:db'2-The player must click/tap each balloon to pop it.',0
instruction3:db'3-Each popped balloon increases the score',0
instruction4:db'4-If you press wrong key you lose 10 score',0

;=====================================

print_instruction_screen:
	call clrscr
	push word 0x34
	push word 5
	push word 28
	push instructionmsg
	call printstr
	
	push word 0x31
	push word 9
	push word 10
	push instruction1
	call printstr
	
	push word 0x31
	push word 11
	push word 10
	push instruction2
	call printstr
	
	push word 0x31
	push word 13
	push word 10
	push instruction3
	call printstr
	
	push word 0x31
	push word 15
	push word 10
	push instruction4
	call printstr

	push word 150
	call delay 
	
    ret 
;============isr for timer=================

timerisr: ; for moving wings of birds 
	inc byte [time_count] 
	cmp [time_count],byte 18
	jle skip 
	mov [time_count],byte 0
	mov al,[wing]
	cmp al,'v'
	je changeWingV
	cmp al,'^'
	je changewing
skip:
	jmp far [timeroldisr]

changewing:
	mov[wing],byte'v'
	jmp skip
changeWingV:
	mov [wing],byte '^'
	jmp skip 

; Generate random number from 3 to 76
generate_random_3_76:
    push bx
    push dx
	push cx 
   
    mov ah, 0x00
    int 0x1A        ; timer in CX:DX
    
 
    mov ax, cx     
	mul byte[random_val]
	add [random_val],byte 1
	and ax,0x7FFF    ; clear last 5 bit to keep the number small

  
    mov bl, 74     
    div bl          ;remainder (0-73)
    mov al, ah      ; Move remainder to AL
    add al, 3      ; Convert to 3-76 range
	mov ah,0x00   ; to make it word 
    pop cx 
    pop dx
    pop bx
    ret


generate_random_letter:
    push bx
    push dx
    
	;use timer 
    mov ah, 0x00
    int 0x1A      
    
    mov ax, dx     
    and ax, 0x001F  ; Keep only 5 bits (0-31)
    
    ; Convert to letter 'a'-'z' (0-25)
    cmp al, 26
    jb in_range
    sub al, 26      ;  if > 25
    
in_range:
    add al, 'a'     ; Convert to lowercase letter(convert to ASCII)
    pop dx
    pop bx
    ret 
	
printall:
	mov ax,[wrong_balloons];58
	push ax
	mov ax,[WrongBalloonsC];56
	push ax 
	mov ax,[WrongBalloonsR] ;54
	push ax 
	mov ax,[atrrWrongBalloons] ;52
	push ax 
	
	mov ax,wrongmsg;50
	push ax 
	mov ax,[wrongmsgC];48
	push ax 
	mov ax, [wrongmsgR];46
	push ax 
	mov ax,[attrwrong] ;44
	push ax
	
    mov ax,[attrmsg]
    push ax 
    mov ax,[attrscoremsg]
    push ax 
    mov ax,[attrscore]
    push ax 
    mov ax,[attrtimestr]
    push ax 
    mov ax,[attrtime]
    push ax
    mov ax,scoremsg
    push ax 
    mov ax,[scoremsgR]
    push ax 
    mov ax,[scoremsgC]
    push ax 
    mov ax,[time]
    push ax 
    mov ax,[timeR]
    push ax 
    mov ax,[timeC]
    push ax 
    mov ax,msg
    push ax 
    mov ax,[score]
    push ax 
    mov ax,timestr
    push ax 
    mov ax,[msgR]
    push ax 
    mov ax, [msgC]
    push ax 
    mov ax,[scoreR]
    push ax 
    mov ax,[scoreC]
    push ax 
    mov ax,[timestrR]
    push ax 
    mov ax,[timestrC]
    push ax
	
	call print
	ret
	
play_quick_pop:
    push ax
    push cx
    push dx
    
    mov al, 182
    out 0x43, al
	
    mov ax, 400         ; pop frequency
    out 0x42, al
    mov al, ah
    out 0x42, al
    
    ; Turn on speaker
    in al, 0x61
    or al, 0x03
    out 0x61, al
    
    ; adjust duration
    mov cx, 0x1800
pop_burst:
    loop pop_burst
    
    ; Quick frequency drop
    mov ax, 800
    out 0x42, al
    mov al, ah
    out 0x42, al
    
    mov cx, 0x0400
deflate_sound:
    loop deflate_sound
    
    ; Turn off speaker
    in al, 0x61
    and al, 0xFC
    out 0x61, al
    
    pop dx
    pop cx
    pop ax
    ret
	
letter1_checked:
   call play_quick_pop
   mov [balloon_flag1],byte 0
   add [cs:score],word 10
   pop bp 
   add sp,4; skip IP and parameter
   jmp exit_interrupt
  
letter2_checked: 
   call play_quick_pop  
   mov [balloon_flag2],byte 0
   add [cs:score],word 10
   pop bp 
   add sp,4 ; skip IP and parameter
   jmp exit_interrupt
letter3_checked:
   call play_quick_pop
   mov [balloon_flag3],byte 0
   add [cs:score],word 10
   pop bp 
   add sp,4 ; skip IP and parameter
   jmp exit_interrupt   
   
check_balloon_letters:
	push bp 
	mov bp,sp
	mov al,byte[bp+4] 
	cmp [letter1], al
    jne checkballoon2
    jmp letter1_checked
checkballoon2: 
    cmp [letter2], al
    jne checkballoon3
    jmp letter2_checked
checkballoon3:
    cmp [letter3], al
    jne exit_interrupt_through
    jmp letter3_checked

exit_interrupt_through:
	pop bp
	add sp,4 ; skip IP and parameter
	
	inc word [wrong_balloons]
	cmp [score],word 0
	je exit_interrupt
	sub [score],word 10
	jmp exit_interrupt
	
pausegameloop:
   jmp pausegameloop
 

;;============KeyBoard ISR================ 
kbisr:
    push bp
	mov bp,sp
    push ax 
    push es
	
    in al, 0x60 ; read port 
	
    cmp al,0x81 ; release escape key 
    jz exit_interrupt
	cmp al,0x01; press escape key 
	jnz comparekeys 
	cmp byte[cs:gamepaused],0
	jne case1
	
	
	; this is to print PAUSED message 
	push word [attrPause]
	push word 11 ; row
	push word 38 
	push pausemsg
	call printstr
	
	mov byte[cs:gamepaused],1;we have now paused the game
	mov ax,[bp+6]
	mov [cs:statebeforepause],ax;flags stored
	mov ax,[bp+4]
	mov[cs:statebeforepause+2],ax;cs value saved
	mov ax,[bp+2]
	mov [cs:statebeforepause+4],ax;ip saved
	mov word [bp+2],pausegameloop
	jmp exit_interrupt
case1:
	mov byte[cs:reset_timer],1
	mov byte[cs:gamepaused],0
	mov ax,[cs:statebeforepause]
	mov [bp+6],ax
	mov ax,[cs:statebeforepause+2]
	mov [bp+4],ax
	mov ax,[cs:statebeforepause+4]
	mov [bp+2],ax
	jmp exit_interrupt
	
   
comparekeys:
	 cmp [cs:gamepaused],byte 1
    jz exit_interrupt
	test al,0x80
	jz exit_interrupt
	
	; A key (scan code 0x9E)
    cmp al, 0x9E
    jne nextcmp1 
	push word 'a'
	call check_balloon_letters ; line 322 

nextcmp1: 
    ; B key (scan code 0xB0)
    cmp al, 0xB0
    jne nextcmp2
	push word 'b'
	call check_balloon_letters
nextcmp2: 
    ; C key (scan code 0xAE)
    cmp al, 0xAE
    jne nextcmp3
	push word 'c'
	call check_balloon_letters

nextcmp3: 
    ; D key (scan code 0xA0)
    cmp al, 0xA0
    jne nextcmp4
 	push word 'd'
	call check_balloon_letters

nextcmp4: 
    ; E key (scan code 0x92)
    cmp al, 0x92
    jne nextcmp5
  	push word 'e'
	call check_balloon_letters

nextcmp5: 
    ; F key (scan code 0xA1)
    cmp al, 0xA1
    jne nextcmp6
	push word 'f'
	call check_balloon_letters

nextcmp6: 
    ; G key (scan code 0xA2)
    cmp al, 0xA2
    jne nextcmp7
	push word 'g'
	call check_balloon_letters

nextcmp7: 
    ; H key (scan code 0xA3)
    cmp al, 0xA3
    jne nextcmp8
	push word 'h'
	call check_balloon_letters

nextcmp8: 
    ; I key (scan code 0x97)
    cmp al, 0x97
    jne nextcmp9
	push word 'i'
	call check_balloon_letters

nextcmp9: 
    ; J key (scan code 0xA4)
    cmp al, 0xA4
    jne nextcmp10
	push word 'j'
	call check_balloon_letters

nextcmp10: 
    ; K key (scan code 0xA5)
    cmp al, 0xA5
    jne nextcmp11
	push word 'k'
	call check_balloon_letters

nextcmp11: 
    ; L key (scan code 0xA6)
    cmp al, 0xA6
    jne nextcmp12
 	push word 'l'
	call check_balloon_letters

nextcmp12: 
    ; M key (scan code 0xB2)
    cmp al, 0xB2
    jne nextcmp13
	push word 'm'
	call check_balloon_letters

nextcmp13: 
    ; N key (scan code 0xB1)
    cmp al, 0xB1
    jne nextcmp14
	push word 'n'
	call check_balloon_letters

nextcmp14: 
    ; O key (scan code 0x98)
    cmp al, 0x98
    jne nextcmp15
	push word 'o'
	call check_balloon_letters

nextcmp15: 
    ; P key (scan code 0x99)
    cmp al, 0x99
    jne nextcmp16
 	push word 'p'
	call check_balloon_letters

nextcmp16: 
    ; Q key (scan code 0x90)
    cmp al, 0x90
    jne nextcmp17
	push word 'q'
	call check_balloon_letters

nextcmp17: 
    ; R key (scan code 0x93)
    cmp al, 0x93
    jne nextcmp18
	push word 'r'
	call check_balloon_letters

nextcmp18: 
    ; S key (scan code 0x9F)
    cmp al, 0x9F
    jne nextcmp19
	push word 's'
	call check_balloon_letters

nextcmp19: 
    ; T key (scan code 0x94)
    cmp al, 0x94
    jne nextcmp20
	push word 't'
	call check_balloon_letters

nextcmp20: 
    ; U key (scan code 0x96)
    cmp al, 0x96
    jne nextcmp21
	push word 'u'
	call check_balloon_letters

nextcmp21: 
    ; V key (scan code 0xAF)
    cmp al, 0xAF
    jne nextcmp22
	push word 'v'
	call check_balloon_letters

nextcmp22: 
    ; W key (scan code 0x91)
    cmp al, 0x91
    jne nextcmp23
	push word 'w'
	call check_balloon_letters

nextcmp23: 
    ; X key (scan code 0xAD)
    cmp al, 0xAD
    jne nextcmp24
	push word 'x'
	call check_balloon_letters

nextcmp24: 
    ; Y key (scan code 0x95)
    cmp al, 0x95
    jne nextcmp25
	push word 'y'
	call check_balloon_letters

nextcmp25: 
    ; Z key (scan code 0xAC)
    cmp al, 0xAC
    jne nomatch
	push word 'z'
	call check_balloon_letters

nomatch:
    pop es 
    pop ax 
	pop bp
    jmp far [cs:oldisr]
	
exit_interrupt: 
    mov al, 0x20 
    out 0x20, al 
    pop es 
    pop ax 
	pop bp 
    iret


;================================= 
clrscrpartial:
	push es
	push ax 
	push di 
	mov ax,0xB800
	mov es,ax
	mov di,480
	mov ax,0x3320
	
	loopclr:
	mov [es:di],ax
	add di,2
	cmp di,3360
	jl loopclr
	
	mov ax,0x4420
_l2:
	mov [es:di],ax
	add di,2
	cmp di,3520
	jl _l2
	
	
	mov ax,0x2220
_l3:
	mov [es:di],ax
	add di,2
	cmp di,4000
	jl _l3
	
	push word 5
	push word 70
	call draw_bird

	push word 5
	push word 30
	call draw_bird

	push word 7
	push word 10
	call draw_bird
	
	pop di
	pop ax
    pop es
    ret
	
draw_bird:
	push bp
	mov bp,sp 
	
	mov al,80 
	mul byte[bp+6]
	add ax,word [bp+4] 
	shl ax,1 
	mov di,ax 
	
	mov al,'V'
	mov ah,0x30 ; attribute of bird 
	mov[es:di],ax
	
	mov al,byte [wing] 
	sub di,2 
	mov [es:di],ax 
	add di,4 
	mov [es:di],ax
	
end_bird :	
	pop bp 
	ret 4 
	
	
;-----------------------------


clrscr:
    push es
    push ax 
    push cx
    push di 
	mov ax,0xB800
	mov es,ax
	xor di,di
	mov ax,0x3320
	mov cx,2000
	cld 
	rep stosw
	pop di
	pop cx 
	pop ax
	pop es
	ret
;---------------------------------
delay: ; function to delay 
	push bp
	mov bp,sp
	push cx
	push dx
	mov dx,[bp+4]
	restart:
	mov cx,0xffff
	delay_loop:
	loop delay_loop
	
	DEC dx
	cmp dx,0
	jnz restart
	
	pop dx
	pop cx
	pop bp
	ret 2
;----------------------------------
settimer:
    mov ah, 0
    int 1Ah
    mov [last_tick],dx
    mov [reset_timer], byte 0
    pop dx
	pop cx
	pop bx
	pop ax
	ret	
	
update_timer:
    push ax
    push bx
    push cx
    push dx
    cmp[reset_timer],byte 1
	jz settimer
    mov ah, 0
    int 1Ah            
    
    ; Check if 1 second has passed (18 ticks)
    mov bx, [last_tick]
	cmp bx,0
	je initializetime
    sub dx, bx         ; Calculate ticks passed
    cmp dx, 18
    jb timer_done      ; Less than 1 second, skip
    
    ; 1 second passed - update timer
    add word [last_tick], 18
    dec word [time]    ; Decrement from 60 to 0
    
    ; Check if time reached 0
    cmp word [time], 0
    jg timer_done
    mov byte [game_over], 1  ; Set game over flag
    jmp timer_done
initializetime:
	mov [reset_timer],byte 0
	mov[last_tick],dx
	
timer_done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret
;-------------------------------------------
printnum:
	push bp 
	mov bp,sp
	push es
	push ax
	push dx
	push cx
	push bx
	push di
	
	mov ax,0xB800
	mov es,ax
	mov ax,[bp+4]; number we want to print
	mov bx,10 ; base is 16
	mov cx,0 

nextdigit:
	mov dx,0
	div bx
	
	
	add dl,0x30
	push dx
	inc cx
	cmp ax,0
	jnz nextdigit
	
	mov al, 80 
	mul byte[bp+8]  ; multiply row
	add ax,[bp+6]   ; add cols
	shl ax,1 
	mov di,ax

nextpos:
	pop dx
	mov dh,[bp+10]
	mov word [es:di],dx
	add di,2
	loop nextpos
	
	pop di
	pop bx
	pop cx
	pop dx
	pop ax
	pop es
	pop bp
	ret 8
;-----------------------------------------------------
	strlen:
	push bp 
	mov bp,sp 
	push es 
	push cx 
	push di 
	les di,[bp+4] 
	mov cx,0xffff
	xor al,al 
	repne scasb 
	mov ax,0xffff
	sub ax,cx 
	dec ax 
	pop di 
	pop cx 
	pop es 
	pop bp 
	ret 4
;------------------------------------------------
printstr:
	push bp 
	mov bp,sp 
	push es 
	push ax 
	push cx 
	push si 
	push di 
	push ds 
	mov ax,[bp+4] ; address of message 
	push ax 
	call strlen 
	cmp ax,0 
	jz exit 
	mov cx,ax 
	mov ax,0xb800
	mov es,ax 
	mov al,80 
	mul byte[bp+8] ; multiply with row 
	add ax,[bp+6] ; add col
	shl ax,1 
	mov di,ax 
	mov si,[bp+4] ; point si to string
	mov ah,[bp+10]
	cld 
	nextchar : 
	lodsb 
	stosw 
	loop nextchar 
	exit: 
	pop di 
	pop si 
	pop cx 
	pop ax 
	pop es 
	pop bp 
	ret 8
;------------------------------------
print: ; a function to print everything in screen
    push bp 
	mov bp,sp
	
	push es 
	push ax 
	push bx 
	push cx 
	push dx 
	push si 
	push di 
	push ds 
	
	push word [bp+52];attribute byte 
	push word [bp+54]; push row of msg 
	push word [bp+56] ; push col of msg
	push word [bp+58]; push the address of message to print 
	call printnum
	
	push word [bp+44];attribute byte 
	push word [bp+46]; push row of msg 
	push word [bp+48] ; push col of msg
	push word [bp+50]; push the address of message to print 
	call printstr
	
	push word [bp+42] ;attribute byte 
	push word [bp+14] ; push row of msg 
	push word [bp+ 12] ; push col of msg 
	push word [bp+20] ; push the address of message to print 
	call printstr
	
	push word [bp+36] ;attribute byte 
	push word [bp+6]  ; push row of msg
	push word [bp+4]; push col of msg 
	push word[bp+16] ; push the address of message to print 
	call printstr
	
	push word [bp+40] ;attribute byte 
	push word [bp+30] ; ; push row of msg
	push word [bp+28];  push col of msg 
	push word[bp+32]; push the address of message to print 
	call printstr
	
	push word [bp+38] ;attribute byte 
	push word [bp+10] ; row no 
	push word [bp+8] ;col no
	push word[bp+18] ; word to be printed 
	call printnum
	
	push word [bp+34] ;attribute byte 
	push word [bp+24] ; row no 
	push word [bp+22] ;col no
	push word [bp+26] ; word to be printed 
	call printnum
	
	pop ds 
	pop di 
	pop si 
	pop dx 
	pop cx 
	pop bx 
	pop ax 
	pop es 
	pop bp
	ret 56

; ==================a function to print balloon ----------------------
printballoon: 
	push bp 
	mov bp,sp
	push ax 
	push bx 
	push cx 
	push dx 
	push di 
	push si 
	push es
	mov ax,0xb800
	mov es,ax 
	mov al,80 
	mul byte[bp+6]; row 
	add ax,[bp+4] ; col 
	shl ax,1 
	mov di,ax
	
	mov ah,0x34  ; attribute of balloon 
	; mov ah , [es:di]
	; and ah, 0xf0
	; or ah, 0x04
	mov al,'*' ; balloon boundary
	
	;--- print the letter within balloon ---
	push di 
	push ax
	add di,320 ; two rows down 
	add di,2
	mov al,[bp+8]
	mov ah,0x30; attribute of letter within balloon 
	sub al,32
	mov word[es:di],ax
	pop ax 
	pop di 
	;----- 
	mov cx,2
	l1:
	mov word [es:di],ax ; print left side of ballon 
	add di,160
	sub di,2
	loop l1
	mov cx,3
	l2:
	mov word [es:di],ax; print left side of ballon 
	add di,160
	add di,2
	loop l2
	push di ;; save bottom of balloon
	mov cx,3
	l3:
	mov word [es:di],ax ; print right side of ballon 
	sub di,160
	add di,2
	loop l3
	mov cx,3
	l4:
	mov word [es:di],ax ; print right side of ballon 
	sub di,160
	sub di,2
	loop l4
	pop di ; get bottom of ballon 
	add di,160
	mov al,'|'
	mov cx,3
	l5:
	mov word [es:di],ax ; print bottom strip of ballon 
	add di,160
	loop l5
	pop es 
	pop si 
	pop di 
	pop dx 
	pop cx 
	pop bx 
	pop ax 
	pop bp 
	ret 6
;================================================

;=====A function to respawn popped Balloons=================
respawnballoons:
    cmp [balloon_flag1], byte 0 
    jne respawn_b2
    mov [balloon_flag1], byte 1
    call generate_random_letter
    mov [letter1], al
    
b1_loop:
    call generate_random_3_76
    ; Check distance from balloon2 
    mov dx, [bx2]; col 
    sub dx, ax
    cmp dx, 0
    jge b1_not_neg1
    neg dx  
b1_not_neg1:
    cmp dx, 5
    jbe b1_loop      
    
    ; Check distance from balloon3
    mov dx, [bx3]
    sub dx, ax
    cmp dx, 0
    jge b1_not_neg2
    neg dx
b1_not_neg2:
    cmp dx, 5
    jbe b1_loop      
    
    mov [bx1], ax
    mov [by1], word 25 
    
respawn_b2:
    cmp [balloon_flag2], byte 0 
    jne respawn_b3
    mov [balloon_flag2], byte 1
    call generate_random_letter
    mov [letter2], al
    
b2_loop:
    call generate_random_3_76 
    
    ; Check distance from balloon1 
    mov dx, [bx1]
    sub dx, ax
    cmp dx, 0
    jge b2_not_neg1
    neg dx
b2_not_neg1:
    cmp dx, 5
    jbe b2_loop      
    
    ; Check distance from balloon3 
    mov dx, [bx3]
    sub dx, ax
    cmp dx, 0
    jge b2_not_neg2
    neg dx
b2_not_neg2:
    cmp dx, 5
    jbe b2_loop      
    
    mov [bx2], ax
    mov [by2], word 25
    
respawn_b3:
    cmp [balloon_flag3], byte 0 
    jne respawned_all 
    mov [balloon_flag3], byte 1
    call generate_random_letter
    mov [letter3], al
    
b3_loop:
    call generate_random_3_76 
    
    ; Check distance from balloon1
    mov dx, [bx1]
    sub dx, ax
    cmp dx, 0
    jge b3_not_neg1
    neg dx
b3_not_neg1:
    cmp dx, 5
    jbe b3_loop      
    
    ; Check distance from balloon2 
    mov dx, [bx2]
    sub dx, ax
    cmp dx, 0
    jge b3_not_neg2
    neg dx
b3_not_neg2:
    cmp dx, 5
    jbe b3_loop      
    
    mov [bx3], ax
    mov [by3], word 25
    
respawned_all:
    ret
;===============================================


move_balloons:
    dec word [by1]          ; Move balloon 1 up
    cmp word [by1], 3     ; Reset before colliding with top text (row 3)
    jg check_balloon2
    mov word [by1], 25      
    
check_balloon2:
    dec word [by2]          
    cmp word [by2], 3      
    jg check_balloon3
    mov word [by2], 25      
    
check_balloon3:
    dec word [by3]          
    cmp word [by3], 3       
    jg move_done
    mov word [by3], 25      
    
move_done:
    ret
;==============================
exit_game: 
ret

game_loop: 
    cmp byte [game_over], 1
    je exit_game
	
	cmp [wrong_balloons],word 20
	jge exit_game
	
    call clrscrpartial           
    call update_timer
    call printall
    xor ah,ah
	cmp [balloon_flag1],byte 0
	je print_balloon_2
	mov al,[letter1]
    push ax
	push word[by1] ; row 
    push word[bx1] ; col
    call printballoon
	
print_balloon_2:
    cmp [balloon_flag2],byte 0
	je print_balloon_3
	mov al,[letter2]
	push ax ; 
	push word[by2]
    push word[bx2]
    call printballoon
	
print_balloon_3:
	cmp [balloon_flag3],byte 0
	je escape
	mov al,[letter3]
	push ax 
    push word[by3]
    push word[bx3]
    call printballoon
	
escape:
    push word 8
    call delay              ; Wait for animation frame
    call move_balloons      ; Update balloon positions
	
	call respawnballoons    ; Respawn Popped Balloons
    jmp game_loop    	; Continuous animation loop
	
	
showbigfont_lines:
    mov ax, 0xb800
    mov es, ax
    
    ; Display line 1 at row 5, column 10
    mov di, 820        
    mov si, lin1
    call show_line
    
    ; Display line 2 at row 6, column 10  
    mov di, 980        
    mov si, lin2
    call show_line
    
    ; Display line 3 at row 7, column 10
    mov di, 1140       
    mov si, lin3
    call show_line
   
    ; Display line 4 at row 8, column 10
    mov di, 1300       
    mov si, lin4
    call show_line
    
    ; Display line 5 at row 9, column 10
    mov di, 1460       
    mov si, lin5
    call show_line
    
    ret
	
show_line:
    mov cx, 55  ; length        
    mov bx, 0     ; iterate over color array       
    
show_char:
    mov al, [si] ; address        
    mov ah, [colors + bx] 
    ;and ah, 0x3F
	
    mov [es:di], ax     
    inc si              
    add di, 2           

    ; next color
    inc bx
    cmp bx, 5
    jl no_reset
    mov bx, 0
no_reset:

    loop show_char
	
    push word 25
    call delay
    ret
	
	
showstart:
    mov ax, 0xb800
    mov es, ax
    

    mov di, 2460        
    mov si, input
    mov cx, 20          
    
    mov ah, 0xB0
text_loop:
    mov al, [si]
    mov [es:di], ax
    add di, 2
    inc si
    loop text_loop
    ret
	
storekeypress:
	push ax
	cmp byte[keypress],0xB9
	je endisr
	in al,0x60
	mov [keypress],al
	
endisr:
	in al,0x60
	mov al,0x20
	out 0x20,al
	pop ax
	iret


	
start:
    xor ax,ax 
	mov es,ax 
	
    mov ax,[es:9*4]
	mov [oldisr],ax
	mov ax,[es:9*4+2]
	mov [oldisr+2],ax
	
	cli 
	mov word[es:9*4],storekeypress 
	mov [es:9*4+2],cs
	sti 
	
	mov ax,[es:8*4]
	mov [timeroldisr],ax
	mov ax,[es:8*4+2]
	mov [timeroldisr+2],ax
	
	cli 
	mov word[es:8*4],timerisr 
	mov [es:8*4+2],cs
	sti 
	
	call clrscr
	call showbigfont_lines
	call showstart
	
waitforspace:
	cmp byte[keypress],0xB9
	jnz waitforspace
	
	call print_instruction_screen
	
resetgame:  
    mov [game_over], byte 0      
    mov [keypress], byte 0       
    
    mov[wrong_balloons],word 0
    mov [score], word 0       
    mov [time], word 60;setting it 1 for testing        
    
    
    mov [balloon_flag1], byte 1  
    mov [balloon_flag2], byte 1  
    mov [balloon_flag3], byte 1
    
    
    mov [by1], word 25          
    mov [by2], word 25
    mov [by3], word 25
    
    
    mov [last_tick], word 0 
    mov [gamepaused],word 0	
    xor ax,ax 
	mov es,ax 
	
	cli 
	mov word[es:9*4],kbisr 
	mov [es:9*4+2],cs
	sti 

	cli 
	mov word[es:8*4],timerisr
	mov [es:8*4+2],cs
	sti 
	
    call clrscr
    mov ah,0
    int 1Ah
    mov [last_tick],dx

;-----------------
	call game_loop
	
;----unhooking interrupt-----
	mov ax,[oldisr]
	mov bx,[oldisr+2]
	cli 
	mov [es:9*4],ax 
	mov [es:9*4+2],bx
	sti 
	
	
	mov ax, [timeroldisr]
    mov bx, [timeroldisr+2]
    cli 
    mov [es:8*4], ax 
    mov [es:8*4+2], bx
    sti 
	
	call clrscr
	call endscreen
	xor ax,ax
	mov es,ax
	
	cli 
	mov word[es:9*4],storekeypress 
	mov [es:9*4+2],cs
	sti 
	
restartgame:
	cmp [keypress],byte 0xB9
    jnz restartgame

    jmp resetgame

	mov ax,0x4c00
	int 21h
	
endscreen:
	pusha
	mov ax, 0xB800
	mov es,ax
	mov si,end
	mov di,1350
	mov cx,9
	mov ah,0x34
loopr:
	mov al,[ds:si]
	mov[es:di],ax
	add di,2
	INC si
	loop loopr
	mov di,1670
	mov si,scoremsg
	mov cx,8
	mov ah,0x30
	loops:
	mov al,[si]
	mov[es:di],ax
	add di,2
	INC si
	loop loops
	push word 0x30           
    push word 10             
    push word 43         
    push word [score]  
	call printnum
	
	push word 0x30;attribute byte 
	push word 12; push row of msg 
	push word 29 ; push col of msg
	push wrongmsg ; push the address of message to print 
	call printstr
	
	push 0x30;attribute byte 
	push 12; push row of msg 
	push 53 ; push col of msg
	push word [wrong_balloons]
	call printnum
	
	mov cx,31
	mov di,2288
	mov ah,0xBF
	mov si,res
restartw:
	
	mov al,[si]
	mov [es:di],ax
	add di,2
	INC si
	loop restartw
	
	popa
	ret
	
	
	
