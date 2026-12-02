; ------------------------------------------------------------
; 학생 3명의 학번과 점수를 입력받아 학점을 매기고,
; 성적표, 평균, 최고점 학생을 출력하는 프로그램
; Visual Studio + MASM + Irvine32 라이브러리 기준 (x86)
;
; 사용한 개념
;   STRUCT      : 학생 한 명의 정보(학번, 점수, 학점)를 묶음   (10장)
;   MACRO       : 문자열 출력을 한 줄로 줄이는 mPrint            (10장)
;   PROC / USES : 입력, 학점 판정, 출력을 프로시저로 분리       (5, 8장)
;   조건 점프   : 점수 범위 검사, 학점 판정, 최고점 비교          (6장)
;   DIV         : 합계 / 학생 수 = 평균                          (7장)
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
    exit
main ENDP

; ------------------------------------------------------------
; InputStudents : 학생 COUNT명의 학번과 점수를 입력받아 저장
; ------------------------------------------------------------
InputStudents PROC USES eax esi edi
    mov  esi, OFFSET students      ; ESI = 현재 학생 주소
    mov  edi, 1                    ; EDI = 학생 번호 (1부터)

NextStudent:
    mPrint "Student "
    mov  eax, edi
    call WriteDec
    mPrint " ID   : "
    call ReadDec
    mov  (Student PTR [esi]).id, eax

ReadScore:
    mPrint "Student "
    mov  eax, edi
    call WriteDec
    mPrint " score: "
    call ReadDec                   ; 숫자가 아니면 CF = 1
    jc   BadScore
    cmp  eax, 100
    jbe  ScoreOK                   ; 0 ~ 100 이면 통과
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
; PrintReport : 성적표, 평균, 최고점 학생 출력
; ------------------------------------------------------------
PrintReport PROC USES eax ebx ecx edx esi edi
    mPrint <"ID", 9, "Score", 9, "Grade">
    call Crlf

    mov  esi, OFFSET students      ; ESI = 현재 학생
    mov  edi, esi                  ; EDI = 최고점 학생 (처음엔 1번)
    mov  ebx, 0                    ; EBX = 점수 합계
    mov  ecx, COUNT

PrintLoop:
    mov  eax, (Student PTR [esi]).id
    call WriteDec
    mPrint <9>
    mov  eax, (Student PTR [esi]).score
    call WriteDec
    add  ebx, eax                  ; 합계 누적
    mPrint <9>
    mov  al, (Student PTR [esi]).grade
    call WriteChar
    call Crlf

    mov  eax, (Student PTR [esi]).score
    cmp  eax, (Student PTR [edi]).score
    jbe  NotTop                    ; 지금까지 최고점보다 크지 않으면 건너뜀
    mov  edi, esi                  ; 최고점 학생 갱신
NotTop:
    add  esi, TYPE Student
    dec  ecx
    jnz  PrintLoop

    ; 평균 = 합계 / COUNT
    mov  eax, ebx
    mov  edx, 0
    mov  ecx, COUNT
    div  ecx                       ; EAX = 몫(평균), EDX = 나머지
    call Crlf
    mPrint "Average = "
    call WriteDec
    call Crlf

    mPrint "Top     = "
    mov  eax, (Student PTR [edi]).id
    call WriteDec
    mPrint " ("
    mov  eax, (Student PTR [edi]).score
    call WriteDec
    mPrint ")"
    call Crlf
    ret
PrintReport ENDP

END main