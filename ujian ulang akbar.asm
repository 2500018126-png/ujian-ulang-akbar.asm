.model small
.stack 100h
.data
    pin     db '1234'
    input   db 4 dup(?)

    saldo   dw 50000

    msgPin  db 13,10,'Masukkan PIN : $'
    msgOk   db 13,10,'Login Berhasil$'
    msgNo   db 13,10,'PIN Salah$'

    menu    db 13,10,'===== MENU =====',13,10
            db '1. Cek Saldo',13,10
            db '2. Tarik Tunai',13,10
            db '3. Setor Tunai',13,10
            db '4. Keluar',13,10
            db 'Pilih : $'

    msgSaldo db 13,10,'Saldo Anda : $'
    msgKurang db 13,10,'Saldo Tidak Cukup$'
    msgPenarikan db 13,10,'Penarikan berhasil. Saldo Anda sekarang : $'
    msgSetor db 13,10,'Masukkan jumlah setor : $'
    msgSetorOk db 13,10,'Setor berhasil. Saldo Anda sekarang : $'
    msgBye   db 13,10,'Terima Kasih$'

.code
main:
    mov ax, @data
    mov ds, ax 
    mov es, ax

; ===== INPUT PIN =====
    lea dx, msgPin
    mov ah, 09h
    int 21h

    lea si, input
    mov cx, 4
input_pin:
    mov ah, 01h
    int 21h
    mov [si], al
    inc si
    loop input_pin

; ===== CEK PIN =====
    lea si, input
    lea di, pin
    mov cx, 4
    cld              
    repe cmpsb
    jne salah

; ===== PIN BENAR =====
    lea dx, msgOk
    mov ah, 09h
    int 21h
    jmp tampil_menu

salah:
    lea dx, msgNo
    mov ah, 09h
    int 21h
    jmp keluar

; ===== MENU =====
tampil_menu:
    lea dx, menu
    mov ah, 09h
    int 21h

    mov ah, 01h
    int 21h

    cmp al, '1'
    je cek_saldo
    cmp al, '2'
    je tarik
    cmp al, '3'
    je setor
    cmp al, '4'
    je keluar
    jmp tampil_menu

; ===== CEK SALDO =====
cek_saldo:
    lea dx, msgSaldo
    mov ah, 09h
    int 21h

    mov ax, saldo
    call cetak_angka
    jmp tampil_menu

; ===== TARIK TUNAI =====
tarik:
    cmp saldo, 10000
    jb saldo_kurang

    sub saldo, 10000
    lea dx, msgPenarikan
    mov ah, 09h
    int 21h
    mov ax, saldo
    call cetak_angka
    jmp tampil_menu

saldo_kurang:
    lea dx, msgKurang
    mov ah, 09h
    int 21h
    jmp tampil_menu

; ===== SETOR TUNAI =====
setor:
    lea dx, msgSetor
    mov ah, 09h
    int 21h

    call input_angka  ; Input jumlah setor ke AX
    add saldo, ax     ; Tambahkan ke saldo

    lea dx, msgSetorOk
    mov ah, 09h
    int 21h
    mov ax, saldo
    call cetak_angka
    jmp tampil_menu

; ===== INPUT ANGKA =====
input_angka:
    xor ax, ax        ; AX akan menyimpan angka
    xor bx, bx        ; BX untuk digit sementara
input_loop:
    mov ah, 01h
    int 21h
    cmp al, 13        ; Enter key
    je input_done
    cmp al, '0'
    jb input_loop     ; Jika bukan digit, ulangi
    cmp al, '9'
    ja input_loop
    sub al, '0'       ; Konversi ke digit
    mov bx, ax        ; Simpan digit
    mov ax, 10
    mul bx            ; AX = AX * 10 + digit
    add ax, bx
    jmp input_loop
input_done:
    ret

; ===== CETAK ANGKA =====
cetak_angka:
    mov bx, 10
    xor cx, cx
ulang:
    xor dx, dx
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne ulang

cetak:
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop cetak
    ret

; ===== KELUAR =====
keluar:
    lea dx, msgBye
    mov ah, 09h
    int 21h

    mov ah, 4Ch
    int 21h
end main