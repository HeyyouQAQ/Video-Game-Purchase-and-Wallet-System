.MODEL SMALL
.STACK 100H
.DATA
    ; Messages for user interface
    WELCOME_MSG  DB 'Welcome to Game Purchase E-Wallet System', 0DH, 0AH, 'RM'
    MENU_MSG     DB 0DH, 0AH, '===== MENU OPTIONS =====', 0DH, 0AH
                 DB '1. Add Funds to E-Wallet', 0DH, 0AH
                 DB '2. Buy Game (Deduct Funds)', 0DH, 0AH
                 DB '3. Check Current Balance', 0DH, 0AH
                 DB '4. Exit Program', 0DH, 0AH
                 DB 'Enter your choice (1-4): RM'
    
    INPUT_PROMPT DB 0DH, 0AH, 'Enter amount (format: xxxx.xx): RM'
    GAME_PROMPT  DB 0DH, 0AH, 'Enter game price (format: xxxx.xx): RM'
    INVALID_MSG  DB 0DH, 0AH, 'Invalid input! Please try again.', 0DH, 0AH, 'RM'
    CONTINUE_MSG DB 0DH, 0AH, 'Press any key to continue...', 0DH, 0AH, 'RM'
    
    ADDED_MSG    DB 0DH, 0AH, 'Funds added: RM'
    DEDUCT_MSG   DB 0DH, 0AH, 'Funds deducted: RM'
    BALANCE_MSG  DB 0DH, 0AH, 'Current balance: RM'
    GOODBYE_MSG  DB 0DH, 0AH, 'Thank you for using Game Purchase System!', 0DH, 0AH, 'RM'
    INSUFF_MSG   DB 0DH, 0AH, 'Insufficient funds! Additional funds needed: RM'
    
    ; Variables for calculations
    CURRENT_BALANCE DW 0   ; Stores whole number part of balance (x100)
    BALANCE_DECIMAL DB 0   ; Stores decimal part of balance
    INPUT_AMOUNT    DW 0   ; Stores whole number part of input amount (x100)
    INPUT_DECIMAL   DB 0   ; Stores decimal part of input amount
    TEMP_AMOUNT     DW 0   ; Temporary storage for calculations
    TEMP_DECIMAL    DB 0   ; Temporary storage for decimal calculations
    TEN             DB 10  ; For decimal calculations
    HUNDRED         DW 100 ; For conversion between integer and decimal
    DIGIT_COUNT     DB 0   ; Count digits entered
    DECIMAL_FLAG    DB 0   ; Flag for decimal point input
    BUF_SIZE        DB 10  ; Buffer size for input
    INPUT_BUF       DB 10 DUP(0) ; Buffer for input
    
.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    
    ; Display welcome message
    LEA DX, WELCOME_MSG
    MOV AH, 9
    INT 21H
    
MAIN_MENU:
    ; Display menu options
    LEA DX, MENU_MSG
    MOV AH, 9
    INT 21H
    
    ; Get user choice
    MOV AH, 1
    INT 21H
    
    CMP AL, '1'
    JNE CHECK_OPTION2
    JMP ADD_FUNDS
    
CHECK_OPTION2:
    CMP AL, '2'
    JNE CHECK_OPTION3
    JMP BUY_GAME
    
CHECK_OPTION3:
    CMP AL, '3'
    JNE CHECK_OPTION4
    JMP CHECK_BALANCE
    
CHECK_OPTION4:
    CMP AL, '4'
    JNE INVALID_OPTION
    JMP EXIT_PROGRAM
    
INVALID_OPTION:
    
    ; Invalid input, display error and return to menu
    LEA DX, INVALID_MSG
    MOV AH, 9
    INT 21H
    JMP MAIN_MENU
    
ADD_FUNDS:
    ; Display prompt for fund amount
    LEA DX, INPUT_PROMPT
    MOV AH, 9
    INT 21H
    
    ; Get input amount
    CALL GET_DECIMAL_INPUT
    
    ; Add funds to current balance
    MOV AX, CURRENT_BALANCE
    ADD AX, INPUT_AMOUNT
    MOV CURRENT_BALANCE, AX
    
    MOV AL, BALANCE_DECIMAL
    ADD AL, INPUT_DECIMAL
    CMP AL, 100
    JL NO_CARRY
    
    SUB AL, 100
    INC CURRENT_BALANCE
    
NO_CARRY:
    MOV BALANCE_DECIMAL, AL
    
    ; Display added amount
    LEA DX, ADDED_MSG
    MOV AH, 9
    INT 21H
    
    ; Display the amount added
    MOV AX, INPUT_AMOUNT
    MOV BL, INPUT_DECIMAL
    CALL DISPLAY_AMOUNT
    
    ; Display updated balance
    LEA DX, BALANCE_MSG
    MOV AH, 9
    INT 21H
    
    MOV AX, CURRENT_BALANCE
    MOV BL, BALANCE_DECIMAL
    CALL DISPLAY_AMOUNT
    
    ; Prompt to continue
    LEA DX, CONTINUE_MSG
    MOV AH, 9
    INT 21H
    
    MOV AH, 1
    INT 21H
    JMP MAIN_MENU
    
BUY_GAME:
    ; Display prompt for game price
    LEA DX, GAME_PROMPT
    MOV AH, 9
    INT 21H
    
    ; Get input price
    CALL GET_DECIMAL_INPUT
    
    ; Check if sufficient funds
    MOV AX, CURRENT_BALANCE
    CMP AX, INPUT_AMOUNT
    JL INSUFFICIENT_WHOLE
    JG SUFFICIENT_FUNDS
    
    ; If whole parts are equal, check decimal parts
    MOV AL, BALANCE_DECIMAL
    CMP AL, INPUT_DECIMAL
    JGE SUFFICIENT_FUNDS
    
INSUFFICIENT_WHOLE:
    ; Calculate additional funds needed
    LEA DX, INSUFF_MSG
    MOV AH, 9
    INT 21H
    
    ; Calculate needed amount
    MOV AX, INPUT_AMOUNT
    SUB AX, CURRENT_BALANCE
    MOV TEMP_AMOUNT, AX
    
    MOV AL, INPUT_DECIMAL
    SUB AL, BALANCE_DECIMAL
    CMP AL, 0
    JL HANDLE_DEC_BORROW
    JMP DISPLAY_NEEDED
    
HANDLE_DEC_BORROW:
    ; Handle decimal borrow
    ADD AL, 100
    DEC TEMP_AMOUNT
    
DISPLAY_NEEDED:
    MOV TEMP_DECIMAL, AL
    
    ; Display amount needed
    MOV AX, TEMP_AMOUNT
    MOV BL, TEMP_DECIMAL
    CALL DISPLAY_AMOUNT
    
    ; Prompt to continue
    LEA DX, CONTINUE_MSG
    MOV AH, 9
    INT 21H
    
    MOV AH, 1
    INT 21H
    JMP MAIN_MENU
    
SUFFICIENT_FUNDS:
    ; Deduct game price from balance
    MOV AX, CURRENT_BALANCE
    MOV BX, INPUT_AMOUNT
    SUB AX, BX
    MOV CURRENT_BALANCE, AX
    
    MOV AL, BALANCE_DECIMAL
    MOV BL, INPUT_DECIMAL
    CMP AL, BL
    JAE NO_BORROW
    
    ; Need to borrow
    ADD AL, 100
    DEC CURRENT_BALANCE
    
NO_BORROW:
    SUB AL, BL
    MOV BALANCE_DECIMAL, AL
    
    ; Display deducted amount
    LEA DX, DEDUCT_MSG
    MOV AH, 9
    INT 21H
    
    MOV AX, INPUT_AMOUNT
    MOV BL, INPUT_DECIMAL
    CALL DISPLAY_AMOUNT
    
    ; Display updated balance
    LEA DX, BALANCE_MSG
    MOV AH, 9
    INT 21H
    
    MOV AX, CURRENT_BALANCE
    MOV BL, BALANCE_DECIMAL
    CALL DISPLAY_AMOUNT
    
    ; Prompt to continue
    LEA DX, CONTINUE_MSG
    MOV AH, 9
    INT 21H
    
    MOV AH, 1
    INT 21H
    JMP MAIN_MENU
    
CHECK_BALANCE:
    ; Display current balance
    LEA DX, BALANCE_MSG
    MOV AH, 9
    INT 21H
    
    MOV AX, CURRENT_BALANCE
    MOV BL, BALANCE_DECIMAL
    CALL DISPLAY_AMOUNT
    
    ; Prompt to continue
    LEA DX, CONTINUE_MSG
    MOV AH, 9
    INT 21H
    
    MOV AH, 1
    INT 21H
    JMP MAIN_MENU
    
EXIT_PROGRAM:
    ; Display goodbye message
    LEA DX, GOODBYE_MSG
    MOV AH, 9
    INT 21H
    
    ; Exit program
    MOV AH, 4CH
    INT 21H
    
MAIN ENDP

; Procedure to get decimal input (xxx.xx format)
GET_DECIMAL_INPUT PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    
    MOV INPUT_AMOUNT, 0    ; Reset input amount
    MOV INPUT_DECIMAL, 0   ; Reset decimal part
    MOV DIGIT_COUNT, 0     ; Reset digit count
    MOV DECIMAL_FLAG, 0    ; Reset decimal flag
    
    MOV CX, 0              ; Counter for input digits
    
INPUT_LOOP:
    MOV AH, 1
    INT 21H
    
    CMP AL, 0DH            ; Check for Enter key
    JE END_INPUT
    
    CMP AL, '.'            ; Check for decimal point
    JE SET_DECIMAL_FLAG
    
    CMP AL, '0'            ; Check if digit
    JL INVALID_CHAR
    CMP AL, '9'
    JG INVALID_CHAR
    
    SUB AL, '0'            ; Convert ASCII to number
    MOV BL, AL
    
    CMP DECIMAL_FLAG, 0    ; Check if inputting whole part or decimal part
    JNE DECIMAL_PART
    
    ; Process whole part
    MOV AX, INPUT_AMOUNT
    MOV BX, 10
    MUL BX                  ; Multiply by 10
    
    ADD AL, BL              ; Add new digit
    MOV INPUT_AMOUNT, AX
    
    INC DIGIT_COUNT
    JMP INPUT_LOOP
    
DECIMAL_PART:
    ; Process decimal part
    CMP DIGIT_COUNT, 2      ; Check if already have 2 decimal places
    JAE INPUT_LOOP          ; If yes, ignore more decimal digits
    
    MOV AL, INPUT_DECIMAL
    MOV BH, 10
    MUL BH                  ; Multiply by 10
    ADD AL, BL              ; Add new digit
    MOV INPUT_DECIMAL, AL
    
    INC DIGIT_COUNT
    JMP INPUT_LOOP
    
SET_DECIMAL_FLAG:
    MOV DECIMAL_FLAG, 1     ; Set decimal flag
    MOV DIGIT_COUNT, 0      ; Reset digit count for decimal part
    JMP INPUT_LOOP
    
INVALID_CHAR:
    ; Handle invalid character
    LEA DX, INVALID_MSG
    MOV AH, 9
    INT 21H
    JMP INPUT_LOOP
    
END_INPUT:
    ; Check if no decimal part was entered
    CMP DECIMAL_FLAG, 0
    JNE INPUT_DONE
    
    ; If no decimal part, set to 00
    MOV INPUT_DECIMAL, 0
    
INPUT_DONE:
    ; Adjust decimal part if less than 2 digits
    CMP DIGIT_COUNT, 2
    JAE EXIT_GET_INPUT
    
    CMP DIGIT_COUNT, 1
    JNE EXIT_GET_INPUT
    
    ; If only 1 decimal digit entered, multiply by 10
    MOV AL, INPUT_DECIMAL
    MOV BL, 10
    MUL BL
    MOV INPUT_DECIMAL, AL
    
EXIT_GET_INPUT:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
GET_DECIMAL_INPUT ENDP

; Procedure to display an amount (AX = whole part, BL = decimal part)
DISPLAY_AMOUNT PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    
    ; Display whole part
    MOV CX, 0          ; Digit counter
    MOV BX, 10         ; Divisor
    
    CMP AX, 0
    JNE EXTRACT_DIGITS
    
    ; If zero, display '0'
    MOV DL, '0'
    MOV AH, 2
    INT 21H
    JMP DISPLAY_DECIMAL
    
EXTRACT_DIGITS:
    CMP AX, 0
    JE PRINT_DIGITS
    
    MOV DX, 0          ; Clear DX for division
    DIV BX             ; AX = quotient, DX = remainder
    
    PUSH DX            ; Save remainder
    INC CX             ; Increment counter
    
    JMP EXTRACT_DIGITS
    
PRINT_DIGITS:
    CMP CX, 0
    JE DISPLAY_DECIMAL
    
    POP DX             ; Get digit from stack
    ADD DL, '0'        ; Convert to ASCII
    MOV AH, 2
    INT 21H
    
    DEC CX
    JMP PRINT_DIGITS
    
DISPLAY_DECIMAL:
    ; Display decimal point
    MOV DL, '.'
    MOV AH, 2
    INT 21H
    
    ; Get decimal part from BL and display it
    MOV AL, BL
    MOV AH, 0
    MOV BL, 10
    DIV BL          ; AL = tens, AH = ones
    
    ; Display tens digit
    ADD AL, '0'
    MOV DL, AL
    MOV AH, 2
    INT 21H
    
    ; Display ones digit
    ADD AH, '0'
    MOV DL, AH
    MOV AH, 2
    INT 21H
    
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DISPLAY_AMOUNT ENDP

END MAIN