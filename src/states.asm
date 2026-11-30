; game state machine & screens

; title screen state
state_title:
    push ax
    push bx
    push cx

    ; Up arrow -> move selection up (wrap 0 -> 2)
    mov al, [key_table + KEY_UP]
    cmp al, 1
    jne .chk_dn
    cmp byte [prev_up], 0
    jne .chk_dn
    cmp byte [menu_sel], 0
    je .up_wrap
    dec byte [menu_sel]
    jmp .up_snd
.up_wrap:
    mov byte [menu_sel], 2
.up_snd:
    push 1400
    push 2
    call play_sound
.chk_dn:
    mov [prev_up], al

    ; Down arrow -> move selection down (wrap 2 -> 0)
    mov al, [key_table + KEY_DOWN]
    cmp al, 1
    jne .chk_ent
    cmp byte [prev_down], 0
    jne .chk_ent
    inc byte [menu_sel]
    cmp byte [menu_sel], 3
    jb .dn_snd
    mov byte [menu_sel], 0
.dn_snd:
    push 1400
    push 2
    call play_sound
.chk_ent:
    mov [prev_down], al

    ; Enter -> execute selected menu option
    mov al, [key_table + KEY_ENTER]
    cmp al, 1
    jne .chk_esc
    cmp byte [prev_enter], 0
    jne .chk_esc
    mov [prev_enter], al
    cmp byte [menu_sel], 0
    je .go_play
    cmp byte [menu_sel], 1
    je .go_cred
    mov byte [game_state], STATE_EXIT
    jmp .done
.go_play:
    call new_game
    mov byte [game_state], STATE_PLAYING
    jmp .done
.go_cred:
    mov byte [game_state], STATE_CREDITS
    jmp .done
.chk_esc:
    mov [prev_enter], al

    mov al, [key_table + KEY_ESC]
    cmp al, 1
    jne .draw_title
    cmp byte [prev_esc], 0
    jne .draw_title
    mov [prev_esc], al
    mov byte [game_state], STATE_EXIT
    jmp .done

.draw_title:
    mov [prev_esc], al

    push COL_SKY
    call clear_buffer

    xor bx, bx
    mov cx, 20
.bdr_tb:
    push bx
    push 0
    push TILE_BRICK
    call draw_tile
    push bx
    push 184
    push TILE_BRICK
    call draw_tile
    add bx, 16
    loop .bdr_tb

    mov bx, 16
    mov cx, 11
.bdr_lr:
    push 0
    push bx
    push TILE_BRICK
    call draw_tile
    push 304
    push bx
    push TILE_BRICK
    call draw_tile
    add bx, 16
    loop .bdr_lr

    mov bx, 16
    mov cx, 18
.gnd_loop:
    push bx
    push 168
    push TILE_GROUND
    call draw_tile
    add bx, 16
    loop .gnd_loop

    push 32
    push 24
    push spr_cloud
    push 32
    push 16
    push 0
    call draw_sprite

    push 252
    push 28
    push spr_cloud
    push 32
    push 16
    push 0
    call draw_sprite

    push 36
    push 152
    push spr_mario_s_static
    push 16
    push 16
    push 0
    call draw_sprite

    push 264
    push 152
    push spr_goomba_w1
    push 16
    push 16
    push 0
    call draw_sprite

    ; Title banner
    push 64
    push 28
    push 192
    push 44
    push 15
    push COL_WHITE
    call draw_box_border

    push 116
    push 38
    push str_title_1
    push COL_HUD_YEL
    call draw_string

    push 136
    push 52
    push str_title_2
    push COL_WHITE
    call draw_string

    ; Menu box (3 options)
    push 88
    push 82
    push 144
    push 64
    push COL_BLACK
    push COL_WHITE
    call draw_box_border

    ; Option 0: START GAME
    mov ax, COL_WHITE
    cmp byte [menu_sel], 0
    jne .opt0_col
    mov ax, COL_HUD_YEL
    push 102
    push 92
    push '>'
    push COL_HUD_YEL
    call draw_char
.opt0_col:
    push 118
    push 92
    push str_menu_start
    push ax
    call draw_string

    ; Option 1: CREDITS
    mov ax, COL_WHITE
    cmp byte [menu_sel], 1
    jne .opt1_col
    mov ax, COL_HUD_YEL
    push 102
    push 108
    push '>'
    push COL_HUD_YEL
    call draw_char
.opt1_col:
    push 118
    push 108
    push str_menu_cred
    push ax
    call draw_string

    ; Option 2: EXIT
    mov ax, COL_WHITE
    cmp byte [menu_sel], 2
    jne .opt2_col
    mov ax, COL_HUD_YEL
    push 102
    push 124
    push '>'
    push COL_HUD_YEL
    call draw_char
.opt2_col:
    push 118
    push 124
    push str_menu_exit
    push ax
    call draw_string

    ; Team footer
    push 44
    push 172
    push str_team
    push COL_WHITE
    call draw_string

    call flip_buffer

.done:
    pop cx
    pop bx
    pop ax
    ret

; credits screen state
state_credits:
    push ax

    mov al, [key_table + KEY_ENTER]
    cmp al, 1
    jne .chk_esc
    cmp byte [prev_enter], 0
    jne .chk_esc
    mov [prev_enter], al
    mov byte [game_state], STATE_TITLE
    jmp .done
.chk_esc:
    mov [prev_enter], al

    mov al, [key_table + KEY_ESC]
    cmp al, 1
    jne .draw
    cmp byte [prev_esc], 0
    jne .draw
    mov [prev_esc], al
    mov byte [game_state], STATE_TITLE
    jmp .done

.draw:
    mov [prev_esc], al

    push COL_BLACK
    call clear_buffer

    push 20
    push 20
    push 280
    push 160
    push 5
    push COL_HUD_YEL
    call draw_box_border

    push 132
    push 36
    push str_cred_title
    push COL_HUD_YEL
    call draw_string

    push 64
    push 72
    push str_cred_1
    push COL_WHITE
    call draw_string

    push 64
    push 96
    push str_cred_2
    push COL_WHITE
    call draw_string

    push 72
    push 120
    push str_cred_3
    push COL_WHITE
    call draw_string

    push 56
    push 154
    push str_cred_back
    push COL_GREEN
    call draw_string

    call flip_buffer

.done:
    pop ax
    ret

; playing state
state_playing:
    push ax

    ; Pause toggle (P)
    mov al, [key_table + KEY_P]
    cmp al, 1
    jne .chk_esc
    cmp byte [prev_p], 0
    jne .chk_esc
    mov [prev_p], al
    mov byte [game_state], STATE_PAUSED
    jmp .done
.chk_esc:
    mov [prev_p], al

    ; Esc -> Title
    mov al, [key_table + KEY_ESC]
    cmp al, 1
    jne .chk_m
    cmp byte [prev_esc], 0
    jne .chk_m
    mov [prev_esc], al
    mov byte [game_state], STATE_TITLE
    jmp .done
.chk_m:
    mov [prev_esc], al

    ; M -> toggle background music on/off
    mov al, [key_table + KEY_M]
    cmp al, 1
    jne .chk_t
    cmp byte [prev_m], 0
    jne .chk_t
    xor byte [bgm_enabled], 1
.chk_t:
    mov [prev_m], al

    ; Viva debug keys: T = 5s timer, C = 99 coins
    mov al, [key_table + KEY_T]
    cmp al, 1
    jne .dbg_c
    cmp byte [prev_t], 0
    jne .dbg_c
    mov word [time_left], 5
.dbg_c:
    mov [prev_t], al

    mov al, [key_table + KEY_C]
    cmp al, 1
    jne .step_update
    cmp byte [prev_c], 0
    jne .step_update
    mov byte [coins], 99
.step_update:
    mov [prev_c], al

    call update_mario
    cmp byte [game_state], STATE_PLAYING
    je .upd_rest
    jmp .render
.upd_rest:
    call update_enemies
    call update_mushroom
    call update_particles
    call update_popups

    call check_mario_enemies
    cmp byte [game_state], STATE_PLAYING
    je .upd_clk
    jmp .render
.upd_clk:
    call update_clock
    cmp byte [mario_invuln], 0
    je .step_cam
    dec byte [mario_invuln]

.step_cam:
    call update_camera

.render:
    call render_gameplay
    call flip_buffer

.done:
    pop ax
    ret

; pause screen state
state_paused:
    push ax

    mov al, [key_table + KEY_P]
    cmp al, 1
    jne .chk_esc
    cmp byte [prev_p], 0
    jne .chk_esc
    mov [prev_p], al
    mov byte [game_state], STATE_PLAYING
    jmp .done
.chk_esc:
    mov [prev_p], al

    mov al, [key_table + KEY_ESC]
    cmp al, 1
    jne .draw
    cmp byte [prev_esc], 0
    jne .draw
    mov [prev_esc], al
    mov byte [game_state], STATE_TITLE
    jmp .done

.draw:
    mov [prev_esc], al

    call render_gameplay

    push 80
    push 72
    push 160
    push 56
    push COL_BLACK
    push COL_WHITE
    call draw_box_border

    push 136
    push 84
    push str_paused
    push COL_HUD_YEL
    call draw_string

    push 92
    push 100
    push str_pause_p
    push COL_WHITE
    call draw_string

    push 108
    push 112
    push str_pause_esc
    push COL_WHITE
    call draw_string

    call flip_buffer

.done:
    pop ax
    ret

; dying state handler
state_dying:
    push ax

    mov ax, [mario_vy]
    add ax, GRAVITY
    cmp ax, MAX_FALL_SPD
    jle .vy_ok
    mov ax, MAX_FALL_SPD
.vy_ok:
    mov [mario_vy], ax
    add [mario_y_frac], al
    mov al, ah
    cbw
    adc [mario_y], ax

    call render_gameplay
    call flip_buffer

    dec word [state_timer]
    jnz .done

    dec byte [lives]
    cmp byte [lives], 0
    je .game_over

    mov word [state_timer], 60
    mov byte [game_state], STATE_LIFE_LOST
    jmp .done

.game_over:
    mov byte [game_state], STATE_GAME_OVER

.done:
    pop ax
    ret

; life lost screen state
state_life_lost:
    push ax

    push COL_BLACK
    call clear_buffer

    push 124
    push 64
    push str_world_11
    push COL_WHITE
    call draw_string

    push 120
    push 92
    push spr_mario_s_static
    push 16
    push 16
    push 0
    call draw_sprite

    push 152
    push 96
    push 'X'
    push COL_WHITE
    call draw_char

    mov al, [lives]
    xor ah, ah
    push 168
    push 96
    push ax
    push 0
    push 2
    push COL_WHITE
    call draw_number

    push 120
    push 128
    push str_lives_left
    push COL_HUD_YEL
    call draw_string

    call flip_buffer

    dec word [state_timer]
    jnz .done
    call reset_level
    mov byte [game_state], STATE_PLAYING

.done:
    pop ax
    ret

; flagpole sequence state
state_win_seq:
    push ax
    push bx
    push dx

    call update_popups

    mov bx, 16
    cmp byte [mario_form], 0
    je .h_ok
    mov bx, 32
.h_ok:

    cmp byte [win_phase], 0
    je .phase_slide
    cmp byte [win_phase], 1
    jne .go_wait
    jmp .phase_walk
.go_wait:
    jmp .phase_wait

.phase_slide:
    ; Slide Mario down until feet hit base block (y=144)
    mov ax, [mario_y]
    add ax, bx
    cmp ax, 144
    jge .mario_at_base
    add word [mario_y], 2
    mov ax, [mario_y]
    add ax, bx
    cmp ax, 144
    jl .slide_flag
.mario_at_base:
    mov ax, 144
    sub ax, bx
    mov [mario_y], ax

.slide_flag:
    ; Slide white flag down pole until it rests at base (y=136)
    cmp word [flag_y], 136
    jge .flag_at_base
    add word [flag_y], 2
    cmp word [flag_y], 136
    jle .chk_both_done
.flag_at_base:
    mov word [flag_y], 136

.chk_both_done:
    mov ax, [mario_y]
    add ax, bx
    cmp ax, 144
    jl .go_render
    cmp word [flag_y], 136
    jl .go_render

    ; Both Mario and flag reached bottom -> step off & walk to castle
    add word [mario_x], 12
    mov word [mario_vx], 0100h
    mov byte [win_phase], 1
    mov byte [mario_on_ground], 1
.go_render:
    jmp .render

.phase_walk:
    inc word [mario_x]
    mov ax, 160
    sub ax, bx
    cmp [mario_y], ax
    jge .y_gnd
    add word [mario_y], 2
    cmp [mario_y], ax
    jle .anim_w
.y_gnd:
    mov [mario_y], ax
.anim_w:
    inc byte [mario_anim_cnt]
    cmp byte [mario_anim_cnt], 5
    jb .chk_door
    mov byte [mario_anim_cnt], 0
    inc byte [mario_anim_frm]
    cmp byte [mario_anim_frm], 3
    jb .chk_door
    mov byte [mario_anim_frm], 0

.chk_door:
    mov ax, [mario_x]
    cmp ax, CASTLE_DOOR_X
    jge .enter_door
    jmp .render
.enter_door:
    mov byte [win_mario_hidden], 1
    mov byte [win_phase], 2
    mov word [state_timer], 25
    jmp .render

.phase_wait:
    dec word [state_timer]
    jz .finish_win
    jmp .render
.finish_win:
    mov ax, [score_lo]
    mov [pre_bonus_lo], ax
    mov ax, [score_hi]
    mov [pre_bonus_hi], ax

    mov ax, [time_left]
    mov bx, 50
    mul bx                      ; AX = time_left * 50
    mov [time_bonus_val], ax
    push ax
    call add_score

    mov byte [game_state], STATE_LEVEL_COMPLETE
    jmp .done

.render:
    call update_camera
    call render_gameplay
    call flip_buffer

.done:
    pop dx
    pop bx
    pop ax
    ret

; level complete state
state_level_complete:
    push ax

    mov al, [key_table + KEY_ENTER]
    cmp al, 1
    jne .draw
    cmp byte [prev_enter], 0
    jne .draw
    mov [prev_enter], al
    mov byte [game_state], STATE_TITLE
    jmp .done

.draw:
    mov [prev_enter], al

    push COL_BLACK
    call clear_buffer

    push 16
    push 16
    push 288
    push 168
    push 5
    push COL_HUD_YEL
    call draw_box_border

    push 100
    push 32
    push str_lvl_comp
    push COL_HUD_YEL
    call draw_string

    push 48
    push 60
    push str_hud_score
    push COL_WHITE
    call draw_string
    push 164
    push 60
    push word [pre_bonus_lo]
    push word [pre_bonus_hi]
    push 6
    push COL_WHITE
    call draw_number

    push 48
    push 76
    push str_hud_coins
    push COL_WHITE
    call draw_string
    push 164
    push 76
    push 'X'
    push COL_WHITE
    call draw_char
    mov al, [coins]
    xor ah, ah
    push 176
    push 76
    push ax
    push 0
    push 2
    push COL_WHITE
    call draw_number

    push 48
    push 92
    push str_time_left
    push COL_WHITE
    call draw_string
    push 144
    push 92
    push word [time_left]
    push 0
    push 3
    push COL_WHITE
    call draw_number
    push 172
    push 92
    push str_x50
    push COL_WHITE
    call draw_string
    push 224
    push 92
    push word [time_bonus_val]
    push 0
    push 5
    push COL_WHITE
    call draw_number

    push 48
    push 108
    push str_time_bon
    push COL_WHITE
    call draw_string
    push 164
    push 108
    push '+'
    push COL_HUD_YEL
    call draw_char
    push 176
    push 108
    push word [time_bonus_val]
    push 0
    push 5
    push COL_HUD_YEL
    call draw_number

    push 48
    push 128
    push str_final_sc
    push COL_HUD_YEL
    call draw_string
    push 164
    push 128
    push word [score_lo]
    push word [score_hi]
    push 6
    push COL_HUD_YEL
    call draw_number

    push 68
    push 156
    push str_press_ent
    push COL_GREEN
    call draw_string

    call flip_buffer

.done:
    pop ax
    ret

; game over state
state_game_over:
    push ax

    mov al, [key_table + KEY_ENTER]
    cmp al, 1
    jne .draw
    cmp byte [prev_enter], 0
    jne .draw
    mov [prev_enter], al
    mov byte [game_state], STATE_TITLE
    jmp .done

.draw:
    mov [prev_enter], al

    push COL_BLACK
    call clear_buffer

    push 20
    push 20
    push 280
    push 160
    push COL_BLACK
    push COL_RED
    call draw_box_border

    push 124
    push 48
    push str_game_over
    push COL_RED
    call draw_string

    push 80
    push 84
    push str_final_sc
    push COL_WHITE
    call draw_string
    push 180
    push 84
    push word [score_lo]
    push word [score_hi]
    push 6
    push COL_WHITE
    call draw_number

    push 72
    push 108
    push str_hud_coins
    push COL_HUD_YEL
    call draw_string
    mov al, [coins]
    xor ah, ah
    push 120
    push 108
    push ax
    push 0
    push 2
    push COL_HUD_YEL
    call draw_number

    push 168
    push 108
    push str_hud_time
    push COL_HUD_YEL
    call draw_string
    push 208
    push 108
    push word [time_left]
    push 0
    push 3
    push COL_HUD_YEL
    call draw_number

    push 68
    push 144
    push str_press_tit
    push COL_GREEN
    call draw_string

    call flip_buffer

.done:
    pop ax
    ret