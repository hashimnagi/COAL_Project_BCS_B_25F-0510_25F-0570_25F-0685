; system interrupts (keyboard & timer isr)


; --- interrupts and sound ---

; install keyboard (int 09h) and timer (int 08h @ 30hz)
install_interrupts:
    push ax
    push bx
    push dx
    push es

    mov ax, 3509h
    int 21h
    mov [old_kb_off], bx
    mov [old_kb_seg], es

    mov ax, 3508h
    int 21h
    mov [old_tm_off], bx
    mov [old_tm_seg], es

    cli
    mov ax, 2509h
    mov dx, isr_keyboard
    int 21h

    mov ax, 2508h
    mov dx, isr_timer
    int 21h

    ; PIT Channel 0 -> 30 Hz (1193182 / 30 = 39773 = 9B5Dh)
    mov al, 36h
    out 43h, al
    mov al, 5Dh
    out 40h, al
    mov al, 9Bh
    out 40h, al
    sti

    pop es
    pop dx
    pop bx
    pop ax
    ret

; restore default interrupts and pit frequency
restore_interrupts:
    push ax
    push dx
    push ds

    call stop_sound

    cli
    mov al, 36h
    out 43h, al
    xor al, al
    out 40h, al
    out 40h, al

    mov dx, [cs:old_tm_off]
    mov ds, [cs:old_tm_seg]
    mov ax, 2508h
    int 21h

    mov dx, [cs:old_kb_off]
    mov ds, [cs:old_kb_seg]
    mov ax, 2509h
    int 21h
    sti

    pop ds
    pop dx
    pop ax
    ret

; keyboard isr - updates key state table
isr_keyboard:
    push ax
    push bx
    push ds

    mov ax, cs
    mov ds, ax

    in al, 60h
    cmp al, 0E0h
    je .eoi

    mov bl, al
    and bl, 7Fh
    xor bh, bh
    test al, 80h
    jnz .released
    mov byte [key_table + bx], 1
    jmp .eoi

.released:
    mov byte [key_table + bx], 0

.eoi:
    mov al, 20h
    out 20h, al

    pop ds
    pop bx
    pop ax
    iret

; 30hz timer isr - handles frame ticks and bgm
isr_timer:
    push ax
    push bx
    push si
    push ds

    mov ax, cs
    mov ds, ax

    inc word [tick_count]

    ; Update sound-effect timer (SFX takes priority over BGM)
    cmp byte [snd_timer], 0
    je .bgm_check
    dec byte [snd_timer]
    jnz .bgm_check
    call stop_sound

.bgm_check:
    cmp byte [game_state], STATE_PLAYING
    jne .bgm_stop
    cmp byte [bgm_enabled], 1
    jne .bgm_stop

    mov byte [bgm_active], 1
    cmp byte [bgm_timer], 0
    je .bgm_next_note
    dec byte [bgm_timer]
    jnz .chain_check

.bgm_next_note:
    mov si, bgm_melody
    add si, [bgm_idx]
    mov ax, [si]
    cmp ax, 0FFFFh
    jne .bgm_play
    mov word [bgm_idx], BGM_LOOP_OFF
    mov si, bgm_melody + BGM_LOOP_OFF
    mov ax, [si]

.bgm_play:
    mov bl, [si+2]
    mov [bgm_timer], bl
    add word [bgm_idx], 3

    ; Only drive PC speaker if no SFX is currently playing
    cmp byte [snd_timer], 0
    jne .chain_check
    cmp ax, 0
    je .bgm_rest

    mov bl, al
    mov al, 0B6h
    out 43h, al
    mov al, bl
    out 42h, al
    mov al, ah
    out 42h, al
    in al, 61h
    or al, 03h
    out 61h, al
    jmp .chain_check

.bgm_rest:
    call stop_sound
    jmp .chain_check

.bgm_stop:
    cmp byte [bgm_active], 0
    je .chain_check
    mov byte [bgm_active], 0
    cmp byte [snd_timer], 0
    jne .chain_check
    call stop_sound

.chain_check:
    ; Chain to original 18.2 Hz BIOS timer handler
    add word [pit_accum], 9B5Dh
    jc .chain_old

    mov al, 20h
    out 20h, al
    pop ds
    pop si
    pop bx
    pop ax
    iret

.chain_old:
    pushf
    call far [old_tm_off]
    pop ds
    pop si
    pop bx
    pop ax
    iret

; wait for next 30hz tick
wait_frame:
    push ax
.wait:
    mov ax, [tick_count]
    cmp ax, [last_tick]
    je .wait
    mov [last_tick], ax
    xor byte [frame_parity], 1
    pop ax
    ret

