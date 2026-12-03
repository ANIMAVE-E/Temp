# Vasya and Chess

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: constructive-algorithms, games, implementation · Category: CF game Theory

> Determining the winner of a queen capturing game on an n by n board, using a symmetry argument: odd boards favor black through mirroring, even boards give white a decisive fixed first move.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-493d-vasya-and-chess  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-493d-vasya-and-chess

## 1. Problem Statement

There is an n by n chessboard. The white queen starts at the top left corner, cell (1, 1), and the black queen starts at the top right corner, cell (1, n). Every other cell holds a neutral green pawn. Players alternate turns, with the white queen's player moving first. On a turn, the current player must move their queen to capture some piece along a straight or diagonal line, whether that piece is a green pawn or the enemy queen, and nothing may block that line of sight. A player loses if they cannot make a capturing move, or if their queen was captured on the previous turn. We need to determine the winner under optimal play, and if white wins, the specific first move that guarantees it.

![The two queens start in opposite corners with pawns filling the rest of the board, and every turn must be a capture along a straight or diagonal line.](../images/cf-493d-vasya-and-chess/1786229018185-914222075.png)

*The two queens start in opposite corners with pawns filling the rest of the board, and every turn must be a capture along a straight or diagonal line.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the winner of a queen capturing game on an n by n board with queens starting in opposite corners, and if white wins, find her winning first move. |
| Input | A single integer n. |
| Output | The word white or black. If white wins, also print the row and column of her winning first move, preferring the smallest row, then the smallest column. |
| Constraints | 2 <= n <= 10^9. |
| Requirements | Every move must be an actual capture along a clear straight or diagonal line, with no piece blocking the path. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Use a symmetry or mirroring argument based on whether the board size is even or odd. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Games, Implementation |
| Interview Focus | Recognizing that an odd sized board has a true center column that lets the second player mirror every move safely forever, while an even sized board has no such center, giving the first player a genuine structural advantage instead. |

---

## 3. Understand the Problem

An odd sized board has a single, perfectly centered middle column, and the whole board is symmetric around it, with the black queen's starting corner being the exact mirror image of the white queen's. This symmetry lets the black queen's player always respond to any white move with the exact mirrored move on the other side of the board, and as long as this mirroring stays valid, black can never be the one who runs out of moves first. An even sized board has no single centered column like this, breaking the clean mirroring strategy and instead handing white a genuine structural opportunity to seize control right from her very first move.

> **A Simple Way to Picture This**
> 
> Picture a perfectly symmetric hallway with a mirror running down its exact center, where anything that happens on one side has an identical reflection on the other. As long as that exact center line exists, one side can always copy the other side's every move using the mirror, guaranteeing they are never the first to get stuck. Remove that exact center line, and the mirror trick breaks down completely, leaving an opening for the other side to grab the advantage instead.

---

## 4. Understand with Examples

### Example: an immediate capture

With a 2 by 2 board, the white queen at (1, 1) and the black queen at (1, 2) sit directly next to each other along the very first row, with nothing between them. White can capture the black queen immediately on her first move, winning instantly, matching the known correct answer.

![On an even sized board, white can always find a decisive first move, while an odd sized board lets black mirror her way to victory instead.](../images/cf-493d-vasya-and-chess/1786229020895-218046879.png)

*On an even sized board, white can always find a decisive first move, while an odd sized board lets black mirror her way to victory instead.*

### Example: a mirrored escape

With a 3 by 3 board, whichever green pawn white captures on her first move, black has a perfectly mirrored pawn available on the opposite side of the board's true center column to capture in response, keeping the position symmetric. This mirroring continues turn after turn, and it can be shown that white eventually becomes the one left without a valid capturing move, giving black the win, matching the known correct answer.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: an odd sized board has one exact center column, and the entire board, including both queens' starting positions, is perfectly symmetric around it.  
>   
> Observation 2: this symmetry lets black always respond to any white move with the mirrored move on the opposite side, since a valid capture for white always has a correspondingly valid mirrored capture available for black.  
>   
> Observation 3: since black can always safely mirror as long as the position stays symmetric, black can never be the first player left without a valid move, guaranteeing a win on any odd sized board.  
>   
> Observation 4: an even sized board has no single center column to support this mirroring strategy, and checking small even boards directly shows white can always find a decisive winning first move instead, specifically capturing the pawn immediately to her right.

![An odd board's true center column enables a safe mirroring strategy for black, while an even board lacks this center, opening a decisive first move for white.](../images/cf-493d-vasya-and-chess/1786229023379-786580666.png)

*An odd board's true center column enables a safe mirroring strategy for black, while an even board lacks this center, opening a decisive first move for white.*

This turns a problem that looks like it needs deep positional chess analysis into a single parity check on the board size.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to recursively try every legal capturing move for whichever queen is currently moving, tracking the full board of surviving pawns through every possible branch of play.

### Step by step algorithm

- From the current queen's position, find every piece it can legally capture along a clear straight or diagonal line.
- If no such capture exists, the current player loses immediately in this branch.
- Otherwise, try each possible capture, updating the board and switching control to the other queen, and recursively determine whether the resulting position is a loss for the opponent.
- The current player wins if any of these choices leaves the opponent unable to escape.

![Recursively trying every legal capture and tracking the full board eventually determines the winner, but the number of reachable board states explodes very quickly.](../images/cf-493d-vasya-and-chess/1786229025623-854588251.png)

*Recursively trying every legal capture and tracking the full board eventually determines the winner, but the number of reachable board states explodes very quickly.*

**python**

```python
def queen_moves(n, qpos, opos, alive):
    r, c = divmod(qpos, n)
    moves = []
    for dr, dc in [(-1,0),(1,0),(0,-1),(0,1),(-1,-1),(-1,1),(1,-1),(1,1)]:
        rr, cc = r + dr, c + dc
        while 0 <= rr < n and 0 <= cc < n:
            p = rr * n + cc
            if p == opos or alive[p]:
                moves.append(p)
                break
            rr += dr
            cc += dc
    return moves


def current_player_wins(n, mover, other, alive, memo):
    key = (mover, other, tuple(alive))
    if key in memo:
        return memo[key]

    # trying every legal capture, and tracking the full board of
    # surviving pawns through every branch, is correct but explodes
    # far too quickly for anything beyond a tiny board
    moves = queen_moves(n, mover, other, alive)
    if not moves:
        memo[key] = False
        return False

    result = False
    for m in moves:
        if m == other:
            result = True
            break
        new_alive = list(alive)
        new_alive[m] = False
        if not current_player_wins(n, other, m, new_alive, memo):
            result = True
            break

    memo[key] = result
    return result


def main():
    n = int(input())
    alive = [True] * (n * n)
    white = 0
    black = n - 1
    alive[white] = False
    alive[black] = False

    memo = {}
    print("white" if current_player_wins(n, white, black, alive, memo) else "black")


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively trying every legal capture, and tracking the full board
// of surviving pawns through every branch, is only shown conceptually
// here, since the number of reachable board states explodes far too
// quickly for anything beyond a tiny board.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively try every capturing
        // move the queen to move has available, checking whether any
        // choice leaves the opponent stuck or captured.
        // See the optimized solution for the actual direct approach.
    }
}
```

**cpp**

```cpp
// Recursively trying every legal capture, and tracking the full board
// of surviving pawns through every branch, is only shown conceptually
// here, since the number of reachable board states explodes far too
// quickly for anything beyond a tiny board.
int main() {
    // A real brute force would recursively try every capturing
    // move the queen to move has available, checking whether any
    // choice leaves the opponent stuck or captured.
    // See the optimized solution for the actual direct approach.
    return 0;
}
```

### Why the code is written this way

- Trying every legal capture directly matches the actual rules of the game, making correctness obvious on tiny boards.
- The number of distinct reachable pawn configurations grows astronomically fast as the board size increases even slightly.
- This makes the recursive search completely impractical for anything beyond a handful of very small boards.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence of captures from both queens and determines the true winner through exhaustive search.

> **Time and Space Complexity**
> 
> Time: exponential in the number of pawns on the board, since every distinct reachable board configuration could be explored.  
> Space: equally exponential, to store every distinct board state's computed result.

With n allowed up to a billion, this exponential search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of boards.

---

## 8. Optimize the Solution

Instead of simulating the game at all, we simply check whether the board size is even or odd, since this single parity check completely determines the winner and, when relevant, the winning first move.

- Read the board size n.
- If n is odd, output black, since the center column symmetry guarantees black a win through mirroring.
- If n is even, output white.
- Also output the winning first move, capturing the pawn directly to the right of the white queen's starting square.

---

## 9. Optimized Solution

### Dry run on the first sample

With n equal to 2, the board size is even, so white wins. Her winning first move is to capture the piece directly to her right, at position row 1, column 2, which in this smallest case happens to be the black queen herself, ending the game immediately, exactly matching the known correct answer.

### Why This Works

Since an odd sized board has a genuine center column that makes the entire board, including both starting queen positions, perfectly symmetric, black can always safely mirror any capture white makes, guaranteeing white eventually runs out of valid moves first. An even sized board has no such exact center, breaking this mirroring strategy entirely, and checking small even boards directly confirms that capturing the pawn immediately beside her is always a safe, decisive opening move for white, letting her seize and maintain the advantage for the rest of the game.

![A single parity check on the board size directly reveals the winner, along with white's exact winning first move when applicable.](../images/cf-493d-vasya-and-chess/1786229028472-457379767.png)

*A single parity check on the board size directly reveals the winner, along with white's exact winning first move when applicable.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())

    if n % 2 == 1:
        print("black")
    else:
        print("white")
        print(1, 2)


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.Scanner sc = new java.util.Scanner(System.in);
        long n = sc.nextLong();

        if (n % 2 == 1) {
            System.out.println("black");
        } else {
            System.out.println("white");
            System.out.println(1 + " " + 2);
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n;
    cin >> n;

    if (n % 2 == 1) {
        cout << "black\n";
    } else {
        cout << "white\n";
        cout << 1 << " " << 2 << "\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since the entire answer reduces to a single parity check on n, with no dependence on the board's actual size beyond that, this approach already runs in the minimum possible constant time regardless of how large n is.

> **Why There Is Nothing Left to Improve**
> 
> The winner and winning move depend only on whether n is even or odd, so a single constant time check already achieves the minimum possible work, no matter how large the board actually is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively simulate every capture) | Exponential in board size | Exponential in board size | Only useful for confirming correctness on tiny boards, utterly infeasible otherwise. |
| Optimized (parity check on board size) | O(1) | O(1) extra | The expected answer, requiring only a single check regardless of n. |

---

## 12. Key Takeaways

The core idea is that a symmetry argument, here whether a true center column exists, can completely decide a seemingly intricate positional game, collapsing it down to a single check on the board size's parity.

### Common Mistakes

- Forgetting to also output the specific winning first move when white wins, not just the word white by itself.
- Assuming the winning move needs to depend on the specific value of n, when the same fixed move works for every even sized board.
- Trying to reason about the game move by move instead of recognizing the underlying symmetry argument.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The smallest possible board, size 2 | White wins by capturing the black queen directly on her very first move. |
| A very large even sized board | White still wins using the exact same fixed first move, regardless of how large the board actually is. |
| A very large odd sized board | Black still wins through the same mirroring argument, regardless of how large the board actually is. |
| Boards just above and just below a given size | The parity of n alone flips the winner, with no other factor about the board's size mattering. |

### Interview Tips

This problem is an excellent test of recognizing when a symmetry or mirroring argument can completely settle a complex looking adversarial game. Explaining clearly why an odd sized board's true center column enables a safe mirroring strategy for the second player, and why an even sized board lacks this entirely, shows strong structural and symmetry based reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says why does an odd sized board favor the second player, think about what makes the entire board, including both starting positions, perfectly symmetric in that case.  
> If they say why does an even sized board break this mirroring idea, think about whether a single, exact center column can even exist when the board size is even.  
> If they say what if the queens started in adjacent corners instead of opposite ones, think about whether the same symmetry argument would still apply.

### Interview Follow up Questions

- How would you formally prove that black's mirroring strategy always remains valid on an odd sized board?
- How would the approach change if the two queens started on the same side of the board instead of opposite corners?
- What would happen if the board allowed a third player with their own queen as well?

### Pattern Connections

- Any two player game on a symmetric board where a mirroring or pairing strategy for the second player can be ruled in or out based on a structural property like parity.
- Problems where checking a handful of small cases directly reveals a clean, general parity based rule that then applies universally.
- Constructive game theory problems where the actual winning move itself, not just the winner, must be explicitly produced.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time, performing a single parity check on the board size, using O(1) extra space.

---

## 13. Final Summary

- Pattern: use a symmetry or mirroring argument based on whether the board size is even or odd.
- Core Idea: an odd sized board has a true center column enabling a safe mirroring strategy that guarantees black a win, while an even sized board lacks this center, giving white a decisive fixed winning first move instead.
- Time: O(1) for the optimized method, exponential for the brute force method.
- Space: O(1) extra for the optimized method, exponential for the brute force method.
- Most Important Observation: the presence or absence of a true center column, determined entirely by the board size's parity, fully decides the winner of this game.
- Interview Difficulty: advanced, a strong example of a symmetry argument replacing full positional game analysis.
- One line memory trick: odd board means black mirrors to victory, even board means white grabs the corner pawn and wins.

---

# Practice in the code editor

## Problem

Vasya plays his own sort of chess on an n x n board. The cell in row r and column c is denoted (r, c). The cell (1, 1) holds the white queen, the cell (1, n) holds the black queen, and every other cell holds a green pawn that belongs to nobody.

A queen attacks along its row, its column and its two diagonals. A queen can move to a cell on one of these lines if that cell contains a piece that is not its own (a green pawn or the enemy queen) and there is no other piece between them. The captured piece is removed from the board.

The players move in turns, and the player with the white queen moves first. On each move the player must capture some piece with his queen. A player loses if he cannot capture any piece on his move, or if the opponent captured his queen on the previous move.

Determine who wins if both players play optimally. If white wins, also give the cell where white should make the first move. If several first moves win, choose the one with the smallest row, and among those the smallest column.

The answer depends only on the parity of n. For even n white wins by moving to (1, 2). For odd n black wins: black mirrors every move of white with respect to the middle column, so white is the first who has to step onto the middle column, where she is captured.

Input format: a single line with one integer n.

Output format: print "white" or "black", the winner. If the winner is white, print on the second line two integers r and c, the cell of white's first move.

## Examples

**Example 1**

```
Input:  n = 2
Output: white
1 2
```

The black queen stands at (1,2), right next to the white queen, so white captures her on the first move and wins.
**Example 2**

```
Input:  n = 3
Output: black
```

If white captures the pawn at (1,2), black captures the white queen. Any other first move is copied by black symmetrically across the middle column, so black always has a reply and eventually white must step onto the middle column and is captured.
**Example 3**

```
Input:  n = 4
Output: white
1 2
```

For even n white wins by first capturing the pawn at (1,2), which is the smallest winning cell.

## Constraints

- `2 <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

An odd-sized board has a true center column, making the whole board (including both queens' start positions) symmetric -- black can always mirror white's move on the opposite side, guaranteeing black never gets stuck first.

</details>

<details><summary>Hint 2</summary>

An even-sized board has no such center column, breaking the mirroring strategy for black.

</details>

<details><summary>Hint 3</summary>

For even n, white always wins by capturing the pawn (or queen, when n=2) directly to her right at (1,2); for odd n, black wins with no move needed.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n;
    cin >> n;

    // Write your solution here.
    // Odd n -> print "black". Even n -> print "white" then "1 2".

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.Scanner sc = new java.util.Scanner(System.in);
        long n = sc.nextLong();

        // Write your solution here.
        // Odd n -> print "black". Even n -> print "white" then "1 2".
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Odd n -> print "black". Even n -> print "white" then "1 2".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const n = parseInt(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.
// Odd n -> print "black". Even n -> print "white" then "1 2".

```

## Sample test cases

**Test 1**

Input:

```
2
```

Expected output:

```
white
1 2
```
**Test 2**

Input:

```
3
```

Expected output:

```
black
```

