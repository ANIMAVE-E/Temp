# Chess Game

*Low Level Design Interview Practice › Game Design*

Difficulty: **N/A** · Asked: **Medium** · Companies: Amazon, Meta, Adobe · Full Access

Source: https://algorithmxlr8.io/lld-problems/chess-game

## Content

## 1. Problem Statement

Design a **Chess Game** for two players, White and Black, on a standard 8x8 board. The system must validate that every move follows the moving piece’s own movement rules, prevent a player from leaving their own king in check, and alternate turns correctly.- **Actors:** two players, White and Black, alternating turns.
- **Scope:** a full 8x8 board, piece-specific movement validation, capture, and check detection.
- **Goal:** guarantee only genuinely legal moves are ever applied, and that a move exposing your own king is always rejected.

The one rule this entire system exists to enforce: **a move is only legal if it matches the piece’s own movement shape, does not capture a friendly piece, and does not leave the mover’s own king in check.** Every other requirement builds on top of that.

---

## 2. Functional Requirements

1. The system shall maintain an 8x8 board of pieces belonging to two colors.
2. The system shall validate that a requested move matches the specific piece’s allowed movement shape.
3. The system shall reject a move that would capture a piece of the same color.
4. The system shall reject a move that would leave the moving player’s own king in check.
5. The system shall alternate turns strictly between White and Black.
6. The system shall support undoing the most recent move.

---

## 3. Non-Functional Requirements

![](../images/chess-game/1784891877927-852883488.png)

- **Correctness:** only genuinely legal moves may ever be applied to the board, this is the single most important property of the whole system.
- **Extensibility:** adding a new piece type (or a new rule like castling) must not require changing existing piece classes.
- **Undoable:** any applied move must be cleanly revertible, both for check-testing and for a real undo feature.
- **Performance:** move validation must stay fast even though check detection scans the entire board.
- **Thread Safety:** two rapid move submissions must never corrupt the shared board state.

---

## 4. Clarifying Questions

1. Do we need to support the full official rule set (castling, en passant, pawn promotion), or a representative subset for this design?
2. Should checkmate and stalemate detection be fully implemented, or is basic check detection sufficient to demonstrate the core design?
3. Is this a two-human game, or do we also need to support a computer opponent?
4. Do we need move history export (like standard chess notation) for replaying games later?
5. Should the board support loading a game from a saved position rather than always starting fresh?

---

## 5. Assumptions & Constraints

- This design implements King, Rook and Bishop fully, the same Strategy-pattern approach extends directly to Queen, Knight and Pawn.
- Castling, en passant and pawn promotion are intentionally out of scope for the core implementation, discussed as follow-up work.
- Checkmate and stalemate detection are not implemented, only the core "is the king currently in check" check, since full checkmate detection requires evaluating every legal response, a meaningfully larger algorithm.
- The board is a single in-process instance, not persisted between runs by default.
- Two human players alternate turns, there is no AI opponent in this design.

---

## 6. Core Entities

![](../images/chess-game/1784891879975-802992477.png)

- **Position:** a simple row/column coordinate on the board.
- **Piece:** the abstract base every piece type extends, each knows only its own movement rule.
- **Board:** the 8x8 grid of pieces, plus helper queries like path-clearance and attack detection.
- **MoveCommand:** one requested move, capable of both applying and reverting itself.
- **ChessGame:** the top-level orchestrator managing turn order, move validation, and check detection.

---

## 7. Relationships Between Entities

![](../images/chess-game/1784891882285-375926550.png)

- **Composition:** ChessGame composes its Board, the board has no meaningful existence outside a specific game.
- **Aggregation:** Board aggregates the Piece objects placed on it, pieces can conceptually be captured (removed) without the board itself ceasing to exist.
- **Inheritance:** King, Rook and Bishop all inherit from the abstract Piece base, sharing color and the isValidMove contract.
- **Association:** MoveCommand is associated with a specific Board instance and two Position values, but does not own the board’s lifecycle.

---

## 8. UML Class Diagram

![](../images/chess-game/1784891902621-245684371.png)

Notice that Piece itself has no movement logic at all, every concrete subclass supplies its own isValidMove(). This is deliberate, and is exactly what section 9 covers next.

---

## 9. Design Patterns Used

Three patterns keep this design correct and genuinely extensible.

---

### 9.1 Strategy Pattern

![](../images/chess-game/1784891884391-967202705.png)

**Why needed:** every piece type moves completely differently, a King and a Rook have nothing in common in HOW they move. **Why best:** ChessGame never needs to know which specific piece it is dealing with, it only ever calls piece.isValidMove(). **What it solves:** keeps each piece’s movement rule isolated and independently testable, adding Queen or Knight later means adding one new class, not touching existing ones.

---

### 9.2 Command Pattern

![](../images/chess-game/1784891886015-979370287.png)

**Why needed:** testing "would this move leave my king in check" requires actually applying the move to see the resulting board, then reverting it if it turns out illegal. **Why best:** MoveCommand bundles exactly the state needed to reverse itself (the moved piece and whatever it captured), no separate undo bookkeeping needed elsewhere. **What it solves:** makes speculative moves safe, apply, check, and cleanly roll back if needed.

---

### 9.3 Factory Pattern

![](../images/chess-game/1784891888269-587457252.png)

**Why needed:** setting up the board (or later, loading a saved game from a compact text notation) needs to turn a piece type name into the right concrete class. **Why best:** centralizing creation in PieceFactory means adding a new piece type only requires one new case here, not scattered "new XyzPiece()" calls throughout the codebase. **What it solves:** decouples "which class to instantiate" from every place that needs a piece created.

---

## 10. Class Design

- **Piece:** responsibility is knowing its own color and its own movement rule. Attributes: color. Methods: getColor(), isKing(), isValidMove() (abstract).
- **Board:** responsibility is holding the grid and answering structural questions (is this path clear, is this square attacked). Attributes: an 8x8 grid of Piece. Methods: placePiece(), getPiece(), movePiece(), isPathClear(), findKing(), isSquareAttacked().
- **MoveCommand:** responsibility is applying and reverting exactly one move. Attributes: board, from, to, movedPiece, capturedPiece. Methods: execute(), undo().
- **ChessGame:** responsibility is enforcing turn order and overall move legality. Attributes: board, currentTurn, history. Methods: makeMove(), isKingInCheck(), getCurrentTurn().

---

## 11. Interface Design

![](../images/chess-game/1784891889927-999818513.png)

The Piece abstraction is the entire design’s extension point for new movement rules. Every future piece type (Queen, Knight, Pawn) needs only to implement isValidMove(), nothing about Board, MoveCommand, or ChessGame ever needs to change.

---

## 12. Sequence Diagrams

Three workflows matter most: a move that succeeds, a move rejected purely on shape, and a move rejected because it would expose the king.

---

### 12.1 A Valid Move

![](../images/chess-game/1784891905161-313817235.png)

This is the full happy path: the piece belongs to the current player, its shape check passes, executing it does not expose the mover’s own king, and the turn switches.

---

### 12.2 A Move Rejected by Shape

![](../images/chess-game/1784891908899-120753221.png)

Shape violations are the cheapest to reject, they never even touch the board, isValidMove() alone is enough to say no.

---

### 12.3 A Move Rejected by Check Detection

![](../images/chess-game/1784891913050-202865778.png)

This is the more expensive rejection path: the move is actually applied, the king’s safety is checked against every opposing piece, and if unsafe, the MoveCommand undoes itself before the illegal move is ever visible to the players.

---

## 13. Important Workflows

![](../images/chess-game/1784891891519-547420489.png)

- **Happy path:** the moving piece belongs to the current player, its shape check passes, the destination is not a friendly piece, and the resulting position does not leave the mover’s own king in check.
- **Failure, wrong turn:** attempting to move a piece of the wrong color for the current turn is rejected immediately.
- **Failure, friendly capture:** attempting to move onto a square occupied by your own piece is rejected before the board is ever touched.
- **Failure, self-check:** a move that is otherwise shape-legal but would expose your own king is applied, detected, and reverted, never left visible on the board.

---

## 14. Public APIs / Methods

- **ChessGame.makeMove(Position from, Position to):** the single entry point for attempting a move, returns whether it succeeded.
- **ChessGame.isKingInCheck(Color color):** reports whether the given color’s king is currently under attack.
- **ChessGame.getCurrentTurn():** reports whose turn it currently is.
- **Board.isSquareAttacked(Position target, Color byColor):** the core query check detection is built on.

---

## 15. Exception Handling

![](../images/chess-game/1784891894481-457635644.png)

- **Invalid input:** a Position outside the 0-7 row/column range should be rejected before any board indexing is attempted, to avoid an out-of-bounds error.
- **Resource unavailable:** not directly applicable to an in-memory board, but a persisted variant would need to handle a failed load of a saved game gracefully.
- **Business-rule violation:** PieceFactory.createPiece() throws immediately on an unrecognized piece type, rather than silently returning something incorrect.
- **System failure:** if history tracking itself fails (e.g. out of memory on a very long game), the current board state must remain valid and playable regardless.

---

## 16. Concurrency Considerations

![](../images/chess-game/1784891896928-668566861.png)

makeMove() reads and writes the shared Board and currentTurn together, if two calls (accidental double-submission, or two client connections for the same player) run concurrently, the turn-check and the actual move application can interleave incorrectly. **The entire makeMove() call must be synchronized** (a synchronized method in Java, a threading.Lock in Python, a std::mutex in C++) so no two move attempts are ever processed simultaneously.

---

## 17. Extensibility Discussion

- Adding Queen, Knight and Pawn requires only new Piece subclasses implementing isValidMove(), plus new PieceFactory cases, zero changes to Board, MoveCommand or ChessGame.
- Supporting castling would extend MoveCommand to optionally move a second piece (the rook) atomically alongside the king, still within the same execute()/undo() shape.
- Supporting pawn promotion would add a branch in MoveCommand’s execute() that swaps the piece type on arrival at the final rank, again without touching other piece classes.
- Future work: full checkmate/stalemate detection would layer a "does the current player have any legal move at all" search on top of the existing isKingInCheck() and makeMove() machinery, a meaningfully larger algorithm reusing everything already built here.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Piece subclasses only know movement shape, Board only knows grid state, ChessGame only knows turn order and overall legality.
- **Open/Closed:** new piece types and new move types (castling, promotion) can be added without modifying existing, already-correct piece classes.
- **Liskov Substitution:** any Piece subclass can stand in wherever a Piece is expected, ChessGame and Board never need to know which concrete type they are holding.
- **Interface Segregation:** Piece exposes exactly the one method every subclass genuinely needs, isValidMove(), nothing more.
- **Dependency Inversion:** Board and ChessGame depend on the abstract Piece type, never on King, Rook, or Bishop directly.

---

## 19. Edge Cases

- A move where from and to are the same square: the "no movement" case must be explicitly rejected by each piece’s shape check.
- A move that would be shape-legal but the path is blocked by another piece (for Rook and Bishop): isPathClear() must catch this before the move is ever considered legal.
- A player attempting to move a piece that is not theirs: rejected at the very first ownership check, before any movement logic runs at all.
- Two kings ending up positioned such that neither can safely move without exposing the other, a legitimate but unusual position that check detection alone (without full checkmate search) will not fully resolve.

---

## 20. Complexity Analysis

- **isValidMove() for King/Rook/Bishop:** O(1) for King, O(board size) for Rook/Bishop’s path-clearance scan, so O(8) in practice on this board.
- **isSquareAttacked():** O(64) in the worst case, checking every square on the board against the target position.
- **makeMove():** dominated by isSquareAttacked() during check detection, so effectively O(64) per attempted move.
- **Space:** O(1) additional space per move beyond the fixed 8x8 board, plus O(history length) for the undo stack.

---

## 21. Database Design

![](../images/chess-game/1784891914997-411823662.png)

Even though a single game runs in memory, persisting completed games is valuable. GAME stores one row per game with its current status and turn, PLAYER links each color to a real user, and MOVE records the full move history in order, enough to reconstruct and replay any game afterward.

---

## 22. Improvements & Follow-Up Questions

- How would you implement full checkmate and stalemate detection on top of the existing check-detection machinery?
- How would you add castling and en passant without breaking the existing MoveCommand undo guarantee?
- How would you support a computer opponent, and where would that logic plug into this design?
- How would you extend this design to support online multiplayer with reconnection and move replay?

---

## Complete Code Implementation

**Position and the Piece base class:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Position a = new Position(0, 4);
        Position b = new Position(0, 4);
        Position c = new Position(1, 4);
        System.out.println("a equals b: " + a.equals(b));
        System.out.println("a equals c: " + a.equals(c));

        Piece piece = new DemoPiece(Color.WHITE);
        System.out.println("Piece color: " + piece.getColor());
        System.out.println("Is king: " + piece.isKing());
        System.out.println("Valid move a to c: " + piece.isValidMove(a, c, new Board()));
        System.out.println("Valid move a to b: " + piece.isValidMove(a, b, new Board()));
    }
}

class Position {
    int row;
    int col;

    Position(int row, int col) {
        this.row = row;
        this.col = col;
    }

    boolean equals(Position other) {
        return row == other.row && col == other.col;
    }
}

// Strategy pattern: every piece type validates its own movement shape
abstract class Piece {
    protected Color color;

    Piece(Color color) {
        this.color = color;
    }

    Color getColor() {
        return color;
    }

    boolean isKing() {
        return false;
    }

    abstract boolean isValidMove(Position from, Position to, Board board);
}

enum Color { WHITE, BLACK }

class DemoPiece extends Piece {
    DemoPiece(Color color) { super(color); }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        return !from.equals(to);
    }
}

class Board {
}

```

**python**

```python
from enum import Enum


class Color(Enum):
    WHITE = "WHITE"
    BLACK = "BLACK"


class Position:
    def __init__(self, row, col):
        self.row = row
        self.col = col

    def equals(self, other):
        return self.row == other.row and self.col == other.col


# Strategy pattern: every piece type validates its own movement shape
class Piece:
    def __init__(self, color):
        self.color = color

    def get_color(self):
        return self.color

    def is_king(self):
        return False

    def is_valid_move(self, from_pos, to_pos, board):
        raise NotImplementedError


class DemoPiece(Piece):
    def is_valid_move(self, from_pos, to_pos, board):
        return not from_pos.equals(to_pos)


class Board:
    pass


def main():
    a = Position(0, 4)
    b = Position(0, 4)
    c = Position(1, 4)
    print(f"a equals b: {str(a.equals(b)).lower()}")
    print(f"a equals c: {str(a.equals(c)).lower()}")

    piece = DemoPiece(Color.WHITE)
    print(f"Piece color: {piece.get_color().value}")
    print(f"Is king: {str(piece.is_king()).lower()}")
    print(f"Valid move a to c: {str(piece.is_valid_move(a, c, Board())).lower()}")
    print(f"Valid move a to b: {str(piece.is_valid_move(a, b, Board())).lower()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <cmath>
#include <stdexcept>
using namespace std;

enum class Color { WHITE, BLACK };

class Position {
public:
    int row, col;
    Position(int row, int col) : row(row), col(col) {}

    bool equals(Position other) {
        return row == other.row && col == other.col;
    }
};

class Board;

// Strategy pattern: every piece type validates its own movement shape
class Piece {
protected:
    Color color;
public:
    Piece(Color color) : color(color) {}
    Color getColor() { return color; }
    virtual bool isKing() { return false; }
    virtual bool isValidMove(Position from, Position to, Board& board) = 0;
    virtual ~Piece() {}
};

string colorName(Color c) {
    return c == Color::WHITE ? "WHITE" : "BLACK";
}

class DemoPiece : public Piece {
public:
    DemoPiece(Color color) : Piece(color) {}
    bool isValidMove(Position from, Position to, Board& board) override {
        return !from.equals(to);
    }
};

class Board {};

int main() {
    cout << boolalpha;
    Position a(0, 4);
    Position b(0, 4);
    Position c(1, 4);
    cout << "a equals b: " << a.equals(b) << endl;
    cout << "a equals c: " << a.equals(c) << endl;

    Board board;
    DemoPiece demo(Color::WHITE);
    Piece* piece = &demo;
    cout << "Piece color: " << colorName(piece->getColor()) << endl;
    cout << "Is king: " << piece->isKing() << endl;
    cout << "Valid move a to c: " << piece->isValidMove(a, c, board) << endl;
    cout << "Valid move a to b: " << piece->isValidMove(a, b, board) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        Position a = new Position(0, 4);
        Position b = new Position(0, 4);
        Position c = new Position(1, 4);
        Console.WriteLine("a equals b: " + a.Equals(b).ToString().ToLower());
        Console.WriteLine("a equals c: " + a.Equals(c).ToString().ToLower());

        Piece piece = new DemoPiece(Color.WHITE);
        Console.WriteLine("Piece color: " + piece.GetColor());
        Console.WriteLine("Is king: " + piece.IsKing().ToString().ToLower());
        Console.WriteLine("Valid move a to c: " + piece.IsValidMove(a, c, new Board()).ToString().ToLower());
        Console.WriteLine("Valid move a to b: " + piece.IsValidMove(a, b, new Board()).ToString().ToLower());
    }
}

enum Color { WHITE, BLACK }

class Position
{
    public int Row { get; private set; }
    public int Col { get; private set; }

    public Position(int row, int col)
    {
        Row = row;
        Col = col;
    }

    public bool Equals(Position other)
    {
        return Row == other.Row && Col == other.Col;
    }
}

abstract class Piece
{
    protected Color color;

    protected Piece(Color color)
    {
        this.color = color;
    }

    public Color GetColor()
    {
        return color;
    }

    public virtual bool IsKing()
    {
        return false;
    }

    public abstract bool IsValidMove(Position fromPos, Position toPos, Board board);
}

class DemoPiece : Piece
{
    public DemoPiece(Color color) : base(color) { }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        return !fromPos.Equals(toPos);
    }
}

class Board
{
}

```

**go**

```go
package main

import "fmt"

type Color int

const (
	White Color = iota
	Black
)

func (c Color) String() string {
	if c == White {
		return "WHITE"
	}
	return "BLACK"
}

type Position struct {
	Row int
	Col int
}

func (p Position) Equals(other Position) bool {
	return p.Row == other.Row && p.Col == other.Col
}

type Piece interface {
	GetColor() Color
	IsKing() bool
	IsValidMove(from, to Position, board *Board) bool
}

type basePiece struct {
	color Color
}

func (p basePiece) GetColor() Color {
	return p.color
}

func (p basePiece) IsKing() bool {
	return false
}

type DemoPiece struct {
	basePiece
}

func (d *DemoPiece) IsValidMove(from, to Position, board *Board) bool {
	return !from.Equals(to)
}

type Board struct{}

func main() {
	a := Position{0, 4}
	b := Position{0, 4}
	c := Position{1, 4}
	fmt.Printf("a equals b: %v\n", a.Equals(b))
	fmt.Printf("a equals c: %v\n", a.Equals(c))

	var piece Piece = &DemoPiece{basePiece{color: White}}
	fmt.Printf("Piece color: %v\n", piece.GetColor())
	fmt.Printf("Is king: %v\n", piece.IsKing())
	fmt.Printf("Valid move a to c: %v\n", piece.IsValidMove(a, c, &Board{}))
	fmt.Printf("Valid move a to b: %v\n", piece.IsValidMove(a, b, &Board{}))
}

```

**King, Rook, Bishop and PieceFactory:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Board board = new Board();
        Piece king = PieceFactory.createPiece("KING", Color.WHITE);
        Piece rook = PieceFactory.createPiece("ROOK", Color.WHITE);
        Piece bishop = PieceFactory.createPiece("BISHOP", Color.BLACK);
        board.placePiece(new Position(0, 4), king);
        board.placePiece(new Position(0, 0), rook);
        board.placePiece(new Position(7, 5), bishop);

        System.out.println("King e1-e2: " + king.isValidMove(new Position(0, 4), new Position(1, 4), board));
        System.out.println("King e1-e3: " + king.isValidMove(new Position(0, 4), new Position(2, 4), board));
        System.out.println("Rook a1-d1: " + rook.isValidMove(new Position(0, 0), new Position(0, 3), board));
        System.out.println("Rook a1-f1 (king in the way): " + rook.isValidMove(new Position(0, 0), new Position(0, 5), board));
        System.out.println("Rook a1-b2: " + rook.isValidMove(new Position(0, 0), new Position(1, 1), board));
        System.out.println("Bishop f8-c5: " + bishop.isValidMove(new Position(7, 5), new Position(4, 2), board));
        System.out.println("King is king: " + king.isKing() + ", rook is king: " + rook.isKing());

        try {
            PieceFactory.createPiece("QUEEN", Color.WHITE);
        } catch (IllegalArgumentException e) {
            System.out.println("Error: " + e.getMessage());
        }
    }
}

class King extends Piece {
    King(Color color) { super(color); }

    @Override
    boolean isKing() { return true; }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        int rowDiff = Math.abs(to.row-from.row);
        int colDiff = Math.abs(to.col-from.col);
        return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
    }
}

class Rook extends Piece {
    Rook(Color color) { super(color); }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        if (from.row != to.row && from.col != to.col) return false;
        return board.isPathClear(from, to);
    }
}

class Bishop extends Piece {
    Bishop(Color color) { super(color); }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        int rowDiff = Math.abs(to.row-from.row);
        int colDiff = Math.abs(to.col-from.col);
        if (rowDiff != colDiff || rowDiff == 0) return false;
        return board.isPathClear(from, to);
    }
}

// Factory pattern: centralizes piece creation, useful later for loading a
// saved game from a compact notation where piece type arrives as plain text
class PieceFactory {
    static Piece createPiece(String type, Color color) {
        switch (type) {
            case "KING": return new King(color);
            case "ROOK": return new Rook(color);
            case "BISHOP": return new Bishop(color);
            default: throw new IllegalArgumentException("Unknown piece type: " + type);
        }
    }
}

enum Color { WHITE, BLACK }

class Position {
    int row;
    int col;

    Position(int row, int col) {
        this.row = row;
        this.col = col;
    }

    boolean equals(Position other) {
        return row == other.row && col == other.col;
    }
}

abstract class Piece {
    protected Color color;

    Piece(Color color) {
        this.color = color;
    }

    Color getColor() {
        return color;
    }

    boolean isKing() {
        return false;
    }

    abstract boolean isValidMove(Position from, Position to, Board board);
}

class Board {
    private Piece[][] squares = new Piece[8][8];

    void placePiece(Position pos, Piece piece) {
        squares[pos.row][pos.col] = piece;
    }

    Piece getPiece(Position pos) {
        return squares[pos.row][pos.col];
    }

    boolean isPathClear(Position from, Position to) {
        int rowStep = Integer.compare(to.row, from.row);
        int colStep = Integer.compare(to.col, from.col);
        int r = from.row + rowStep;
        int c = from.col + colStep;
        while (r != to.row || c != to.col) {
            if (squares[r][c] != null) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    void movePiece(Position from, Position to) {
        Piece piece = squares[from.row][from.col];
        squares[to.row][to.col] = piece;
        squares[from.row][from.col] = null;
    }

    Position findKing(Color color) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece piece = squares[r][c];
                if (piece != null && piece.isKing() && piece.getColor() == color) {
                    return new Position(r, c);
                }
            }
        }
        return null;
    }

    boolean isSquareAttacked(Position target, Color byColor) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece piece = squares[r][c];
                if (piece != null && piece.getColor() == byColor) {
                    if (piece.isValidMove(new Position(r, c), target, this)) return true;
                }
            }
        }
        return false;
    }
}

```

**python**

```python
from enum import Enum


class Color(Enum):
    WHITE = "WHITE"
    BLACK = "BLACK"


class Position:
    def __init__(self, row, col):
        self.row = row
        self.col = col

    def equals(self, other):
        return self.row == other.row and self.col == other.col


class Piece:
    def __init__(self, color):
        self.color = color

    def get_color(self):
        return self.color

    def is_king(self):
        return False

    def is_valid_move(self, from_pos, to_pos, board):
        raise NotImplementedError


class King(Piece):
    def is_king(self):
        return True

    def is_valid_move(self, from_pos, to_pos, board):
        row_diff = abs(to_pos.row-from_pos.row)
        col_diff = abs(to_pos.col-from_pos.col)
        return row_diff <= 1 and col_diff <= 1 and not (row_diff == 0 and col_diff == 0)


class Rook(Piece):
    def is_valid_move(self, from_pos, to_pos, board):
        if from_pos.row != to_pos.row and from_pos.col != to_pos.col:
            return False
        return board.is_path_clear(from_pos, to_pos)


class Bishop(Piece):
    def is_valid_move(self, from_pos, to_pos, board):
        row_diff = abs(to_pos.row-from_pos.row)
        col_diff = abs(to_pos.col-from_pos.col)
        if row_diff != col_diff or row_diff == 0:
            return False
        return board.is_path_clear(from_pos, to_pos)


# Factory pattern: centralizes piece creation, useful later for loading a
# saved game from a compact notation where piece type arrives as plain text
class PieceFactory:
    @staticmethod
    def create_piece(piece_type, color):
        if piece_type == "KING":
            return King(color)
        if piece_type == "ROOK":
            return Rook(color)
        if piece_type == "BISHOP":
            return Bishop(color)
        raise ValueError(f"Unknown piece type: {piece_type}")


class Board:
    def __init__(self):
        self.squares = [[None for _ in range(8)] for _ in range(8)]

    def place_piece(self, pos, piece):
        self.squares[pos.row][pos.col] = piece

    def get_piece(self, pos):
        return self.squares[pos.row][pos.col]

    def is_path_clear(self, from_pos, to_pos):
        row_step = (to_pos.row > from_pos.row)-(to_pos.row < from_pos.row)
        col_step = (to_pos.col > from_pos.col)-(to_pos.col < from_pos.col)
        r = from_pos.row + row_step
        c = from_pos.col + col_step
        while r != to_pos.row or c != to_pos.col:
            if self.squares[r][c] is not None:
                return False
            r += row_step
            c += col_step
        return True

    def move_piece(self, from_pos, to_pos):
        piece = self.squares[from_pos.row][from_pos.col]
        self.squares[to_pos.row][to_pos.col] = piece
        self.squares[from_pos.row][from_pos.col] = None

    def find_king(self, color):
        for r in range(8):
            for c in range(8):
                piece = self.squares[r][c]
                if piece is not None and piece.is_king() and piece.get_color() == color:
                    return Position(r, c)
        return None

    def is_square_attacked(self, target, by_color):
        for r in range(8):
            for c in range(8):
                piece = self.squares[r][c]
                if piece is not None and piece.get_color() == by_color:
                    if piece.is_valid_move(Position(r, c), target, self):
                        return True
        return False


def main():
    board = Board()
    king = PieceFactory.create_piece("KING", Color.WHITE)
    rook = PieceFactory.create_piece("ROOK", Color.WHITE)
    bishop = PieceFactory.create_piece("BISHOP", Color.BLACK)
    board.place_piece(Position(0, 4), king)
    board.place_piece(Position(0, 0), rook)
    board.place_piece(Position(7, 5), bishop)

    print(f"King e1-e2: {str(king.is_valid_move(Position(0, 4), Position(1, 4), board)).lower()}")
    print(f"King e1-e3: {str(king.is_valid_move(Position(0, 4), Position(2, 4), board)).lower()}")
    print(f"Rook a1-d1: {str(rook.is_valid_move(Position(0, 0), Position(0, 3), board)).lower()}")
    print(f"Rook a1-f1 (king in the way): {str(rook.is_valid_move(Position(0, 0), Position(0, 5), board)).lower()}")
    print(f"Rook a1-b2: {str(rook.is_valid_move(Position(0, 0), Position(1, 1), board)).lower()}")
    print(f"Bishop f8-c5: {str(bishop.is_valid_move(Position(7, 5), Position(4, 2), board)).lower()}")
    print(f"King is king: {str(king.is_king()).lower()}, rook is king: {str(rook.is_king()).lower()}")

    try:
        PieceFactory.create_piece("QUEEN", Color.WHITE)
    except ValueError as e:
        print(f"Error: {e}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <cmath>
#include <stdexcept>
using namespace std;

enum class Color { WHITE, BLACK };

string colorName(Color c) {
    return c == Color::WHITE ? "WHITE" : "BLACK";
}

class Position {
public:
    int row, col;
    Position(int row, int col) : row(row), col(col) {}

    bool equals(Position other) {
        return row == other.row && col == other.col;
    }
};

class Board;

class Piece {
protected:
    Color color;
public:
    Piece(Color color) : color(color) {}
    Color getColor() { return color; }
    virtual bool isKing() { return false; }
    virtual bool isValidMove(Position from, Position to, Board& board) = 0;
    virtual ~Piece() {}
};

class King : public Piece {
public:
    King(Color color) : Piece(color) {}
    bool isKing() override { return true; }
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Rook : public Piece {
public:
    Rook(Color color) : Piece(color) {}
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Bishop : public Piece {
public:
    Bishop(Color color) : Piece(color) {}
    bool isValidMove(Position from, Position to, Board& board) override;
};

// Factory pattern: centralizes piece creation, useful later for loading a
// saved game from a compact notation where piece type arrives as plain text
class PieceFactory {
public:
    static Piece* createPiece(string type, Color color) {
        if (type == "KING") return new King(color);
        if (type == "ROOK") return new Rook(color);
        if (type == "BISHOP") return new Bishop(color);
        throw invalid_argument("Unknown piece type: " + type);
    }
};

class Board {
private:
    Piece* squares[8][8];

public:
    Board() {
        for (int r = 0; r < 8; r++)
            for (int c = 0; c < 8; c++)
                squares[r][c] = nullptr;
    }

    void placePiece(Position pos, Piece* piece) {
        squares[pos.row][pos.col] = piece;
    }

    Piece* getPiece(Position pos) {
        return squares[pos.row][pos.col];
    }

    bool isPathClear(Position from, Position to) {
        int rowStep = (to.row > from.row)-(to.row < from.row);
        int colStep = (to.col > from.col)-(to.col < from.col);
        int r = from.row + rowStep;
        int c = from.col + colStep;
        while (r != to.row || c != to.col) {
            if (squares[r][c] != nullptr) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    void movePiece(Position from, Position to) {
        Piece* piece = squares[from.row][from.col];
        squares[to.row][to.col] = piece;
        squares[from.row][from.col] = nullptr;
    }

    Position findKing(Color color) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece* piece = squares[r][c];
                if (piece != nullptr && piece->isKing() && piece->getColor() == color) {
                    return Position(r, c);
                }
            }
        }
        return Position(-1, -1);
    }

    bool isSquareAttacked(Position target, Color byColor) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece* piece = squares[r][c];
                if (piece != nullptr && piece->getColor() == byColor) {
                    if (piece->isValidMove(Position(r, c), target, *this)) return true;
                }
            }
        }
        return false;
    }
};

bool King::isValidMove(Position from, Position to, Board& board) {
    int rowDiff = abs(to.row-from.row);
    int colDiff = abs(to.col-from.col);
    return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
}

bool Rook::isValidMove(Position from, Position to, Board& board) {
    if (from.row != to.row && from.col != to.col) return false;
    return board.isPathClear(from, to);
}

bool Bishop::isValidMove(Position from, Position to, Board& board) {
    int rowDiff = abs(to.row-from.row);
    int colDiff = abs(to.col-from.col);
    if (rowDiff != colDiff || rowDiff == 0) return false;
    return board.isPathClear(from, to);
}

int main() {
    cout << boolalpha;
    Board board;
    Piece* king = PieceFactory::createPiece("KING", Color::WHITE);
    Piece* rook = PieceFactory::createPiece("ROOK", Color::WHITE);
    Piece* bishop = PieceFactory::createPiece("BISHOP", Color::BLACK);
    board.placePiece(Position(0, 4), king);
    board.placePiece(Position(0, 0), rook);
    board.placePiece(Position(7, 5), bishop);

    cout << "King e1-e2: " << king->isValidMove(Position(0, 4), Position(1, 4), board) << endl;
    cout << "King e1-e3: " << king->isValidMove(Position(0, 4), Position(2, 4), board) << endl;
    cout << "Rook a1-d1: " << rook->isValidMove(Position(0, 0), Position(0, 3), board) << endl;
    cout << "Rook a1-f1 (king in the way): " << rook->isValidMove(Position(0, 0), Position(0, 5), board) << endl;
    cout << "Rook a1-b2: " << rook->isValidMove(Position(0, 0), Position(1, 1), board) << endl;
    cout << "Bishop f8-c5: " << bishop->isValidMove(Position(7, 5), Position(4, 2), board) << endl;
    cout << "King is king: " << king->isKing() << ", rook is king: " << rook->isKing() << endl;

    try {
        PieceFactory::createPiece("QUEEN", Color::WHITE);
    } catch (const invalid_argument& e) {
        cout << "Error: " << e.what() << endl;
    }

    delete king;
    delete rook;
    delete bishop;
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        Board board = new Board();
        Piece king = PieceFactory.CreatePiece("KING", Color.WHITE);
        Piece rook = PieceFactory.CreatePiece("ROOK", Color.WHITE);
        Piece bishop = PieceFactory.CreatePiece("BISHOP", Color.BLACK);
        board.PlacePiece(new Position(0, 4), king);
        board.PlacePiece(new Position(0, 0), rook);
        board.PlacePiece(new Position(7, 5), bishop);

        Console.WriteLine("King e1-e2: " + king.IsValidMove(new Position(0, 4), new Position(1, 4), board).ToString().ToLower());
        Console.WriteLine("King e1-e3: " + king.IsValidMove(new Position(0, 4), new Position(2, 4), board).ToString().ToLower());
        Console.WriteLine("Rook a1-d1: " + rook.IsValidMove(new Position(0, 0), new Position(0, 3), board).ToString().ToLower());
        Console.WriteLine("Rook a1-f1 (king in the way): " + rook.IsValidMove(new Position(0, 0), new Position(0, 5), board).ToString().ToLower());
        Console.WriteLine("Rook a1-b2: " + rook.IsValidMove(new Position(0, 0), new Position(1, 1), board).ToString().ToLower());
        Console.WriteLine("Bishop f8-c5: " + bishop.IsValidMove(new Position(7, 5), new Position(4, 2), board).ToString().ToLower());
        Console.WriteLine("King is king: " + king.IsKing().ToString().ToLower() + ", rook is king: " + rook.IsKing().ToString().ToLower());

        try
        {
            PieceFactory.CreatePiece("QUEEN", Color.WHITE);
        }
        catch (ArgumentException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
    }
}

class King : Piece
{
    public King(Color color) : base(color) { }

    public override bool IsKing()
    {
        return true;
    }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        int rowDiff = Math.Abs(toPos.Row - fromPos.Row);
        int colDiff = Math.Abs(toPos.Col - fromPos.Col);
        return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
    }
}

class Rook : Piece
{
    public Rook(Color color) : base(color) { }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        if (fromPos.Row != toPos.Row && fromPos.Col != toPos.Col) return false;
        return board.IsPathClear(fromPos, toPos);
    }
}

class Bishop : Piece
{
    public Bishop(Color color) : base(color) { }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        int rowDiff = Math.Abs(toPos.Row - fromPos.Row);
        int colDiff = Math.Abs(toPos.Col - fromPos.Col);
        if (rowDiff != colDiff || rowDiff == 0) return false;
        return board.IsPathClear(fromPos, toPos);
    }
}

static class PieceFactory
{
    public static Piece CreatePiece(string type, Color color)
    {
        switch (type)
        {
            case "KING": return new King(color);
            case "ROOK": return new Rook(color);
            case "BISHOP": return new Bishop(color);
            default: throw new ArgumentException("Unknown piece type: " + type);
        }
    }
}

enum Color { WHITE, BLACK }

class Position
{
    public int Row { get; private set; }
    public int Col { get; private set; }

    public Position(int row, int col)
    {
        Row = row;
        Col = col;
    }

    public bool Equals(Position other)
    {
        return Row == other.Row && Col == other.Col;
    }
}

abstract class Piece
{
    protected Color color;

    protected Piece(Color color)
    {
        this.color = color;
    }

    public Color GetColor()
    {
        return color;
    }

    public virtual bool IsKing()
    {
        return false;
    }

    public abstract bool IsValidMove(Position fromPos, Position toPos, Board board);
}

class Board
{
    private Piece[,] squares = new Piece[8, 8];

    public void PlacePiece(Position pos, Piece piece)
    {
        squares[pos.Row, pos.Col] = piece;
    }

    public Piece GetPiece(Position pos)
    {
        return squares[pos.Row, pos.Col];
    }

    public bool IsPathClear(Position fromPos, Position toPos)
    {
        int rowStep = Math.Sign(toPos.Row - fromPos.Row);
        int colStep = Math.Sign(toPos.Col - fromPos.Col);
        int r = fromPos.Row + rowStep;
        int c = fromPos.Col + colStep;
        while (r != toPos.Row || c != toPos.Col)
        {
            if (squares[r, c] != null) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    public void MovePiece(Position fromPos, Position toPos)
    {
        Piece piece = squares[fromPos.Row, fromPos.Col];
        squares[toPos.Row, toPos.Col] = piece;
        squares[fromPos.Row, fromPos.Col] = null;
    }

    public Position FindKing(Color color)
    {
        for (int r = 0; r < 8; r++)
        {
            for (int c = 0; c < 8; c++)
            {
                Piece piece = squares[r, c];
                if (piece != null && piece.IsKing() && piece.GetColor() == color)
                {
                    return new Position(r, c);
                }
            }
        }
        return null;
    }

    public bool IsSquareAttacked(Position target, Color byColor)
    {
        for (int r = 0; r < 8; r++)
        {
            for (int c = 0; c < 8; c++)
            {
                Piece piece = squares[r, c];
                if (piece != null && piece.GetColor() == byColor)
                {
                    if (piece.IsValidMove(new Position(r, c), target, this)) return true;
                }
            }
        }
        return false;
    }
}

```

**go**

```go
package main

import "fmt"

type King struct {
	basePiece
}

func NewKing(color Color) *King {
	return &King{basePiece{color: color}}
}

func (k *King) IsKing() bool {
	return true
}

func (k *King) IsValidMove(from, to Position, board *Board) bool {
	rowDiff := abs(to.Row - from.Row)
	colDiff := abs(to.Col - from.Col)
	return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0)
}

type Rook struct {
	basePiece
}

func NewRook(color Color) *Rook {
	return &Rook{basePiece{color: color}}
}

func (r *Rook) IsValidMove(from, to Position, board *Board) bool {
	if from.Row != to.Row && from.Col != to.Col {
		return false
	}
	return board.IsPathClear(from, to)
}

type Bishop struct {
	basePiece
}

func NewBishop(color Color) *Bishop {
	return &Bishop{basePiece{color: color}}
}

func (b *Bishop) IsValidMove(from, to Position, board *Board) bool {
	rowDiff := abs(to.Row - from.Row)
	colDiff := abs(to.Col - from.Col)
	if rowDiff != colDiff || rowDiff == 0 {
		return false
	}
	return board.IsPathClear(from, to)
}

type PieceFactory struct{}

func (PieceFactory) CreatePiece(pieceType string, color Color) (Piece, error) {
	switch pieceType {
	case "KING":
		return NewKing(color), nil
	case "ROOK":
		return NewRook(color), nil
	case "BISHOP":
		return NewBishop(color), nil
	default:
		return nil, fmt.Errorf("Unknown piece type: %s", pieceType)
	}
}

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}

type Color int

const (
	White Color = iota
	Black
)

func (c Color) String() string {
	if c == White {
		return "WHITE"
	}
	return "BLACK"
}

type Position struct {
	Row int
	Col int
}

func (p Position) Equals(other Position) bool {
	return p.Row == other.Row && p.Col == other.Col
}

type Piece interface {
	GetColor() Color
	IsKing() bool
	IsValidMove(from, to Position, board *Board) bool
}

type basePiece struct {
	color Color
}

func (p basePiece) GetColor() Color {
	return p.color
}

func (p basePiece) IsKing() bool {
	return false
}

type Board struct {
	squares [8][8]Piece
}

func NewBoard() *Board {
	return &Board{}
}

func compare(a, b int) int {
	if a < b {
		return -1
	}
	if a > b {
		return 1
	}
	return 0
}

func (b *Board) PlacePiece(pos Position, piece Piece) {
	b.squares[pos.Row][pos.Col] = piece
}

func (b *Board) GetPiece(pos Position) Piece {
	return b.squares[pos.Row][pos.Col]
}

func (b *Board) IsPathClear(from, to Position) bool {
	rowStep := compare(to.Row, from.Row)
	colStep := compare(to.Col, from.Col)
	r := from.Row + rowStep
	c := from.Col + colStep
	for r != to.Row || c != to.Col {
		if b.squares[r][c] != nil {
			return false
		}
		r += rowStep
		c += colStep
	}
	return true
}

func (b *Board) MovePiece(from, to Position) {
	piece := b.squares[from.Row][from.Col]
	b.squares[to.Row][to.Col] = piece
	b.squares[from.Row][from.Col] = nil
}

func (b *Board) FindKing(color Color) *Position {
	for r := 0; r < 8; r++ {
		for c := 0; c < 8; c++ {
			piece := b.squares[r][c]
			if piece != nil && piece.IsKing() && piece.GetColor() == color {
				return &Position{r, c}
			}
		}
	}
	return nil
}

func (b *Board) IsSquareAttacked(target Position, byColor Color) bool {
	for r := 0; r < 8; r++ {
		for c := 0; c < 8; c++ {
			piece := b.squares[r][c]
			if piece != nil && piece.GetColor() == byColor {
				if piece.IsValidMove(Position{r, c}, target, b) {
					return true
				}
			}
		}
	}
	return false
}

func main() {
	board := NewBoard()
	factory := PieceFactory{}
	king, _ := factory.CreatePiece("KING", White)
	rook, _ := factory.CreatePiece("ROOK", White)
	bishop, _ := factory.CreatePiece("BISHOP", Black)
	board.PlacePiece(Position{0, 4}, king)
	board.PlacePiece(Position{0, 0}, rook)
	board.PlacePiece(Position{7, 5}, bishop)

	fmt.Printf("King e1-e2: %v\n", king.IsValidMove(Position{0, 4}, Position{1, 4}, board))
	fmt.Printf("King e1-e3: %v\n", king.IsValidMove(Position{0, 4}, Position{2, 4}, board))
	fmt.Printf("Rook a1-d1: %v\n", rook.IsValidMove(Position{0, 0}, Position{0, 3}, board))
	fmt.Printf("Rook a1-f1 (king in the way): %v\n", rook.IsValidMove(Position{0, 0}, Position{0, 5}, board))
	fmt.Printf("Rook a1-b2: %v\n", rook.IsValidMove(Position{0, 0}, Position{1, 1}, board))
	fmt.Printf("Bishop f8-c5: %v\n", bishop.IsValidMove(Position{7, 5}, Position{4, 2}, board))
	fmt.Printf("King is king: %v, rook is king: %v\n", king.IsKing(), rook.IsKing())

	if _, err := factory.CreatePiece("QUEEN", White); err != nil {
		fmt.Println("Error: " + err.Error())
	}
}

```

**Board:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Board board = new Board();
        board.placePiece(new Position(0, 4), new King(Color.WHITE));
        board.placePiece(new Position(7, 4), new King(Color.BLACK));
        board.placePiece(new Position(7, 0), new Rook(Color.BLACK));
        board.placePiece(new Position(0, 2), new Bishop(Color.WHITE));

        Position whiteKing = board.findKing(Color.WHITE);
        System.out.println("White king at row " + whiteKing.row + ", col " + whiteKing.col);
        System.out.println("Path a8-d8 clear: " + board.isPathClear(new Position(7, 0), new Position(7, 3)));
        System.out.println("Path a8-h8 clear: " + board.isPathClear(new Position(7, 0), new Position(7, 7)));

        board.movePiece(new Position(7, 0), new Position(0, 0));
        System.out.println("a8 empty after move: " + (board.getPiece(new Position(7, 0)) == null));
        System.out.println("White king attacked (bishop blocks): " + board.isSquareAttacked(whiteKing, Color.BLACK));

        board.movePiece(new Position(0, 2), new Position(1, 3));
        System.out.println("White king attacked (bishop moved): " + board.isSquareAttacked(whiteKing, Color.BLACK));
    }
}

class Board {
    private Piece[][] squares = new Piece[8][8];

    void placePiece(Position pos, Piece piece) {
        squares[pos.row][pos.col] = piece;
    }

    Piece getPiece(Position pos) {
        return squares[pos.row][pos.col];
    }

    boolean isPathClear(Position from, Position to) {
        int rowStep = Integer.compare(to.row, from.row);
        int colStep = Integer.compare(to.col, from.col);
        int r = from.row + rowStep;
        int c = from.col + colStep;
        while (r != to.row || c != to.col) {
            if (squares[r][c] != null) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    void movePiece(Position from, Position to) {
        Piece piece = squares[from.row][from.col];
        squares[to.row][to.col] = piece;
        squares[from.row][from.col] = null;
    }

    Position findKing(Color color) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece piece = squares[r][c];
                if (piece != null && piece.isKing() && piece.getColor() == color) {
                    return new Position(r, c);
                }
            }
        }
        return null;
    }

    boolean isSquareAttacked(Position target, Color byColor) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece piece = squares[r][c];
                if (piece != null && piece.getColor() == byColor) {
                    if (piece.isValidMove(new Position(r, c), target, this)) return true;
                }
            }
        }
        return false;
    }
}

enum Color { WHITE, BLACK }

class Position {
    int row;
    int col;

    Position(int row, int col) {
        this.row = row;
        this.col = col;
    }

    boolean equals(Position other) {
        return row == other.row && col == other.col;
    }
}

abstract class Piece {
    protected Color color;

    Piece(Color color) {
        this.color = color;
    }

    Color getColor() {
        return color;
    }

    boolean isKing() {
        return false;
    }

    abstract boolean isValidMove(Position from, Position to, Board board);
}

class King extends Piece {
    King(Color color) { super(color); }

    @Override
    boolean isKing() { return true; }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        int rowDiff = Math.abs(to.row-from.row);
        int colDiff = Math.abs(to.col-from.col);
        return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
    }
}

class Rook extends Piece {
    Rook(Color color) { super(color); }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        if (from.row != to.row && from.col != to.col) return false;
        return board.isPathClear(from, to);
    }
}

class Bishop extends Piece {
    Bishop(Color color) { super(color); }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        int rowDiff = Math.abs(to.row-from.row);
        int colDiff = Math.abs(to.col-from.col);
        if (rowDiff != colDiff || rowDiff == 0) return false;
        return board.isPathClear(from, to);
    }
}

```

**python**

```python
from enum import Enum


class Board:
    def __init__(self):
        self.squares = [[None for _ in range(8)] for _ in range(8)]

    def place_piece(self, pos, piece):
        self.squares[pos.row][pos.col] = piece

    def get_piece(self, pos):
        return self.squares[pos.row][pos.col]

    def is_path_clear(self, from_pos, to_pos):
        row_step = (to_pos.row > from_pos.row)-(to_pos.row < from_pos.row)
        col_step = (to_pos.col > from_pos.col)-(to_pos.col < from_pos.col)
        r = from_pos.row + row_step
        c = from_pos.col + col_step
        while r != to_pos.row or c != to_pos.col:
            if self.squares[r][c] is not None:
                return False
            r += row_step
            c += col_step
        return True

    def move_piece(self, from_pos, to_pos):
        piece = self.squares[from_pos.row][from_pos.col]
        self.squares[to_pos.row][to_pos.col] = piece
        self.squares[from_pos.row][from_pos.col] = None

    def find_king(self, color):
        for r in range(8):
            for c in range(8):
                piece = self.squares[r][c]
                if piece is not None and piece.is_king() and piece.get_color() == color:
                    return Position(r, c)
        return None

    def is_square_attacked(self, target, by_color):
        for r in range(8):
            for c in range(8):
                piece = self.squares[r][c]
                if piece is not None and piece.get_color() == by_color:
                    if piece.is_valid_move(Position(r, c), target, self):
                        return True
        return False


class Color(Enum):
    WHITE = "WHITE"
    BLACK = "BLACK"


class Position:
    def __init__(self, row, col):
        self.row = row
        self.col = col

    def equals(self, other):
        return self.row == other.row and self.col == other.col


class Piece:
    def __init__(self, color):
        self.color = color

    def get_color(self):
        return self.color

    def is_king(self):
        return False

    def is_valid_move(self, from_pos, to_pos, board):
        raise NotImplementedError


class King(Piece):
    def is_king(self):
        return True

    def is_valid_move(self, from_pos, to_pos, board):
        row_diff = abs(to_pos.row-from_pos.row)
        col_diff = abs(to_pos.col-from_pos.col)
        return row_diff <= 1 and col_diff <= 1 and not (row_diff == 0 and col_diff == 0)


class Rook(Piece):
    def is_valid_move(self, from_pos, to_pos, board):
        if from_pos.row != to_pos.row and from_pos.col != to_pos.col:
            return False
        return board.is_path_clear(from_pos, to_pos)


class Bishop(Piece):
    def is_valid_move(self, from_pos, to_pos, board):
        row_diff = abs(to_pos.row-from_pos.row)
        col_diff = abs(to_pos.col-from_pos.col)
        if row_diff != col_diff or row_diff == 0:
            return False
        return board.is_path_clear(from_pos, to_pos)


def main():
    board = Board()
    board.place_piece(Position(0, 4), King(Color.WHITE))
    board.place_piece(Position(7, 4), King(Color.BLACK))
    board.place_piece(Position(7, 0), Rook(Color.BLACK))
    board.place_piece(Position(0, 2), Bishop(Color.WHITE))

    white_king = board.find_king(Color.WHITE)
    print(f"White king at row {white_king.row}, col {white_king.col}")
    print(f"Path a8-d8 clear: {str(board.is_path_clear(Position(7, 0), Position(7, 3))).lower()}")
    print(f"Path a8-h8 clear: {str(board.is_path_clear(Position(7, 0), Position(7, 7))).lower()}")

    board.move_piece(Position(7, 0), Position(0, 0))
    print(f"a8 empty after move: {str(board.get_piece(Position(7, 0)) is None).lower()}")
    print(f"White king attacked (bishop blocks): {str(board.is_square_attacked(white_king, Color.BLACK)).lower()}")

    board.move_piece(Position(0, 2), Position(1, 3))
    print(f"White king attacked (bishop moved): {str(board.is_square_attacked(white_king, Color.BLACK)).lower()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <cmath>
#include <stdexcept>
using namespace std;

enum class Color { WHITE, BLACK };

string colorName(Color c) {
    return c == Color::WHITE ? "WHITE" : "BLACK";
}

class Position {
public:
    int row, col;
    Position(int row, int col) : row(row), col(col) {}

    bool equals(Position other) {
        return row == other.row && col == other.col;
    }
};

class Board;

class Piece {
protected:
    Color color;
public:
    Piece(Color color) : color(color) {}
    Color getColor() { return color; }
    virtual bool isKing() { return false; }
    virtual bool isValidMove(Position from, Position to, Board& board) = 0;
    virtual ~Piece() {}
};

class King : public Piece {
public:
    King(Color color) : Piece(color) {}
    bool isKing() override { return true; }
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Rook : public Piece {
public:
    Rook(Color color) : Piece(color) {}
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Bishop : public Piece {
public:
    Bishop(Color color) : Piece(color) {}
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Board {
private:
    Piece* squares[8][8];

public:
    Board() {
        for (int r = 0; r < 8; r++)
            for (int c = 0; c < 8; c++)
                squares[r][c] = nullptr;
    }

    void placePiece(Position pos, Piece* piece) {
        squares[pos.row][pos.col] = piece;
    }

    Piece* getPiece(Position pos) {
        return squares[pos.row][pos.col];
    }

    bool isPathClear(Position from, Position to) {
        int rowStep = (to.row > from.row)-(to.row < from.row);
        int colStep = (to.col > from.col)-(to.col < from.col);
        int r = from.row + rowStep;
        int c = from.col + colStep;
        while (r != to.row || c != to.col) {
            if (squares[r][c] != nullptr) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    void movePiece(Position from, Position to) {
        Piece* piece = squares[from.row][from.col];
        squares[to.row][to.col] = piece;
        squares[from.row][from.col] = nullptr;
    }

    Position findKing(Color color) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece* piece = squares[r][c];
                if (piece != nullptr && piece->isKing() && piece->getColor() == color) {
                    return Position(r, c);
                }
            }
        }
        return Position(-1, -1);
    }

    bool isSquareAttacked(Position target, Color byColor) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece* piece = squares[r][c];
                if (piece != nullptr && piece->getColor() == byColor) {
                    if (piece->isValidMove(Position(r, c), target, *this)) return true;
                }
            }
        }
        return false;
    }
};

bool King::isValidMove(Position from, Position to, Board& board) {
    int rowDiff = abs(to.row-from.row);
    int colDiff = abs(to.col-from.col);
    return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
}

bool Rook::isValidMove(Position from, Position to, Board& board) {
    if (from.row != to.row && from.col != to.col) return false;
    return board.isPathClear(from, to);
}

bool Bishop::isValidMove(Position from, Position to, Board& board) {
    int rowDiff = abs(to.row-from.row);
    int colDiff = abs(to.col-from.col);
    if (rowDiff != colDiff || rowDiff == 0) return false;
    return board.isPathClear(from, to);
}

int main() {
    cout << boolalpha;
    Board board;
    King whiteKingPiece(Color::WHITE);
    King blackKingPiece(Color::BLACK);
    Rook blackRook(Color::BLACK);
    Bishop whiteBishop(Color::WHITE);
    board.placePiece(Position(0, 4), &whiteKingPiece);
    board.placePiece(Position(7, 4), &blackKingPiece);
    board.placePiece(Position(7, 0), &blackRook);
    board.placePiece(Position(0, 2), &whiteBishop);

    Position whiteKing = board.findKing(Color::WHITE);
    cout << "White king at row " << whiteKing.row << ", col " << whiteKing.col << endl;
    cout << "Path a8-d8 clear: " << board.isPathClear(Position(7, 0), Position(7, 3)) << endl;
    cout << "Path a8-h8 clear: " << board.isPathClear(Position(7, 0), Position(7, 7)) << endl;

    board.movePiece(Position(7, 0), Position(0, 0));
    cout << "a8 empty after move: " << (board.getPiece(Position(7, 0)) == nullptr) << endl;
    cout << "White king attacked (bishop blocks): " << board.isSquareAttacked(whiteKing, Color::BLACK) << endl;

    board.movePiece(Position(0, 2), Position(1, 3));
    cout << "White king attacked (bishop moved): " << board.isSquareAttacked(whiteKing, Color::BLACK) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        Board board = new Board();
        board.PlacePiece(new Position(0, 4), new King(Color.WHITE));
        board.PlacePiece(new Position(7, 4), new King(Color.BLACK));
        board.PlacePiece(new Position(7, 0), new Rook(Color.BLACK));
        board.PlacePiece(new Position(0, 2), new Bishop(Color.WHITE));

        Position whiteKing = board.FindKing(Color.WHITE);
        Console.WriteLine("White king at row " + whiteKing.Row + ", col " + whiteKing.Col);
        Console.WriteLine("Path a8-d8 clear: " + board.IsPathClear(new Position(7, 0), new Position(7, 3)).ToString().ToLower());
        Console.WriteLine("Path a8-h8 clear: " + board.IsPathClear(new Position(7, 0), new Position(7, 7)).ToString().ToLower());

        board.MovePiece(new Position(7, 0), new Position(0, 0));
        Console.WriteLine("a8 empty after move: " + (board.GetPiece(new Position(7, 0)) == null).ToString().ToLower());
        Console.WriteLine("White king attacked (bishop blocks): " + board.IsSquareAttacked(whiteKing, Color.BLACK).ToString().ToLower());

        board.MovePiece(new Position(0, 2), new Position(1, 3));
        Console.WriteLine("White king attacked (bishop moved): " + board.IsSquareAttacked(whiteKing, Color.BLACK).ToString().ToLower());
    }
}

class Board
{
    private Piece[,] squares = new Piece[8, 8];

    public void PlacePiece(Position pos, Piece piece)
    {
        squares[pos.Row, pos.Col] = piece;
    }

    public Piece GetPiece(Position pos)
    {
        return squares[pos.Row, pos.Col];
    }

    public bool IsPathClear(Position fromPos, Position toPos)
    {
        int rowStep = Math.Sign(toPos.Row - fromPos.Row);
        int colStep = Math.Sign(toPos.Col - fromPos.Col);
        int r = fromPos.Row + rowStep;
        int c = fromPos.Col + colStep;
        while (r != toPos.Row || c != toPos.Col)
        {
            if (squares[r, c] != null) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    public void MovePiece(Position fromPos, Position toPos)
    {
        Piece piece = squares[fromPos.Row, fromPos.Col];
        squares[toPos.Row, toPos.Col] = piece;
        squares[fromPos.Row, fromPos.Col] = null;
    }

    public Position FindKing(Color color)
    {
        for (int r = 0; r < 8; r++)
        {
            for (int c = 0; c < 8; c++)
            {
                Piece piece = squares[r, c];
                if (piece != null && piece.IsKing() && piece.GetColor() == color)
                {
                    return new Position(r, c);
                }
            }
        }
        return null;
    }

    public bool IsSquareAttacked(Position target, Color byColor)
    {
        for (int r = 0; r < 8; r++)
        {
            for (int c = 0; c < 8; c++)
            {
                Piece piece = squares[r, c];
                if (piece != null && piece.GetColor() == byColor)
                {
                    if (piece.IsValidMove(new Position(r, c), target, this)) return true;
                }
            }
        }
        return false;
    }
}

enum Color { WHITE, BLACK }

class Position
{
    public int Row { get; private set; }
    public int Col { get; private set; }

    public Position(int row, int col)
    {
        Row = row;
        Col = col;
    }

    public bool Equals(Position other)
    {
        return Row == other.Row && Col == other.Col;
    }
}

abstract class Piece
{
    protected Color color;

    protected Piece(Color color)
    {
        this.color = color;
    }

    public Color GetColor()
    {
        return color;
    }

    public virtual bool IsKing()
    {
        return false;
    }

    public abstract bool IsValidMove(Position fromPos, Position toPos, Board board);
}

class King : Piece
{
    public King(Color color) : base(color) { }

    public override bool IsKing()
    {
        return true;
    }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        int rowDiff = Math.Abs(toPos.Row - fromPos.Row);
        int colDiff = Math.Abs(toPos.Col - fromPos.Col);
        return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
    }
}

class Rook : Piece
{
    public Rook(Color color) : base(color) { }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        if (fromPos.Row != toPos.Row && fromPos.Col != toPos.Col) return false;
        return board.IsPathClear(fromPos, toPos);
    }
}

class Bishop : Piece
{
    public Bishop(Color color) : base(color) { }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        int rowDiff = Math.Abs(toPos.Row - fromPos.Row);
        int colDiff = Math.Abs(toPos.Col - fromPos.Col);
        if (rowDiff != colDiff || rowDiff == 0) return false;
        return board.IsPathClear(fromPos, toPos);
    }
}

```

**go**

```go
package main

import "fmt"

type Board struct {
	squares [8][8]Piece
}

func NewBoard() *Board {
	return &Board{}
}

func compare(a, b int) int {
	if a < b {
		return -1
	}
	if a > b {
		return 1
	}
	return 0
}

func (b *Board) PlacePiece(pos Position, piece Piece) {
	b.squares[pos.Row][pos.Col] = piece
}

func (b *Board) GetPiece(pos Position) Piece {
	return b.squares[pos.Row][pos.Col]
}

func (b *Board) IsPathClear(from, to Position) bool {
	rowStep := compare(to.Row, from.Row)
	colStep := compare(to.Col, from.Col)
	r := from.Row + rowStep
	c := from.Col + colStep
	for r != to.Row || c != to.Col {
		if b.squares[r][c] != nil {
			return false
		}
		r += rowStep
		c += colStep
	}
	return true
}

func (b *Board) MovePiece(from, to Position) {
	piece := b.squares[from.Row][from.Col]
	b.squares[to.Row][to.Col] = piece
	b.squares[from.Row][from.Col] = nil
}

func (b *Board) FindKing(color Color) *Position {
	for r := 0; r < 8; r++ {
		for c := 0; c < 8; c++ {
			piece := b.squares[r][c]
			if piece != nil && piece.IsKing() && piece.GetColor() == color {
				return &Position{r, c}
			}
		}
	}
	return nil
}

func (b *Board) IsSquareAttacked(target Position, byColor Color) bool {
	for r := 0; r < 8; r++ {
		for c := 0; c < 8; c++ {
			piece := b.squares[r][c]
			if piece != nil && piece.GetColor() == byColor {
				if piece.IsValidMove(Position{r, c}, target, b) {
					return true
				}
			}
		}
	}
	return false
}

type Color int

const (
	White Color = iota
	Black
)

func (c Color) String() string {
	if c == White {
		return "WHITE"
	}
	return "BLACK"
}

type Position struct {
	Row int
	Col int
}

func (p Position) Equals(other Position) bool {
	return p.Row == other.Row && p.Col == other.Col
}

type Piece interface {
	GetColor() Color
	IsKing() bool
	IsValidMove(from, to Position, board *Board) bool
}

type basePiece struct {
	color Color
}

func (p basePiece) GetColor() Color {
	return p.color
}

func (p basePiece) IsKing() bool {
	return false
}

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}

type King struct {
	basePiece
}

func NewKing(color Color) *King {
	return &King{basePiece{color: color}}
}

func (k *King) IsKing() bool {
	return true
}

func (k *King) IsValidMove(from, to Position, board *Board) bool {
	rowDiff := abs(to.Row - from.Row)
	colDiff := abs(to.Col - from.Col)
	return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0)
}

type Rook struct {
	basePiece
}

func NewRook(color Color) *Rook {
	return &Rook{basePiece{color: color}}
}

func (r *Rook) IsValidMove(from, to Position, board *Board) bool {
	if from.Row != to.Row && from.Col != to.Col {
		return false
	}
	return board.IsPathClear(from, to)
}

type Bishop struct {
	basePiece
}

func NewBishop(color Color) *Bishop {
	return &Bishop{basePiece{color: color}}
}

func (b *Bishop) IsValidMove(from, to Position, board *Board) bool {
	rowDiff := abs(to.Row - from.Row)
	colDiff := abs(to.Col - from.Col)
	if rowDiff != colDiff || rowDiff == 0 {
		return false
	}
	return board.IsPathClear(from, to)
}

func main() {
	board := NewBoard()
	board.PlacePiece(Position{0, 4}, NewKing(White))
	board.PlacePiece(Position{7, 4}, NewKing(Black))
	board.PlacePiece(Position{7, 0}, NewRook(Black))
	board.PlacePiece(Position{0, 2}, NewBishop(White))

	whiteKing := board.FindKing(White)
	fmt.Printf("White king at row %d, col %d\n", whiteKing.Row, whiteKing.Col)
	fmt.Printf("Path a8-d8 clear: %v\n", board.IsPathClear(Position{7, 0}, Position{7, 3}))
	fmt.Printf("Path a8-h8 clear: %v\n", board.IsPathClear(Position{7, 0}, Position{7, 7}))

	board.MovePiece(Position{7, 0}, Position{0, 0})
	fmt.Printf("a8 empty after move: %v\n", board.GetPiece(Position{7, 0}) == nil)
	fmt.Printf("White king attacked (bishop blocks): %v\n", board.IsSquareAttacked(*whiteKing, Black))

	board.MovePiece(Position{0, 2}, Position{1, 3})
	fmt.Printf("White king attacked (bishop moved): %v\n", board.IsSquareAttacked(*whiteKing, Black))
}

```

**MoveCommand:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Board board = new Board();
        Position a1 = new Position(0, 0);
        Position f1 = new Position(0, 5);
        board.placePiece(a1, new Rook(Color.WHITE));
        board.placePiece(f1, new Bishop(Color.BLACK));

        MoveCommand move = new MoveCommand(board, a1, f1);
        move.execute();
        System.out.println("After execute, a1 empty: " + (board.getPiece(a1) == null));
        System.out.println("After execute, f1 holds: " + board.getPiece(f1).getColor());

        move.undo();
        System.out.println("After undo, a1 holds: " + board.getPiece(a1).getColor());
        System.out.println("After undo, f1 holds: " + board.getPiece(f1).getColor());
    }
}

// Command pattern: a move is captured as an object that can both execute
// and undo itself, essential for safely testing "would this leave my king in check"
class MoveCommand {
    private Board board;
    private Position from;
    private Position to;
    private Piece movedPiece;
    private Piece capturedPiece;

    MoveCommand(Board board, Position from, Position to) {
        this.board = board;
        this.from = from;
        this.to = to;
    }

    void execute() {
        movedPiece = board.getPiece(from);
        capturedPiece = board.getPiece(to);
        board.movePiece(from, to);
    }

    void undo() {
        board.placePiece(from, movedPiece);
        board.placePiece(to, capturedPiece);
    }
}

enum Color { WHITE, BLACK }

class Position {
    int row;
    int col;

    Position(int row, int col) {
        this.row = row;
        this.col = col;
    }

    boolean equals(Position other) {
        return row == other.row && col == other.col;
    }
}

abstract class Piece {
    protected Color color;

    Piece(Color color) {
        this.color = color;
    }

    Color getColor() {
        return color;
    }

    boolean isKing() {
        return false;
    }

    abstract boolean isValidMove(Position from, Position to, Board board);
}

class King extends Piece {
    King(Color color) { super(color); }

    @Override
    boolean isKing() { return true; }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        int rowDiff = Math.abs(to.row-from.row);
        int colDiff = Math.abs(to.col-from.col);
        return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
    }
}

class Rook extends Piece {
    Rook(Color color) { super(color); }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        if (from.row != to.row && from.col != to.col) return false;
        return board.isPathClear(from, to);
    }
}

class Bishop extends Piece {
    Bishop(Color color) { super(color); }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        int rowDiff = Math.abs(to.row-from.row);
        int colDiff = Math.abs(to.col-from.col);
        if (rowDiff != colDiff || rowDiff == 0) return false;
        return board.isPathClear(from, to);
    }
}

class Board {
    private Piece[][] squares = new Piece[8][8];

    void placePiece(Position pos, Piece piece) {
        squares[pos.row][pos.col] = piece;
    }

    Piece getPiece(Position pos) {
        return squares[pos.row][pos.col];
    }

    boolean isPathClear(Position from, Position to) {
        int rowStep = Integer.compare(to.row, from.row);
        int colStep = Integer.compare(to.col, from.col);
        int r = from.row + rowStep;
        int c = from.col + colStep;
        while (r != to.row || c != to.col) {
            if (squares[r][c] != null) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    void movePiece(Position from, Position to) {
        Piece piece = squares[from.row][from.col];
        squares[to.row][to.col] = piece;
        squares[from.row][from.col] = null;
    }

    Position findKing(Color color) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece piece = squares[r][c];
                if (piece != null && piece.isKing() && piece.getColor() == color) {
                    return new Position(r, c);
                }
            }
        }
        return null;
    }

    boolean isSquareAttacked(Position target, Color byColor) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece piece = squares[r][c];
                if (piece != null && piece.getColor() == byColor) {
                    if (piece.isValidMove(new Position(r, c), target, this)) return true;
                }
            }
        }
        return false;
    }
}

```

**python**

```python
from enum import Enum


# Command pattern: a move is captured as an object that can both execute
# and undo itself, essential for safely testing "would this leave my king in check"
class MoveCommand:
    def __init__(self, board, from_pos, to_pos):
        self.board = board
        self.from_pos = from_pos
        self.to_pos = to_pos
        self.moved_piece = None
        self.captured_piece = None

    def execute(self):
        self.moved_piece = self.board.get_piece(self.from_pos)
        self.captured_piece = self.board.get_piece(self.to_pos)
        self.board.move_piece(self.from_pos, self.to_pos)

    def undo(self):
        self.board.place_piece(self.from_pos, self.moved_piece)
        self.board.place_piece(self.to_pos, self.captured_piece)


class Color(Enum):
    WHITE = "WHITE"
    BLACK = "BLACK"


class Position:
    def __init__(self, row, col):
        self.row = row
        self.col = col

    def equals(self, other):
        return self.row == other.row and self.col == other.col


class Piece:
    def __init__(self, color):
        self.color = color

    def get_color(self):
        return self.color

    def is_king(self):
        return False

    def is_valid_move(self, from_pos, to_pos, board):
        raise NotImplementedError


class King(Piece):
    def is_king(self):
        return True

    def is_valid_move(self, from_pos, to_pos, board):
        row_diff = abs(to_pos.row-from_pos.row)
        col_diff = abs(to_pos.col-from_pos.col)
        return row_diff <= 1 and col_diff <= 1 and not (row_diff == 0 and col_diff == 0)


class Rook(Piece):
    def is_valid_move(self, from_pos, to_pos, board):
        if from_pos.row != to_pos.row and from_pos.col != to_pos.col:
            return False
        return board.is_path_clear(from_pos, to_pos)


class Bishop(Piece):
    def is_valid_move(self, from_pos, to_pos, board):
        row_diff = abs(to_pos.row-from_pos.row)
        col_diff = abs(to_pos.col-from_pos.col)
        if row_diff != col_diff or row_diff == 0:
            return False
        return board.is_path_clear(from_pos, to_pos)


class Board:
    def __init__(self):
        self.squares = [[None for _ in range(8)] for _ in range(8)]

    def place_piece(self, pos, piece):
        self.squares[pos.row][pos.col] = piece

    def get_piece(self, pos):
        return self.squares[pos.row][pos.col]

    def is_path_clear(self, from_pos, to_pos):
        row_step = (to_pos.row > from_pos.row)-(to_pos.row < from_pos.row)
        col_step = (to_pos.col > from_pos.col)-(to_pos.col < from_pos.col)
        r = from_pos.row + row_step
        c = from_pos.col + col_step
        while r != to_pos.row or c != to_pos.col:
            if self.squares[r][c] is not None:
                return False
            r += row_step
            c += col_step
        return True

    def move_piece(self, from_pos, to_pos):
        piece = self.squares[from_pos.row][from_pos.col]
        self.squares[to_pos.row][to_pos.col] = piece
        self.squares[from_pos.row][from_pos.col] = None

    def find_king(self, color):
        for r in range(8):
            for c in range(8):
                piece = self.squares[r][c]
                if piece is not None and piece.is_king() and piece.get_color() == color:
                    return Position(r, c)
        return None

    def is_square_attacked(self, target, by_color):
        for r in range(8):
            for c in range(8):
                piece = self.squares[r][c]
                if piece is not None and piece.get_color() == by_color:
                    if piece.is_valid_move(Position(r, c), target, self):
                        return True
        return False


def main():
    board = Board()
    a1 = Position(0, 0)
    f1 = Position(0, 5)
    board.place_piece(a1, Rook(Color.WHITE))
    board.place_piece(f1, Bishop(Color.BLACK))

    move = MoveCommand(board, a1, f1)
    move.execute()
    print(f"After execute, a1 empty: {str(board.get_piece(a1) is None).lower()}")
    print(f"After execute, f1 holds: {board.get_piece(f1).get_color().value}")

    move.undo()
    print(f"After undo, a1 holds: {board.get_piece(a1).get_color().value}")
    print(f"After undo, f1 holds: {board.get_piece(f1).get_color().value}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <cmath>
#include <stdexcept>
using namespace std;

enum class Color { WHITE, BLACK };

string colorName(Color c) {
    return c == Color::WHITE ? "WHITE" : "BLACK";
}

class Position {
public:
    int row, col;
    Position(int row, int col) : row(row), col(col) {}

    bool equals(Position other) {
        return row == other.row && col == other.col;
    }
};

class Board;

class Piece {
protected:
    Color color;
public:
    Piece(Color color) : color(color) {}
    Color getColor() { return color; }
    virtual bool isKing() { return false; }
    virtual bool isValidMove(Position from, Position to, Board& board) = 0;
    virtual ~Piece() {}
};

class King : public Piece {
public:
    King(Color color) : Piece(color) {}
    bool isKing() override { return true; }
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Rook : public Piece {
public:
    Rook(Color color) : Piece(color) {}
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Bishop : public Piece {
public:
    Bishop(Color color) : Piece(color) {}
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Board {
private:
    Piece* squares[8][8];

public:
    Board() {
        for (int r = 0; r < 8; r++)
            for (int c = 0; c < 8; c++)
                squares[r][c] = nullptr;
    }

    void placePiece(Position pos, Piece* piece) {
        squares[pos.row][pos.col] = piece;
    }

    Piece* getPiece(Position pos) {
        return squares[pos.row][pos.col];
    }

    bool isPathClear(Position from, Position to) {
        int rowStep = (to.row > from.row)-(to.row < from.row);
        int colStep = (to.col > from.col)-(to.col < from.col);
        int r = from.row + rowStep;
        int c = from.col + colStep;
        while (r != to.row || c != to.col) {
            if (squares[r][c] != nullptr) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    void movePiece(Position from, Position to) {
        Piece* piece = squares[from.row][from.col];
        squares[to.row][to.col] = piece;
        squares[from.row][from.col] = nullptr;
    }

    Position findKing(Color color) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece* piece = squares[r][c];
                if (piece != nullptr && piece->isKing() && piece->getColor() == color) {
                    return Position(r, c);
                }
            }
        }
        return Position(-1, -1);
    }

    bool isSquareAttacked(Position target, Color byColor) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece* piece = squares[r][c];
                if (piece != nullptr && piece->getColor() == byColor) {
                    if (piece->isValidMove(Position(r, c), target, *this)) return true;
                }
            }
        }
        return false;
    }
};

bool King::isValidMove(Position from, Position to, Board& board) {
    int rowDiff = abs(to.row-from.row);
    int colDiff = abs(to.col-from.col);
    return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
}

bool Rook::isValidMove(Position from, Position to, Board& board) {
    if (from.row != to.row && from.col != to.col) return false;
    return board.isPathClear(from, to);
}

bool Bishop::isValidMove(Position from, Position to, Board& board) {
    int rowDiff = abs(to.row-from.row);
    int colDiff = abs(to.col-from.col);
    if (rowDiff != colDiff || rowDiff == 0) return false;
    return board.isPathClear(from, to);
}

// Command pattern: a move is captured as an object that can both execute
// and undo itself, essential for safely testing "would this leave my king in check"
class MoveCommand {
private:
    Board* board;
    Position from;
    Position to;
    Piece* movedPiece;
    Piece* capturedPiece;

public:
    MoveCommand(Board* board, Position from, Position to)
        : board(board), from(from), to(to), movedPiece(nullptr), capturedPiece(nullptr) {}

    void execute() {
        movedPiece = board->getPiece(from);
        capturedPiece = board->getPiece(to);
        board->movePiece(from, to);
    }

    void undo() {
        board->placePiece(from, movedPiece);
        board->placePiece(to, capturedPiece);
    }
};

int main() {
    cout << boolalpha;
    Board board;
    Position a1(0, 0);
    Position f1(0, 5);
    Rook whiteRook(Color::WHITE);
    Bishop blackBishop(Color::BLACK);
    board.placePiece(a1, &whiteRook);
    board.placePiece(f1, &blackBishop);

    MoveCommand move(&board, a1, f1);
    move.execute();
    cout << "After execute, a1 empty: " << (board.getPiece(a1) == nullptr) << endl;
    cout << "After execute, f1 holds: " << colorName(board.getPiece(f1)->getColor()) << endl;

    move.undo();
    cout << "After undo, a1 holds: " << colorName(board.getPiece(a1)->getColor()) << endl;
    cout << "After undo, f1 holds: " << colorName(board.getPiece(f1)->getColor()) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        Board board = new Board();
        Position a1 = new Position(0, 0);
        Position f1 = new Position(0, 5);
        board.PlacePiece(a1, new Rook(Color.WHITE));
        board.PlacePiece(f1, new Bishop(Color.BLACK));

        MoveCommand move = new MoveCommand(board, a1, f1);
        move.Execute();
        Console.WriteLine("After execute, a1 empty: " + (board.GetPiece(a1) == null).ToString().ToLower());
        Console.WriteLine("After execute, f1 holds: " + board.GetPiece(f1).GetColor());

        move.Undo();
        Console.WriteLine("After undo, a1 holds: " + board.GetPiece(a1).GetColor());
        Console.WriteLine("After undo, f1 holds: " + board.GetPiece(f1).GetColor());
    }
}

class MoveCommand
{
    private Board board;
    private Position fromPos;
    private Position toPos;
    private Piece movedPiece;
    private Piece capturedPiece;

    public MoveCommand(Board board, Position fromPos, Position toPos)
    {
        this.board = board;
        this.fromPos = fromPos;
        this.toPos = toPos;
    }

    public void Execute()
    {
        movedPiece = board.GetPiece(fromPos);
        capturedPiece = board.GetPiece(toPos);
        board.MovePiece(fromPos, toPos);
    }

    public void Undo()
    {
        board.PlacePiece(fromPos, movedPiece);
        board.PlacePiece(toPos, capturedPiece);
    }
}

enum Color { WHITE, BLACK }

class Position
{
    public int Row { get; private set; }
    public int Col { get; private set; }

    public Position(int row, int col)
    {
        Row = row;
        Col = col;
    }

    public bool Equals(Position other)
    {
        return Row == other.Row && Col == other.Col;
    }
}

abstract class Piece
{
    protected Color color;

    protected Piece(Color color)
    {
        this.color = color;
    }

    public Color GetColor()
    {
        return color;
    }

    public virtual bool IsKing()
    {
        return false;
    }

    public abstract bool IsValidMove(Position fromPos, Position toPos, Board board);
}

class King : Piece
{
    public King(Color color) : base(color) { }

    public override bool IsKing()
    {
        return true;
    }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        int rowDiff = Math.Abs(toPos.Row - fromPos.Row);
        int colDiff = Math.Abs(toPos.Col - fromPos.Col);
        return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
    }
}

class Rook : Piece
{
    public Rook(Color color) : base(color) { }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        if (fromPos.Row != toPos.Row && fromPos.Col != toPos.Col) return false;
        return board.IsPathClear(fromPos, toPos);
    }
}

class Bishop : Piece
{
    public Bishop(Color color) : base(color) { }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        int rowDiff = Math.Abs(toPos.Row - fromPos.Row);
        int colDiff = Math.Abs(toPos.Col - fromPos.Col);
        if (rowDiff != colDiff || rowDiff == 0) return false;
        return board.IsPathClear(fromPos, toPos);
    }
}

class Board
{
    private Piece[,] squares = new Piece[8, 8];

    public void PlacePiece(Position pos, Piece piece)
    {
        squares[pos.Row, pos.Col] = piece;
    }

    public Piece GetPiece(Position pos)
    {
        return squares[pos.Row, pos.Col];
    }

    public bool IsPathClear(Position fromPos, Position toPos)
    {
        int rowStep = Math.Sign(toPos.Row - fromPos.Row);
        int colStep = Math.Sign(toPos.Col - fromPos.Col);
        int r = fromPos.Row + rowStep;
        int c = fromPos.Col + colStep;
        while (r != toPos.Row || c != toPos.Col)
        {
            if (squares[r, c] != null) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    public void MovePiece(Position fromPos, Position toPos)
    {
        Piece piece = squares[fromPos.Row, fromPos.Col];
        squares[toPos.Row, toPos.Col] = piece;
        squares[fromPos.Row, fromPos.Col] = null;
    }

    public Position FindKing(Color color)
    {
        for (int r = 0; r < 8; r++)
        {
            for (int c = 0; c < 8; c++)
            {
                Piece piece = squares[r, c];
                if (piece != null && piece.IsKing() && piece.GetColor() == color)
                {
                    return new Position(r, c);
                }
            }
        }
        return null;
    }

    public bool IsSquareAttacked(Position target, Color byColor)
    {
        for (int r = 0; r < 8; r++)
        {
            for (int c = 0; c < 8; c++)
            {
                Piece piece = squares[r, c];
                if (piece != null && piece.GetColor() == byColor)
                {
                    if (piece.IsValidMove(new Position(r, c), target, this)) return true;
                }
            }
        }
        return false;
    }
}

```

**go**

```go
package main

import "fmt"

type MoveCommand struct {
	board         *Board
	from          Position
	to            Position
	movedPiece    Piece
	capturedPiece Piece
}

func NewMoveCommand(board *Board, from, to Position) *MoveCommand {
	return &MoveCommand{board: board, from: from, to: to}
}

func (m *MoveCommand) Execute() {
	m.movedPiece = m.board.GetPiece(m.from)
	m.capturedPiece = m.board.GetPiece(m.to)
	m.board.MovePiece(m.from, m.to)
}

func (m *MoveCommand) Undo() {
	m.board.PlacePiece(m.from, m.movedPiece)
	m.board.PlacePiece(m.to, m.capturedPiece)
}

type Color int

const (
	White Color = iota
	Black
)

func (c Color) String() string {
	if c == White {
		return "WHITE"
	}
	return "BLACK"
}

type Position struct {
	Row int
	Col int
}

func (p Position) Equals(other Position) bool {
	return p.Row == other.Row && p.Col == other.Col
}

type Piece interface {
	GetColor() Color
	IsKing() bool
	IsValidMove(from, to Position, board *Board) bool
}

type basePiece struct {
	color Color
}

func (p basePiece) GetColor() Color {
	return p.color
}

func (p basePiece) IsKing() bool {
	return false
}

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}

type King struct {
	basePiece
}

func NewKing(color Color) *King {
	return &King{basePiece{color: color}}
}

func (k *King) IsKing() bool {
	return true
}

func (k *King) IsValidMove(from, to Position, board *Board) bool {
	rowDiff := abs(to.Row - from.Row)
	colDiff := abs(to.Col - from.Col)
	return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0)
}

type Rook struct {
	basePiece
}

func NewRook(color Color) *Rook {
	return &Rook{basePiece{color: color}}
}

func (r *Rook) IsValidMove(from, to Position, board *Board) bool {
	if from.Row != to.Row && from.Col != to.Col {
		return false
	}
	return board.IsPathClear(from, to)
}

type Bishop struct {
	basePiece
}

func NewBishop(color Color) *Bishop {
	return &Bishop{basePiece{color: color}}
}

func (b *Bishop) IsValidMove(from, to Position, board *Board) bool {
	rowDiff := abs(to.Row - from.Row)
	colDiff := abs(to.Col - from.Col)
	if rowDiff != colDiff || rowDiff == 0 {
		return false
	}
	return board.IsPathClear(from, to)
}

type Board struct {
	squares [8][8]Piece
}

func NewBoard() *Board {
	return &Board{}
}

func compare(a, b int) int {
	if a < b {
		return -1
	}
	if a > b {
		return 1
	}
	return 0
}

func (b *Board) PlacePiece(pos Position, piece Piece) {
	b.squares[pos.Row][pos.Col] = piece
}

func (b *Board) GetPiece(pos Position) Piece {
	return b.squares[pos.Row][pos.Col]
}

func (b *Board) IsPathClear(from, to Position) bool {
	rowStep := compare(to.Row, from.Row)
	colStep := compare(to.Col, from.Col)
	r := from.Row + rowStep
	c := from.Col + colStep
	for r != to.Row || c != to.Col {
		if b.squares[r][c] != nil {
			return false
		}
		r += rowStep
		c += colStep
	}
	return true
}

func (b *Board) MovePiece(from, to Position) {
	piece := b.squares[from.Row][from.Col]
	b.squares[to.Row][to.Col] = piece
	b.squares[from.Row][from.Col] = nil
}

func (b *Board) FindKing(color Color) *Position {
	for r := 0; r < 8; r++ {
		for c := 0; c < 8; c++ {
			piece := b.squares[r][c]
			if piece != nil && piece.IsKing() && piece.GetColor() == color {
				return &Position{r, c}
			}
		}
	}
	return nil
}

func (b *Board) IsSquareAttacked(target Position, byColor Color) bool {
	for r := 0; r < 8; r++ {
		for c := 0; c < 8; c++ {
			piece := b.squares[r][c]
			if piece != nil && piece.GetColor() == byColor {
				if piece.IsValidMove(Position{r, c}, target, b) {
					return true
				}
			}
		}
	}
	return false
}

func main() {
	board := NewBoard()
	a1 := Position{0, 0}
	f1 := Position{0, 5}
	board.PlacePiece(a1, NewRook(White))
	board.PlacePiece(f1, NewBishop(Black))

	move := NewMoveCommand(board, a1, f1)
	move.Execute()
	fmt.Printf("After execute, a1 empty: %v\n", board.GetPiece(a1) == nil)
	fmt.Printf("After execute, f1 holds: %v\n", board.GetPiece(f1).GetColor())

	move.Undo()
	fmt.Printf("After undo, a1 holds: %v\n", board.GetPiece(a1).GetColor())
	fmt.Printf("After undo, f1 holds: %v\n", board.GetPiece(f1).GetColor())
}

```

**ChessGame:**

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        ChessGame game = new ChessGame();
        System.out.println("Turn: " + game.getCurrentTurn());
        System.out.println("White rook a1-d1: " + game.makeMove(new Position(0, 0), new Position(0, 3)));
        System.out.println("Turn: " + game.getCurrentTurn());
        System.out.println("Black tries a white piece: " + game.makeMove(new Position(0, 3), new Position(0, 2)));
        System.out.println("Black rook a8-d8: " + game.makeMove(new Position(7, 0), new Position(7, 3)));
        System.out.println("White king e1-d2 onto the open d file: " + game.makeMove(new Position(0, 4), new Position(1, 3)));
        System.out.println("Turn still: " + game.getCurrentTurn());
        System.out.println("White king in check: " + game.isKingInCheck(Color.WHITE));
    }
}

class ChessGame {
    private Board board;
    private Color currentTurn;
    private List<MoveCommand> history = new ArrayList<>();

    public ChessGame() {
        board = new Board();
        currentTurn = Color.WHITE;
        setupBoard();
    }

    private void setupBoard() {
        board.placePiece(new Position(0, 0), PieceFactory.createPiece("ROOK", Color.WHITE));
        board.placePiece(new Position(0, 4), PieceFactory.createPiece("KING", Color.WHITE));
        board.placePiece(new Position(0, 5), PieceFactory.createPiece("BISHOP", Color.WHITE));
        board.placePiece(new Position(7, 0), PieceFactory.createPiece("ROOK", Color.BLACK));
        board.placePiece(new Position(7, 4), PieceFactory.createPiece("KING", Color.BLACK));
        board.placePiece(new Position(7, 5), PieceFactory.createPiece("BISHOP", Color.BLACK));
    }

    public boolean makeMove(Position from, Position to) {
        Piece piece = board.getPiece(from);
        if (piece == null || piece.getColor() != currentTurn) {
            return false;
        }
        if (!piece.isValidMove(from, to, board)) {
            return false;
        }
        Piece target = board.getPiece(to);
        if (target != null && target.getColor() == piece.getColor()) {
            return false;
        }

        MoveCommand move = new MoveCommand(board, from, to);
        move.execute();

        if (isKingInCheck(currentTurn)) {
            move.undo();
            return false;
        }

        history.add(move);
        currentTurn = (currentTurn == Color.WHITE) ? Color.BLACK : Color.WHITE;
        return true;
    }

    public boolean isKingInCheck(Color color) {
        Position kingPos = board.findKing(color);
        Color opponent = (color == Color.WHITE) ? Color.BLACK : Color.WHITE;
        return board.isSquareAttacked(kingPos, opponent);
    }

    public Color getCurrentTurn() {
        return currentTurn;
    }
}

enum Color { WHITE, BLACK }

class Position {
    int row;
    int col;

    Position(int row, int col) {
        this.row = row;
        this.col = col;
    }

    boolean equals(Position other) {
        return row == other.row && col == other.col;
    }
}

abstract class Piece {
    protected Color color;

    Piece(Color color) {
        this.color = color;
    }

    Color getColor() {
        return color;
    }

    boolean isKing() {
        return false;
    }

    abstract boolean isValidMove(Position from, Position to, Board board);
}

class King extends Piece {
    King(Color color) { super(color); }

    @Override
    boolean isKing() { return true; }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        int rowDiff = Math.abs(to.row-from.row);
        int colDiff = Math.abs(to.col-from.col);
        return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
    }
}

class Rook extends Piece {
    Rook(Color color) { super(color); }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        if (from.row != to.row && from.col != to.col) return false;
        return board.isPathClear(from, to);
    }
}

class Bishop extends Piece {
    Bishop(Color color) { super(color); }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        int rowDiff = Math.abs(to.row-from.row);
        int colDiff = Math.abs(to.col-from.col);
        if (rowDiff != colDiff || rowDiff == 0) return false;
        return board.isPathClear(from, to);
    }
}

class PieceFactory {
    static Piece createPiece(String type, Color color) {
        switch (type) {
            case "KING": return new King(color);
            case "ROOK": return new Rook(color);
            case "BISHOP": return new Bishop(color);
            default: throw new IllegalArgumentException("Unknown piece type: " + type);
        }
    }
}

class Board {
    private Piece[][] squares = new Piece[8][8];

    void placePiece(Position pos, Piece piece) {
        squares[pos.row][pos.col] = piece;
    }

    Piece getPiece(Position pos) {
        return squares[pos.row][pos.col];
    }

    boolean isPathClear(Position from, Position to) {
        int rowStep = Integer.compare(to.row, from.row);
        int colStep = Integer.compare(to.col, from.col);
        int r = from.row + rowStep;
        int c = from.col + colStep;
        while (r != to.row || c != to.col) {
            if (squares[r][c] != null) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    void movePiece(Position from, Position to) {
        Piece piece = squares[from.row][from.col];
        squares[to.row][to.col] = piece;
        squares[from.row][from.col] = null;
    }

    Position findKing(Color color) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece piece = squares[r][c];
                if (piece != null && piece.isKing() && piece.getColor() == color) {
                    return new Position(r, c);
                }
            }
        }
        return null;
    }

    boolean isSquareAttacked(Position target, Color byColor) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece piece = squares[r][c];
                if (piece != null && piece.getColor() == byColor) {
                    if (piece.isValidMove(new Position(r, c), target, this)) return true;
                }
            }
        }
        return false;
    }
}

class MoveCommand {
    private Board board;
    private Position from;
    private Position to;
    private Piece movedPiece;
    private Piece capturedPiece;

    MoveCommand(Board board, Position from, Position to) {
        this.board = board;
        this.from = from;
        this.to = to;
    }

    void execute() {
        movedPiece = board.getPiece(from);
        capturedPiece = board.getPiece(to);
        board.movePiece(from, to);
    }

    void undo() {
        board.placePiece(from, movedPiece);
        board.placePiece(to, capturedPiece);
    }
}

```

**python**

```python
from enum import Enum


class ChessGame:
    def __init__(self):
        self.board = Board()
        self.current_turn = Color.WHITE
        self.history = []
        self._setup_board()

    def _setup_board(self):
        self.board.place_piece(Position(0, 0), PieceFactory.create_piece("ROOK", Color.WHITE))
        self.board.place_piece(Position(0, 4), PieceFactory.create_piece("KING", Color.WHITE))
        self.board.place_piece(Position(0, 5), PieceFactory.create_piece("BISHOP", Color.WHITE))
        self.board.place_piece(Position(7, 0), PieceFactory.create_piece("ROOK", Color.BLACK))
        self.board.place_piece(Position(7, 4), PieceFactory.create_piece("KING", Color.BLACK))
        self.board.place_piece(Position(7, 5), PieceFactory.create_piece("BISHOP", Color.BLACK))

    def make_move(self, from_pos, to_pos):
        piece = self.board.get_piece(from_pos)
        if piece is None or piece.get_color() != self.current_turn:
            return False
        if not piece.is_valid_move(from_pos, to_pos, self.board):
            return False
        target = self.board.get_piece(to_pos)
        if target is not None and target.get_color() == piece.get_color():
            return False

        move = MoveCommand(self.board, from_pos, to_pos)
        move.execute()

        if self.is_king_in_check(self.current_turn):
            move.undo()
            return False

        self.history.append(move)
        self.current_turn = Color.BLACK if self.current_turn == Color.WHITE else Color.WHITE
        return True

    def is_king_in_check(self, color):
        king_pos = self.board.find_king(color)
        opponent = Color.BLACK if color == Color.WHITE else Color.WHITE
        return self.board.is_square_attacked(king_pos, opponent)

    def get_current_turn(self):
        return self.current_turn


class Color(Enum):
    WHITE = "WHITE"
    BLACK = "BLACK"


class Position:
    def __init__(self, row, col):
        self.row = row
        self.col = col

    def equals(self, other):
        return self.row == other.row and self.col == other.col


class Piece:
    def __init__(self, color):
        self.color = color

    def get_color(self):
        return self.color

    def is_king(self):
        return False

    def is_valid_move(self, from_pos, to_pos, board):
        raise NotImplementedError


class King(Piece):
    def is_king(self):
        return True

    def is_valid_move(self, from_pos, to_pos, board):
        row_diff = abs(to_pos.row-from_pos.row)
        col_diff = abs(to_pos.col-from_pos.col)
        return row_diff <= 1 and col_diff <= 1 and not (row_diff == 0 and col_diff == 0)


class Rook(Piece):
    def is_valid_move(self, from_pos, to_pos, board):
        if from_pos.row != to_pos.row and from_pos.col != to_pos.col:
            return False
        return board.is_path_clear(from_pos, to_pos)


class Bishop(Piece):
    def is_valid_move(self, from_pos, to_pos, board):
        row_diff = abs(to_pos.row-from_pos.row)
        col_diff = abs(to_pos.col-from_pos.col)
        if row_diff != col_diff or row_diff == 0:
            return False
        return board.is_path_clear(from_pos, to_pos)


class PieceFactory:
    @staticmethod
    def create_piece(piece_type, color):
        if piece_type == "KING":
            return King(color)
        if piece_type == "ROOK":
            return Rook(color)
        if piece_type == "BISHOP":
            return Bishop(color)
        raise ValueError(f"Unknown piece type: {piece_type}")


class Board:
    def __init__(self):
        self.squares = [[None for _ in range(8)] for _ in range(8)]

    def place_piece(self, pos, piece):
        self.squares[pos.row][pos.col] = piece

    def get_piece(self, pos):
        return self.squares[pos.row][pos.col]

    def is_path_clear(self, from_pos, to_pos):
        row_step = (to_pos.row > from_pos.row)-(to_pos.row < from_pos.row)
        col_step = (to_pos.col > from_pos.col)-(to_pos.col < from_pos.col)
        r = from_pos.row + row_step
        c = from_pos.col + col_step
        while r != to_pos.row or c != to_pos.col:
            if self.squares[r][c] is not None:
                return False
            r += row_step
            c += col_step
        return True

    def move_piece(self, from_pos, to_pos):
        piece = self.squares[from_pos.row][from_pos.col]
        self.squares[to_pos.row][to_pos.col] = piece
        self.squares[from_pos.row][from_pos.col] = None

    def find_king(self, color):
        for r in range(8):
            for c in range(8):
                piece = self.squares[r][c]
                if piece is not None and piece.is_king() and piece.get_color() == color:
                    return Position(r, c)
        return None

    def is_square_attacked(self, target, by_color):
        for r in range(8):
            for c in range(8):
                piece = self.squares[r][c]
                if piece is not None and piece.get_color() == by_color:
                    if piece.is_valid_move(Position(r, c), target, self):
                        return True
        return False


class MoveCommand:
    def __init__(self, board, from_pos, to_pos):
        self.board = board
        self.from_pos = from_pos
        self.to_pos = to_pos
        self.moved_piece = None
        self.captured_piece = None

    def execute(self):
        self.moved_piece = self.board.get_piece(self.from_pos)
        self.captured_piece = self.board.get_piece(self.to_pos)
        self.board.move_piece(self.from_pos, self.to_pos)

    def undo(self):
        self.board.place_piece(self.from_pos, self.moved_piece)
        self.board.place_piece(self.to_pos, self.captured_piece)


def main():
    game = ChessGame()
    print(f"Turn: {game.get_current_turn().value}")
    print(f"White rook a1-d1: {str(game.make_move(Position(0, 0), Position(0, 3))).lower()}")
    print(f"Turn: {game.get_current_turn().value}")
    print(f"Black tries a white piece: {str(game.make_move(Position(0, 3), Position(0, 2))).lower()}")
    print(f"Black rook a8-d8: {str(game.make_move(Position(7, 0), Position(7, 3))).lower()}")
    print(f"White king e1-d2 onto the open d file: {str(game.make_move(Position(0, 4), Position(1, 3))).lower()}")
    print(f"Turn still: {game.get_current_turn().value}")
    print(f"White king in check: {str(game.is_king_in_check(Color.WHITE)).lower()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <cmath>
#include <stdexcept>
using namespace std;

enum class Color { WHITE, BLACK };

string colorName(Color c) {
    return c == Color::WHITE ? "WHITE" : "BLACK";
}

class Position {
public:
    int row, col;
    Position(int row, int col) : row(row), col(col) {}

    bool equals(Position other) {
        return row == other.row && col == other.col;
    }
};

class Board;

class Piece {
protected:
    Color color;
public:
    Piece(Color color) : color(color) {}
    Color getColor() { return color; }
    virtual bool isKing() { return false; }
    virtual bool isValidMove(Position from, Position to, Board& board) = 0;
    virtual ~Piece() {}
};

class King : public Piece {
public:
    King(Color color) : Piece(color) {}
    bool isKing() override { return true; }
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Rook : public Piece {
public:
    Rook(Color color) : Piece(color) {}
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Bishop : public Piece {
public:
    Bishop(Color color) : Piece(color) {}
    bool isValidMove(Position from, Position to, Board& board) override;
};

class PieceFactory {
public:
    static Piece* createPiece(string type, Color color) {
        if (type == "KING") return new King(color);
        if (type == "ROOK") return new Rook(color);
        if (type == "BISHOP") return new Bishop(color);
        throw invalid_argument("Unknown piece type: " + type);
    }
};

class Board {
private:
    Piece* squares[8][8];

public:
    Board() {
        for (int r = 0; r < 8; r++)
            for (int c = 0; c < 8; c++)
                squares[r][c] = nullptr;
    }

    void placePiece(Position pos, Piece* piece) {
        squares[pos.row][pos.col] = piece;
    }

    Piece* getPiece(Position pos) {
        return squares[pos.row][pos.col];
    }

    bool isPathClear(Position from, Position to) {
        int rowStep = (to.row > from.row)-(to.row < from.row);
        int colStep = (to.col > from.col)-(to.col < from.col);
        int r = from.row + rowStep;
        int c = from.col + colStep;
        while (r != to.row || c != to.col) {
            if (squares[r][c] != nullptr) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    void movePiece(Position from, Position to) {
        Piece* piece = squares[from.row][from.col];
        squares[to.row][to.col] = piece;
        squares[from.row][from.col] = nullptr;
    }

    Position findKing(Color color) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece* piece = squares[r][c];
                if (piece != nullptr && piece->isKing() && piece->getColor() == color) {
                    return Position(r, c);
                }
            }
        }
        return Position(-1, -1);
    }

    bool isSquareAttacked(Position target, Color byColor) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece* piece = squares[r][c];
                if (piece != nullptr && piece->getColor() == byColor) {
                    if (piece->isValidMove(Position(r, c), target, *this)) return true;
                }
            }
        }
        return false;
    }
};

bool King::isValidMove(Position from, Position to, Board& board) {
    int rowDiff = abs(to.row-from.row);
    int colDiff = abs(to.col-from.col);
    return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
}

bool Rook::isValidMove(Position from, Position to, Board& board) {
    if (from.row != to.row && from.col != to.col) return false;
    return board.isPathClear(from, to);
}

bool Bishop::isValidMove(Position from, Position to, Board& board) {
    int rowDiff = abs(to.row-from.row);
    int colDiff = abs(to.col-from.col);
    if (rowDiff != colDiff || rowDiff == 0) return false;
    return board.isPathClear(from, to);
}

class MoveCommand {
private:
    Board* board;
    Position from;
    Position to;
    Piece* movedPiece;
    Piece* capturedPiece;

public:
    MoveCommand(Board* board, Position from, Position to)
        : board(board), from(from), to(to), movedPiece(nullptr), capturedPiece(nullptr) {}

    void execute() {
        movedPiece = board->getPiece(from);
        capturedPiece = board->getPiece(to);
        board->movePiece(from, to);
    }

    void undo() {
        board->placePiece(from, movedPiece);
        board->placePiece(to, capturedPiece);
    }
};

class ChessGame {
private:
    Board board;
    Color currentTurn;
    vector<MoveCommand> history;

    void setupBoard() {
        board.placePiece(Position(0, 0), PieceFactory::createPiece("ROOK", Color::WHITE));
        board.placePiece(Position(0, 4), PieceFactory::createPiece("KING", Color::WHITE));
        board.placePiece(Position(0, 5), PieceFactory::createPiece("BISHOP", Color::WHITE));
        board.placePiece(Position(7, 0), PieceFactory::createPiece("ROOK", Color::BLACK));
        board.placePiece(Position(7, 4), PieceFactory::createPiece("KING", Color::BLACK));
        board.placePiece(Position(7, 5), PieceFactory::createPiece("BISHOP", Color::BLACK));
    }

public:
    ChessGame() : currentTurn(Color::WHITE) {
        setupBoard();
    }

    bool makeMove(Position from, Position to) {
        Piece* piece = board.getPiece(from);
        if (piece == nullptr || piece->getColor() != currentTurn) {
            return false;
        }
        if (!piece->isValidMove(from, to, board)) {
            return false;
        }
        Piece* target = board.getPiece(to);
        if (target != nullptr && target->getColor() == piece->getColor()) {
            return false;
        }

        MoveCommand move(&board, from, to);
        move.execute();

        if (isKingInCheck(currentTurn)) {
            move.undo();
            return false;
        }

        history.push_back(move);
        currentTurn = (currentTurn == Color::WHITE) ? Color::BLACK : Color::WHITE;
        return true;
    }

    bool isKingInCheck(Color color) {
        Position kingPos = board.findKing(color);
        Color opponent = (color == Color::WHITE) ? Color::BLACK : Color::WHITE;
        return board.isSquareAttacked(kingPos, opponent);
    }

    Color getCurrentTurn() {
        return currentTurn;
    }
};

int main() {
    cout << boolalpha;
    ChessGame game;
    cout << "Turn: " << colorName(game.getCurrentTurn()) << endl;
    cout << "White rook a1-d1: " << game.makeMove(Position(0, 0), Position(0, 3)) << endl;
    cout << "Turn: " << colorName(game.getCurrentTurn()) << endl;
    cout << "Black tries a white piece: " << game.makeMove(Position(0, 3), Position(0, 2)) << endl;
    cout << "Black rook a8-d8: " << game.makeMove(Position(7, 0), Position(7, 3)) << endl;
    cout << "White king e1-d2 onto the open d file: " << game.makeMove(Position(0, 4), Position(1, 3)) << endl;
    cout << "Turn still: " << colorName(game.getCurrentTurn()) << endl;
    cout << "White king in check: " << game.isKingInCheck(Color::WHITE) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        ChessGame game = new ChessGame();
        Console.WriteLine("Turn: " + game.GetCurrentTurn());
        Console.WriteLine("White rook a1-d1: " + game.MakeMove(new Position(0, 0), new Position(0, 3)).ToString().ToLower());
        Console.WriteLine("Turn: " + game.GetCurrentTurn());
        Console.WriteLine("Black tries a white piece: " + game.MakeMove(new Position(0, 3), new Position(0, 2)).ToString().ToLower());
        Console.WriteLine("Black rook a8-d8: " + game.MakeMove(new Position(7, 0), new Position(7, 3)).ToString().ToLower());
        Console.WriteLine("White king e1-d2 onto the open d file: " + game.MakeMove(new Position(0, 4), new Position(1, 3)).ToString().ToLower());
        Console.WriteLine("Turn still: " + game.GetCurrentTurn());
        Console.WriteLine("White king in check: " + game.IsKingInCheck(Color.WHITE).ToString().ToLower());
    }
}

class ChessGame
{
    private Board board;
    private Color currentTurn;
    private List<MoveCommand> history = new List<MoveCommand>();

    public ChessGame()
    {
        board = new Board();
        currentTurn = Color.WHITE;
        SetupBoard();
    }

    private void SetupBoard()
    {
        board.PlacePiece(new Position(0, 0), PieceFactory.CreatePiece("ROOK", Color.WHITE));
        board.PlacePiece(new Position(0, 4), PieceFactory.CreatePiece("KING", Color.WHITE));
        board.PlacePiece(new Position(0, 5), PieceFactory.CreatePiece("BISHOP", Color.WHITE));
        board.PlacePiece(new Position(7, 0), PieceFactory.CreatePiece("ROOK", Color.BLACK));
        board.PlacePiece(new Position(7, 4), PieceFactory.CreatePiece("KING", Color.BLACK));
        board.PlacePiece(new Position(7, 5), PieceFactory.CreatePiece("BISHOP", Color.BLACK));
    }

    public bool MakeMove(Position fromPos, Position toPos)
    {
        Piece piece = board.GetPiece(fromPos);
        if (piece == null || piece.GetColor() != currentTurn)
        {
            return false;
        }
        if (!piece.IsValidMove(fromPos, toPos, board))
        {
            return false;
        }
        Piece target = board.GetPiece(toPos);
        if (target != null && target.GetColor() == piece.GetColor())
        {
            return false;
        }

        MoveCommand move = new MoveCommand(board, fromPos, toPos);
        move.Execute();

        if (IsKingInCheck(currentTurn))
        {
            move.Undo();
            return false;
        }

        history.Add(move);
        currentTurn = (currentTurn == Color.WHITE) ? Color.BLACK : Color.WHITE;
        return true;
    }

    public bool IsKingInCheck(Color color)
    {
        Position kingPos = board.FindKing(color);
        Color opponent = (color == Color.WHITE) ? Color.BLACK : Color.WHITE;
        return board.IsSquareAttacked(kingPos, opponent);
    }

    public Color GetCurrentTurn()
    {
        return currentTurn;
    }
}

enum Color { WHITE, BLACK }

class Position
{
    public int Row { get; private set; }
    public int Col { get; private set; }

    public Position(int row, int col)
    {
        Row = row;
        Col = col;
    }

    public bool Equals(Position other)
    {
        return Row == other.Row && Col == other.Col;
    }
}

abstract class Piece
{
    protected Color color;

    protected Piece(Color color)
    {
        this.color = color;
    }

    public Color GetColor()
    {
        return color;
    }

    public virtual bool IsKing()
    {
        return false;
    }

    public abstract bool IsValidMove(Position fromPos, Position toPos, Board board);
}

class King : Piece
{
    public King(Color color) : base(color) { }

    public override bool IsKing()
    {
        return true;
    }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        int rowDiff = Math.Abs(toPos.Row - fromPos.Row);
        int colDiff = Math.Abs(toPos.Col - fromPos.Col);
        return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
    }
}

class Rook : Piece
{
    public Rook(Color color) : base(color) { }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        if (fromPos.Row != toPos.Row && fromPos.Col != toPos.Col) return false;
        return board.IsPathClear(fromPos, toPos);
    }
}

class Bishop : Piece
{
    public Bishop(Color color) : base(color) { }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        int rowDiff = Math.Abs(toPos.Row - fromPos.Row);
        int colDiff = Math.Abs(toPos.Col - fromPos.Col);
        if (rowDiff != colDiff || rowDiff == 0) return false;
        return board.IsPathClear(fromPos, toPos);
    }
}

static class PieceFactory
{
    public static Piece CreatePiece(string type, Color color)
    {
        switch (type)
        {
            case "KING": return new King(color);
            case "ROOK": return new Rook(color);
            case "BISHOP": return new Bishop(color);
            default: throw new ArgumentException("Unknown piece type: " + type);
        }
    }
}

class Board
{
    private Piece[,] squares = new Piece[8, 8];

    public void PlacePiece(Position pos, Piece piece)
    {
        squares[pos.Row, pos.Col] = piece;
    }

    public Piece GetPiece(Position pos)
    {
        return squares[pos.Row, pos.Col];
    }

    public bool IsPathClear(Position fromPos, Position toPos)
    {
        int rowStep = Math.Sign(toPos.Row - fromPos.Row);
        int colStep = Math.Sign(toPos.Col - fromPos.Col);
        int r = fromPos.Row + rowStep;
        int c = fromPos.Col + colStep;
        while (r != toPos.Row || c != toPos.Col)
        {
            if (squares[r, c] != null) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    public void MovePiece(Position fromPos, Position toPos)
    {
        Piece piece = squares[fromPos.Row, fromPos.Col];
        squares[toPos.Row, toPos.Col] = piece;
        squares[fromPos.Row, fromPos.Col] = null;
    }

    public Position FindKing(Color color)
    {
        for (int r = 0; r < 8; r++)
        {
            for (int c = 0; c < 8; c++)
            {
                Piece piece = squares[r, c];
                if (piece != null && piece.IsKing() && piece.GetColor() == color)
                {
                    return new Position(r, c);
                }
            }
        }
        return null;
    }

    public bool IsSquareAttacked(Position target, Color byColor)
    {
        for (int r = 0; r < 8; r++)
        {
            for (int c = 0; c < 8; c++)
            {
                Piece piece = squares[r, c];
                if (piece != null && piece.GetColor() == byColor)
                {
                    if (piece.IsValidMove(new Position(r, c), target, this)) return true;
                }
            }
        }
        return false;
    }
}

class MoveCommand
{
    private Board board;
    private Position fromPos;
    private Position toPos;
    private Piece movedPiece;
    private Piece capturedPiece;

    public MoveCommand(Board board, Position fromPos, Position toPos)
    {
        this.board = board;
        this.fromPos = fromPos;
        this.toPos = toPos;
    }

    public void Execute()
    {
        movedPiece = board.GetPiece(fromPos);
        capturedPiece = board.GetPiece(toPos);
        board.MovePiece(fromPos, toPos);
    }

    public void Undo()
    {
        board.PlacePiece(fromPos, movedPiece);
        board.PlacePiece(toPos, capturedPiece);
    }
}

```

**go**

```go
package main

import "fmt"

type ChessGame struct {
	board       *Board
	currentTurn Color
	history     []*MoveCommand
}

func NewChessGame() *ChessGame {
	g := &ChessGame{board: NewBoard(), currentTurn: White}
	g.setupBoard()
	return g
}

func (g *ChessGame) setupBoard() {
	factory := PieceFactory{}
	place := func(row, col int, pieceType string, color Color) {
		piece, err := factory.CreatePiece(pieceType, color)
		if err != nil {
			panic(err)
		}
		g.board.PlacePiece(Position{row, col}, piece)
	}
	place(0, 0, "ROOK", White)
	place(0, 4, "KING", White)
	place(0, 5, "BISHOP", White)
	place(7, 0, "ROOK", Black)
	place(7, 4, "KING", Black)
	place(7, 5, "BISHOP", Black)
}

func (g *ChessGame) MakeMove(from, to Position) bool {
	piece := g.board.GetPiece(from)
	if piece == nil || piece.GetColor() != g.currentTurn {
		return false
	}
	if !piece.IsValidMove(from, to, g.board) {
		return false
	}
	target := g.board.GetPiece(to)
	if target != nil && target.GetColor() == piece.GetColor() {
		return false
	}

	move := NewMoveCommand(g.board, from, to)
	move.Execute()

	if g.IsKingInCheck(g.currentTurn) {
		move.Undo()
		return false
	}

	g.history = append(g.history, move)
	if g.currentTurn == White {
		g.currentTurn = Black
	} else {
		g.currentTurn = White
	}
	return true
}

func (g *ChessGame) IsKingInCheck(color Color) bool {
	kingPos := g.board.FindKing(color)
	opponent := White
	if color == White {
		opponent = Black
	}
	return g.board.IsSquareAttacked(*kingPos, opponent)
}

func (g *ChessGame) GetCurrentTurn() Color {
	return g.currentTurn
}

type Color int

const (
	White Color = iota
	Black
)

func (c Color) String() string {
	if c == White {
		return "WHITE"
	}
	return "BLACK"
}

type Position struct {
	Row int
	Col int
}

func (p Position) Equals(other Position) bool {
	return p.Row == other.Row && p.Col == other.Col
}

type Piece interface {
	GetColor() Color
	IsKing() bool
	IsValidMove(from, to Position, board *Board) bool
}

type basePiece struct {
	color Color
}

func (p basePiece) GetColor() Color {
	return p.color
}

func (p basePiece) IsKing() bool {
	return false
}

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}

type King struct {
	basePiece
}

func NewKing(color Color) *King {
	return &King{basePiece{color: color}}
}

func (k *King) IsKing() bool {
	return true
}

func (k *King) IsValidMove(from, to Position, board *Board) bool {
	rowDiff := abs(to.Row - from.Row)
	colDiff := abs(to.Col - from.Col)
	return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0)
}

type Rook struct {
	basePiece
}

func NewRook(color Color) *Rook {
	return &Rook{basePiece{color: color}}
}

func (r *Rook) IsValidMove(from, to Position, board *Board) bool {
	if from.Row != to.Row && from.Col != to.Col {
		return false
	}
	return board.IsPathClear(from, to)
}

type Bishop struct {
	basePiece
}

func NewBishop(color Color) *Bishop {
	return &Bishop{basePiece{color: color}}
}

func (b *Bishop) IsValidMove(from, to Position, board *Board) bool {
	rowDiff := abs(to.Row - from.Row)
	colDiff := abs(to.Col - from.Col)
	if rowDiff != colDiff || rowDiff == 0 {
		return false
	}
	return board.IsPathClear(from, to)
}

type PieceFactory struct{}

func (PieceFactory) CreatePiece(pieceType string, color Color) (Piece, error) {
	switch pieceType {
	case "KING":
		return NewKing(color), nil
	case "ROOK":
		return NewRook(color), nil
	case "BISHOP":
		return NewBishop(color), nil
	default:
		return nil, fmt.Errorf("Unknown piece type: %s", pieceType)
	}
}

type Board struct {
	squares [8][8]Piece
}

func NewBoard() *Board {
	return &Board{}
}

func compare(a, b int) int {
	if a < b {
		return -1
	}
	if a > b {
		return 1
	}
	return 0
}

func (b *Board) PlacePiece(pos Position, piece Piece) {
	b.squares[pos.Row][pos.Col] = piece
}

func (b *Board) GetPiece(pos Position) Piece {
	return b.squares[pos.Row][pos.Col]
}

func (b *Board) IsPathClear(from, to Position) bool {
	rowStep := compare(to.Row, from.Row)
	colStep := compare(to.Col, from.Col)
	r := from.Row + rowStep
	c := from.Col + colStep
	for r != to.Row || c != to.Col {
		if b.squares[r][c] != nil {
			return false
		}
		r += rowStep
		c += colStep
	}
	return true
}

func (b *Board) MovePiece(from, to Position) {
	piece := b.squares[from.Row][from.Col]
	b.squares[to.Row][to.Col] = piece
	b.squares[from.Row][from.Col] = nil
}

func (b *Board) FindKing(color Color) *Position {
	for r := 0; r < 8; r++ {
		for c := 0; c < 8; c++ {
			piece := b.squares[r][c]
			if piece != nil && piece.IsKing() && piece.GetColor() == color {
				return &Position{r, c}
			}
		}
	}
	return nil
}

func (b *Board) IsSquareAttacked(target Position, byColor Color) bool {
	for r := 0; r < 8; r++ {
		for c := 0; c < 8; c++ {
			piece := b.squares[r][c]
			if piece != nil && piece.GetColor() == byColor {
				if piece.IsValidMove(Position{r, c}, target, b) {
					return true
				}
			}
		}
	}
	return false
}

type MoveCommand struct {
	board         *Board
	from          Position
	to            Position
	movedPiece    Piece
	capturedPiece Piece
}

func NewMoveCommand(board *Board, from, to Position) *MoveCommand {
	return &MoveCommand{board: board, from: from, to: to}
}

func (m *MoveCommand) Execute() {
	m.movedPiece = m.board.GetPiece(m.from)
	m.capturedPiece = m.board.GetPiece(m.to)
	m.board.MovePiece(m.from, m.to)
}

func (m *MoveCommand) Undo() {
	m.board.PlacePiece(m.from, m.movedPiece)
	m.board.PlacePiece(m.to, m.capturedPiece)
}

func main() {
	game := NewChessGame()
	fmt.Printf("Turn: %v\n", game.GetCurrentTurn())
	fmt.Printf("White rook a1-d1: %v\n", game.MakeMove(Position{0, 0}, Position{0, 3}))
	fmt.Printf("Turn: %v\n", game.GetCurrentTurn())
	fmt.Printf("Black tries a white piece: %v\n", game.MakeMove(Position{0, 3}, Position{0, 2}))
	fmt.Printf("Black rook a8-d8: %v\n", game.MakeMove(Position{7, 0}, Position{7, 3}))
	fmt.Printf("White king e1-d2 onto the open d file: %v\n", game.MakeMove(Position{0, 4}, Position{1, 3}))
	fmt.Printf("Turn still: %v\n", game.GetCurrentTurn())
	fmt.Printf("White king in check: %v\n", game.IsKingInCheck(White))
}

```

**Complete, self-contained, directly runnable file** (every class above combined into one file per language, exactly as you would actually copy, compile and run it):

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        ChessGame game = new ChessGame();

        boolean move1 = game.makeMove(new Position(0, 0), new Position(0, 3));
        System.out.println("Move 1 (Rook a1-d1): " + move1 + ", turn now: " + game.getCurrentTurn());

        boolean move2 = game.makeMove(new Position(7, 0), new Position(7, 3));
        System.out.println("Move 2 (Rook a8-d8): " + move2 + ", turn now: " + game.getCurrentTurn());

        boolean invalidMove = game.makeMove(new Position(0, 4), new Position(2, 4));
        System.out.println("Move 3 (King illegal 2-square): " + invalidMove);

        boolean move4 = game.makeMove(new Position(0, 4), new Position(1, 4));
        System.out.println("Move 4 (King one step): " + move4);
    }
}

enum Color { WHITE, BLACK }

class Position {
    int row;
    int col;

    Position(int row, int col) {
        this.row = row;
        this.col = col;
    }

    boolean equals(Position other) {
        return row == other.row && col == other.col;
    }
}

abstract class Piece {
    protected Color color;

    Piece(Color color) {
        this.color = color;
    }

    Color getColor() {
        return color;
    }

    boolean isKing() {
        return false;
    }

    abstract boolean isValidMove(Position from, Position to, Board board);
}

class King extends Piece {
    King(Color color) { super(color); }

    @Override
    boolean isKing() { return true; }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        int rowDiff = Math.abs(to.row-from.row);
        int colDiff = Math.abs(to.col-from.col);
        return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
    }
}

class Rook extends Piece {
    Rook(Color color) { super(color); }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        if (from.row != to.row && from.col != to.col) return false;
        return board.isPathClear(from, to);
    }
}

class Bishop extends Piece {
    Bishop(Color color) { super(color); }

    @Override
    boolean isValidMove(Position from, Position to, Board board) {
        int rowDiff = Math.abs(to.row-from.row);
        int colDiff = Math.abs(to.col-from.col);
        if (rowDiff != colDiff || rowDiff == 0) return false;
        return board.isPathClear(from, to);
    }
}

class PieceFactory {
    static Piece createPiece(String type, Color color) {
        switch (type) {
            case "KING": return new King(color);
            case "ROOK": return new Rook(color);
            case "BISHOP": return new Bishop(color);
            default: throw new IllegalArgumentException("Unknown piece type: " + type);
        }
    }
}

class Board {
    private Piece[][] squares = new Piece[8][8];

    void placePiece(Position pos, Piece piece) {
        squares[pos.row][pos.col] = piece;
    }

    Piece getPiece(Position pos) {
        return squares[pos.row][pos.col];
    }

    boolean isPathClear(Position from, Position to) {
        int rowStep = Integer.compare(to.row, from.row);
        int colStep = Integer.compare(to.col, from.col);
        int r = from.row + rowStep;
        int c = from.col + colStep;
        while (r != to.row || c != to.col) {
            if (squares[r][c] != null) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    void movePiece(Position from, Position to) {
        Piece piece = squares[from.row][from.col];
        squares[to.row][to.col] = piece;
        squares[from.row][from.col] = null;
    }

    Position findKing(Color color) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece piece = squares[r][c];
                if (piece != null && piece.isKing() && piece.getColor() == color) {
                    return new Position(r, c);
                }
            }
        }
        return null;
    }

    boolean isSquareAttacked(Position target, Color byColor) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece piece = squares[r][c];
                if (piece != null && piece.getColor() == byColor) {
                    if (piece.isValidMove(new Position(r, c), target, this)) return true;
                }
            }
        }
        return false;
    }
}

class MoveCommand {
    private Board board;
    private Position from;
    private Position to;
    private Piece movedPiece;
    private Piece capturedPiece;

    MoveCommand(Board board, Position from, Position to) {
        this.board = board;
        this.from = from;
        this.to = to;
    }

    void execute() {
        movedPiece = board.getPiece(from);
        capturedPiece = board.getPiece(to);
        board.movePiece(from, to);
    }

    void undo() {
        board.placePiece(from, movedPiece);
        board.placePiece(to, capturedPiece);
    }
}

class ChessGame {
    private Board board;
    private Color currentTurn;
    private List<MoveCommand> history = new ArrayList<>();

    ChessGame() {
        board = new Board();
        currentTurn = Color.WHITE;
        setupBoard();
    }

    private void setupBoard() {
        board.placePiece(new Position(0, 0), PieceFactory.createPiece("ROOK", Color.WHITE));
        board.placePiece(new Position(0, 4), PieceFactory.createPiece("KING", Color.WHITE));
        board.placePiece(new Position(0, 5), PieceFactory.createPiece("BISHOP", Color.WHITE));
        board.placePiece(new Position(7, 0), PieceFactory.createPiece("ROOK", Color.BLACK));
        board.placePiece(new Position(7, 4), PieceFactory.createPiece("KING", Color.BLACK));
        board.placePiece(new Position(7, 5), PieceFactory.createPiece("BISHOP", Color.BLACK));
    }

    boolean makeMove(Position from, Position to) {
        Piece piece = board.getPiece(from);
        if (piece == null || piece.getColor() != currentTurn) {
            return false;
        }
        if (!piece.isValidMove(from, to, board)) {
            return false;
        }
        Piece target = board.getPiece(to);
        if (target != null && target.getColor() == piece.getColor()) {
            return false;
        }

        MoveCommand move = new MoveCommand(board, from, to);
        move.execute();

        if (isKingInCheck(currentTurn)) {
            move.undo();
            return false;
        }

        history.add(move);
        currentTurn = (currentTurn == Color.WHITE) ? Color.BLACK : Color.WHITE;
        return true;
    }

    boolean isKingInCheck(Color color) {
        Position kingPos = board.findKing(color);
        Color opponent = (color == Color.WHITE) ? Color.BLACK : Color.WHITE;
        return board.isSquareAttacked(kingPos, opponent);
    }

    Color getCurrentTurn() {
        return currentTurn;
    }
}
```

**python**

```python
from enum import Enum


class Color(Enum):
    WHITE = "WHITE"
    BLACK = "BLACK"


class Position:
    def __init__(self, row, col):
        self.row = row
        self.col = col

    def equals(self, other):
        return self.row == other.row and self.col == other.col


class Piece:
    def __init__(self, color):
        self.color = color

    def get_color(self):
        return self.color

    def is_king(self):
        return False

    def is_valid_move(self, from_pos, to_pos, board):
        raise NotImplementedError


class King(Piece):
    def is_king(self):
        return True

    def is_valid_move(self, from_pos, to_pos, board):
        row_diff = abs(to_pos.row-from_pos.row)
        col_diff = abs(to_pos.col-from_pos.col)
        return row_diff <= 1 and col_diff <= 1 and not (row_diff == 0 and col_diff == 0)


class Rook(Piece):
    def is_valid_move(self, from_pos, to_pos, board):
        if from_pos.row != to_pos.row and from_pos.col != to_pos.col:
            return False
        return board.is_path_clear(from_pos, to_pos)


class Bishop(Piece):
    def is_valid_move(self, from_pos, to_pos, board):
        row_diff = abs(to_pos.row-from_pos.row)
        col_diff = abs(to_pos.col-from_pos.col)
        if row_diff != col_diff or row_diff == 0:
            return False
        return board.is_path_clear(from_pos, to_pos)


class PieceFactory:
    @staticmethod
    def create_piece(piece_type, color):
        if piece_type == "KING":
            return King(color)
        if piece_type == "ROOK":
            return Rook(color)
        if piece_type == "BISHOP":
            return Bishop(color)
        raise ValueError(f"Unknown piece type: {piece_type}")


class Board:
    def __init__(self):
        self.squares = [[None for _ in range(8)] for _ in range(8)]

    def place_piece(self, pos, piece):
        self.squares[pos.row][pos.col] = piece

    def get_piece(self, pos):
        return self.squares[pos.row][pos.col]

    def is_path_clear(self, from_pos, to_pos):
        row_step = (to_pos.row > from_pos.row)-(to_pos.row < from_pos.row)
        col_step = (to_pos.col > from_pos.col)-(to_pos.col < from_pos.col)
        r = from_pos.row + row_step
        c = from_pos.col + col_step
        while r != to_pos.row or c != to_pos.col:
            if self.squares[r][c] is not None:
                return False
            r += row_step
            c += col_step
        return True

    def move_piece(self, from_pos, to_pos):
        piece = self.squares[from_pos.row][from_pos.col]
        self.squares[to_pos.row][to_pos.col] = piece
        self.squares[from_pos.row][from_pos.col] = None

    def find_king(self, color):
        for r in range(8):
            for c in range(8):
                piece = self.squares[r][c]
                if piece is not None and piece.is_king() and piece.get_color() == color:
                    return Position(r, c)
        return None

    def is_square_attacked(self, target, by_color):
        for r in range(8):
            for c in range(8):
                piece = self.squares[r][c]
                if piece is not None and piece.get_color() == by_color:
                    if piece.is_valid_move(Position(r, c), target, self):
                        return True
        return False


class MoveCommand:
    def __init__(self, board, from_pos, to_pos):
        self.board = board
        self.from_pos = from_pos
        self.to_pos = to_pos
        self.moved_piece = None
        self.captured_piece = None

    def execute(self):
        self.moved_piece = self.board.get_piece(self.from_pos)
        self.captured_piece = self.board.get_piece(self.to_pos)
        self.board.move_piece(self.from_pos, self.to_pos)

    def undo(self):
        self.board.place_piece(self.from_pos, self.moved_piece)
        self.board.place_piece(self.to_pos, self.captured_piece)


class ChessGame:
    def __init__(self):
        self.board = Board()
        self.current_turn = Color.WHITE
        self.history = []
        self._setup_board()

    def _setup_board(self):
        self.board.place_piece(Position(0, 0), PieceFactory.create_piece("ROOK", Color.WHITE))
        self.board.place_piece(Position(0, 4), PieceFactory.create_piece("KING", Color.WHITE))
        self.board.place_piece(Position(0, 5), PieceFactory.create_piece("BISHOP", Color.WHITE))
        self.board.place_piece(Position(7, 0), PieceFactory.create_piece("ROOK", Color.BLACK))
        self.board.place_piece(Position(7, 4), PieceFactory.create_piece("KING", Color.BLACK))
        self.board.place_piece(Position(7, 5), PieceFactory.create_piece("BISHOP", Color.BLACK))

    def make_move(self, from_pos, to_pos):
        piece = self.board.get_piece(from_pos)
        if piece is None or piece.get_color() != self.current_turn:
            return False
        if not piece.is_valid_move(from_pos, to_pos, self.board):
            return False
        target = self.board.get_piece(to_pos)
        if target is not None and target.get_color() == piece.get_color():
            return False

        move = MoveCommand(self.board, from_pos, to_pos)
        move.execute()

        if self.is_king_in_check(self.current_turn):
            move.undo()
            return False

        self.history.append(move)
        self.current_turn = Color.BLACK if self.current_turn == Color.WHITE else Color.WHITE
        return True

    def is_king_in_check(self, color):
        king_pos = self.board.find_king(color)
        opponent = Color.BLACK if color == Color.WHITE else Color.WHITE
        return self.board.is_square_attacked(king_pos, opponent)

    def get_current_turn(self):
        return self.current_turn


if __name__ == "__main__":
    game = ChessGame()

    move1 = game.make_move(Position(0, 0), Position(0, 3))
    print(f"Move 1 (Rook a1-d1): {str(move1).lower()}, turn now: {game.get_current_turn().value}")

    move2 = game.make_move(Position(7, 0), Position(7, 3))
    print(f"Move 2 (Rook a8-d8): {str(move2).lower()}, turn now: {game.get_current_turn().value}")

    invalid_move = game.make_move(Position(0, 4), Position(2, 4))
    print(f"Move 3 (King illegal 2-square): {str(invalid_move).lower()}")

    move4 = game.make_move(Position(0, 4), Position(1, 4))
    print(f"Move 4 (King one step): {str(move4).lower()}")

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <cmath>
#include <stdexcept>
using namespace std;

enum class Color { WHITE, BLACK };

string colorName(Color c) {
    return c == Color::WHITE ? "WHITE" : "BLACK";
}

class Position {
public:
    int row, col;
    Position(int row, int col) : row(row), col(col) {}

    bool equals(Position other) {
        return row == other.row && col == other.col;
    }
};

class Board;

class Piece {
protected:
    Color color;
public:
    Piece(Color color) : color(color) {}
    Color getColor() { return color; }
    virtual bool isKing() { return false; }
    virtual bool isValidMove(Position from, Position to, Board& board) = 0;
    virtual ~Piece() {}
};

class King : public Piece {
public:
    King(Color color) : Piece(color) {}
    bool isKing() override { return true; }
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Rook : public Piece {
public:
    Rook(Color color) : Piece(color) {}
    bool isValidMove(Position from, Position to, Board& board) override;
};

class Bishop : public Piece {
public:
    Bishop(Color color) : Piece(color) {}
    bool isValidMove(Position from, Position to, Board& board) override;
};

class PieceFactory {
public:
    static Piece* createPiece(string type, Color color) {
        if (type == "KING") return new King(color);
        if (type == "ROOK") return new Rook(color);
        if (type == "BISHOP") return new Bishop(color);
        throw invalid_argument("Unknown piece type: " + type);
    }
};

class Board {
private:
    Piece* squares[8][8];

public:
    Board() {
        for (int r = 0; r < 8; r++)
            for (int c = 0; c < 8; c++)
                squares[r][c] = nullptr;
    }

    void placePiece(Position pos, Piece* piece) {
        squares[pos.row][pos.col] = piece;
    }

    Piece* getPiece(Position pos) {
        return squares[pos.row][pos.col];
    }

    bool isPathClear(Position from, Position to) {
        int rowStep = (to.row > from.row)-(to.row < from.row);
        int colStep = (to.col > from.col)-(to.col < from.col);
        int r = from.row + rowStep;
        int c = from.col + colStep;
        while (r != to.row || c != to.col) {
            if (squares[r][c] != nullptr) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    void movePiece(Position from, Position to) {
        Piece* piece = squares[from.row][from.col];
        squares[to.row][to.col] = piece;
        squares[from.row][from.col] = nullptr;
    }

    Position findKing(Color color) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece* piece = squares[r][c];
                if (piece != nullptr && piece->isKing() && piece->getColor() == color) {
                    return Position(r, c);
                }
            }
        }
        return Position(-1, -1);
    }

    bool isSquareAttacked(Position target, Color byColor) {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                Piece* piece = squares[r][c];
                if (piece != nullptr && piece->getColor() == byColor) {
                    if (piece->isValidMove(Position(r, c), target, *this)) return true;
                }
            }
        }
        return false;
    }
};

bool King::isValidMove(Position from, Position to, Board& board) {
    int rowDiff = abs(to.row-from.row);
    int colDiff = abs(to.col-from.col);
    return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
}

bool Rook::isValidMove(Position from, Position to, Board& board) {
    if (from.row != to.row && from.col != to.col) return false;
    return board.isPathClear(from, to);
}

bool Bishop::isValidMove(Position from, Position to, Board& board) {
    int rowDiff = abs(to.row-from.row);
    int colDiff = abs(to.col-from.col);
    if (rowDiff != colDiff || rowDiff == 0) return false;
    return board.isPathClear(from, to);
}

class MoveCommand {
private:
    Board* board;
    Position from;
    Position to;
    Piece* movedPiece;
    Piece* capturedPiece;

public:
    MoveCommand(Board* board, Position from, Position to)
        : board(board), from(from), to(to), movedPiece(nullptr), capturedPiece(nullptr) {}

    void execute() {
        movedPiece = board->getPiece(from);
        capturedPiece = board->getPiece(to);
        board->movePiece(from, to);
    }

    void undo() {
        board->placePiece(from, movedPiece);
        board->placePiece(to, capturedPiece);
    }
};

class ChessGame {
private:
    Board board;
    Color currentTurn;
    vector<MoveCommand> history;

    void setupBoard() {
        board.placePiece(Position(0, 0), PieceFactory::createPiece("ROOK", Color::WHITE));
        board.placePiece(Position(0, 4), PieceFactory::createPiece("KING", Color::WHITE));
        board.placePiece(Position(0, 5), PieceFactory::createPiece("BISHOP", Color::WHITE));
        board.placePiece(Position(7, 0), PieceFactory::createPiece("ROOK", Color::BLACK));
        board.placePiece(Position(7, 4), PieceFactory::createPiece("KING", Color::BLACK));
        board.placePiece(Position(7, 5), PieceFactory::createPiece("BISHOP", Color::BLACK));
    }

public:
    ChessGame() : currentTurn(Color::WHITE) {
        setupBoard();
    }

    bool makeMove(Position from, Position to) {
        Piece* piece = board.getPiece(from);
        if (piece == nullptr || piece->getColor() != currentTurn) {
            return false;
        }
        if (!piece->isValidMove(from, to, board)) {
            return false;
        }
        Piece* target = board.getPiece(to);
        if (target != nullptr && target->getColor() == piece->getColor()) {
            return false;
        }

        MoveCommand move(&board, from, to);
        move.execute();

        if (isKingInCheck(currentTurn)) {
            move.undo();
            return false;
        }

        history.push_back(move);
        currentTurn = (currentTurn == Color::WHITE) ? Color::BLACK : Color::WHITE;
        return true;
    }

    bool isKingInCheck(Color color) {
        Position kingPos = board.findKing(color);
        Color opponent = (color == Color::WHITE) ? Color::BLACK : Color::WHITE;
        return board.isSquareAttacked(kingPos, opponent);
    }

    Color getCurrentTurn() {
        return currentTurn;
    }
};

int main() {
    ChessGame game;

    bool move1 = game.makeMove(Position(0, 0), Position(0, 3));
    cout << "Move 1 (Rook a1-d1): " << (move1 ? "true" : "false") << ", turn now: " << colorName(game.getCurrentTurn()) << endl;

    bool move2 = game.makeMove(Position(7, 0), Position(7, 3));
    cout << "Move 2 (Rook a8-d8): " << (move2 ? "true" : "false") << ", turn now: " << colorName(game.getCurrentTurn()) << endl;

    bool invalidMove = game.makeMove(Position(0, 4), Position(2, 4));
    cout << "Move 3 (King illegal 2-square): " << (invalidMove ? "true" : "false") << endl;

    bool move4 = game.makeMove(Position(0, 4), Position(1, 4));
    cout << "Move 4 (King one step): " << (move4 ? "true" : "false") << endl;

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        ChessGame game = new ChessGame();

        bool move1 = game.MakeMove(new Position(0, 0), new Position(0, 3));
        Console.WriteLine("Move 1 (Rook a1-d1): " + move1.ToString().ToLower() + ", turn now: " + game.GetCurrentTurn());

        bool move2 = game.MakeMove(new Position(7, 0), new Position(7, 3));
        Console.WriteLine("Move 2 (Rook a8-d8): " + move2.ToString().ToLower() + ", turn now: " + game.GetCurrentTurn());

        bool invalidMove = game.MakeMove(new Position(0, 4), new Position(2, 4));
        Console.WriteLine("Move 3 (King illegal 2-square): " + invalidMove.ToString().ToLower());

        bool move4 = game.MakeMove(new Position(0, 4), new Position(1, 4));
        Console.WriteLine("Move 4 (King one step): " + move4.ToString().ToLower());
    }
}

enum Color { WHITE, BLACK }

class Position
{
    public int Row { get; private set; }
    public int Col { get; private set; }

    public Position(int row, int col)
    {
        Row = row;
        Col = col;
    }

    public bool Equals(Position other)
    {
        return Row == other.Row && Col == other.Col;
    }
}

abstract class Piece
{
    protected Color color;

    protected Piece(Color color)
    {
        this.color = color;
    }

    public Color GetColor()
    {
        return color;
    }

    public virtual bool IsKing()
    {
        return false;
    }

    public abstract bool IsValidMove(Position fromPos, Position toPos, Board board);
}

class King : Piece
{
    public King(Color color) : base(color) { }

    public override bool IsKing()
    {
        return true;
    }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        int rowDiff = Math.Abs(toPos.Row - fromPos.Row);
        int colDiff = Math.Abs(toPos.Col - fromPos.Col);
        return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0);
    }
}

class Rook : Piece
{
    public Rook(Color color) : base(color) { }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        if (fromPos.Row != toPos.Row && fromPos.Col != toPos.Col) return false;
        return board.IsPathClear(fromPos, toPos);
    }
}

class Bishop : Piece
{
    public Bishop(Color color) : base(color) { }

    public override bool IsValidMove(Position fromPos, Position toPos, Board board)
    {
        int rowDiff = Math.Abs(toPos.Row - fromPos.Row);
        int colDiff = Math.Abs(toPos.Col - fromPos.Col);
        if (rowDiff != colDiff || rowDiff == 0) return false;
        return board.IsPathClear(fromPos, toPos);
    }
}

static class PieceFactory
{
    public static Piece CreatePiece(string type, Color color)
    {
        switch (type)
        {
            case "KING": return new King(color);
            case "ROOK": return new Rook(color);
            case "BISHOP": return new Bishop(color);
            default: throw new ArgumentException("Unknown piece type: " + type);
        }
    }
}

class Board
{
    private Piece[,] squares = new Piece[8, 8];

    public void PlacePiece(Position pos, Piece piece)
    {
        squares[pos.Row, pos.Col] = piece;
    }

    public Piece GetPiece(Position pos)
    {
        return squares[pos.Row, pos.Col];
    }

    public bool IsPathClear(Position fromPos, Position toPos)
    {
        int rowStep = Math.Sign(toPos.Row - fromPos.Row);
        int colStep = Math.Sign(toPos.Col - fromPos.Col);
        int r = fromPos.Row + rowStep;
        int c = fromPos.Col + colStep;
        while (r != toPos.Row || c != toPos.Col)
        {
            if (squares[r, c] != null) return false;
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    public void MovePiece(Position fromPos, Position toPos)
    {
        Piece piece = squares[fromPos.Row, fromPos.Col];
        squares[toPos.Row, toPos.Col] = piece;
        squares[fromPos.Row, fromPos.Col] = null;
    }

    public Position FindKing(Color color)
    {
        for (int r = 0; r < 8; r++)
        {
            for (int c = 0; c < 8; c++)
            {
                Piece piece = squares[r, c];
                if (piece != null && piece.IsKing() && piece.GetColor() == color)
                {
                    return new Position(r, c);
                }
            }
        }
        return null;
    }

    public bool IsSquareAttacked(Position target, Color byColor)
    {
        for (int r = 0; r < 8; r++)
        {
            for (int c = 0; c < 8; c++)
            {
                Piece piece = squares[r, c];
                if (piece != null && piece.GetColor() == byColor)
                {
                    if (piece.IsValidMove(new Position(r, c), target, this)) return true;
                }
            }
        }
        return false;
    }
}

class MoveCommand
{
    private Board board;
    private Position fromPos;
    private Position toPos;
    private Piece movedPiece;
    private Piece capturedPiece;

    public MoveCommand(Board board, Position fromPos, Position toPos)
    {
        this.board = board;
        this.fromPos = fromPos;
        this.toPos = toPos;
    }

    public void Execute()
    {
        movedPiece = board.GetPiece(fromPos);
        capturedPiece = board.GetPiece(toPos);
        board.MovePiece(fromPos, toPos);
    }

    public void Undo()
    {
        board.PlacePiece(fromPos, movedPiece);
        board.PlacePiece(toPos, capturedPiece);
    }
}

class ChessGame
{
    private Board board;
    private Color currentTurn;
    private List<MoveCommand> history = new List<MoveCommand>();

    public ChessGame()
    {
        board = new Board();
        currentTurn = Color.WHITE;
        SetupBoard();
    }

    private void SetupBoard()
    {
        board.PlacePiece(new Position(0, 0), PieceFactory.CreatePiece("ROOK", Color.WHITE));
        board.PlacePiece(new Position(0, 4), PieceFactory.CreatePiece("KING", Color.WHITE));
        board.PlacePiece(new Position(0, 5), PieceFactory.CreatePiece("BISHOP", Color.WHITE));
        board.PlacePiece(new Position(7, 0), PieceFactory.CreatePiece("ROOK", Color.BLACK));
        board.PlacePiece(new Position(7, 4), PieceFactory.CreatePiece("KING", Color.BLACK));
        board.PlacePiece(new Position(7, 5), PieceFactory.CreatePiece("BISHOP", Color.BLACK));
    }

    public bool MakeMove(Position fromPos, Position toPos)
    {
        Piece piece = board.GetPiece(fromPos);
        if (piece == null || piece.GetColor() != currentTurn)
        {
            return false;
        }
        if (!piece.IsValidMove(fromPos, toPos, board))
        {
            return false;
        }
        Piece target = board.GetPiece(toPos);
        if (target != null && target.GetColor() == piece.GetColor())
        {
            return false;
        }

        MoveCommand move = new MoveCommand(board, fromPos, toPos);
        move.Execute();

        if (IsKingInCheck(currentTurn))
        {
            move.Undo();
            return false;
        }

        history.Add(move);
        currentTurn = (currentTurn == Color.WHITE) ? Color.BLACK : Color.WHITE;
        return true;
    }

    public bool IsKingInCheck(Color color)
    {
        Position kingPos = board.FindKing(color);
        Color opponent = (color == Color.WHITE) ? Color.BLACK : Color.WHITE;
        return board.IsSquareAttacked(kingPos, opponent);
    }

    public Color GetCurrentTurn()
    {
        return currentTurn;
    }
}

```

**go**

```go
package main

import "fmt"

type Color int

const (
	White Color = iota
	Black
)

func (c Color) String() string {
	if c == White {
		return "WHITE"
	}
	return "BLACK"
}

type Position struct {
	Row int
	Col int
}

func (p Position) Equals(other Position) bool {
	return p.Row == other.Row && p.Col == other.Col
}

type Piece interface {
	GetColor() Color
	IsKing() bool
	IsValidMove(from, to Position, board *Board) bool
}

type basePiece struct {
	color Color
}

func (p basePiece) GetColor() Color {
	return p.color
}

func (p basePiece) IsKing() bool {
	return false
}

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}

type King struct {
	basePiece
}

func NewKing(color Color) *King {
	return &King{basePiece{color: color}}
}

func (k *King) IsKing() bool {
	return true
}

func (k *King) IsValidMove(from, to Position, board *Board) bool {
	rowDiff := abs(to.Row - from.Row)
	colDiff := abs(to.Col - from.Col)
	return rowDiff <= 1 && colDiff <= 1 && !(rowDiff == 0 && colDiff == 0)
}

type Rook struct {
	basePiece
}

func NewRook(color Color) *Rook {
	return &Rook{basePiece{color: color}}
}

func (r *Rook) IsValidMove(from, to Position, board *Board) bool {
	if from.Row != to.Row && from.Col != to.Col {
		return false
	}
	return board.IsPathClear(from, to)
}

type Bishop struct {
	basePiece
}

func NewBishop(color Color) *Bishop {
	return &Bishop{basePiece{color: color}}
}

func (b *Bishop) IsValidMove(from, to Position, board *Board) bool {
	rowDiff := abs(to.Row - from.Row)
	colDiff := abs(to.Col - from.Col)
	if rowDiff != colDiff || rowDiff == 0 {
		return false
	}
	return board.IsPathClear(from, to)
}

type PieceFactory struct{}

func (PieceFactory) CreatePiece(pieceType string, color Color) (Piece, error) {
	switch pieceType {
	case "KING":
		return NewKing(color), nil
	case "ROOK":
		return NewRook(color), nil
	case "BISHOP":
		return NewBishop(color), nil
	default:
		return nil, fmt.Errorf("Unknown piece type: %s", pieceType)
	}
}

type Board struct {
	squares [8][8]Piece
}

func NewBoard() *Board {
	return &Board{}
}

func compare(a, b int) int {
	if a < b {
		return -1
	}
	if a > b {
		return 1
	}
	return 0
}

func (b *Board) PlacePiece(pos Position, piece Piece) {
	b.squares[pos.Row][pos.Col] = piece
}

func (b *Board) GetPiece(pos Position) Piece {
	return b.squares[pos.Row][pos.Col]
}

func (b *Board) IsPathClear(from, to Position) bool {
	rowStep := compare(to.Row, from.Row)
	colStep := compare(to.Col, from.Col)
	r := from.Row + rowStep
	c := from.Col + colStep
	for r != to.Row || c != to.Col {
		if b.squares[r][c] != nil {
			return false
		}
		r += rowStep
		c += colStep
	}
	return true
}

func (b *Board) MovePiece(from, to Position) {
	piece := b.squares[from.Row][from.Col]
	b.squares[to.Row][to.Col] = piece
	b.squares[from.Row][from.Col] = nil
}

func (b *Board) FindKing(color Color) *Position {
	for r := 0; r < 8; r++ {
		for c := 0; c < 8; c++ {
			piece := b.squares[r][c]
			if piece != nil && piece.IsKing() && piece.GetColor() == color {
				return &Position{r, c}
			}
		}
	}
	return nil
}

func (b *Board) IsSquareAttacked(target Position, byColor Color) bool {
	for r := 0; r < 8; r++ {
		for c := 0; c < 8; c++ {
			piece := b.squares[r][c]
			if piece != nil && piece.GetColor() == byColor {
				if piece.IsValidMove(Position{r, c}, target, b) {
					return true
				}
			}
		}
	}
	return false
}

type MoveCommand struct {
	board         *Board
	from          Position
	to            Position
	movedPiece    Piece
	capturedPiece Piece
}

func NewMoveCommand(board *Board, from, to Position) *MoveCommand {
	return &MoveCommand{board: board, from: from, to: to}
}

func (m *MoveCommand) Execute() {
	m.movedPiece = m.board.GetPiece(m.from)
	m.capturedPiece = m.board.GetPiece(m.to)
	m.board.MovePiece(m.from, m.to)
}

func (m *MoveCommand) Undo() {
	m.board.PlacePiece(m.from, m.movedPiece)
	m.board.PlacePiece(m.to, m.capturedPiece)
}

type ChessGame struct {
	board       *Board
	currentTurn Color
	history     []*MoveCommand
}

func NewChessGame() *ChessGame {
	g := &ChessGame{board: NewBoard(), currentTurn: White}
	g.setupBoard()
	return g
}

func (g *ChessGame) setupBoard() {
	factory := PieceFactory{}
	place := func(row, col int, pieceType string, color Color) {
		piece, err := factory.CreatePiece(pieceType, color)
		if err != nil {
			panic(err)
		}
		g.board.PlacePiece(Position{row, col}, piece)
	}
	place(0, 0, "ROOK", White)
	place(0, 4, "KING", White)
	place(0, 5, "BISHOP", White)
	place(7, 0, "ROOK", Black)
	place(7, 4, "KING", Black)
	place(7, 5, "BISHOP", Black)
}

func (g *ChessGame) MakeMove(from, to Position) bool {
	piece := g.board.GetPiece(from)
	if piece == nil || piece.GetColor() != g.currentTurn {
		return false
	}
	if !piece.IsValidMove(from, to, g.board) {
		return false
	}
	target := g.board.GetPiece(to)
	if target != nil && target.GetColor() == piece.GetColor() {
		return false
	}

	move := NewMoveCommand(g.board, from, to)
	move.Execute()

	if g.IsKingInCheck(g.currentTurn) {
		move.Undo()
		return false
	}

	g.history = append(g.history, move)
	if g.currentTurn == White {
		g.currentTurn = Black
	} else {
		g.currentTurn = White
	}
	return true
}

func (g *ChessGame) IsKingInCheck(color Color) bool {
	kingPos := g.board.FindKing(color)
	opponent := White
	if color == White {
		opponent = Black
	}
	return g.board.IsSquareAttacked(*kingPos, opponent)
}

func (g *ChessGame) GetCurrentTurn() Color {
	return g.currentTurn
}

func main() {
	game := NewChessGame()

	move1 := game.MakeMove(Position{0, 0}, Position{0, 3})
	fmt.Printf("Move 1 (Rook a1-d1): %v, turn now: %v\n", move1, game.GetCurrentTurn())

	move2 := game.MakeMove(Position{7, 0}, Position{7, 3})
	fmt.Printf("Move 2 (Rook a8-d8): %v, turn now: %v\n", move2, game.GetCurrentTurn())

	invalidMove := game.MakeMove(Position{0, 4}, Position{2, 4})
	fmt.Printf("Move 3 (King illegal 2-square): %v\n", invalidMove)

	move4 := game.MakeMove(Position{0, 4}, Position{1, 4})
	fmt.Printf("Move 4 (King one step): %v\n", move4)
}

```

---

## Folder Structure

**java**

```java
src/
  main/
    java/
      chess/
        Color.java
        Position.java
        Piece.java
        King.java
        Rook.java
        Bishop.java
        PieceFactory.java
        Board.java
        MoveCommand.java
        ChessGame.java
        Main.java
```

**python**

```python
chess/
  color.py
  position.py
  piece.py
  pieces.py
  piece_factory.py
  board.py
  move_command.py
  chess_game.py
  main.py
```

**cpp**

```cpp
chess/
  Position.h
  Piece.h
  Pieces.h
  PieceFactory.h
  Board.h
  MoveCommand.h
  ChessGame.h
  main.cpp
```

**csharp**

```csharp
chess/
  Color.cs
  Position.cs
  Piece.cs
  Pieces.cs
  PieceFactory.cs
  Board.cs
  MoveCommand.cs
  ChessGame.cs
  Program.cs
```

**go**

```go
chess/
  color.go
  position.go
  piece.go
  pieces.go
  piece_factory.go
  board.go
  move_command.go
  chess_game.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            src/
              main/
                java/
                  chess/
                    Color.java
                    Position.java
                    Piece.java
                    King.java
                    Rook.java
                    Bishop.java
                    PieceFactory.java
                    Board.java
                    MoveCommand.java
                    ChessGame.java
                    Main.java
            """;
        System.out.print(tree);
    }
}

```

---

## Interview Discussion Points

- Why does Board expose isSquareAttacked() as a generic query rather than ChessGame directly checking each opposing piece itself? Because "is this square attacked" is a board-level structural fact, keeping it on Board lets both check detection and any future move-legality feature (like castling through check) reuse the exact same query.
- Why does MoveCommand need to remember the captured piece, not just the moved one? Because undo() must restore BOTH squares correctly, the destination square is not always empty before the move.
- Why is checkmate detection deliberately excluded from this core implementation? Because it requires exploring every legal response the player has, a materially larger search algorithm, isolating it keeps the core move-legality design clean and independently understandable.

---

## Trade-offs & Alternative Designs

- An alternative could represent the board as a flat 64-element array instead of an 8x8 grid, marginally simpler indexing math, at the cost of less readable row/column access throughout the codebase.
- A simpler design could skip the Command pattern and just simulate a move with a temporary board copy for check-testing, avoiding execute/undo bookkeeping, at the cost of copying the entire board on every single move attempt.
- Using bitboards (a real technique from production chess engines) would make move generation and attack detection dramatically faster at large scale, at the cost of far less readable code, not a good fit for a teaching-oriented LLD design.

---

## Production Considerations & Best Practices

- Persist the move history (already modeled via the MOVE table) so games can be resumed after a disconnect or server restart.
- Validate every move server-side even if a client also validates locally, never trust a client to enforce game rules.
- Add rate limiting on move submission per player to prevent a buggy or malicious client from flooding makeMove() calls.
- Expose a read-only board snapshot API separately from makeMove(), so spectators or replay tooling never risk mutating game state.
