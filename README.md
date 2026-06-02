# Employee Salary Management System

A robust, console-based Employee Salary Management System built entirely in 32-bit x86 Assembly language. This project was developed as a comprehensive demonstration of low-level memory management, algorithmic data validation, and register-based parameter passing.

## Features
* **Dynamic Memory Management:** Contiguous allocation of a 2200-byte array to store up to 50 custom 44-byte employee records.
* **Algorithmic Data Validation:** Strict input trapping for 6-digit IDs and predefined salary ranges (500 - 20,000 JOD).
* **Financial Processing:** Accurate calculation of Net Salaries based on Base Pay, Allowances, and Deductions using CPU accumulator registers.
* **Statistical Reporting:** Generates dynamic department averages, minimums, maximums, and visual ASCII-based salary distribution histograms.
* **In-Place Array Shifting:** Includes bonus functionality to delete records and dynamically compact the memory array using `ESI` and `EDI` pointers.

## Technology Stack
* **Language:** x86 Assembly (32-bit)
* **Assembler:** MASM (Microsoft Macro Assembler)
* **Library:** Irvine32 (for console I/O)
* **Environment:** Visual Studio 

## How to Run
To compile and run this project, you must have Visual Studio installed and configured for MASM.
1. Clone this repository to your local machine.
2. Open the project in Visual Studio.
3. Ensure the **Irvine32** library is correctly linked in your project properties (Linker -> Additional Library Directories & Additional Dependencies).
4. Build and run `main.asm`.
