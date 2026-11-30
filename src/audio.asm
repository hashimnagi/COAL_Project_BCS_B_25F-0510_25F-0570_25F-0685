; pc speaker sound driver


; play sound effect on pc speaker
play_sound:
    push bp
    mov bp, sp
    push ax

    mov al, 0B6h
    out 43h, al
    mov ax, [bp+6]
    out 42h, al
    mov al, ah
    out 42h, al

    in al, 61h
    or al, 03h
    out 61h, al

    mov al, [bp+4]
    mov [snd_timer], al

    pop ax
    pop bp
    ret 4

; silence speaker
stop_sound:
    push ax
    in al, 61h
    and al, 0FCh
    out 61h, al
    pop ax
    ret

