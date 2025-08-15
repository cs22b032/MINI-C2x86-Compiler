# MiniC to x86 Assembly Translator

## Course

**CS3300 – Compiler Design (July–Nov 2024)**
**Assignment – 3**
Instructor: Prof. Rupesh Nasre

## Overview

This project implements a translator for MiniC (a subset of the C language) into **x86 assembly code** using **Flex** and **Bison**.

The translation process occurs in two stages:

1. **MiniC → Three Address Code (TAC)** — Uses the A2 code to generate TAC.
2. **TAC → x86 Assembly** — Converts TAC instructions into equivalent x86 assembly code.

## Files

### Source Files

* **tac.l** — Flex specification for generating tokens from TAC input.
* **tac.y** — Bison grammar for parsing TAC and preparing for assembly translation.
* **a3.l** — Flex specification for lexical analysis of MiniC source code.
* **a3.y** — Bison grammar for parsing MiniC and generating TAC.

### Generated Files (via Makefile)

* `tac.yy.c` — Lexical analyzer for TAC.
* `tac.tab.c` / `tac.tab.h` — Parser for TAC.
* `a3.yy.c` — Lexical analyzer for MiniC.
* `a3.tab.c` / `a3.tab.h` — Parser for MiniC.

### Executables

* **tac** — Translates TAC into x86 assembly.
* **a.out** — Translates MiniC into TAC.

### Other

* **Makefile** — Automates build and cleanup.
* **.output** (optional) — Bison debug output.

## Compilation

Run:

```bash
make
```

This will:

* Build `tac` (TAC → x86 translator)
* Build `a.out` (MiniC → TAC translator)

To clean generated files:

```bash
make clean
```

## Usage

### Step 1: Generate TAC from MiniC

```bash
./a.out < input.minic > output.tac
```

### Step 2: Generate x86 Assembly from TAC

```bash
./tac < output.tac > output.s
```

### Step 3: Assemble and Run (Optional)

```bash
gcc output.s -o program
./program
```

## Requirements

* **Flex** (Lex)
* **Bison** (Yacc)
* **g++**
* x86-compatible GCC toolchain

## Notes

* The MiniC grammar is based on A2’s implementation with additional actions for TAC generation.
* TAC is directly mapped to x86 assembly with basic instruction support.
* This project is tested on Linux with GCC.


# TAC Optimizer and Live Variable Analysis

## Overview
This project implements a lexer and parser to translate Three-Address Code (TAC) into optimized TAC by removing redundant assignments using live variable analysis. It also answers queries about which variables are live at specified lines in the code.

## Features
- **TAC Optimization:**
  - Eliminates redundant assignments (assignments to variables whose values are never used).
  - Performs iterative analysis: after removing a redundant assignment, earlier instructions are re-evaluated for redundancy.
- **Live Variable Queries:**
  - Computes and reports which variables are live at given line numbers in the TAC.

## File Structure
- `a4.l` : Lex file for tokenizing TAC input.
- `a4.y` : Yacc/Bison file for parsing and optimizing TAC.
- `Makefile` : Build instructions for the project.

## How to Build
1. Open a terminal in the `Optimization/` directory.
2. Run:
   ```sh
   make
   ```
   This will generate `a.out` (the executable).

## How to Run
1. Prepare your TAC input file (e.g., `input.tac`).
2. Run the optimizer:
   ```sh
   ./a.out < input.tac > optimized.tac
   ```
3. The output file `optimized.tac` will contain the optimized TAC.
4. To answer live variable queries, provide the queries as specified by your assignment (e.g., via standard input or as part of the TAC file, depending on your implementation).

## Cleaning Up
To remove generated files, run:
```sh
make clean
```

## Notes
- Ensure you have `lex` (or `flex`), `yacc` (or `bison`), and `g++` installed.
- The Makefile assumes the use of `a4.l` and `a4.y` in the `Optimization/` directory.
- For more details on the implementation, see comments in `a4.l` and `a4.y`.

## Example
Given a TAC input, the program will:
- Remove assignments to variables that are never used.
- For each query about a line number, output the set of live variables at that line.

---
