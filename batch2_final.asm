; boilerplate 

.MODEL SMALL
.STACK 100H

.DATA
    crlf DB 0DH, 0AH, '$'   ; Carriage Return + Line Feed  
    prompt1  DB '====================================', 0DH, 0AH
             DB '   8086 SALES & INVENTORY SYSTEM    ', 0DH, 0AH
             DB '====================================', 0DH, 0AH, '$'    
    menu     DB ' [1] Add New Product Item', 0DH, 0AH   
             DB ' [2] Restock / Update Inventory', 0DH, 0AH
             DB ' [3] Process POS Sale Transaction', 0DH, 0AH
             DB ' [4] View Inventory and Low-stock Alerts', 0DH, 0AH
             DB ' [5] View Daily Sales Summary', 0DH, 0AH
             DB ' [6] Exit Program', 0DH, 0AH
             DB '------------------------------------', 0DH, 0AH
             DB 'Enter Choice: $'           
    

.CODE
MAIN PROC
    MOV AX, @DATA           ; Initialize Data Segment
    MOV DS, AX

MENU_START:
    ; print prompt1
    LEA DX, prompt1
    MOV AH, 09H
    INT 21H   
    ; print menu
    LEA DX, menu
    MOV AH, 09H
    INT 21H   
    ; read choice 
    MOV AH, 01H          
    INT 21H
    MOV BL, AL           ; save choice in BL

    MOV AH, 4CH             ; Exit cleanly to DOS
    INT 21H
MAIN ENDP


END MAIN
