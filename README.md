# VERDICT — Murder Mystery Game

A text-based murder mystery game developed in **8086 Assembly Language** using **Turbo Assembler (TASM)**.

Step into the role of a detective, investigate mysterious cases, examine the available clues, take notes, and make the final accusation. Can you identify the murderer, the weapon, and the crime scene?

## About the Project

Verdict is a console-based murder mystery game inspired by deduction and investigation games. The player investigates each case by analyzing the provided information and connecting the clues before making a final accusation.

The project was developed as an Assembly Language course project, with a focus on applying low-level programming concepts to build an interactive game.

## Features

- **Case Selection:** Choose which mystery case to investigate.
- **Investigation:** Explore case information and examine clues.
- **Detective Notebook:** Record observations and deductions while investigating.
- **Accusation System:** Select a suspect, a weapon, and a crime location.
- **Case Outcomes:** Receive the result of your accusation and discover the truth behind the case.
- **Text-Based Interface:** Navigate the game through a keyboard-driven interface.

## How to Play

1. Start the game and navigate through the main menu.
2. Select a case to investigate.
3. Read the case information and examine the available clues.
4. Use the detective notebook to keep track of your observations.
5. When ready, make your accusation by selecting:
   - The suspect.
   - The weapon.
   - The crime location.
6. Submit your accusation and discover whether you solved the mystery.

**Think carefully before making your final accusation.**

## Technologies Used

- **Language:** 8086 Assembly
- **Assembler:** Turbo Assembler (TASM)
- **Linker:** Turbo Linker (TLINK)
- **Environment:** DOS-compatible environment

## Project Structure

| File | Description |
|---|---|
| `Final.asm` | Main program and game logic |
| `DFinal.INC` | Shared data and declarations |
| `CASE1.INC` | Case 1 data |
| `CASE2.INC` | Case 2 data |

## Building and Running

The project requires a DOS-compatible environment with TASM and TLINK available.

1. Place all source and include files in the same directory.
2. Open the DOS environment in that directory.
3. Assemble the main source file:

   ```bash
   TASM Final.asm
   ```

4. Link the generated object file:

   ```bash
   TLINK Final.obj
   ```

5. Run the executable:

   ```bash
   Final.exe
   ```

Make sure all `.INC` files are available in the source directory when assembling.

## Screenshots

Screenshots of the game interface and gameplay will be added here.

<!-- Add screenshots here using:
![Main Menu](screenshots/main-menu.png)
![Investigation](screenshots/investigation.png)
![Detective Notebook](screenshots/notebook.png)
![Final Accusation](screenshots/verdict.png)
-->

## Project Goals

This project explores how an interactive game can be implemented using a low-level programming language.

It demonstrates practical use of:

- Procedures and modular program organization.
- Data storage and memory management.
- Conditional branching and loops.
- Keyboard input and console output.
- String handling.
- Game state management.
- Structured game logic.

## Academic Project

Developed as an **Assembly Language course project** using 8086 Assembly and Turbo Assembler.

---

**Investigate. Analyze. Accuse.**

*Every clue matters. Every decision counts.*
