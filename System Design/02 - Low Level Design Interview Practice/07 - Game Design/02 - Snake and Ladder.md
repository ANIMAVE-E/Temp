# Snake and Ladder

*Low Level Design Interview Practice › Game Design*

Difficulty: **N/A** · Asked: **Medium** · Companies: Walmart, Intuit · Full Access

Source: https://algorithmxlr8.io/lld-problems/snake-and-ladder

## Content

## 1. Problem Statement

Design a **Snake and Ladder Game** for two or more players on a numbered board. Players take turns rolling a dice and moving forward, automatically sliding down any snake they land on, or climbing any ladder they land on, until someone reaches the final cell exactly.- **Actors:** two or more players taking turns.
- **Scope:** a single board with a configurable size, plus a set of snakes and ladders.
- **Goal:** guarantee every board configuration is internally consistent, and every turn correctly applies dice, snakes, ladders and the win condition.

The one rule this entire system exists to enforce: **a player only wins by landing on the exact final cell, and every snake or ladder always resolves the same way, every single time.** Everything else supports that.

---

## 2. Functional Requirements

1. The system shall support two or more players taking turns in order.
2. The system shall roll a dice each turn and move the current player forward by that amount.
3. If a player lands on a snake, the system shall move them down to the snake’s tail automatically.
4. If a player lands on a ladder, the system shall move them up to the ladder’s top automatically.
5. A roll that would move a player past the final cell shall be rejected, forfeiting that turn.
6. The system shall declare a winner the moment a player lands exactly on the final cell.

---

## 3. Non-Functional Requirements

![](../images/snake-and-ladder/1784892375784-920375576.png)

- **Fairness:** every player’s roll must go through the exact same dice rule, no player gets special treatment.
- **Extensibility:** it should be possible to swap in a different dice rule (two dice, a weighted dice) without touching the core game loop.
- **Observability:** every snake bite, ladder climb and win must be visible to anything watching the game, not buried inside internal logic.
- **Validity:** a board’s snake and ladder configuration must be checked for internal consistency before the game ever starts.
- **Thread Safety:** two near-simultaneous turn submissions must never corrupt whose turn it actually is.

---

## 4. Clarifying Questions

1. How many players does the game need to support, a fixed two, or an arbitrary number?
2. What should happen if a roll would take a player past the final cell, forfeit the turn, or clamp to the final cell?
3. Should the board size and snake/ladder layout be configurable, or fixed at a standard 100 cells?
4. Do we need to support multiple dice (e.g. rolling two dice and summing them)?
5. Is a single game session enough, or do we need to persist and resume an in-progress game?

---

## 5. Assumptions & Constraints

- A roll that would overshoot the final cell forfeits the turn entirely, the player stays exactly where they were, matching the most common house rule.
- The board size and every snake/ladder position are configurable at game creation time via BoardFactory.
- A single 1-6 dice is used by default, but the dice mechanism itself is pluggable.
- The game supports two or more players, turn order is simply the order they were registered in.
- Persistence between sessions is out of scope for the core game loop, a database design is still covered separately.

---

## 6. Core Entities

![](../images/snake-and-ladder/1784892377499-564074421.png)

- **Board:** the fixed size and snake/ladder layout every player moves across.
- **DiceStrategy:** however a roll value gets produced, random or otherwise.
- **Player:** a name and a current position on the board.
- **GameListener:** anything that wants to react to a snake bite, ladder climb, or win.
- **SnakeAndLadderGame:** the orchestrator tying turns, rolls, movement and events together.

---

## 7. Relationships Between Entities

![](../images/snake-and-ladder/1784892378939-551667328.png)

- **Composition:** SnakeAndLadderGame composes its Board, the board has no purpose outside the specific game session that owns it.
- **Aggregation:** the game aggregates its Player list, players could conceptually be reused across a rematch with a fresh board.
- **Association:** the game is associated with a DiceStrategy and zero or more GameListeners, both swappable independently of the game’s own lifecycle.
- **Realization:** FixedSequenceDiceStrategy realizes DiceStrategy; ConsoleGameListener realizes GameListener.

---

## 8. UML Class Diagram

![](../images/snake-and-ladder/1784892391581-557400307.png)

Notice that SnakeAndLadderGame never directly touches dice-rolling logic or snake/ladder lookup logic itself, both are delegated to DiceStrategy and Board respectively. This separation is exactly what keeps the game loop itself simple and stable.

---

## 9. Design Patterns Used

Three patterns keep this design flexible and correct.

---

### 9.1 Strategy Pattern

![](../images/snake-and-ladder/1784892380443-340675627.png)

**Why needed:** real gameplay needs genuine randomness, but tests and demos need fully reproducible rolls. **Why best:** SnakeAndLadderGame only ever calls dice.roll(), it has no idea whether that roll is random or scripted. **What it solves:** lets the exact same game loop run identically whether it is being played for real or being verified for correctness.

---

### 9.2 Observer Pattern

![](../images/snake-and-ladder/1784892382128-963535210.png)

**Why needed:** a console UI, a web UI, and an analytics tracker might all want to know about the same events, without the game itself needing to know any of them exist. **Why best:** new listener types (a stats tracker, a replay recorder) can be added freely with zero changes to SnakeAndLadderGame. **What it solves:** keeps event reporting fully decoupled from game logic.

---

### 9.3 Factory Pattern

![](../images/snake-and-ladder/1784892383633-266640770.png)

**Why needed:** a snake or ladder pointing the wrong direction, or two entries on the same cell, would silently corrupt gameplay if not caught immediately. **Why best:** BoardFactory is the single place all of this validation lives, a Board can never exist in an invalid state. **What it solves:** guarantees every Board the game ever plays on is already known to be internally consistent.

---

## 10. Class Design

- **Board:** responsibility is knowing the board size and resolving any cell to its true final position. Attributes: size, snakesAndLadders. Methods: getSize(), getFinalPosition().
- **BoardFactory:** responsibility is validating a proposed layout before a Board is created. Methods: createBoard() (static).
- **Player:** responsibility is holding a name and a current position. Attributes: name, position. Methods: getName(), getPosition(), setPosition().
- **SnakeAndLadderGame:** responsibility is running turns and coordinating rolls, movement, and events. Attributes: board, dice, players, currentPlayerIndex, listeners. Methods: addListener(), playTurn().

---

## 11. Interface Design

![](../images/snake-and-ladder/1784892385170-772997196.png)

**DiceStrategy** isolates how a roll is produced, letting real randomness and scripted testing coexist behind one contract. **GameListener** isolates reactions to game events, letting any number of independent observers watch the same game without coupling to each other.

---

## 12. Sequence Diagrams

Three workflows matter most: a ladder climb, a snake bite, and an overshoot that wastes a turn.

---

### 12.1 Landing on a Ladder

![](../images/snake-and-ladder/1784892394092-878312452.png)

The dice value is added to the player’s position first, only afterward does the board check whether that landing cell has a ladder on it.

---

### 12.2 Landing on a Snake

![](../images/snake-and-ladder/1784892396069-5034141.png)

The mechanism is symmetric to a ladder, the only difference is whether the resolved final position is higher or lower than where the dice roll originally landed.

---

### 12.3 An Overshooting Roll

![](../images/snake-and-ladder/1784892397703-886957647.png)

This is the one case where the board is never even consulted, the overshoot check happens first, and the turn simply passes to the next player unchanged.

---

## 13. Important Workflows

![](../images/snake-and-ladder/1784892386701-368183717.png)

- **Happy path, plain move:** the roll lands on a cell with no snake or ladder, the player simply advances that many cells.
- **Happy path, ladder climb:** the roll lands exactly on a ladder’s start cell, the player is moved up to the ladder’s top instead.
- **Happy path, snake bite:** the roll lands exactly on a snake’s head cell, the player is moved down to the snake’s tail instead.
- **Failure, overshoot:** the roll would move the player past the final cell, the turn is forfeited and play passes to the next player unchanged.

---

## 14. Public APIs / Methods

- **SnakeAndLadderGame.playTurn():** plays exactly one turn for the current player, returns whether that turn won the game.
- **SnakeAndLadderGame.addListener(GameListener):** registers a new observer for game events.
- **Board.getFinalPosition(int position):** resolves a raw landing cell to where the player actually ends up.
- **BoardFactory.createBoard(size, snakes, ladders):** the only way to construct a Board, guaranteeing it is valid.

---

## 15. Exception Handling

![](../images/snake-and-ladder/1784892388360-562976962.png)

- **Invalid input:** a snake configured to move a player upward, or a ladder configured to move a player downward, is rejected immediately at board creation.
- **Resource unavailable:** not directly applicable to the in-memory version, a persisted variant would need to handle a failed save gracefully.
- **Business-rule violation:** a cell configured as both a snake start and a ladder start is rejected at board creation, this ambiguity can never reach actual gameplay.
- **System failure:** a broken game listener throwing an exception should be caught per-listener, not allowed to prevent the player’s position from updating correctly.

---

## 16. Concurrency Considerations

![](../images/snake-and-ladder/1784892389968-696433244.png)

playTurn() reads and writes currentPlayerIndex and a player’s position together, if two turn requests are processed concurrently (a double-tap in a UI, or two client connections for the same session), the turn order or position updates can interleave incorrectly. **The entire playTurn() call must be synchronized** around a single lock, exactly as with the earlier problems in this series.

---

## 17. Extensibility Discussion

- Supporting two dice summed together requires only a new DiceStrategy implementation, zero changes to SnakeAndLadderGame.
- Supporting a "must roll exact number to win" house rule (rejecting an overshoot differently) would be a small, isolated change inside playTurn(), not a redesign.
- Adding a StatsTrackingListener that counts snake bites and ladder climbs per player is a pure GameListener implementation, no core changes needed.
- Future work: supporting a resumable, persisted game would add a serialization layer around SnakeAndLadderGame’s state, without changing the turn logic itself.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Board only resolves cells, BoardFactory only validates layouts, DiceStrategy only produces rolls, SnakeAndLadderGame only orchestrates turns.
- **Open/Closed:** new dice rules and listener types can be added without modifying SnakeAndLadderGame’s existing, already-correct logic.
- **Liskov Substitution:** any DiceStrategy or GameListener implementation can be substituted freely without SnakeAndLadderGame needing to know which one it has.
- **Interface Segregation:** DiceStrategy exposes exactly one method, GameListener exposes exactly the three events it genuinely needs to report.
- **Dependency Inversion:** SnakeAndLadderGame depends on the DiceStrategy and GameListener abstractions, never on a specific concrete implementation.

---

## 19. Edge Cases

- A roll that lands exactly on the final cell wins immediately, even if that same cell is also (incorrectly) configured as a snake or ladder start, board validation should already prevent this at setup time.
- A single-player game (no real opponent): the game still functions, currentPlayerIndex simply always resolves back to the same player.
- A snake or ladder chain (landing on one ladder’s top which is itself another snake’s head): this design resolves only ONE hop per turn, chaining is explicitly out of scope and worth calling out to an interviewer.
- A board with zero snakes and zero ladders: still a fully valid, playable game, BoardFactory has nothing to reject.

---

## 20. Complexity Analysis

- **DiceStrategy.roll():** O(1) for both the random and fixed-sequence implementations.
- **Board.getFinalPosition():** O(1), a direct hash map lookup.
- **SnakeAndLadderGame.playTurn():** O(k) where k is the number of registered listeners, dominated by event notification.
- **Space:** O(number of snakes and ladders) for the board’s lookup map, plus O(number of players) for game state.

---

## 21. Database Design

![](../images/snake-and-ladder/1784892399438-854947117.png)

Persisting a game in progress needs three things: GAME stores the overall session and board size, BOARD_CONFIG and SNAKE_OR_LADDER capture the exact layout being played on, and PLAYER_STATE tracks every player’s current position so a game can be reconstructed and resumed exactly as it was left.

---

## 22. Improvements & Follow-Up Questions

- How would you support snake/ladder chains, where landing on one leads immediately into another?
- How would you add a computer-controlled player that plays automatically without a human submitting turns?
- How would you extend this to support a shared, resumable multiplayer session across multiple devices?
- How would you test that a randomly generated board layout can never contain a contradictory snake/ladder configuration?

---

## Complete Code Implementation

**DiceStrategy, RandomDiceStrategy and FixedSequenceDiceStrategy:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        DiceStrategy dice = new FixedSequenceDiceStrategy(new int[]{3, 2, 2, 6});
        for (int i = 1; i <= 6; i++) {
            System.out.println("Roll " + i + ": " + dice.roll());
        }

        DiceStrategy randomDice = new RandomDiceStrategy();
        boolean allInRange = true;
        for (int i = 0; i < 100; i++) {
            int value = randomDice.roll();
            if (value < 1 || value > 6) {
                allInRange = false;
            }
        }
        System.out.println("100 random rolls all between 1 and 6: " + allInRange);
    }
}

// Strategy pattern: the game does not care HOW a dice value is produced,
// only that calling roll() returns a number the game can act on
interface DiceStrategy {
    int roll();
}

// Concrete strategy used for real gameplay: a genuinely random 1-6 result
class RandomDiceStrategy implements DiceStrategy {
    private java.util.Random random = new java.util.Random(); // Java's built-in RNG

    @Override
    public int roll() {
        return random.nextInt(6) + 1; // nextInt(6) gives 0-5, so add 1 to get 1-6
    }
}

// Concrete strategy used for deterministic testing and for this demo:
// replays a fixed list of rolls in order, then repeats from the start
class FixedSequenceDiceStrategy implements DiceStrategy {
    private int[] sequence; // the pre-determined rolls to play back
    private int index = 0;  // how many rolls have been produced so far

    FixedSequenceDiceStrategy(int[] sequence) {
        this.sequence = sequence; // store the sequence exactly as given
    }

    @Override
    public int roll() {
        int value = sequence[index % sequence.length]; // wrap around if we run out
        index++; // move to the next roll for next time
        return value; // hand back this roll's result
    }
}

```

**python**

```python
# Strategy pattern: the game does not care HOW a dice value is produced,
# only that calling roll() returns a number the game can act on
class DiceStrategy:
    def roll(self):
        raise NotImplementedError  # concrete strategies must override this


# Concrete strategy used for real gameplay: a genuinely random 1-6 result
class RandomDiceStrategy(DiceStrategy):
    def __init__(self):
        import random
        self._random = random  # keep a reference to the random module

    def roll(self):
        return self._random.randint(1, 6)  # randint is inclusive on both ends


# Concrete strategy used for deterministic testing and for this demo:
# replays a fixed list of rolls in order, then repeats from the start
class FixedSequenceDiceStrategy(DiceStrategy):
    def __init__(self, sequence):
        self.sequence = sequence  # the pre-determined rolls to play back
        self.index = 0            # how many rolls have been produced so far

    def roll(self):
        value = self.sequence[self.index % len(self.sequence)]  # wrap around if needed
        self.index += 1  # move to the next roll for next time
        return value      # hand back this roll's result


def main():
    dice = FixedSequenceDiceStrategy([3, 2, 2, 6])
    for i in range(1, 7):
        print(f"Roll {i}: {dice.roll()}")

    random_dice = RandomDiceStrategy()
    all_in_range = True
    for _ in range(100):
        value = random_dice.roll()
        if value < 1 or value > 6:
            all_in_range = False
    print(f"100 random rolls all between 1 and 6: {'true' if all_in_range else 'false'}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <random>
#include <vector>
using namespace std;

// Strategy pattern: the game does not care HOW a dice value is produced,
// only that calling roll() returns a number the game can act on
class DiceStrategy {
public:
    virtual int roll() = 0; // every concrete strategy must implement this
    virtual ~DiceStrategy() {}
};

class RandomDiceStrategy : public DiceStrategy {
private:
    mt19937 generator;
    uniform_int_distribution<int> distribution;

public:
    RandomDiceStrategy() : generator(random_device{}()), distribution(1, 6) {}

    int roll() override {
        return distribution(generator);
    }
};

// Concrete strategy used for deterministic testing and for this demo:
// replays a fixed list of rolls in order, then repeats from the start
class FixedSequenceDiceStrategy : public DiceStrategy {
private:
    vector<int> sequence; // the pre-determined rolls to play back
    int index;            // how many rolls have been produced so far

public:
    FixedSequenceDiceStrategy(vector<int> sequence) : sequence(sequence), index(0) {}

    int roll() override {
        int value = sequence[index % sequence.size()]; // wrap around if needed
        index++; // move to the next roll for next time
        return value; // hand back this roll's result
    }
};

int main() {
    FixedSequenceDiceStrategy fixedDice({3, 2, 2, 6});
    DiceStrategy* dice = &fixedDice;
    for (int i = 1; i <= 6; i++) {
        cout << "Roll " << i << ": " << dice->roll() << endl;
    }

    RandomDiceStrategy randomStrategy;
    DiceStrategy* randomDice = &randomStrategy;
    bool allInRange = true;
    for (int i = 0; i < 100; i++) {
        int value = randomDice->roll();
        if (value < 1 || value > 6) {
            allInRange = false;
        }
    }
    cout << "100 random rolls all between 1 and 6: " << (allInRange ? "true" : "false") << endl;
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
        DiceStrategy dice = new FixedSequenceDiceStrategy(new int[] { 3, 2, 2, 6 });
        for (int i = 1; i <= 6; i++)
        {
            Console.WriteLine("Roll " + i + ": " + dice.Roll());
        }

        DiceStrategy randomDice = new RandomDiceStrategy();
        bool allInRange = true;
        for (int i = 0; i < 100; i++)
        {
            int value = randomDice.Roll();
            if (value < 1 || value > 6)
            {
                allInRange = false;
            }
        }
        Console.WriteLine("100 random rolls all between 1 and 6: " + (allInRange ? "true" : "false"));
    }
}

interface DiceStrategy
{
    int Roll();
}

class RandomDiceStrategy : DiceStrategy
{
    private Random random = new Random();

    public int Roll()
    {
        return random.Next(6) + 1;
    }
}

class FixedSequenceDiceStrategy : DiceStrategy
{
    private int[] sequence;
    private int index = 0;

    public FixedSequenceDiceStrategy(int[] sequence)
    {
        this.sequence = sequence;
    }

    public int Roll()
    {
        int value = sequence[index % sequence.Length];
        index++;
        return value;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math/rand"
	"time"
)

type DiceStrategy interface {
	Roll() int
}

type RandomDiceStrategy struct {
	random *rand.Rand
}

func NewRandomDiceStrategy() *RandomDiceStrategy {
	return &RandomDiceStrategy{random: rand.New(rand.NewSource(time.Now().UnixNano()))}
}

func (r *RandomDiceStrategy) Roll() int {
	return r.random.Intn(6) + 1
}

type FixedSequenceDiceStrategy struct {
	sequence []int
	index    int
}

func NewFixedSequenceDiceStrategy(sequence []int) *FixedSequenceDiceStrategy {
	return &FixedSequenceDiceStrategy{sequence: sequence}
}

func (f *FixedSequenceDiceStrategy) Roll() int {
	value := f.sequence[f.index%len(f.sequence)]
	f.index++
	return value
}

func main() {
	var dice DiceStrategy = NewFixedSequenceDiceStrategy([]int{3, 2, 2, 6})
	for i := 1; i <= 6; i++ {
		fmt.Printf("Roll %d: %d\n", i, dice.Roll())
	}

	var randomDice DiceStrategy = NewRandomDiceStrategy()
	allInRange := true
	for i := 0; i < 100; i++ {
		value := randomDice.Roll()
		if value < 1 || value > 6 {
			allInRange = false
		}
	}
	fmt.Printf("100 random rolls all between 1 and 6: %t\n", allInRange)
}

```

**Board and BoardFactory:**

**java**

```java
import java.util.Map;
import java.util.HashMap;

public class Main {
    public static void main(String[] args) {
        Board board = BoardFactory.createBoard(30, Map.of(24, 5), Map.of(3, 22));
        System.out.println("Board size: " + board.getSize());
        System.out.println("Landing on 3 ends at " + board.getFinalPosition(3));
        System.out.println("Landing on 24 ends at " + board.getFinalPosition(24));
        System.out.println("Landing on 10 ends at " + board.getFinalPosition(10));

        tryCreate(Map.of(5, 20), Map.of());
        tryCreate(Map.of(), Map.of(15, 10));
        tryCreate(Map.of(10, 2), Map.of(10, 20));
    }

    static void tryCreate(Map<Integer, Integer> snakes, Map<Integer, Integer> ladders) {
        try {
            BoardFactory.createBoard(30, snakes, ladders);
            System.out.println("Created board");
        } catch (IllegalArgumentException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
    }
}

// Holds the board size and every snake/ladder mapping in one place
class Board {
    private int size;                                // total number of cells, e.g. 30
    private Map<Integer, Integer> snakesAndLadders;   // start cell -> destination cell

    Board(int size, Map<Integer, Integer> snakesAndLadders) {
        this.size = size;                             // remember the board's total length
        this.snakesAndLadders = snakesAndLadders;      // remember every snake and ladder
    }

    int getSize() {
        return size; // simple accessor, no computation needed
    }

    // Given a cell a player just landed on, returns where they ACTUALLY end up:
    // the same cell if nothing is there, or the snake/ladder destination if one is
    int getFinalPosition(int position) {
        return snakesAndLadders.getOrDefault(position, position);
        // getOrDefault returns the mapped value if position is a key,
        // otherwise it returns position itself unchanged
    }
}

// Factory pattern: validates a board's snakes and ladders BEFORE the board
// is ever created, so an invalid configuration can never exist at all
class BoardFactory {
    static Board createBoard(int size, Map<Integer, Integer> snakes, Map<Integer, Integer> ladders) {
        Map<Integer, Integer> combined = new HashMap<>(); // will hold both snakes and ladders together

        for (Map.Entry<Integer, Integer> entry : snakes.entrySet()) {
            // a snake must always move a player DOWN the board (start higher than end)
            if (entry.getKey() <= entry.getValue()) {
                throw new IllegalArgumentException("Snake must move a player DOWN the board");
            }
            combined.put(entry.getKey(), entry.getValue()); // record this snake
        }

        for (Map.Entry<Integer, Integer> entry : ladders.entrySet()) {
            // a ladder must always move a player UP the board (start lower than end)
            if (entry.getKey() >= entry.getValue()) {
                throw new IllegalArgumentException("Ladder must move a player UP the board");
            }
            // a single cell cannot be both a snake start AND a ladder start
            if (combined.containsKey(entry.getKey())) {
                throw new IllegalArgumentException("Cell " + entry.getKey() + " already has a snake or ladder");
            }
            combined.put(entry.getKey(), entry.getValue()); // record this ladder
        }

        return new Board(size, combined); // only reachable if every check above passed
    }
}

```

**python**

```python
# Holds the board size and every snake/ladder mapping in one place
class Board:
    def __init__(self, size, snakes_and_ladders):
        self.size = size                             # total number of cells, e.g. 30
        self.snakes_and_ladders = snakes_and_ladders  # start cell maps to destination cell

    def get_size(self):
        return self.size  # simple accessor, no computation needed

    def get_final_position(self, position):
        # .get(key, default) returns the mapped destination if position is a key,
        # otherwise it returns position itself, unchanged
        return self.snakes_and_ladders.get(position, position)


# Factory pattern: validates a board's snakes and ladders BEFORE the board
# is ever created, so an invalid configuration can never exist at all
class BoardFactory:
    @staticmethod
    def create_board(size, snakes, ladders):
        combined = {}  # will hold both snakes and ladders together

        for start, end in snakes.items():
            # a snake must always move a player DOWN the board (start higher than end)
            if start <= end:
                raise ValueError("Snake must move a player DOWN the board")
            combined[start] = end  # record this snake

        for start, end in ladders.items():
            # a ladder must always move a player UP the board (start lower than end)
            if start >= end:
                raise ValueError("Ladder must move a player UP the board")
            # a single cell cannot be both a snake start AND a ladder start
            if start in combined:
                raise ValueError(f"Cell {start} already has a snake or ladder")
            combined[start] = end  # record this ladder

        return Board(size, combined)  # only reachable if every check above passed


def try_create(snakes, ladders):
    try:
        BoardFactory.create_board(30, snakes, ladders)
        print("Created board")
    except ValueError as e:
        print(f"Rejected: {e}")


def main():
    board = BoardFactory.create_board(30, {24: 5}, {3: 22})
    print(f"Board size: {board.get_size()}")
    print(f"Landing on 3 ends at {board.get_final_position(3)}")
    print(f"Landing on 24 ends at {board.get_final_position(24)}")
    print(f"Landing on 10 ends at {board.get_final_position(10)}")

    try_create({5: 20}, {})
    try_create({}, {15: 10})
    try_create({10: 2}, {10: 20})


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <stdexcept>
using namespace std;

// Holds the board size and every snake/ladder mapping in one place
class Board {
private:
    int size;                                  // total number of cells, e.g. 30
    unordered_map<int, int> snakesAndLadders;   // start cell maps to destination cell

public:
    Board(int size, unordered_map<int, int> snakesAndLadders)
        : size(size), snakesAndLadders(snakesAndLadders) {}

    int getSize() {
        return size; // simple accessor, no computation needed
    }

    int getFinalPosition(int position) {
        auto it = snakesAndLadders.find(position); // look up this cell
        if (it != snakesAndLadders.end()) return it->second; // found: return the destination
        return position; // not found: the player just stays where they landed
    }
};

// Factory pattern: validates a board's snakes and ladders BEFORE the board
// is ever created, so an invalid configuration can never exist at all
class BoardFactory {
public:
    static Board createBoard(int size, unordered_map<int, int> snakes, unordered_map<int, int> ladders) {
        unordered_map<int, int> combined; // will hold both snakes and ladders together

        for (auto& entry : snakes) {
            // a snake must always move a player DOWN the board (start higher than end)
            if (entry.first <= entry.second) {
                throw invalid_argument("Snake must move a player DOWN the board");
            }
            combined[entry.first] = entry.second; // record this snake
        }

        for (auto& entry : ladders) {
            // a ladder must always move a player UP the board (start lower than end)
            if (entry.first >= entry.second) {
                throw invalid_argument("Ladder must move a player UP the board");
            }
            // a single cell cannot be both a snake start AND a ladder start
            if (combined.find(entry.first) != combined.end()) {
                throw invalid_argument("Cell " + to_string(entry.first) + " already has a snake or ladder");
            }
            combined[entry.first] = entry.second; // record this ladder
        }

        return Board(size, combined); // only reachable if every check above passed
    }
};

void tryCreate(unordered_map<int, int> snakes, unordered_map<int, int> ladders) {
    try {
        BoardFactory::createBoard(30, snakes, ladders);
        cout << "Created board" << endl;
    } catch (const invalid_argument& e) {
        cout << "Rejected: " << e.what() << endl;
    }
}

int main() {
    Board board = BoardFactory::createBoard(30, {{24, 5}}, {{3, 22}});
    cout << "Board size: " << board.getSize() << endl;
    cout << "Landing on 3 ends at " << board.getFinalPosition(3) << endl;
    cout << "Landing on 24 ends at " << board.getFinalPosition(24) << endl;
    cout << "Landing on 10 ends at " << board.getFinalPosition(10) << endl;

    tryCreate({{5, 20}}, {});
    tryCreate({}, {{15, 10}});
    tryCreate({{10, 2}}, {{10, 20}});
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
        Board board = BoardFactory.CreateBoard(30, new Dictionary<int, int> { { 24, 5 } }, new Dictionary<int, int> { { 3, 22 } });
        Console.WriteLine("Board size: " + board.GetSize());
        Console.WriteLine("Landing on 3 ends at " + board.GetFinalPosition(3));
        Console.WriteLine("Landing on 24 ends at " + board.GetFinalPosition(24));
        Console.WriteLine("Landing on 10 ends at " + board.GetFinalPosition(10));

        TryCreate(new Dictionary<int, int> { { 5, 20 } }, new Dictionary<int, int>());
        TryCreate(new Dictionary<int, int>(), new Dictionary<int, int> { { 15, 10 } });
        TryCreate(new Dictionary<int, int> { { 10, 2 } }, new Dictionary<int, int> { { 10, 20 } });
    }

    static void TryCreate(Dictionary<int, int> snakes, Dictionary<int, int> ladders)
    {
        try
        {
            BoardFactory.CreateBoard(30, snakes, ladders);
            Console.WriteLine("Created board");
        }
        catch (ArgumentException e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
    }
}

class Board
{
    private int size;
    private Dictionary<int, int> snakesAndLadders;

    public Board(int size, Dictionary<int, int> snakesAndLadders)
    {
        this.size = size;
        this.snakesAndLadders = snakesAndLadders;
    }

    public int GetSize()
    {
        return size;
    }

    public int GetFinalPosition(int position)
    {
        int destination;
        if (snakesAndLadders.TryGetValue(position, out destination))
        {
            return destination;
        }
        return position;
    }
}

static class BoardFactory
{
    public static Board CreateBoard(int size, Dictionary<int, int> snakes, Dictionary<int, int> ladders)
    {
        Dictionary<int, int> combined = new Dictionary<int, int>();

        foreach (KeyValuePair<int, int> entry in snakes)
        {
            if (entry.Key <= entry.Value)
            {
                throw new ArgumentException("Snake must move a player DOWN the board");
            }
            combined[entry.Key] = entry.Value;
        }

        foreach (KeyValuePair<int, int> entry in ladders)
        {
            if (entry.Key >= entry.Value)
            {
                throw new ArgumentException("Ladder must move a player UP the board");
            }
            if (combined.ContainsKey(entry.Key))
            {
                throw new ArgumentException("Cell " + entry.Key + " already has a snake or ladder");
            }
            combined[entry.Key] = entry.Value;
        }

        return new Board(size, combined);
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

type Board struct {
	size             int
	snakesAndLadders map[int]int
}

func NewBoard(size int, snakesAndLadders map[int]int) *Board {
	return &Board{size: size, snakesAndLadders: snakesAndLadders}
}

func (b *Board) GetSize() int {
	return b.size
}

func (b *Board) GetFinalPosition(position int) int {
	if destination, ok := b.snakesAndLadders[position]; ok {
		return destination
	}
	return position
}

type BoardFactory struct{}

func (BoardFactory) CreateBoard(size int, snakes map[int]int, ladders map[int]int) (*Board, error) {
	combined := map[int]int{}

	for start, end := range snakes {
		if start <= end {
			return nil, errors.New("Snake must move a player DOWN the board")
		}
		combined[start] = end
	}

	for start, end := range ladders {
		if start >= end {
			return nil, errors.New("Ladder must move a player UP the board")
		}
		if _, exists := combined[start]; exists {
			return nil, fmt.Errorf("Cell %d already has a snake or ladder", start)
		}
		combined[start] = end
	}

	return NewBoard(size, combined), nil
}

func tryCreate(snakes map[int]int, ladders map[int]int) {
	if _, err := (BoardFactory{}).CreateBoard(30, snakes, ladders); err != nil {
		fmt.Println("Rejected: " + err.Error())
		return
	}
	fmt.Println("Created board")
}

func main() {
	board, err := BoardFactory{}.CreateBoard(30, map[int]int{24: 5}, map[int]int{3: 22})
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("Board size: %d\n", board.GetSize())
	fmt.Printf("Landing on 3 ends at %d\n", board.GetFinalPosition(3))
	fmt.Printf("Landing on 24 ends at %d\n", board.GetFinalPosition(24))
	fmt.Printf("Landing on 10 ends at %d\n", board.GetFinalPosition(10))

	tryCreate(map[int]int{5: 20}, map[int]int{})
	tryCreate(map[int]int{}, map[int]int{15: 10})
	tryCreate(map[int]int{10: 2}, map[int]int{10: 20})
}

```

**Player, GameListener and ConsoleGameListener:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Player alice = new Player("Alice");
        System.out.println(alice.getName() + " starts at " + alice.getPosition());

        GameListener listener = new ConsoleGameListener();
        alice.setPosition(22);
        listener.onLadderClimb(alice, 3, 22);
        alice.setPosition(5);
        listener.onSnakeBite(alice, 24, 5);
        alice.setPosition(30);
        listener.onPlayerWon(alice);

        System.out.println(alice.getName() + " ends at " + alice.getPosition());
    }
}

// Plain data holder: a player's name never changes, position does
class Player {
    private String name; // this player's display name
    private int position; // current cell, 0 means not yet on the board

    Player(String name) {
        this.name = name; // store the given name
        this.position = 0; // every player starts off the board, at cell 0
    }

    String getName() {
        return name; // simple accessor
    }

    int getPosition() {
        return position; // simple accessor
    }

    void setPosition(int position) {
        this.position = position; // update this player's current cell
    }
}

// Observer pattern: anything that wants to react to game events implements this,
// without SnakeAndLadderGame needing to know who is listening or how many
interface GameListener {
    void onSnakeBite(Player player, int from, int to);
    void onLadderClimb(Player player, int from, int to);
    void onPlayerWon(Player player);
}

// One concrete listener: simply prints every event to the console
class ConsoleGameListener implements GameListener {
    @Override
    public void onSnakeBite(Player player, int from, int to) {
        // report exactly which player got bitten, and the before/after cell
        System.out.println(player.getName() + " bitten by a snake: " + from + " -> " + to);
    }

    @Override
    public void onLadderClimb(Player player, int from, int to) {
        // report exactly which player climbed, and the before/after cell
        System.out.println(player.getName() + " climbed a ladder: " + from + " -> " + to);
    }

    @Override
    public void onPlayerWon(Player player) {
        // announce the winner once someone reaches the final cell exactly
        System.out.println(player.getName() + " wins the game!");
    }
}

```

**python**

```python
# Plain data holder: a player's name never changes, position does
class Player:
    def __init__(self, name):
        self.name = name       # this player's display name
        self.position = 0      # every player starts off the board, at cell 0


# Observer pattern: anything that wants to react to game events implements this,
# without SnakeAndLadderGame needing to know who is listening or how many
class GameListener:
    def on_snake_bite(self, player, from_pos, to_pos):
        raise NotImplementedError

    def on_ladder_climb(self, player, from_pos, to_pos):
        raise NotImplementedError

    def on_player_won(self, player):
        raise NotImplementedError


# One concrete listener: simply prints every event to the console
class ConsoleGameListener(GameListener):
    def on_snake_bite(self, player, from_pos, to_pos):
        # report exactly which player got bitten, and the before/after cell
        print(f"{player.name} bitten by a snake: {from_pos} -> {to_pos}")

    def on_ladder_climb(self, player, from_pos, to_pos):
        # report exactly which player climbed, and the before/after cell
        print(f"{player.name} climbed a ladder: {from_pos} -> {to_pos}")

    def on_player_won(self, player):
        # announce the winner once someone reaches the final cell exactly
        print(f"{player.name} wins the game!")


def main():
    alice = Player("Alice")
    print(f"{alice.name} starts at {alice.position}")

    listener = ConsoleGameListener()
    alice.position = 22
    listener.on_ladder_climb(alice, 3, 22)
    alice.position = 5
    listener.on_snake_bite(alice, 24, 5)
    alice.position = 30
    listener.on_player_won(alice)

    print(f"{alice.name} ends at {alice.position}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <iostream>
using namespace std;

// Plain data holder: a player's name never changes, position does
class Player {
public:
    string name; // this player's display name
    int position; // current cell, 0 means not yet on the board

    Player(string name) : name(name), position(0) {}
    // position(0): every player starts off the board, at cell 0
};

// Observer pattern: anything that wants to react to game events implements this,
// without SnakeAndLadderGame needing to know who is listening or how many
class GameListener {
public:
    virtual void onSnakeBite(Player& player, int from, int to) = 0;
    virtual void onLadderClimb(Player& player, int from, int to) = 0;
    virtual void onPlayerWon(Player& player) = 0;
    virtual ~GameListener() {}
};

// One concrete listener: simply prints every event to the console
class ConsoleGameListener : public GameListener {
public:
    void onSnakeBite(Player& player, int from, int to) override {
        // report exactly which player got bitten, and the before/after cell
        cout << player.name << " bitten by a snake: " << from << " -> " << to << endl;
    }

    void onLadderClimb(Player& player, int from, int to) override {
        // report exactly which player climbed, and the before/after cell
        cout << player.name << " climbed a ladder: " << from << " -> " << to << endl;
    }

    void onPlayerWon(Player& player) override {
        // announce the winner once someone reaches the final cell exactly
        cout << player.name << " wins the game!" << endl;
    }
};

int main() {
    Player alice("Alice");
    cout << alice.name << " starts at " << alice.position << endl;

    ConsoleGameListener consoleListener;
    GameListener& listener = consoleListener;
    alice.position = 22;
    listener.onLadderClimb(alice, 3, 22);
    alice.position = 5;
    listener.onSnakeBite(alice, 24, 5);
    alice.position = 30;
    listener.onPlayerWon(alice);

    cout << alice.name << " ends at " << alice.position << endl;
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
        Player alice = new Player("Alice");
        Console.WriteLine(alice.GetName() + " starts at " + alice.GetPosition());

        GameListener listener = new ConsoleGameListener();
        alice.SetPosition(22);
        listener.OnLadderClimb(alice, 3, 22);
        alice.SetPosition(5);
        listener.OnSnakeBite(alice, 24, 5);
        alice.SetPosition(30);
        listener.OnPlayerWon(alice);

        Console.WriteLine(alice.GetName() + " ends at " + alice.GetPosition());
    }
}

class Player
{
    private string name;
    private int position;

    public Player(string name)
    {
        this.name = name;
        this.position = 0;
    }

    public string GetName()
    {
        return name;
    }

    public int GetPosition()
    {
        return position;
    }

    public void SetPosition(int position)
    {
        this.position = position;
    }
}

interface GameListener
{
    void OnSnakeBite(Player player, int from, int to);
    void OnLadderClimb(Player player, int from, int to);
    void OnPlayerWon(Player player);
}

class ConsoleGameListener : GameListener
{
    public void OnSnakeBite(Player player, int from, int to)
    {
        Console.WriteLine(player.GetName() + " bitten by a snake: " + from + " -> " + to);
    }

    public void OnLadderClimb(Player player, int from, int to)
    {
        Console.WriteLine(player.GetName() + " climbed a ladder: " + from + " -> " + to);
    }

    public void OnPlayerWon(Player player)
    {
        Console.WriteLine(player.GetName() + " wins the game!");
    }
}

```

**go**

```go
package main

import "fmt"

type Player struct {
	name     string
	position int
}

func NewPlayer(name string) *Player {
	return &Player{name: name, position: 0}
}

func (p *Player) GetName() string {
	return p.name
}

func (p *Player) GetPosition() int {
	return p.position
}

func (p *Player) SetPosition(position int) {
	p.position = position
}

type GameListener interface {
	OnSnakeBite(player *Player, from int, to int)
	OnLadderClimb(player *Player, from int, to int)
	OnPlayerWon(player *Player)
}

type ConsoleGameListener struct{}

func (ConsoleGameListener) OnSnakeBite(player *Player, from int, to int) {
	fmt.Printf("%s bitten by a snake: %d -> %d\n", player.GetName(), from, to)
}

func (ConsoleGameListener) OnLadderClimb(player *Player, from int, to int) {
	fmt.Printf("%s climbed a ladder: %d -> %d\n", player.GetName(), from, to)
}

func (ConsoleGameListener) OnPlayerWon(player *Player) {
	fmt.Printf("%s wins the game!\n", player.GetName())
}

func main() {
	alice := NewPlayer("Alice")
	fmt.Printf("%s starts at %d\n", alice.GetName(), alice.GetPosition())

	var listener GameListener = ConsoleGameListener{}
	alice.SetPosition(22)
	listener.OnLadderClimb(alice, 3, 22)
	alice.SetPosition(5)
	listener.OnSnakeBite(alice, 24, 5)
	alice.SetPosition(30)
	listener.OnPlayerWon(alice)

	fmt.Printf("%s ends at %d\n", alice.GetName(), alice.GetPosition())
}

```

**SnakeAndLadderGame:**

**java**

```java
import java.util.List;
import java.util.ArrayList;
import java.util.Map;
import java.util.HashMap;

public class Main {
    public static void main(String[] args) {
        Map<Integer, Integer> snakesAndLadders = new HashMap<>();
        snakesAndLadders.put(2, 7);
        snakesAndLadders.put(9, 4);
        Board board = new Board(10, snakesAndLadders);
        DiceStrategy dice = new FixedSequenceDiceStrategy(new int[]{2, 5, 6, 4, 3});

        Player alice = new Player("Alice");
        Player bob = new Player("Bob");
        List<Player> players = new ArrayList<>();
        players.add(alice);
        players.add(bob);

        SnakeAndLadderGame game = new SnakeAndLadderGame(board, dice, players);
        game.addListener(new ConsoleGameListener());

        int turns = 0;
        boolean won = false;
        while (!won) {
            won = game.playTurn();
            turns++;
        }

        System.out.println("Game over after " + turns + " turns");
        System.out.println("Alice final position: " + alice.getPosition());
        System.out.println("Bob final position: " + bob.getPosition());
    }
}

interface DiceStrategy {
    int roll();
}

class FixedSequenceDiceStrategy implements DiceStrategy {
    private int[] sequence;
    private int index = 0;

    FixedSequenceDiceStrategy(int[] sequence) {
        this.sequence = sequence;
    }

    @Override
    public int roll() {
        int value = sequence[index % sequence.length];
        index++;
        return value;
    }
}

class Board {
    private int size;
    private Map<Integer, Integer> snakesAndLadders;

    Board(int size, Map<Integer, Integer> snakesAndLadders) {
        this.size = size;
        this.snakesAndLadders = snakesAndLadders;
    }

    int getSize() {
        return size;
    }

    int getFinalPosition(int position) {
        return snakesAndLadders.getOrDefault(position, position);
    }
}

class Player {
    private String name;
    private int position;

    Player(String name) {
        this.name = name;
        this.position = 0;
    }

    String getName() {
        return name;
    }

    int getPosition() {
        return position;
    }

    void setPosition(int position) {
        this.position = position;
    }
}

interface GameListener {
    void onSnakeBite(Player player, int from, int to);
    void onLadderClimb(Player player, int from, int to);
    void onPlayerWon(Player player);
}

class ConsoleGameListener implements GameListener {
    @Override
    public void onSnakeBite(Player player, int from, int to) {
        System.out.println(player.getName() + " bitten by a snake: " + from + " -> " + to);
    }

    @Override
    public void onLadderClimb(Player player, int from, int to) {
        System.out.println(player.getName() + " climbed a ladder: " + from + " -> " + to);
    }

    @Override
    public void onPlayerWon(Player player) {
        System.out.println(player.getName() + " wins the game!");
    }
}

// Orchestrates the whole game: whose turn it is, rolling, moving,
// checking for snakes/ladders, and notifying listeners of every event
class SnakeAndLadderGame {
    private Board board;                          // the fixed board layout
    private DiceStrategy dice;                     // however dice rolls are produced
    private List<Player> players;                  // every player in turn order
    private int currentPlayerIndex;                // whose turn it is right now
    private List<GameListener> listeners = new ArrayList<>(); // everyone watching for events

    public SnakeAndLadderGame(Board board, DiceStrategy dice, List<Player> players) {
        this.board = board;                        // store the board
        this.dice = dice;                           // store the dice strategy
        this.players = players;                     // store the player list
        this.currentPlayerIndex = 0;                // the first player in the list goes first
    }

    public void addListener(GameListener listener) {
        listeners.add(listener); // register a new observer, does not replace existing ones
    }

    // Plays exactly one turn for whichever player is currently up.
    // Returns true only if that turn caused someone to win.
    public boolean playTurn() {
        Player player = players.get(currentPlayerIndex); // whose turn is it
        int roll = dice.roll();                          // ask the dice strategy for a value
        int newPosition = player.getPosition() + roll;    // where would this roll take them

        if (newPosition > board.getSize()) {
            // overshooting the final cell is not allowed, this turn is simply wasted
            currentPlayerIndex = (currentPlayerIndex + 1) % players.size(); // move to next player
            return false; // nobody won on a wasted turn
        }

        // ask the board whether this landing cell has a snake or ladder on it
        int finalPosition = board.getFinalPosition(newPosition);

        if (finalPosition < newPosition) {
            // landed lower than where the dice roll put them: a snake bit them
            for (GameListener listener : listeners) {
                listener.onSnakeBite(player, newPosition, finalPosition);
            }
        } else if (finalPosition > newPosition) {
            // landed higher than where the dice roll put them: a ladder was climbed
            for (GameListener listener : listeners) {
                listener.onLadderClimb(player, newPosition, finalPosition);
            }
        }
        // if finalPosition equals newPosition, nothing special happened, no event fires

        player.setPosition(finalPosition); // actually update the player's position now

        if (finalPosition == board.getSize()) {
            // reaching the exact final cell means this player has won
            for (GameListener listener : listeners) {
                listener.onPlayerWon(player);
            }
            return true; // signal to the caller that the game is over
        }

        currentPlayerIndex = (currentPlayerIndex + 1) % players.size(); // pass the turn along
        return false; // game continues
    }
}

```

**python**

```python
class DiceStrategy:
    def roll(self):
        raise NotImplementedError


class FixedSequenceDiceStrategy(DiceStrategy):
    def __init__(self, sequence):
        self.sequence = sequence
        self.index = 0

    def roll(self):
        value = self.sequence[self.index % len(self.sequence)]
        self.index += 1
        return value


class Board:
    def __init__(self, size, snakes_and_ladders):
        self.size = size
        self.snakes_and_ladders = snakes_and_ladders

    def get_size(self):
        return self.size

    def get_final_position(self, position):
        return self.snakes_and_ladders.get(position, position)


class Player:
    def __init__(self, name):
        self.name = name
        self.position = 0


class GameListener:
    def on_snake_bite(self, player, from_pos, to_pos):
        raise NotImplementedError

    def on_ladder_climb(self, player, from_pos, to_pos):
        raise NotImplementedError

    def on_player_won(self, player):
        raise NotImplementedError


class ConsoleGameListener(GameListener):
    def on_snake_bite(self, player, from_pos, to_pos):
        print(f"{player.name} bitten by a snake: {from_pos} -> {to_pos}")

    def on_ladder_climb(self, player, from_pos, to_pos):
        print(f"{player.name} climbed a ladder: {from_pos} -> {to_pos}")

    def on_player_won(self, player):
        print(f"{player.name} wins the game!")


# Orchestrates the whole game: whose turn it is, rolling, moving,
# checking for snakes/ladders, and notifying listeners of every event
class SnakeAndLadderGame:
    def __init__(self, board, dice, players):
        self.board = board                    # the fixed board layout
        self.dice = dice                       # however dice rolls are produced
        self.players = players                 # every player in turn order
        self.current_player_index = 0          # the first player in the list goes first
        self.listeners = []                    # everyone watching for events

    def add_listener(self, listener):
        self.listeners.append(listener)  # register a new observer, does not replace existing ones

    def play_turn(self):
        # Plays exactly one turn for whichever player is currently up.
        # Returns True only if that turn caused someone to win.
        player = self.players[self.current_player_index]  # whose turn is it
        roll = self.dice.roll()                            # ask the dice strategy for a value
        new_position = player.position + roll              # where would this roll take them

        if new_position > self.board.get_size():
            # overshooting the final cell is not allowed, this turn is simply wasted
            self.current_player_index = (self.current_player_index + 1) % len(self.players)
            return False  # nobody won on a wasted turn

        # ask the board whether this landing cell has a snake or ladder on it
        final_position = self.board.get_final_position(new_position)

        if final_position < new_position:
            # landed lower than where the dice roll put them: a snake bit them
            for listener in self.listeners:
                listener.on_snake_bite(player, new_position, final_position)
        elif final_position > new_position:
            # landed higher than where the dice roll put them: a ladder was climbed
            for listener in self.listeners:
                listener.on_ladder_climb(player, new_position, final_position)
        # if final_position equals new_position, nothing special happened, no event fires

        player.position = final_position  # actually update the player's position now

        if final_position == self.board.get_size():
            # reaching the exact final cell means this player has won
            for listener in self.listeners:
                listener.on_player_won(player)
            return True  # signal to the caller that the game is over

        self.current_player_index = (self.current_player_index + 1) % len(self.players)  # pass the turn along
        return False  # game continues


def main():
    board = Board(10, {2: 7, 9: 4})
    dice = FixedSequenceDiceStrategy([2, 5, 6, 4, 3])

    alice = Player("Alice")
    bob = Player("Bob")
    players = [alice, bob]

    game = SnakeAndLadderGame(board, dice, players)
    game.add_listener(ConsoleGameListener())

    turns = 0
    won = False
    while not won:
        won = game.play_turn()
        turns += 1

    print(f"Game over after {turns} turns")
    print(f"Alice final position: {alice.position}")
    print(f"Bob final position: {bob.position}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <vector>
using namespace std;

class DiceStrategy {
public:
    virtual int roll() = 0;
    virtual ~DiceStrategy() {}
};

class FixedSequenceDiceStrategy : public DiceStrategy {
private:
    vector<int> sequence;
    int index;

public:
    FixedSequenceDiceStrategy(vector<int> sequence) : sequence(sequence), index(0) {}

    int roll() override {
        int value = sequence[index % sequence.size()];
        index++;
        return value;
    }
};

class Board {
private:
    int size;
    unordered_map<int, int> snakesAndLadders;

public:
    Board(int size, unordered_map<int, int> snakesAndLadders)
        : size(size), snakesAndLadders(snakesAndLadders) {}

    int getSize() {
        return size;
    }

    int getFinalPosition(int position) {
        auto it = snakesAndLadders.find(position);
        if (it != snakesAndLadders.end()) return it->second;
        return position;
    }
};

class Player {
public:
    string name;
    int position;

    Player(string name) : name(name), position(0) {}
};

class GameListener {
public:
    virtual void onSnakeBite(Player& player, int from, int to) = 0;
    virtual void onLadderClimb(Player& player, int from, int to) = 0;
    virtual void onPlayerWon(Player& player) = 0;
    virtual ~GameListener() {}
};

class ConsoleGameListener : public GameListener {
public:
    void onSnakeBite(Player& player, int from, int to) override {
        cout << player.name << " bitten by a snake: " << from << " -> " << to << endl;
    }

    void onLadderClimb(Player& player, int from, int to) override {
        cout << player.name << " climbed a ladder: " << from << " -> " << to << endl;
    }

    void onPlayerWon(Player& player) override {
        cout << player.name << " wins the game!" << endl;
    }
};

// Orchestrates the whole game: whose turn it is, rolling, moving,
// checking for snakes/ladders, and notifying listeners of every event
class SnakeAndLadderGame {
private:
    Board board;                          // the fixed board layout
    DiceStrategy* dice;                    // however dice rolls are produced
    vector<Player*> players;               // every player in turn order
    int currentPlayerIndex;                // whose turn it is right now
    vector<GameListener*> listeners;       // everyone watching for events

public:
    SnakeAndLadderGame(Board board, DiceStrategy* dice, vector<Player*> players)
        : board(board), dice(dice), players(players), currentPlayerIndex(0) {}

    void addListener(GameListener* listener) {
        listeners.push_back(listener); // register a new observer, does not replace existing ones
    }

    // Plays exactly one turn for whichever player is currently up.
    // Returns true only if that turn caused someone to win.
    bool playTurn() {
        Player* player = players[currentPlayerIndex]; // whose turn is it
        int roll = dice->roll();                       // ask the dice strategy for a value
        int newPosition = player->position + roll;     // where would this roll take them

        if (newPosition > board.getSize()) {
            // overshooting the final cell is not allowed, this turn is simply wasted
            currentPlayerIndex = (currentPlayerIndex + 1) % players.size(); // move to next player
            return false; // nobody won on a wasted turn
        }

        // ask the board whether this landing cell has a snake or ladder on it
        int finalPosition = board.getFinalPosition(newPosition);

        if (finalPosition < newPosition) {
            // landed lower than where the dice roll put them: a snake bit them
            for (auto listener : listeners) {
                listener->onSnakeBite(*player, newPosition, finalPosition);
            }
        } else if (finalPosition > newPosition) {
            // landed higher than where the dice roll put them: a ladder was climbed
            for (auto listener : listeners) {
                listener->onLadderClimb(*player, newPosition, finalPosition);
            }
        }
        // if finalPosition equals newPosition, nothing special happened, no event fires

        player->position = finalPosition; // actually update the player's position now

        if (finalPosition == board.getSize()) {
            // reaching the exact final cell means this player has won
            for (auto listener : listeners) {
                listener->onPlayerWon(*player);
            }
            return true; // signal to the caller that the game is over
        }

        currentPlayerIndex = (currentPlayerIndex + 1) % players.size(); // pass the turn along
        return false; // game continues
    }
};

int main() {
    Board board(10, {{2, 7}, {9, 4}});
    FixedSequenceDiceStrategy dice({2, 5, 6, 4, 3});

    Player alice("Alice");
    Player bob("Bob");
    vector<Player*> players = {&alice, &bob};

    SnakeAndLadderGame game(board, &dice, players);
    ConsoleGameListener listener;
    game.addListener(&listener);

    int turns = 0;
    bool won = false;
    while (!won) {
        won = game.playTurn();
        turns++;
    }

    cout << "Game over after " << turns << " turns" << endl;
    cout << "Alice final position: " << alice.position << endl;
    cout << "Bob final position: " << bob.position << endl;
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
        Dictionary<int, int> snakesAndLadders = new Dictionary<int, int>();
        snakesAndLadders[2] = 7;
        snakesAndLadders[9] = 4;
        Board board = new Board(10, snakesAndLadders);
        DiceStrategy dice = new FixedSequenceDiceStrategy(new int[] { 2, 5, 6, 4, 3 });

        Player alice = new Player("Alice");
        Player bob = new Player("Bob");
        List<Player> players = new List<Player>();
        players.Add(alice);
        players.Add(bob);

        SnakeAndLadderGame game = new SnakeAndLadderGame(board, dice, players);
        game.AddListener(new ConsoleGameListener());

        int turns = 0;
        bool won = false;
        while (!won)
        {
            won = game.PlayTurn();
            turns++;
        }

        Console.WriteLine("Game over after " + turns + " turns");
        Console.WriteLine("Alice final position: " + alice.GetPosition());
        Console.WriteLine("Bob final position: " + bob.GetPosition());
    }
}

interface DiceStrategy
{
    int Roll();
}

class FixedSequenceDiceStrategy : DiceStrategy
{
    private int[] sequence;
    private int index = 0;

    public FixedSequenceDiceStrategy(int[] sequence)
    {
        this.sequence = sequence;
    }

    public int Roll()
    {
        int value = sequence[index % sequence.Length];
        index++;
        return value;
    }
}

class Board
{
    private int size;
    private Dictionary<int, int> snakesAndLadders;

    public Board(int size, Dictionary<int, int> snakesAndLadders)
    {
        this.size = size;
        this.snakesAndLadders = snakesAndLadders;
    }

    public int GetSize()
    {
        return size;
    }

    public int GetFinalPosition(int position)
    {
        int destination;
        if (snakesAndLadders.TryGetValue(position, out destination))
        {
            return destination;
        }
        return position;
    }
}

class Player
{
    private string name;
    private int position;

    public Player(string name)
    {
        this.name = name;
        this.position = 0;
    }

    public string GetName()
    {
        return name;
    }

    public int GetPosition()
    {
        return position;
    }

    public void SetPosition(int position)
    {
        this.position = position;
    }
}

interface GameListener
{
    void OnSnakeBite(Player player, int from, int to);
    void OnLadderClimb(Player player, int from, int to);
    void OnPlayerWon(Player player);
}

class ConsoleGameListener : GameListener
{
    public void OnSnakeBite(Player player, int from, int to)
    {
        Console.WriteLine(player.GetName() + " bitten by a snake: " + from + " -> " + to);
    }

    public void OnLadderClimb(Player player, int from, int to)
    {
        Console.WriteLine(player.GetName() + " climbed a ladder: " + from + " -> " + to);
    }

    public void OnPlayerWon(Player player)
    {
        Console.WriteLine(player.GetName() + " wins the game!");
    }
}

class SnakeAndLadderGame
{
    private Board board;
    private DiceStrategy dice;
    private List<Player> players;
    private int currentPlayerIndex;
    private List<GameListener> listeners = new List<GameListener>();

    public SnakeAndLadderGame(Board board, DiceStrategy dice, List<Player> players)
    {
        this.board = board;
        this.dice = dice;
        this.players = players;
        this.currentPlayerIndex = 0;
    }

    public void AddListener(GameListener listener)
    {
        listeners.Add(listener);
    }

    public bool PlayTurn()
    {
        Player player = players[currentPlayerIndex];
        int roll = dice.Roll();
        int newPosition = player.GetPosition() + roll;

        if (newPosition > board.GetSize())
        {
            currentPlayerIndex = (currentPlayerIndex + 1) % players.Count;
            return false;
        }

        int finalPosition = board.GetFinalPosition(newPosition);

        if (finalPosition < newPosition)
        {
            foreach (GameListener listener in listeners)
            {
                listener.OnSnakeBite(player, newPosition, finalPosition);
            }
        }
        else if (finalPosition > newPosition)
        {
            foreach (GameListener listener in listeners)
            {
                listener.OnLadderClimb(player, newPosition, finalPosition);
            }
        }

        player.SetPosition(finalPosition);

        if (finalPosition == board.GetSize())
        {
            foreach (GameListener listener in listeners)
            {
                listener.OnPlayerWon(player);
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

import "fmt"

type DiceStrategy interface {
	Roll() int
}

type FixedSequenceDiceStrategy struct {
	sequence []int
	index    int
}

func NewFixedSequenceDiceStrategy(sequence []int) *FixedSequenceDiceStrategy {
	return &FixedSequenceDiceStrategy{sequence: sequence}
}

func (f *FixedSequenceDiceStrategy) Roll() int {
	value := f.sequence[f.index%len(f.sequence)]
	f.index++
	return value
}

type Board struct {
	size             int
	snakesAndLadders map[int]int
}

func NewBoard(size int, snakesAndLadders map[int]int) *Board {
	return &Board{size: size, snakesAndLadders: snakesAndLadders}
}

func (b *Board) GetSize() int {
	return b.size
}

func (b *Board) GetFinalPosition(position int) int {
	if destination, ok := b.snakesAndLadders[position]; ok {
		return destination
	}
	return position
}

type Player struct {
	name     string
	position int
}

func NewPlayer(name string) *Player {
	return &Player{name: name, position: 0}
}

func (p *Player) GetName() string {
	return p.name
}

func (p *Player) GetPosition() int {
	return p.position
}

func (p *Player) SetPosition(position int) {
	p.position = position
}

type GameListener interface {
	OnSnakeBite(player *Player, from int, to int)
	OnLadderClimb(player *Player, from int, to int)
	OnPlayerWon(player *Player)
}

type ConsoleGameListener struct{}

func (ConsoleGameListener) OnSnakeBite(player *Player, from int, to int) {
	fmt.Printf("%s bitten by a snake: %d -> %d\n", player.GetName(), from, to)
}

func (ConsoleGameListener) OnLadderClimb(player *Player, from int, to int) {
	fmt.Printf("%s climbed a ladder: %d -> %d\n", player.GetName(), from, to)
}

func (ConsoleGameListener) OnPlayerWon(player *Player) {
	fmt.Printf("%s wins the game!\n", player.GetName())
}

type SnakeAndLadderGame struct {
	board              *Board
	dice               DiceStrategy
	players            []*Player
	currentPlayerIndex int
	listeners          []GameListener
}

func NewSnakeAndLadderGame(board *Board, dice DiceStrategy, players []*Player) *SnakeAndLadderGame {
	return &SnakeAndLadderGame{board: board, dice: dice, players: players, currentPlayerIndex: 0}
}

func (g *SnakeAndLadderGame) AddListener(listener GameListener) {
	g.listeners = append(g.listeners, listener)
}

func (g *SnakeAndLadderGame) PlayTurn() bool {
	player := g.players[g.currentPlayerIndex]
	roll := g.dice.Roll()
	newPosition := player.GetPosition() + roll

	if newPosition > g.board.GetSize() {
		g.currentPlayerIndex = (g.currentPlayerIndex + 1) % len(g.players)
		return false
	}

	finalPosition := g.board.GetFinalPosition(newPosition)

	if finalPosition < newPosition {
		for _, listener := range g.listeners {
			listener.OnSnakeBite(player, newPosition, finalPosition)
		}
	} else if finalPosition > newPosition {
		for _, listener := range g.listeners {
			listener.OnLadderClimb(player, newPosition, finalPosition)
		}
	}

	player.SetPosition(finalPosition)

	if finalPosition == g.board.GetSize() {
		for _, listener := range g.listeners {
			listener.OnPlayerWon(player)
		}
		return true
	}

	g.currentPlayerIndex = (g.currentPlayerIndex + 1) % len(g.players)
	return false
}

func main() {
	board := NewBoard(10, map[int]int{2: 7, 9: 4})
	dice := NewFixedSequenceDiceStrategy([]int{2, 5, 6, 4, 3})

	alice := NewPlayer("Alice")
	bob := NewPlayer("Bob")
	players := []*Player{alice, bob}

	game := NewSnakeAndLadderGame(board, dice, players)
	game.AddListener(ConsoleGameListener{})

	turns := 0
	won := false
	for !won {
		won = game.PlayTurn()
		turns++
	}

	fmt.Printf("Game over after %d turns\n", turns)
	fmt.Printf("Alice final position: %d\n", alice.GetPosition())
	fmt.Printf("Bob final position: %d\n", bob.GetPosition())
}

```

**Complete, self-contained, directly runnable file** (every class above combined into one file per language, with a deterministic dice sequence so the output is fully reproducible, exactly as you would actually copy, compile and run it):

**java**

```java
import java.util.Map;
import java.util.HashMap;
import java.util.List;
import java.util.ArrayList;

public class Main {
    public static void main(String[] args) {
        // Configure exactly one ladder and one snake on a 30-cell board
        Map<Integer, Integer> snakes = new HashMap<>();
        snakes.put(24, 5); // landing on 24 sends you down to 5
        Map<Integer, Integer> ladders = new HashMap<>();
        ladders.put(3, 22); // landing on 3 sends you up to 22

        // BoardFactory validates the layout before the board is ever created
        Board board = BoardFactory.createBoard(30, snakes, ladders);

        // A deterministic dice sequence makes this demo’s output fully reproducible
        DiceStrategy dice = new FixedSequenceDiceStrategy(new int[]{3, 2, 2, 6});

        Player alice = new Player("Alice");
        Player bob = new Player("Bob");
        List<Player> players = new ArrayList<>();
        players.add(alice); // Alice goes first
        players.add(bob);   // Bob goes second

        SnakeAndLadderGame game = new SnakeAndLadderGame(board, dice, players);
        game.addListener(new ConsoleGameListener()); // print every event as it happens

        // Play exactly 4 turns: Alice, Bob, Alice, Bob
        for (int i = 0; i < 4; i++) {
            game.playTurn();
        }

        // Show where each player ended up after those 4 turns
        System.out.println("Alice final position: " + alice.getPosition());
        System.out.println("Bob final position: " + bob.getPosition());
    }
}

// Strategy pattern: the game does not care HOW a dice value is produced
interface DiceStrategy {
    int roll();
}

// Deterministic strategy: replays a fixed list of rolls, then repeats
class FixedSequenceDiceStrategy implements DiceStrategy {
    private int[] sequence; // the pre-determined rolls to play back
    private int index = 0;  // how many rolls have been produced so far

    FixedSequenceDiceStrategy(int[] sequence) {
        this.sequence = sequence; // store the sequence exactly as given
    }

    @Override
    public int roll() {
        int value = sequence[index % sequence.length]; // wrap around if needed
        index++; // move to the next roll for next time
        return value; // hand back this roll's result
    }
}

// Holds the board size and every snake/ladder mapping in one place
class Board {
    private int size;                                // total number of cells
    private Map<Integer, Integer> snakesAndLadders;   // start cell -> destination cell

    Board(int size, Map<Integer, Integer> snakesAndLadders) {
        this.size = size;
        this.snakesAndLadders = snakesAndLadders;
    }

    int getSize() {
        return size;
    }

    int getFinalPosition(int position) {
        return snakesAndLadders.getOrDefault(position, position);
        // if position is a snake or ladder start, return where it leads;
        // otherwise the player simply stays on the cell they landed on
    }
}

// Factory pattern: validates the board configuration before it can exist at all
class BoardFactory {
    static Board createBoard(int size, Map<Integer, Integer> snakes, Map<Integer, Integer> ladders) {
        Map<Integer, Integer> combined = new HashMap<>();

        for (Map.Entry<Integer, Integer> entry : snakes.entrySet()) {
            if (entry.getKey() <= entry.getValue()) {
                throw new IllegalArgumentException("Snake must move a player DOWN the board");
            }
            combined.put(entry.getKey(), entry.getValue());
        }

        for (Map.Entry<Integer, Integer> entry : ladders.entrySet()) {
            if (entry.getKey() >= entry.getValue()) {
                throw new IllegalArgumentException("Ladder must move a player UP the board");
            }
            if (combined.containsKey(entry.getKey())) {
                throw new IllegalArgumentException("Cell " + entry.getKey() + " already has a snake or ladder");
            }
            combined.put(entry.getKey(), entry.getValue());
        }

        return new Board(size, combined);
    }
}

// Plain data holder: a player's name never changes, position does
class Player {
    private String name;
    private int position;

    Player(String name) {
        this.name = name;
        this.position = 0; // every player starts off the board
    }

    String getName() {
        return name;
    }

    int getPosition() {
        return position;
    }

    void setPosition(int position) {
        this.position = position;
    }
}

// Observer pattern: anything reacting to game events implements this
interface GameListener {
    void onSnakeBite(Player player, int from, int to);
    void onLadderClimb(Player player, int from, int to);
    void onPlayerWon(Player player);
}

// Concrete listener: prints every event as it happens
class ConsoleGameListener implements GameListener {
    @Override
    public void onSnakeBite(Player player, int from, int to) {
        System.out.println(player.getName() + " bitten by a snake: " + from + " -> " + to);
    }

    @Override
    public void onLadderClimb(Player player, int from, int to) {
        System.out.println(player.getName() + " climbed a ladder: " + from + " -> " + to);
    }

    @Override
    public void onPlayerWon(Player player) {
        System.out.println(player.getName() + " wins the game!");
    }
}

// Orchestrates the whole game
class SnakeAndLadderGame {
    private Board board;
    private DiceStrategy dice;
    private List<Player> players;
    private int currentPlayerIndex;
    private List<GameListener> listeners = new ArrayList<>();

    SnakeAndLadderGame(Board board, DiceStrategy dice, List<Player> players) {
        this.board = board;
        this.dice = dice;
        this.players = players;
        this.currentPlayerIndex = 0;
    }

    void addListener(GameListener listener) {
        listeners.add(listener);
    }

    boolean playTurn() {
        Player player = players.get(currentPlayerIndex);
        int roll = dice.roll();
        int newPosition = player.getPosition() + roll;

        if (newPosition > board.getSize()) {
            currentPlayerIndex = (currentPlayerIndex + 1) % players.size();
            return false;
        }

        int finalPosition = board.getFinalPosition(newPosition);

        if (finalPosition < newPosition) {
            for (GameListener listener : listeners) {
                listener.onSnakeBite(player, newPosition, finalPosition);
            }
        } else if (finalPosition > newPosition) {
            for (GameListener listener : listeners) {
                listener.onLadderClimb(player, newPosition, finalPosition);
            }
        }

        player.setPosition(finalPosition);

        if (finalPosition == board.getSize()) {
            for (GameListener listener : listeners) {
                listener.onPlayerWon(player);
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
# Strategy pattern: the game does not care HOW a dice value is produced
class DiceStrategy:
    def roll(self):
        raise NotImplementedError


# Deterministic strategy: replays a fixed list of rolls, then repeats
class FixedSequenceDiceStrategy(DiceStrategy):
    def __init__(self, sequence):
        self.sequence = sequence  # the pre-determined rolls to play back
        self.index = 0            # how many rolls have been produced so far

    def roll(self):
        value = self.sequence[self.index % len(self.sequence)]  # wrap around if needed
        self.index += 1  # move to the next roll for next time
        return value      # hand back this roll's result


# Holds the board size and every snake/ladder mapping in one place
class Board:
    def __init__(self, size, snakes_and_ladders):
        self.size = size                              # total number of cells
        self.snakes_and_ladders = snakes_and_ladders   # start cell maps to destination cell

    def get_size(self):
        return self.size

    def get_final_position(self, position):
        # if position is a snake or ladder start, return where it leads;
        # otherwise the player simply stays on the cell they landed on
        return self.snakes_and_ladders.get(position, position)


# Factory pattern: validates the board configuration before it can exist at all
class BoardFactory:
    @staticmethod
    def create_board(size, snakes, ladders):
        combined = {}

        for start, end in snakes.items():
            if start <= end:
                raise ValueError("Snake must move a player DOWN the board")
            combined[start] = end

        for start, end in ladders.items():
            if start >= end:
                raise ValueError("Ladder must move a player UP the board")
            if start in combined:
                raise ValueError(f"Cell {start} already has a snake or ladder")
            combined[start] = end

        return Board(size, combined)


# Plain data holder: a player's name never changes, position does
class Player:
    def __init__(self, name):
        self.name = name    # this player's display name
        self.position = 0   # every player starts off the board


# Observer pattern: anything reacting to game events implements this
class GameListener:
    def on_snake_bite(self, player, from_pos, to_pos):
        raise NotImplementedError

    def on_ladder_climb(self, player, from_pos, to_pos):
        raise NotImplementedError

    def on_player_won(self, player):
        raise NotImplementedError


# Concrete listener: prints every event as it happens
class ConsoleGameListener(GameListener):
    def on_snake_bite(self, player, from_pos, to_pos):
        print(f"{player.name} bitten by a snake: {from_pos} -> {to_pos}")

    def on_ladder_climb(self, player, from_pos, to_pos):
        print(f"{player.name} climbed a ladder: {from_pos} -> {to_pos}")

    def on_player_won(self, player):
        print(f"{player.name} wins the game!")


# Orchestrates the whole game
class SnakeAndLadderGame:
    def __init__(self, board, dice, players):
        self.board = board
        self.dice = dice
        self.players = players
        self.current_player_index = 0
        self.listeners = []

    def add_listener(self, listener):
        self.listeners.append(listener)

    def play_turn(self):
        player = self.players[self.current_player_index]
        roll = self.dice.roll()
        new_position = player.position + roll

        if new_position > self.board.get_size():
            self.current_player_index = (self.current_player_index + 1) % len(self.players)
            return False

        final_position = self.board.get_final_position(new_position)

        if final_position < new_position:
            for listener in self.listeners:
                listener.on_snake_bite(player, new_position, final_position)
        elif final_position > new_position:
            for listener in self.listeners:
                listener.on_ladder_climb(player, new_position, final_position)

        player.position = final_position

        if final_position == self.board.get_size():
            for listener in self.listeners:
                listener.on_player_won(player)
            return True

        self.current_player_index = (self.current_player_index + 1) % len(self.players)
        return False


if __name__ == "__main__":
    # Configure exactly one ladder and one snake on a 30-cell board
    snakes = {24: 5}   # landing on 24 sends you down to 5
    ladders = {3: 22}  # landing on 3 sends you up to 22

    # BoardFactory validates the layout before the board is ever created
    board = BoardFactory.create_board(30, snakes, ladders)

    # A deterministic dice sequence makes this demo's output fully reproducible
    dice = FixedSequenceDiceStrategy([3, 2, 2, 6])

    alice = Player("Alice")
    bob = Player("Bob")
    players = [alice, bob]  # Alice goes first, Bob goes second

    game = SnakeAndLadderGame(board, dice, players)
    game.add_listener(ConsoleGameListener())  # print every event as it happens

    # Play exactly 4 turns: Alice, Bob, Alice, Bob
    for _ in range(4):
        game.play_turn()

    # Show where each player ended up after those 4 turns
    print(f"Alice final position: {alice.position}")
    print(f"Bob final position: {bob.position}")
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <unordered_map>
#include <string>
#include <stdexcept>
using namespace std;

// Strategy pattern: the game does not care HOW a dice value is produced
class DiceStrategy {
public:
    virtual int roll() = 0;
    virtual ~DiceStrategy() {}
};

// Deterministic strategy: replays a fixed list of rolls, then repeats
class FixedSequenceDiceStrategy : public DiceStrategy {
private:
    vector<int> sequence; // the pre-determined rolls to play back
    int index;            // how many rolls have been produced so far

public:
    FixedSequenceDiceStrategy(vector<int> sequence) : sequence(sequence), index(0) {}

    int roll() override {
        int value = sequence[index % sequence.size()]; // wrap around if needed
        index++; // move to the next roll for next time
        return value; // hand back this roll's result
    }
};

// Holds the board size and every snake/ladder mapping in one place
class Board {
private:
    int size;                                  // total number of cells
    unordered_map<int, int> snakesAndLadders;   // start cell maps to destination cell

public:
    Board(int size, unordered_map<int, int> snakesAndLadders)
        : size(size), snakesAndLadders(snakesAndLadders) {}

    int getSize() {
        return size;
    }

    int getFinalPosition(int position) {
        auto it = snakesAndLadders.find(position); // look up this cell
        if (it != snakesAndLadders.end()) return it->second; // found: return the destination
        return position; // not found: the player just stays where they landed
    }
};

// Factory pattern: validates the board configuration before it can exist at all
class BoardFactory {
public:
    static Board createBoard(int size, unordered_map<int, int> snakes, unordered_map<int, int> ladders) {
        unordered_map<int, int> combined;

        for (auto& entry : snakes) {
            if (entry.first <= entry.second) {
                throw invalid_argument("Snake must move a player DOWN the board");
            }
            combined[entry.first] = entry.second;
        }

        for (auto& entry : ladders) {
            if (entry.first >= entry.second) {
                throw invalid_argument("Ladder must move a player UP the board");
            }
            if (combined.find(entry.first) != combined.end()) {
                throw invalid_argument("Cell " + to_string(entry.first) + " already has a snake or ladder");
            }
            combined[entry.first] = entry.second;
        }

        return Board(size, combined);
    }
};

// Plain data holder: a player's name never changes, position does
class Player {
public:
    string name;
    int position;

    Player(string name) : name(name), position(0) {} // every player starts off the board
};

// Observer pattern: anything reacting to game events implements this
class GameListener {
public:
    virtual void onSnakeBite(Player& player, int from, int to) = 0;
    virtual void onLadderClimb(Player& player, int from, int to) = 0;
    virtual void onPlayerWon(Player& player) = 0;
    virtual ~GameListener() {}
};

// Concrete listener: prints every event as it happens
class ConsoleGameListener : public GameListener {
public:
    void onSnakeBite(Player& player, int from, int to) override {
        cout << player.name << " bitten by a snake: " << from << " -> " << to << endl;
    }

    void onLadderClimb(Player& player, int from, int to) override {
        cout << player.name << " climbed a ladder: " << from << " -> " << to << endl;
    }

    void onPlayerWon(Player& player) override {
        cout << player.name << " wins the game!" << endl;
    }
};

// Orchestrates the whole game
class SnakeAndLadderGame {
private:
    Board board;
    DiceStrategy* dice;
    vector<Player*> players;
    int currentPlayerIndex;
    vector<GameListener*> listeners;

public:
    SnakeAndLadderGame(Board board, DiceStrategy* dice, vector<Player*> players)
        : board(board), dice(dice), players(players), currentPlayerIndex(0) {}

    void addListener(GameListener* listener) {
        listeners.push_back(listener);
    }

    bool playTurn() {
        Player* player = players[currentPlayerIndex];
        int roll = dice->roll();
        int newPosition = player->position + roll;

        if (newPosition > board.getSize()) {
            currentPlayerIndex = (currentPlayerIndex + 1) % players.size();
            return false;
        }

        int finalPosition = board.getFinalPosition(newPosition);

        if (finalPosition < newPosition) {
            for (auto listener : listeners) {
                listener->onSnakeBite(*player, newPosition, finalPosition);
            }
        } else if (finalPosition > newPosition) {
            for (auto listener : listeners) {
                listener->onLadderClimb(*player, newPosition, finalPosition);
            }
        }

        player->position = finalPosition;

        if (finalPosition == board.getSize()) {
            for (auto listener : listeners) {
                listener->onPlayerWon(*player);
            }
            return true;
        }

        currentPlayerIndex = (currentPlayerIndex + 1) % players.size();
        return false;
    }
};

int main() {
    // Configure exactly one ladder and one snake on a 30-cell board
    unordered_map<int, int> snakes = {{24, 5}};   // landing on 24 sends you down to 5
    unordered_map<int, int> ladders = {{3, 22}};  // landing on 3 sends you up to 22

    // BoardFactory validates the layout before the board is ever created
    Board board = BoardFactory::createBoard(30, snakes, ladders);

    // A deterministic dice sequence makes this demo's output fully reproducible
    FixedSequenceDiceStrategy dice({3, 2, 2, 6});

    Player alice("Alice");
    Player bob("Bob");
    vector<Player*> players = {&alice, &bob}; // Alice goes first, Bob goes second

    SnakeAndLadderGame game(board, &dice, players);
    ConsoleGameListener listener;
    game.addListener(&listener); // print every event as it happens

    // Play exactly 4 turns: Alice, Bob, Alice, Bob
    for (int i = 0; i < 4; i++) {
        game.playTurn();
    }

    // Show where each player ended up after those 4 turns
    cout << "Alice final position: " << alice.position << endl;
    cout << "Bob final position: " << bob.position << endl;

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
        Dictionary<int, int> snakes = new Dictionary<int, int>();
        snakes[24] = 5;
        Dictionary<int, int> ladders = new Dictionary<int, int>();
        ladders[3] = 22;

        Board board = BoardFactory.CreateBoard(30, snakes, ladders);

        DiceStrategy dice = new FixedSequenceDiceStrategy(new int[] { 3, 2, 2, 6 });

        Player alice = new Player("Alice");
        Player bob = new Player("Bob");
        List<Player> players = new List<Player>();
        players.Add(alice);
        players.Add(bob);

        SnakeAndLadderGame game = new SnakeAndLadderGame(board, dice, players);
        game.AddListener(new ConsoleGameListener());

        for (int i = 0; i < 4; i++)
        {
            game.PlayTurn();
        }

        Console.WriteLine("Alice final position: " + alice.GetPosition());
        Console.WriteLine("Bob final position: " + bob.GetPosition());
    }
}

interface DiceStrategy
{
    int Roll();
}

class FixedSequenceDiceStrategy : DiceStrategy
{
    private int[] sequence;
    private int index = 0;

    public FixedSequenceDiceStrategy(int[] sequence)
    {
        this.sequence = sequence;
    }

    public int Roll()
    {
        int value = sequence[index % sequence.Length];
        index++;
        return value;
    }
}

class Board
{
    private int size;
    private Dictionary<int, int> snakesAndLadders;

    public Board(int size, Dictionary<int, int> snakesAndLadders)
    {
        this.size = size;
        this.snakesAndLadders = snakesAndLadders;
    }

    public int GetSize()
    {
        return size;
    }

    public int GetFinalPosition(int position)
    {
        int destination;
        if (snakesAndLadders.TryGetValue(position, out destination))
        {
            return destination;
        }
        return position;
    }
}

static class BoardFactory
{
    public static Board CreateBoard(int size, Dictionary<int, int> snakes, Dictionary<int, int> ladders)
    {
        Dictionary<int, int> combined = new Dictionary<int, int>();

        foreach (KeyValuePair<int, int> entry in snakes)
        {
            if (entry.Key <= entry.Value)
            {
                throw new ArgumentException("Snake must move a player DOWN the board");
            }
            combined[entry.Key] = entry.Value;
        }

        foreach (KeyValuePair<int, int> entry in ladders)
        {
            if (entry.Key >= entry.Value)
            {
                throw new ArgumentException("Ladder must move a player UP the board");
            }
            if (combined.ContainsKey(entry.Key))
            {
                throw new ArgumentException("Cell " + entry.Key + " already has a snake or ladder");
            }
            combined[entry.Key] = entry.Value;
        }

        return new Board(size, combined);
    }
}

class Player
{
    private string name;
    private int position;

    public Player(string name)
    {
        this.name = name;
        this.position = 0;
    }

    public string GetName()
    {
        return name;
    }

    public int GetPosition()
    {
        return position;
    }

    public void SetPosition(int position)
    {
        this.position = position;
    }
}

interface GameListener
{
    void OnSnakeBite(Player player, int from, int to);
    void OnLadderClimb(Player player, int from, int to);
    void OnPlayerWon(Player player);
}

class ConsoleGameListener : GameListener
{
    public void OnSnakeBite(Player player, int from, int to)
    {
        Console.WriteLine(player.GetName() + " bitten by a snake: " + from + " -> " + to);
    }

    public void OnLadderClimb(Player player, int from, int to)
    {
        Console.WriteLine(player.GetName() + " climbed a ladder: " + from + " -> " + to);
    }

    public void OnPlayerWon(Player player)
    {
        Console.WriteLine(player.GetName() + " wins the game!");
    }
}

class SnakeAndLadderGame
{
    private Board board;
    private DiceStrategy dice;
    private List<Player> players;
    private int currentPlayerIndex;
    private List<GameListener> listeners = new List<GameListener>();

    public SnakeAndLadderGame(Board board, DiceStrategy dice, List<Player> players)
    {
        this.board = board;
        this.dice = dice;
        this.players = players;
        this.currentPlayerIndex = 0;
    }

    public void AddListener(GameListener listener)
    {
        listeners.Add(listener);
    }

    public bool PlayTurn()
    {
        Player player = players[currentPlayerIndex];
        int roll = dice.Roll();
        int newPosition = player.GetPosition() + roll;

        if (newPosition > board.GetSize())
        {
            currentPlayerIndex = (currentPlayerIndex + 1) % players.Count;
            return false;
        }

        int finalPosition = board.GetFinalPosition(newPosition);

        if (finalPosition < newPosition)
        {
            foreach (GameListener listener in listeners)
            {
                listener.OnSnakeBite(player, newPosition, finalPosition);
            }
        }
        else if (finalPosition > newPosition)
        {
            foreach (GameListener listener in listeners)
            {
                listener.OnLadderClimb(player, newPosition, finalPosition);
            }
        }

        player.SetPosition(finalPosition);

        if (finalPosition == board.GetSize())
        {
            foreach (GameListener listener in listeners)
            {
                listener.OnPlayerWon(player);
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

type DiceStrategy interface {
	Roll() int
}

type FixedSequenceDiceStrategy struct {
	sequence []int
	index    int
}

func NewFixedSequenceDiceStrategy(sequence []int) *FixedSequenceDiceStrategy {
	return &FixedSequenceDiceStrategy{sequence: sequence}
}

func (f *FixedSequenceDiceStrategy) Roll() int {
	value := f.sequence[f.index%len(f.sequence)]
	f.index++
	return value
}

type Board struct {
	size             int
	snakesAndLadders map[int]int
}

func NewBoard(size int, snakesAndLadders map[int]int) *Board {
	return &Board{size: size, snakesAndLadders: snakesAndLadders}
}

func (b *Board) GetSize() int {
	return b.size
}

func (b *Board) GetFinalPosition(position int) int {
	if destination, ok := b.snakesAndLadders[position]; ok {
		return destination
	}
	return position
}

type BoardFactory struct{}

func (BoardFactory) CreateBoard(size int, snakes map[int]int, ladders map[int]int) (*Board, error) {
	combined := map[int]int{}

	for start, end := range snakes {
		if start <= end {
			return nil, errors.New("Snake must move a player DOWN the board")
		}
		combined[start] = end
	}

	for start, end := range ladders {
		if start >= end {
			return nil, errors.New("Ladder must move a player UP the board")
		}
		if _, exists := combined[start]; exists {
			return nil, fmt.Errorf("Cell %d already has a snake or ladder", start)
		}
		combined[start] = end
	}

	return NewBoard(size, combined), nil
}

type Player struct {
	name     string
	position int
}

func NewPlayer(name string) *Player {
	return &Player{name: name, position: 0}
}

func (p *Player) GetName() string {
	return p.name
}

func (p *Player) GetPosition() int {
	return p.position
}

func (p *Player) SetPosition(position int) {
	p.position = position
}

type GameListener interface {
	OnSnakeBite(player *Player, from int, to int)
	OnLadderClimb(player *Player, from int, to int)
	OnPlayerWon(player *Player)
}

type ConsoleGameListener struct{}

func (ConsoleGameListener) OnSnakeBite(player *Player, from int, to int) {
	fmt.Printf("%s bitten by a snake: %d -> %d\n", player.GetName(), from, to)
}

func (ConsoleGameListener) OnLadderClimb(player *Player, from int, to int) {
	fmt.Printf("%s climbed a ladder: %d -> %d\n", player.GetName(), from, to)
}

func (ConsoleGameListener) OnPlayerWon(player *Player) {
	fmt.Printf("%s wins the game!\n", player.GetName())
}

type SnakeAndLadderGame struct {
	board              *Board
	dice               DiceStrategy
	players            []*Player
	currentPlayerIndex int
	listeners          []GameListener
}

func NewSnakeAndLadderGame(board *Board, dice DiceStrategy, players []*Player) *SnakeAndLadderGame {
	return &SnakeAndLadderGame{board: board, dice: dice, players: players, currentPlayerIndex: 0}
}

func (g *SnakeAndLadderGame) AddListener(listener GameListener) {
	g.listeners = append(g.listeners, listener)
}

func (g *SnakeAndLadderGame) PlayTurn() bool {
	player := g.players[g.currentPlayerIndex]
	roll := g.dice.Roll()
	newPosition := player.GetPosition() + roll

	if newPosition > g.board.GetSize() {
		g.currentPlayerIndex = (g.currentPlayerIndex + 1) % len(g.players)
		return false
	}

	finalPosition := g.board.GetFinalPosition(newPosition)

	if finalPosition < newPosition {
		for _, listener := range g.listeners {
			listener.OnSnakeBite(player, newPosition, finalPosition)
		}
	} else if finalPosition > newPosition {
		for _, listener := range g.listeners {
			listener.OnLadderClimb(player, newPosition, finalPosition)
		}
	}

	player.SetPosition(finalPosition)

	if finalPosition == g.board.GetSize() {
		for _, listener := range g.listeners {
			listener.OnPlayerWon(player)
		}
		return true
	}

	g.currentPlayerIndex = (g.currentPlayerIndex + 1) % len(g.players)
	return false
}

func main() {
	snakes := map[int]int{24: 5}
	ladders := map[int]int{3: 22}

	board, err := BoardFactory{}.CreateBoard(30, snakes, ladders)
	if err != nil {
		fmt.Println(err)
		return
	}

	dice := NewFixedSequenceDiceStrategy([]int{3, 2, 2, 6})

	alice := NewPlayer("Alice")
	bob := NewPlayer("Bob")
	players := []*Player{alice, bob}

	game := NewSnakeAndLadderGame(board, dice, players)
	game.AddListener(ConsoleGameListener{})

	for i := 0; i < 4; i++ {
		game.PlayTurn()
	}

	fmt.Printf("Alice final position: %d\n", alice.GetPosition())
	fmt.Printf("Bob final position: %d\n", bob.GetPosition())
}

```

---

## Folder Structure

**java**

```java
src/
  main/
    java/
      snakeladder/
        DiceStrategy.java
        RandomDiceStrategy.java
        FixedSequenceDiceStrategy.java
        Board.java
        BoardFactory.java
        Player.java
        GameListener.java
        ConsoleGameListener.java
        SnakeAndLadderGame.java
        Main.java
```

**python**

```python
snake_and_ladder/
  dice_strategy.py
  board.py
  board_factory.py
  player.py
  game_listener.py
  snake_and_ladder_game.py
  main.py
```

**cpp**

```cpp
snake_and_ladder/
  DiceStrategy.h
  Board.h
  BoardFactory.h
  Player.h
  GameListener.h
  SnakeAndLadderGame.h
  main.cpp
```

**csharp**

```csharp
snake_and_ladder/
  DiceStrategy.cs
  Board.cs
  BoardFactory.cs
  Player.cs
  GameListener.cs
  SnakeAndLadderGame.cs
  Program.cs
```

**go**

```go
snake_and_ladder/
  dice_strategy.go
  board.go
  board_factory.go
  player.go
  game_listener.go
  snake_and_ladder_game.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] lines = {
            "src/",
            "  main/",
            "    java/",
            "      snakeladder/",
            "        DiceStrategy.java",
            "        RandomDiceStrategy.java",
            "        FixedSequenceDiceStrategy.java",
            "        Board.java",
            "        BoardFactory.java",
            "        Player.java",
            "        GameListener.java",
            "        ConsoleGameListener.java",
            "        SnakeAndLadderGame.java",
            "        Main.java"
        };
        for (String line : lines) {
            System.out.println(line);
        }
    }
}

```

---

## Interview Discussion Points

- Why does BoardFactory reject an invalid layout instead of Board simply ignoring bad entries at lookup time? Because catching the mistake once, at setup, is far safer than silently producing wrong gameplay behavior on every future lookup of that cell.
- Why is the overshoot rule (forfeit the turn) checked before the board is ever consulted for snakes or ladders? Because a position past the final cell is not even a valid board position, there is nothing meaningful to look up yet.
- Why does the demo use FixedSequenceDiceStrategy instead of RandomDiceStrategy? Because a design document’s example output needs to be exactly reproducible, this is exactly the kind of testing concern the Strategy pattern was chosen to support.

---

## Trade-offs & Alternative Designs

- An alternative could store the board as an actual array of 100 cells rather than a sparse map of just the snakes and ladders, simpler mental model, but wastes memory on a board where almost every cell has no special behavior.
- A simpler design could skip the Observer pattern and just have playTurn() return an event object describing what happened, less flexible for supporting multiple simultaneous listeners, but avoids the small overhead of a notification loop.
- Supporting snake and ladder chaining (resolving repeatedly until landing on a plain cell) was deliberately left out, real Snake and Ladder implementations vary on this rule, and resolving it explicitly in one place keeps the core loop’s behavior unambiguous.

---

## Production Considerations & Best Practices

- Persist the board layout and player positions (already modeled in the ER diagram) so a game can survive a server restart mid-session.
- Validate turn submissions come from the actual current player, never trust a client to only submit on its own turn.
- Log every snake bite, ladder climb, and win (the same events GameListener already exposes) for analytics on which layouts produce the most exciting games.
- Consider rate-limiting turn submissions per session to prevent a buggy client from spamming playTurn() calls.
