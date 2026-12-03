# UML First vs Code First

*Master Low Level Design › LLD Interview Approach*

Source: https://algorithmxlr8.io/lld/uml-vs-code-first

*There are two ways to design in an LLD interview: sketch the structure first as a diagram, or start writing classes directly. Both work, and neither is right or wrong. The real skill is knowing when to use each.*

![Topic overview: uml-vs-code-first](../images/uml-vs-code-first/1782974121956-997437586.png)

UML first means drawing the classes and their relationships before coding. Code first means jumping into writing class skeletons and letting the structure emerge. They suit different people and different problems.

This lesson explains both approaches in depth, weighs their tradeoffs, and gives you a practical middle path that most strong candidates actually use.

> **The honest truth**
> 
> Interviewers do not care which one you pick. They care that your design is clear and that you can implement it. Choose whatever helps you communicate best.

---

## 1. What Each Approach Means

![UML first draws before coding, code first lets structure emerge](../images/uml-vs-code-first/1782972241263-782636753.png)

#### UML first

You draw boxes for classes, list their fields and methods, and connect them with lines showing relationships. Only after the picture is clear do you write any code.

#### Code first

You start writing class skeletons straight away, adding fields and methods as you think, and let the design take shape on the page as you go.

Both aim at the same goal, a clean set of classes, they just arrive there from different directions.

---

#### A Quick Word on What UML Is

UML, the Unified Modeling Language, is a standard way to draw software designs. For LLD, you only need the class diagram, which shows classes as boxes and relationships as lines.

- A box has three parts: the name, the fields, and the methods.
- Lines connect classes to show associations and has a relationships.
- A hollow arrow points from a child to its parent for inheritance.

> **You do not need perfect UML**
> 
> A simple box and arrow sketch is enough in an interview. Precise notation is not the point, clear communication is.

---

## 2. A Simple Class Sketch

![A simple parking lot class sketch](../images/uml-vs-code-first/1782974129057-311985486.png)

Here is what a rough class sketch captures, written out as the classes it represents.

**java**

```java
// ParkingLot
//   - levels: List<Level>
//   + park(Vehicle): Ticket
//   + unpark(Ticket): double
//
// Level
//   - spots: List<Spot>
//
// Vehicle  <|--  Car        (Car is a Vehicle)
```

That tiny map shows the fields, the key methods, and the relationships. Whether you draw it or write it, this is the structure you are agreeing on before coding.

---

#### UML First: How It Works

You spend the first part of the design drawing the class map. You place the entities, add their fields and methods, and connect them. Only once the picture makes sense do you turn boxes into code.

This suits complex problems with many classes, where seeing the whole shape first prevents you from getting lost in details.

---

## 3. UML First: The Tradeoffs

**✅ Pros**

- Gives a clear big picture before details
- Makes relationships easy to see and discuss
- Great for complex systems with many classes
- Easy for the interviewer to follow along

**❌ Cons**

- Can eat time if you over polish the diagram
- Risk of a pretty picture with no working code
- Feels slow for simple problems

---

#### Code First: How It Works

You start writing class skeletons immediately. As you add fields and methods, the relationships reveal themselves, and you adjust as you go.

This suits people who think in code and problems that are small and focused, where a full diagram would be overkill.

---

## 4. Code First: The Tradeoffs

**✅ Pros**

- Produces real, concrete classes quickly
- Feels natural if you think in code
- Shows you can actually implement, not just draw

**❌ Cons**

- Easy to lose the big picture
- Relationships can get tangled without a map
- Harder for the interviewer to see the whole design

---

#### When to Use Which

Match the approach to the problem and to how you think best.

| Situation | Better Approach |
|---|---|
| Many entities and relationships | UML first, to map it out |
| A small, focused problem | Code first, to move fast |
| You think visually | UML first |
| You think in code | Code first |
| Complex inheritance to reason about | UML first |

---

## 5. The Hybrid Approach

![Sketch, confirm, code, then extend](../images/uml-vs-code-first/1782972244514-123819731.png)

You do not have to pick one purely. The approach many senior engineers use blends both, and it is the one we recommend.

1. Sketch the key classes and their relationships quickly, with no attempt at perfection.
2. Confirm the structure with the interviewer out loud.
3. Then write the important classes and methods in code.
4. Refer back to the sketch as you extend the design during follow ups.

> A rough sketch plus real code beats a beautiful diagram with no implementation, every single time.

---

#### Reading Relationships in a Sketch

When you draw, a few simple conventions help the interviewer follow along without formal notation.

- A plain line for association, where one class uses another.
- A line noting one or many for has a relationships.
- An arrow toward the parent for inheritance, the is a relationship.

Clear, consistent arrows matter far more than exact UML symbols. The goal is shared understanding, not a textbook diagram.

---

## 6. A Worked Example, Both Ways

Take a small prompt, design a deck of cards, and see both approaches.

#### UML first

You would draw three boxes: Card with a suit and a rank, Deck holding a list of Cards, and an enum for Suit. Lines show the Deck has many Cards. Then you code from that map.

#### Code first

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Deck deck = new Deck();
        System.out.println("Deck has " + deck.cards.size() + " cards");
        Card card = deck.draw();
        System.out.println("Drew " + card.rank + " of " + card.suit);
        card = deck.draw();
        System.out.println("Drew " + card.rank + " of " + card.suit);
        System.out.println("Deck has " + deck.cards.size() + " cards");
    }
}

enum Suit { HEARTS, SPADES, DIAMONDS, CLUBS }

class Card {
    Suit suit;
    int rank;

    Card(Suit suit, int rank) {
        this.suit = suit;
        this.rank = rank;
    }
}

class Deck {
    List<Card> cards = new ArrayList<>();

    Deck() {
        for (Suit suit : Suit.values()) {
            for (int rank = 1; rank <= 13; rank++) {
                cards.add(new Card(suit, rank));
            }
        }
    }

    Card draw() {
        return cards.remove(cards.size() - 1);
    }
}
```

**python**

```python
from dataclasses import dataclass
from enum import Enum, auto


class Suit(Enum):
    HEARTS = auto(); SPADES = auto(); DIAMONDS = auto(); CLUBS = auto()


@dataclass
class Card:
    suit: Suit
    rank: int


class Deck:
    def __init__(self):
        self.cards: list[Card] = []
        for suit in Suit:
            for rank in range(1, 14):
                self.cards.append(Card(suit, rank))

    def draw(self) -> Card:
        return self.cards.pop()


def main():
    deck = Deck()
    print(f"Deck has {len(deck.cards)} cards")
    card = deck.draw()
    print(f"Drew {card.rank} of {card.suit.name}")
    card = deck.draw()
    print(f"Drew {card.rank} of {card.suit.name}")
    print(f"Deck has {len(deck.cards)} cards")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

enum class Suit { HEARTS, SPADES, DIAMONDS, CLUBS };

std::string suitName(Suit s) {
    switch (s) {
        case Suit::HEARTS: return "HEARTS";
        case Suit::SPADES: return "SPADES";
        case Suit::DIAMONDS: return "DIAMONDS";
        default: return "CLUBS";
    }
}

struct Card { Suit suit; int rank; };

class Deck {
    std::vector<Card> cards;
public:
    Deck() {
        for (Suit suit : {Suit::HEARTS, Suit::SPADES, Suit::DIAMONDS, Suit::CLUBS}) {
            for (int rank = 1; rank <= 13; rank++) {
                cards.push_back({suit, rank});
            }
        }
    }

    Card draw() {
        Card card = cards.back();
        cards.pop_back();
        return card;
    }

    size_t size() const { return cards.size(); }
};

int main() {
    Deck deck;
    std::cout << "Deck has " << deck.size() << " cards\n";
    Card card = deck.draw();
    std::cout << "Drew " << card.rank << " of " << suitName(card.suit) << "\n";
    card = deck.draw();
    std::cout << "Drew " << card.rank << " of " << suitName(card.suit) << "\n";
    std::cout << "Deck has " << deck.size() << " cards\n";
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        Deck deck = new Deck();
        Console.WriteLine("Deck has " + deck.Cards.Count + " cards");
        Card card = deck.Draw();
        Console.WriteLine("Drew " + card.Rank + " of " + card.Suit);
        card = deck.Draw();
        Console.WriteLine("Drew " + card.Rank + " of " + card.Suit);
        Console.WriteLine("Deck has " + deck.Cards.Count + " cards");
    }
}

enum Suit { HEARTS, SPADES, DIAMONDS, CLUBS }

class Card
{
    public Suit Suit;
    public int Rank;

    public Card(Suit suit, int rank)
    {
        Suit = suit;
        Rank = rank;
    }
}

class Deck
{
    public List<Card> Cards = new List<Card>();

    public Deck()
    {
        foreach (Suit suit in Enum.GetValues(typeof(Suit)))
        {
            for (int rank = 1; rank <= 13; rank++)
            {
                Cards.Add(new Card(suit, rank));
            }
        }
    }

    public Card Draw()
    {
        Card card = Cards[Cards.Count - 1];
        Cards.RemoveAt(Cards.Count - 1);
        return card;
    }
}
```

**go**

```go
package main

import "fmt"

type Suit int

const (
	HEARTS Suit = iota
	SPADES
	DIAMONDS
	CLUBS
)

func (s Suit) String() string {
	return [...]string{"HEARTS", "SPADES", "DIAMONDS", "CLUBS"}[s]
}

type Card struct {
	Suit Suit
	Rank int
}

type Deck struct {
	Cards []Card
}

func NewDeck() *Deck {
	d := &Deck{}
	for _, suit := range []Suit{HEARTS, SPADES, DIAMONDS, CLUBS} {
		for rank := 1; rank <= 13; rank++ {
			d.Cards = append(d.Cards, Card{Suit: suit, Rank: rank})
		}
	}
	return d
}

func (d *Deck) Draw() Card {
	card := d.Cards[len(d.Cards)-1]
	d.Cards = d.Cards[:len(d.Cards)-1]
	return card
}

func main() {
	deck := NewDeck()
	fmt.Printf("Deck has %d cards\n", len(deck.Cards))
	card := deck.Draw()
	fmt.Printf("Drew %d of %s\n", card.Rank, card.Suit)
	card = deck.Draw()
	fmt.Printf("Drew %d of %s\n", card.Rank, card.Suit)
	fmt.Printf("Deck has %d cards\n", len(deck.Cards))
}
```

For a problem this small, code first is faster. For a full casino system with players, bets, and rules, sketching first would keep you oriented.

---

## 7. Communicate Whichever You Choose

The approach matters less than the talking. Whether you draw or code, narrate what each class is for and how it connects. A silent design is hard to follow no matter the method.

> **The real deciding factor**
> 
> The interviewer wants to see both your structure and that you can implement it. Do not spend the whole session drawing, and do not code so fast the design becomes a tangle.

---

## 8. The Interview Reality

In practice, most successful candidates do a light hybrid: a two minute rough sketch to agree the shape, then straight into code. This gives the interviewer the map and gives you a finished, working design.

Time is the constraint. Whatever you choose, leave enough of the session to write the core classes, because a working design speaks louder than a drawing.

---

## 9. The Elements of a Class Box

A class in a sketch is a box with three parts stacked vertically: the class name on top, the fields in the middle, and the methods at the bottom.

**java**

```java
+---------------------+
|      ParkingLot     |   <- name
+---------------------+
| - levels: Level[]   |   <- fields
+---------------------+
| + park(Vehicle)     |   <- methods
| + unpark(Ticket)    |
+---------------------+
```

A plus sign means public, a minus sign means private. That is nearly all the notation you need for an LLD sketch.

---

## 10. Showing Multiplicity in a Sketch

Next to a relationship line, a small label shows how many. A one and a star (meaning many) is the most common pair you will draw.

- 1 to 1: a Ticket to one Vehicle
- 1 to many: a ParkingLot to many Levels
- many to many: Students to Courses

Marking one or many on the line tells the reader instantly whether a class holds a single reference or a list.

---

## 11. A Second Example: Chess, Both Ways

![A chess class sketch with piece inheritance](../images/uml-vs-code-first/1782974131413-277371915.png)

Take a chess game to see the two approaches once more.

> 🧪 **UML first**
> 
> Boxes for Board, Piece, and Player, with Piece as a parent of Pawn, Rook, and so on. Lines show a Board has many Pieces. Then you code from the map.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Board board = new Board();
        System.out.println("Board has " + board.cells.length * board.cells[0].length + " cells");
        Piece pawn = new Pawn();
        check(pawn, board.cells[1][4], board.cells[2][4]);
        check(pawn, board.cells[1][4], board.cells[3][5]);
        check(pawn, board.cells[1][4], board.cells[0][4]);
    }

    static void check(Piece piece, Cell from, Cell to) {
        System.out.println("Pawn " + from + " to " + to + ": " + piece.canMove(from, to));
    }
}

abstract class Piece { abstract boolean canMove(Cell from, Cell to); }

class Pawn extends Piece {
    boolean canMove(Cell from, Cell to) {
        return to.col == from.col && to.row == from.row + 1;
    }
}

class Board {
    Cell[][] cells = new Cell[8][8];

    Board() {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                cells[r][c] = new Cell(r, c);
            }
        }
    }
}

class Cell {
    int row;
    int col;

    Cell(int row, int col) {
        this.row = row;
        this.col = col;
    }

    public String toString() {
        return "(" + row + "," + col + ")";
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Cell:
    def __init__(self, row: int, col: int):
        self.row = row
        self.col = col

    def __str__(self) -> str:
        return f"({self.row},{self.col})"


class Piece(ABC):
    @abstractmethod
    def can_move(self, frm, to) -> bool: ...


class Pawn(Piece):
    def can_move(self, frm, to) -> bool:
        return to.col == frm.col and to.row == frm.row + 1


class Board:
    def __init__(self):
        self.cells = [[Cell(r, c) for c in range(8)] for r in range(8)]


def check(piece: Piece, frm: Cell, to: Cell) -> None:
    print(f"Pawn {frm} to {to}: {str(piece.can_move(frm, to)).lower()}")


def main():
    board = Board()
    print(f"Board has {len(board.cells) * len(board.cells[0])} cells")
    pawn = Pawn()
    check(pawn, board.cells[1][4], board.cells[2][4])
    check(pawn, board.cells[1][4], board.cells[3][5])
    check(pawn, board.cells[1][4], board.cells[0][4])


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <array>
#include <iostream>
#include <string>

struct Cell {
    int row = 0;
    int col = 0;
    std::string str() const { return "(" + std::to_string(row) + "," + std::to_string(col) + ")"; }
};

class Piece { public: virtual ~Piece() = default; virtual bool canMove(const Cell& from, const Cell& to) = 0; };

class Pawn : public Piece {
public:
    bool canMove(const Cell& from, const Cell& to) override {
        return to.col == from.col && to.row == from.row + 1;
    }
};

class Board {
public:
    std::array<std::array<Cell, 8>, 8> cells;
    Board() {
        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {
                cells[r][c] = Cell{r, c};
            }
        }
    }
};

void check(Piece& piece, const Cell& from, const Cell& to) {
    std::cout << "Pawn " << from.str() << " to " << to.str() << ": " << (piece.canMove(from, to) ? "true" : "false") << "\n";
}

int main() {
    Board board;
    std::cout << "Board has " << board.cells.size() * board.cells[0].size() << " cells\n";
    Pawn pawn;
    check(pawn, board.cells[1][4], board.cells[2][4]);
    check(pawn, board.cells[1][4], board.cells[3][5]);
    check(pawn, board.cells[1][4], board.cells[0][4]);
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Board board = new Board();
        Console.WriteLine("Board has " + board.Cells.GetLength(0) * board.Cells.GetLength(1) + " cells");
        Piece pawn = new Pawn();
        Check(pawn, board.Cells[1, 4], board.Cells[2, 4]);
        Check(pawn, board.Cells[1, 4], board.Cells[3, 5]);
        Check(pawn, board.Cells[1, 4], board.Cells[0, 4]);
    }

    static void Check(Piece piece, Cell from, Cell to)
    {
        Console.WriteLine("Pawn " + from + " to " + to + ": " + (piece.CanMove(from, to) ? "true" : "false"));
    }
}

abstract class Piece
{
    public abstract bool CanMove(Cell from, Cell to);
}

class Pawn : Piece
{
    public override bool CanMove(Cell from, Cell to)
    {
        return to.Col == from.Col && to.Row == from.Row + 1;
    }
}

class Board
{
    public Cell[,] Cells = new Cell[8, 8];

    public Board()
    {
        for (int r = 0; r < 8; r++)
        {
            for (int c = 0; c < 8; c++)
            {
                Cells[r, c] = new Cell(r, c);
            }
        }
    }
}

class Cell
{
    public int Row;
    public int Col;

    public Cell(int row, int col)
    {
        Row = row;
        Col = col;
    }

    public override string ToString()
    {
        return "(" + Row + "," + Col + ")";
    }
}
```

**go**

```go
package main

import "fmt"

type Cell struct {
	Row int
	Col int
}

func (c *Cell) String() string {
	return fmt.Sprintf("(%d,%d)", c.Row, c.Col)
}

type Piece interface {
	CanMove(from, to *Cell) bool
}

type Pawn struct{}

func (p *Pawn) CanMove(from, to *Cell) bool {
	return to.Col == from.Col && to.Row == from.Row+1
}

type Board struct {
	Cells [8][8]*Cell
}

func NewBoard() *Board {
	b := &Board{}
	for r := 0; r < 8; r++ {
		for c := 0; c < 8; c++ {
			b.Cells[r][c] = &Cell{Row: r, Col: c}
		}
	}
	return b
}

func check(piece Piece, from, to *Cell) {
	fmt.Printf("Pawn %s to %s: %t\n", from, to, piece.CanMove(from, to))
}

func main() {
	board := NewBoard()
	fmt.Printf("Board has %d cells\n", len(board.Cells)*len(board.Cells[0]))
	var pawn Piece = &Pawn{}
	check(pawn, board.Cells[1][4], board.Cells[2][4])
	check(pawn, board.Cells[1][4], board.Cells[3][5])
	check(pawn, board.Cells[1][4], board.Cells[0][4])
}
```

Chess has real inheritance among pieces, so a quick sketch of that hierarchy first keeps you oriented before you code.

---

## 12. Tips for a Clean Sketch

A few habits keep a sketch readable under interview pressure.

- Write only the important fields and methods, not every getter
- Space boxes out so lines do not cross in a tangle
- Use consistent arrows for the same kind of relationship
- Leave room to add classes when follow ups arrive

---

## 13. Practising Both Approaches

You do not have to commit to one style forever. Practise a few problems drawing a quick sketch first, and a few writing code straight away. You will soon feel which one suits you and which suits each kind of problem.

- Try a small problem code first, like a deck of cards
- Try a large one sketch first, like a booking system
- Notice where each felt faster and clearer

> **Build your own instinct**
> 
> After a handful of practice problems, choosing an approach becomes automatic. You will glance at a prompt and simply know whether to sketch or to code.

---

## 14. Common Mistakes

**✅ Pros**

- Sketch just enough to agree the shape
- Move to code with time to spare
- Explain your classes as you go
- Pick the approach that fits the problem

**❌ Cons**

- Polishing a diagram for twenty minutes
- Coding so fast it becomes a tangle
- Designing in silence
- Forcing UML on a tiny problem

---

## 15. Common Questions

**Which one do interviewers prefer?** - Neither in particular. They want a clear design and working classes. Use whichever gets you there while communicating well.

**Do I need to know formal UML notation?** - No. A simple box and arrow sketch is enough. Precise symbols are not the point, clear communication is.

**What if I run low on time?** - Favour writing the core classes over perfecting a diagram. A working design beats a drawing every time.

**Can I switch approaches midway?** - Yes. Many people sketch a little, then drop into code once the shape is clear. That hybrid is often the strongest choice.

---

## 16. Key Takeaways

- UML first draws the structure before coding, code first lets it emerge.
- UML first suits complex, many class problems, code first suits small focused ones.
- You do not need formal UML, a rough box and arrow sketch is enough.
- The hybrid, a quick sketch then code, is what most strong candidates use.
- Whatever you choose, communicate and leave time to write real classes.

However you present it, the design will not survive first contact unchanged. Interviewers will push with follow up questions, and handling those well is the final piece.
