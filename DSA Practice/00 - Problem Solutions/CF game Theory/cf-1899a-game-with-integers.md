# Game with Integers

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: Game Theory, Math, Number Theory · Category: CF game Theory

> Decide the winner of a short number changing game using a mod 3 trick.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1899a-game-with-integers  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1899a-game-with-integers

## 1. Problem Statement

Vanya and Vova play a game with an integer n. Vanya moves first. On a turn, a player adds 1 to the current number or subtracts 1 from it. If the number is divisible by 3 right after Vanya's move, Vanya wins on the spot. If 10 moves go by and Vanya never won, Vova wins. Both players play their best. We need to decide the winner for a given n.

![The turn order and the win condition for Vanya](../images/cf-1899a-game-with-integers/1786229086115-798015093.png)

*The turn order and the win condition for Vanya*

| Field | Detail |
|---|---|
| Problem Summary | Decide who wins a short back and forth game where only one player has a win condition. |
| Input | An integer t for the number of test cases, then t integers n. |
| Output | For each n, print First if Vanya wins or Second if Vova wins. |
| Constraints | t is at most 100 and n is at most 1000, so any per test case work is cheap. |
| Requirements | Both players must play optimally, so the answer must hold under best play from both sides. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Game theory with a parity or modular trick |
| Difficulty | Beginner |
| Tags | Game Theory, Math, Number Theory |
| Interview Focus | Spotting that only n mod 3 decides the outcome, not the actual value of n |

---

## 3. Understand the Problem

The number line is split into three groups by remainder when divided by 3: remainder 0, remainder 1, and remainder 2. A move of plus or minus 1 always shifts n to a neighboring remainder group.

If n is not a multiple of 3, one of the two moves lands exactly on a multiple of 3, so Vanya can win immediately on his very first move. If n already is a multiple of 3, Vanya is forced to step away from it, and then Vova can always step back onto a multiple of 3 on his own turn, which keeps handing Vanya the same forced situation every round.

> **A Simple Way to Picture This**
> 
> Think of three lily pads in a row labeled 0, 1, and 2, arranged in a circle. A frog can only hop to a neighboring pad each turn. If the frog starts one hop away from pad 0, it can jump straight there and win. If it starts on pad 0, it must hop off, and the other player can always hop it right back onto pad 0, so the frog never gets to land there on its own turn again.

![The three remainder groups mod 3 and how a move shifts between them](../images/cf-1899a-game-with-integers/1786229088662-964686448.png)

*The three remainder groups mod 3 and how a move shifts between them*

---

## 4. Understand with Examples

### Example 1: n = 3

n = 3 has remainder 0. Vanya must move to 2 or 4, neither of which is divisible by 3. Whatever he picks, Vova moves back to a multiple of 3. This keeps happening for all 10 moves, so Vanya never wins and Vova takes the game.

![Vanya forced away from a multiple of 3, Vova steering it back](../images/cf-1899a-game-with-integers/1786229091551-718426285.png)

*Vanya forced away from a multiple of 3, Vova steering it back*

### Example 2: n = 5

n = 5 has remainder 2. Vanya adds 1 to get 6, which is divisible by 3. He wins right away on move 1, so the answer is First.

![Vanya reaching a multiple of 3 in a single move](../images/cf-1899a-game-with-integers/1786229094346-136932820.png)

*Vanya reaching a multiple of 3 in a single move*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Only the remainder of n when divided by 3 matters, the exact size of n does not change the logic.  
>   
> Observation 2: If n mod 3 is 1 or 2, Vanya always has a move that lands exactly on a multiple of 3, so he wins on his first turn.  
>   
> Observation 3: If n mod 3 is 0, Vanya cannot win on his first move, and Vova can always undo Vanya's step by returning to a multiple of 3, repeating this until the 10 moves run out.  
>   
> Observation 4: Since 10 moves is an even number, the game always ends right after one of Vova's moves if Vanya never got his early win, confirming Vova takes it in that case.

![Deciding the winner from the remainder of n mod 3](../images/cf-1899a-game-with-integers/1786229097288-745357117.png)

*Deciding the winner from the remainder of n mod 3*

This means the whole problem collapses to a single check on n mod 3, with no need to simulate any moves at all.

---

## 6. Brute Force Solution

Before spotting the shortcut, we can solve this the honest way: simulate the game tree directly. Each state is described by the current number, how many moves are left, and whose turn it is. We try both possible moves at each step and combine the results the way each player would choose.

### Step by step algorithm

- Write a recursive function that takes the current number, the moves left, and whose turn it is.
- If moves left is 0, Vova has survived, so the function reports a loss for Vanya.
- On Vanya's turn, first check if either move lands on a multiple of 3, if so report a win right away.
- If not, recurse into both resulting states with Vova to move, and report a win if either recursive call reports a win, since Vanya picks the best option for himself.
- On Vova's turn, recurse into both resulting states with Vanya to move next, and report a win for Vanya only if both recursive calls report a win for Vanya, since Vova picks the option that avoids that.
- Call this function with the starting number, 10 moves left, and Vanya to move, then print First or Second based on the result.

![The recursive game tree explored by the brute force approach](../images/cf-1899a-game-with-integers/1786229099838-331495948.png)

*The recursive game tree explored by the brute force approach*

**python**

```python
import sys
from functools import lru_cache

def solve(n):
    @lru_cache(maxsize=None)
    def vanya_wins(cur, moves_left, is_vanya_turn):
        if moves_left == 0:
            return False
        if is_vanya_turn:
            for d in (-1, 1):
                if (cur + d) % 3 == 0:
                    return True
            return any(vanya_wins(cur + d, moves_left - 1, False) for d in (-1, 1))
        else:
            return all(vanya_wins(cur + d, moves_left - 1, True) for d in (-1, 1))
    return "First" if vanya_wins(n, 10, True) else "Second"

def main():
    data = sys.stdin.read().split()
    t = int(data[0])
    out = []
    for i in range(1, t + 1):
        out.append(solve(int(data[i])))
    print("\n".join(out))

if __name__ == "__main__":
    main()

```

**java**

```java
import java.util.*;

public class Main {
    static HashMap<String, Boolean> memo = new HashMap<>();

    static boolean vanyaWins(int cur, int movesLeft, boolean isVanyaTurn) {
        if (movesLeft == 0) return false;
        String key = cur + "_" + movesLeft + "_" + isVanyaTurn;
        if (memo.containsKey(key)) return memo.get(key);
        boolean result;
        if (isVanyaTurn) {
            if ((cur - 1) % 3 == 0 || (cur + 1) % 3 == 0) {
                result = true;
            } else {
                result = vanyaWins(cur - 1, movesLeft - 1, false) || vanyaWins(cur + 1, movesLeft - 1, false);
            }
        } else {
            result = vanyaWins(cur - 1, movesLeft - 1, true) && vanyaWins(cur + 1, movesLeft - 1, true);
        }
        memo.put(key, result);
        return result;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            memo.clear();
            sb.append(vanyaWins(n, 10, true) ? "First" : "Second").append("\n");
        }
        System.out.print(sb);
    }
}

```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

map<tuple<int,int,bool>, bool> memo;

bool vanyaWins(int cur, int movesLeft, bool isVanyaTurn) {
    if (movesLeft == 0) return false;
    auto key = make_tuple(cur, movesLeft, isVanyaTurn);
    auto it = memo.find(key);
    if (it != memo.end()) return it->second;
    bool result;
    if (isVanyaTurn) {
        if ((cur - 1) % 3 == 0 || (cur + 1) % 3 == 0) {
            result = true;
        } else {
            result = vanyaWins(cur - 1, movesLeft - 1, false) || vanyaWins(cur + 1, movesLeft - 1, false);
        }
    } else {
        result = vanyaWins(cur - 1, movesLeft - 1, true) && vanyaWins(cur + 1, movesLeft - 1, true);
    }
    memo[key] = result;
    return result;
}

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        memo.clear();
        cout << (vanyaWins(n, 10, true) ? "First" : "Second") << "\n";
    }
}

```

### Why the code is written this way

- The recursion mirrors the rules exactly, so it is easy to trust as a correctness check.
- Memoization on the state avoids repeated work across overlapping branches.
- It generalizes to variants of the rules, such as a different move limit or a different divisor, without any new insight.

---

## 7. Analyze the Brute Force

Each test case explores a bounded game tree, since the move count is capped at 10 and each state depends only on the current number, moves left, and whose turn it is.

> **Time and Space Complexity**
> 
> Time is O(states) per test case, where states is bounded by the 10 move limit times a small range of reachable numbers, so it stays small in practice. Space is used for the memo table across those same states.

This is fast enough here because the move limit is fixed at 10, but it still does real work simulating turns instead of reading the answer off directly.

---

## 8. Optimize the Solution

The key insight is that the recursion always boils down to one fact: can Vanya reach a multiple of 3 in a single step? That is only possible when n is not already a multiple of 3. When it is, Vova can always steer back to a multiple of 3, and this repeats until the moves run out.

- Compute n mod 3.
- If the remainder is not 0, Vanya can win in one move, so print First.
- If the remainder is 0, Vanya can never land on a multiple of 3 on his own turn, so print Second.

---

## 9. Optimized Solution

### Dry run for the optimized approach

For n = 5, remainder is 2, which is not 0, so we print First immediately, matching the earlier simulation. For n = 3, remainder is 0, so we print Second, again matching the simulation, but this time without exploring any game tree.

### Why This Works

The brute force simulation always agrees with this rule because the only thing that changes the outcome is whether Vanya starts on a multiple of 3 or not. Everything else in the recursion, the memo table, the alternating turns, was just a slow way of rediscovering that same fact.

![The final O(1) check per test case](../images/cf-1899a-game-with-integers/1786229102676-275477552.png)

*The final O(1) check per test case*

### Code walkthrough

**python**

```python
import sys

def solve(n):
    return "First" if n % 3 != 0 else "Second"

def main():
    data = sys.stdin.read().split()
    t = int(data[0])
    out = [solve(int(data[i])) for i in range(1, t + 1)]
    print("\n".join(out))

if __name__ == "__main__":
    main()

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            sb.append(n % 3 != 0 ? "First" : "Second").append("\n");
        }
        System.out.print(sb);
    }
}

```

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
        cout << (n % 3 != 0 ? "First" : "Second") << "\n";
    }
}

```

---

## 10. Further Optimization (If Possible)

There is not much left to squeeze here. The check is already a single modulo operation per test case, which is as fast as this problem can get.

> **Nothing Left to Optimize**
> 
> Once a problem reduces to a constant time formula per test case, further optimization only matters if the number of test cases itself grows far beyond what is given here.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force game tree | O(2^10) per test case in the worst case before memoization | O(states) for the memo table | Mention it to show you understand the rules, then move to the formula |
| Optimized mod 3 check | O(1) per test case | O(1) | This is what you should lead with in an interview |

---

## 12. Key Takeaways

This problem is a good example of a game where simulating the moves is unnecessary once you notice the structure. Many game theory problems reduce to a small parity or modular observation like this one.

### Common Mistakes

- Forgetting that the win check only happens after Vanya's move, not after Vova's move.
- Assuming the 10 move cap changes the answer, when in practice Vanya either wins on move 1 or never wins at all.
- Overcomplicating the solution with a full simulation when a single modulo check is enough.

### Edge Cases

| Edge Case | What Happens |
|---|---|
| n is already a multiple of 3 | Vanya is forced away and Vova wins |
| n = 1, the smallest allowed value | 1 mod 3 is 1, so Vanya wins in one move |
| n = 1000, the largest allowed value | 1000 mod 3 is 1, so Vanya wins in one move |

### Interview Tips

Start by explaining the forced move structure in plain words before jumping to code. Interviewers want to see that you understand why the modulo check works, not just that you memorized it.

> **If The Interviewer Says This, Think This**
> 
> If they say the move limit changes to a different even number, think about whether that changes anything. It does not, because Vanya either wins on move 1 or Vova can always return to a multiple of 3 forever.

### Interview Follow up Questions

- What changes if the win condition were divisibility by 4 instead of 3?
- What if Vova also had a winning condition on his own move?
- How would you prove Vova's strategy of always returning to a multiple of 3 is always available?

### Pattern Connections

- Nim and other games where the winner is decided by a simple invariant rather than a full simulation.
- Parity arguments that show up in turn based games.
- Modular arithmetic tricks used across many number theory problems.

> **Complexity Summary**
> 
> Brute force explores the game tree with memoization in bounded time. The optimized solution is a single modulo check per test case, which is strictly better and also simpler to reason about.

---

## 13. Final Summary

- Pattern: game theory reduced to a modular invariant
- Core Idea: Vanya wins immediately unless n is already a multiple of 3
- Time: O(1) per test case for the optimized solution
- Space: O(1)
- Most Important Observation: only n mod 3 decides the winner, the actual value of n never matters beyond that
- Interview Difficulty: Easy
- Memory trick: not a multiple of 3 means First wins on the spot

---

# Practice in the code editor

## Problem

Vanya and Vova are playing a game. The players are given an integer n. On their turn, a player can add 1 to the current integer or subtract 1 from it. The players take turns, and Vanya starts.

If after Vanya's move the integer is divisible by 3, then he wins. If 10 moves have passed and Vanya has not won, then Vova wins. The 10 moves are counted together for both players, so Vanya makes moves 1, 3, 5, 7 and 9 and Vova makes moves 2, 4, 6, 8 and 10.

Write a program that, based on the integer n, determines who will win if both players play optimally.

Only Vanya's moves can win the game; reaching a multiple of 3 after one of Vova's moves does not end it.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one integer n, the starting integer.

Output format: For each test case print one line: First if Vanya wins, or Second if Vova wins, written exactly with this capitalization.

## Examples

**Example 1**

```
Input:  t = 6, n values = [1, 3, 5, 100, 999, 1000]
Output: First
Second
First
First
Second
First
```

n = 1: Vanya subtracts 1 and gets 0, which is divisible by 3, so he wins: First.
n = 3: whatever Vanya does he gets 2 or 4, and Vova can always move back to 3, so Vanya never lands on a multiple of 3 within 10 moves: Second.
n = 5: Vanya adds 1 to get 6: First.
n = 100: Vanya subtracts 1 to get 99, a multiple of 3: First.
n = 999 is divisible by 3, so like n = 3 it is a loss for Vanya: Second.
n = 1000: Vanya subtracts 1 to get 999: First.
**Example 2**

```
Input:  n = 6
Output: Second
```

6 is divisible by 3. Vanya must move to 5 or 7, and Vova answers by moving back to 6 every time, so Vanya never wins and Vova wins after 10 moves: Second.
**Example 3**

```
Input:  n = 2
Output: First
```

Vanya adds 1 and gets 3, which is divisible by 3, so he wins immediately: First.

## Constraints

- `1 <= t <= 100`
- `1 <= n <= 1000`

## Hints

<details><summary>Hint 1</summary>

Only the remainder of n when divided by 3 matters for the outcome.

</details>

<details><summary>Hint 2</summary>

If n is not a multiple of 3, Vanya can always make one move to land exactly on a multiple of 3.

</details>

<details><summary>Hint 3</summary>

If n is already a multiple of 3, Vanya cannot win on his first move, and Vova can keep returning to a multiple of 3 forever.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // For each n, print "First" if Vanya wins or "Second" if Vova wins.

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

        // Write your solution here.
        // For each n, print "First" if Vanya wins or "Second" if Vova wins.
    }
}

```

**python**

```python
def main():
    t = int(input())

    # Write your solution here.
    # For each n, print "First" if Vanya wins or "Second" if Vova wins.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(data[0]);

// Write your solution here.
// For each n, print "First" if Vanya wins or "Second" if Vova wins.

```

## Sample test cases

**Test 1**

Input:

```
6
1
3
5
100
999
1000
```

Expected output:

```
First
Second
First
First
Second
First
```

