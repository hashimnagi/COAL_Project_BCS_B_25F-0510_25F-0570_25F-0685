; level lifecycle & sequence handlers


; --- game states and lifecycle ---

; reset level to start state
reset_level:
    push ax
    push cx
    push di
    push es

    call reset_map
    call reset_enemies

    mov word [mario_x], 32
    mov byte [mario_x_frac], 0
    mov word [mario_y], 144
    mov byte [mario_y_frac], 0
    mov word [mario_vx], 0
    mov word [mario_vy], 0
    mov word [mario_prev_bot], 159
    mov byte [mario_on_ground], 1
    mov byte [mario_facing], 0
    mov byte [mario_form], 0
    mov byte [mario_hp], 1
    mov byte [mario_invuln], 0
    mov byte [mario_stomp_chain], 0
    mov byte [mario_anim_cnt], 0
    mov byte [mario_anim_frm], 0
    mov byte [win_mario_hidden], 0
    mov word [flag_y], 36

    mov word [camera_x], 0
    mov word [time_left], 300
    mov byte [sec_ticks], 0
    mov byte [mush_active], 0

    ; Restart Overworld theme 
    mov word [bgm_idx], 0
    mov byte [bgm_timer], 0

    mov ax, cs
    mov es, ax
    xor al, al
    mov di, popups
    mov cx, MAX_POPUPS * POPUP_SIZE
    cld
    rep stosb
    mov di, particles
    mov cx, MAX_PARTS * PART_SIZE
    rep stosb

    pop es
    pop di
    pop cx
    pop ax
    ret

; initialize new game
new_game:
    mov word [score_lo], 0
    mov word [score_hi], 0
    mov byte [coins], 0
    mov byte [lives], 3
    call reset_level
    ret

; trigger mario death
start_death:
    push bp
    mov bp, sp
    push ax

    mov byte [game_state], STATE_DYING
    mov al, [bp+4]
    mov [mario_dead_pit], al
    mov word [mario_vx], 0
    mov byte [mario_hp], 0
    mov byte [mario_invuln], 0

    cmp al, 1
    je .pit_d
    mov word [mario_vy], 0FB80h
    mov word [state_timer], 48
    jmp .snd
.pit_d:
    mov word [mario_vy], 0200h
    mov word [state_timer], 35
.snd:
    push 4500
    push 12
    call play_sound

    pop ax
    pop bp
    ret 2

; trigger flagpole sequence
start_win_seq:
    push bp
    mov bp, sp
    push ax
    push bx

    mov ax, [bp+4]
    cmp ax, 3
    jle .pts_5000
    cmp ax, 4
    je .pts_2000
    cmp ax, 5
    je .pts_800
    cmp ax, 7
    jle .pts_400
    mov ax, 100
    mov bx, str_pop_100
    jmp .give_pts

.pts_5000:
    mov ax, 5000
    mov bx, str_pop_5000
    jmp .give_pts
.pts_2000:
    mov ax, 2000
    mov bx, str_pop_2000
    jmp .give_pts
.pts_800:
    mov ax, 800
    mov bx, str_pop_800
    jmp .give_pts
.pts_400:
    mov ax, 400
    mov bx, str_pop_400

.give_pts:
    push ax
    call add_score
    push word [mario_x]
    push word [mario_y]
    push bx
    call spawn_popup

    ; Replace static top flag tile with plain pole so moving flag slides down
    push FLAG_COL
    push 2
    push TILE_FLAGPOLE
    call set_tile
    mov word [flag_y], 36

    mov word [mario_x], FLAG_COL * 16 - 4
    mov word [mario_vx], 0
    mov word [mario_vy], 0
    mov byte [mario_facing], 0
    mov byte [mario_on_ground], 1
    mov byte [win_phase], 0
    mov byte [win_mario_hidden], 0
    mov byte [game_state], STATE_WIN_SEQ

    push 1000
    push 10
    call play_sound

    pop bx
    pop ax
    pop bp
    ret 2

; update game clock
update_clock:
    inc byte [sec_ticks]
    cmp byte [sec_ticks], 30
    jb .done
    mov byte [sec_ticks], 0
    cmp word [time_left], 0
    je .done
    dec word [time_left]
    jnz .done
    push 0
    call start_death
.done:
    ret

; render game world
render_gameplay:
    call clear_sky
    call draw_scenery
    call draw_map
    call draw_win_flag
    call draw_particles
    call draw_mushroom
    call draw_enemies
    call draw_mario
    call draw_popups
    call draw_hud
    ret

