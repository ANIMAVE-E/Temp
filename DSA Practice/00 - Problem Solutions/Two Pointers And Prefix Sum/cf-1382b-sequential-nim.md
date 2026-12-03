# Sequential Nim

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: game-theory, two-pointers, greedy · Category: Two Pointers And Prefix Sum

> Determine the winner of a stone game where only the leftmost non-empty pile may be reduced, by finding the first pile holding more than 1 stone and reading off its position's parity.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1382b-sequential-nim  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1382b-sequential-nim

## Problem Statement

Two players play a game with n piles of stones arranged in a row. On each turn, a player must remove a positive number of stones, but only from the first non-empty pile, meaning the pile with the smallest index that still has at least 1 stone remaining. Players alternate turns, and the player who cannot make a move, because every pile is empty, loses. Given the starting pile sizes, and assuming both players play optimally, determine which player wins.

![Players may only ever remove stones from the leftmost non-empty pile, forcing the game to progress strictly from left to right through the row of piles.](../images/cf-1382b-sequential-nim/1786443142323-678505487.png)

*Players may only ever remove stones from the leftmost non-empty pile, forcing the game to progress strictly from left to right through the row of piles.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the winner of a stone game where only the leftmost non-empty pile may ever be reduced. |
| Input | The number of piles n, followed by the n pile sizes. |
| Output | "First" if the first player wins with optimal play, otherwise "Second". |
| Constraints | 1 <= n <= 10^5, 1 <= pile size <= 10^9, sum of n across all test cases stays bounded. |
| Requirements | Both players are assumed to play with perfect, optimal strategy at every turn. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Game theory parity argument, recognizing that a strict left-to-right move order forces a long stretch of the game to be completely deterministic, letting the winner be decided purely by where real choice first appears. |
| Difficulty | Beginner |
| Tags | Game Theory, Two Pointers, Greedy |
| Interview Focus | Spotting that a rigid move order collapses most of the game into forced moves, and that only the position where real choice first appears actually determines the outcome. |

---

## Understand the Problem

Since a player can only ever remove stones from the current leftmost non-empty pile, the piles are effectively processed strictly in order from left to right, 1 at a time. A pile holding exactly 1 stone offers no real choice at all, since removing that single stone is the only legal move available. Only a pile holding more than 1 stone offers a genuine choice, since a player could remove all of its stones at once, or leave any smaller positive number behind for the opponent to face instead.

> **A Simple Way to Picture This**
> 
> Picture walking down the row of piles from left to right, forced to take exactly 1 step at a time through every pile that only has 1 stone, until reaching the first pile large enough to actually make a real decision.

---

## Understand with Examples

### Example: piles [2, 5, 4]

The very first pile already holds 2 stones, more than 1, so the first player immediately faces a real choice at position 0. Taking all further piles into account, the first player can control the game from this very first decision point onward, and indeed wins here.

![When the first pile already holds more than 1 stone, the first player gains real choice immediately, at position 0.](../images/cf-1382b-sequential-nim/1786443144510-877465139.png)

*When the first pile already holds more than 1 stone, the first player gains real choice immediately, at position 0.*

### Example: piles [1, 1, 1, 1, 1, 1, 1, 1]

Every single pile holds exactly 1 stone here, so every turn throughout the entire game is completely forced, with no real choice ever appearing. Since there are 8 piles, an even number, the first player takes stones from piles at positions 0, 2, 4, 6, while the second player takes stones from piles at positions 1, 3, 5, 7, meaning the second player removes the very last stone and wins.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: while every pile encountered so far holds exactly 1 stone, both players have zero real choice, each turn simply removes that single stone.  
>   
> Observation 2: during this forced stretch, the player whose turn falls on pile at 0-indexed position i is completely determined by the parity of i, since position 0 always belongs to the first player, position 1 to the second player, and so on.  
>   
> Observation 3: the very first pile holding more than 1 stone is where real choice finally appears, and whichever player's turn it is at that exact pile can use that freedom to seize full control of the rest of the game.  
>   
> Observation 4: if no such pile ever appears, meaning every pile holds exactly 1 stone, the winner is decided purely by whether the total pile count n is odd or even.

![Whichever player's turn falls on the first pile holding more than 1 stone gains the freedom to control the rest of the game from that point onward.](../images/cf-1382b-sequential-nim/1786443146170-112222507.png)

*Whichever player's turn falls on the first pile holding more than 1 stone gains the freedom to control the rest of the game from that point onward.*

This turns the problem into finding a single position, the first pile from the left with more than 1 stone, and reading off the winner from its parity.

---

## Brute Force Solution

A brute force approach might simulate every possible sequence of moves turn by turn, exploring every legal way to reduce the leftmost non-empty pile at each step, and recursively determining whether the current player can force a win from that resulting state.

### Step by step algorithm

- Define a recursive function representing whether the player to move can win from the current arrangement of piles.
- At each state, try every possible positive amount to remove from the current leftmost non-empty pile.
- Recursively check whether the resulting state is losing for the opponent.
- If any move leads to a losing state for the opponent, the current player wins.
- If no move leads to a win, the current player loses.

![Exploring every possible amount to remove from the leftmost pile at every single turn creates a branching game tree that grows far too large to search directly.](../images/cf-1382b-sequential-nim/1786443147940-663506461.png)

*Exploring every possible amount to remove from the leftmost pile at every single turn creates a branching game tree that grows far too large to search directly.*

**python**

```python
def brute_force(piles):
    # Recursively try every possible amount to remove from
    # the leftmost non-empty pile, exploring the full game tree.
    # Omitted here for brevity, since pile sizes up to 10^9
    # make this branching factor far too large to search directly.
    pass
```

**java**

```java
static boolean bruteForce(int[] piles) {
    // Recursively try every possible amount to remove from
    // the leftmost non-empty pile, exploring the full game tree.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(vector<int>& piles) {
    // Recursively try every possible amount to remove from
    // the leftmost non-empty pile, exploring the full game tree.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

### Why the code is written this way

- Every possible move from the current leftmost pile is tried, matching the game's exact legal move set.
- The recursion mirrors how a player would reason about winning and losing states directly.
- This approach could work in principle on tiny inputs, but pile sizes up to 10^9 make the branching factor explode far beyond what is feasible.

---

## Analyze the Brute Force

Since a single pile can hold up to 10^9 stones, trying every possible amount to remove from it creates an enormous branching factor at every forced decision point, making the full game tree impossible to explore directly, especially since this exponential blowup ignores the fact that a long stretch of the game is actually completely forced and deterministic.

> **Time and Space Complexity**
> 
> Time: exponential in the total number of stones, completely infeasible for the given constraints.  
> Space: proportional to the depth of the recursive game tree explored.

This motivates recognizing that the strict left-to-right move order collapses most of the game into forced moves, leaving only a single decisive position to actually analyze.

---

## Optimize the Solution

Scan through the piles from left to right, looking for the first pile holding more than 1 stone. If every pile holds exactly 1 stone, the winner is decided purely by whether n is odd or even. Otherwise, the winner is decided purely by whether that first larger pile's 0-indexed position is even or odd.

![A single left-to-right scan for the first pile holding more than 1 stone replaces exploring the entire branching game tree.](../images/cf-1382b-sequential-nim/1786443149752-93853992.png)

*A single left-to-right scan for the first pile holding more than 1 stone replaces exploring the entire branching game tree.*

- Read the number of piles n and the pile sizes.
- Scan through the piles from left to right, 1 at a time.
- Stop at the first pile whose size is strictly greater than 1.
- If such a pile is found at 0-indexed position i, the first player wins exactly when i is even, otherwise the second player wins.
- If no such pile exists, the first player wins exactly when n is odd, otherwise the second player wins.

---

## Optimized Solution

### Dry run for piles [1, 1, 2, 1, 2, 2]

Scanning from the left, position 0 holds 1 stone, position 1 holds 1 stone, and position 2 holds 2 stones, more than 1, so the scan stops here. This position, 0-indexed 2, is even, meaning it is the first player's turn at this pile, since positions 0 and 1 were both forced single-stone moves consumed by the first and second players respectively. The first player therefore wins.

### Why This Works

Every pile holding exactly 1 stone offers no real choice, so the identity of whose turn falls on each such pile is fixed purely by its position's parity. The moment a pile with more than 1 stone is reached, the player facing it gains the freedom to leave either exactly 1 stone or more than 1 stone behind, effectively letting that player choose whether the very next pile's forced-move parity favors themselves or the opponent, and this same freedom then persists through every remaining pile, guaranteeing that whichever player first faces a pile with more than 1 stone can always force a win from that point onward.

### Code walkthrough

**python**

```python
def solve(piles):
    n = len(piles)
    for i, size in enumerate(piles):
        if size > 1:
            return "First" if i % 2 == 0 else "Second"
    return "First" if n % 2 == 1 else "Second"
```

**java**

```java
static String solve(int[] piles) {
    int n = piles.length;
    for (int i = 0; i < n; i++) {
        if (piles[i] > 1) {
            return (i % 2 == 0) ? "First" : "Second";
        }
    }
    return (n % 2 == 1) ? "First" : "Second";
}
```

**cpp**

```cpp
string solve(vector<int>& piles) {
    int n = piles.size();
    for (int i = 0; i < n; i++) {
        if (piles[i] > 1) {
            return (i % 2 == 0) ? "First" : "Second";
        }
    }
    return (n % 2 == 1) ? "First" : "Second";
}
```

---

## Further Optimization (If Possible)

Since every pile must be examined at least once in the worst case, when no pile ever exceeds 1 stone, this single left-to-right scan already runs in the fastest possible time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every pile potentially needs to be checked to confirm whether it holds more than 1 stone, so no approach can examine fewer than n piles in the worst case.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate the full game tree) | Exponential in total stones | Proportional to recursion depth | Completely infeasible for the given constraints. |
| Left to right scan for the first pile above 1 | O(n) | O(1) | The expected and correct approach, exploiting the forced move structure directly. |

---

## Key Takeaways

The core idea is that a rigid, forced move order can collapse most of a game into a completely deterministic stretch, leaving only the single position where real choice first appears as the true decisive factor in who wins.

### Common Mistakes

- Trying to simulate or search the game tree directly, instead of recognizing that most positions offer no real choice at all.
- Forgetting to handle the case where every pile holds exactly 1 stone, where the parity of n alone decides the winner.
- Using the wrong parity check, confusing 0-indexed and 1-indexed positions when determining whose turn falls on the first larger pile.
- Assuming the size of the first larger pile matters, when only its position's parity actually determines the winner.

### Edge Cases

| Case | Detail |
|---|---|
| A single pile with a huge number of stones | Correctly handled, since position 0 is even, the first player always wins immediately. |
| Every pile holding exactly 1 stone | Correctly handled, since the winner then depends purely on the parity of the total pile count n. |
| The first larger pile appearing at the very last position | Correctly handled, since the scan still simply reads off that position's parity. |
| Multiple test cases with widely varying pile counts | Correctly handled, since each test case is processed completely independently. |

### Interview Tips

This problem rewards recognizing that a restrictive move order often hides a much simpler underlying structure than the full game tree suggests. Clearly explaining why every pile of size 1 is a forced move, and why the first pile above size 1 is the true turning point of the game, demonstrates strong game theory intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if players could also skip their turn, think about how that would remove the forced-move structure this solution relies on entirely.  
>   
> If they say what if stones could be removed from any pile, not just the leftmost, think about how this would turn into a completely different Nim-like game requiring the classic XOR based approach instead.  
>   
> If they say can you prove why the first larger pile decides everything, think about explaining the argument that the player facing it can freely choose the parity handed to the opponent going forward.

### Interview Follow up Questions

- How would the solution change if a player were also allowed to pass their turn?
- How would you prove that the player facing the first pile above size 1 can always force a win?
- What would change if stones could be removed from any non-empty pile, not just the leftmost one?
- How would you adapt this approach if the game instead ended when a specific pile became empty?

### Pattern Connections

- Game theory parity arguments, a recurring technique whenever a forced move sequence determines the winner purely through positional parity.
- Recognizing forced versus free moves, a widely useful skill whenever a restrictive rule collapses most of a problem into a deterministic stretch.
- Single-pass scanning for a decisive position, a common theme whenever only 1 specific position in a sequence actually determines the final outcome.

> **Complexity Summary**
> 
> The left to right scan approach runs in O(n) time, using O(1) extra space beyond the input itself.

---

## Final Summary

- Pattern: game theory parity argument built on a strictly forced left-to-right move order.
- Core Idea: every pile of size 1 forces a deterministic move, so only the first pile with more than 1 stone actually decides the winner.
- Time: O(n), from 1 left to right scan through the piles.
- Space: O(1), beyond storing the input itself.
- Most Important Observation: whichever player's turn falls on the first pile above size 1 can always force a win from that point onward.
- Interview Difficulty: beginner, a clean introduction to parity based game theory reasoning.
- One line memory trick: find the first pile bigger than 1, read off its position's parity.

---

# Practice in the code editor

## Problem

There are n piles of stones, where the i-th pile has a_i stones. Two players take alternating turns removing stones, and the first player moves first.

In a move, a player must remove a positive number of stones from the first non empty pile, that is, the pile with the smallest index that still has at least one stone. The first player who cannot make a move (because all piles are empty) loses the game.

If both players play optimally, determine the winner.

Notes:
- A pile with more than one stone lets the player who reaches it choose whether to take it all or leave exactly one stone, so that player controls the rest of the game.
- If every pile has exactly one stone, the players simply alternate and the winner depends on the parity of n.
- The original Codeforces problem has several test cases and gives n on its own line; this version reads a single game given only by its pile sizes.

Input format:
A single line containing the pile sizes a_1, a_2, ..., a_n separated by spaces.

Output format:
Print First if the first player wins and Second otherwise.

## Examples

**Example 1**

```
Input:  a = [2,5,4]
Output: First
```

The first player takes 1 stone from the first pile, leaving one stone there. Whatever the second player does next, the first player keeps control at every pile and takes the last stone. First wins.
**Example 2**

```
Input:  a = [1,1,1,1,1,1,1,1]
Output: Second
```

Every pile has one stone, so each move empties one pile. There are 8 moves in total, so the second player makes the last move and the first player is left without a move.
**Example 3**

```
Input:  a = [1,1,2,1,2,2]
Output: First
```

The first two piles are forced single moves, so the first player is the one who reaches the pile of 2 stones and from there controls the game. First wins.

## Constraints

- `1 <= n <= 10^5`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A pile with exactly 1 stone offers no real choice, it is a forced move.

</details>

<details><summary>Hint 2</summary>

Find the first pile from the left with more than 1 stone; the player facing it can force a win.

</details>

<details><summary>Hint 3</summary>

If every pile has exactly 1 stone, the winner depends only on whether n is odd or even.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let i = 0; i < t; i++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
2 5 4
```

Expected output:

```
First
```
**Test 2**

Input:

```
1 1 1 1 1 1 1 1
```

Expected output:

```
Second
```

