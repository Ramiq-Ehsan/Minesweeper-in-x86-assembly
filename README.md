# Minesweeper in x86 Assembly

A text-based **Minesweeper** game implemented in **x86 Assembly (MASM)** using the **Irvine32 library**. The game runs in the console and uses an 8×8 board containing 8 randomly placed mines.

This is an individual project by **Ramiq Ehsan**.

## Features

- Random placement of 8 distinct mines on an 8×8 board.
- Number clues showing how many mines are adjacent to a cell.
- Reveal cells and automatically open connected empty areas using recursive flood fill.
- Flag and unflag suspected mine locations.
- Win and lose detection.
- Console-based board display with row and column coordinates.

## Gameplay

Each turn, enter a row and column (both from `0` to `7`), then choose an action:

| Command | Action |
| --- | --- |
| `R` | Reveal the selected cell. |
| `F` | Flag a hidden cell, or remove its flag. |
| `Q` | Quit the game. |

The game is won when all **56 non-mine cells** have been revealed. Revealing a mine ends the game.

> **Note:** `W` and `L` are included as testing shortcuts to display the win and lose screens directly. They are not normal gameplay commands.

## Screenshots

### Gameplay

![Minesweeper gameplay](screenshots/gameplay.png)

### Win screen

![Minesweeper win screen](screenshots/win-screen.png)

### Lose screen

![Minesweeper lose screen](screenshots/lose-screen.png)

## Implementation

The program stores the game state in two parallel 64-byte arrays:

- **`TBOARD`** stores the hidden solution: mines (`M`), clue values, and zeroes for empty cells.
- **`DBOARD`** stores the player's view: hidden cells (`.`), flags (`F`), and revealed values.

The arrays use row-major indexing. A cell at row `r` and column `c` is addressed using:

```text
index = r * 8 + c
```

The main routines are:

- **`initializeBoard`** — sets up the hidden board by placing mines and calculating clues.
- **`PlaceMines`** — selects 8 unique random mine positions.
- **`PlaceClues`** and **`checkAdjacentMines`** — calculate the number of mines surrounding each non-mine cell.
- **`displayBoard`** — prints the title, coordinate labels, and visible board.
- **`handleInput`** — reads the player's coordinates and command.
- **`toggleFlag`** — places or removes a flag on a hidden cell.
- **`reveal`** — reveals a cell and recursively opens neighbouring cells when an empty cell is selected.
- **`checkEndConditions`** — checks whether a mine was revealed or all 56 safe cells have been opened.
- **`main`** — initializes the game and runs the main game loop.

## Requirements

- Windows
- A MASM-compatible assembler and linker
- The **Irvine32** library and its required include/library configuration

## Building and Running

1. Set up MASM and the Irvine32 library in your development environment.
2. Create or open a MASM project and add `main.asm`.
3. Ensure the Irvine32 include and library paths are configured for the project.
4. Assemble and link the program with Irvine32.
5. Run the resulting executable in a Windows console.

The exact build steps depend on the MASM/Visual Studio and Irvine32 setup installed on your machine.

## Project Files

```text
.
├── main.asm
├── README.md
└── screenshots
    ├── gameplay.png
    ├── lose-screen.png
    ├── source-data.png
    ├── source-main.png
    └── win-screen.png
```

The two source-code screenshots are included as supplementary visuals; the complete source is in `main.asm`.

## Author

**Ramiq Ehsan**  
Roll Number: `25K-0863`  
Section: `3G`

---

*Individual academic project.*
