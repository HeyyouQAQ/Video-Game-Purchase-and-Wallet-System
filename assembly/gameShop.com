org 100h        ; DOS .COM program starts at offset 100h

section .data
    ; Menu and prompt strings
    welcome_msg      db 'Welcome to the Video Game E-Wallet System!', 0xA, '$'
    menu_prompt      db 'Choose an operation:', 0xA
                     db '1. Add Funds to E-Wallet', 0xA
                     db '2. Check Balance', 0xA
                     db '3. Buy a Game', 0xA
                     db '4. Exit', 0xA
                     db 'Enter your choice (1-4): $'
    add_funds_prompt db 'Enter the amount to add: $', 0xA, '$'
    current_balance  db 'Current Balance: $', 0xA, '$'
    game_price_prompt db 'Enter the game price: $', 0xA, '$'
    insufficient_funds db 'Insufficient funds! You need $', 0xA, '$'
    remaining_balance db 'Remaining Balance: $', 0xA, '$'
    success_purchase db 'Purchase successful!', 0xA, '$'
    invalid_choice   db 'Invalid choice. Please enter 1-4.', 0xA, '$'
    invalid_input    db 'Invalid input. Please enter a valid number.', 0xA, '$'
    try_again        db 'Would you like to perform another transaction? (y/n): $', 0xA, '$'
    newline          db 0xA, '$'

section .bss
    ; Buffers for input and numeric values
    choice           resb 2
    input_buffer     resb 32
    funds_to_add     resw 1
    game_price       resw 1
    balance          resw 1       ; Initial balance (starts at 0)

section .text
    global _start

_start:
    ; Initialize balance to 0
    mov word [balance], 0

    ; Display welcome message
    mov ah, 09h
    mov dx, welcome_msg
    int 21h

main_loop:
    ; Display menu
    call display_menu

    ; Read user choice
    mov ah, 01h
    int 21h
    mov [choice], al

    ; Process choice
    cmp byte [choice], '1'
    je add_funds
    cmp byte [choice], '2'
    je check_balance
    cmp byte [choice], '3'
    je buy_game
    cmp byte [choice], '4'
    je exit_program

    ; Invalid choice
    mov ah, 09h
    mov dx, invalid_choice
    int 21h
    jmp main_loop

add_funds:
    ; Prompt for amount to add
    mov ah, 09h
    mov dx, add_funds_prompt
    int 21h

    ; Read input (simplified; assumes valid number)
    mov ah, 0Ah
    mov dx, input_buffer
    int 21h

    ; Convert input to integer (placeholder)
    ; In reality, parse string to integer
    mov ax, 100        ; Placeholder: assume $100 added
    add [balance], ax

    ; Display updated balance
    mov ah, 09h
    mov dx, current_balance
    int 21h
    call print_balance
    jmp ask_repeat

check_balance:
    ; Display current balance
    mov ah, 09h
    mov dx, current_balance
    int 21h
    call print_balance
    jmp ask_repeat

buy_game:
    ; Prompt for game price
    mov ah, 09h
    mov dx, game_price_prompt
    int 21h

    ; Read input (simplified)
    mov ah, 0Ah
    mov dx, input_buffer
    int 21h

    ; Convert input to integer (placeholder)
    mov ax, 50         ; Placeholder: assume $50 game price
    cmp [balance], ax
    jb insufficient

    ; Sufficient funds: subtract price from balance
    sub [balance], ax

    ; Display success message
    mov ah, 09h
    mov dx, success_purchase
    int 21h

    ; Display remaining balance
    mov ah, 09h
    mov dx, remaining_balance
    int 21h
    call print_balance
    jmp ask_repeat

insufficient:
    ; Calculate needed funds
    mov ax, 50         ; Placeholder: game price
    sub ax, [balance]

    ; Display insufficient funds message
    mov ah, 09h
    mov dx, insufficient_funds
    int 21h

    ; Display amount needed (placeholder)
    call print_balance
    jmp ask_repeat

ask_repeat:
    ; Ask if user wants another transaction
    mov ah, 09h
    mov dx, try_again
    int 21h

    ; Read response
    mov ah, 01h
    int 21h

    ; Check response
    cmp al, 'y'
    je main_loop
    cmp al, 'Y'
    je main_loop

exit_program:
    ; Exit
    mov ah, 4Ch
    int 21h

display_menu:
    ; Display menu
    mov ah, 09h
    mov dx, menu_prompt
    int 21h
    ret

print_balance:
    ; Placeholder for printing balance (simplified)
    mov ah, 02h
    mov dl, '$'
    int 21h
    mov dl, '1'        ; Placeholder: display $100
    int 21h
    mov dl, '0'
    int 21h
    mov dl, '0'
    int 21h
    ret