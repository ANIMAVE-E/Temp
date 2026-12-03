# Nim Game

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: math, game theory, brainteaser · Category: Maths Geometry

> Brute force to optimized: a winning and losing state DP versus the n % 4 rule.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/nim-game  
Code editor: https://algorithmxlr8.io/solve-dsa/nim-game

## 1. Problem Statement

**Problem Summary:** Two players take 1, 2 or 3 stones in turns, and whoever takes the last stone wins. You go first. Decide whether you win with perfect play.

| Aspect | Detail |
|---|---|
| Input | The number of stones n, up to 2^31 - 1 |
| Output | true if the first player wins |
| Key Insight | Positions that are multiples of 4 are losing for the player to move |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Two players, optimal play | Winning and losing positions |
| Each move removes a small fixed amount | A short repeating pattern |
| n up to 2^31 | The answer must be a formula, not a full DP |

---

## 3. Understand the Problem

A position is winning if the player to move can reach a losing position for the opponent. A position is losing if every move leads to a winning position for the opponent. With 0 stones the player to move has already lost. From there we can label positions 1, 2, 3, 4 and so on, and a pattern appears.

> **Analogy: Counting to 21**
> 
> In the party game where players say 1 to 3 numbers in turn and whoever says 21 wins, the trick is to always land on multiples of 4 below the target. Nim Game is that trick in reverse: if the heap is already a multiple of 4, your friend can always keep it that way.

---

## 4. Understand with Examples

### Example: n = 4

Taking 1, 2 or 3 leaves 3, 2 or 1 stones, and the friend takes them all. You lose.

### Example: n = 5

Take 1 stone, leaving 4 for your friend, which is a losing position for them. You win.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: n = 1, 2, 3 are wins: take everything.  
>   
> Observation 2: n = 4 is a loss: every move leaves 1, 2 or 3 for the opponent.  
>   
> Observation 3: n = 5, 6, 7 are wins (move to 4), n = 8 is a loss, and the pattern repeats every 4.

So the losing positions are exactly the multiples of 4.

---

## 6. Brute Force Solution

Fill a table win[i] for i from 0 to n. win[0] is false. win[i] is true if some move of 1, 2 or 3 stones leads to a position j with win[j] false.

**python**

```python
def can_win_nim(n):
    win = [False] * (n + 1)
    for i in range(1, n + 1):
        win[i] = any(i - t >= 0 and not win[i - t] for t in (1, 2, 3))
    return win[n]
```

**java**

```java
class Solution {
    public boolean canWinNim(int n) {
        boolean[] win = new boolean[n + 1];
        for (int i = 1; i <= n; i++) {
            for (int t = 1; t <= 3 && t <= i; t++) {
                if (!win[i - t]) win[i] = true;
            }
        }
        return win[n];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool canWinNim(int n) {
        vector<bool> win(n + 1, false);
        for (int i = 1; i <= n; i++) {
            for (int t = 1; t <= 3 && t <= i; t++) {
                if (!win[i - t]) win[i] = true;
            }
        }
        return win[n];
    }
};
```

### Why the code is written this way

- win[0] = false: the player to move has no stones to take and has lost.
- A position is winning if any move reaches a losing position.
- The table is filled from small to large, so every needed value is ready.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n), far too much for n near 2^31.

**Limitation:** the table needs gigabytes of memory for the largest n. But it reveals a pattern: false, true, true, true, false, true, true, true, ...

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Prove the pattern. If n % 4 == 0, any move of t stones leaves n - t with n - t % 4 != 0, and the opponent can take 4 - t to return to a multiple of 4. Eventually the opponent leaves 0 stones for you. If n % 4 != 0, take n % 4 stones and you are the one handing over multiples of 4.

The first player wins exactly when n is not a multiple of 4.

---

## 9. Optimized Solution

### Dry run for n = 1 to 8

| n | Best move | Result |
|---|---|---|
| 1 | take 1 | win |
| 2 | take 2 | win |
| 3 | take 3 | win |
| 4 | any move leaves 1 to 3 | lose |
| 5 | take 1, leave 4 | win |
| 6 | take 2, leave 4 | win |
| 7 | take 3, leave 4 | win |
| 8 | any move leaves 5 to 7 | lose |

**python**

```python
def can_win_nim(n):
    return n % 4 != 0
```

**java**

```java
class Solution {
    public boolean canWinNim(int n) {
        return n % 4 != 0;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool canWinNim(int n) {
        return n % 4 != 0;
    }
};
```

### Why This Works

Multiples of 4 are losing positions: every move of 1 to 3 stones leaves a non multiple, and the opponent can answer with 4 - t stones to restore a multiple of 4, finally leaving 0. Every other n is winning because taking n % 4 stones hands the opponent a multiple of 4.

> **Time and Space Complexity**
> 
> **Time:** O(1).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Winning and losing DP | O(n) | O(n) | Use it to discover the pattern. |
| n % 4 rule | O(1) | O(1) | Recommended, with the proof. |

---

## 11. Key Takeaways

For impartial games, label small positions as winning or losing, look for a pattern, then prove it with a strategy that keeps the opponent in losing positions.

### Common Mistakes

- Trying a full DP or recursion for n up to 2^31.
- Stating n % 4 != 0 without explaining the mirror strategy.
- Mixing up who wins when the last stone is taken.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1, 2 or 3 | true, take all stones. |
| n = 4 | false. |
| n = 2^31 - 1 | 2147483647 % 4 = 3, so true. |

### Interview Tips

Show the small table first, then the strategy: "whatever they take, I take 4 minus that". This proof is what interviewers are looking for.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"players can remove 1 to m stones"**, think: the same argument gives losing positions at multiples of m + 1.

### Interview Follow-up Questions

- What if each move can remove 1 to m stones?
- What if there are several heaps (classic Nim with XOR)?
- What if the player who takes the last stone loses?

### Pattern Connections

- Stone Game (DP over game states).
- Divisor Game (parity based game).
- Can I Win (game states with bitmasks).

> **Complexity Summary**
> 
> The DP is linear in n and too large for the limits; the n % 4 rule is O(1).

---

## 12. Final Summary

- **Pattern:** game theory, winning and losing positions.
- **Losing:** multiples of 4.
- **Answer:** n % 4 != 0.
- **Time:** O(1).

---

# Practice in the code editor

## Problem

You are playing the following Nim Game with your friend:
- Initially, there is a heap of stones on the table.
- You and your friend will alternate taking turns, and you go first.
- On each turn, the person whose turn it is will remove 1 to 3 stones from the heap.
- The one who removes the last stone is the winner.

Given n, the number of stones in the heap, return true if you can win the game assuming both you and your friend play optimally, otherwise return false.

Input format: one line containing n.

Output format: print true if the first player wins, otherwise false.

## Examples

**Example 1**

```
Input:  n = 4
Output: false
```

These are the possible outcomes:
1. You remove 1 stone. Your friend removes 3 stones, including the last stone. Your friend wins.
2. You remove 2 stones. Your friend removes 2 stones, including the last stone. Your friend wins.
3. You remove 3 stones. Your friend removes the last stone. Your friend wins.
In all outcomes, your friend wins.
**Example 2**

```
Input:  n = 1
Output: true
```

You take the only stone and win.
**Example 3**

```
Input:  n = 2
Output: true
```

You take both stones and win.

## Constraints

- `1 <= n <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Work out small cases by hand: who wins for n = 1, 2, 3, 4, 5, ...?

</details>

<details><summary>Hint 2</summary>

If n is a multiple of 4, whatever you take, your friend can take the rest of a group of 4.

</details>

<details><summary>Hint 3</summary>

So you win exactly when n % 4 != 0.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
```

Expected output:

```
false
```
**Test 2**

Input:

```
1
```

Expected output:

```
true
```
**Test 3**

Input:

```
2
```

Expected output:

```
true
```

