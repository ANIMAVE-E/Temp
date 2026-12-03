# Divisor Game

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: dynamic programming, game theory · Category: Dynamic Programming

> Brute force to optimized: unmemoized recursive game tree exploration versus a bottom-up game-theory DP array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/divisor-game  
Code editor: https://algorithmxlr8.io/solve-dsa/divisor-game

## 1. Problem Statement

**Problem Summary:** Alice and Bob take turns, Alice starting first, with a number n on a whiteboard. On each turn, the current player replaces n with n minus x, where x is any number such that 1 <= x < n and n is divisible by x. Whoever cannot make a move (reaches 0) loses. Return true if Alice wins the game with optimal play.

![](../images/divisor-game/1785433039800-35387487.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n |
| Output | true if the first player wins with optimal play |
| Key Insight | A position i is a WIN if some legal move leads to a position the opponent LOSES from |
| Constraints | 1 <= n <= 1000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Two players alternate optimal moves, determine who wins" | A classic game-theory DP: a position is winning if it can move to ANY losing position for the opponent |

---

## 3. Understand the Problem

Define win(i) as true if the player ABOUT TO MOVE, facing the number i, wins with optimal play. win(i) is true exactly when SOME legal move (subtracting a proper divisor x of i) leads to a position i-x where win(i-x) is FALSE (the opponent, facing i-x, loses). win(1) is false, since a player facing 1 has no legal move (no proper divisor of 1 less than 1 exists) and immediately loses.

> **Analogy: A Token Game Where Landing Your Opponent on a Losing Square Wins**
> 
> Picture a game where a token sits on square i, and a move slides it back by any proper divisor of i. A square is winning if some available move slides the token to a square that is LOSING for whoever moves next from there.

![](../images/divisor-game/1785433041890-345026805.png)

*win(i) is true if any divisor move leads to a losing position for the opponent*

---

## 4. Understand with Examples

### Example: n = 2

Alice wins = true (Alice subtracts 1, leaving Bob facing 1, a losing position for Bob).

### Example: n = 3

Alice wins = false (Alice can only subtract 1, leaving Bob facing 2, which is a WINNING position for Bob, so Alice loses).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A player facing 1 has no legal move (no proper divisor of 1 exists), so win(1) is false, a loss for whoever faces it.  
>   
> Observation 2: For i greater than 1, win(i) is true if there EXISTS at least one proper divisor x of i such that win(i-x) is false, meaning the opponent, facing i-x, would lose.  
>   
> Observation 3: If NO such move exists (every legal move leads to a position where the opponent WINS), then win(i) is false, since every choice the current player makes hands the opponent a winning position.  
>   
> Observation 4: Filling win(i) bottom-up from i=2 to n, checking all divisors of i each time, correctly builds up the answer using only smaller, already-computed positions.

This leads to a bottom-up DP array win, where win(i) is true if any divisor move leads to a position where win is false.

---

## 6. Brute Force Solution

Recursively try every possible divisor move from n, exploring every branch of the game tree without memoization.

**python**

```python
def divisor_game_brute(n):
    if n == 1:
        return False
    for x in range(1, n):
        if n % x == 0 and not divisor_game_brute(n - x):     # try EVERY divisor move
            return True
    return False
```

**java**

```java
// Conceptually: recursively try every divisor move from n, exploring
// every branch of the game tree without memoization. Correct, but
// recomputes the same smaller positions repeatedly across branches,
// costing exponential time.
```

### Why the code is written this way

- Trying every divisor move recursively directly implements the game-theory definition.
- This recomputes the same smaller positions repeatedly across different branches, costing exponential time; a bottom-up DP array computes each position exactly once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential without memoization, since positions are revisited across many branches.  
> **Space:** O(n) recursion depth.

**Limitation:** a bottom-up DP array fills win(i) for every i from 2 to n exactly once, reusing already-computed smaller positions.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a boolean dp array of size n+1, with dp[1] = false. For i from 2 to n, check every x from 1 to i-1 where i is divisible by x; if dp[i-x] is false for ANY such x, set dp[i] = true and stop checking further divisors for this i. Return dp[n].

Use a bottom-up DP array, checking every divisor move for each position against already-computed smaller positions.

---

## 9. Optimized Solution

### Dry run for n = 2 and n = 3

| i | dp[i] | Reasoning |
|---|---|---|
| 1 | false | no legal move, immediate loss |
| 2 | true | subtract 1, leaving dp[1]=false for the opponent |
| 3 | false | only move is subtract 1, leaving dp[2]=true for the opponent, no winning move available |

**python**

```python
def divisor_game(n):
    dp = [False] * (n + 1)
    for i in range(2, n + 1):
        for x in range(1, i):
            if i % x == 0 and not dp[i - x]:                  # a move leading to an opponent LOSS
                dp[i] = True
                break
    return dp[n]
```

**java**

```java
public class Main {
    static boolean divisorGame(int n) {
        boolean[] dp = new boolean[n + 1];
        for (int i = 2; i <= n; i++) {
            for (int x = 1; x < i; x++) {
                if (i % x == 0 && !dp[i - x]) {                       // a move leading to an opponent LOSS
                    dp[i] = true;
                    break;
                }
            }
        }
        return dp[n];
    }
}
```

**cpp**

```cpp
bool divisorGame(int n) {
    vector<bool> dp(n + 1, false);
    for (int i = 2; i <= n; i++) {
        for (int x = 1; x < i; x++) {
            if (i % x == 0 && !dp[i - x]) {                           // a move leading to an opponent LOSS
                dp[i] = true;
                break;
            }
        }
    }
    return dp[n];
}
```

### Why This Works

Since win(i) is defined entirely in terms of smaller positions (i-x for divisors x of i), filling the dp array bottom-up from the smallest positions upward guarantees every value dp[i] needs is already correctly computed by the time it is checked, correctly implementing the game-theory definition of a winning position as one with at least one move to a losing position for the opponent.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), checking up to n divisors for each of n positions.  
> **Space:** O(n) for the dp array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive, try every move, no memoization | Exponential | O(n) recursion depth | Correct, but far too slow. |
| Bottom-up DP array | O(n squared) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Divisor Game is a foundational game-theory DP problem: a position wins exactly when some move leads to a losing position for the opponent, computed bottom-up.

### Common Mistakes

- Confusing "the current player wins" with "the position they move TO is winning" (it is the OPPOSITE, a losing position for the opponent is what makes the current move good).
- Forgetting the base case dp[1] = false, since 1 has no proper divisor to subtract.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | Alice immediately loses (no legal move). |
| n is even | Alice always wins (a well-known mathematical pattern, though the DP finds this without needing to know it in advance). |

### Interview Tips

Explicitly stating "a position is winning if it can move to a losing position for the opponent" is the universal game-theory DP definition, applicable well beyond just this specific problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"two players alternate optimal moves, who wins"**, think: DP where a position wins if any move leads to a losing position for the opponent.

### Interview Follow-up Questions

- Can you prove the mathematical shortcut that Alice wins if and only if n is even, without running the DP at all?

### Pattern Connections

- Stone Game and Nim Game, other classic game-theory DP problems using this same "win if any move leads to an opponent loss" structure.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs exponential time; the bottom-up DP array costs O(n squared), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** game-theory dynamic programming, where a position wins if any move leads to a losing position for the opponent.
- **Core Idea:** dp[i] is true if some divisor move x leaves dp[i-x] false.
- **Time:** exponential for the brute force, O(n squared) for the DP approach.
- **Space:** O(n) recursion depth for the brute force, O(n) for the DP approach.
- **Most Important Observation:** a winning position needs only ONE move to a losing position for the opponent, not all moves.
- **Interview Difficulty:** a foundational, easy to medium game-theory DP problem.
- **One line memory trick:** win if any move leaves the opponent losing.

---

# Practice in the code editor

## Problem

Alice and Bob take turns playing a game, with Alice starting first.

Initially, there is a number n on the chalkboard. On each player's turn, that player makes a move consisting of:
- Choosing any x with 0 < x < n and n % x == 0.
- Replacing the number n on the chalkboard with n - x.

Also, if a player cannot make a move, they lose the game. A player cannot move exactly when the number on the board is 1, because no x satisfies 0 < x < 1.

Return true if and only if Alice wins the game, assuming both players play optimally.

Input format: a single line with the integer n.

Output format: print true if Alice wins, otherwise print false.

## Examples

**Example 1**

```
Input:  n = 2
Output: true
```

Alice chooses x = 1 and the board becomes 1. Bob has no move, so Alice wins.
**Example 2**

```
Input:  n = 3
Output: false
```

Alice's only choice is x = 1, leaving 2. Bob chooses 1, leaving 1, and now Alice has no move, so she loses.

## Constraints

- `1 <= n <= 1000`

## Hints

<details><summary>Hint 1</summary>

dp[1] is false, no legal move exists.

</details>

<details><summary>Hint 2</summary>

dp[i] is true if some divisor move x leaves dp[i-x] false.

</details>

<details><summary>Hint 3</summary>

Build the dp array bottom-up from 2 to n.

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
2
```

Expected output:

```
true
```

