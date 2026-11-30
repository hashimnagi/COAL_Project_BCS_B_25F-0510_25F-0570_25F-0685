; main entry, game loop, constants, includes


; super mario engine main
; nasm -f bin mario.asm -o mario.com

[org 100h]

section .text

start:
    call alloc_frame_buffer
    jnc .mem_ok
    mov dx, str_mem_err
    mov ah, 09h
    int 21h
    mov ax, 4C01h
    int 21h

.mem_ok:
    call init_video
    call install_interrupts
    mov byte [game_state], STATE_TITLE
    mov byte [menu_sel], 0

; main game loop
main_loop:
    call wait_frame
    mov bl, [game_state]
    cmp bl, STATE_EXIT
    je exit_game

    xor bh, bh
    shl bx, 1
    call word [state_table + bx]
    jmp main_loop

exit_game:
    call restore_interrupts
    call restore_video
    call free_frame_buffer
    mov ax, 4C00h
    int 21h


SCREEN_W        equ 320
SCREEN_H        equ 200
MAP_COLS        equ 128
MAP_ROWS        equ 12
MAP_SIZE        equ MAP_COLS * MAP_ROWS
MAP_WIDTH       equ MAP_COLS * 16
MAX_CAMERA      equ MAP_WIDTH - SCREEN_W
FLAG_COL        equ 115
CASTLE_DOOR_X   equ 122 * 16
MAX_TILE_ID     equ 18

; tile ids
TILE_SKY        equ 0
TILE_GROUND     equ 1
TILE_BRICK      equ 2
TILE_QCOIN      equ 3
TILE_QMUSH      equ 4
TILE_EMPTY      equ 5
TILE_PIPE_TL    equ 6
TILE_PIPE_TR    equ 7
TILE_PIPE_BL    equ 8
TILE_PIPE_BR    equ 9
TILE_STAIR      equ 10
TILE_COIN       equ 11
TILE_FLAGPOLE   equ 12
TILE_FLAGTOP    equ 13

; palette colors
COL_TRANS       equ 0
COL_RED         equ 1
COL_WHITE       equ 10
COL_GREEN       equ 11
COL_SKY         equ 23
COL_HUD_YEL     equ 28
COL_HEART       equ 29
COL_HEART_EMPTY equ 30
COL_BLACK       equ 31

; key scan codes 
KEY_ESC         equ 01h
KEY_P           equ 19h
KEY_ENTER       equ 1Ch
KEY_LSHIFT      equ 2Ah
KEY_RSHIFT      equ 36h
KEY_SPACE       equ 39h
KEY_UP          equ 48h
KEY_LEFT        equ 4Bh
KEY_RIGHT       equ 4Dh
KEY_DOWN        equ 50h
KEY_T           equ 14h         ; Debug: set time to 5s
KEY_C           equ 2Eh         ; Debug: set coins to 99
KEY_M           equ 32h         ; Toggle background music

; game states
STATE_TITLE          equ 0
STATE_PLAYING        equ 1
STATE_PAUSED         equ 2
STATE_DYING          equ 3
STATE_LIFE_LOST      equ 4
STATE_WIN_SEQ        equ 5
STATE_LEVEL_COMPLETE equ 6
STATE_GAME_OVER      equ 7
STATE_CREDITS        equ 8
STATE_EXIT           equ 9

; physics constants (8.8 fixed point
WALK_ACCEL      equ 0020h       ; 0.125 px/frame
FRICTION        equ 0010h       ; 0.0625 px/frame
BRAKE_DECEL     equ 0030h       ; faster stop when reversing
MAX_WALK_SPD    equ 0180h       ; 1.5 px/frame
MAX_RUN_SPD     equ 0280h       ; 2.5 px/frame
GRAVITY         equ 0040h       ; 0.25 px/frame
JUMP_VEL        equ 0FA80h      ; -5.5 px/frame
JUMP_CUTOFF     equ 0FE00h      ; -2.0 px/frame
MAX_FALL_SPD    equ 0400h       ; 4.0 px/frame
STOMP_BOUNCE    equ 0FD00h      ; -3.0 px/frame
STOMP_HI_BOUNCE equ 0FB80h      ; -4.5 px/frame (Space held)
GOOMBA_SPD      equ 0080h       ; 0.5 px/frame
KOOPA_SPD       equ 00C0h       ; 0.75 px/frame
SHELL_SPD       equ 0300h       ; 3.0 px/frame
MUSH_SPD        equ 0100h       ; 1.0 px/frame

; entity table offsets
MAX_ENEMIES     equ 12
ENEMY_SIZE      equ 16
EN_TYPE         equ 0           ; 1=Goomba, 2=Koopa
EN_STATE        equ 1           ; 0=dead, 1=wait, 2=walk, 3=flat, 4=shell, 5=slide
EN_X            equ 2           ; word world_x
EN_XFRAC        equ 4           ; byte fraction
EN_Y            equ 5           ; word world_y
EN_YFRAC        equ 7           ; byte fraction
EN_VX           equ 8           ; word 8.8 velocity x
EN_VY           equ 10          ; word 8.8 velocity y
EN_DIR          equ 12          ; 0=left, 1=right
EN_TIMER        equ 13          ; flat timer / shell kick grace
EN_ANIM         equ 14          ; walk animation counter

MAX_POPUPS      equ 6
POPUP_SIZE      equ 8
POP_ACTIVE      equ 0
POP_TIMER       equ 1
POP_X           equ 2
POP_Y           equ 4
POP_STR         equ 6

MAX_PARTS       equ 8
PART_SIZE       equ 10
PT_TYPE         equ 0           ; 0=none, 1=coin, 2=brick chunk
PT_TIMER        equ 1
PT_X            equ 2
PT_Y            equ 4
PT_VX           equ 6
PT_VY           equ 8

; include engine and graphics data

; --- module includes ---
%include "video.asm"
%include "buffer.asm"
%include "draw.asm"
%include "text.asm"
%include "sprites.asm"
%include "isr.asm"
%include "audio.asm"
%include "hud.asm"
%include "physics.asm"
%include "player.asm"
%include "enemies.asm"
%include "life.asm"
%include "states.asm"
%include "data.asm"
