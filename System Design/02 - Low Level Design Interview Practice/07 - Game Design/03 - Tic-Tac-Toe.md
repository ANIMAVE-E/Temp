# Tic-Tac-Toe

*Low Level Design Interview Practice › Game Design*

Difficulty: **N/A** · Asked: **High** · Companies: Microsoft, Goldman Sachs, Samsung · Full Access

Source: https://algorithmxlr8.io/lld-problems/tic-tac-toe

## Content

## 1. Problem Statement

Design a **Tic-Tac-Toe Game** for two players on an N by N board (classically 3x3). Players alternate placing their symbol, X or O, and the first to complete an entire row, column, or diagonal wins. If the board fills up with no winner, the game is a draw.- **Actors:** two players, X and O, alternating turns.
- **Scope:** a configurable N by N board, win detection across rows, columns and both diagonals.
- **Goal:** detect a win the instant it genuinely happens, without ever rescanning the entire board on every move.

The one rule this entire system exists to enforce: **a move is only accepted on an empty, in-bounds cell, and a win is detected the instant the placed mark completes a full row, column, or diagonal.** Everything else builds on top of that.

---

## 2. Functional Requirements

1. The system shall support two players alternating turns on an N by N board.
2. The system shall reject a move on a cell that is already occupied or outside the board.
3. The system shall detect a win the moment a row, column, or diagonal is fully completed by one symbol.
4. The system shall detect a draw once the board is completely full with no winner.
5. The system shall notify listeners of every move, every win, and every draw.

---

## 3. Non-Functional Requirements

![](../images/tic-tac-toe/1784893251787-442900830.png)

- **Correctness:** a win must be detected the instant it truly happens, never a move late or early.
- **Generality:** the win-checking design should work for any board size, not be hardcoded to 3x3.
- **Observability:** every move, win, and draw must be visible to anything watching the game.
- **Efficiency:** checking for a win after a move should only examine the row, column, and diagonal that move actually touches, never the whole board.
- **Thread Safety:** two rapid move submissions must never corrupt whose turn it actually is.

---

## 4. Clarifying Questions

1. Should the board size be fixed at 3x3, or configurable to any N by N size?
2. Is a draw simply "board full with no winner," or are there other draw conditions to consider?
3. Do we need to support more than two players, or exactly two, X and O?
4. Should move history be tracked for replay or undo functionality?
5. Do we need built-in support for an AI opponent, or is this strictly a two-human-player design?

---

## 5. Assumptions & Constraints

- The board size is configurable at game creation time, the classic case is 3x3 but the design generalizes to any N.
- Exactly two players alternate turns, in the order they were registered.
- A draw is defined strictly as the board being completely full with no winning line.
- No AI opponent is implemented, both players submit moves through the same makeMove() API.
- Move history persistence is out of scope for the core game loop, a database design is still covered separately.

---

## 6. Core Entities

![](../images/tic-tac-toe/1784893253306-271744186.png)

- **Symbol:** the three possible cell states, EMPTY, X, or O.
- **Board:** the N by N grid, plus the ability to place a mark and check fullness.
- **WinningStrategy:** one specific way of winning (a row, a column, or a diagonal) that can be checked after any move.
- **Player:** a name and an assigned symbol.
- **GameListener:** anything that wants to react to a move, a win, or a draw.
- **TicTacToeGame:** the orchestrator tying turns, moves, win checks and events together.

---

## 7. Relationships Between Entities

![](../images/tic-tac-toe/1784893254892-5272652.png)

- **Composition:** TicTacToeGame composes its Board, the board has no purpose outside the specific game session that owns it.
- **Aggregation:** the game aggregates its list of WinningStrategy instances, the exact same strategies could be reused across a fresh game.
- **Association:** the game is associated with its Player list and any GameListeners, both configurable independently of the game’s own core logic.
- **Realization:** RowWinStrategy, ColumnWinStrategy and DiagonalWinStrategy each realize WinningStrategy; ConsoleGameListener realizes GameListener.

---

## 8. UML Class Diagram

![](../images/tic-tac-toe/1784893267209-331455377.png)

Notice that TicTacToeGame never contains any win-checking logic itself, it simply asks each registered WinningStrategy whether the just-placed move won. This is exactly what section 9 covers next.

---

## 9. Design Patterns Used

Three patterns keep this design efficient, correct, and genuinely extensible.

---

### 9.1 Strategy Pattern

![](../images/tic-tac-toe/1784893256370-299374942.png)

**Why needed:** a win can happen three structurally different ways, a full row, a full column, or a full diagonal, and checking all three naively means rescanning the whole board every single move. **Why best:** each strategy only examines the specific line the last move actually touched, and TicTacToeGame never needs to know the details of how any one check works. **What it solves:** keeps win-checking both efficient (only the relevant line is checked) and independently extensible (a future "both diagonals must match" variant is just one more strategy).

---

### 9.2 Observer Pattern

![](../images/tic-tac-toe/1784893258023-668918598.png)

**Why needed:** a console UI, a web UI, and a scoreboard tracker might all want to react to the same moves and outcomes, without the game itself needing to know any of them exist. **Why best:** new listener types can be added freely with zero changes to TicTacToeGame’s core logic. **What it solves:** keeps event reporting fully decoupled from the actual game rules.

---

### 9.3 Factory Pattern

![](../images/tic-tac-toe/1784893259420-985464944.png)

**Why needed:** creating a Player from raw input (like a symbol typed by a user or read from configuration) needs validation that the symbol is actually X or O. **Why best:** centralizing this check in PlayerFactory means Player itself can trust it always holds a valid symbol. **What it solves:** keeps invalid-symbol handling in exactly one place instead of scattered wherever a Player might be constructed.

---

## 10. Class Design

- **Board:** responsibility is owning the grid and answering placement and fullness questions. Attributes: grid, size. Methods: placeMark(), getCell(), getSize(), isFull().
- **RowWinStrategy / ColumnWinStrategy / DiagonalWinStrategy:** responsibility is checking exactly one line type for a completed win. Methods: checkWin() (each implemented differently).
- **Player:** responsibility is holding a name and a fixed symbol. Attributes: name, symbol.
- **TicTacToeGame:** responsibility is coordinating turns, moves, win detection, and draw detection. Attributes: board, players, currentPlayerIndex, winningStrategies, listeners, gameOver. Methods: makeMove(), addListener().

---

## 11. Interface Design

![](../images/tic-tac-toe/1784893260998-68397436.png)

**WinningStrategy** isolates how a specific line type is checked, letting new win conditions be added without touching TicTacToeGame. **GameListener** isolates reactions to game events, letting any number of independent observers watch the same game.

---

## 12. Sequence Diagrams

Three workflows matter most: a move that does not win, a move that does win, and a move that ends in a draw.

---

### 12.1 A Move With No Win

![](../images/tic-tac-toe/1784893269190-468655608.png)

This is the routine case, the move is validated, placed, listeners are told about it, every strategy is checked, none report a win, and play continues.

---

### 12.2 A Winning Move

![](../images/tic-tac-toe/1784893270968-159371143.png)

Only the strategy relevant to the completed line needs to report true, the moment any one strategy does, the game ends immediately, no further strategies need to be checked.

---

### 12.3 A Draw

![](../images/tic-tac-toe/1784893272674-38010041.png)

A draw is only ever checked after every winning strategy has already reported false, a full board is never itself sufficient to end the game if a winning line exists.

---

## 13. Important Workflows

![](../images/tic-tac-toe/1784893262528-766102691.png)

- **Happy path, plain move:** the move is valid, placed, does not complete a line, and the board is not yet full, so the turn passes to the other player.
- **Happy path, winning move:** the move completes a row, column, or diagonal, the game ends immediately with that player as the winner.
- **Happy path, draw:** the move fills the last empty cell without completing any line, the game ends in a draw.
- **Failure, invalid move:** the requested cell is out of bounds or already occupied, the move is rejected and the board is left completely unchanged.

---

## 14. Public APIs / Methods

- **TicTacToeGame.makeMove(int row, int col):** the single entry point for attempting a move, returns whether the game ended as a result.
- **TicTacToeGame.addListener(GameListener):** registers a new observer for game events.
- **Board.isFull():** the core query draw detection is built on.
- **WinningStrategy.checkWin(Board, row, col, symbol):** the contract every win-checking rule must implement.

---

## 15. Exception Handling

![](../images/tic-tac-toe/1784893264109-378430809.png)

- **Invalid input:** a move with a row or column outside the board’s range is rejected before any grid access is attempted.
- **Resource unavailable:** not directly applicable to the in-memory version, a persisted variant would need to handle a failed save gracefully.
- **Business-rule violation:** PlayerFactory.createPlayer() throws immediately on an unrecognized symbol, rather than silently creating an invalid player.
- **System failure:** a broken game listener throwing an exception should be caught per-listener, not allowed to prevent the move itself from being correctly applied.

---

## 16. Concurrency Considerations

![](../images/tic-tac-toe/1784893265637-52137573.png)

makeMove() reads and writes the shared Board grid and currentPlayerIndex together, if two move requests are processed concurrently, the turn-check and the actual placement can interleave incorrectly, potentially letting both players move out of turn. **The entire makeMove() call must be synchronized** around a single lock, exactly as with the earlier problems in this series.

---

## 17. Extensibility Discussion

- Supporting a larger board (say 5x5 requiring 4 in a row to win) requires only a different WinningStrategy set, zero changes to TicTacToeGame’s core loop.
- Supporting more than two players is mostly already handled by the players list and modulo turn advancement, the main change would be relaxing assumptions about exactly two symbols.
- Adding a ScoreboardListener that tracks win counts across many games is a pure GameListener implementation, no core changes needed.
- Future work: adding an AI opponent would sit as a new "player" that computes its own move and calls makeMove(), the same entry point a human uses.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Board only manages the grid, each WinningStrategy only checks one line type, TicTacToeGame only orchestrates turns.
- **Open/Closed:** new winning conditions and listener types can be added without modifying TicTacToeGame’s existing, already-correct logic.
- **Liskov Substitution:** any WinningStrategy or GameListener implementation can be substituted freely without TicTacToeGame needing to know which one it has.
- **Interface Segregation:** WinningStrategy exposes exactly one method, GameListener exposes exactly the three events it genuinely needs.
- **Dependency Inversion:** TicTacToeGame depends on the WinningStrategy and GameListener abstractions, never on a specific concrete implementation.

---

## 19. Edge Cases

- A move on the very last empty cell that also happens to complete a line: the win must be reported, not a draw, win detection always runs before the fullness check.
- A 1x1 board (a degenerate case): the very first move immediately satisfies every winning strategy simultaneously.
- A player attempting to move twice in a row: rejected implicitly, since makeMove() always uses whichever player currentPlayerIndex currently points to.
- Two diagonal wins completing on the exact same move (only possible at the exact center of an odd-sized board): DiagonalWinStrategy already checks both diagonals independently and reports a win if either matches.

---

## 20. Complexity Analysis

- **Board.placeMark() / getCell():** O(1), direct array indexing.
- **RowWinStrategy / ColumnWinStrategy:** O(N) where N is the board size, scanning exactly one line.
- **DiagonalWinStrategy:** O(N) as well, scanning at most two diagonals of length N.
- **makeMove():** O(N) overall, dominated by the winning strategy checks, never O(N squared) since the whole board is never rescanned.
- **Space:** O(N squared) for the board itself, O(1) additional space per move.

---

## 21. Database Design

![](../images/tic-tac-toe/1784893274118-279399920.png)

Persisting completed games is straightforward: GAME stores the board size and final status, PLAYER links each symbol to a real user, and MOVE records the full move sequence in order, enough to reconstruct and replay any game exactly as it was played.

---

## 22. Improvements & Follow-Up Questions

- How would you generalize this design to require exactly K in a row on a board larger than K by K, like Gomoku?
- How would you add an AI opponent, and where would that decision-making logic plug into this design?
- How would you support undo, letting a player take back their last move?
- How would you test that win detection is correct for every possible winning line on a large N by N board without manually enumerating each one?

---

## Complete Code Implementation

**Symbol and Board:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Board board = new Board(3);
        System.out.println("Board size: " + board.getSize());
        System.out.println("Place X at (0,0): " + board.placeMark(0, 0, Symbol.X));
        System.out.println("Place O at (0,0): " + board.placeMark(0, 0, Symbol.O));
        System.out.println("Place O at (3,1): " + board.placeMark(3, 1, Symbol.O));
        System.out.println("Cell (0,0): " + board.getCell(0, 0));
        System.out.println("Cell (1,1): " + board.getCell(1, 1));
        System.out.println("Board full: " + board.isFull());
    }
}

// The three possible states of any cell on the board
enum Symbol {
    EMPTY, X, O
}

// Owns the grid itself and the two simplest operations on it: place and inspect
class Board {
    private Symbol[][] grid; // the actual N by N grid of cells
    private int size;        // the board's side length, e.g. 3 for classic tic-tac-toe

    Board(int size) {
        this.size = size;              // remember how big this board is
        grid = new Symbol[size][size]; // allocate the grid
        for (int r = 0; r < size; r++) {       // walk every row
            for (int c = 0; c < size; c++) {   // walk every column in that row
                grid[r][c] = Symbol.EMPTY;     // every cell starts empty
            }
        }
    }

    // Attempts to place a symbol at (row, col). Returns false if the move is illegal
    boolean placeMark(int row, int col, Symbol symbol) {
        if (row < 0 || row >= size || col < 0 || col >= size) {
            return false; // the requested cell is not even on the board
        }
        if (grid[row][col] != Symbol.EMPTY) {
            return false; // the cell is already taken, cannot overwrite it
        }
        grid[row][col] = symbol; // both checks passed, the move is legal
        return true;
    }

    Symbol getCell(int row, int col) {
        return grid[row][col]; // simple read access, used heavily by WinningStrategy
    }

    int getSize() {
        return size; // simple accessor
    }

    // True only once every single cell has a symbol on it
    boolean isFull() {
        for (int r = 0; r < size; r++) {
            for (int c = 0; c < size; c++) {
                if (grid[r][c] == Symbol.EMPTY) {
                    return false; // found at least one open cell, board is not full
                }
            }
        }
        return true; // scanned everything, nothing was empty
    }
}
```

**python**

```python
from enum import Enum


# The three possible states of any cell on the board
class Symbol(Enum):
    EMPTY = "EMPTY"
    X = "X"
    O = "O"


# Owns the grid itself and the two simplest operations on it: place and inspect
class Board:
    def __init__(self, size):
        self.size = size  # the board's side length, e.g. 3 for classic tic-tac-toe
        # build an N by N grid, every cell starts empty
        self.grid = [[Symbol.EMPTY for _ in range(size)] for _ in range(size)]

    def place_mark(self, row, col, symbol):
        # Attempts to place a symbol at (row, col). Returns False if the move is illegal
        if row < 0 or row >= self.size or col < 0 or col >= self.size:
            return False  # the requested cell is not even on the board
        if self.grid[row][col] != Symbol.EMPTY:
            return False  # the cell is already taken, cannot overwrite it
        self.grid[row][col] = symbol  # both checks passed, the move is legal
        return True

    def get_cell(self, row, col):
        return self.grid[row][col]  # simple read access, used heavily by WinningStrategy

    def get_size(self):
        return self.size  # simple accessor

    def is_full(self):
        # True only once every single cell has a symbol on it
        for r in range(self.size):
            for c in range(self.size):
                if self.grid[r][c] == Symbol.EMPTY:
                    return False  # found at least one open cell, board is not full
        return True  # scanned everything, nothing was empty


def tf(value):
    return "true" if value else "false"


def main():
    board = Board(3)
    print(f"Board size: {board.get_size()}")
    print(f"Place X at (0,0): {tf(board.place_mark(0, 0, Symbol.X))}")
    print(f"Place O at (0,0): {tf(board.place_mark(0, 0, Symbol.O))}")
    print(f"Place O at (3,1): {tf(board.place_mark(3, 1, Symbol.O))}")
    print(f"Cell (0,0): {board.get_cell(0, 0).value}")
    print(f"Cell (1,1): {board.get_cell(1, 1).value}")
    print(f"Board full: {tf(board.is_full())}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
using namespace std;

// The three possible states of any cell on the board
enum class Symbol { EMPTY, X, O };

// Turns a Symbol into readable text, since C++ enums have no built-in name
inline string symbolName(Symbol s) {
    switch (s) {
        case Symbol::EMPTY: return "EMPTY";
        case Symbol::X: return "X";
        case Symbol::O: return "O";
    }
    return "";
}

// Owns the grid itself and the two simplest operations on it: place and inspect
class Board {
private:
    vector<vector<Symbol>> grid; // the actual N by N grid of cells
    int size;                    // the board's side length, e.g. 3 for classic tic-tac-toe

public:
    Board(int size) : size(size) {
        // build an N by N grid, every cell starts empty
        grid = vector<vector<Symbol>>(size, vector<Symbol>(size, Symbol::EMPTY));
    }

    // Attempts to place a symbol at (row, col). Returns false if the move is illegal
    bool placeMark(int row, int col, Symbol symbol) {
        if (row < 0 || row >= size || col < 0 || col >= size) {
            return false; // the requested cell is not even on the board
        }
        if (grid[row][col] != Symbol::EMPTY) {
            return false; // the cell is already taken, cannot overwrite it
        }
        grid[row][col] = symbol; // both checks passed, the move is legal
        return true;
    }

    Symbol getCell(int row, int col) {
        return grid[row][col]; // simple read access, used heavily by WinningStrategy
    }

    int getSize() {
        return size; // simple accessor
    }

    // True only once every single cell has a symbol on it
    bool isFull() {
        for (int r = 0; r < size; r++) {
            for (int c = 0; c < size; c++) {
                if (grid[r][c] == Symbol::EMPTY) {
                    return false; // found at least one open cell, board is not full
                }
            }
        }
        return true; // scanned everything, nothing was empty
    }
};

int main() {
    Board board(3);
    cout << "Board size: " << board.getSize() << endl;
    cout << "Place X at (0,0): " << (board.placeMark(0, 0, Symbol::X) ? "true" : "false") << endl;
    cout << "Place O at (0,0): " << (board.placeMark(0, 0, Symbol::O) ? "true" : "false") << endl;
    cout << "Place O at (3,1): " << (board.placeMark(3, 1, Symbol::O) ? "true" : "false") << endl;
    cout << "Cell (0,0): " << symbolName(board.getCell(0, 0)) << endl;
    cout << "Cell (1,1): " << symbolName(board.getCell(1, 1)) << endl;
    cout << "Board full: " << (board.isFull() ? "true" : "false") << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static string Text(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main(string[] args)
    {
        Board board = new Board(3);
        Console.WriteLine("Board size: " + board.GetSize());
        Console.WriteLine("Place X at (0,0): " + Text(board.PlaceMark(0, 0, Symbol.X)));
        Console.WriteLine("Place O at (0,0): " + Text(board.PlaceMark(0, 0, Symbol.O)));
        Console.WriteLine("Place O at (3,1): " + Text(board.PlaceMark(3, 1, Symbol.O)));
        Console.WriteLine("Cell (0,0): " + board.GetCell(0, 0));
        Console.WriteLine("Cell (1,1): " + board.GetCell(1, 1));
        Console.WriteLine("Board full: " + Text(board.IsFull()));
    }
}

enum Symbol
{
    EMPTY,
    X,
    O
}

class Board
{
    private Symbol[,] grid;
    private int size;

    public Board(int size)
    {
        this.size = size;
        grid = new Symbol[size, size];
        for (int r = 0; r < size; r++)
        {
            for (int c = 0; c < size; c++)
            {
                grid[r, c] = Symbol.EMPTY;
            }
        }
    }

    public bool PlaceMark(int row, int col, Symbol symbol)
    {
        if (row < 0 || row >= size || col < 0 || col >= size)
        {
            return false;
        }
        if (grid[row, col] != Symbol.EMPTY)
        {
            return false;
        }
        grid[row, col] = symbol;
        return true;
    }

    public Symbol GetCell(int row, int col)
    {
        return grid[row, col];
    }

    public int GetSize()
    {
        return size;
    }

    public bool IsFull()
    {
        for (int r = 0; r < size; r++)
        {
            for (int c = 0; c < size; c++)
            {
                if (grid[r, c] == Symbol.EMPTY)
                {
                    return false;
                }
            }
        }
        return true;
    }
}
```

**go**

```go
package main

import "fmt"

type Symbol int

const (
	Empty Symbol = iota
	X
	O
)

func (s Symbol) String() string {
	switch s {
	case X:
		return "X"
	case O:
		return "O"
	}
	return "EMPTY"
}

type Board struct {
	grid [][]Symbol
	size int
}

func NewBoard(size int) *Board {
	grid := make([][]Symbol, size)
	for r := 0; r < size; r++ {
		grid[r] = make([]Symbol, size)
		for c := 0; c < size; c++ {
			grid[r][c] = Empty
		}
	}
	return &Board{grid: grid, size: size}
}

func (b *Board) PlaceMark(row, col int, symbol Symbol) bool {
	if row < 0 || row >= b.size || col < 0 || col >= b.size {
		return false
	}
	if b.grid[row][col] != Empty {
		return false
	}
	b.grid[row][col] = symbol
	return true
}

func (b *Board) GetCell(row, col int) Symbol {
	return b.grid[row][col]
}

func (b *Board) GetSize() int {
	return b.size
}

func (b *Board) IsFull() bool {
	for r := 0; r < b.size; r++ {
		for c := 0; c < b.size; c++ {
			if b.grid[r][c] == Empty {
				return false
			}
		}
	}
	return true
}

func main() {
	board := NewBoard(3)
	fmt.Printf("Board size: %d\n", board.GetSize())
	fmt.Printf("Place X at (0,0): %t\n", board.PlaceMark(0, 0, X))
	fmt.Printf("Place O at (0,0): %t\n", board.PlaceMark(0, 0, O))
	fmt.Printf("Place O at (3,1): %t\n", board.PlaceMark(3, 1, O))
	fmt.Printf("Cell (0,0): %s\n", board.GetCell(0, 0))
	fmt.Printf("Cell (1,1): %s\n", board.GetCell(1, 1))
	fmt.Printf("Board full: %t\n", board.IsFull())
}
```

**WinningStrategy, RowWinStrategy, ColumnWinStrategy and DiagonalWinStrategy:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Board board = new Board(3);
        board.placeMark(0, 0, Symbol.X);
        board.placeMark(1, 1, Symbol.X);
        board.placeMark(2, 2, Symbol.X);
        board.placeMark(0, 2, Symbol.O);
        board.placeMark(1, 2, Symbol.O);

        WinningStrategy rowCheck = new RowWinStrategy();
        WinningStrategy columnCheck = new ColumnWinStrategy();
        WinningStrategy diagonalCheck = new DiagonalWinStrategy();

        System.out.println("Row win for X after (2,2): " + rowCheck.checkWin(board, 2, 2, Symbol.X));
        System.out.println("Column win for X after (2,2): " + columnCheck.checkWin(board, 2, 2, Symbol.X));
        System.out.println("Diagonal win for X after (2,2): " + diagonalCheck.checkWin(board, 2, 2, Symbol.X));
        System.out.println("Column win for O after (1,2): " + columnCheck.checkWin(board, 1, 2, Symbol.O));
        System.out.println("Diagonal win for O after (1,2): " + diagonalCheck.checkWin(board, 1, 2, Symbol.O));
    }
}

// Strategy pattern: each way of winning gets its own independent checker.
// TicTacToeGame just asks every strategy "did this exact move win?" after each move
interface WinningStrategy {
    boolean checkWin(Board board, int row, int col, Symbol symbol);
}

// Checks whether the ENTIRE row the last move was placed in is all one symbol
class RowWinStrategy implements WinningStrategy {
    @Override
    public boolean checkWin(Board board, int row, int col, Symbol symbol) {
        for (int c = 0; c < board.getSize(); c++) { // walk every column in this row
            if (board.getCell(row, c) != symbol) {
                return false; // found a cell that breaks the row, no win here
            }
        }
        return true; // every cell in the row matched, this row is a win
    }
}

// Checks whether the ENTIRE column the last move was placed in is all one symbol
class ColumnWinStrategy implements WinningStrategy {
    @Override
    public boolean checkWin(Board board, int row, int col, Symbol symbol) {
        for (int r = 0; r < board.getSize(); r++) { // walk every row in this column
            if (board.getCell(r, col) != symbol) {
                return false; // found a cell that breaks the column, no win here
            }
        }
        return true; // every cell in the column matched, this column is a win
    }
}

// Checks the main diagonal (top-left to bottom-right) and the anti-diagonal
// (top-right to bottom-left), but only the one(s) the last move actually sits on
class DiagonalWinStrategy implements WinningStrategy {
    @Override
    public boolean checkWin(Board board, int row, int col, Symbol symbol) {
        int size = board.getSize();
        boolean onMainDiagonal = (row == col);              // true if this cell is on the main diagonal
        boolean onAntiDiagonal = (row + col == size-1);      // true if this cell is on the anti-diagonal

        if (!onMainDiagonal && !onAntiDiagonal) {
            return false; // this move is not on either diagonal, cannot be a diagonal win
        }

        boolean mainWin = onMainDiagonal; // only bother checking if we are actually on it
        if (onMainDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, i) != symbol) {
                    mainWin = false; // this diagonal is broken somewhere
                    break;
                }
            }
        }

        boolean antiWin = onAntiDiagonal; // only bother checking if we are actually on it
        if (onAntiDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, size-1-i) != symbol) {
                    antiWin = false; // this diagonal is broken somewhere
                    break;
                }
            }
        }

        return mainWin || antiWin; // a win on EITHER diagonal counts
    }
}

enum Symbol {
    EMPTY, X, O
}

class Board {
    private Symbol[][] grid;
    private int size;

    Board(int size) {
        this.size = size;
        grid = new Symbol[size][size];
        for (int r = 0; r < size; r++) {
            for (int c = 0; c < size; c++) {
                grid[r][c] = Symbol.EMPTY;
            }
        }
    }

    boolean placeMark(int row, int col, Symbol symbol) {
        if (row < 0 || row >= size || col < 0 || col >= size) {
            return false;
        }
        if (grid[row][col] != Symbol.EMPTY) {
            return false;
        }
        grid[row][col] = symbol;
        return true;
    }

    Symbol getCell(int row, int col) {
        return grid[row][col];
    }

    int getSize() {
        return size;
    }

    boolean isFull() {
        for (int r = 0; r < size; r++) {
            for (int c = 0; c < size; c++) {
                if (grid[r][c] == Symbol.EMPTY) return false;
            }
        }
        return true;
    }
}
```

**python**

```python
from enum import Enum


class Symbol(Enum):
    EMPTY = "EMPTY"
    X = "X"
    O = "O"


class Board:
    def __init__(self, size):
        self.size = size
        self.grid = [[Symbol.EMPTY for _ in range(size)] for _ in range(size)]

    def place_mark(self, row, col, symbol):
        if row < 0 or row >= self.size or col < 0 or col >= self.size:
            return False
        if self.grid[row][col] != Symbol.EMPTY:
            return False
        self.grid[row][col] = symbol
        return True

    def get_cell(self, row, col):
        return self.grid[row][col]

    def get_size(self):
        return self.size

    def is_full(self):
        for r in range(self.size):
            for c in range(self.size):
                if self.grid[r][c] == Symbol.EMPTY:
                    return False
        return True


# Strategy pattern: each way of winning gets its own independent checker.
# TicTacToeGame just asks every strategy "did this exact move win?" after each move
class WinningStrategy:
    def check_win(self, board, row, col, symbol):
        raise NotImplementedError


# Checks whether the ENTIRE row the last move was placed in is all one symbol
class RowWinStrategy(WinningStrategy):
    def check_win(self, board, row, col, symbol):
        for c in range(board.get_size()):  # walk every column in this row
            if board.get_cell(row, c) != symbol:
                return False  # found a cell that breaks the row, no win here
        return True  # every cell in the row matched, this row is a win


# Checks whether the ENTIRE column the last move was placed in is all one symbol
class ColumnWinStrategy(WinningStrategy):
    def check_win(self, board, row, col, symbol):
        for r in range(board.get_size()):  # walk every row in this column
            if board.get_cell(r, col) != symbol:
                return False  # found a cell that breaks the column, no win here
        return True  # every cell in the column matched, this column is a win


# Checks the main diagonal (top-left to bottom-right) and the anti-diagonal
# (top-right to bottom-left), but only the one(s) the last move actually sits on
class DiagonalWinStrategy(WinningStrategy):
    def check_win(self, board, row, col, symbol):
        size = board.get_size()
        on_main_diagonal = (row == col)             # true if this cell is on the main diagonal
        on_anti_diagonal = (row + col == size-1)     # true if this cell is on the anti-diagonal

        if not on_main_diagonal and not on_anti_diagonal:
            return False  # this move is not on either diagonal, cannot be a diagonal win

        main_win = on_main_diagonal  # only bother checking if we are actually on it
        if on_main_diagonal:
            for i in range(size):
                if board.get_cell(i, i) != symbol:
                    main_win = False  # this diagonal is broken somewhere
                    break

        anti_win = on_anti_diagonal  # only bother checking if we are actually on it
        if on_anti_diagonal:
            for i in range(size):
                if board.get_cell(i, size-1-i) != symbol:
                    anti_win = False  # this diagonal is broken somewhere
                    break

        return main_win or anti_win  # a win on EITHER diagonal counts


def tf(value):
    return "true" if value else "false"


def main():
    board = Board(3)
    board.place_mark(0, 0, Symbol.X)
    board.place_mark(1, 1, Symbol.X)
    board.place_mark(2, 2, Symbol.X)
    board.place_mark(0, 2, Symbol.O)
    board.place_mark(1, 2, Symbol.O)

    row_check = RowWinStrategy()
    column_check = ColumnWinStrategy()
    diagonal_check = DiagonalWinStrategy()

    print(f"Row win for X after (2,2): {tf(row_check.check_win(board, 2, 2, Symbol.X))}")
    print(f"Column win for X after (2,2): {tf(column_check.check_win(board, 2, 2, Symbol.X))}")
    print(f"Diagonal win for X after (2,2): {tf(diagonal_check.check_win(board, 2, 2, Symbol.X))}")
    print(f"Column win for O after (1,2): {tf(column_check.check_win(board, 1, 2, Symbol.O))}")
    print(f"Diagonal win for O after (1,2): {tf(diagonal_check.check_win(board, 1, 2, Symbol.O))}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <stdexcept>
using namespace std;

enum class Symbol { EMPTY, X, O };
string symbolName(Symbol s) {
    switch (s) {
        case Symbol::EMPTY: return "EMPTY";
        case Symbol::X: return "X";
        case Symbol::O: return "O";
    }
    return "";
}

class Board {
private:
    vector<vector<Symbol>> grid;
    int size;

public:
    Board(int size) : size(size) {
        grid = vector<vector<Symbol>>(size, vector<Symbol>(size, Symbol::EMPTY));
    }

    bool placeMark(int row, int col, Symbol symbol) {
        if (row < 0 || row >= size || col < 0 || col >= size) return false;
        if (grid[row][col] != Symbol::EMPTY) return false;
        grid[row][col] = symbol;
        return true;
    }

    Symbol getCell(int row, int col) {
        return grid[row][col];
    }

    int getSize() {
        return size;
    }

    bool isFull() {
        for (int r = 0; r < size; r++) {
            for (int c = 0; c < size; c++) {
                if (grid[r][c] == Symbol::EMPTY) return false;
            }
        }
        return true;
    }
};

// Strategy pattern: each way of winning gets its own independent checker.
// TicTacToeGame just asks every strategy "did this exact move win?" after each move
class WinningStrategy {
public:
    virtual bool checkWin(Board& board, int row, int col, Symbol symbol) = 0;
    virtual ~WinningStrategy() {}
};

// Checks whether the ENTIRE row the last move was placed in is all one symbol
class RowWinStrategy : public WinningStrategy {
public:
    bool checkWin(Board& board, int row, int col, Symbol symbol) override {
        for (int c = 0; c < board.getSize(); c++) { // walk every column in this row
            if (board.getCell(row, c) != symbol) {
                return false; // found a cell that breaks the row, no win here
            }
        }
        return true; // every cell in the row matched, this row is a win
    }
};

// Checks whether the ENTIRE column the last move was placed in is all one symbol
class ColumnWinStrategy : public WinningStrategy {
public:
    bool checkWin(Board& board, int row, int col, Symbol symbol) override {
        for (int r = 0; r < board.getSize(); r++) { // walk every row in this column
            if (board.getCell(r, col) != symbol) {
                return false; // found a cell that breaks the column, no win here
            }
        }
        return true; // every cell in the column matched, this column is a win
    }
};

// Checks the main diagonal (top-left to bottom-right) and the anti-diagonal
// (top-right to bottom-left), but only the one(s) the last move actually sits on
class DiagonalWinStrategy : public WinningStrategy {
public:
    bool checkWin(Board& board, int row, int col, Symbol symbol) override {
        int size = board.getSize();
        bool onMainDiagonal = (row == col);            // true if this cell is on the main diagonal
        bool onAntiDiagonal = (row + col == size-1);    // true if this cell is on the anti-diagonal

        if (!onMainDiagonal && !onAntiDiagonal) {
            return false; // this move is not on either diagonal, cannot be a diagonal win
        }

        bool mainWin = onMainDiagonal; // only bother checking if we are actually on it
        if (onMainDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, i) != symbol) {
                    mainWin = false; // this diagonal is broken somewhere
                    break;
                }
            }
        }

        bool antiWin = onAntiDiagonal; // only bother checking if we are actually on it
        if (onAntiDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, size-1-i) != symbol) {
                    antiWin = false; // this diagonal is broken somewhere
                    break;
                }
            }
        }

        return mainWin || antiWin; // a win on EITHER diagonal counts
    }
};

int main() {
    Board board(3);
    board.placeMark(0, 0, Symbol::X);
    board.placeMark(1, 1, Symbol::X);
    board.placeMark(2, 2, Symbol::X);
    board.placeMark(0, 2, Symbol::O);
    board.placeMark(1, 2, Symbol::O);

    RowWinStrategy rowCheck;
    ColumnWinStrategy columnCheck;
    DiagonalWinStrategy diagonalCheck;

    cout << "Row win for X after (2,2): " << (rowCheck.checkWin(board, 2, 2, Symbol::X) ? "true" : "false") << endl;
    cout << "Column win for X after (2,2): " << (columnCheck.checkWin(board, 2, 2, Symbol::X) ? "true" : "false") << endl;
    cout << "Diagonal win for X after (2,2): " << (diagonalCheck.checkWin(board, 2, 2, Symbol::X) ? "true" : "false") << endl;
    cout << "Column win for O after (1,2): " << (columnCheck.checkWin(board, 1, 2, Symbol::O) ? "true" : "false") << endl;
    cout << "Diagonal win for O after (1,2): " << (diagonalCheck.checkWin(board, 1, 2, Symbol::O) ? "true" : "false") << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static string Text(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main(string[] args)
    {
        Board board = new Board(3);
        board.PlaceMark(0, 0, Symbol.X);
        board.PlaceMark(1, 1, Symbol.X);
        board.PlaceMark(2, 2, Symbol.X);
        board.PlaceMark(0, 2, Symbol.O);
        board.PlaceMark(1, 2, Symbol.O);

        WinningStrategy rowCheck = new RowWinStrategy();
        WinningStrategy columnCheck = new ColumnWinStrategy();
        WinningStrategy diagonalCheck = new DiagonalWinStrategy();

        Console.WriteLine("Row win for X after (2,2): " + Text(rowCheck.CheckWin(board, 2, 2, Symbol.X)));
        Console.WriteLine("Column win for X after (2,2): " + Text(columnCheck.CheckWin(board, 2, 2, Symbol.X)));
        Console.WriteLine("Diagonal win for X after (2,2): " + Text(diagonalCheck.CheckWin(board, 2, 2, Symbol.X)));
        Console.WriteLine("Column win for O after (1,2): " + Text(columnCheck.CheckWin(board, 1, 2, Symbol.O)));
        Console.WriteLine("Diagonal win for O after (1,2): " + Text(diagonalCheck.CheckWin(board, 1, 2, Symbol.O)));
    }
}

enum Symbol
{
    EMPTY,
    X,
    O
}

class Board
{
    private Symbol[,] grid;
    private int size;

    public Board(int size)
    {
        this.size = size;
        grid = new Symbol[size, size];
        for (int r = 0; r < size; r++)
        {
            for (int c = 0; c < size; c++)
            {
                grid[r, c] = Symbol.EMPTY;
            }
        }
    }

    public bool PlaceMark(int row, int col, Symbol symbol)
    {
        if (row < 0 || row >= size || col < 0 || col >= size)
        {
            return false;
        }
        if (grid[row, col] != Symbol.EMPTY)
        {
            return false;
        }
        grid[row, col] = symbol;
        return true;
    }

    public Symbol GetCell(int row, int col)
    {
        return grid[row, col];
    }

    public int GetSize()
    {
        return size;
    }

    public bool IsFull()
    {
        for (int r = 0; r < size; r++)
        {
            for (int c = 0; c < size; c++)
            {
                if (grid[r, c] == Symbol.EMPTY)
                {
                    return false;
                }
            }
        }
        return true;
    }
}

interface WinningStrategy
{
    bool CheckWin(Board board, int row, int col, Symbol symbol);
}

class RowWinStrategy : WinningStrategy
{
    public bool CheckWin(Board board, int row, int col, Symbol symbol)
    {
        for (int c = 0; c < board.GetSize(); c++)
        {
            if (board.GetCell(row, c) != symbol)
            {
                return false;
            }
        }
        return true;
    }
}

class ColumnWinStrategy : WinningStrategy
{
    public bool CheckWin(Board board, int row, int col, Symbol symbol)
    {
        for (int r = 0; r < board.GetSize(); r++)
        {
            if (board.GetCell(r, col) != symbol)
            {
                return false;
            }
        }
        return true;
    }
}

class DiagonalWinStrategy : WinningStrategy
{
    public bool CheckWin(Board board, int row, int col, Symbol symbol)
    {
        int size = board.GetSize();
        bool onMainDiagonal = (row == col);
        bool onAntiDiagonal = (row + col == size - 1);

        if (!onMainDiagonal && !onAntiDiagonal)
        {
            return false;
        }

        bool mainWin = onMainDiagonal;
        if (onMainDiagonal)
        {
            for (int i = 0; i < size; i++)
            {
                if (board.GetCell(i, i) != symbol)
                {
                    mainWin = false;
                    break;
                }
            }
        }

        bool antiWin = onAntiDiagonal;
        if (onAntiDiagonal)
        {
            for (int i = 0; i < size; i++)
            {
                if (board.GetCell(i, size - 1 - i) != symbol)
                {
                    antiWin = false;
                    break;
                }
            }
        }

        return mainWin || antiWin;
    }
}
```

**go**

```go
package main

import "fmt"

type Symbol int

const (
	Empty Symbol = iota
	X
	O
)

func (s Symbol) String() string {
	switch s {
	case X:
		return "X"
	case O:
		return "O"
	}
	return "EMPTY"
}

type Board struct {
	grid [][]Symbol
	size int
}

func NewBoard(size int) *Board {
	grid := make([][]Symbol, size)
	for r := 0; r < size; r++ {
		grid[r] = make([]Symbol, size)
		for c := 0; c < size; c++ {
			grid[r][c] = Empty
		}
	}
	return &Board{grid: grid, size: size}
}

func (b *Board) PlaceMark(row, col int, symbol Symbol) bool {
	if row < 0 || row >= b.size || col < 0 || col >= b.size {
		return false
	}
	if b.grid[row][col] != Empty {
		return false
	}
	b.grid[row][col] = symbol
	return true
}

func (b *Board) GetCell(row, col int) Symbol {
	return b.grid[row][col]
}

func (b *Board) GetSize() int {
	return b.size
}

func (b *Board) IsFull() bool {
	for r := 0; r < b.size; r++ {
		for c := 0; c < b.size; c++ {
			if b.grid[r][c] == Empty {
				return false
			}
		}
	}
	return true
}

type WinningStrategy interface {
	CheckWin(board *Board, row, col int, symbol Symbol) bool
}

type RowWinStrategy struct{}

func (RowWinStrategy) CheckWin(board *Board, row, col int, symbol Symbol) bool {
	for c := 0; c < board.GetSize(); c++ {
		if board.GetCell(row, c) != symbol {
			return false
		}
	}
	return true
}

type ColumnWinStrategy struct{}

func (ColumnWinStrategy) CheckWin(board *Board, row, col int, symbol Symbol) bool {
	for r := 0; r < board.GetSize(); r++ {
		if board.GetCell(r, col) != symbol {
			return false
		}
	}
	return true
}

type DiagonalWinStrategy struct{}

func (DiagonalWinStrategy) CheckWin(board *Board, row, col int, symbol Symbol) bool {
	size := board.GetSize()
	onMainDiagonal := row == col
	onAntiDiagonal := row+col == size-1

	if !onMainDiagonal && !onAntiDiagonal {
		return false
	}

	mainWin := onMainDiagonal
	if onMainDiagonal {
		for i := 0; i < size; i++ {
			if board.GetCell(i, i) != symbol {
				mainWin = false
				break
			}
		}
	}

	antiWin := onAntiDiagonal
	if onAntiDiagonal {
		for i := 0; i < size; i++ {
			if board.GetCell(i, size-1-i) != symbol {
				antiWin = false
				break
			}
		}
	}

	return mainWin || antiWin
}

func main() {
	board := NewBoard(3)
	board.PlaceMark(0, 0, X)
	board.PlaceMark(1, 1, X)
	board.PlaceMark(2, 2, X)
	board.PlaceMark(0, 2, O)
	board.PlaceMark(1, 2, O)

	var rowCheck WinningStrategy = RowWinStrategy{}
	var columnCheck WinningStrategy = ColumnWinStrategy{}
	var diagonalCheck WinningStrategy = DiagonalWinStrategy{}

	fmt.Printf("Row win for X after (2,2): %t\n", rowCheck.CheckWin(board, 2, 2, X))
	fmt.Printf("Column win for X after (2,2): %t\n", columnCheck.CheckWin(board, 2, 2, X))
	fmt.Printf("Diagonal win for X after (2,2): %t\n", diagonalCheck.CheckWin(board, 2, 2, X))
	fmt.Printf("Column win for O after (1,2): %t\n", columnCheck.CheckWin(board, 1, 2, O))
	fmt.Printf("Diagonal win for O after (1,2): %t\n", diagonalCheck.CheckWin(board, 1, 2, O))
}
```

**Player, PlayerFactory, GameListener and ConsoleGameListener:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Player alice = PlayerFactory.createPlayer("Alice", "X");
        Player bob = PlayerFactory.createPlayer("Bob", "O");
        System.out.println(alice.getName() + " plays " + alice.getSymbol());
        System.out.println(bob.getName() + " plays " + bob.getSymbol());

        try {
            PlayerFactory.createPlayer("Carol", "Z");
        } catch (IllegalArgumentException e) {
            System.out.println("Rejected: " + e.getMessage());
        }

        GameListener listener = new ConsoleGameListener();
        listener.onMoveMade(alice, 1, 1);
        listener.onMoveMade(bob, 0, 0);
        listener.onGameWon(alice);
        listener.onGameDraw();
    }
}

// Plain data holder: a player's name and symbol never change once created
class Player {
    private String name;    // this player's display name
    private Symbol symbol;  // this player's mark, X or O

    Player(String name, Symbol symbol) {
        this.name = name;     // store the given name
        this.symbol = symbol; // store the given symbol
    }

    String getName() {
        return name; // simple accessor
    }

    Symbol getSymbol() {
        return symbol; // simple accessor
    }
}

// Factory pattern: turns a plain text symbol into the correct Player,
// centralizing validation of what symbols are actually allowed
class PlayerFactory {
    static Player createPlayer(String name, String symbolText) {
        Symbol symbol;
        if (symbolText.equals("X")) {
            symbol = Symbol.X; // recognized as X
        } else if (symbolText.equals("O")) {
            symbol = Symbol.O; // recognized as O
        } else {
            throw new IllegalArgumentException("Unknown symbol: " + symbolText); // anything else is invalid
        }
        return new Player(name, symbol); // only reachable with a valid symbol
    }
}

// Observer pattern: anything that wants to react to game events implements this
interface GameListener {
    void onMoveMade(Player player, int row, int col);
    void onGameWon(Player player);
    void onGameDraw();
}

// One concrete listener: simply prints every event to the console
class ConsoleGameListener implements GameListener {
    @Override
    public void onMoveMade(Player player, int row, int col) {
        // report exactly who moved, their symbol, and where they placed it
        System.out.println(player.getName() + " placed " + player.getSymbol() + " at (" + row + "," + col + ")");
    }

    @Override
    public void onGameWon(Player player) {
        System.out.println(player.getName() + " wins!"); // announce the winner
    }

    @Override
    public void onGameDraw() {
        System.out.println("Game ended in a draw"); // announce a full board with no winner
    }
}

enum Symbol {
    EMPTY, X, O
}
```

**python**

```python
from enum import Enum


class Symbol(Enum):
    EMPTY = "EMPTY"
    X = "X"
    O = "O"


# Plain data holder: a player's name and symbol never change once created
class Player:
    def __init__(self, name, symbol):
        self.name = name      # this player's display name
        self.symbol = symbol  # this player's mark, X or O


# Factory pattern: turns a plain text symbol into the correct Player,
# centralizing validation of what symbols are actually allowed
class PlayerFactory:
    @staticmethod
    def create_player(name, symbol_text):
        if symbol_text == "X":
            symbol = Symbol.X  # recognized as X
        elif symbol_text == "O":
            symbol = Symbol.O  # recognized as O
        else:
            raise ValueError(f"Unknown symbol: {symbol_text}")  # anything else is invalid
        return Player(name, symbol)  # only reachable with a valid symbol


# Observer pattern: anything that wants to react to game events implements this
class GameListener:
    def on_move_made(self, player, row, col):
        raise NotImplementedError

    def on_game_won(self, player):
        raise NotImplementedError

    def on_game_draw(self):
        raise NotImplementedError


# One concrete listener: simply prints every event to the console
class ConsoleGameListener(GameListener):
    def on_move_made(self, player, row, col):
        # report exactly who moved, their symbol, and where they placed it
        print(f"{player.name} placed {player.symbol.value} at ({row},{col})")

    def on_game_won(self, player):
        print(f"{player.name} wins!")  # announce the winner

    def on_game_draw(self):
        print("Game ended in a draw")  # announce a full board with no winner


def main():
    alice = PlayerFactory.create_player("Alice", "X")
    bob = PlayerFactory.create_player("Bob", "O")
    print(f"{alice.name} plays {alice.symbol.value}")
    print(f"{bob.name} plays {bob.symbol.value}")

    try:
        PlayerFactory.create_player("Carol", "Z")
    except ValueError as e:
        print(f"Rejected: {e}")

    listener = ConsoleGameListener()
    listener.on_move_made(alice, 1, 1)
    listener.on_move_made(bob, 0, 0)
    listener.on_game_won(alice)
    listener.on_game_draw()


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <stdexcept>
using namespace std;

enum class Symbol { EMPTY, X, O };
string symbolName(Symbol s) {
    switch (s) {
        case Symbol::EMPTY: return "EMPTY";
        case Symbol::X: return "X";
        case Symbol::O: return "O";
    }
    return "";
}

// Plain data holder: a player's name and symbol never change once created
class Player {
public:
    string name;  // this player's display name
    Symbol symbol; // this player's mark, X or O

    Player(string name, Symbol symbol) : name(name), symbol(symbol) {}
};

// Factory pattern: turns a plain text symbol into the correct Player,
// centralizing validation of what symbols are actually allowed
class PlayerFactory {
public:
    static Player createPlayer(string name, string symbolText) {
        Symbol symbol;
        if (symbolText == "X") {
            symbol = Symbol::X; // recognized as X
        } else if (symbolText == "O") {
            symbol = Symbol::O; // recognized as O
        } else {
            throw invalid_argument("Unknown symbol: " + symbolText); // anything else is invalid
        }
        return Player(name, symbol); // only reachable with a valid symbol
    }
};

// Observer pattern: anything that wants to react to game events implements this
class GameListener {
public:
    virtual void onMoveMade(Player& player, int row, int col) = 0;
    virtual void onGameWon(Player& player) = 0;
    virtual void onGameDraw() = 0;
    virtual ~GameListener() {}
};

// One concrete listener: simply prints every event to the console
class ConsoleGameListener : public GameListener {
public:
    void onMoveMade(Player& player, int row, int col) override {
        // report exactly who moved, their symbol, and where they placed it
        cout << player.name << " placed " << symbolName(player.symbol) << " at (" << row << "," << col << ")" << endl;
    }

    void onGameWon(Player& player) override {
        cout << player.name << " wins!" << endl; // announce the winner
    }

    void onGameDraw() override {
        cout << "Game ended in a draw" << endl; // announce a full board with no winner
    }
};

int main() {
    Player alice = PlayerFactory::createPlayer("Alice", "X");
    Player bob = PlayerFactory::createPlayer("Bob", "O");
    cout << alice.name << " plays " << symbolName(alice.symbol) << endl;
    cout << bob.name << " plays " << symbolName(bob.symbol) << endl;

    try {
        PlayerFactory::createPlayer("Carol", "Z");
    } catch (const invalid_argument& e) {
        cout << "Rejected: " << e.what() << endl;
    }

    ConsoleGameListener console;
    GameListener& listener = console;
    listener.onMoveMade(alice, 1, 1);
    listener.onMoveMade(bob, 0, 0);
    listener.onGameWon(alice);
    listener.onGameDraw();
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        Player alice = PlayerFactory.CreatePlayer("Alice", "X");
        Player bob = PlayerFactory.CreatePlayer("Bob", "O");
        Console.WriteLine(alice.GetName() + " plays " + alice.GetSymbol());
        Console.WriteLine(bob.GetName() + " plays " + bob.GetSymbol());

        try
        {
            PlayerFactory.CreatePlayer("Carol", "Z");
        }
        catch (ArgumentException e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }

        GameListener listener = new ConsoleGameListener();
        listener.OnMoveMade(alice, 1, 1);
        listener.OnMoveMade(bob, 0, 0);
        listener.OnGameWon(alice);
        listener.OnGameDraw();
    }
}

enum Symbol
{
    EMPTY,
    X,
    O
}

class Player
{
    private string name;
    private Symbol symbol;

    public Player(string name, Symbol symbol)
    {
        this.name = name;
        this.symbol = symbol;
    }

    public string GetName()
    {
        return name;
    }

    public Symbol GetSymbol()
    {
        return symbol;
    }
}

static class PlayerFactory
{
    public static Player CreatePlayer(string name, string symbolText)
    {
        Symbol symbol;
        if (symbolText == "X")
        {
            symbol = Symbol.X;
        }
        else if (symbolText == "O")
        {
            symbol = Symbol.O;
        }
        else
        {
            throw new ArgumentException("Unknown symbol: " + symbolText);
        }
        return new Player(name, symbol);
    }
}

interface GameListener
{
    void OnMoveMade(Player player, int row, int col);
    void OnGameWon(Player player);
    void OnGameDraw();
}

class ConsoleGameListener : GameListener
{
    public void OnMoveMade(Player player, int row, int col)
    {
        Console.WriteLine(player.GetName() + " placed " + player.GetSymbol() + " at (" + row + "," + col + ")");
    }

    public void OnGameWon(Player player)
    {
        Console.WriteLine(player.GetName() + " wins!");
    }

    public void OnGameDraw()
    {
        Console.WriteLine("Game ended in a draw");
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type Symbol int

const (
	Empty Symbol = iota
	X
	O
)

func (s Symbol) String() string {
	switch s {
	case X:
		return "X"
	case O:
		return "O"
	}
	return "EMPTY"
}

type Player struct {
	name   string
	symbol Symbol
}

func NewPlayer(name string, symbol Symbol) *Player {
	return &Player{name: name, symbol: symbol}
}

func (p *Player) GetName() string {
	return p.name
}

func (p *Player) GetSymbol() Symbol {
	return p.symbol
}

type PlayerFactory struct{}

func (PlayerFactory) CreatePlayer(name, symbolText string) (*Player, error) {
	var symbol Symbol
	if symbolText == "X" {
		symbol = X
	} else if symbolText == "O" {
		symbol = O
	} else {
		return nil, errors.New("Unknown symbol: " + symbolText)
	}
	return NewPlayer(name, symbol), nil
}

type GameListener interface {
	OnMoveMade(player *Player, row, col int)
	OnGameWon(player *Player)
	OnGameDraw()
}

type ConsoleGameListener struct{}

func (ConsoleGameListener) OnMoveMade(player *Player, row, col int) {
	fmt.Printf("%s placed %s at (%d,%d)\n", player.GetName(), player.GetSymbol(), row, col)
}

func (ConsoleGameListener) OnGameWon(player *Player) {
	fmt.Println(player.GetName() + " wins!")
}

func (ConsoleGameListener) OnGameDraw() {
	fmt.Println("Game ended in a draw")
}

func main() {
	factory := PlayerFactory{}
	alice, _ := factory.CreatePlayer("Alice", "X")
	bob, _ := factory.CreatePlayer("Bob", "O")
	fmt.Printf("%s plays %s\n", alice.GetName(), alice.GetSymbol())
	fmt.Printf("%s plays %s\n", bob.GetName(), bob.GetSymbol())

	if _, err := factory.CreatePlayer("Carol", "Z"); err != nil {
		fmt.Println("Rejected: " + err.Error())
	}

	var listener GameListener = ConsoleGameListener{}
	listener.OnMoveMade(alice, 1, 1)
	listener.OnMoveMade(bob, 0, 0)
	listener.OnGameWon(alice)
	listener.OnGameDraw()
}
```

**TicTacToeGame:**

**java**

```java
import java.util.List;
import java.util.ArrayList;

public class Main {
    public static void main(String[] args) {
        Player alice = PlayerFactory.createPlayer("Alice", "X");
        Player bob = PlayerFactory.createPlayer("Bob", "O");
        List<Player> players = new ArrayList<>();
        players.add(alice);
        players.add(bob);

        TicTacToeGame game = new TicTacToeGame(3, players);
        game.addListener(new ConsoleGameListener());

        int[][] moves = {{0, 0}, {0, 1}, {0, 2}, {1, 1}, {1, 0}, {1, 2}, {2, 1}, {2, 0}, {2, 2}};
        boolean over = false;
        for (int[] move : moves) {
            over = game.makeMove(move[0], move[1]);
        }
        System.out.println("Game over: " + over);
        System.out.println("Move after the end accepted: " + game.makeMove(0, 0));
    }
}

// Orchestrates the whole game: whose turn it is, placing marks,
// checking every winning strategy, and detecting a draw
class TicTacToeGame {
    private Board board;                              // the grid itself
    private List<Player> players;                      // both players in turn order
    private int currentPlayerIndex;                    // whose turn it is right now
    private List<WinningStrategy> winningStrategies;   // every way a win can be detected
    private List<GameListener> listeners = new ArrayList<>(); // everyone watching for events
    private boolean gameOver;                          // becomes true once a win or draw happens

    public TicTacToeGame(int boardSize, List<Player> players) {
        this.board = new Board(boardSize);              // create an empty board of the requested size
        this.players = players;                          // remember the players and their turn order
        this.currentPlayerIndex = 0;                     // the first player in the list goes first
        this.gameOver = false;                           // the game has not ended yet

        // register one strategy per way a player can win
        winningStrategies = new ArrayList<>();
        winningStrategies.add(new RowWinStrategy());
        winningStrategies.add(new ColumnWinStrategy());
        winningStrategies.add(new DiagonalWinStrategy());
    }

    public void addListener(GameListener listener) {
        listeners.add(listener); // register a new observer, does not replace existing ones
    }

    // Attempts one move for whichever player is currently up.
    // Returns true only if this move ended the game (win or draw)
    public boolean makeMove(int row, int col) {
        if (gameOver) {
            return false; // no moves are accepted once the game has already ended
        }

        Player currentPlayer = players.get(currentPlayerIndex); // whose turn is it

        if (!board.placeMark(row, col, currentPlayer.getSymbol())) {
            return false; // the requested cell was invalid or already occupied
        }

        // the move was legal, tell every listener it happened
        for (GameListener listener : listeners) {
            listener.onMoveMade(currentPlayer, row, col);
        }

        // ask every winning strategy whether THIS specific move just won the game
        for (WinningStrategy strategy : winningStrategies) {
            if (strategy.checkWin(board, row, col, currentPlayer.getSymbol())) {
                gameOver = true; // the game ends the instant any strategy reports a win
                for (GameListener listener : listeners) {
                    listener.onGameWon(currentPlayer);
                }
                return true; // signal to the caller that the game is over
            }
        }

        // no strategy reported a win, check whether the board is now completely full
        if (board.isFull()) {
            gameOver = true; // every cell is filled and nobody won: a draw
            for (GameListener listener : listeners) {
                listener.onGameDraw();
            }
            return true; // signal to the caller that the game is over
        }

        currentPlayerIndex = (currentPlayerIndex + 1) % players.size(); // pass the turn along
        return false; // game continues
    }
}

enum Symbol {
    EMPTY, X, O
}

class Board {
    private Symbol[][] grid;
    private int size;

    Board(int size) {
        this.size = size;
        grid = new Symbol[size][size];
        for (int r = 0; r < size; r++) {
            for (int c = 0; c < size; c++) {
                grid[r][c] = Symbol.EMPTY;
            }
        }
    }

    boolean placeMark(int row, int col, Symbol symbol) {
        if (row < 0 || row >= size || col < 0 || col >= size) {
            return false;
        }
        if (grid[row][col] != Symbol.EMPTY) {
            return false;
        }
        grid[row][col] = symbol;
        return true;
    }

    Symbol getCell(int row, int col) {
        return grid[row][col];
    }

    int getSize() {
        return size;
    }

    boolean isFull() {
        for (int r = 0; r < size; r++) {
            for (int c = 0; c < size; c++) {
                if (grid[r][c] == Symbol.EMPTY) return false;
            }
        }
        return true;
    }
}

interface WinningStrategy {
    boolean checkWin(Board board, int row, int col, Symbol symbol);
}

class RowWinStrategy implements WinningStrategy {
    @Override
    public boolean checkWin(Board board, int row, int col, Symbol symbol) {
        for (int c = 0; c < board.getSize(); c++) {
            if (board.getCell(row, c) != symbol) return false;
        }
        return true;
    }
}

class ColumnWinStrategy implements WinningStrategy {
    @Override
    public boolean checkWin(Board board, int row, int col, Symbol symbol) {
        for (int r = 0; r < board.getSize(); r++) {
            if (board.getCell(r, col) != symbol) return false;
        }
        return true;
    }
}

class DiagonalWinStrategy implements WinningStrategy {
    @Override
    public boolean checkWin(Board board, int row, int col, Symbol symbol) {
        int size = board.getSize();
        boolean onMainDiagonal = (row == col);
        boolean onAntiDiagonal = (row + col == size-1);

        if (!onMainDiagonal && !onAntiDiagonal) return false;

        boolean mainWin = onMainDiagonal;
        if (onMainDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, i) != symbol) { mainWin = false; break; }
            }
        }

        boolean antiWin = onAntiDiagonal;
        if (onAntiDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, size-1-i) != symbol) { antiWin = false; break; }
            }
        }

        return mainWin || antiWin;
    }
}

class Player {
    private String name;
    private Symbol symbol;

    Player(String name, Symbol symbol) {
        this.name = name;
        this.symbol = symbol;
    }

    String getName() {
        return name;
    }

    Symbol getSymbol() {
        return symbol;
    }
}

class PlayerFactory {
    static Player createPlayer(String name, String symbolText) {
        Symbol symbol;
        if (symbolText.equals("X")) {
            symbol = Symbol.X;
        } else if (symbolText.equals("O")) {
            symbol = Symbol.O;
        } else {
            throw new IllegalArgumentException("Unknown symbol: " + symbolText);
        }
        return new Player(name, symbol);
    }
}

interface GameListener {
    void onMoveMade(Player player, int row, int col);
    void onGameWon(Player player);
    void onGameDraw();
}

class ConsoleGameListener implements GameListener {
    @Override
    public void onMoveMade(Player player, int row, int col) {
        System.out.println(player.getName() + " placed " + player.getSymbol() + " at (" + row + "," + col + ")");
    }

    @Override
    public void onGameWon(Player player) {
        System.out.println(player.getName() + " wins!");
    }

    @Override
    public void onGameDraw() {
        System.out.println("Game ended in a draw");
    }
}
```

**python**

```python
from enum import Enum


class Symbol(Enum):
    EMPTY = "EMPTY"
    X = "X"
    O = "O"


class Board:
    def __init__(self, size):
        self.size = size
        self.grid = [[Symbol.EMPTY for _ in range(size)] for _ in range(size)]

    def place_mark(self, row, col, symbol):
        if row < 0 or row >= self.size or col < 0 or col >= self.size:
            return False
        if self.grid[row][col] != Symbol.EMPTY:
            return False
        self.grid[row][col] = symbol
        return True

    def get_cell(self, row, col):
        return self.grid[row][col]

    def get_size(self):
        return self.size

    def is_full(self):
        for r in range(self.size):
            for c in range(self.size):
                if self.grid[r][c] == Symbol.EMPTY:
                    return False
        return True


class WinningStrategy:
    def check_win(self, board, row, col, symbol):
        raise NotImplementedError


class RowWinStrategy(WinningStrategy):
    def check_win(self, board, row, col, symbol):
        for c in range(board.get_size()):
            if board.get_cell(row, c) != symbol:
                return False
        return True


class ColumnWinStrategy(WinningStrategy):
    def check_win(self, board, row, col, symbol):
        for r in range(board.get_size()):
            if board.get_cell(r, col) != symbol:
                return False
        return True


class DiagonalWinStrategy(WinningStrategy):
    def check_win(self, board, row, col, symbol):
        size = board.get_size()
        on_main_diagonal = (row == col)
        on_anti_diagonal = (row + col == size-1)

        if not on_main_diagonal and not on_anti_diagonal:
            return False

        main_win = on_main_diagonal
        if on_main_diagonal:
            for i in range(size):
                if board.get_cell(i, i) != symbol:
                    main_win = False
                    break

        anti_win = on_anti_diagonal
        if on_anti_diagonal:
            for i in range(size):
                if board.get_cell(i, size-1-i) != symbol:
                    anti_win = False
                    break

        return main_win or anti_win


class Player:
    def __init__(self, name, symbol):
        self.name = name
        self.symbol = symbol
class PlayerFactory:
    @staticmethod
    def create_player(name, symbol_text):
        if symbol_text == "X":
            symbol = Symbol.X
        elif symbol_text == "O":
            symbol = Symbol.O
        else:
            raise ValueError(f"Unknown symbol: {symbol_text}")
        return Player(name, symbol)
class GameListener:
    def on_move_made(self, player, row, col):
        raise NotImplementedError

    def on_game_won(self, player):
        raise NotImplementedError

    def on_game_draw(self):
        raise NotImplementedError
class ConsoleGameListener(GameListener):
    def on_move_made(self, player, row, col):
        print(f"{player.name} placed {player.symbol.value} at ({row},{col})")

    def on_game_won(self, player):
        print(f"{player.name} wins!")

    def on_game_draw(self):
        print("Game ended in a draw")


# Orchestrates the whole game: whose turn it is, placing marks,
# checking every winning strategy, and detecting a draw
class TicTacToeGame:
    def __init__(self, board_size, players):
        self.board = Board(board_size)   # create an empty board of the requested size
        self.players = players             # remember the players and their turn order
        self.current_player_index = 0      # the first player in the list goes first
        self.game_over = False             # the game has not ended yet
        self.listeners = []                # everyone watching for events

        # register one strategy per way a player can win
        self.winning_strategies = [
            RowWinStrategy(),
            ColumnWinStrategy(),
            DiagonalWinStrategy(),
        ]

    def add_listener(self, listener):
        self.listeners.append(listener)  # register a new observer, does not replace existing ones

    def make_move(self, row, col):
        # Attempts one move for whichever player is currently up.
        # Returns True only if this move ended the game (win or draw)
        if self.game_over:
            return False  # no moves are accepted once the game has already ended

        current_player = self.players[self.current_player_index]  # whose turn is it

        if not self.board.place_mark(row, col, current_player.symbol):
            return False  # the requested cell was invalid or already occupied

        # the move was legal, tell every listener it happened
        for listener in self.listeners:
            listener.on_move_made(current_player, row, col)

        # ask every winning strategy whether THIS specific move just won the game
        for strategy in self.winning_strategies:
            if strategy.check_win(self.board, row, col, current_player.symbol):
                self.game_over = True  # the game ends the instant any strategy reports a win
                for listener in self.listeners:
                    listener.on_game_won(current_player)
                return True  # signal to the caller that the game is over

        # no strategy reported a win, check whether the board is now completely full
        if self.board.is_full():
            self.game_over = True  # every cell is filled and nobody won: a draw
            for listener in self.listeners:
                listener.on_game_draw()
            return True  # signal to the caller that the game is over

        self.current_player_index = (self.current_player_index + 1) % len(self.players)  # pass the turn along
        return False  # game continues


def tf(value):
    return "true" if value else "false"


def main():
    alice = PlayerFactory.create_player("Alice", "X")
    bob = PlayerFactory.create_player("Bob", "O")
    players = [alice, bob]

    game = TicTacToeGame(3, players)
    game.add_listener(ConsoleGameListener())

    moves = [(0, 0), (0, 1), (0, 2), (1, 1), (1, 0), (1, 2), (2, 1), (2, 0), (2, 2)]
    over = False
    for row, col in moves:
        over = game.make_move(row, col)
    print(f"Game over: {tf(over)}")
    print(f"Move after the end accepted: {tf(game.make_move(0, 0))}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <stdexcept>
using namespace std;

enum class Symbol { EMPTY, X, O };
string symbolName(Symbol s) {
    switch (s) {
        case Symbol::EMPTY: return "EMPTY";
        case Symbol::X: return "X";
        case Symbol::O: return "O";
    }
    return "";
}

class Board {
private:
    vector<vector<Symbol>> grid;
    int size;

public:
    Board(int size) : size(size) {
        grid = vector<vector<Symbol>>(size, vector<Symbol>(size, Symbol::EMPTY));
    }

    bool placeMark(int row, int col, Symbol symbol) {
        if (row < 0 || row >= size || col < 0 || col >= size) return false;
        if (grid[row][col] != Symbol::EMPTY) return false;
        grid[row][col] = symbol;
        return true;
    }

    Symbol getCell(int row, int col) {
        return grid[row][col];
    }

    int getSize() {
        return size;
    }

    bool isFull() {
        for (int r = 0; r < size; r++) {
            for (int c = 0; c < size; c++) {
                if (grid[r][c] == Symbol::EMPTY) return false;
            }
        }
        return true;
    }
};

class WinningStrategy {
public:
    virtual bool checkWin(Board& board, int row, int col, Symbol symbol) = 0;
    virtual ~WinningStrategy() {}
};

class RowWinStrategy : public WinningStrategy {
public:
    bool checkWin(Board& board, int row, int col, Symbol symbol) override {
        for (int c = 0; c < board.getSize(); c++) {
            if (board.getCell(row, c) != symbol) return false;
        }
        return true;
    }
};

class ColumnWinStrategy : public WinningStrategy {
public:
    bool checkWin(Board& board, int row, int col, Symbol symbol) override {
        for (int r = 0; r < board.getSize(); r++) {
            if (board.getCell(r, col) != symbol) return false;
        }
        return true;
    }
};

class DiagonalWinStrategy : public WinningStrategy {
public:
    bool checkWin(Board& board, int row, int col, Symbol symbol) override {
        int size = board.getSize();
        bool onMainDiagonal = (row == col);
        bool onAntiDiagonal = (row + col == size-1);

        if (!onMainDiagonal && !onAntiDiagonal) return false;

        bool mainWin = onMainDiagonal;
        if (onMainDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, i) != symbol) { mainWin = false; break; }
            }
        }

        bool antiWin = onAntiDiagonal;
        if (onAntiDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, size-1-i) != symbol) { antiWin = false; break; }
            }
        }

        return mainWin || antiWin;
    }
};

class Player {
public:
    string name;
    Symbol symbol;

    Player(string name, Symbol symbol) : name(name), symbol(symbol) {}
};
class PlayerFactory {
public:
    static Player createPlayer(string name, string symbolText) {
        Symbol symbol;
        if (symbolText == "X") {
            symbol = Symbol::X;
        } else if (symbolText == "O") {
            symbol = Symbol::O;
        } else {
            throw invalid_argument("Unknown symbol: " + symbolText);
        }
        return Player(name, symbol);
    }
};
class GameListener {
public:
    virtual void onMoveMade(Player& player, int row, int col) = 0;
    virtual void onGameWon(Player& player) = 0;
    virtual void onGameDraw() = 0;
    virtual ~GameListener() {}
};
class ConsoleGameListener : public GameListener {
public:
    void onMoveMade(Player& player, int row, int col) override {
        cout << player.name << " placed " << symbolName(player.symbol) << " at (" << row << "," << col << ")" << endl;
    }

    void onGameWon(Player& player) override {
        cout << player.name << " wins!" << endl;
    }

    void onGameDraw() override {
        cout << "Game ended in a draw" << endl;
    }
};

// Orchestrates the whole game: whose turn it is, placing marks,
// checking every winning strategy, and detecting a draw
class TicTacToeGame {
private:
    Board board;                                // the grid itself
    vector<Player> players;                      // both players in turn order
    int currentPlayerIndex;                      // whose turn it is right now
    vector<WinningStrategy*> winningStrategies;  // every way a win can be detected
    vector<GameListener*> listeners;             // everyone watching for events
    bool gameOver;                               // becomes true once a win or draw happens

public:
    TicTacToeGame(int boardSize, vector<Player> players)
        : board(boardSize), players(players), currentPlayerIndex(0), gameOver(false) {
        // register one strategy per way a player can win
        winningStrategies.push_back(new RowWinStrategy());
        winningStrategies.push_back(new ColumnWinStrategy());
        winningStrategies.push_back(new DiagonalWinStrategy());
    }

    void addListener(GameListener* listener) {
        listeners.push_back(listener); // register a new observer, does not replace existing ones
    }

    // Attempts one move for whichever player is currently up.
    // Returns true only if this move ended the game (win or draw)
    bool makeMove(int row, int col) {
        if (gameOver) {
            return false; // no moves are accepted once the game has already ended
        }

        Player& currentPlayer = players[currentPlayerIndex]; // whose turn is it

        if (!board.placeMark(row, col, currentPlayer.symbol)) {
            return false; // the requested cell was invalid or already occupied
        }

        // the move was legal, tell every listener it happened
        for (auto listener : listeners) {
            listener->onMoveMade(currentPlayer, row, col);
        }

        // ask every winning strategy whether THIS specific move just won the game
        for (auto strategy : winningStrategies) {
            if (strategy->checkWin(board, row, col, currentPlayer.symbol)) {
                gameOver = true; // the game ends the instant any strategy reports a win
                for (auto listener : listeners) {
                    listener->onGameWon(currentPlayer);
                }
                return true; // signal to the caller that the game is over
            }
        }

        // no strategy reported a win, check whether the board is now completely full
        if (board.isFull()) {
            gameOver = true; // every cell is filled and nobody won: a draw
            for (auto listener : listeners) {
                listener->onGameDraw();
            }
            return true; // signal to the caller that the game is over
        }

        currentPlayerIndex = (currentPlayerIndex + 1) % players.size(); // pass the turn along
        return false; // game continues
    }
};

int main() {
    Player alice = PlayerFactory::createPlayer("Alice", "X");
    Player bob = PlayerFactory::createPlayer("Bob", "O");
    vector<Player> players = {alice, bob};

    TicTacToeGame game(3, players);
    ConsoleGameListener listener;
    game.addListener(&listener);

    int moves[9][2] = {{0, 0}, {0, 1}, {0, 2}, {1, 1}, {1, 0}, {1, 2}, {2, 1}, {2, 0}, {2, 2}};
    bool over = false;
    for (auto& move : moves) {
        over = game.makeMove(move[0], move[1]);
    }
    cout << "Game over: " << (over ? "true" : "false") << endl;
    cout << "Move after the end accepted: " << (game.makeMove(0, 0) ? "true" : "false") << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static string Text(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main(string[] args)
    {
        Player alice = PlayerFactory.CreatePlayer("Alice", "X");
        Player bob = PlayerFactory.CreatePlayer("Bob", "O");
        List<Player> players = new List<Player>();
        players.Add(alice);
        players.Add(bob);

        TicTacToeGame game = new TicTacToeGame(3, players);
        game.AddListener(new ConsoleGameListener());

        int[][] moves = new int[][]
        {
            new int[] { 0, 0 }, new int[] { 0, 1 }, new int[] { 0, 2 },
            new int[] { 1, 1 }, new int[] { 1, 0 }, new int[] { 1, 2 },
            new int[] { 2, 1 }, new int[] { 2, 0 }, new int[] { 2, 2 }
        };
        bool over = false;
        foreach (int[] move in moves)
        {
            over = game.MakeMove(move[0], move[1]);
        }
        Console.WriteLine("Game over: " + Text(over));
        Console.WriteLine("Move after the end accepted: " + Text(game.MakeMove(0, 0)));
    }
}

enum Symbol
{
    EMPTY,
    X,
    O
}

class Board
{
    private Symbol[,] grid;
    private int size;

    public Board(int size)
    {
        this.size = size;
        grid = new Symbol[size, size];
        for (int r = 0; r < size; r++)
        {
            for (int c = 0; c < size; c++)
            {
                grid[r, c] = Symbol.EMPTY;
            }
        }
    }

    public bool PlaceMark(int row, int col, Symbol symbol)
    {
        if (row < 0 || row >= size || col < 0 || col >= size)
        {
            return false;
        }
        if (grid[row, col] != Symbol.EMPTY)
        {
            return false;
        }
        grid[row, col] = symbol;
        return true;
    }

    public Symbol GetCell(int row, int col)
    {
        return grid[row, col];
    }

    public int GetSize()
    {
        return size;
    }

    public bool IsFull()
    {
        for (int r = 0; r < size; r++)
        {
            for (int c = 0; c < size; c++)
            {
                if (grid[r, c] == Symbol.EMPTY)
                {
                    return false;
                }
            }
        }
        return true;
    }
}

interface WinningStrategy
{
    bool CheckWin(Board board, int row, int col, Symbol symbol);
}

class RowWinStrategy : WinningStrategy
{
    public bool CheckWin(Board board, int row, int col, Symbol symbol)
    {
        for (int c = 0; c < board.GetSize(); c++)
        {
            if (board.GetCell(row, c) != symbol)
            {
                return false;
            }
        }
        return true;
    }
}

class ColumnWinStrategy : WinningStrategy
{
    public bool CheckWin(Board board, int row, int col, Symbol symbol)
    {
        for (int r = 0; r < board.GetSize(); r++)
        {
            if (board.GetCell(r, col) != symbol)
            {
                return false;
            }
        }
        return true;
    }
}

class DiagonalWinStrategy : WinningStrategy
{
    public bool CheckWin(Board board, int row, int col, Symbol symbol)
    {
        int size = board.GetSize();
        bool onMainDiagonal = (row == col);
        bool onAntiDiagonal = (row + col == size - 1);

        if (!onMainDiagonal && !onAntiDiagonal)
        {
            return false;
        }

        bool mainWin = onMainDiagonal;
        if (onMainDiagonal)
        {
            for (int i = 0; i < size; i++)
            {
                if (board.GetCell(i, i) != symbol)
                {
                    mainWin = false;
                    break;
                }
            }
        }

        bool antiWin = onAntiDiagonal;
        if (onAntiDiagonal)
        {
            for (int i = 0; i < size; i++)
            {
                if (board.GetCell(i, size - 1 - i) != symbol)
                {
                    antiWin = false;
                    break;
                }
            }
        }

        return mainWin || antiWin;
    }
}

class Player
{
    private string name;
    private Symbol symbol;

    public Player(string name, Symbol symbol)
    {
        this.name = name;
        this.symbol = symbol;
    }

    public string GetName()
    {
        return name;
    }

    public Symbol GetSymbol()
    {
        return symbol;
    }
}

static class PlayerFactory
{
    public static Player CreatePlayer(string name, string symbolText)
    {
        Symbol symbol;
        if (symbolText == "X")
        {
            symbol = Symbol.X;
        }
        else if (symbolText == "O")
        {
            symbol = Symbol.O;
        }
        else
        {
            throw new ArgumentException("Unknown symbol: " + symbolText);
        }
        return new Player(name, symbol);
    }
}

interface GameListener
{
    void OnMoveMade(Player player, int row, int col);
    void OnGameWon(Player player);
    void OnGameDraw();
}

class ConsoleGameListener : GameListener
{
    public void OnMoveMade(Player player, int row, int col)
    {
        Console.WriteLine(player.GetName() + " placed " + player.GetSymbol() + " at (" + row + "," + col + ")");
    }

    public void OnGameWon(Player player)
    {
        Console.WriteLine(player.GetName() + " wins!");
    }

    public void OnGameDraw()
    {
        Console.WriteLine("Game ended in a draw");
    }
}

class TicTacToeGame
{
    private Board board;
    private List<Player> players;
    private int currentPlayerIndex;
    private List<WinningStrategy> winningStrategies;
    private List<GameListener> listeners = new List<GameListener>();
    private bool gameOver;

    public TicTacToeGame(int boardSize, List<Player> players)
    {
        this.board = new Board(boardSize);
        this.players = players;
        this.currentPlayerIndex = 0;
        this.gameOver = false;

        winningStrategies = new List<WinningStrategy>();
        winningStrategies.Add(new RowWinStrategy());
        winningStrategies.Add(new ColumnWinStrategy());
        winningStrategies.Add(new DiagonalWinStrategy());
    }

    public void AddListener(GameListener listener)
    {
        listeners.Add(listener);
    }

    public bool MakeMove(int row, int col)
    {
        if (gameOver)
        {
            return false;
        }

        Player currentPlayer = players[currentPlayerIndex];

        if (!board.PlaceMark(row, col, currentPlayer.GetSymbol()))
        {
            return false;
        }

        foreach (GameListener listener in listeners)
        {
            listener.OnMoveMade(currentPlayer, row, col);
        }

        foreach (WinningStrategy strategy in winningStrategies)
        {
            if (strategy.CheckWin(board, row, col, currentPlayer.GetSymbol()))
            {
                gameOver = true;
                foreach (GameListener listener in listeners)
                {
                    listener.OnGameWon(currentPlayer);
                }
                return true;
            }
        }

        if (board.IsFull())
        {
            gameOver = true;
            foreach (GameListener listener in listeners)
            {
                listener.OnGameDraw();
            }
            return true;
        }

        currentPlayerIndex = (currentPlayerIndex + 1) % players.Count;
        return false;
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type Symbol int

const (
	Empty Symbol = iota
	X
	O
)

func (s Symbol) String() string {
	switch s {
	case X:
		return "X"
	case O:
		return "O"
	}
	return "EMPTY"
}

type Board struct {
	grid [][]Symbol
	size int
}

func NewBoard(size int) *Board {
	grid := make([][]Symbol, size)
	for r := 0; r < size; r++ {
		grid[r] = make([]Symbol, size)
		for c := 0; c < size; c++ {
			grid[r][c] = Empty
		}
	}
	return &Board{grid: grid, size: size}
}

func (b *Board) PlaceMark(row, col int, symbol Symbol) bool {
	if row < 0 || row >= b.size || col < 0 || col >= b.size {
		return false
	}
	if b.grid[row][col] != Empty {
		return false
	}
	b.grid[row][col] = symbol
	return true
}

func (b *Board) GetCell(row, col int) Symbol {
	return b.grid[row][col]
}

func (b *Board) GetSize() int {
	return b.size
}

func (b *Board) IsFull() bool {
	for r := 0; r < b.size; r++ {
		for c := 0; c < b.size; c++ {
			if b.grid[r][c] == Empty {
				return false
			}
		}
	}
	return true
}

type WinningStrategy interface {
	CheckWin(board *Board, row, col int, symbol Symbol) bool
}

type RowWinStrategy struct{}

func (RowWinStrategy) CheckWin(board *Board, row, col int, symbol Symbol) bool {
	for c := 0; c < board.GetSize(); c++ {
		if board.GetCell(row, c) != symbol {
			return false
		}
	}
	return true
}

type ColumnWinStrategy struct{}

func (ColumnWinStrategy) CheckWin(board *Board, row, col int, symbol Symbol) bool {
	for r := 0; r < board.GetSize(); r++ {
		if board.GetCell(r, col) != symbol {
			return false
		}
	}
	return true
}

type DiagonalWinStrategy struct{}

func (DiagonalWinStrategy) CheckWin(board *Board, row, col int, symbol Symbol) bool {
	size := board.GetSize()
	onMainDiagonal := row == col
	onAntiDiagonal := row+col == size-1

	if !onMainDiagonal && !onAntiDiagonal {
		return false
	}

	mainWin := onMainDiagonal
	if onMainDiagonal {
		for i := 0; i < size; i++ {
			if board.GetCell(i, i) != symbol {
				mainWin = false
				break
			}
		}
	}

	antiWin := onAntiDiagonal
	if onAntiDiagonal {
		for i := 0; i < size; i++ {
			if board.GetCell(i, size-1-i) != symbol {
				antiWin = false
				break
			}
		}
	}

	return mainWin || antiWin
}

type Player struct {
	name   string
	symbol Symbol
}

func NewPlayer(name string, symbol Symbol) *Player {
	return &Player{name: name, symbol: symbol}
}

func (p *Player) GetName() string {
	return p.name
}

func (p *Player) GetSymbol() Symbol {
	return p.symbol
}

type PlayerFactory struct{}

func (PlayerFactory) CreatePlayer(name, symbolText string) (*Player, error) {
	var symbol Symbol
	if symbolText == "X" {
		symbol = X
	} else if symbolText == "O" {
		symbol = O
	} else {
		return nil, errors.New("Unknown symbol: " + symbolText)
	}
	return NewPlayer(name, symbol), nil
}

type GameListener interface {
	OnMoveMade(player *Player, row, col int)
	OnGameWon(player *Player)
	OnGameDraw()
}

type ConsoleGameListener struct{}

func (ConsoleGameListener) OnMoveMade(player *Player, row, col int) {
	fmt.Printf("%s placed %s at (%d,%d)\n", player.GetName(), player.GetSymbol(), row, col)
}

func (ConsoleGameListener) OnGameWon(player *Player) {
	fmt.Println(player.GetName() + " wins!")
}

func (ConsoleGameListener) OnGameDraw() {
	fmt.Println("Game ended in a draw")
}

type TicTacToeGame struct {
	board              *Board
	players            []*Player
	currentPlayerIndex int
	winningStrategies  []WinningStrategy
	listeners          []GameListener
	gameOver           bool
}

func NewTicTacToeGame(boardSize int, players []*Player) *TicTacToeGame {
	return &TicTacToeGame{
		board:              NewBoard(boardSize),
		players:            players,
		currentPlayerIndex: 0,
		winningStrategies: []WinningStrategy{
			RowWinStrategy{},
			ColumnWinStrategy{},
			DiagonalWinStrategy{},
		},
		gameOver: false,
	}
}

func (g *TicTacToeGame) AddListener(listener GameListener) {
	g.listeners = append(g.listeners, listener)
}

func (g *TicTacToeGame) MakeMove(row, col int) bool {
	if g.gameOver {
		return false
	}

	currentPlayer := g.players[g.currentPlayerIndex]

	if !g.board.PlaceMark(row, col, currentPlayer.GetSymbol()) {
		return false
	}

	for _, listener := range g.listeners {
		listener.OnMoveMade(currentPlayer, row, col)
	}

	for _, strategy := range g.winningStrategies {
		if strategy.CheckWin(g.board, row, col, currentPlayer.GetSymbol()) {
			g.gameOver = true
			for _, listener := range g.listeners {
				listener.OnGameWon(currentPlayer)
			}
			return true
		}
	}

	if g.board.IsFull() {
		g.gameOver = true
		for _, listener := range g.listeners {
			listener.OnGameDraw()
		}
		return true
	}

	g.currentPlayerIndex = (g.currentPlayerIndex + 1) % len(g.players)
	return false
}

func main() {
	factory := PlayerFactory{}
	alice, _ := factory.CreatePlayer("Alice", "X")
	bob, _ := factory.CreatePlayer("Bob", "O")
	players := []*Player{alice, bob}

	game := NewTicTacToeGame(3, players)
	game.AddListener(ConsoleGameListener{})

	moves := [][2]int{{0, 0}, {0, 1}, {0, 2}, {1, 1}, {1, 0}, {1, 2}, {2, 1}, {2, 0}, {2, 2}}
	over := false
	for _, move := range moves {
		over = game.MakeMove(move[0], move[1])
	}
	fmt.Printf("Game over: %t\n", over)
	fmt.Printf("Move after the end accepted: %t\n", game.MakeMove(0, 0))
}
```

**Complete, self-contained, directly runnable file** (every class above combined into one file per language, with a scripted move sequence so the output is fully reproducible, exactly as you would actually copy, compile and run it):

**java**

```java
import java.util.List;
import java.util.ArrayList;

public class Main {
    public static void main(String[] args) {
        // Two players, X moves first, O moves second, on a classic 3x3 board
        Player alice = PlayerFactory.createPlayer("Alice", "X");
        Player bob = PlayerFactory.createPlayer("Bob", "O");
        List<Player> players = new ArrayList<>();
        players.add(alice); // Alice (X) goes first
        players.add(bob);   // Bob (O) goes second

        TicTacToeGame game = new TicTacToeGame(3, players);
        game.addListener(new ConsoleGameListener()); // print every event as it happens

        // A scripted sequence where Alice completes the top row on her third move
        game.makeMove(0, 0); // Alice: X
        game.makeMove(1, 0); // Bob:   O
        game.makeMove(0, 1); // Alice: X
        game.makeMove(1, 1); // Bob:   O
        game.makeMove(0, 2); // Alice: X, completing row 0 and winning
    }
}

// The three possible states of any cell on the board
enum Symbol {
    EMPTY, X, O
}

// Owns the grid itself and the two simplest operations on it: place and inspect
class Board {
    private Symbol[][] grid;
    private int size;

    Board(int size) {
        this.size = size;
        grid = new Symbol[size][size];
        for (int r = 0; r < size; r++) {
            for (int c = 0; c < size; c++) {
                grid[r][c] = Symbol.EMPTY; // every cell starts empty
            }
        }
    }

    boolean placeMark(int row, int col, Symbol symbol) {
        if (row < 0 || row >= size || col < 0 || col >= size) {
            return false; // outside the board entirely
        }
        if (grid[row][col] != Symbol.EMPTY) {
            return false; // cell already occupied
        }
        grid[row][col] = symbol;
        return true;
    }

    Symbol getCell(int row, int col) {
        return grid[row][col];
    }

    int getSize() {
        return size;
    }

    boolean isFull() {
        for (int r = 0; r < size; r++) {
            for (int c = 0; c < size; c++) {
                if (grid[r][c] == Symbol.EMPTY) return false;
            }
        }
        return true;
    }
}

// Strategy pattern: each way of winning gets its own independent checker
interface WinningStrategy {
    boolean checkWin(Board board, int row, int col, Symbol symbol);
}

class RowWinStrategy implements WinningStrategy {
    @Override
    public boolean checkWin(Board board, int row, int col, Symbol symbol) {
        for (int c = 0; c < board.getSize(); c++) {
            if (board.getCell(row, c) != symbol) return false;
        }
        return true;
    }
}

class ColumnWinStrategy implements WinningStrategy {
    @Override
    public boolean checkWin(Board board, int row, int col, Symbol symbol) {
        for (int r = 0; r < board.getSize(); r++) {
            if (board.getCell(r, col) != symbol) return false;
        }
        return true;
    }
}

class DiagonalWinStrategy implements WinningStrategy {
    @Override
    public boolean checkWin(Board board, int row, int col, Symbol symbol) {
        int size = board.getSize();
        boolean onMainDiagonal = (row == col);
        boolean onAntiDiagonal = (row + col == size-1);

        if (!onMainDiagonal && !onAntiDiagonal) return false;

        boolean mainWin = onMainDiagonal;
        if (onMainDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, i) != symbol) { mainWin = false; break; }
            }
        }

        boolean antiWin = onAntiDiagonal;
        if (onAntiDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, size-1-i) != symbol) { antiWin = false; break; }
            }
        }

        return mainWin || antiWin;
    }
}

// Plain data holder: a player's name and symbol never change once created
class Player {
    private String name;
    private Symbol symbol;

    Player(String name, Symbol symbol) {
        this.name = name;
        this.symbol = symbol;
    }

    String getName() {
        return name;
    }

    Symbol getSymbol() {
        return symbol;
    }
}

// Factory pattern: turns a plain text symbol into the correct Player
class PlayerFactory {
    static Player createPlayer(String name, String symbolText) {
        Symbol symbol;
        if (symbolText.equals("X")) {
            symbol = Symbol.X;
        } else if (symbolText.equals("O")) {
            symbol = Symbol.O;
        } else {
            throw new IllegalArgumentException("Unknown symbol: " + symbolText);
        }
        return new Player(name, symbol);
    }
}

// Observer pattern: anything reacting to game events implements this
interface GameListener {
    void onMoveMade(Player player, int row, int col);
    void onGameWon(Player player);
    void onGameDraw();
}

// Concrete listener: prints every event as it happens
class ConsoleGameListener implements GameListener {
    @Override
    public void onMoveMade(Player player, int row, int col) {
        System.out.println(player.getName() + " placed " + player.getSymbol() + " at (" + row + "," + col + ")");
    }

    @Override
    public void onGameWon(Player player) {
        System.out.println(player.getName() + " wins!");
    }

    @Override
    public void onGameDraw() {
        System.out.println("Game ended in a draw");
    }
}

// Orchestrates the whole game
class TicTacToeGame {
    private Board board;
    private java.util.List<Player> players;
    private int currentPlayerIndex;
    private java.util.List<WinningStrategy> winningStrategies;
    private java.util.List<GameListener> listeners = new ArrayList<>();
    private boolean gameOver;

    TicTacToeGame(int boardSize, java.util.List<Player> players) {
        this.board = new Board(boardSize);
        this.players = players;
        this.currentPlayerIndex = 0;
        this.gameOver = false;

        winningStrategies = new ArrayList<>();
        winningStrategies.add(new RowWinStrategy());
        winningStrategies.add(new ColumnWinStrategy());
        winningStrategies.add(new DiagonalWinStrategy());
    }

    void addListener(GameListener listener) {
        listeners.add(listener);
    }

    boolean makeMove(int row, int col) {
        if (gameOver) {
            return false;
        }

        Player currentPlayer = players.get(currentPlayerIndex);

        if (!board.placeMark(row, col, currentPlayer.getSymbol())) {
            return false;
        }

        for (GameListener listener : listeners) {
            listener.onMoveMade(currentPlayer, row, col);
        }

        for (WinningStrategy strategy : winningStrategies) {
            if (strategy.checkWin(board, row, col, currentPlayer.getSymbol())) {
                gameOver = true;
                for (GameListener listener : listeners) {
                    listener.onGameWon(currentPlayer);
                }
                return true;
            }
        }

        if (board.isFull()) {
            gameOver = true;
            for (GameListener listener : listeners) {
                listener.onGameDraw();
            }
            return true;
        }

        currentPlayerIndex = (currentPlayerIndex + 1) % players.size();
        return false;
    }
}
```

**python**

```python
from enum import Enum


# The three possible states of any cell on the board
class Symbol(Enum):
    EMPTY = "EMPTY"
    X = "X"
    O = "O"


# Owns the grid itself and the two simplest operations on it: place and inspect
class Board:
    def __init__(self, size):
        self.size = size
        self.grid = [[Symbol.EMPTY for _ in range(size)] for _ in range(size)]

    def place_mark(self, row, col, symbol):
        if row < 0 or row >= self.size or col < 0 or col >= self.size:
            return False
        if self.grid[row][col] != Symbol.EMPTY:
            return False
        self.grid[row][col] = symbol
        return True

    def get_cell(self, row, col):
        return self.grid[row][col]

    def get_size(self):
        return self.size

    def is_full(self):
        for r in range(self.size):
            for c in range(self.size):
                if self.grid[r][c] == Symbol.EMPTY:
                    return False
        return True


# Strategy pattern: each way of winning gets its own independent checker
class WinningStrategy:
    def check_win(self, board, row, col, symbol):
        raise NotImplementedError


class RowWinStrategy(WinningStrategy):
    def check_win(self, board, row, col, symbol):
        for c in range(board.get_size()):
            if board.get_cell(row, c) != symbol:
                return False
        return True


class ColumnWinStrategy(WinningStrategy):
    def check_win(self, board, row, col, symbol):
        for r in range(board.get_size()):
            if board.get_cell(r, col) != symbol:
                return False
        return True


class DiagonalWinStrategy(WinningStrategy):
    def check_win(self, board, row, col, symbol):
        size = board.get_size()
        on_main_diagonal = (row == col)
        on_anti_diagonal = (row + col == size-1)

        if not on_main_diagonal and not on_anti_diagonal:
            return False

        main_win = on_main_diagonal
        if on_main_diagonal:
            for i in range(size):
                if board.get_cell(i, i) != symbol:
                    main_win = False
                    break

        anti_win = on_anti_diagonal
        if on_anti_diagonal:
            for i in range(size):
                if board.get_cell(i, size-1-i) != symbol:
                    anti_win = False
                    break

        return main_win or anti_win


# Plain data holder: a player's name and symbol never change once created
class Player:
    def __init__(self, name, symbol):
        self.name = name
        self.symbol = symbol


# Factory pattern: turns a plain text symbol into the correct Player
class PlayerFactory:
    @staticmethod
    def create_player(name, symbol_text):
        if symbol_text == "X":
            symbol = Symbol.X
        elif symbol_text == "O":
            symbol = Symbol.O
        else:
            raise ValueError(f"Unknown symbol: {symbol_text}")
        return Player(name, symbol)


# Observer pattern: anything reacting to game events implements this
class GameListener:
    def on_move_made(self, player, row, col):
        raise NotImplementedError

    def on_game_won(self, player):
        raise NotImplementedError

    def on_game_draw(self):
        raise NotImplementedError


# Concrete listener: prints every event as it happens
class ConsoleGameListener(GameListener):
    def on_move_made(self, player, row, col):
        print(f"{player.name} placed {player.symbol.value} at ({row},{col})")

    def on_game_won(self, player):
        print(f"{player.name} wins!")

    def on_game_draw(self):
        print("Game ended in a draw")


# Orchestrates the whole game
class TicTacToeGame:
    def __init__(self, board_size, players):
        self.board = Board(board_size)
        self.players = players
        self.current_player_index = 0
        self.game_over = False
        self.listeners = []
        self.winning_strategies = [
            RowWinStrategy(),
            ColumnWinStrategy(),
            DiagonalWinStrategy(),
        ]

    def add_listener(self, listener):
        self.listeners.append(listener)

    def make_move(self, row, col):
        if self.game_over:
            return False

        current_player = self.players[self.current_player_index]

        if not self.board.place_mark(row, col, current_player.symbol):
            return False

        for listener in self.listeners:
            listener.on_move_made(current_player, row, col)

        for strategy in self.winning_strategies:
            if strategy.check_win(self.board, row, col, current_player.symbol):
                self.game_over = True
                for listener in self.listeners:
                    listener.on_game_won(current_player)
                return True

        if self.board.is_full():
            self.game_over = True
            for listener in self.listeners:
                listener.on_game_draw()
            return True

        self.current_player_index = (self.current_player_index + 1) % len(self.players)
        return False


if __name__ == "__main__":
    # Two players, X moves first, O moves second, on a classic 3x3 board
    alice = PlayerFactory.create_player("Alice", "X")
    bob = PlayerFactory.create_player("Bob", "O")
    players = [alice, bob]  # Alice (X) goes first, Bob (O) goes second

    game = TicTacToeGame(3, players)
    game.add_listener(ConsoleGameListener())  # print every event as it happens

    # A scripted sequence where Alice completes the top row on her third move
    game.make_move(0, 0)  # Alice: X
    game.make_move(1, 0)  # Bob:   O
    game.make_move(0, 1)  # Alice: X
    game.make_move(1, 1)  # Bob:   O
    game.make_move(0, 2)  # Alice: X, completing row 0 and winning
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <stdexcept>
using namespace std;

// The three possible states of any cell on the board
enum class Symbol { EMPTY, X, O };

// Turns a Symbol into readable text, since C++ enums have no built-in name
string symbolName(Symbol s) {
    switch (s) {
        case Symbol::EMPTY: return "EMPTY";
        case Symbol::X: return "X";
        case Symbol::O: return "O";
    }
    return "";
}

// Owns the grid itself and the two simplest operations on it: place and inspect
class Board {
private:
    vector<vector<Symbol>> grid;
    int size;

public:
    Board(int size) : size(size) {
        grid = vector<vector<Symbol>>(size, vector<Symbol>(size, Symbol::EMPTY));
    }

    bool placeMark(int row, int col, Symbol symbol) {
        if (row < 0 || row >= size || col < 0 || col >= size) return false;
        if (grid[row][col] != Symbol::EMPTY) return false;
        grid[row][col] = symbol;
        return true;
    }

    Symbol getCell(int row, int col) {
        return grid[row][col];
    }

    int getSize() {
        return size;
    }

    bool isFull() {
        for (int r = 0; r < size; r++) {
            for (int c = 0; c < size; c++) {
                if (grid[r][c] == Symbol::EMPTY) return false;
            }
        }
        return true;
    }
};

// Strategy pattern: each way of winning gets its own independent checker
class WinningStrategy {
public:
    virtual bool checkWin(Board& board, int row, int col, Symbol symbol) = 0;
    virtual ~WinningStrategy() {}
};

class RowWinStrategy : public WinningStrategy {
public:
    bool checkWin(Board& board, int row, int col, Symbol symbol) override {
        for (int c = 0; c < board.getSize(); c++) {
            if (board.getCell(row, c) != symbol) return false;
        }
        return true;
    }
};

class ColumnWinStrategy : public WinningStrategy {
public:
    bool checkWin(Board& board, int row, int col, Symbol symbol) override {
        for (int r = 0; r < board.getSize(); r++) {
            if (board.getCell(r, col) != symbol) return false;
        }
        return true;
    }
};

class DiagonalWinStrategy : public WinningStrategy {
public:
    bool checkWin(Board& board, int row, int col, Symbol symbol) override {
        int size = board.getSize();
        bool onMainDiagonal = (row == col);
        bool onAntiDiagonal = (row + col == size-1);

        if (!onMainDiagonal && !onAntiDiagonal) return false;

        bool mainWin = onMainDiagonal;
        if (onMainDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, i) != symbol) { mainWin = false; break; }
            }
        }

        bool antiWin = onAntiDiagonal;
        if (onAntiDiagonal) {
            for (int i = 0; i < size; i++) {
                if (board.getCell(i, size-1-i) != symbol) { antiWin = false; break; }
            }
        }

        return mainWin || antiWin;
    }
};

// Plain data holder: a player's name and symbol never change once created
class Player {
public:
    string name;
    Symbol symbol;

    Player(string name, Symbol symbol) : name(name), symbol(symbol) {}
};

// Factory pattern: turns a plain text symbol into the correct Player
class PlayerFactory {
public:
    static Player createPlayer(string name, string symbolText) {
        Symbol symbol;
        if (symbolText == "X") {
            symbol = Symbol::X;
        } else if (symbolText == "O") {
            symbol = Symbol::O;
        } else {
            throw invalid_argument("Unknown symbol: " + symbolText);
        }
        return Player(name, symbol);
    }
};

// Observer pattern: anything reacting to game events implements this
class GameListener {
public:
    virtual void onMoveMade(Player& player, int row, int col) = 0;
    virtual void onGameWon(Player& player) = 0;
    virtual void onGameDraw() = 0;
    virtual ~GameListener() {}
};

// Concrete listener: prints every event as it happens
class ConsoleGameListener : public GameListener {
public:
    void onMoveMade(Player& player, int row, int col) override {
        cout << player.name << " placed " << symbolName(player.symbol) << " at (" << row << "," << col << ")" << endl;
    }

    void onGameWon(Player& player) override {
        cout << player.name << " wins!" << endl;
    }

    void onGameDraw() override {
        cout << "Game ended in a draw" << endl;
    }
};

// Orchestrates the whole game
class TicTacToeGame {
private:
    Board board;
    vector<Player> players;
    int currentPlayerIndex;
    vector<WinningStrategy*> winningStrategies;
    vector<GameListener*> listeners;
    bool gameOver;

public:
    TicTacToeGame(int boardSize, vector<Player> players)
        : board(boardSize), players(players), currentPlayerIndex(0), gameOver(false) {
        winningStrategies.push_back(new RowWinStrategy());
        winningStrategies.push_back(new ColumnWinStrategy());
        winningStrategies.push_back(new DiagonalWinStrategy());
    }

    void addListener(GameListener* listener) {
        listeners.push_back(listener);
    }

    bool makeMove(int row, int col) {
        if (gameOver) return false;

        Player& currentPlayer = players[currentPlayerIndex];

        if (!board.placeMark(row, col, currentPlayer.symbol)) return false;

        for (auto listener : listeners) {
            listener->onMoveMade(currentPlayer, row, col);
        }

        for (auto strategy : winningStrategies) {
            if (strategy->checkWin(board, row, col, currentPlayer.symbol)) {
                gameOver = true;
                for (auto listener : listeners) {
                    listener->onGameWon(currentPlayer);
                }
                return true;
            }
        }

        if (board.isFull()) {
            gameOver = true;
            for (auto listener : listeners) {
                listener->onGameDraw();
            }
            return true;
        }

        currentPlayerIndex = (currentPlayerIndex + 1) % players.size();
        return false;
    }
};

int main() {
    // Two players, X moves first, O moves second, on a classic 3x3 board
    Player alice = PlayerFactory::createPlayer("Alice", "X");
    Player bob = PlayerFactory::createPlayer("Bob", "O");
    vector<Player> players = {alice, bob}; // Alice (X) goes first, Bob (O) goes second

    TicTacToeGame game(3, players);
    ConsoleGameListener listener;
    game.addListener(&listener); // print every event as it happens

    // A scripted sequence where Alice completes the top row on her third move
    game.makeMove(0, 0); // Alice: X
    game.makeMove(1, 0); // Bob:   O
    game.makeMove(0, 1); // Alice: X
    game.makeMove(1, 1); // Bob:   O
    game.makeMove(0, 2); // Alice: X, completing row 0 and winning

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main(string[] args)
    {
        Player alice = PlayerFactory.CreatePlayer("Alice", "X");
        Player bob = PlayerFactory.CreatePlayer("Bob", "O");
        List<Player> players = new List<Player>();
        players.Add(alice);
        players.Add(bob);

        TicTacToeGame game = new TicTacToeGame(3, players);
        game.AddListener(new ConsoleGameListener());

        game.MakeMove(0, 0);
        game.MakeMove(1, 0);
        game.MakeMove(0, 1);
        game.MakeMove(1, 1);
        game.MakeMove(0, 2);
    }
}

enum Symbol
{
    EMPTY,
    X,
    O
}

class Board
{
    private Symbol[,] grid;
    private int size;

    public Board(int size)
    {
        this.size = size;
        grid = new Symbol[size, size];
        for (int r = 0; r < size; r++)
        {
            for (int c = 0; c < size; c++)
            {
                grid[r, c] = Symbol.EMPTY;
            }
        }
    }

    public bool PlaceMark(int row, int col, Symbol symbol)
    {
        if (row < 0 || row >= size || col < 0 || col >= size)
        {
            return false;
        }
        if (grid[row, col] != Symbol.EMPTY)
        {
            return false;
        }
        grid[row, col] = symbol;
        return true;
    }

    public Symbol GetCell(int row, int col)
    {
        return grid[row, col];
    }

    public int GetSize()
    {
        return size;
    }

    public bool IsFull()
    {
        for (int r = 0; r < size; r++)
        {
            for (int c = 0; c < size; c++)
            {
                if (grid[r, c] == Symbol.EMPTY)
                {
                    return false;
                }
            }
        }
        return true;
    }
}

interface WinningStrategy
{
    bool CheckWin(Board board, int row, int col, Symbol symbol);
}

class RowWinStrategy : WinningStrategy
{
    public bool CheckWin(Board board, int row, int col, Symbol symbol)
    {
        for (int c = 0; c < board.GetSize(); c++)
        {
            if (board.GetCell(row, c) != symbol)
            {
                return false;
            }
        }
        return true;
    }
}

class ColumnWinStrategy : WinningStrategy
{
    public bool CheckWin(Board board, int row, int col, Symbol symbol)
    {
        for (int r = 0; r < board.GetSize(); r++)
        {
            if (board.GetCell(r, col) != symbol)
            {
                return false;
            }
        }
        return true;
    }
}

class DiagonalWinStrategy : WinningStrategy
{
    public bool CheckWin(Board board, int row, int col, Symbol symbol)
    {
        int size = board.GetSize();
        bool onMainDiagonal = (row == col);
        bool onAntiDiagonal = (row + col == size - 1);

        if (!onMainDiagonal && !onAntiDiagonal)
        {
            return false;
        }

        bool mainWin = onMainDiagonal;
        if (onMainDiagonal)
        {
            for (int i = 0; i < size; i++)
            {
                if (board.GetCell(i, i) != symbol)
                {
                    mainWin = false;
                    break;
                }
            }
        }

        bool antiWin = onAntiDiagonal;
        if (onAntiDiagonal)
        {
            for (int i = 0; i < size; i++)
            {
                if (board.GetCell(i, size - 1 - i) != symbol)
                {
                    antiWin = false;
                    break;
                }
            }
        }

        return mainWin || antiWin;
    }
}

class Player
{
    private string name;
    private Symbol symbol;

    public Player(string name, Symbol symbol)
    {
        this.name = name;
        this.symbol = symbol;
    }

    public string GetName()
    {
        return name;
    }

    public Symbol GetSymbol()
    {
        return symbol;
    }
}

static class PlayerFactory
{
    public static Player CreatePlayer(string name, string symbolText)
    {
        Symbol symbol;
        if (symbolText == "X")
        {
            symbol = Symbol.X;
        }
        else if (symbolText == "O")
        {
            symbol = Symbol.O;
        }
        else
        {
            throw new ArgumentException("Unknown symbol: " + symbolText);
        }
        return new Player(name, symbol);
    }
}

interface GameListener
{
    void OnMoveMade(Player player, int row, int col);
    void OnGameWon(Player player);
    void OnGameDraw();
}

class ConsoleGameListener : GameListener
{
    public void OnMoveMade(Player player, int row, int col)
    {
        Console.WriteLine(player.GetName() + " placed " + player.GetSymbol() + " at (" + row + "," + col + ")");
    }

    public void OnGameWon(Player player)
    {
        Console.WriteLine(player.GetName() + " wins!");
    }

    public void OnGameDraw()
    {
        Console.WriteLine("Game ended in a draw");
    }
}

class TicTacToeGame
{
    private Board board;
    private List<Player> players;
    private int currentPlayerIndex;
    private List<WinningStrategy> winningStrategies;
    private List<GameListener> listeners = new List<GameListener>();
    private bool gameOver;

    public TicTacToeGame(int boardSize, List<Player> players)
    {
        this.board = new Board(boardSize);
        this.players = players;
        this.currentPlayerIndex = 0;
        this.gameOver = false;

        winningStrategies = new List<WinningStrategy>();
        winningStrategies.Add(new RowWinStrategy());
        winningStrategies.Add(new ColumnWinStrategy());
        winningStrategies.Add(new DiagonalWinStrategy());
    }

    public void AddListener(GameListener listener)
    {
        listeners.Add(listener);
    }

    public bool MakeMove(int row, int col)
    {
        if (gameOver)
        {
            return false;
        }

        Player currentPlayer = players[currentPlayerIndex];

        if (!board.PlaceMark(row, col, currentPlayer.GetSymbol()))
        {
            return false;
        }

        foreach (GameListener listener in listeners)
        {
            listener.OnMoveMade(currentPlayer, row, col);
        }

        foreach (WinningStrategy strategy in winningStrategies)
        {
            if (strategy.CheckWin(board, row, col, currentPlayer.GetSymbol()))
            {
                gameOver = true;
                foreach (GameListener listener in listeners)
                {
                    listener.OnGameWon(currentPlayer);
                }
                return true;
            }
        }

        if (board.IsFull())
        {
            gameOver = true;
            foreach (GameListener listener in listeners)
            {
                listener.OnGameDraw();
            }
            return true;
        }

        currentPlayerIndex = (currentPlayerIndex + 1) % players.Count;
        return false;
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type Symbol int

const (
	Empty Symbol = iota
	X
	O
)

func (s Symbol) String() string {
	switch s {
	case X:
		return "X"
	case O:
		return "O"
	}
	return "EMPTY"
}

type Board struct {
	grid [][]Symbol
	size int
}

func NewBoard(size int) *Board {
	grid := make([][]Symbol, size)
	for r := 0; r < size; r++ {
		grid[r] = make([]Symbol, size)
		for c := 0; c < size; c++ {
			grid[r][c] = Empty
		}
	}
	return &Board{grid: grid, size: size}
}

func (b *Board) PlaceMark(row, col int, symbol Symbol) bool {
	if row < 0 || row >= b.size || col < 0 || col >= b.size {
		return false
	}
	if b.grid[row][col] != Empty {
		return false
	}
	b.grid[row][col] = symbol
	return true
}

func (b *Board) GetCell(row, col int) Symbol {
	return b.grid[row][col]
}

func (b *Board) GetSize() int {
	return b.size
}

func (b *Board) IsFull() bool {
	for r := 0; r < b.size; r++ {
		for c := 0; c < b.size; c++ {
			if b.grid[r][c] == Empty {
				return false
			}
		}
	}
	return true
}

type WinningStrategy interface {
	CheckWin(board *Board, row, col int, symbol Symbol) bool
}

type RowWinStrategy struct{}

func (RowWinStrategy) CheckWin(board *Board, row, col int, symbol Symbol) bool {
	for c := 0; c < board.GetSize(); c++ {
		if board.GetCell(row, c) != symbol {
			return false
		}
	}
	return true
}

type ColumnWinStrategy struct{}

func (ColumnWinStrategy) CheckWin(board *Board, row, col int, symbol Symbol) bool {
	for r := 0; r < board.GetSize(); r++ {
		if board.GetCell(r, col) != symbol {
			return false
		}
	}
	return true
}

type DiagonalWinStrategy struct{}

func (DiagonalWinStrategy) CheckWin(board *Board, row, col int, symbol Symbol) bool {
	size := board.GetSize()
	onMainDiagonal := row == col
	onAntiDiagonal := row+col == size-1

	if !onMainDiagonal && !onAntiDiagonal {
		return false
	}

	mainWin := onMainDiagonal
	if onMainDiagonal {
		for i := 0; i < size; i++ {
			if board.GetCell(i, i) != symbol {
				mainWin = false
				break
			}
		}
	}

	antiWin := onAntiDiagonal
	if onAntiDiagonal {
		for i := 0; i < size; i++ {
			if board.GetCell(i, size-1-i) != symbol {
				antiWin = false
				break
			}
		}
	}

	return mainWin || antiWin
}

type Player struct {
	name   string
	symbol Symbol
}

func NewPlayer(name string, symbol Symbol) *Player {
	return &Player{name: name, symbol: symbol}
}

func (p *Player) GetName() string {
	return p.name
}

func (p *Player) GetSymbol() Symbol {
	return p.symbol
}

type PlayerFactory struct{}

func (PlayerFactory) CreatePlayer(name, symbolText string) (*Player, error) {
	var symbol Symbol
	if symbolText == "X" {
		symbol = X
	} else if symbolText == "O" {
		symbol = O
	} else {
		return nil, errors.New("Unknown symbol: " + symbolText)
	}
	return NewPlayer(name, symbol), nil
}

type GameListener interface {
	OnMoveMade(player *Player, row, col int)
	OnGameWon(player *Player)
	OnGameDraw()
}

type ConsoleGameListener struct{}

func (ConsoleGameListener) OnMoveMade(player *Player, row, col int) {
	fmt.Printf("%s placed %s at (%d,%d)\n", player.GetName(), player.GetSymbol(), row, col)
}

func (ConsoleGameListener) OnGameWon(player *Player) {
	fmt.Println(player.GetName() + " wins!")
}

func (ConsoleGameListener) OnGameDraw() {
	fmt.Println("Game ended in a draw")
}

type TicTacToeGame struct {
	board              *Board
	players            []*Player
	currentPlayerIndex int
	winningStrategies  []WinningStrategy
	listeners          []GameListener
	gameOver           bool
}

func NewTicTacToeGame(boardSize int, players []*Player) *TicTacToeGame {
	return &TicTacToeGame{
		board:              NewBoard(boardSize),
		players:            players,
		currentPlayerIndex: 0,
		winningStrategies: []WinningStrategy{
			RowWinStrategy{},
			ColumnWinStrategy{},
			DiagonalWinStrategy{},
		},
		gameOver: false,
	}
}

func (g *TicTacToeGame) AddListener(listener GameListener) {
	g.listeners = append(g.listeners, listener)
}

func (g *TicTacToeGame) MakeMove(row, col int) bool {
	if g.gameOver {
		return false
	}

	currentPlayer := g.players[g.currentPlayerIndex]

	if !g.board.PlaceMark(row, col, currentPlayer.GetSymbol()) {
		return false
	}

	for _, listener := range g.listeners {
		listener.OnMoveMade(currentPlayer, row, col)
	}

	for _, strategy := range g.winningStrategies {
		if strategy.CheckWin(g.board, row, col, currentPlayer.GetSymbol()) {
			g.gameOver = true
			for _, listener := range g.listeners {
				listener.OnGameWon(currentPlayer)
			}
			return true
		}
	}

	if g.board.IsFull() {
		g.gameOver = true
		for _, listener := range g.listeners {
			listener.OnGameDraw()
		}
		return true
	}

	g.currentPlayerIndex = (g.currentPlayerIndex + 1) % len(g.players)
	return false
}

func main() {
	factory := PlayerFactory{}
	alice, _ := factory.CreatePlayer("Alice", "X")
	bob, _ := factory.CreatePlayer("Bob", "O")
	players := []*Player{alice, bob}

	game := NewTicTacToeGame(3, players)
	game.AddListener(ConsoleGameListener{})

	game.MakeMove(0, 0)
	game.MakeMove(1, 0)
	game.MakeMove(0, 1)
	game.MakeMove(1, 1)
	game.MakeMove(0, 2)
}
```

---

## Folder Structure

**java**

```java
src/
  main/
    java/
      tictactoe/
        Symbol.java
        Board.java
        WinningStrategy.java
        RowWinStrategy.java
        ColumnWinStrategy.java
        DiagonalWinStrategy.java
        Player.java
        PlayerFactory.java
        GameListener.java
        ConsoleGameListener.java
        TicTacToeGame.java
        Main.java
```

**python**

```python
tic_tac_toe/
  symbol.py
  board.py
  winning_strategy.py
  player.py
  player_factory.py
  game_listener.py
  tic_tac_toe_game.py
  main.py
```

**cpp**

```cpp
tic_tac_toe/
  Symbol.h
  Board.h
  WinningStrategy.h
  Player.h
  PlayerFactory.h
  GameListener.h
  TicTacToeGame.h
  main.cpp
```

**csharp**

```csharp
tic_tac_toe/
  Symbol.cs
  Board.cs
  WinningStrategy.cs
  Player.cs
  PlayerFactory.cs
  GameListener.cs
  TicTacToeGame.cs
  Program.cs
```

**go**

```go
tic_tac_toe/
  symbol.go
  board.go
  winning_strategy.go
  player.go
  player_factory.go
  game_listener.go
  tic_tac_toe_game.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] tree = {
            "src/",
            "  main/",
            "    java/",
            "      tictactoe/",
            "        Symbol.java",
            "        Board.java",
            "        WinningStrategy.java",
            "        RowWinStrategy.java",
            "        ColumnWinStrategy.java",
            "        DiagonalWinStrategy.java",
            "        Player.java",
            "        PlayerFactory.java",
            "        GameListener.java",
            "        ConsoleGameListener.java",
            "        TicTacToeGame.java",
            "        Main.java"
        };
        for (String line : tree) {
            System.out.println(line);
        }
    }
}
```

---

## Interview Discussion Points

- Why check only the row, column and diagonal touched by the LAST move, instead of scanning the whole board after every move? Because a move can only ever complete a line that passes through the cell it was just placed on, scanning anywhere else is wasted work.
- Why does DiagonalWinStrategy check "is this cell even on a diagonal" before doing any real work? Because most cells on a board larger than 3x3 are not on either diagonal at all, this short-circuit avoids unnecessary scanning on the common case.
- Why is PlayerFactory a separate class rather than validation logic inside Player’s constructor directly? Both are defensible, but keeping it separate lets Player stay a pure data holder, and lets future creation logic (like assigning symbols automatically) live in one dedicated place.

---

## Trade-offs & Alternative Designs

- An alternative could maintain running counters per row, column and diagonal (incremented or decremented as marks are placed) for true O(1) win checking, faster, but noticeably more bookkeeping and harder to read for a teaching-oriented design.
- A simpler design could just rescan the entire board after every move, easier to write correctly, but wastes work proportional to the whole board size on every single move instead of just the relevant line.
- Supporting arbitrary "K in a row" win conditions (not just full lines) would require a more general sliding-window check inside each strategy, a reasonable extension but out of scope for classic Tic-Tac-Toe.

---

## Production Considerations & Best Practices

- Persist the move history (already modeled via the MOVE table) so games can be resumed or replayed after a disconnect.
- Validate every move server-side even if a client also validates locally, never trust a client to enforce game rules.
- Add rate limiting on move submission per player to prevent a buggy or malicious client from flooding makeMove() calls.
- Expose a read-only board snapshot API separately from makeMove(), so spectators or replay tooling never risk mutating game state.
