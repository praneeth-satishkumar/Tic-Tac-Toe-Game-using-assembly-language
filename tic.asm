;==================================================
; Program: tic.asm
; Author: Praneeth Satishkumar
; Description: 
;   This LC-3 Assembly program implements a two-player 
;   Tic-Tac-Toe game using the graphics console. It draws
;   a grid and allows players to alternate placing X and O
;   blocks on the screen. A turn ends when a player chooses
;   a valid spot. The game ends if the board is full or
;   the player chooses to quit.
;
; Controls:
;   - Input a number 0–8 to place a move.
;   - Input 'q' to quit.
;   - X goes first, then O. Spots cannot be overwritten.
;==================================================

.ORIG x3000              ; Set start of program at memory location x3000

START   JSR DRAWH        ; Jump to subroutine to draw horizontal grid lines
        JSR DRAWV        ; Jump to subroutine to draw vertical grid lines

        AND R6, R6, #0   ; Clear R6 to 0 (counter)
        LEA R7, NUM      ; Load address of NUM array into R7
INITCLR STR R6, R7, #0   ; Store 0 at current NUM[i]
        ADD R7, R7, #1   ; Move to next NUM address
        ADD R6, R6, #1   ; Increment counter i
        ADD R5, R6, #-9  ; Check if i < 9
        BRn INITCLR      ; If so, repeat loop to clear all entries

XTURN   LEA R0, XSTR     ; Load prompt string for X's move
        PUTS             ; Display X's prompt

GETX    JSR GETMOV       ; Call subroutine to get player input into R0
        ADD R2, R0, #-9  ; Check if input was 9 (i.e., 'q' pressed)
        BRz QUIT         ; If so, branch to quit
        BRp GETX         ; If input > 8, invalid, retry
        ADD R3, R0, #0   ; Copy valid move index to R3
        LEA R4, OCC      ; Load base address of OCC array
        ADD R4, R4, R3   ; Point to OCC[move]
        LDR R5, R4, #0   ; Load OCC[move]
        BRp XTURN        ; If occupied, ask again
        ADD R5, R5, #1   ; Mark spot as used
        STR R5, R4, #0   ; Store back into OCC
        ADD R3, R0, #0   ; Move index to R3
        LEA R4, NUM      ; Load base address of NUM array
        ADD R4, R4, R3   ; Point to NUM[move]
        LDR R5, R4, #0   ; Load NUM[move]
        BRn GETX         ; If already marked, retry

XOK     AND R5, R5, #0   ; Clear R5
        ADD R5, R5, #1   ; Set to 1
        STR R5, R4, #0   ; Store 1 in NUM[move]
        LEA R6, XADDRS   ; Load base of XADDRS
        ADD R6, R6, R3   ; Add offset based on move
        LDR R0, R6, #0   ; Load screen position address
        LD R1, XDATA     ; Load base address of X data pixels
        LD R2, XCOLOR    ; Load X color
        JSR DRAWB        ; Call draw subroutine to render X

        AND R0, R0, #0   ; Clear R0 (used as flag for full board)
        LD R2, NINE      ; Load 9 into R2 for loop counter
        LEA R3, OCC      ; Load base address of OCC array
        ADD R0, R0, #1   ; Assume all positions are filled

LOOP    LDR R4, R3, #0   ; Load OCC[i]
        ADD R5, R4, #-1  ; Check if OCC[i] == 1
        BRn NOT_ALL_ONES ; If not, set flag to false
        ADD R3, R3, #1   ; Move to next OCC[i]
        ADD R2, R2, #-1  ; Decrement counter
        BRp LOOP         ; Loop until all 9 checked

DONE    BR QUIT          ; All full, exit game

NOT_ALL_ONES             ; Label for early exit if any OCC != 1
        AND R0, R0, #0   ; Reset flag to false

OTURN   LEA R0, OSTR     ; Load prompt string for O's move
        PUTS             ; Display O's prompt

GETO    JSR GETMOV       ; Call subroutine to get player input into R0
        ADD R2, R0, #-9  ; Check for quit
        BRz QUIT
        BRp GETO         ; Retry if input > 8
        ADD R3, R0, #0   ; Copy move
        LEA R4, OCC      ; Load base OCC
        ADD R4, R4, R3   ; Point to OCC[move]
        LDR R5, R4, #0   ; Load OCC[move]
        BRp OTURN        ; Retry if occupied
        ADD R5, R5, #1   ; Mark as occupied
        STR R5, R4, #0   ; Store in OCC
        ADD R3, R0, #0   ; Copy move index
        LEA R4, NUM      ; Load NUM base
        ADD R4, R4, R3   ; Point to NUM[move]
        LDR R5, R4, #0   ; Load NUM[move]
        BRn GETO         ; Retry if already filled

OOK     AND R5, R5, #0   ; Clear R5
        ADD R5, R5, #1   ; Set to 1
        STR R5, R4, #0   ; Mark NUM[move]
        LEA R6, OADDRS   ; Load OADDRS base
        ADD R6, R6, R3   ; Offset to OADDRS[move]
        LDR R0, R6, #0   ; Screen location
        LD R1, ODATA     ; Load O data pointer
        LD R2, OCOLOR    ; Load O color
        JSR DRAWB        ; Draw O
        BR XTURN         ; Back to X's turn

QUIT    LEA R0, T         ; Load end message
        PUTS              ; Display it
        HALT              ; Stop program

;=== Subroutine: GETMOV ===
; Gets single char input, validates and converts to number 0-8 or 9 (quit)
GETMOV  ST R7, RETAD       ; Save R7
        AND R0, R0, #0     ; Clear R0
        AND R1, R1, #0     ; Clear R1
        AND R2, R2, #0     ; Clear R2
        AND R3, R3, #0     ; Clear R3
GETCIN  GETC               ; Get char
        OUT                ; Echo char
        ADD R3, R3, #1     ; Count characters read
        LD R4, RETCHAR     ; Load newline
        NOT R4, R4         ; Invert for comparison
        ADD R4, R4, #1
        ADD R4, R4, R0     ; Compare to newline
        BRz CHKVAL         ; If enter pressed, check
        ADD R1, R0, #0     ; Save input in R1
        BR GETCIN          ; Continue reading
INVALID AND R0, R0, #0     ; Set R0 = -1
        ADD R0, R0, #-1
        LD R7, RETAD       ; Restore R7
        ADD R7, R7, #-3
        RET
CHKVAL  ADD R3, R3, #-2    ; Expecting 1 char + enter
        BRnp INVALID
        LD R4, ASCII_0     ; Load ASCII '0'
        ADD R4, R4, R1     ; Check if < '0'
        BRn CHECKQ
        LD R5, ASCII_8     ; Load ASCII '8'
        NOT R5, R5
        ADD R5, R5, #1
        ADD R5, R5, R1     ; Check if > '8'
        BRp CHECKQ
        LD R4, ASCII_0
        NOT R4, R4
        ADD R4, R4, #1
        ADD R0, R1, R4     ; Convert ASCII to int
        LD R7, RETAD
        RET
CHECKQ  LD R4, ASCII_Q
        NOT R4, R4
        ADD R4, R4, #1
        ADD R4, R4, R1     ; Check if input is 'q'
        BRnp INVALID
        AND R0, R0, #0
        ADD R0, R0, #9     ; Return 9 if quit
        LD R7, RETAD
        RET

;=== Subroutine: DRAWB ===
; Draws 20x20 pixel block using mask in R1, color R2 at screen location R0
DRAWB   ST R7, RETAD
        ST R0, RETAD1
        AND R3, R3, #0      ; Row = 0
        AND R4, R4, #0      ; Col = 0
        LD R4, TWENTY       ; Col count = 20
        LD R3, TWENTY       ; Row count = 20
        LD R5, ROW          ; Row stride = 128
        LD R6, BLACKCOLOR   ; Default color if bit = 0
        ADD R7, R0, #0      ; Copy screen addr to R7
DRLP    ADD R4, R4, #0
        BRp CHECK           ; If col > 0, check pixel
        LD R7, RETAD1       ; Load original row addr
        ADD R7, R7, R5      ; Move to next row
        ST R7, RETAD1       ; Save it
        LD R4, TWENTY       ; Reset col count
        ADD R3, R3, #-1     ; Dec row count
        BRz RETURN
CHECK   LDR R0, R1, #0      ; Load pixel bit
        BRz SKIP_PIXEL      ; Skip if 0
DRAW_COLORED ADD R0, R2, #0
        STR R0, R7, #0      ; Draw colored pixel
        ADD R4, R4, #-1
        ADD R7, R7, #1
        ADD R1, R1, #1
        BR DRLP
SKIP_PIXEL LD R0, BLACKCOLOR
        STR R0, R7, #0      ; Draw black
        ADD R4, R4, #-1
        ADD R7, R7, #1
        ADD R1, R1, #1
        BR DRLP
RETURN  LD R7, RETAD        ; Restore R7
        RET

;=== Subroutine: DRAWH ===
; Draws two horizontal lines
DRAWH   LD R0, LCLR
        LD R1, LCD1
        LD R3, LPXLCNT
DL1     STR R0, R1, #0
        ADD R1, R1, #1
        ADD R3, R3, #-1
        BRp DL1
        LD R0, LCLR
        LD R1, LCD2
        LD R3, LPXLCNT
DL2     STR R0, R1, #0
        ADD R1, R1, #1
        ADD R3, R3, #-1
        BRp DL2
        RET

;=== Subroutine: DRAWV ===
; Draws two vertical lines
DRAWV   LD R0, LCLR
        LD R1, LCD3
        LD R3, LPXLCNT
        LD R4, ROW
DL3     STR R0, R1, #0
        ADD R1, R1, R4
        ADD R3, R3, #-1
        BRp DL3
        LD R0, LCLR
        LD R1, LCD4
        LD R3, LPXLCNT
        LD R4, ROW
DL4     STR R0, R1, #0
        ADD R1, R1, R4
        ADD R3, R3, #-1
        BRp DL4
        RET

;---------------------------------------------
; Data
;---------------------------------------------
XSTR        .STRINGZ "X Move: "
OSTR        .STRINGZ "O Move: "
T           .STRINGZ "Thank you for playing\n"
LCLR        .FILL x7FFF
LCD1        .FILL xCF00
LCD2        .FILL xDE00
LCD3        .FILL xC01E
LCD4        .FILL xC03C
LPXLCNT     .FILL #90
ROW	        .FILL #128
ROWH        .FILL x128
WIDTH       .FILL #20
SCREEN_ROW  .FILL #108
ASCII_0     .FILL x30
ASCII_8     .FILL x38
ASCII_Q     .FILL x71
RETCHAR     .FILL #10
XCOLOR      .FILL x7FED
OCOLOR      .FILL x03E0
XDATA       .FILL xA000
ODATA       .FILL xA200
NUM         .BLKW 9
RETAD		.FILL x0000
RETAD1		.FILL x0000
OCC			.BLKW 9

; Block start addresses
XADDRS      .FILL xC285
            .FILL xC2A3
            .FILL xC2C1
            .FILL xD185
            .FILL xD1A3
            .FILL xD1C1
            .FILL xE085
            .FILL xE0A3
            .FILL xE0C1

OADDRS      .FILL xC285
            .FILL xC2A3
            .FILL xC2C1
            .FILL xD185
            .FILL xD1A3
            .FILL xD1C1
            .FILL xE085
            .FILL xE0A3
            .FILL xE0C1

; Additional constants for DRAWB
COLORVAL    .FILL x7FED
BLACKCOLOR  .FILL x0000
TWENTY	    .FILL #20
NINE	    .FILL #9

.END