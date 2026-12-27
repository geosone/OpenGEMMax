; Diagnostic TSR (JWasm -bin -Fo trace.com): logs INT 21h file calls and failures; read the buffer with QEMU "xp" (see docs/gdos.md).
; INT 21h tracer TSR (diagnostic, .COM).  Logs file calls (3Ch,3Dh,3Eh,4Bh,4Eh) and every failing call:
; 6 bytes per entry: entry AX, return AX, return flags.  Buffer 'log' at CS:log, 'idx' = next write offset.
.model tiny
.386
.code
org 100h
start:  jmp init
old     dd 0
sav     dw 0
idx     dw 0
        db 'LOGSTART'
log     db 2048 dup (0)
new21:  mov cs:sav,ax
        pushf
        call dword ptr cs:old
        pushf
        push bx
        jc  dolog
        mov bx,cs:sav
        cmp bh,3Ch
        je dolog
        cmp bh,3Dh
        je dolog
        cmp bh,3Eh
        je dolog
        cmp bh,4Bh
        je dolog
        cmp bh,4Eh
        je dolog
        jmp skip
dolog:  mov bx,cs:idx
        cmp bx,2040
        jae skip
        push bp
        mov bp,sp
        push ax
        mov ax,cs:sav
        mov word ptr cs:[bx+log],ax
        pop ax
        mov word ptr cs:[bx+log+2],ax
        mov ax,[bp+4]
        mov word ptr cs:[bx+log+4],ax
        mov ax,word ptr cs:[bx+log+2]
        pop bp
        add cs:idx,6
skip:   pop bx
        popf
        retf 2
init:   mov ax,3521h
        int 21h
        mov word ptr old,bx
        mov word ptr old+2,es
        mov ax,2521h
        mov dx,offset new21
        int 21h
        mov dx,offset msg
        mov ah,9
        int 21h
        mov ax,cs
        call hexw
        mov dx,offset crlf
        mov ah,9
        int 21h
        mov dx,offset init
        add dx,15
        mov cl,4
        shr dx,cl
        mov ax,3100h
        int 21h
hexw:   mov cx,4
hl:     rol ax,4
        push ax
        and al,0Fh
        add al,'0'
        cmp al,'9'
        jbe hp
        add al,7
hp:     mov dl,al
        mov ah,2
        int 21h
        pop ax
        loop hl
        ret
msg     db 'TRACE21 seg=$'
crlf    db 13,10,'$'
end start
