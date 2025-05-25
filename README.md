# Tic-Tac-Toe Game in LC-3 Assembly

## Overview

This project is a two-player **Tic-Tac-Toe game** implemented in **LC-3 Assembly Language**, designed to run on the LC-3 simulator with graphical output. It was developed as a final project for the **ECE 109** class at **NC State University**.

The game renders a graphical board using bitmap pixels and allows two users to alternate moves using the keyboard. Each player can place either an `X` or an `O` on the board by selecting numbered grid positions. The game ends either when all positions are filled or the user decides to quit.

## Features

- Graphical 3x3 Tic-Tac-Toe board using LC-3’s video memory.
- Turn-based logic: Player X and Player O alternate turns.
- Keyboard input with ASCII-to-integer conversion.
- Detection of filled board.
- Option to quit at any time.

## Controls

- Enter a number from **0 to 8** to mark a grid position.
- Press **'q'** to quit the game.
- Player **X** starts first, followed by Player **O**.
- Already marked positions are ignored.

## File Structure

| File Name     | Description                                    |
|---------------|------------------------------------------------|
| `tic.asm`     | Main LC-3 source code implementing game logic. |
| `tic.obj`     | Compiled object file of `tic.asm`.             |
| `tic.sym`     | Symbol table file for `tic.asm`.               |
| `block.asm`   | Bitmap data for drawing X and O blocks.        |
| `block.obj`   | Compiled object file of `block.asm`.           |
| `block.sym`   | Symbol table file for `block.asm`.             |
| `p3os.obj`    | Optional support object file for OS-related routines. |
| `LICENSE`     | MIT License file for open-source distribution. |

## Getting Started

### Requirements

- LC-3 simulator (LC3Edit, LC3Tools, or any compatible toolchain that supports `.obj` files and video memory).
- Keyboard input support (simulator must support `GETC` and `PUTS`).

### How to Run

1. Load the following object files into the LC-3 simulator:
   - `tic.obj`
   - `block.obj`
   - `p3os.obj` *(optional if you’re using OS-level services)*

2. Set the starting address to `x3000` and run the program.

3. Follow the on-screen prompts to play.

## License

This project is released under the [MIT License](./LICENSE).

---

## Author

**Praneeth Satishkumar**  
Developed as part of the **ECE 109** course at **North Carolina State University**.
