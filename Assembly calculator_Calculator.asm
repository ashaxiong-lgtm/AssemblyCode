.MODEL SMALL
.STACK 100H

.DATA
     

    MENU DB 0DH, 0AH, 0DH, 0AH,'ASSEMBLY CALCULATOR', 0DH, 0AH, 0DH, 0AH,'HERE IS THE MENU GIVEN BELLOW',0DH, 0AH,0DH, 0AH,'1. Addition (+)', 0DH, 0AH, '2. Subtraction (-)', 0DH, 0AH, '3. Multiplication (*)', 0DH, 0AH, '4. Division (/)', 0DH, 0AH, '5. Exit', 0DH, 0AH,0DH, 0AH,'CHOOSE ANY OF THEM WHAT YOU NEEDED (1-5):', '$'

    CAR1 DB 0DH, 0AH,'ENTER THE FIRST NUMBER: $'
    CAR2 DB 0DH, 0AH,'ENTER THE 2ND NUMBER: $'
    RESULT_MSG  DB 0DH, 0AH,'RESULT: $'
    EQUALS      DB ' = $' 
    
    CONTINUE DB 0DH, 0AH,'CONTINUE? (Y/N): $'
    ERROR_MSG   DB 0DH, 0AH,'SYNTAX ERROR:!$'
    DIV_ZERO_MSG DB 0DH, 0AH,'ERROE: INVALID INPUT !$'
    NEWLINE     DB 0DH, 0AH,'$'
    
   
    ER1     DB 7, ?, 7 DUP('$')  
    ER2     DB 7, ?, 7 DUP('$')
    CONT_INPUT  DB 2, ?, 2 DUP('$')
    

    NUM1        DW 0
    NUM2        DW 0
    RESULT      DW 0
    REM         DW 0
    OP_SYMBOL   DB ' '
    TEMP        DW 0
    NEGE    DB 0
    NEG_INPUT1  DB 0
    NEG_INPUT2  DB 0

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

MAIN_LOOP:

    CALL DISPLAY_MENU
  
    CALL GET_CHOICE
    CMP AL, '5'
    JE EXIT_PROGRAM
    

    CALL PROCESS_OPERATION
    
 
    CALL ASKCONTINUE
    CMP AL, 'Y'
    JE MAIN_LOOP
    CMP AL, 'y'
    JE MAIN_LOOP

EXIT_PROGRAM:
    MOV AH, 4CH
    INT 21H
MAIN ENDP


DISPLAY_MENU PROC
    LEA DX, MENU
    MOV AH, 9
    INT 21H
    RET
DISPLAY_MENU ENDP


GET_CHOICE PROC
CHOICE_LOOP:
    MOV AH, 1
    INT 21H
    CMP AL, '1'
    JB INVALID_CHOICE
    CMP AL, '5'
    JA INVALID_CHOICE
    RET
    
INVALID_CHOICE:
    LEA DX, ERROR_MSG
    MOV AH, 9
    INT 21H
    JMP CHOICE_LOOP
GET_CHOICE ENDP


PROCESS_OPERATION PROC

    CMP AL, '1'
    JE SET_ADD
    CMP AL, '2'
    JE SET_SUB
    CMP AL, '3'
    JE SET_MUL
    CMP AL, '4'
    JE SET_DIV
    
SET_ADD:
    MOV OP_SYMBOL, '+'
    JMP GET_NUMBERS
SET_SUB:
    MOV OP_SYMBOL, '-'
    JMP GET_NUMBERS
SET_MUL:
    MOV OP_SYMBOL, '*'
    JMP GET_NUMBERS
SET_DIV:
    MOV OP_SYMBOL, '/'
    
GET_NUMBERS:
  
    MOV NEG_INPUT1, 0
    MOV NEG_INPUT2, 0
    
   
    LEA DX, CAR1
    MOV AH, 9
    INT 21H
    CALL GET_NUMBER
    MOV NUM1, AX
    
 
    LEA DX, CAR2
    MOV AH, 9
    INT 21H
    CALL GET_NUMBER
    MOV NUM2, AX

   
    MOV NEGE, 0
    
 
    CMP OP_SYMBOL, '+'
    JE ADD_OP
    CMP OP_SYMBOL, '-'
    JE SUB_OP
    CMP OP_SYMBOL, '*'
    JE MUL_OP
    CMP OP_SYMBOL, '/'
    JE DIV_OP
    
ADD_OP:
    MOV AX, NUM1
    ADD AX, NUM2
    MOV RESULT, AX
    JMP DISPLAYRESULT
    
SUB_OP:
    MOV AX, NUM1
    CMP AX, NUM2
    JGE SUB_POSITIVE
  
    MOV NEGE, 1
    MOV AX, NUM2
    SUB AX, NUM1
    MOV RESULT, AX
    JMP DISPLAYRESULT
    
SUB_POSITIVE:
    SUB AX, NUM2
    MOV RESULT, AX
    MOV NEGE, 0
    JMP DISPLAYRESULT
    
MUL_OP:
    MOV AX, NUM1
    MOV BX, NUM2
    IMUL BX
    MOV RESULT, AX
    JMP DISPLAYRESULT
    
DIV_OP:
    CMP NUM2, 0
    JE DIV_ZEROERROR
    MOV DX, 0                            
    MOV AX, NUM1
    IDIV NUM2
    MOV RESULT, AX
    MOV REM, DX
    JMP DISPLAYRESULT
    
DIV_ZEROERROR:
    LEA DX, DIV_ZERO_MSG
    MOV AH, 9
    INT 21H
    RET
    
DISPLAYRESULT:
    
    LEA DX, RESULT_MSG
    MOV AH, 9
    INT 21H
    

    CMP NEG_INPUT1, 1
    JNE NUM1POSITIVE
    MOV DL, '-'
    MOV AH, 2
    INT 21H
NUM1POSITIVE:
    MOV AX, NUM1
    CALL DISPLAY_NUMBER
    
  
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, OP_SYMBOL
    INT 21H
    MOV DL, ' '
    INT 21H
    
   
    CMP NEG_INPUT2, 1
    JNE NUM2POSITIVE
    MOV DL, '-'
    MOV AH, 2
    INT 21H
NUM2POSITIVE:
    MOV AX, NUM2
    CALL DISPLAY_NUMBER
    
    LEA DX, EQUALS
    MOV AH, 9
    INT 21H
    
   
    CMP NEGE, 1
    JNE DISPLAY_POSITIVE
    MOV DL, '-'
    MOV AH, 2
    INT 21H
    
DISPLAY_POSITIVE:
   
    MOV AX, RESULT
    CALL DISPLAY_NUMBER
    
    
    CMP OP_SYMBOL, '/'
    JNE NO_REMAINDER
    CMP REM, 0
    JE NO_REMAINDER
    
    
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, '('
    INT 21H
    MOV DL, 'R'
    INT 21H
    MOV DL, '='
    INT 21H
    MOV AX, REM
    CALL DISPLAY_NUMBER
    MOV DL, ')'
    MOV AH, 2
    INT 21H
    
NO_REMAINDER:
    RET
PROCESS_OPERATION ENDP


GET_NUMBER PROC
   
    MOV AH, 0AH
    LEA DX, ER1
    INT 21H
    
   
    LEA SI, ER1+2
    MOV CX, 0
    MOV CL, ER1+1
    CMP CX, 0
    JE INVALID_INPUT
    
   
    MOV AL, [SI]
    CMP AL, '-'
    JNE POSITIVE_NUMBER
    MOV NEG_INPUT1, 1
    INC SI
    DEC CX
    JMP CONVERT_LOOP
    
POSITIVE_NUMBER:
    MOV NEG_INPUT1, 0
    
CONVERT_LOOP:
    MOV AX, 0
    MOV BX, 10
    
CONVERT_DIGITS:
    MOV DL, [SI]
    CMP DL, '0'
    JB INVALID_INPUT
    CMP DL, '9'
    JA INVALID_INPUT
    SUB DL, '0'
    MOV DH, 0
    PUSH DX
    MOV DX, 0
    MUL BX
    POP DX
    ADD AX, DX
    INC SI
    LOOP CONVERT_DIGITS
    
   
    CMP NEG_INPUT1, 1
    JNE CONVERT_DONE
    NEG AX
    
CONVERT_DONE:
    RET
    
INVALID_INPUT:
    LEA DX, ERROR_MSG
    MOV AH, 9
    INT 21H
   
    MOV ER1+1, 0
    JMP GET_NUMBER
GET_NUMBER ENDP


DISPLAY_NUMBER PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    
    
    CMP AX, 0
    JGE POSITIVE_DISPLAY
    PUSH AX
    MOV DL, '-'
    MOV AH, 2
    INT 21H
    POP AX
    NEG AX

    
DIVIDE_LOOP:
    MOV DX, 0
    DIV BX
    PUSH DX
    INC CX
    CMP AX, 0
    JNE DIVIDE_LOOP
    
DISPLAY_LOOP:
    POP DX
    ADD DL, '0'
    MOV AH, 2
    INT 21H
    LOOP DISPLAY_LOOP
    
DISPLAY_DONE:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DISPLAY_NUMBER ENDP
    
POSITIVE_DISPLAY:
    MOV CX, 0
    MOV BX, 10
    MOV DX, 0
    
    
    CMP AX, 0
    JNE DIVIDE_LOOP
    MOV DL, '0'
    MOV AH, 2
    INT 21H
    JMP DISPLAY_DONE

ASKCONTINUE PROC
    LEA DX, CONTINUE
    MOV AH, 9
    INT 21H
    
    MOV AH, 1
    INT 21H
    
    RET
ASKCONTINUE ENDP
END MAIN

