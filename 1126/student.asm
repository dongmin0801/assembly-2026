; ------------------------------------------------------------
; 학생 3명의 학번과 점수를 입력받아 학점을 매기고,
; 학번, 점수, 학점을 표로 출력하는 프로그램
; Visual Studio + MASM + Irvine32 라이브러리 기준 (x86)
;
; 사용한 개념
;   STRUCT      : 학생 한 명의 정보(학번, 점수, 학점)를 묶음   (10장)
;   MACRO       : 문자열 출력을 한 줄로 줄이는 mPrint            (10장)
;   PROC / USES : 입력, 학점 판정, 출력을 프로시저로 분리       (5, 8장)
;   조건 점프   : 점수 범위 검사, 학점 판정                       (6장)
;   배열 순회   : ESI 포인터 + TYPE Student 만큼 증가            (4, 9장)
; ------------------------------------------------------------
INCLUDE Irvine32.inc

COUNT = 3                          ; 학생 수

Student STRUCT
    id      DWORD ?                ; 학번
    score   DWORD ?                ; 점수 (0 ~ 100)
    grade   BYTE  ?                ; 학점 문자 ('A','B','C','F')
Student ENDS

; 문자열을 .data에 만들고 바로 출력하는 매크로 (EDX 보존)
mPrint MACRO text
    LOCAL msg
    .data
    msg BYTE text, 0
    .code
    push edx
    mov  edx, OFFSET msg
    call WriteString
    pop  edx
ENDM

.data
students Student COUNT DUP(<>)     ; 학생 배열

.code
main PROC
    call InputStudents
    call Crlf
    call PrintReport
    call Crlf
    call WaitMsg                   ; 아무 키나 누를 때까지 창 유지
    exit
main ENDP

; ------------------------------------------------------------
; InputStudents : 학생 COUNT명의 학번과 점수를 입력받아 저장
; ------------------------------------------------------------
InputStudents PROC USES eax esi edi
    mov  esi, OFFSET students      ; ESI = 현재 학생 주소
    mov  edi, 1                    ; EDI = 학생 번호 (1부터)

NextStudent:
ReadID:
    mPrint "Student "
    mov  eax, edi
    call WriteDec
    mPrint " ID   : "
    call ReadInt                   ; 부호 있는 정수 입력 (음수도 읽음)
    jo   InvalidID                 ; 숫자가 아니면 OF = 1
    cmp  eax, 0
    jg   ValidID                   ; 양수만 통과
InvalidID:
    mPrint "  -> Enter a positive number."
    call Crlf
    jmp  ReadID
ValidID:
    mov  (Student PTR [esi]).id, eax

ReadScore:
    mPrint "Student "
    mov  eax, edi
    call WriteDec
    mPrint " score: "
    call ReadInt                   ; 부호 있는 정수 입력 (음수도 읽음)
    jo   BadScore                  ; 숫자가 아니면 OF = 1
    cmp  eax, 0
    jl   BadScore                  ; 음수면 다시 입력
    cmp  eax, 100
    jle  ScoreOK                   ; 0 ~ 100 이면 통과
BadScore:
    mPrint "  -> Enter a number from 0 to 100."
    call Crlf
    jmp  ReadScore

ScoreOK:
    mov  (Student PTR [esi]).score, eax
    call GetGrade                  ; EAX = 점수 -> AL = 학점
    mov  (Student PTR [esi]).grade, al

    add  esi, TYPE Student         ; 다음 학생으로
    inc  edi
    cmp  edi, COUNT
    jbe  NextStudent
    ret
InputStudents ENDP

; ------------------------------------------------------------
; GetGrade : 점수에 맞는 학점 문자를 돌려줌
; 입력: EAX = 점수   출력: AL = 'A' / 'B' / 'C' / 'F'
; ------------------------------------------------------------
GetGrade PROC
    cmp  eax, 90
    jae  GradeA
    cmp  eax, 80
    jae  GradeB
    cmp  eax, 70
    jae  GradeC
    mov  al, 'F'
    ret
GradeA: mov al, 'A'
    ret
GradeB: mov al, 'B'
    ret
GradeC: mov al, 'C'
    ret
GetGrade ENDP

; ------------------------------------------------------------
; PrintReport : 학번, 점수, 학점을 표로 출력
; ------------------------------------------------------------
PrintReport PROC USES eax ecx esi
    mPrint <"ID", 9, "Score", 9, "Grade">
    call Crlf

    mov  esi, OFFSET students      ; ESI = 현재 학생
    mov  ecx, COUNT                ; ECX = 남은 학생 수

PrintLoop:
    mov  eax, (Student PTR [esi]).id
    call WriteDec
    mPrint <9>
    mov  eax, (Student PTR [esi]).score
    call WriteDec
    mPrint <9>
    mov  al, (Student PTR [esi]).grade
    call WriteChar
    call Crlf

    add  esi, TYPE Student         ; 다음 학생으로
    dec  ecx
    jnz  PrintLoop
    ret
PrintReport ENDP

END main