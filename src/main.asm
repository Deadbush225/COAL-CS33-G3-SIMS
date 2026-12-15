; ============================================================
;            SALES & INVENTORY MANAGEMENT SYSTEM
; ============================================================
.MODEL SMALL
.STACK 100H

; ============================================================
;  MODULE 1 : DATA, INVENTORY TABLES & BUFFERS
; ============================================================
.DATA
    crlf          DB 0DH,0AH,'$'
    sep           DB '========================================',0DH,0AH,'$'
    sep_long      DB '============================================================',0DH,0AH,'$'
    sep2          DB '----------------------------------------',0DH,0AH,'$'
    sep2_long     DB '------------------------------------------------------------',0DH,0AH,'$'

    header        DB 0DH,0AH
                  DB '========================================',0DH,0AH
                  DB '     8086 SALES & INVENTORY SYSTEM',0DH,0AH
                  DB '========================================',0DH,0AH,'$'

    menu          DB ' [1] Add New Product Item',0DH,0AH
                  DB ' [2] Restock / Update Inventory',0DH,0AH
                  DB ' [3] Process POS Sale Transaction',0DH,0AH
                  DB ' [4] View Inventory & Low-Stock Alerts',0DH,0AH
                  DB ' [5] View Daily Sales Summary',0DH,0AH
                  DB ' [6] Exit Program',0DH,0AH
                  DB '----------------------------------------',0DH,0AH
                  DB 'Enter Choice: $'

    choiceErr     DB 'Enter only 1-6. Try Again.',0DH,0AH,'$'

    ; Pre-seeded inventory and sales data (10 item slots total)
    ITEM_CODES    DW 1001, 1002, 1003, 1004, 1005, 5 DUP(0)
    ITEM_PRICE    DW 120, 75, 250, 45, 300, 5 DUP(0)
    ITEM_STOCK    DB 25, 10, 5, 50, 12, 5 DUP(0)
    ITEM_SOLD     DW 8, 12, 3, 20, 4, 5 DUP(0)
    ITEM_REVENUE  DW 960, 900, 750, 900, 1100, 5 DUP(0)
    ITEM_NAMES    DB 'Rice','$',15 DUP('$')
                  DB 'Wheat Flour','$',8 DUP('$')
                  DB 'Cooking Oil','$',8 DUP('$')
                  DB 'Sugar','$',14 DUP('$')
                  DB 'Coffee Beans','$',7 DUP('$')
                  DB 100 DUP('$')
    TOTAL_REVENUE DW 4610
    TOTAL_UNITS   DW 47

    ; Prompts
    pCode         DB 0DH,0AH,'Enter Product Code (100-9999): $'
    pName         DB 0DH,0AH,'Enter Product Name (1-19 characters): $'
    pPrice        DB 0DH,0AH,'Enter Unit Price (10-5000): $'
    pNewPrice     DB 0DH,0AH,'Enter New Unit Price (10-5000): $'
    pStock        DB 0DH,0AH,'Enter Initial Stock (1-100): $'
    pAddStock     DB 0DH,0AH,'Enter Additional Stock to add: $'
    pQty          DB 0DH,0AH,'Enter Purchase Quantity: $'
    pCash         DB         'Enter Cash Tendered: $'
    pItem         DB 0DH,0AH,'Item: $'
    pCurStock     DB ' | Current Stock: $'
    pPriceLbl     DB ' | Price: $'
    pAvail        DB ' | Available: $'

    ; Status & Error Messages
    msgOK         DB 0DH,0AH,'[OK] Product added to inventory successfully.',0DH,0AH,'$'
    msgUnits      DB ' units.',0DH,0AH,'$'
    msgNotFound   DB 0DH,0AH,'[ERR] Product Code not found.',0DH,0AH,'$'
    msgFull       DB 0DH,0AH,'[ERR] Inventory full (10 items max).',0DH,0AH,'$'
    msgDup        DB 0DH,0AH,'[ERR] Duplicate Product Code.',0DH,0AH,'$'
    msgBadCode    DB 0DH,0AH,'[ERR] Invalid Product Code.',0DH,0AH,'$'
    msgBadNumber  DB 0DH,0AH,'[ERR] Enter a whole number using up to 5 digits.',0DH,0AH,'$'
    msgBadName    DB 0DH,0AH,'[ERR] Name must be 1-19 characters and cannot contain a dollar sign.',0DH,0AH,'$'
    msgBadAction  DB 0DH,0AH,'[ERR] Select 1 to add stock or 2 to change the price.',0DH,0AH,'$'
    msgBadPrice   DB 0DH,0AH,'[ERR] Invalid Unit Price.',0DH,0AH,'$'
    msgBadStock   DB 0DH,0AH,'[ERR] Invalid Stock Quantity.',0DH,0AH,'$'
    msgBadRestock DB 0DH,0AH,'[ERR] Added quantity would make total stock exceed 255.',0DH,0AH,'$'
    msgStockFull  DB 0DH,0AH,'[ERR] Stock is already at the 255-unit limit.',0DH,0AH,'$'
    msgBadQty     DB 0DH,0AH,'[ERR] Invalid quantity.',0DH,0AH,'$'
    msgNoStock    DB 0DH,0AH,'[ERR] Insufficient stock.',0DH,0AH,'$'
    msgLowCash    DB 0DH,0AH,'[ERR] Cash less than total due.',0DH,0AH,'$'
    msgOverflow   DB 0DH,0AH,'[ERR] Arithmetic overflow.',0DH,0AH,'$'
    msgTxnOK      DB         '[OK] Transaction recorded. Remaining Stock: $'
    msgNewStock   DB 0DH,0AH,'[OK] Restock successful. New Stock: $'
    msgAndPrice   DB 0DH,0AH,'[OK] Unit Price updated to: $'

    ; Receipt Labels
    rcptHdr       DB 0DH,0AH,0DH,0AH
                  DB '----------------------------------------',0DH,0AH
                  DB '              SALES RECEIPT',0DH,0AH
                  DB '----------------------------------------',0DH,0AH,'$'
    lblItem       DB         'Item         : $'
    lblQty        DB 0DH,0AH,'Quantity     : $'
    lblSub        DB 0DH,0AH,'Subtotal     : $'
    lblDisc       DB 0DH,0AH,'Bulk Discount: $'
    lblDue        DB 0DH,0AH,'TOTAL DUE    : $'
    lblChange     DB 0DH,0AH,'CHANGE DUE   : $'

    ; Inventory & Summary Headers
    invHdr        DB 0DH,0AH
                  DB '============================================================',0DH,0AH
                  DB '            CURRENT INVENTORY & STOCK STATUS',0DH,0AH
                  DB '============================================================',0DH,0AH
                  DB 'CODE   ITEM NAME            PRICE     STOCK    STATUS',0DH,0AH
                  DB '------------------------------------------------------------',0DH,0AH,'$'
    lowFlag       DB '[LOW STOCK]$'
    okFlag        DB 'OK$'
    sumHdr        DB 0DH,0AH
                  DB '============================================================',0DH,0AH
                  DB '                 DAILY SALES SUMMARY REPORT',0DH,0AH
                  DB '============================================================',0DH,0AH
                  DB 'CODE   ITEM NAME            UNITS SOLD     NET REVENUE',0DH,0AH
                  DB '------------------------------------------------------------',0DH,0AH,'$'
    lblTotItems   DB         'Total Items Sold Today    : $'
    lblGrand      DB 0DH,0AH,'GRAND TOTAL DAILY REVENUE : $'
    lblRestockUpd DB 0DH,0AH,'Choose an inventory update:',0DH,0AH
                  DB '  [1] Add stock',0DH,0AH
                  DB '  [2] Change unit price',0DH,0AH
                  DB 'Select option (1-2): $'

    ; Scratch & Input Buffers
    nameBuf       DB 21, 0, 21 DUP('$')
    choiceBuf     DB 2, 0, 3 DUP(0)
    numBuf        DB 7, 0, 7 DUP(0)
    tmpWord       DW 0
    codeVal       DW 0
    curIdx        DW 0
    qtyVal        DW 0
    subtotal      DW 0
    discount      DW 0
    due           DW 0
    cashVal       DW 0
    changeVal     DW 0
    paddedName    DB 20 DUP(' ')
    paddedNameEnd DB '$'

; ============================================================
;  MODULE 2 : PROGRAM ENTRY & MENU CONTROLLER
; ============================================================
.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

MENU_LOOP:
    LEA DX, header
    CALL PRINT_STR
    LEA DX, menu
    CALL PRINT_STR

    ; Buffered line choice prevents leftover Enter key from bleeding into next prompt
    CALL READ_CHOICE
    PUSHF
    MOV BL, AL
    LEA DX, crlf
    CALL PRINT_STR
    POPF
    JC  DO_MENU

    CMP BL, '1'
    JB  DO_MENU
    CMP BL, '6'
    JA  DO_MENU

    CMP BL, '1'
    JE  DO_ADD
    CMP BL, '2'
    JE  DO_RESTOCK
    CMP BL, '3'
    JE  DO_POS
    CMP BL, '4'
    JE  DO_VIEW
    CMP BL, '5'
    JE  DO_SUMMARY
    CMP BL, '6'
    JE  DO_EXIT
    JMP MENU_LOOP

DO_ADD:     CALL ADD_PRODUCT
            JMP MENU_LOOP
DO_RESTOCK: CALL RESTOCK
            JMP MENU_LOOP
DO_POS:     CALL POS_SALE
            JMP MENU_LOOP
DO_VIEW:    CALL VIEW_INVENTORY
            JMP MENU_LOOP
DO_SUMMARY: CALL SALES_SUMMARY
            JMP MENU_LOOP

DO_MENU:
    LEA DX, choiceErr
    CALL PRINT_STR
    LEA DX, crlf
    CALL PRINT_STR
    JMP MENU_LOOP

DO_EXIT:
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; ============================================================
;  MODULE 3 : CORE BUSINESS FEATURES
; ============================================================

; ------------------------------------------------------------
;  ADD_PRODUCT : Option [1] Add New Product Item
; ------------------------------------------------------------
ADD_PRODUCT PROC
    ; Find empty slot
    XOR SI, SI
    MOV CX, 10
AP_FIND:
    CMP WORD PTR ITEM_CODES[SI], 0
    JE  AP_SLOT
    ADD SI, 2
    LOOP AP_FIND
    LEA DX, msgFull
    CALL PRINT_STR
    RET
AP_SLOT:
    MOV AX, SI
    SHR AX, 1
    MOV curIdx, AX

    ; --- Code ---
    CALL PROMPT_VALID_CODE
    JNC AP_CHECK_DUP
    RET
AP_CHECK_DUP:
    CALL FIND_BY_CODE
    JNC AP_DUP
    JMP AP_CODE_OK
AP_DUP:
    LEA DX, msgDup
    CALL PRINT_STR
    RET
AP_CODE_OK:

    ; --- Name ---
AP_NAME:
    LEA DX, pName
    CALL PRINT_STR
    MOV BYTE PTR nameBuf+1, 0
    LEA DX, nameBuf
    MOV AH, 0AH
    INT 21H
    MOV AL, nameBuf+1
    CMP AL, 1
    JB  AP_BADNAME
    CMP AL, 19
    JA  AP_BADNAME
    LEA SI, nameBuf+2
    XOR CH, CH
    MOV CL, nameBuf+1
AP_NAME_CHECK:
    CMP BYTE PTR [SI], '$'
    JE  AP_BADNAME
    INC SI
    LOOP AP_NAME_CHECK

    ; Copy actual length chars to ITEM_NAMES + index*20
    MOV AX, curIdx
    MOV DX, 20
    MUL DX
    LEA DI, ITEM_NAMES
    ADD DI, AX
    LEA SI, nameBuf+2
    MOV CL, nameBuf+1
    XOR CH, CH
    JCXZ AP_NAME_TERM
AP_NAME_CPY:
    MOV AL, [SI]
    MOV [DI], AL
    INC SI
    INC DI
    LOOP AP_NAME_CPY
AP_NAME_TERM:
    MOV BYTE PTR [DI], '$'
    JMP AP_PRICE

AP_BADNAME:
    LEA DX, msgBadName
    CALL PRINT_STR
    JMP AP_NAME

    ; --- Price ---
AP_PRICE:
    LEA DX, pPrice
    CALL PRINT_STR
    CALL READ_NUM
    JC  AP_BADNUM_PRICE
    MOV tmpWord, AX
    CMP AX, 10
    JB  AP_BADPRICE
    CMP AX, 5000
    JA  AP_BADPRICE
    MOV BX, curIdx
    SHL BX, 1
    MOV AX, tmpWord
    MOV WORD PTR ITEM_PRICE[BX], AX
    JMP AP_STOCK
AP_BADNUM_PRICE:
    LEA DX, msgBadNumber
    CALL PRINT_STR
    JMP AP_PRICE
AP_BADPRICE:
    LEA DX, msgBadPrice
    CALL PRINT_STR
    JMP AP_PRICE

    ; --- Stock ---
AP_STOCK:
    LEA DX, pStock
    CALL PRINT_STR
    CALL READ_NUM
    JC  AP_BADNUM_STOCK
    MOV tmpWord, AX
    CMP AX, 1
    JB  AP_BADSTOCK
    CMP AX, 100
    JA  AP_BADSTOCK
    MOV BX, curIdx
    MOV AX, tmpWord
    MOV BYTE PTR ITEM_STOCK[BX], AL
    MOV BX, curIdx
    SHL BX, 1
    MOV AX, codeVal
    MOV WORD PTR ITEM_CODES[BX], AX
    JMP AP_SUCCESS
AP_BADNUM_STOCK:
    LEA DX, msgBadNumber
    CALL PRINT_STR
    JMP AP_STOCK
AP_BADSTOCK:
    LEA DX, msgBadStock
    CALL PRINT_STR
    JMP AP_STOCK

AP_SUCCESS:
    LEA DX, msgOK
    CALL PRINT_STR
    RET
ADD_PRODUCT ENDP

; ------------------------------------------------------------
;  RESTOCK : Option [2] Restock / Update Inventory
; ------------------------------------------------------------
RESTOCK PROC
    CALL PROMPT_VALID_CODE
    JNC RS_LOOKUP
    RET
RS_LOOKUP:
    CALL FIND_BY_CODE
    JNC RS_FOUND
    LEA DX, msgNotFound
    CALL PRINT_STR
    RET
RS_FOUND:
    MOV AX, SI
    SHR AX, 1
    MOV curIdx, AX

    ; Show item line
    LEA DX, pItem
    CALL PRINT_STR
    CALL PRINT_CUR_ITEM_NAME
    LEA DX, pCurStock
    CALL PRINT_STR
    MOV BX, curIdx
    MOV AL, ITEM_STOCK[BX]
    XOR AH, AH
    CALL PRINT_NUM
    LEA DX, pPriceLbl
    CALL PRINT_STR
    MOV BX, curIdx
    SHL BX, 1
    MOV AX, ITEM_PRICE[BX]
    CALL PRINT_NUM

    ; Ask action
RS_ACTION:
    LEA DX, lblRestockUpd
    CALL PRINT_STR
    CALL READ_CHOICE
    JC  RS_BADACTION
    MOV BL, AL

    CMP BL, '1'
    JE  RS_ADD
    CMP BL, '2'
    JNE RS_BADACTION
    JMP RS_PRICE
RS_BADACTION:
    LEA DX, msgBadAction
    CALL PRINT_STR
    JMP RS_ACTION

RS_ADD:
    MOV BX, curIdx
    MOV AL, ITEM_STOCK[BX]
    CMP AL, 255
    JE  RS_STOCK_FULL
RS_ADD_PROMPT:
    LEA DX, pAddStock
    CALL PRINT_STR
    CALL READ_NUM
    JC  RS_BADNUM_STOCK
    MOV tmpWord, AX
    CMP AX, 0
    JE  RS_BADSTOCKADD
    MOV BX, curIdx
    MOV AL, ITEM_STOCK[BX]
    XOR AH, AH
    ADD AX, tmpWord
    CMP AX, 255
    JA  RS_BADRESTOCK
RS_OK:
    MOV BX, curIdx
    MOV ITEM_STOCK[BX], AL
    LEA DX, msgNewStock
    CALL PRINT_STR
    MOV BX, curIdx
    MOV AL, ITEM_STOCK[BX]
    XOR AH, AH
    CALL PRINT_NUM
    LEA DX, msgUnits
    CALL PRINT_STR
    RET
RS_BADNUM_STOCK:
    LEA DX, msgBadNumber
    CALL PRINT_STR
    JMP RS_ADD_PROMPT
RS_BADSTOCKADD:
    LEA DX, msgBadStock
    CALL PRINT_STR
    JMP RS_ADD_PROMPT
RS_BADRESTOCK:
    LEA DX, msgBadRestock
    CALL PRINT_STR
    JMP RS_ADD_PROMPT
RS_STOCK_FULL:
    LEA DX, msgStockFull
    CALL PRINT_STR
    JMP RS_ACTION

RS_PRICE:
    LEA DX, pNewPrice
    CALL PRINT_STR
    CALL READ_NUM
    JC  RS_BADNUM_PRICE
    MOV tmpWord, AX
    CMP AX, 10
    JB  RS_BADP
    CMP AX, 5000
    JA  RS_BADP
    MOV BX, curIdx
    SHL BX, 1
    MOV AX, tmpWord
    MOV WORD PTR ITEM_PRICE[BX], AX
    LEA DX, msgAndPrice
    CALL PRINT_STR
    MOV AX, tmpWord
    CALL PRINT_NUM
    LEA DX, crlf
    CALL PRINT_STR
    RET
RS_BADNUM_PRICE:
    LEA DX, msgBadNumber
    CALL PRINT_STR
    JMP RS_PRICE
RS_BADP:
    LEA DX, msgBadPrice
    CALL PRINT_STR
    JMP RS_PRICE
RESTOCK ENDP

; ------------------------------------------------------------
;  POS_SALE : Option [3] Process POS Sale Transaction
; ------------------------------------------------------------
POS_SALE PROC
    CALL PROMPT_VALID_CODE
    JNC PS_LOOKUP
    RET
PS_LOOKUP:
    CALL FIND_BY_CODE
    JNC PS_FOUND
    LEA DX, msgNotFound
    CALL PRINT_STR
    RET
PS_FOUND:
    MOV AX, SI
    SHR AX, 1
    MOV curIdx, AX

    ; Show item info
    LEA DX, pItem
    CALL PRINT_STR
    CALL PRINT_CUR_ITEM_NAME
    LEA DX, pPriceLbl
    CALL PRINT_STR
    MOV BX, curIdx
    SHL BX, 1
    MOV AX, ITEM_PRICE[BX]
    CALL PRINT_NUM
    LEA DX, pAvail
    CALL PRINT_STR
    MOV BX, curIdx
    MOV AL, ITEM_STOCK[BX]
    XOR AH, AH
    CALL PRINT_NUM
    CMP AX, 0
    JNE PS_HAS_STOCK
    JMP PS_EMPTY_STOCK
PS_HAS_STOCK:

    ; Quantity
PS_QTY_PROMPT:
    LEA DX, pQty
    CALL PRINT_STR
    CALL READ_NUM
    JNC PS_QTY_NUMBER_OK
    JMP PS_BADNUM_QTY
PS_QTY_NUMBER_OK:
    MOV qtyVal, AX
    CMP AX, 0
    JNE PS_QTY_VALID
    JMP PS_BADQTY
PS_QTY_VALID:
    MOV BX, curIdx
    MOV DL, ITEM_STOCK[BX]
    XOR DH, DH
    CMP AX, DX
    JBE PS_STOCK_VALID
    JMP PS_NOSTOCK
PS_STOCK_VALID:

    ; Subtotal = qty * price
    MOV BX, curIdx
    SHL BX, 1
    MOV AX, qtyVal
    MUL WORD PTR ITEM_PRICE[BX]
    CMP DX, 0
    JE  PS_NO_OVF
    JMP PS_OVF
PS_NO_OVF:
    MOV subtotal, AX

    ; Discount
    MOV discount, 0
    CMP AX, 1000
    JB  PS_NODISC
    MOV discount, 100
PS_NODISC:
    MOV AX, subtotal
    SUB AX, discount
    MOV due, AX

    ; Receipt
    LEA DX, rcptHdr
    CALL PRINT_STR
    LEA DX, lblItem
    CALL PRINT_STR
    CALL PRINT_CUR_ITEM_NAME
    LEA DX, lblQty
    CALL PRINT_STR
    MOV AX, qtyVal
    CALL PRINT_NUM
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, 'x'
    CALL PRINT_CHAR
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV BX, curIdx
    SHL BX, 1
    MOV AX, ITEM_PRICE[BX]
    CALL PRINT_NUM
    LEA DX, lblSub
    CALL PRINT_STR
    MOV AX, subtotal
    CALL PRINT_NUM
    LEA DX, lblDisc
    CALL PRINT_STR
    MOV AX, discount
    CALL PRINT_NUM
    LEA DX, lblDue
    CALL PRINT_STR
    MOV AX, due
    CALL PRINT_NUM
    LEA DX, crlf
    CALL PRINT_STR
    LEA DX, sep2
    CALL PRINT_STR

    ; Cash
PS_CASH_PROMPT:
    LEA DX, pCash
    CALL PRINT_STR
    CALL READ_NUM
    JNC PS_CASH_NUMBER_OK
    JMP PS_BADNUM_CASH
PS_CASH_NUMBER_OK:
    MOV cashVal, AX
    CMP AX, due
    JAE PS_CASH_OK
    JMP PS_LOWCASH
PS_CASH_OK:
    SUB AX, due
    MOV changeVal, AX

    ; Verify revenue totals will not overflow 16-bit max (65,535)
    MOV BX, curIdx
    SHL BX, 1
    MOV AX, ITEM_REVENUE[BX]
    ADD AX, due
    JNC PS_CHK_TOT_REV
    JMP PS_REV_OVF
PS_CHK_TOT_REV:
    MOV AX, TOTAL_REVENUE
    ADD AX, due
    JNC PS_COMMIT
    JMP PS_REV_OVF

PS_COMMIT:
    ; Update inventory and totals only after all checks pass
    MOV BX, curIdx
    MOV AL, ITEM_STOCK[BX]
    SUB AL, BYTE PTR qtyVal
    MOV ITEM_STOCK[BX], AL

    MOV BX, curIdx
    SHL BX, 1
    MOV AX, qtyVal
    ADD WORD PTR ITEM_SOLD[BX], AX
    ADD TOTAL_UNITS, AX

    MOV BX, curIdx
    SHL BX, 1
    MOV AX, due
    ADD WORD PTR ITEM_REVENUE[BX], AX
    ADD TOTAL_REVENUE, AX

    LEA DX, lblChange
    CALL PRINT_STR
    MOV AX, changeVal
    CALL PRINT_NUM
    LEA DX, crlf
    CALL PRINT_STR
    LEA DX, sep
    CALL PRINT_STR

    LEA DX, msgTxnOK
    CALL PRINT_STR
    MOV BX, curIdx
    MOV AL, ITEM_STOCK[BX]
    XOR AH, AH
    CALL PRINT_NUM
    LEA DX, crlf
    CALL PRINT_STR
    RET

PS_BADQTY:
    LEA DX, msgBadQty
    CALL PRINT_STR
    JMP PS_QTY_PROMPT
PS_BADNUM_QTY:
    LEA DX, msgBadNumber
    CALL PRINT_STR
    JMP PS_QTY_PROMPT
PS_NOSTOCK:
    LEA DX, msgNoStock
    CALL PRINT_STR
    JMP PS_QTY_PROMPT
PS_EMPTY_STOCK:
    LEA DX, msgNoStock
    CALL PRINT_STR
    RET
PS_OVF:
    LEA DX, msgOverflow
    CALL PRINT_STR
    JMP PS_QTY_PROMPT
PS_REV_OVF:
    LEA DX, msgOverflow
    CALL PRINT_STR
    RET
PS_LOWCASH:
    LEA DX, msgLowCash
    CALL PRINT_STR
    JMP PS_CASH_PROMPT
PS_BADNUM_CASH:
    LEA DX, msgBadNumber
    CALL PRINT_STR
    JMP PS_CASH_PROMPT
POS_SALE ENDP

; ------------------------------------------------------------
;  VIEW_INVENTORY : Option [4] View Inventory & Low-Stock Alerts
; ------------------------------------------------------------
VIEW_INVENTORY PROC
    LEA DX, invHdr
    CALL PRINT_STR
    XOR CX, CX

VI_LOOP:
    MOV BX, CX
    SHL BX, 1
    MOV AX, ITEM_CODES[BX]
    TEST AX, AX
    JZ  VI_SKIP                 ; skip empty row (no newline printed)

    ; Code + 3 spaces
    PUSH CX
    MOV CX, 4
    CALL PRINT_NUM_PAD
    MOV CX, 3
    CALL PRINT_SPACES
    POP CX

    ; Name (padded 20) + 1 space
    PUSH CX
    CALL PAD_NAME
    CALL PRINT_PADDED_NAME
    POP CX
    MOV DL, ' '
    CALL PRINT_CHAR

    ; Price + 5 spaces
    MOV BX, CX
    SHL BX, 1
    MOV AX, ITEM_PRICE[BX]
    PUSH CX
    MOV CX, 5
    CALL PRINT_NUM_LEFT
    MOV CX, 5
    CALL PRINT_SPACES
    POP CX

    ; Stock + 4 spaces
    MOV BX, CX
    MOV AL, ITEM_STOCK[BX]
    XOR AH, AH
    PUSH CX
    MOV CX, 5
    CALL PRINT_NUM_LEFT
    MOV CX, 4
    CALL PRINT_SPACES
    POP CX

    ; Status + newline
    MOV BX, CX
    LEA DX, lowFlag
    CMP ITEM_STOCK[BX], 5
    JBE VI_STATUS
    LEA DX, okFlag
VI_STATUS:
    CALL PRINT_STR
    LEA DX, crlf
    CALL PRINT_STR

VI_SKIP:
    INC CX
    CMP CX, 10
    JB  VI_LOOP

    LEA DX, sep_long
    CALL PRINT_STR
    RET
VIEW_INVENTORY ENDP

; ------------------------------------------------------------
;  SALES_SUMMARY : Option [5] View Daily Sales Summary
; ------------------------------------------------------------
SALES_SUMMARY PROC
    LEA DX, sumHdr
    CALL PRINT_STR
    XOR CX, CX

SS_LOOP:
    MOV BX, CX
    SHL BX, 1
    MOV AX, ITEM_CODES[BX]
    TEST AX, AX
    JZ  SS_SKIP                 ; skip empty row (no newline printed)

    ; Code + 3 spaces
    PUSH CX
    MOV CX, 4
    CALL PRINT_NUM_PAD
    MOV CX, 3
    CALL PRINT_SPACES
    POP CX

    ; Name (padded 20) + 1 space
    PUSH CX
    CALL PAD_NAME
    CALL PRINT_PADDED_NAME
    POP CX
    MOV DL, ' '
    CALL PRINT_CHAR

    ; Units sold + 5 spaces
    MOV BX, CX
    SHL BX, 1
    MOV AX, ITEM_SOLD[BX]
    PUSH CX
    MOV CX, 10
    CALL PRINT_NUM_LEFT
    MOV CX, 5
    CALL PRINT_SPACES
    POP CX

    ; Revenue + newline
    MOV BX, CX
    SHL BX, 1
    MOV AX, ITEM_REVENUE[BX]
    PUSH CX
    MOV CX, 11
    CALL PRINT_NUM_LEFT
    POP CX
    LEA DX, crlf
    CALL PRINT_STR

SS_SKIP:
    INC CX
    CMP CX, 10
    JB  SS_LOOP

    ; Totals
    LEA DX, sep2_long
    CALL PRINT_STR
    LEA DX, lblTotItems
    CALL PRINT_STR
    MOV AX, TOTAL_UNITS
    CALL PRINT_NUM
    LEA DX, lblGrand
    CALL PRINT_STR
    MOV AX, TOTAL_REVENUE
    CALL PRINT_NUM
    LEA DX, crlf
    CALL PRINT_STR
    LEA DX, sep_long
    CALL PRINT_STR
    RET
SALES_SUMMARY ENDP

; ============================================================
;  MODULE 4 : SHARED INVENTORY & VALIDATION HELPERS
; ============================================================

; ------------------------------------------------------------
;  PROMPT_VALID_CODE : prompt & validate product code (100..9999)
;  Outputs: AX = codeVal (CF=0 if valid), or prints error & CF=1
; ------------------------------------------------------------
PROMPT_VALID_CODE PROC
    LEA DX, pCode
    CALL PRINT_STR
    CALL READ_NUM
    JC  PVC_ERR
    CMP AX, 100
    JB  PVC_ERR
    CMP AX, 9999
    JA  PVC_ERR
    MOV codeVal, AX
    CLC
    RET
PVC_ERR:
    LEA DX, msgBadCode
    CALL PRINT_STR
    STC
    RET
PROMPT_VALID_CODE ENDP

; ------------------------------------------------------------
;  FIND_BY_CODE : search ITEM_CODES for AX
;  Outputs: SI = byte offset (index*2), CF=0 if found, CF=1 if not
; ------------------------------------------------------------
FIND_BY_CODE PROC
    PUSH BX
    PUSH CX
    PUSH DX
    XOR SI, SI
    MOV CX, 10
    MOV BX, AX
FBC_LOOP:
    CMP WORD PTR ITEM_CODES[SI], BX
    JE  FBC_FOUND
    ADD SI, 2
    LOOP FBC_LOOP
    STC
    JMP FBC_EXIT
FBC_FOUND:
    CLC
FBC_EXIT:
    POP DX
    POP CX
    POP BX
    RET
FIND_BY_CODE ENDP

; ------------------------------------------------------------
;  NAME_ADDR : compute address of item name for index CX (0..9)
;  Outputs: SI = ITEM_NAMES + CX*20
; ------------------------------------------------------------
NAME_ADDR PROC
    PUSH AX
    PUSH DX
    MOV AX, CX
    MOV DX, 20
    MUL DX
    LEA SI, ITEM_NAMES
    ADD SI, AX
    POP DX
    POP AX
    RET
NAME_ADDR ENDP

; ------------------------------------------------------------
;  PRINT_CUR_ITEM_NAME : print name of item at curIdx
; ------------------------------------------------------------
PRINT_CUR_ITEM_NAME PROC
    PUSH CX
    PUSH SI
    MOV CX, curIdx
    CALL NAME_ADDR
    CALL PRINT_NAME_SI
    POP SI
    POP CX
    RET
PRINT_CUR_ITEM_NAME ENDP

; ------------------------------------------------------------
;  PAD_NAME : copy name at index CX into 20-char paddedName
; ------------------------------------------------------------
PAD_NAME PROC
    PUSH AX
    PUSH CX
    PUSH SI
    PUSH DI
    CALL NAME_ADDR
    LEA DI, paddedName
    MOV CX, 20
PADN_LOOP:
    MOV AL, [SI]
    CMP AL, '$'
    JE  PADN_FILL
    MOV [DI], AL
    INC SI
    INC DI
    DEC CX
    JNZ PADN_LOOP
    JMP PADN_DONE
PADN_FILL:
    MOV BYTE PTR [DI], ' '
    INC DI
    DEC CX
    JNZ PADN_FILL
PADN_DONE:
    POP DI
    POP SI
    POP CX
    POP AX
    RET
PAD_NAME ENDP

; ------------------------------------------------------------
;  PRINT_PADDED_NAME : print paddedName buffer
; ------------------------------------------------------------
PRINT_PADDED_NAME PROC
    LEA DX, paddedName
    CALL PRINT_STR
    RET
PRINT_PADDED_NAME ENDP

; ============================================================
;  MODULE 5 : LOW-LEVEL I/O & FORMATTING UTILITIES
; ============================================================

; ------------------------------------------------------------
;  PRINT_STR : print '$'-terminated string at DX
; ------------------------------------------------------------
PRINT_STR PROC
    MOV AH, 09H
    INT 21H
    RET
PRINT_STR ENDP

; ------------------------------------------------------------
;  PRINT_CHAR : print single character in DL
; ------------------------------------------------------------
PRINT_CHAR PROC
    MOV AH, 02H
    INT 21H
    RET
PRINT_CHAR ENDP

; ------------------------------------------------------------
;  PRINT_SPACES : print CX spaces safely (handles CX = 0)
; ------------------------------------------------------------
PRINT_SPACES PROC
    JCXZ PS_DONE
PS_LOOP:
    MOV DL, ' '
    CALL PRINT_CHAR
    LOOP PS_LOOP
PS_DONE:
    RET
PRINT_SPACES ENDP

; ------------------------------------------------------------
;  PRINT_NAME_SI : print '$'-terminated string at SI
; ------------------------------------------------------------
PRINT_NAME_SI PROC
    PUSH AX
    PUSH DX
    PUSH SI
PNS_LOOP:
    MOV AL, [SI]
    CMP AL, '$'
    JE  PNS_DONE
    MOV DL, AL
    CALL PRINT_CHAR
    INC SI
    JMP PNS_LOOP
PNS_DONE:
    POP SI
    POP DX
    POP AX
    RET
PRINT_NAME_SI ENDP

; ------------------------------------------------------------
;  PRINT_NUM : print unsigned AX in decimal (preserves AX..DX)
; ------------------------------------------------------------
PRINT_NUM PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    XOR CX, CX
    MOV BX, 10
PN_DIV:
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX
    TEST AX, AX
    JNZ PN_DIV
PN_OUT:
    POP DX
    ADD DL, '0'
    CALL PRINT_CHAR
    LOOP PN_OUT
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_NUM ENDP

; ------------------------------------------------------------
;  PRINT_NUM_PAD : print AX right-aligned in field width CX
; ------------------------------------------------------------
PRINT_NUM_PAD PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    MOV SI, AX
    MOV DI, CX
    MOV BX, 10
    XOR CX, CX
    MOV AX, SI
PNP_COUNT:
    XOR DX, DX
    DIV BX
    INC CX
    TEST AX, AX
    JNZ PNP_COUNT
    SUB DI, CX
    JBE PNP_PRINT
PNP_SPACES:
    MOV DL, ' '
    CALL PRINT_CHAR
    DEC DI
    JNZ PNP_SPACES
PNP_PRINT:
    MOV AX, SI
    CALL PRINT_NUM
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_NUM_PAD ENDP

; ------------------------------------------------------------
;  PRINT_NUM_LEFT : print AX left-aligned in field width CX
; ------------------------------------------------------------
PRINT_NUM_LEFT PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    MOV SI, AX
    MOV DI, CX
    MOV BX, 10
    XOR CX, CX
    MOV AX, SI
PNL_COUNT:
    XOR DX, DX
    DIV BX
    INC CX
    TEST AX, AX
    JNZ PNL_COUNT
    CMP DI, CX
    JBE PNL_PRINT
    SUB DI, CX
    MOV AX, SI
    CALL PRINT_NUM
PNL_SPACES:
    MOV DL, ' '
    CALL PRINT_CHAR
    DEC DI
    JNZ PNL_SPACES
    JMP PNL_DONE
PNL_PRINT:
    MOV AX, SI
    CALL PRINT_NUM
PNL_DONE:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_NUM_LEFT ENDP

; ------------------------------------------------------------
;  READ_NUM : read unsigned decimal into AX (CF=1 if invalid)
; ------------------------------------------------------------
READ_NUM PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    MOV BYTE PTR numBuf+1, 0
    LEA DX, numBuf
    MOV AH, 0AH
    INT 21H
    MOV CL, numBuf+1
    XOR CH, CH
    JCXZ RN_INVALID
    CMP CX, 5
    JA  RN_INVALID
    XOR AX, AX
    LEA SI, numBuf+2
RN_PARSE:
    MOV BL, [SI]
    CMP BL, '0'
    JB  RN_INVALID
    CMP BL, '9'
    JA  RN_INVALID
    SUB BL, '0'
    XOR BH, BH
    MOV DI, BX
    MOV BX, 10
    MUL BX
    OR  DX, DX
    JNZ RN_INVALID
    ADD AX, DI
    JC  RN_INVALID
    INC SI
    LOOP RN_PARSE
    CLC
    JMP RN_EXIT
RN_INVALID:
    STC
RN_EXIT:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    RET
READ_NUM ENDP

; ------------------------------------------------------------
;  READ_CHOICE : read single char into AL (CF=1 if length != 1)
; ------------------------------------------------------------
READ_CHOICE PROC
    MOV BYTE PTR choiceBuf+1, 0
    LEA DX, choiceBuf
    MOV AH, 0AH
    INT 21H
    CMP BYTE PTR choiceBuf+1, 1
    JNE RC_INVALID
    MOV AL, choiceBuf+2
    CLC
    RET
RC_INVALID:
    STC
    RET
READ_CHOICE ENDP

END MAIN