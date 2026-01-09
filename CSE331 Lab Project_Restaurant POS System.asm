

.MODEL SMALL
.STACK 100H

.DATA
    ; Menu Items
    ITEMS DB 'Pizza  ', 'Burger ', 'Pasta  ', 'Salad  ', 'Drink  '
    
    ; Prices and Stock arrays
    PRICES DW 12, 8, 10, 6, 3
    STOCKS DW 20, 25, 15, 30, 50
    
    ; Reservation & Password
    SEATS DW 10
    RESERVED_SEATS DW 0
    PASSWORD DB '1234$'
    INPUT_PASS DB 5 DUP('$')
    
    ; Order tracking
    ORDER_TOTAL DW 0
    CART_COUNT DW 0
    CART_ITEMS DB 10 DUP(0)
    CART_QTY DB 10 DUP(0)
    
    ; Messages
    MSG_WELCOME DB 13,10,'======331LAB RESTAURANT POS ======',13,10,'$'
    MSG_MAIN DB 13,10,'1.Customer 2.Owner 3.Exit: $'
    MSG_CUST DB 13,10,'1.Order 2.Reserve 3.Back: $'
    MSG_OWNER DB 13,10,'1.Stock 2.Price 3.View 4.Back: $'
    MSG_MENU DB 13,10,'===== MENU =====',13,10,'$'
    MSG_ITEM DB 13,10,'Item $'
    MSG_ORDER DB 13,10,'Item(1-5) or 0 to pay: $'
    MSG_QTY DB 'Qty: $'
    MSG_TOTAL DB 13,10,'Total: $'
    MSG_PAY DB 13,10,'1.Cash 2.Card(10% off): $'
    MSG_DISCOUNT DB 13,10,'Discount Applied!',13,10,'$'
    MSG_FINAL DB 'Pay: $'
    MSG_THANKS DB 13,10,'Thank You!',13,10,'$'
    MSG_SEATS DB 13,10,'Free Seats: $'
    MSG_RESERVE DB 13,10,'Reserve: $'
    MSG_RESERVE_OK DB 13,10,'Reserved!',13,10,'$'
    MSG_RESERVE_NO DB 13,10,'Not Available!',13,10,'$'
    MSG_PASS DB 13,10,'Password: $'
    MSG_PASS_OK DB 13,10,'Access OK!',13,10,'$'
    MSG_PASS_NO DB 13,10,'Wrong!',13,10,'$'
    MSG_UPDATE DB 13,10,'Item(1-5): $'
    MSG_NEW_STOCK DB 13,10,'New Stock: $'
    MSG_NEW_PRICE DB 13,10,'New Price: $'
    MSG_UPDATED DB 13,10,'Updated!',13,10,'$'
    MSG_INVALID DB 13,10,'Invalid!',13,10,'$'
    MSG_NO_STOCK DB 13,10,'Out of Stock!',13,10,'$'
    MSG_ADDED DB 13,10,'Added!',13,10,'$'
    MSG_EXIT DB 13,10,'Goodbye!',13,10,'$'

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    LEA DX, MSG_WELCOME
    MOV AH, 09H
    INT 21H
    
MAIN_LOOP:
    LEA DX, MSG_MAIN
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    
    CMP AL, 1
    JE CUSTOMER_PORTAL
    CMP AL, 2
    JE OWNER_PORTAL
    CMP AL, 3
    JE EXIT_PROGRAM
    LEA DX, MSG_INVALID
    MOV AH, 09H
    INT 21H
    JMP MAIN_LOOP
    
CUSTOMER_PORTAL:
    CALL CUSTOMER_MENU_PROC
    JMP MAIN_LOOP
    
OWNER_PORTAL:
    CALL OWNER_LOGIN_PROC
    CMP AL, 1
    JNE MAIN_LOOP
    CALL OWNER_MENU_PROC
    JMP MAIN_LOOP
    
EXIT_PROGRAM:
    LEA DX, MSG_EXIT
    MOV AH, 09H
    INT 21H
    MOV AH, 4CH
    INT 21H
MAIN ENDP

CUSTOMER_MENU_PROC PROC
    PUSH AX
    PUSH DX
CUSTOMER_LOOP:
    LEA DX, MSG_CUST
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    CMP AL, 1
    JE DO_ORDER
    CMP AL, 2
    JE DO_RESERVE
    CMP AL, 3
    JE CUSTOMER_EXIT
    LEA DX, MSG_INVALID
    MOV AH, 09H
    INT 21H
    JMP CUSTOMER_LOOP
DO_ORDER:
    CALL ORDER_PROC
    JMP CUSTOMER_LOOP
DO_RESERVE:
    CALL RESERVE_PROC
    JMP CUSTOMER_LOOP
CUSTOMER_EXIT:
    POP DX
    POP AX
    RET
CUSTOMER_MENU_PROC ENDP

ORDER_PROC PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV ORDER_TOTAL, 0
    MOV CART_COUNT, 0
ORDER_LOOP:
    CALL DISPLAY_MENU_PROC
    LEA DX, MSG_ORDER
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    CMP AL, 0
    JE CHECKOUT
    CMP AL, 1
    JL INVALID_ITEM
    CMP AL, 5
    JG INVALID_ITEM
    MOV BL, AL
    LEA DX, MSG_QTY
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    CMP AL, 0
    JLE ORDER_LOOP
    CMP AL, 9
    JG ORDER_LOOP
    MOV BH, AL
    CALL CHECK_STOCK_PROC
    CMP AL, 1
    JNE ORDER_LOOP
    CALL ADD_TO_CART_PROC
    LEA DX, MSG_ADDED
    MOV AH, 09H
    INT 21H
    JMP ORDER_LOOP
INVALID_ITEM:
    LEA DX, MSG_INVALID
    MOV AH, 09H
    INT 21H
    JMP ORDER_LOOP
CHECKOUT:
    CMP ORDER_TOTAL, 0
    JE ORDER_EXIT
    LEA DX, MSG_TOTAL
    MOV AH, 09H
    INT 21H
    MOV AX, ORDER_TOTAL
    CALL PRINT_NUMBER
    LEA DX, MSG_PAY
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    CMP AL, 2
    JE CARD_PAYMENT
    JMP CASH_PAYMENT
CARD_PAYMENT:
    LEA DX, MSG_DISCOUNT
    MOV AH, 09H
    INT 21H
    MOV AX, ORDER_TOTAL
    MOV BX, 10
    MUL BX
    MOV BX, 100
    DIV BX
    MOV BX, AX
    MOV AX, ORDER_TOTAL
    SUB AX, BX
    MOV ORDER_TOTAL, AX
CASH_PAYMENT:
    LEA DX, MSG_FINAL
    MOV AH, 09H
    INT 21H
    MOV AX, ORDER_TOTAL
    CALL PRINT_NUMBER
    LEA DX, MSG_THANKS
    MOV AH, 09H
    INT 21H
    ; Stock already updated in ADD_TO_CART_PROC, just clear cart
    MOV CART_COUNT, 0
    MOV ORDER_TOTAL, 0
ORDER_EXIT:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
ORDER_PROC ENDP

DISPLAY_MENU_PROC PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    LEA DX, MSG_MENU
    MOV AH, 09H
    INT 21H
    MOV CX, 5
    XOR BX, BX
MENU_LOOP:
    PUSH CX
    LEA DX, MSG_ITEM
    MOV AH, 09H
    INT 21H
    MOV DL, BL
    ADD DL, '1'
    MOV AH, 02H
    INT 21H
    MOV DL, 2Eh
    INT 21H
    MOV AX, BX
    MOV CL, 7
    MUL CL
    LEA SI, ITEMS
    ADD SI, AX
    MOV CX, 7
PRINT_NAME:
    MOV DL, [SI]
    MOV AH, 02H
    INT 21H
    INC SI
    LOOP PRINT_NAME
    MOV DL, '$'
    MOV AH, 02H
    INT 21H
    PUSH BX
    MOV AX, BX
    MOV BX, 2
    MUL BX
    MOV BX, AX
    LEA SI, PRICES
    ADD SI, BX
    MOV AX, [SI]
    CALL PRINT_NUMBER
    MOV DL, ' '
    MOV AH, 02H
    INT 21H
    LEA SI, STOCKS
    ADD SI, BX
    MOV AX, [SI]
    CALL PRINT_NUMBER
    POP BX
    INC BX
    POP CX
    LOOP MENU_LOOP
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DISPLAY_MENU_PROC ENDP

CHECK_STOCK_PROC PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    XOR AH, AH
    MOV AL, BL
    DEC AL
    MOV CX, 2
    MUL CX
    LEA SI, STOCKS
    ADD SI, AX
    MOV AX, [SI]
    XOR CH, CH
    MOV CL, BH
    CMP AX, CX
    JL STOCK_NOT_AVAILABLE
    MOV AL, 1
    JMP CHECK_STOCK_EXIT
STOCK_NOT_AVAILABLE:
    LEA DX, MSG_NO_STOCK
    MOV AH, 09H
    INT 21H
    MOV AL, 0
CHECK_STOCK_EXIT:
    POP SI
    POP DX
    POP CX
    POP BX
    RET
CHECK_STOCK_PROC ENDP

ADD_TO_CART_PROC PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    MOV SI, CART_COUNT
    LEA DI, CART_ITEMS
    ADD DI, SI
    MOV [DI], BL
    LEA DI, CART_QTY
    ADD DI, SI
    MOV [DI], BH
    INC CART_COUNT
    XOR AH, AH
    MOV AL, BL
    DEC AL
    MOV CX, 2
    MUL CX
    PUSH AX
    LEA SI, PRICES
    ADD SI, AX
    MOV AX, [SI]
    XOR CH, CH
    MOV CL, BH
    MUL CX
    ADD ORDER_TOTAL, AX
    ; Update stock immediately
    POP AX
    LEA SI, STOCKS
    ADD SI, AX
    MOV DX, [SI]
    XOR CH, CH
    MOV CL, BH
    SUB DX, CX
    MOV [SI], DX
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
ADD_TO_CART_PROC ENDP
;
;
;
;
;
;
;
;
;SIam's part ends
;Imteaz's part startss
;
;
;
;
;
;
;
;
;

RESERVE_PROC PROC
    PUSH AX
    PUSH BX
    PUSH DX
    LEA DX, MSG_SEATS
    MOV AH, 09H
    INT 21H
    MOV AX, SEATS
    SUB AX, RESERVED_SEATS
    CALL PRINT_NUMBER
    LEA DX, MSG_RESERVE
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    CMP AL, 0
    JLE RESERVE_EXIT
    XOR AH, AH
    MOV BX, AX
    MOV AX, SEATS
    SUB AX, RESERVED_SEATS
    CMP AX, BX
    JL RESERVE_FAILED
    ADD RESERVED_SEATS, BX
    LEA DX, MSG_RESERVE_OK
    MOV AH, 09H
    INT 21H
    JMP RESERVE_EXIT
RESERVE_FAILED:
    LEA DX, MSG_RESERVE_NO
    MOV AH, 09H
    INT 21H
RESERVE_EXIT:
    POP DX
    POP BX
    POP AX
    RET
RESERVE_PROC ENDP

OWNER_LOGIN_PROC PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    LEA DX, MSG_PASS
    MOV AH, 09H
    INT 21H
    LEA SI, INPUT_PASS
    MOV CX, 4
INPUT_PASS_LOOP:
    MOV AH, 01H
    INT 21H
    MOV [SI], AL
    INC SI
    LOOP INPUT_PASS_LOOP
    LEA SI, PASSWORD
    LEA DI, INPUT_PASS
    MOV CX, 4
COMPARE_LOOP:
    MOV AL, [SI]
    MOV BL, [DI]
    CMP AL, BL
    JNE LOGIN_FAILED
    INC SI
    INC DI
    LOOP COMPARE_LOOP
    LEA DX, MSG_PASS_OK
    MOV AH, 09H
    INT 21H
    MOV AL, 1
    JMP LOGIN_EXIT
LOGIN_FAILED:
    LEA DX, MSG_PASS_NO
    MOV AH, 09H
    INT 21H
    MOV AL, 0
LOGIN_EXIT:
    POP SI
    POP DX
    POP CX
    POP BX
    RET
OWNER_LOGIN_PROC ENDP

OWNER_MENU_PROC PROC
    PUSH AX
    PUSH DX
OWNER_LOOP:
    LEA DX, MSG_OWNER
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    CMP AL, 1
    JE UPDATE_INVENTORY
    CMP AL, 2
    JE UPDATE_PRICES
    CMP AL, 3
    JE VIEW_STOCK
    CMP AL, 4
    JE OWNER_EXIT
    LEA DX, MSG_INVALID
    MOV AH, 09H
    INT 21H
    JMP OWNER_LOOP
UPDATE_INVENTORY:
    CALL UPDATE_INVENTORY_PROC
    JMP OWNER_LOOP
UPDATE_PRICES:
    CALL UPDATE_PRICE_PROC
    JMP OWNER_LOOP
VIEW_STOCK:
    CALL DISPLAY_MENU_PROC
    JMP OWNER_LOOP
OWNER_EXIT:
    POP DX
    POP AX
    RET
OWNER_MENU_PROC ENDP

UPDATE_INVENTORY_PROC PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    LEA DX, MSG_UPDATE
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    CMP AL, 1
    JL UPDATE_INV_EXIT
    CMP AL, 5
    JG UPDATE_INV_EXIT
    DEC AL
    XOR AH, AH
    MOV CX, 2
    MUL CX
    MOV BX, AX
    LEA DX, MSG_NEW_STOCK
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    MOV CL, 10
    MUL CL
    MOV DX, AX
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    XOR AH, AH
    ADD DX, AX
    LEA SI, STOCKS
    ADD SI, BX
    MOV [SI], DX
    LEA DX, MSG_UPDATED
    MOV AH, 09H
    INT 21H
UPDATE_INV_EXIT:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
UPDATE_INVENTORY_PROC ENDP

UPDATE_PRICE_PROC PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    LEA DX, MSG_UPDATE
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    CMP AL, 1
    JL UPDATE_PRICE_EXIT
    CMP AL, 5
    JG UPDATE_PRICE_EXIT
    DEC AL
    XOR AH, AH
    MOV CX, 2
    MUL CX
    MOV BX, AX
    LEA DX, MSG_NEW_PRICE
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    MOV CL, 10
    MUL CL
    MOV DX, AX
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    XOR AH, AH
    ADD DX, AX
    LEA SI, PRICES
    ADD SI, BX
    MOV [SI], DX
    LEA DX, MSG_UPDATED
    MOV AH, 09H
    INT 21H
UPDATE_PRICE_EXIT:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
UPDATE_PRICE_PROC ENDP

PRINT_NUMBER PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    XOR CX, CX
    MOV BX, 10
DIVIDE_LOOP:
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX
    CMP AX, 0
    JNE DIVIDE_LOOP
PRINT_LOOP:
    POP DX
    ADD DL, '0'
    MOV AH, 02H
    INT 21H
    LOOP PRINT_LOOP
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_NUMBER ENDP

END MAIN
