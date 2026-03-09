
; PIC18F4550 Configuration Bit Settings
; Assembly source line config statements
; CONFIG1L
  
  PROCESSOR 18F4550
    
  CONFIG  PLLDIV = 1            ; PLL Prescaler Selection bits (No prescale (4 MHz oscillator input drives PLL directly))
  CONFIG  CPUDIV = OSC1_PLL2    ; System Clock Postscaler Selection bits ([Primary Oscillator Src: /1][96 MHz PLL Src: /2])
  CONFIG  USBDIV = 1            ; USB Clock Selection bit (used in Full-Speed USB mode only; UCFG:FSEN = 1) (USB clock source comes directly from the primary oscillator block with no postscale)

; CONFIG1H
  CONFIG  FOSC = INTOSC_HS      ; Oscillator Selection bits (Internal oscillator, HS oscillator used by USB (INTHS))
  CONFIG  FCMEN = OFF           ; Fail-Safe Clock Monitor Enable bit (Fail-Safe Clock Monitor disabled)
  CONFIG  IESO = OFF            ; Internal/External Oscillator Switchover bit (Oscillator Switchover mode disabled)

; CONFIG2L
  CONFIG  PWRT = OFF            ; Power-up Timer Enable bit (PWRT disabled)
  CONFIG  BOR = ON              ; Brown-out Reset Enable bits (Brown-out Reset enabled in hardware only (SBOREN is disabled))
  CONFIG  BORV = 3              ; Brown-out Reset Voltage bits (Minimum setting 2.05V)
  CONFIG  VREGEN = OFF          ; USB Voltage Regulator Enable bit (USB voltage regulator disabled)

; CONFIG2H
  CONFIG  WDT = OFF             ; Watchdog Timer Enable bit (WDT disabled (control is placed on the SWDTEN bit))
  CONFIG  WDTPS = 32768         ; Watchdog Timer Postscale Select bits (1:32768)

; CONFIG3H
  CONFIG  CCP2MX = ON           ; CCP2 MUX bit (CCP2 input/output is multiplexed with RC1)
  CONFIG  PBADEN = ON           ; PORTB A/D Enable bit (PORTB<4:0> pins are configured as analog input channels on Reset)
  CONFIG  LPT1OSC = OFF         ; Low-Power Timer 1 Oscillator Enable bit (Timer1 configured for higher power operation)
  CONFIG  MCLRE = ON            ; MCLR Pin Enable bit (MCLR pin enabled; RE3 input pin disabled)

; CONFIG4L
  CONFIG  STVREN = ON           ; Stack Full/Underflow Reset Enable bit (Stack full/underflow will cause Reset)
  CONFIG  LVP = ON              ; Single-Supply ICSP Enable bit (Single-Supply ICSP enabled)
  CONFIG  ICPRT = OFF           ; Dedicated In-Circuit Debug/Programming Port (ICPORT) Enable bit (ICPORT disabled)
  CONFIG  XINST = OFF           ; Extended Instruction Set Enable bit (Instruction set extension and Indexed Addressing mode disabled (Legacy mode))

; CONFIG5L
  CONFIG  CP0 = OFF             ; Code Protection bit (Block 0 (000800-001FFFh) is not code-protected)
  CONFIG  CP1 = OFF             ; Code Protection bit (Block 1 (002000-003FFFh) is not code-protected)
  CONFIG  CP2 = OFF             ; Code Protection bit (Block 2 (004000-005FFFh) is not code-protected)
  CONFIG  CP3 = OFF             ; Code Protection bit (Block 3 (006000-007FFFh) is not code-protected)

; CONFIG5H
  CONFIG  CPB = OFF             ; Boot Block Code Protection bit (Boot block (000000-0007FFh) is not code-protected)
  CONFIG  CPD = OFF             ; Data EEPROM Code Protection bit (Data EEPROM is not code-protected)

; CONFIG6L
  CONFIG  WRT0 = OFF            ; Write Protection bit (Block 0 (000800-001FFFh) is not write-protected)
  CONFIG  WRT1 = OFF            ; Write Protection bit (Block 1 (002000-003FFFh) is not write-protected)
  CONFIG  WRT2 = OFF            ; Write Protection bit (Block 2 (004000-005FFFh) is not write-protected)
  CONFIG  WRT3 = OFF            ; Write Protection bit (Block 3 (006000-007FFFh) is not write-protected)

; CONFIG6H
  CONFIG  WRTC = OFF            ; Configuration Register Write Protection bit (Configuration registers (300000-3000FFh) are not write-protected)
  CONFIG  WRTB = OFF            ; Boot Block Write Protection bit (Boot block (000000-0007FFh) is not write-protected)
  CONFIG  WRTD = OFF            ; Data EEPROM Write Protection bit (Data EEPROM is not write-protected)

; CONFIG7L
  CONFIG  EBTR0 = OFF           ; Table Read Protection bit (Block 0 (000800-001FFFh) is not protected from table reads executed in other blocks)
  CONFIG  EBTR1 = OFF           ; Table Read Protection bit (Block 1 (002000-003FFFh) is not protected from table reads executed in other blocks)
  CONFIG  EBTR2 = OFF           ; Table Read Protection bit (Block 2 (004000-005FFFh) is not protected from table reads executed in other blocks)
  CONFIG  EBTR3 = OFF           ; Table Read Protection bit (Block 3 (006000-007FFFh) is not protected from table reads executed in other blocks)

; CONFIG7H
  CONFIG  EBTRB = OFF           ; Boot Block Table Read Protection bit (Boot block (000000-0007FFh) is not protected from table reads executed in other blocks)

// config statements should precede project file includes.
#include <xc.inc>

LED_BIT     equ     1       ; Usaremos el bit 1 (Pin RB1) para el LED
INT0_BIT    equ     0       ; INT0 siempre está en el bit 0 (Pin RB0)

; Reset vector -----------------------------------------------------------
PSECT resetVec, class=CODE, reloc=2, abs
ORG 00000h
goto    MAIN

; Interrupt vector -------------------------------------------------------
PSECT isrVec, class=CODE, reloc=2, abs
ORG 00008h
goto    TOGGLE_LED
    
PSECT code
MAIN:
movlw   00001111B      
movwf   ADCON1         

; --- Configuración de I/O ---
bcf     TRISB, LED_BIT ; RB1 como SALIDA (0)
bsf     TRISB, INT0_BIT; RB0 como ENTRADA (1)
bsf     LATB, LED_BIT  ; LED inicia apagado
    
movlw   00000100B
movwf   T0CON

; --- Habilitación de Interrupciones ---
; En pic-as es más seguro usar el número de bit para evitar errores de sintaxis
bsf     INTCON, 4      ; Bit 4 es INT0IE (Habilita interrupción INT0)
bsf     INTCON, 5      ; TMR0IE: Habilita interrupción del Timer0
bsf     INTCON, 7      ; Bit 7 es GIE (Habilitador global)

; Main endless loop ------------------------------------------------------  
M_LOOP:
bra     M_LOOP         

TOGGLE_LED:
; 1. ¿Quién causó la interrupción? ¿Fue el Botón (INT0)?
btfss   INTCON, 1      ; Revisa la bandera INT0IF (bit 1)
bra     CHECK_TIMER    ; Si la bandera es 0, salta a revisar el Timer
; --- Si fue el Botón ---
bcf     INTCON, 1      ; Limpia la bandera del botón
    
; Cargar el Preload calculado (0xC2F7)
; REGLA DE INGENIERÍA: Siempre escribir TMR0H antes que TMR0L en 16 bits
movlw   0C2h
movwf   TMR0H
movlw   0F7h
movwf   TMR0L

bsf     T0CON, 7       ; Enciende el Timer0 (TMR0ON = 1)
bra     ISR_EXIT       ; Termina por ahora y espera los 2 segundos

CHECK_TIMER:
; 2. ¿Fue el Timer0 el que se desbordó?
btfss   INTCON, 2      ; Revisa la bandera TMR0IF (bit 2)
bra     ISR_EXIT       ; Si no fue el timer (falsa alarma), salimos

; --- Si fue el Timer0 (¡Pasaron los 2 segundos!) ---
bcf     INTCON, 2      ; Limpia la bandera del Timer0
bcf     T0CON, 7       ; Apaga el Timer0 para que no siga contando
bcf     LATB, LED_BIT  ; ¡INVIERTE EL LED!
nop
nop
nop
nop
nop
nop
nop
nop
nop  
nop
bsf     LATB, LED_BIT

ISR_EXIT:
retfie  1              ; Retorna al bucle principal