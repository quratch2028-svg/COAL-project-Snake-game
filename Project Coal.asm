.model small
.stack 100h

.data
snake dw 810, 809, 808, 100 dup(0)
length dw 3
direction dw 1
food dw 900
score db 0
msg db 'GAME OVER!$'

.code
main proc
    mov ax, @data
    mov ds, ax

    mov ax, 0B800h
    mov es, ax

    ; Clear screen
    mov ax, 0720h
    mov cx, 2000
    xor di, di
    rep stosw

    ; Draw top and bottom walls
    mov ax, 0723h
    mov cx, 80
    mov di, 160
    rep stosw

    mov cx, 80
    mov di, 3840
    rep stosw

    ; Draw side walls
    mov bx, 1

wall:
    mov ax, bx
    mov dx, 80
    mul dx
    shl ax, 1
    mov di, ax

    mov word ptr es:[di], 0723h
    mov word ptr es:[di+158], 0723h

    inc bx
    cmp bx, 24
    jl wall

game:

    ; Check keyboard
    mov ah, 01h
    int 16h
    jz move_snake

    mov ah, 00h
    int 16h

    cmp ah, 48h
    je up_key
    cmp ah, 50h
    je down_key
    cmp ah, 4Bh
    je left_key
    cmp ah, 4Dh
    je right_key
    jmp move_snake

up_key:
    cmp direction, 80
    je move_snake
    mov direction, -80
    jmp move_snake

down_key:
    cmp direction, -80
    je move_snake
    mov direction, 80
    jmp move_snake

left_key:
    cmp direction, 1
    je move_snake
    mov direction, -1
    jmp move_snake

right_key:
    cmp direction, -1
    je move_snake
    mov direction, 1

move_snake:

    ; Calculate new head position
    mov bx, snake[0]
    add bx, direction

    ; Check wall and body collision
    mov di, bx
    shl di, 1

    mov al, es:[di]
    cmp al, '#'
    je game_over
    cmp al, 'O'
    je game_over

    ; Check food
    cmp bx, food
    je eat_food

    ; Remove last part of snake
    mov si, length
    dec si
    shl si, 1
    mov di, snake[si]
    shl di, 1
    mov word ptr es:[di], 0720h
    jmp shift_snake

eat_food:
    inc score
    inc length

    ; Generate next food position
    add food, 163

    cmp food, 1800
    jl shift_snake
    mov food, 500

shift_snake:

    ; Move body parts
    mov cx, length
    dec cx
    mov si, cx
    shl si, 1

shift_loop:
    mov ax, snake[si-2]
    mov snake[si], ax
    sub si, 2
    loop shift_loop

    ; Save new head
    mov snake[0], bx

    ; Draw snake
    mov cx, length
    xor si, si

draw_snake:
    mov di, snake[si]
    shl di, 1
    mov word ptr es:[di], 0A4Fh
    add si, 2
    loop draw_snake

    ; Draw food
    mov di, food
    shl di, 1
    mov word ptr es:[di], 0C2Ah

    ; Display score
    mov al, score
    aam
    add ax, 3030h
    mov byte ptr es:[0], ah
    mov byte ptr es:[2], al

    ; Delay
    mov ah, 00h
    int 1Ah
    mov bx, dx

delay_loop:
    mov ah, 00h
    int 1Ah
    sub dx, bx
    cmp dx, 3
    jb delay_loop

    jmp game

game_over:
    mov ax, 0003h
    int 10h

    lea dx, msg
    mov ah, 09h
    int 21h

    mov ax, 4C00h
    int 21h

main endp
end main