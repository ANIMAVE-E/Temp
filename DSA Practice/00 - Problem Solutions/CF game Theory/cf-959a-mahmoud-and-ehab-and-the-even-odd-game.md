# Mahmoud and Ehab and the even-odd game

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: Game Theory, Math · Category: CF game Theory

> Decide the winner of a subtraction game where each player is limited to even or odd moves.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-959a-mahmoud-and-ehab-and-the-even-odd-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-959a-mahmoud-and-ehab-and-the-even-odd-game

## 1. Problem Statement

Mahmoud and Ehab play with a number n. Mahmoud moves first. On his turn a player must subtract a number a from the current value, where a is between 1 and the current value. Mahmoud must always subtract an even number, Ehab must always subtract an odd number. A player who cannot make a legal move loses. We need to find the winner for a given n.

![Mahmoud subtracts even numbers, Ehab subtracts odd numbers, turn by turn](../images/cf-959a-mahmoud-and-ehab-and-the-even-odd-game/1786229118962-285470255.png)

*Mahmoud subtracts even numbers, Ehab subtracts odd numbers, turn by turn*

| Field | Detail |
|---|---|
| Problem Summary | Decide the winner of a subtraction game where each player is restricted to even or odd moves. |
| Input | A single integer n. |
| Output | Print Mahmoud if Mahmoud wins, or Ehab if Ehab wins. |
| Constraints | n can be as large as one billion, so the answer must come from a formula, not a simulation. |
| Requirements | Both players must play optimally. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Game theory with a parity trick |
| Difficulty | Beginner |
| Tags | Game Theory, Math |
| Interview Focus | Noticing that an even n lets the first player finish in one move |

---

## 3. Understand the Problem

Mahmoud can only subtract even numbers, and Ehab can only subtract odd numbers. If n is even, Mahmoud has a very strong option: subtract the whole number n at once, since n itself is even. That leaves 0 for Ehab, who cannot subtract any odd number from 0.

If n is odd, Mahmoud cannot make n disappear in one move, because subtracting an even number from an odd number always leaves an odd number behind. Eventually the game reaches n = 1 on Mahmoud's turn, where the only possible subtraction is 1, which is odd and not allowed for him, so he loses.

> **A Simple Way to Picture This**
> 
> Think of a pile of n coins. One player may only remove an even number of coins at a time, the other only an odd number. If the pile starts even, the even-only player can just grab the entire pile in one move, since the whole pile is an even amount. If it starts odd, that player can never do that, and eventually gets stuck facing a pile of exactly 1 coin, which only an odd move can clear.

![Even starting piles favor Mahmoud, odd starting piles favor Ehab](../images/cf-959a-mahmoud-and-ehab-and-the-even-odd-game/1786229120513-703226983.png)

*Even starting piles favor Mahmoud, odd starting piles favor Ehab*

---

## 4. Understand with Examples

### Example 1: n = 1

n is odd. Mahmoud needs an even a between 1 and 1, but no even number exists in that range. He cannot move at all, so he loses immediately and Ehab wins.

![Mahmoud stuck with no legal even move when n = 1](../images/cf-959a-mahmoud-and-ehab-and-the-even-odd-game/1786229122050-163882865.png)

*Mahmoud stuck with no legal even move when n = 1*

### Example 2: n = 2

n is even. Mahmoud subtracts 2, the whole pile, leaving n = 0. Ehab now needs an odd a between 1 and 0, which does not exist, so he loses and Mahmoud wins.

![Mahmoud clearing the whole even pile in one move](../images/cf-959a-mahmoud-and-ehab-and-the-even-odd-game/1786229123668-534337199.png)

*Mahmoud clearing the whole even pile in one move*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Subtracting an even number from an even number leaves an even number, and subtracting an even number from an odd number leaves an odd number, so Mahmoud's moves never change whether the pile is odd or even by themselves in the way that matters here.  
>   
> Observation 2: If n is even, Mahmoud has the option of taking the entire pile in a single move since n is itself even, immediately ending the game in his favor.  
>   
> Observation 3: If n is odd, Mahmoud is forced to leave an odd number behind after every move he makes, and the game keeps shrinking until it reaches exactly 1 on his turn, where he has no legal even move.  
>   
> Observation 4: So the parity of the starting number alone decides the winner, no deeper search is required.

![Even n means Mahmoud wins in one move, odd n means he eventually gets stuck at 1](../images/cf-959a-mahmoud-and-ehab-and-the-even-odd-game/1786229125394-38696418.png)

*Even n means Mahmoud wins in one move, odd n means he eventually gets stuck at 1*

This turns the whole problem into a single parity check on n.

---

## 6. Brute Force Solution

Before trusting the shortcut, we can simulate the whole game as a recursive search over the current value and whose turn it is, trying every legal subtraction at each step.

### Step by step algorithm

- Write a recursive function taking the current value and whose turn it is.
- If it is Mahmoud's turn, list every even a from 2 up to the current value.
- If it is Ehab's turn, list every odd a from 1 up to the current value.
- If no legal a exists for the current player, that player loses.
- Otherwise the current player wins if any of the resulting recursive states is a win for them.
- Call the function with the starting n and Mahmoud to move, then report the winner.

![Trying every legal even or odd subtraction at each step](../images/cf-959a-mahmoud-and-ehab-and-the-even-odd-game/1786229127051-258165163.png)

*Trying every legal even or odd subtraction at each step*

**python**

```python
import sys
from functools import lru_cache

def solve(n):
    cap = min(n, 30)
    @lru_cache(maxsize=None)
    def mahmoud_wins(cur, turn):
        if turn == 0:
            moves = list(range(2, cur + 1, 2))
            if not moves:
                return False
            return any(mahmoud_wins(cur - a, 1) for a in moves)
        else:
            moves = list(range(1, cur + 1, 2))
            if not moves:
                return True
            return all(mahmoud_wins(cur - a, 0) for a in moves)
    return "Mahmoud" if mahmoud_wins(cap, 0) else "Ehab"

def main():
    n = int(sys.stdin.readline())
    print(solve(n))

if __name__ == "__main__":
    main()

```

**java**

```java
import java.util.*;

public class Main {
    static HashMap<String, Boolean> memo = new HashMap<>();

    static boolean mahmoudWins(int cur, int turn) {
        String key = cur + "_" + turn;
        if (memo.containsKey(key)) return memo.get(key);
        boolean result;
        if (turn == 0) {
            boolean any = false, found = false;
            for (int a = 2; a <= cur; a += 2) { found = true; any = any || mahmoudWins(cur - a, 1); }
            result = found && any;
        } else {
            boolean all = true, found = false;
            for (int a = 1; a <= cur; a += 2) { found = true; all = all && mahmoudWins(cur - a, 0); }
            result = found && all;
        }
        memo.put(key, result);
        return result;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int cap = Math.min(n, 30);
        System.out.println(mahmoudWins(cap, 0) ? "Mahmoud" : "Ehab");
    }
}

```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

map<pair<int,int>, bool> memo;

bool mahmoudWins(int cur, int turn) {
    auto key = make_pair(cur, turn);
    auto it = memo.find(key);
    if (it != memo.end()) return it->second;
    bool result;
    if (turn == 0) {
        bool any = false, found = false;
        for (int a = 2; a <= cur; a += 2) { found = true; any = any || mahmoudWins(cur - a, 1); }
        result = found && any;
    } else {
        bool all = true, found = false;
        for (int a = 1; a <= cur; a += 2) { found = true; all = all && mahmoudWins(cur - a, 0); }
        result = found && all;
    }
    memo[key] = result;
    return result;
}

int main() {
    int n;
    cin >> n;
    int cap = min(n, 30);
    cout << (mahmoudWins(cap, 0) ? "Mahmoud" : "Ehab") << "\n";
}

```

### Why the code is written this way

- The recursion applies the exact move restrictions given in the statement.
- The value is capped for this demo, since the real n can be up to one billion and the search would be far too slow otherwise.
- Memoization avoids repeated work across overlapping states.

---

## 7. Analyze the Brute Force

Each state depends on the current value and whose turn it is, and the value shrinks by at least 1 each move, so the search depth is bounded by n itself.

> **Time and Space Complexity**
> 
> Time and space are roughly O(n) states, each doing O(n) work to list legal moves in the worst case, which is far too slow for n up to one billion.

This confirms the pattern on small values, but it cannot run directly on the real constraints.

---

## 8. Optimize the Solution

The key insight is that only the parity of n matters. If n is even, Mahmoud removes the entire pile in one move and wins instantly. If n is odd, every move Mahmoud makes leaves an odd number behind, and the game eventually reaches 1 on his turn, where he has no even move.

- Check whether n is even or odd.
- If n is even, print Mahmoud.
- If n is odd, print Ehab.

---

## 9. Optimized Solution

### Dry run for the optimized approach

For n = 2, which is even, we print Mahmoud right away, matching the earlier simulation. For n = 1, which is odd, we print Ehab, again matching the simulation without exploring any moves.

### Why This Works

The brute force search always agrees with this rule because the entire game hinges on whether Mahmoud can clear the pile in one shot, which only happens when n starts even. Every other detail of the simulation was just replaying that same fact turn by turn.

![The final parity check](../images/cf-959a-mahmoud-and-ehab-and-the-even-odd-game/1786229129267-783537040.png)

*The final parity check*

### Code walkthrough

**python**

```python
import sys

def solve(n):
    return "Mahmoud" if n % 2 == 0 else "Ehab"

def main():
    n = int(sys.stdin.readline())
    print(solve(n))

if __name__ == "__main__":
    main()

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong();
        System.out.println(n % 2 == 0 ? "Mahmoud" : "Ehab");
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
    cout << (n % 2 == 0 ? "Mahmoud" : "Ehab") << "\n";
}

```

---

## 10. Further Optimization (If Possible)

There is nothing left to optimize. Checking the parity of a single number is already the fastest possible solution.

> **Nothing Left to Optimize**
> 
> A single modulo check per query cannot be made any faster, this is the natural end point for this problem.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force turn simulation | O(n) states in the worst case, too slow for the real limits | O(n) for the memo table | Good for explaining the idea only |
| Optimized parity check | O(1) | O(1) | This is the answer to give in an interview |

---

## 12. Key Takeaways

This problem is a clean example of how an asymmetric move restriction, one player only even and the other only odd, can be resolved with a single parity check instead of any simulation.

### Common Mistakes

- Trying to simulate the subtraction turn by turn for large n, which is far too slow.
- Forgetting that subtracting an even number from an odd number always leaves an odd number.
- Mixing up which player is restricted to even moves and which to odd moves.

### Edge Cases

| Edge Case | What Happens |
|---|---|
| n = 1, the smallest allowed value | Odd, so Mahmoud has no legal move and Ehab wins |
| n = 2, smallest even value | Mahmoud clears it in one move and wins |
| n at the largest allowed value, one billion | Only its parity matters for the answer |

### Interview Tips

Explain the one-move win for even n first, since that is the entire idea. The odd case follows immediately once that is clear.

> **If The Interviewer Says This, Think This**
> 
> If they ask what happens if both players were restricted to even moves only, think about how the parity argument would change, since neither player could ever finish an odd pile.

### Interview Follow up Questions

- What happens if Ehab moved first instead of Mahmoud?
- How would the answer change if the restriction was divisibility by 3 instead of parity?
- Can you prove that Mahmoud always leaves an odd remainder whenever n starts odd?

### Pattern Connections

- Subtraction games where the move set is restricted by a simple property like parity.
- Games that reduce to a base case, here n = 1, where one player is guaranteed to be stuck.
- Other classic Codeforces game theory problems solved with a single parity or modular check.

> **Complexity Summary**
> 
> Brute force simulation works only for small values and is too slow for the real constraints. The optimized parity check is constant time and space, and is the only practical solution here.

---

## 13. Final Summary

- Pattern: subtraction game decided by a parity check
- Core Idea: an even starting number lets Mahmoud clear it in one move and win instantly
- Time: O(1)
- Space: O(1)
- Most Important Observation: subtracting an even number never changes whether the remaining pile is odd or even
- Interview Difficulty: Easy
- Memory trick: even n means Mahmoud wins, odd n means Ehab wins

---

# Practice in the code editor

## Problem

Mahmoud and Ehab play a game called the even-odd game. Ehab chooses his favorite integer n and then they take turns, starting from Mahmoud. In each player's turn, he has to choose an integer a and subtract it from n such that:
- 1 <= a <= n, where n is the current value;
- if it is Mahmoud's turn, a has to be even, but if it is Ehab's turn, a has to be odd.

After the subtraction n becomes n - a and the other player moves. If the current player cannot choose any number satisfying the conditions, he loses.

Can you determine the winner if they both play optimally?

Notes:
- The value of n changes after every move, so the condition 1 <= a <= n always uses the current value.
- When n becomes 0, the player to move cannot choose any a and loses.

Input format:
The only line contains a single integer n, the initial number.

Output format:
Print Mahmoud if Mahmoud wins, or Ehab if Ehab wins.

## Examples

**Example 1**

```
Input:  n = 1
Output: Ehab
```

Mahmoud must subtract an even a with 1 <= a <= 1. No such a exists, so Mahmoud loses immediately and Ehab wins.
**Example 2**

```
Input:  n = 2
Output: Mahmoud
```

Mahmoud subtracts a = 2, so n becomes 0. Ehab must subtract an odd a with 1 <= a <= 0, which is impossible, so Ehab loses.
**Example 3**

```
Input:  n = 3
Output: Ehab
```

Mahmoud can only subtract 2, leaving 1. Ehab subtracts 1, leaving 0, and Mahmoud has no move, so Ehab wins.

## Constraints

- `1 <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Think about what happens when n is already even, is there a move that ends the game immediately?

</details>

<details><summary>Hint 2</summary>

If n is odd, subtracting an even number always leaves an odd number behind.

</details>

<details><summary>Hint 3</summary>

The whole answer comes down to a single check on whether n is even or odd.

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
    // Print "Mahmoud" if Mahmoud wins or "Ehab" if Ehab wins.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong();

        // Write your solution here.
        // Print "Mahmoud" if Mahmoud wins or "Ehab" if Ehab wins.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print "Mahmoud" if Mahmoud wins or "Ehab" if Ehab wins.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print "Mahmoud" if Mahmoud wins or "Ehab" if Ehab wins.

```

## Sample test cases

**Test 1**

Input:

```
1
```

Expected output:

```
Ehab
```
**Test 2**

Input:

```
2
```

Expected output:

```
Mahmoud
```

