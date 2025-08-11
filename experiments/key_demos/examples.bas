REM Example BASIC programs for testing

REM Hello World
10 REM Simple Hello World program
20 PRINT "Hello, World!"
30 PRINT "Welcome to BASIC!"
40 END

REM Variables and Math
100 REM Demonstrate variables and arithmetic
110 LET A = 10
120 LET B = 20
130 LET C = A + B
140 PRINT "A = "; A
150 PRINT "B = "; B
160 PRINT "A + B = "; C
170 END

REM Simple Loop with GOTO
200 REM Count from 1 to 10
210 LET I = 1
220 PRINT I
230 LET I = I + 1
240 IF I <= 10 THEN GOTO 220
250 PRINT "Done counting!"
260 END

REM Multiplication Table
300 REM Print 5 times table
310 PRINT "5 Times Table:"
320 LET N = 1
330 LET R = 5 * N
340 PRINT "5 x "; N; " = "; R
350 LET N = N + 1
360 IF N <= 10 THEN GOTO 330
370 END

REM Temperature Converter
400 REM Convert Celsius to Fahrenheit
410 PRINT "Temperature Converter"
420 LET C = 0
430 LET F = C * 9 / 5 + 32
440 PRINT C; "C = "; F; "F"
450 LET C = C + 10
460 IF C <= 100 THEN GOTO 430
470 END