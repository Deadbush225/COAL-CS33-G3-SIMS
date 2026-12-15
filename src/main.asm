; ============================================================
;            SALES & INVENTORY MANAGEMENT SYSTEM
; ============================================================

.MODEL SMALL
.STACK 100H

.DATA
    crlf        DB 0DH,0AH,'$'
    sep         DB '========================================',0DH,0AH,'$'
    sep2        DB '----------------------------------------',0DH,0AH,'$'

    header      DB '========================================',0DH,0AH
                DB '   8086 SALES & INVENTORY SYSTEM',0DH,0AH
                DB '========================================',0DH,0AH,'$'

    menu        DB ' [1] Add New Product Item',0DH,0AH
                DB ' [2] Restock / Update Inventory',0DH,0AH
                DB ' [3] Process POS Sale Transaction',0DH,0AH
                DB ' [4] View Inventory & Low-Stock Alerts',0DH,0AH
                DB ' [5] View Daily Sales Summary',0DH,0AH
                DB ' [6] Exit Program',0DH,0AH
                DB '----------------------------------------',0DH,0AH
                DB 'Enter Choice: $'  
                
    choiceErr   DB 'Enter only 1-6. Try Again.',0DH,0AH, '$'

    ; data arrays (10 items)
    ITEM_CODES    DW 10 DUP(0)        ; 16-bit SKU (0 = empty)
    ITEM_PRICE    DW 10 DUP(0)        ; unit price
    ITEM_STOCK    DB 10 DUP(0)        ; stock 0..255
    ITEM_SOLD     DW 10 DUP(0)        ; units sold
    ITEM_REVENUE  DW 10 DUP(0)        ; net revenue per item
    ITEM_NAMES    DB 200 DUP('$')     ; 10 x 20 bytes
    TOTAL_REVENUE DW 0
    TOTAL_UNITS   DW 0

    ; prompts
    pCode        DB 0DH,0AH,'Enter Product Code (100-9999): $'
    pName        DB 0DH,0AH,'Enter Product Name (Max 19 chars): $'
    pPrice       DB 0DH,0AH,'Enter Unit Price (10-5000): $'
    pStock       DB 0DH,0AH,'Enter Initial Stock (1-100): $'
    pAddStock    DB 0DH,0AH,'Enter Additional Stock to Add: $'
    pQty         DB 0DH,0AH,'Enter Purchase Quantity: $'
    pCash        DB 0DH,0AH,'Enter Cash Tendered: $'
    pItem        DB 0DH,0AH,'Item: $'
    pCurStock    DB ' | Current Stock: $'
    pPriceLbl    DB ' | Price: $'
    pAvail       DB ' | Available: $'

    msgOK        DB 0DH,0AH,'[OK] Product added to inventory successfully.',0DH,0AH,'$'
    msgRestock   DB 0DH,0AH,'[OK] Stock updated. New Stock: $'
    msgUnits     DB ' units.',0DH,0AH,'$'
    msgNotFound  DB 0DH,0AH,'[ERR] Product Code not found.',0DH,0AH,'$'
    msgFull      DB 0DH,0AH,'[ERR] Inventory full (10 items max).',0DH,0AH,'$'
    msgDup       DB 0DH,0AH,'[ERR] Duplicate Product Code.',0DH,0AH,'$'
    msgBadCode   DB 0DH,0AH,'[ERR] Invalid Product Code.',0DH,0AH,'$'
    msgBadPrice  DB 0DH,0AH,'[ERR] Invalid Unit Price.',0DH,0AH,'$'
    msgBadStock  DB 0DH,0AH,'[ERR] Invalid Stock Quantity.',0DH,0AH,'$'
    msgBadQty    DB 0DH,0AH,'[ERR] Invalid quantity.',0DH,0AH,'$'
    msgNoStock   DB 0DH,0AH,'[ERR] Insufficient stock.',0DH,0AH,'$'
    msgLowCash   DB 0DH,0AH,'[ERR] Cash less than total due.',0DH,0AH,'$'
    msgOverflow  DB 0DH,0AH,'[ERR] Arithmetic overflow.',0DH,0AH,'$'
    msgTxnOK     DB 0DH,0AH,'[OK] Transaction recorded. Remaining Stock: $'
    msgNewStock  DB 0DH,0AH,'[OK] Restock successful. New Stock: $'
    msgAndPrice  DB 0DH,0AH,'[OK] Unit Price updated to: $'

    ; receipt labels
    rcptHdr      DB 0DH,0AH
                 DB '----------------------------------------',0DH,0AH
                 DB '              SALES RECEIPT',0DH,0AH
                 DB '----------------------------------------',0DH,0AH,'$'
    lblItem      DB         'Item         : $'
    lblQty       DB 0DH,0AH,'Quantity     : $'
    lblSub       DB 0DH,0AH,'Subtotal     : $'
    lblDisc      DB 0DH,0AH,'Bulk Discount: $'
    lblDue       DB 0DH,0AH,'TOTAL DUE    : $'
    lblChange    DB 0DH,0AH,'CHANGE DUE   : $'
    lblCashOut   DB 0DH,0AH,'Cash         : $'

    ; inventory / summary headers
    invHdr       DB 0DH,0AH
                 DB '============================================================',0DH,0AH
                 DB '            CURRENT INVENTORY & STOCK STATUS',0DH,0AH
                 DB '============================================================',0DH,0AH
                 DB 'CODE   ITEM NAME            PRICE     STOCK    STATUS',0DH,0AH
                 DB '------------------------------------------------------------',0DH,0AH,'$'
    lowFlag      DB ' [LOW STOCK]$'
    okFlag       DB ' OK$'
    sumHdr       DB 0DH,0AH
                 DB '============================================================',0DH,0AH
                 DB '                 DAILY SALES SUMMARY REPORT',0DH,0AH
                 DB '============================================================',0DH,0AH
                 DB 'CODE   ITEM NAME            UNITS SOLD     NET REVENUE',0DH,0AH
                 DB '------------------------------------------------------------',0DH,0AH,'$'
    lblTotItems  DB 0DH,0AH,'Total Items Sold Today    : $'
    lblGrand     DB 0DH,0AH,'GRAND TOTAL DAILY REVENUE : $'
    lblRestockUpd DB '1 = Add Stock, 2 = Update Price: $'

    ; scratch / buffers
    nameBuf      DB 21, 0, 21 DUP('$')   ; buffered input for name
    tmpWord      DW 0
    codeVal      DW 0
    curIdx       DW 0
    qtyVal       DW 0
    subtotal     DW 0
    discount     DW 0
    due          DW 0
    cashVal      DW 0
    changeVal    DW 0
    itemRevTmp   DW 0
    paddedName   DB 21 DUP(' ')          ; padded name buffer for tabular output
    paddedNameEnd DB '$'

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

    MOV AH, 01H
    INT 21H
    MOV BL, AL

    LEA DX, crlf
    CALL PRINT_STR
              
     ; askk again if not 1-6 input    
    CMP BL, '1'
    JB DO_MENU
    CMP BL, '6'
    JA DO_MENU
              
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
;  PRINT_STR : print '$'-terminated string at DX
; ============================================================
PRINT_STR PROC
    MOV AH, 09H
    INT 21H
    RET
PRINT_STR ENDP

; ============================================================
;  PRINT_CHAR : print character in DL
; ============================================================
PRINT_CHAR PROC
    MOV AH, 02H
    INT 21H
    RET
PRINT_CHAR ENDP

; ============================================================
;  PRINT_NUM : print unsigned AX in decimal
;  preserves AX, BX, CX, DX
; ============================================================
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

; ============================================================
;  READ_NUM : read unsigned decimal from keyboard into AX
;  Enter terminates. Max 5 digits. Ignores non-digits.
; ============================================================
READ_NUM PROC
    PUSH BX
    PUSH CX
    PUSH DX
    MOV WORD PTR tmpWord, 0
    XOR CX, CX
RN_LOOP:
    MOV AH, 01H
    INT 21H
    CMP AL, 0DH
    JE  RN_DONE
    CMP AL, '0'
    JB  RN_LOOP
    CMP AL, '9'
    JA  RN_LOOP

    SUB AL, '0'
    XOR AH, AH              ; clear AH so AX = 0..9
    MOV BX, AX              ; save digit in BX

    MOV AX, tmpWord         ; AX = running total
    MOV DX, 10
    MUL DX                  ; AX = total * 10  (DX:AX, DX=0 since small)
    ADD AX, BX              ; AX = total*10 + digit
    MOV tmpWord, AX

    INC CX
    CMP CX, 5
    JB  RN_LOOP
RN_DONE:
    MOV AX, tmpWord
    MOV WORD PTR tmpWord, 0
    POP DX
    POP CX
    POP BX
    RET
READ_NUM ENDP

; ============================================================
;  PRINT_NAME_SI : print '$'-terminated string at SI
; ============================================================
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

; ============================================================
;  FIND_BY_CODE : input AX = code, returns SI = byte offset (index*2)
;                 CF=1 if not found, CF=0 if found
;  preserves AX? no — AX clobbered
; ============================================================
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

; ============================================================
;  NAME_ADDR : input CX = item index (0..9), returns SI = address
;              of name string (ITEM_NAMES + CX*20)
; ============================================================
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

; ============================================================
;  PAD_NAME : copy name (CX = index) into paddedName (20 chars,
;             space-padded). Sets paddedName to '$'-terminated.
; ============================================================
PAD_NAME PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI
    PUSH DI
    MOV BX, CX
    CALL NAME_ADDR             ; SI = name address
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
    POP BX
    POP AX
    RET
PAD_NAME ENDP

; ============================================================
;  PRINT_PADDED_NAME : print paddedName via PRINT_STR
; ============================================================
PRINT_PADDED_NAME PROC
    LEA DX, paddedName
    CALL PRINT_STR
    RET
PRINT_PADDED_NAME ENDP

; ============================================================
;  ADD_PRODUCT
; ============================================================
ADD_PRODUCT PROC
    ; find empty slot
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

    ; --- code ---
    LEA DX, pCode
    CALL PRINT_STR
    CALL READ_NUM
    MOV codeVal, AX
    CMP AX, 100
    JB  AP_BADCODE
    CMP AX, 9999
    JA  AP_BADCODE
    ; duplicate check
    CALL FIND_BY_CODE
    JNC AP_DUP ; FIND_BY_CODE raises the carry flag to 0 if its a duplicate
    JMP AP_CODE_OK
AP_BADCODE:
    LEA DX, msgBadCode
    CALL PRINT_STR
    RET
AP_DUP:
    LEA DX, msgDup
    CALL PRINT_STR
    RET
AP_CODE_OK:
    MOV BX, curIdx
    SHL BX, 1
    MOV AX, codeVal
    MOV WORD PTR ITEM_CODES[BX], AX

    ; --- name ---
    LEA DX, pName
    CALL PRINT_STR
    LEA DX, nameBuf
    MOV AH, 0AH
    INT 21H
    ; copy actual length chars to ITEM_NAMES + index*20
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

    ; --- price ---
    LEA DX, pPrice
    CALL PRINT_STR
    CALL READ_NUM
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
AP_BADPRICE:
    LEA DX, msgBadPrice
    CALL PRINT_STR
    RET

AP_STOCK:
    LEA DX, pStock
    CALL PRINT_STR
    CALL READ_NUM
    MOV tmpWord, AX
    CMP AX, 1
    JB  AP_BADSTOCK
    CMP AX, 100
    JA  AP_BADSTOCK
    MOV BX, curIdx
    MOV AX, tmpWord
    MOV BYTE PTR ITEM_STOCK[BX], AL
    JMP AP_SUCCESS
AP_BADSTOCK:
    LEA DX, msgBadStock
    CALL PRINT_STR
    RET

AP_SUCCESS:
    LEA DX, msgOK
    CALL PRINT_STR
    RET
ADD_PRODUCT ENDP

; ============================================================
;  RESTOCK
; ============================================================
RESTOCK PROC
    LEA DX, pCode
    CALL PRINT_STR
    CALL READ_NUM
    MOV codeVal, AX
    CALL FIND_BY_CODE
    JNC RS_FOUND
    LEA DX, msgNotFound
    CALL PRINT_STR
    RET
RS_FOUND:
    MOV AX, SI
    SHR AX, 1
    MOV curIdx, AX

    ; show item line
    LEA DX, pItem
    CALL PRINT_STR
    MOV CX, curIdx
    CALL NAME_ADDR
    CALL PRINT_NAME_SI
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

    ; ask action
    LEA DX, crlf
    CALL PRINT_STR
    LEA DX, lblRestockUpd
    CALL PRINT_STR
    MOV AH, 01H
    INT 21H
    MOV BL, AL
    LEA DX, crlf
    CALL PRINT_STR

    CMP BL, '1'
    JE  RS_ADD
    CMP BL, '2'
    JE  RS_PRICE
    RET

RS_ADD:
    LEA DX, pAddStock
    CALL PRINT_STR
    CALL READ_NUM
    MOV tmpWord, AX
    MOV BX, curIdx
    MOV AL, ITEM_STOCK[BX]
    XOR AH, AH
    ADD AX, tmpWord
    CMP AX, 255
    JBE RS_OK
    MOV AX, 255
RS_OK:
    MOV tmpWord, AX
    MOV BX, curIdx
    MOV AL, BYTE PTR tmpWord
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

RS_PRICE:
    LEA DX, pPrice
    CALL PRINT_STR
    CALL READ_NUM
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
    CALL PRINT_NUM
    RET
RS_BADP:
    LEA DX, msgBadPrice
    CALL PRINT_STR
    RET
RESTOCK ENDP

; ============================================================
;  POS_SALE
; ============================================================
POS_SALE PROC
    LEA DX, pCode
    CALL PRINT_STR
    CALL READ_NUM
    MOV codeVal, AX
    CALL FIND_BY_CODE
    JNC PS_FOUND
    LEA DX, msgNotFound
    CALL PRINT_STR
    RET
PS_FOUND:
    MOV AX, SI
    SHR AX, 1
    MOV curIdx, AX

    ; show item info
    LEA DX, pItem
    CALL PRINT_STR
    MOV CX, curIdx
    CALL NAME_ADDR
    CALL PRINT_NAME_SI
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

    ; quantity
    LEA DX, pQty
    CALL PRINT_STR
    CALL READ_NUM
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

    ; subtotal = qty * price
    MOV BX, curIdx
    SHL BX, 1
    MOV AX, qtyVal
    MUL WORD PTR ITEM_PRICE[BX]
    CMP DX, 0
    JE PS_NO_OVF
    JMP PS_OVF
PS_NO_OVF:
    MOV subtotal, AX

    ; discount
    MOV discount, 0
    CMP AX, 1000
    JB  PS_NODISC
    MOV discount, 100
PS_NODISC:
    MOV AX, subtotal
    SUB AX, discount
    MOV due, AX

    ; update stock / sold / revenue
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

    ; receipt
    LEA DX, rcptHdr
    CALL PRINT_STR
    LEA DX, lblItem
    CALL PRINT_STR
    MOV CX, curIdx
    CALL NAME_ADDR
    CALL PRINT_NAME_SI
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

    ; cash
    LEA DX, pCash
    CALL PRINT_STR
    CALL READ_NUM
    MOV cashVal, AX
    CMP AX, due
    JB  PS_LOWCASH
    SUB AX, due
    MOV changeVal, AX
    LEA DX, crlf
    CALL PRINT_STR
    LEA DX, lblChange
    CALL PRINT_STR
    MOV AX, changeVal
    CALL PRINT_NUM
    LEA DX, crlf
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
    RET
PS_NOSTOCK:
    LEA DX, msgNoStock
    CALL PRINT_STR
    RET
PS_OVF:
    LEA DX, msgOverflow
    CALL PRINT_STR
    RET
PS_LOWCASH:
    LEA DX, msgLowCash
    CALL PRINT_STR
    RET
POS_SALE ENDP

; ============================================================
;  VIEW_INVENTORY
; ============================================================
VIEW_INVENTORY PROC
    LEA DX, invHdr
    CALL PRINT_STR
    XOR CX, CX
VI_LOOP:
    MOV BX, CX
    SHL BX, 1
    MOV AX, ITEM_CODES[BX]
    TEST AX, AX
    JZ  VI_NEXT

    ; code
    CALL PRINT_NUM
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, ' '
    CALL PRINT_CHAR

    ; name (padded 20)
    PUSH CX
    CALL PAD_NAME
    CALL PRINT_PADDED_NAME
    POP CX

    ; price
    MOV BX, CX
    SHL BX, 1
    MOV AX, ITEM_PRICE[BX]
    CALL PRINT_NUM
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, ' '
    CALL PRINT_CHAR

    ; stock
    MOV BX, CX
    MOV AL, ITEM_STOCK[BX]
    XOR AH, AH
    CALL PRINT_NUM

    ; status
    MOV BX, CX
    MOV AL, ITEM_STOCK[BX]
    CMP AL, 5
    JA  VI_OK
    LEA DX, lowFlag
    CALL PRINT_STR
    JMP VI_NEXT
VI_OK:
    LEA DX, okFlag
    CALL PRINT_STR
VI_NEXT:
    LEA DX, crlf
    CALL PRINT_STR
    INC CX
    CMP CX, 10
    JB  VI_LOOP
    RET
VIEW_INVENTORY ENDP

; ============================================================
;  SALES_SUMMARY
; ============================================================
SALES_SUMMARY PROC
    LEA DX, sumHdr
    CALL PRINT_STR
    XOR CX, CX
SS_LOOP:
    MOV BX, CX
    SHL BX, 1
    MOV AX, ITEM_CODES[BX]
    TEST AX, AX
    JZ  SS_NEXT

    CALL PRINT_NUM
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, ' '
    CALL PRINT_CHAR

    PUSH CX
    CALL PAD_NAME
    CALL PRINT_PADDED_NAME
    POP CX

    MOV BX, CX
    SHL BX, 1
    MOV AX, ITEM_SOLD[BX]
    CALL PRINT_NUM
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV DL, ' '
    CALL PRINT_CHAR

    MOV BX, CX
    SHL BX, 1
    MOV AX, ITEM_REVENUE[BX]
    CALL PRINT_NUM

SS_NEXT:
    LEA DX, crlf
    CALL PRINT_STR
    INC CX
    CMP CX, 10
    JB  SS_LOOP

    ; totals
    LEA DX, sep2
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
    RET
SALES_SUMMARY ENDP

END MAIN

