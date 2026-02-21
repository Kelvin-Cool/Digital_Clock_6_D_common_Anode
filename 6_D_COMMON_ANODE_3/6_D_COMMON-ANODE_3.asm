ORG 0000H          ; Start at reset vector
JMP MAIN           ; Jump to main program

; Data: arr array in code memory (7-segment patterns for 0-9, active-high for common-anode)
arr: DB 40H, 79H, 24H, 30H, 99H, 92H, 82H, 78H, 80H, 90H 

; Delay subroutine: Implements delay(count) with nested loops.
; count is fixed at 100 (msec). Outer loop: j from 0 to 100 (101 iterations).
; Inner loop: k from 0 to 5 (6 iterations).
; Saves R6 and R7 to avoid corrupting main program's variables.
delay:
    PUSH 06H        ; Save R6 (v6)
    PUSH 07H        ; Save R7
    MOV R6, #0      ; R6 = j (outer loop counter)
loopj:
    MOV R7, #0      ; R7 = k (inner loop counter)
loopk:
    INC R7          ; k++
    CJNE R7, #6, loopk  ; Loop until k == 6
    INC R6          ; j++
    CJNE R6, #101, loopj  ; Loop until j == 101
    POP 07H         ; Restore R7
    POP 06H         ; Restore R6 (v6)
    RET             ; Return from delay

; Main program
MAIN:
    ; Initialize variables: v0=v1=v2=v3=v4=v5=v6=0
    MOV R0, #0      ; v0 = 0
    MOV R1, #0      ; v1 = 0
    MOV R2, #0      ; v2 = 0
    MOV R3, #0      ; v3 = 0
    MOV R4, #0      ; v4 = 0
    MOV R5, #0      ; v5 = 0
    MOV R6, #0      ; v6 = 0
    MOV DPTR, #arr  ; DPTR points to arr (moved here for efficiency)

LOOP_START:         ; Start of infinite while(1) loop

    ; v0 = v0 + 1
    INC R0
    ; if (v0 == 2) { v0 = 0; v1 = v1 + 1; }
    CJNE R0, #2, SKIP1
    MOV R0, #0
    INC R1
SKIP1:

    ; Display v1: P2=0xFF; d0=1; d1=d2=d3=d4=d5=0; P2=arr[v1]; delay(msec)
    MOV P2, #0FFH
    SETB P1.0       ; d0 = 1 (P1^0)
    CLR P1.1        ; d1 = 0 (P1^1)
    CLR P1.2        ; d2 = 0 (P1^2)
    CLR P1.3        ; d3 = 0 (P1^3)
    CLR P1.4        ; d4 = 0 (P1^4)
    CLR P1.5        ; d5 = 0 (P1^5)
    MOV A, R1       ; A = v1
    MOVC A, @A+DPTR ; A = arr[v1]
    MOV P2, A       ; P2 = arr[v1]
    ACALL delay     ; Call delay

    ; if (v1 == 10) { v1 = 0; v2 = v2 + 1; }
    CJNE R1, #10, SKIP2
    MOV R1, #0
    INC R2
SKIP2:

    ; Display v2: P2=0xFF; d1=1; d0=d2=d3=d4=d5=0; P2=arr[v2]; delay(msec)
    MOV P2, #0FFH
    SETB P1.1       ; d1 = 1
    CLR P1.0        ; d0 = 0
    CLR P1.2        ; d2 = 0
    CLR P1.3        ; d3 = 0
    CLR P1.4        ; d4 = 0
    CLR P1.5        ; d5 = 0
    MOV A, R2       ; A = v2
    MOVC A, @A+DPTR ; A = arr[v2]
    MOV P2, A
    ACALL delay

    ; if (v2 == 10) { v2 = 0; v3 = v3 + 1; }
    CJNE R2, #10, SKIP3
    MOV R2, #0
    INC R3
SKIP3:

    ; Display v3: P2=0xFF; d2=1; d0=d1=d3=d4=d5=0; P2=arr[v3]; delay(msec)
    MOV P2, #0FFH
    SETB P1.2       ; d2 = 1
    CLR P1.0        ; d0 = 0
    CLR P1.1        ; d1 = 0
    CLR P1.3        ; d3 = 0
    CLR P1.4        ; d4 = 0
    CLR P1.5        ; d5 = 0
    MOV A, R3       ; A = v3
    MOVC A, @A+DPTR ; A = arr[v3]
    MOV P2, A
    ACALL delay

    ; if (v3 == 10) { v3 = 0; v4 = v4 + 1; }
    CJNE R3, #10, SKIP4
    MOV R3, #0
    INC R4
SKIP4:

    ; Display v4: P2=0xFF; d3=1; d0=d1=d2=d4=d5=0; P2=arr[v4]; delay(msec)
    MOV P2, #0FFH
    SETB P1.3       ; d3 = 1
    CLR P1.0        ; d0 = 0
    CLR P1.1        ; d1 = 0
    CLR P1.2        ; d2 = 0
    CLR P1.4        ; d4 = 0
    CLR P1.5        ; d5 = 0
    MOV A, R4       ; A = v4
    MOVC A, @A+DPTR ; A = arr[v4]
    MOV P2, A
    ACALL delay

    ; if (v4 == 10) { v4 = 0; v5 = v5 + 1; }
    CJNE R4, #10, SKIP5
    MOV R4, #0
    INC R5
SKIP5:

    ; Display v5: P2=0xFF; d4=1; d0=d1=d2=d3=d5=0; P2=arr[v5]; delay(msec)
    MOV P2, #0FFH
    SETB P1.4       ; d4 = 1
    CLR P1.0        ; d0 = 0
    CLR P1.1        ; d1 = 0
    CLR P1.2        ; d2 = 0
    CLR P1.3        ; d3 = 0
    CLR P1.5        ; d5 = 0
    MOV A, R5       ; A = v5
    MOVC A, @A+DPTR ; A = arr[v5]
    MOV P2, A
    ACALL delay

    ; if (v5 == 10) { v5 = 0; v6 = v6 + 1; }
    CJNE R5, #10, SKIP6
    MOV R5, #0
    INC R6
SKIP6:

    ; Display v6: P2=0xFF; d5=1; d0=d1=d2=d3=d4=0; P2=arr[v6]; delay(msec)
    MOV P2, #0FFH
    SETB P1.5       ; d5 = 1
    CLR P1.0        ; d0 = 0
    CLR P1.1        ; d1 = 0
    CLR P1.2        ; d2 = 0
    CLR P1.3        ; d3 = 0
    CLR P1.4        ; d4 = 0
    MOV A, R6       ; A = v6 (now properly displays v6 value)
    MOVC A, @A+DPTR ; A = arr[v6]
    MOV P2, A
    ACALL delay

    ; if (v6 == 10) { v1=0; v2=0; v3=0; v4=0; v5=0; v6=0; }
    CJNE R6, #10, SKIP7
    MOV R1, #0
    MOV R2, #0
    MOV R3, #0
    MOV R4, #0
    MOV R5, #0
    MOV R6, #0
SKIP7:
    ; Extra delay and P2=0xFF (from the C code's end)
    ACALL delay
    MOV P2, #0FFH
    JMP LOOP_START  ; Loop back to start (infinite loop)

END                 ; End of program