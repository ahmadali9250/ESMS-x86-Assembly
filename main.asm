TITLE Employee Salary Management System
;==================================================================== 
; Project: Employee Salary Management System (ESMS) 
; Course: Assembly Language Programming 
; Instructor: Dr. Mohammed Khader / Dr. Khaled Alhashash 
; Group Members: 
;   Ahmad Ali - 202420577 
;   Nada Eldomany - 202410814 
;   Mohammed Alkhalil - 202420589 
; Phase: 3 - Implementation 
; Due Date: June 4, 2026
; Description: Complete salary management system with employee 
;              data entry, net salary calculation, department 
;              statistics, and salary distribution histogram. 
; CLOs: S1 (I/O operations), S2 (arithmetic/string/memory), 
;       C1 (register usage) 
;==================================================================== 

INCLUDE Irvine32.inc

MAX_EMPLOYEES = 50
RECORD_SIZE = 44

.data
    ; --- Core Data Structures ---
    EmployeeArray BYTE 2200 DUP(0)      ; 50 records * 44 bytes = 2200 bytes
    employeeCount DWORD 0

    ; --- Statistical Tracking Arrays ---
    deptCount DWORD 5 DUP(0)
    deptTotal DWORD 5 DUP(0)
    deptMin   DWORD 5 DUP(20000)
    deptMax   DWORD 5 DUP(0)
    bracketCount DWORD 5 DUP(0)         ; Index 0: <500, 1: 500-999, 2: 1000-1499, 3: 1500-1999, 4: >=2000

    ; --- Menu and UI Strings ---
    str_Title     BYTE "=== EMPLOYEE SALARY MANAGEMENT SYSTEM ===", 0
    str_Menu1     BYTE "1. Add New Employee", 0
    str_Menu2     BYTE "2. Display Employee Pay Slip", 0
    str_Menu3     BYTE "3. Display Department Statistics", 0
    str_Menu4     BYTE "4. Display Salary Histogram", 0
    str_Menu5     BYTE "5. Edit Employee Financials", 0
    str_Menu6     BYTE "6. Delete Employee", 0
    str_Menu7     BYTE "7. Exit", 0
    str_Choice    BYTE "Enter your choice (1-7): ", 0
    str_Invalid   BYTE "Invalid input. Please try again: ", 0
    str_MsgFull   BYTE "System at maximum capacity (50). Cannot add.", 0
    str_MsgNotFound BYTE "Employee ID not found.", 0
    str_MsgDeleted BYTE "Employee deleted successfully.", 0
    str_MsgEdited BYTE "Employee updated successfully.", 0
    str_Divider   BYTE "-------------------------------------------", 0

    ; --- Input Prompts ---
    str_GetName   BYTE "Enter Employee Name (max 19 chars): ", 0
    str_GetID     BYTE "Enter Employee ID (6 digits): ", 0
    str_GetDept   BYTE "Enter Department Code (1-5): ", 0
    str_GetBasic  BYTE "Enter Basic Salary (500 to 20000 JOD): ", 0
    str_GetAllow  BYTE "Enter Allowances (0 to 5000 JOD): ", 0
    str_GetDed    BYTE "Enter Deductions (0 to 3000 JOD): ", 0
    str_AskID     BYTE "Enter Employee ID to search: ", 0

    ; --- Pay Slip Strings ---
    str_SlipTitle BYTE "--- EMPLOYEE PAY SLIP ---", 0
    str_SName     BYTE "Name       : ", 0
    str_SID       BYTE "ID         : ", 0
    str_SDept     BYTE "Dept Code  : ", 0
    str_SBasic    BYTE "Basic      : ", 0
    str_SAllow    BYTE "Allowances : ", 0
    str_SDed      BYTE "Deductions : ", 0
    str_SNet      BYTE "Net Salary : ", 0

    ; --- Department Strings ---
    str_DeptHead  BYTE "--- DEPARTMENT STATISTICS ---", 0
    str_DNum      BYTE "Department ", 0
    str_DCount    BYTE "  Count: ", 0
    str_DAvg      BYTE "  Average Net: ", 0
    str_DMin      BYTE "  Min Net: ", 0
    str_DMax      BYTE "  Max Net: ", 0

    ; --- Histogram Strings ---
    str_HistHead  BYTE "--- SALARY DISTRIBUTION HISTOGRAM ---", 0
    str_H1        BYTE " < 500       : ", 0
    str_H2        BYTE " 500 - 999   : ", 0
    str_H3        BYTE " 1000 - 1499 : ", 0
    str_H4        BYTE " 1500 - 1999 : ", 0
    str_H5        BYTE " >= 2000     : ", 0

.code
; =================================================================
; MAIN PROCEDURE
; Drives the menu loop and routes execution via CMP/JE.
; =================================================================
main PROC
    call InitializeSystem

MenuLoop:
    call Crlf
    mov edx, offset str_Title
    call WriteString
    call Crlf
    mov edx, offset str_Menu1
    call WriteString
    call Crlf
    mov edx, offset str_Menu2
    call WriteString
    call Crlf
    mov edx, offset str_Menu3
    call WriteString
    call Crlf
    mov edx, offset str_Menu4
    call WriteString
    call Crlf
    mov edx, offset str_Menu5
    call WriteString
    call Crlf
    mov edx, offset str_Menu6
    call WriteString
    call Crlf
    mov edx, offset str_Menu7
    call WriteString
    call Crlf
    mov edx, offset str_Choice
    call WriteString

    call ReadInt
    cmp eax, 1
    je RouteAdd
    cmp eax, 2
    je RouteDisplay
    cmp eax, 3
    je RouteStats
    cmp eax, 4
    je RouteHist
    cmp eax, 5
    je RouteEdit
    cmp eax, 6
    je RouteDelete
    cmp eax, 7
    je RouteExit
    
    ; Invalid choice
    mov edx, offset str_Invalid
    call WriteString
    call Crlf
    jmp MenuLoop

RouteAdd:
    call AddEmployee
    jmp MenuLoop

RouteDisplay:
    call DisplayPaySlip
    jmp MenuLoop

RouteStats:
    call DisplayDepartmentStats
    jmp MenuLoop

RouteHist:
    call DisplayHistogram
    jmp MenuLoop

RouteEdit:
    call EditEmployee
    jmp MenuLoop

RouteDelete:
    call DeleteEmployee
    jmp MenuLoop

RouteExit:
    exit
main ENDP

; =================================================================
; INITIALIZE SYSTEM
; Clears all trackers and resets arrays to initial state.
; =================================================================
InitializeSystem PROC
    push ecx
    push esi
    
    mov employeeCount, 0
    mov ecx, 5
    mov esi, 0
InitLoop:
    mov deptCount[esi], 0
    mov deptTotal[esi], 0
    mov deptMin[esi], 20000
    mov deptMax[esi], 0
    mov bracketCount[esi], 0
    add esi, 4
    loop InitLoop

    pop esi
    pop ecx
    ret
InitializeSystem ENDP

; =================================================================
; ADD EMPLOYEE
; Validates space, gathers inputs, calculates net, stores in memory.
; =================================================================
AddEmployee PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    ; Check capacity
    mov eax, employeeCount
    cmp eax, MAX_EMPLOYEES
    jl HasSpace
    mov edx, offset str_MsgFull
    call WriteString
    call Crlf
    jmp EndAdd

HasSpace:
    ; Calculate offset: ESI = offset EmployeeArray + (employeeCount * 44)
    mov eax, employeeCount
    imul eax, eax, RECORD_SIZE
    mov esi, offset EmployeeArray
    add esi, eax

    ; 1. Get Name -> [ESI+0]
    mov edx, offset str_GetName
    call WriteString
    mov edx, esi
    mov ecx, 20
    call ReadString

    ; 2. Get ID -> [ESI+20]
IDLoop:
    mov edx, offset str_GetID
    call WriteString
    call ReadInt
    
    ; Enforce 6-digit range (100000 to 999999)
    cmp eax, 100000
    jl InvalidID
    cmp eax, 999999
    jg InvalidID
    
    ; If valid, store it and move on
    mov dword ptr [esi+20], eax
    jmp ValidID

InvalidID:
    mov edx, offset str_Invalid
    call WriteString
    call Crlf
    jmp IDLoop

ValidID:

    ; 3. Get Dept Code -> [ESI+24]
DeptLoop:
    mov edx, offset str_GetDept
    call WriteString
    call ReadInt
    cmp eax, 1
    jl InvalidDept
    cmp eax, 5
    jg InvalidDept
    mov byte ptr [esi+24], al
    jmp ValidDept
InvalidDept:
    mov edx, offset str_Invalid
    call WriteString
    call Crlf
    jmp DeptLoop
ValidDept:

    ; 4. Get Basic Salary -> [ESI+28]
    mov edx, offset str_GetBasic
    call WriteString
    mov eax, 500       ; Min limit
    mov ebx, 20000     ; Max limit
    call ValidateSalary
    mov dword ptr [esi+28], eax

    ; 5. Get Allowances -> [ESI+32]
    mov edx, offset str_GetAllow
    call WriteString
    mov eax, 0
    mov ebx, 5000
    call ValidateSalary
    mov dword ptr [esi+32], eax

    ; 6. Get Deductions -> [ESI+36]
    mov edx, offset str_GetDed
    call WriteString
    mov eax, 0
    mov ebx, 3000
    call ValidateSalary
    mov dword ptr [esi+36], eax

    ; 7. Calculate Net Salary -> [ESI+40]
    mov eax, dword ptr [esi+28] ; Basic
    mov ebx, dword ptr [esi+32] ; Allowances
    mov edx, dword ptr [esi+36] ; Deductions
    call CalcNetSalary          ; Returns Net in EAX
    mov dword ptr [esi+40], eax

    ; 8. Update Statistics
    movzx eax, byte ptr [esi+24]  ; Dept in EAX
    mov ebx, dword ptr [esi+40]   ; Net in EBX
    call UpdateStatistics

    ; 9. Increment Count
    inc employeeCount
    call Crlf

EndAdd:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
AddEmployee ENDP

; =================================================================
; VALIDATE SALARY
; Input: EAX = Min limit, EBX = Max limit. 
; Traps user until valid input is read. Returns valid int in EAX.
; =================================================================
ValidateSalary PROC
    push esi
    push ecx
    push edx

    mov esi, eax       ; Store Min in ESI
    mov ecx, ebx       ; Store Max in ECX

InputValLoop:
    call ReadInt
    cmp eax, esi
    jl ValError
    cmp eax, ecx
    jg ValError
    jmp ValDone

ValError:
    mov edx, offset str_Invalid
    call WriteString
    jmp InputValLoop

ValDone:
    pop edx
    pop ecx
    pop esi
    ret
ValidateSalary ENDP

; =================================================================
; CALCULATE NET SALARY
; Input: EAX = Basic, EBX = Allowances, EDX = Deductions.
; Output: EAX = NetSalary
; =================================================================
CalcNetSalary PROC
    add eax, ebx
    sub eax, edx
    ret
CalcNetSalary ENDP

; =================================================================
; FIND EMPLOYEE BY ID
; Input: EAX = Target ID
; Output: EAX = ESI absolute memory address (if found) or -1 (not found)
; =================================================================
FindEmployeeByID PROC
    push ecx
    push esi

    mov ecx, employeeCount
    cmp ecx, 0
    je NotFound

    mov esi, offset EmployeeArray
FindLoop:
    cmp eax, dword ptr [esi+20]
    je Found
    add esi, RECORD_SIZE
    loop FindLoop

NotFound:
    mov eax, -1
    jmp EndFind

Found:
    mov eax, esi

EndFind:
    pop esi
    pop ecx
    ret
FindEmployeeByID ENDP

; =================================================================
; DISPLAY PAY SLIP
; Prompts for ID, locates record, prints all fields formatted.
; =================================================================
DisplayPaySlip PROC
    push eax
    push ebx
    push edx
    push esi

    mov edx, offset str_AskID
    call WriteString
    call ReadInt
    
    call FindEmployeeByID
    cmp eax, -1
    je PrintNotFound

    mov esi, eax        ; ESI now points to the target record

    call Crlf
    mov edx, offset str_SlipTitle
    call WriteString
    call Crlf
    mov edx, offset str_Divider
    call WriteString
    call Crlf

    ; Name
    mov edx, offset str_SName
    call WriteString
    mov edx, esi
    call WriteString
    call Crlf

    ; ID
    mov edx, offset str_SID
    call WriteString
    mov eax, dword ptr [esi+20]
    call WriteDec
    call Crlf

    ; Dept Code
    mov edx, offset str_SDept
    call WriteString
    movzx eax, byte ptr [esi+24]
    call WriteDec
    call Crlf

    ; Basic
    mov edx, offset str_SBasic
    call WriteString
    mov eax, dword ptr [esi+28]
    call WriteDec
    call Crlf

    ; Allowances
    mov edx, offset str_SAllow
    call WriteString
    mov eax, dword ptr [esi+32]
    call WriteDec
    call Crlf

    ; Deductions
    mov edx, offset str_SDed
    call WriteString
    mov eax, dword ptr [esi+36]
    call WriteDec
    call Crlf

    ; Net
    mov edx, offset str_SNet
    call WriteString
    mov eax, dword ptr [esi+40]
    call WriteDec
    call Crlf
    jmp EndDisplay

PrintNotFound:
    mov edx, offset str_MsgNotFound
    call WriteString
    call Crlf

EndDisplay:
    pop esi
    pop edx
    pop ebx
    pop eax
    ret
DisplayPaySlip ENDP

; =================================================================
; UPDATE STATISTICS
; Input: EAX = Dept Code (1-5), EBX = NetSalary
; Updates count, total, min, max, and bracket distribution.
; =================================================================
UpdateStatistics PROC
    push eax
    push ecx
    push edx

    ; Map Dept 1-5 to array index 0-4 and calc byte offset (index * 4)
    dec eax
    shl eax, 2          ; Multiply by 4

    ; Update count & total
    inc deptCount[eax]
    add deptTotal[eax], ebx

    ; Min Check
    cmp ebx, deptMin[eax]
    jge CheckMax
    mov deptMin[eax], ebx

CheckMax:
    cmp ebx, deptMax[eax]
    jle CheckBracket
    mov deptMax[eax], ebx

CheckBracket:
    ; Classify NetSalary in EBX
    cmp ebx, 500
    jl Bracket0
    cmp ebx, 1000
    jl Bracket1
    cmp ebx, 1500
    jl Bracket2
    cmp ebx, 2000
    jl Bracket3
    jmp Bracket4

Bracket0:
    inc bracketCount[0]
    jmp EndUpdate
Bracket1:
    inc bracketCount[4]
    jmp EndUpdate
Bracket2:
    inc bracketCount[8]
    jmp EndUpdate
Bracket3:
    inc bracketCount[12]
    jmp EndUpdate
Bracket4:
    inc bracketCount[16]

EndUpdate:
    pop edx
    pop ecx
    pop eax
    ret
UpdateStatistics ENDP

; =================================================================
; REBUILD ALL STATISTICS (Helper for Edit/Delete)
; Zeros out all global stats, then re-iterates through the entire 
; active employee array to reconstruct accurate data.
; =================================================================
RebuildStatistics PROC
    push eax
    push ebx
    push ecx
    push esi

    ; 1. Save the employee count in EBX BEFORE it gets zeroed
    mov ebx, employeeCount

    ; 2. Wipe the arrays
    call InitializeSystem
    
    ; 3. Restore the employee count from EBX
    mov employeeCount, ebx
    
    ; 4. Set up the loop counter
    mov ecx, employeeCount
    cmp ecx, 0
    je EndRebuild

    mov esi, offset EmployeeArray

RebuildLoop:
    movzx eax, byte ptr [esi+24]    ; EAX = Dept
    mov ebx, dword ptr [esi+40]     ; EBX = Net
    call UpdateStatistics
    add esi, RECORD_SIZE
    loop RebuildLoop

EndRebuild:
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
RebuildStatistics ENDP

; =================================================================
; DISPLAY DEPARTMENT STATISTICS
; Iterates departments 1-5. Calculates/prints Count, Avg, Min, Max.
; =================================================================
DisplayDepartmentStats PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    call Crlf
    mov edx, offset str_DeptHead
    call WriteString
    call Crlf

    mov ecx, 5
    mov esi, 0          ; Array offset counter (0, 4, 8, 12, 16)
    mov ebx, 1          ; Department Label counter

StatsLoop:
    ; Dept Header
    mov edx, offset str_DNum
    call WriteString
    mov eax, ebx
    call WriteDec

    ; Check if count is 0
    mov eax, deptCount[esi]
    cmp eax, 0
    je PrintEmpty

    ; Count
    mov edx, offset str_DCount
    call WriteString
    call WriteDec

    ; Avg = Total / Count
    mov edx, offset str_DAvg
    call WriteString
    mov eax, deptTotal[esi]
    cdq                     ; Extend EAX into EDX:EAX for division
    div deptCount[esi]      ; EAX = quotient
    call WriteDec

    ; Min
    mov edx, offset str_DMin
    call WriteString
    mov eax, deptMin[esi]
    call WriteDec

    ; Max
    mov edx, offset str_DMax
    call WriteString
    mov eax, deptMax[esi]
    call WriteDec
    call Crlf
    jmp NextDept

PrintEmpty:
    mov edx, offset str_DCount
    call WriteString
    mov eax, 0
    call WriteDec
    call Crlf

NextDept:
    inc ebx
    add esi, 4
    dec ecx
jnz StatsLoop

    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
DisplayDepartmentStats ENDP

; =================================================================
; DISPLAY HISTOGRAM
; Prints a bar chart of the 5 salary brackets.
; =================================================================
DisplayHistogram PROC
    push eax
    push ecx
    push edx
    push esi

    call Crlf
    mov edx, offset str_HistHead
    call WriteString
    call Crlf

    ; Loop over 5 brackets
    mov esi, 0
    mov ecx, 5
    
HistLoop:
    push ecx            ; Save outer loop counter

    ; Print appropriate label based on index ESI
    cmp esi, 0
    je P1
    cmp esi, 4
    je P2
    cmp esi, 8
    je P3
    cmp esi, 12
    je P4
    jmp P5
P1: mov edx, offset str_H1
    jmp PrintL
P2: mov edx, offset str_H2
    jmp PrintL
P3: mov edx, offset str_H3
    jmp PrintL
P4: mov edx, offset str_H4
    jmp PrintL
P5: mov edx, offset str_H5
PrintL:
    call WriteString

    ; Inner loop for stars
    mov ecx, bracketCount[esi]
    cmp ecx, 0
    je NextBar

StarLoop:
    mov al, '*'
    call WriteChar
    loop StarLoop

NextBar:
    call Crlf
    add esi, 4
    pop ecx             ; Restore outer loop counter
    loop HistLoop

    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DisplayHistogram ENDP

; =================================================================
; EDIT EMPLOYEE (BONUS)
; Locates by ID, prompts for new financials, recalculates net,
; overwrites memory, and rebuilds tracking stats.
; =================================================================
EditEmployee PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    mov edx, offset str_AskID
    call WriteString
    call ReadInt
    
    call FindEmployeeByID
    cmp eax, -1
    je EditError

    mov esi, eax        ; ESI holds record offset

    ; Prompt new Basic
    mov edx, offset str_GetBasic
    call WriteString
    mov eax, 500
    mov ebx, 20000
    call ValidateSalary
    mov dword ptr [esi+28], eax

    ; Prompt new Allowances
    mov edx, offset str_GetAllow
    call WriteString
    mov eax, 0
    mov ebx, 5000
    call ValidateSalary
    mov dword ptr [esi+32], eax

    ; Prompt new Deductions
    mov edx, offset str_GetDed
    call WriteString
    mov eax, 0
    mov ebx, 3000
    call ValidateSalary
    mov dword ptr [esi+36], eax

    ; Recalc Net
    mov eax, dword ptr [esi+28]
    mov ebx, dword ptr [esi+32]
    mov edx, dword ptr [esi+36]
    call CalcNetSalary
    mov dword ptr [esi+40], eax

    ; Stats are now out of sync, trigger full rebuild
    call RebuildStatistics
    
    mov edx, offset str_MsgEdited
    call WriteString
    call Crlf
    jmp EndEdit

EditError:
    mov edx, offset str_MsgNotFound
    call WriteString
    call Crlf

EndEdit:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
EditEmployee ENDP

; =================================================================
; DELETE EMPLOYEE (BONUS)
; Locates by ID. Overwrites record by memory-shifting all subsequent
; array elements backwards by 44 bytes using REP MOVSB.
; =================================================================
DeleteEmployee PROC
    push eax
    push ecx
    push edx
    push esi
    push edi

    mov edx, offset str_AskID
    call WriteString
    call ReadInt
    
    call FindEmployeeByID
    cmp eax, -1
    je DeleteError

    mov edi, eax        ; EDI = Destination (Record being overwritten)
    mov esi, eax
    add esi, RECORD_SIZE ; ESI = Source (Next record)

    ; Calculate number of bytes to shift
    ; Total Array Bytes = employeeCount * 44
    ; Bytes to shift = TotalBytes - (ESI - Offset EmployeeArray)
    mov eax, employeeCount
    imul eax, eax, RECORD_SIZE
    mov ecx, offset EmployeeArray
    add ecx, eax        ; ECX = Absolute end address of populated array
    sub ecx, esi        ; ECX = Remaining bytes to shift
    
    cmp ecx, 0
    jle SkipShift       ; If it was the last record, no shift needed

    cld                 ; Clear direction flag (forward shift)
    rep movsb           ; Shift memory

SkipShift:
    dec employeeCount
    call RebuildStatistics
    
    mov edx, offset str_MsgDeleted
    call WriteString
    call Crlf
    jmp EndDelete

DeleteError:
    mov edx, offset str_MsgNotFound
    call WriteString
    call Crlf

EndDelete:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DeleteEmployee ENDP

END main