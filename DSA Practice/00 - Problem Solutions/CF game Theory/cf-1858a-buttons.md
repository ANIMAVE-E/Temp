# Buttons

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: Game Theory, Math, Combinatorics · Category: CF game Theory

> Decide the winner of a turn based button pressing game with private and shared piles.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1858a-buttons  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1858a-buttons

## 1. Problem Statement

Anna and Katie take turns pressing buttons in a lab. There are a buttons only Anna can press, b buttons only Katie can press, and c buttons either of them can press. Anna goes first. Whoever cannot press a button on her turn loses. Both play their best, and we must decide the winner for given a, b, and c.

![The three piles of buttons and the turn order](../images/cf-1858a-buttons/1786229105344-546935735.png)

*The three piles of buttons and the turn order*

| Field | Detail |
|---|---|
| Problem Summary | Decide the winner of a turn based button pressing game with private and shared buttons. |
| Input | An integer t for the number of test cases, then t lines each with three integers a, b, c. |
| Output | For each test case, print First if Anna wins or Second if Katie wins. |
| Constraints | a, b, c are each at least 1 and can be as large as one billion, so the answer must be computed without simulating turns. |
| Requirements | Both players must play optimally, so the answer must hold under best play from both sides. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Game theory with a comparison and a parity check |
| Difficulty | Beginner |
| Tags | Game Theory, Math, Combinatorics |
| Interview Focus | Recognizing that private buttons decide the game unless the private piles are tied |

---

## 3. Understand the Problem

Each player has a pile of buttons only they can press, and there is a shared pile either of them can press. A player only loses when both their own pile and the shared pile are empty on their turn.

Pressing your own button never helps or hurts the opponent directly, it just uses up your own supply. Pressing a shared button removes an option from the opponent too. This tug of war over the shared pile is what decides close cases.

> **A Simple Way to Picture This**
> 
> Picture two people eating from their own private snack bowls plus one shared bowl in the middle. Whoever runs out of food to eat on their turn, counting both their own bowl and the shared one, loses. If your private bowl is bigger than theirs, you can always outlast them just from your own supply.

![Private piles feed into who survives longer, the shared pile is the tiebreaker](../images/cf-1858a-buttons/1786229107536-182743056.png)

*Private piles feed into who survives longer, the shared pile is the tiebreaker*

---

## 4. Understand with Examples

### Example 1: a = 1, b = 1, c = 1

Anna and Katie each have one private button and there is one shared button. Anna takes the shared one first, then Katie uses her private button, then Anna uses her private button, and Katie has nothing left. Anna wins.

![Anna taking the shared button first to win the tied case](../images/cf-1858a-buttons/1786229109719-678835548.png)

*Anna taking the shared button first to win the tied case*

### Example 2: a = 2, b = 2, c = 8

The private piles are tied at 2 each, and the shared pile has 8 buttons, an even number. With equal private piles and an even shared pile, the players end up splitting the shared pile evenly, and Anna, who moves first, is the one who runs out of moves first. Katie wins.

![A tied private pile count with an even shared pile favors Katie](../images/cf-1858a-buttons/1786229111360-228775638.png)

*A tied private pile count with an even shared pile favors Katie*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: If Anna has strictly more private buttons than Katie, she can always outlast Katie using her own supply alone, so she wins regardless of the shared pile.  
>   
> Observation 2: By the same logic, if Katie has strictly more private buttons than Anna, Katie wins regardless of the shared pile.  
>   
> Observation 3: When the private piles are exactly equal, the shared pile becomes the deciding factor, since both players will eventually run out of private buttons at the same pace.  
>   
> Observation 4: With equal private piles, the shared pile is fought over turn by turn, and whether its size is odd or even determines who runs out of moves first.

![Comparing a and b first, then falling back to the parity of c](../images/cf-1858a-buttons/1786229113044-206664281.png)

*Comparing a and b first, then falling back to the parity of c*

This reduces the whole problem to comparing a and b, and only checking c when there is a tie.

---

## 6. Brute Force Solution

Before trusting the shortcut, we can simulate the game directly as a state search over the three pile sizes and whose turn it is, trying every legal move at each step.

### Step by step algorithm

- Write a recursive function taking the remaining a, b, c and whose turn it is.
- On Anna's turn, if she has no private button and no shared button left, she loses immediately.
- Otherwise try every legal move for Anna, pressing a private button if available or a shared button if available, and recurse into Katie's turn.
- Anna wins from this state if any of her legal moves leads to a state where she is later reported as the winner.
- Do the same for Katie's turn, swapping the roles, and combine results the same way.
- Call the function with the starting a, b, c and Anna to move, then print First or Second based on the result.

![Exploring every legal sequence of button presses](../images/cf-1858a-buttons/1786229114666-894012164.png)

*Exploring every legal sequence of button presses*

**python**

```python
import sys
from functools import lru_cache

def solve(a, b, c):
    @lru_cache(maxsize=None)
    def anna_wins(pa, pb, pc, turn):
        if turn == 0:
            moves = []
            if pa > 0:
                moves.append((pa - 1, pb, pc))
            if pc > 0:
                moves.append((pa, pb, pc - 1))
            if not moves:
                return False
            return any(anna_wins(na, nb, nc, 1) for na, nb, nc in moves)
        else:
            moves = []
            if pb > 0:
                moves.append((pa, pb - 1, pc))
            if pc > 0:
                moves.append((pa, pb, pc - 1))
            if not moves:
                return True
            return all(anna_wins(na, nb, nc, 0) for na, nb, nc in moves)
    # cap the piles for the brute force demo since it explores every sequence
    cap = 6
    result = anna_wins(min(pa := a, cap), min(pb := b, cap), min(pc := c, cap), 0)
    return "First" if result else "Second"

def main():
    data = sys.stdin.read().split()
    t = int(data[0])
    idx = 1
    out = []
    for _ in range(t):
        a, b, c = int(data[idx]), int(data[idx + 1]), int(data[idx + 2])
        idx += 3
        out.append(solve(a, b, c))
    print("\n".join(out))

if __name__ == "__main__":
    main()

```

**java**

```java
import java.util.*;

public class Main {
    static HashMap<String, Boolean> memo = new HashMap<>();

    static boolean annaWins(int a, int b, int c, int turn) {
        String key = a + "_" + b + "_" + c + "_" + turn;
        if (memo.containsKey(key)) return memo.get(key);
        boolean result;
        if (turn == 0) {
            boolean any = false;
            boolean found = false;
            if (a > 0) { found = true; any = any || annaWins(a - 1, b, c, 1); }
            if (c > 0) { found = true; any = any || annaWins(a, b, c - 1, 1); }
            result = found && any;
        } else {
            boolean all = true;
            boolean found = false;
            if (b > 0) { found = true; all = all && annaWins(a, b - 1, c, 0); }
            if (c > 0) { found = true; all = all && annaWins(a, b, c - 1, 0); }
            result = !found || all;
        }
        memo.put(key, result);
        return result;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        int cap = 6;
        while (t-- > 0) {
            int a = Math.min(sc.nextInt(), cap);
            int b = Math.min(sc.nextInt(), cap);
            int c = Math.min(sc.nextInt(), cap);
            memo.clear();
            sb.append(annaWins(a, b, c, 0) ? "First" : "Second").append("\n");
        }
        System.out.print(sb);
    }
}

```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

map<tuple<int,int,int,int>, bool> memo;

bool annaWins(int a, int b, int c, int turn) {
    auto key = make_tuple(a, b, c, turn);
    auto it = memo.find(key);
    if (it != memo.end()) return it->second;
    bool result;
    if (turn == 0) {
        bool found = false, any = false;
        if (a > 0) { found = true; any = any || annaWins(a - 1, b, c, 1); }
        if (c > 0) { found = true; any = any || annaWins(a, b, c - 1, 1); }
        result = found && any;
    } else {
        bool found = false, all = true;
        if (b > 0) { found = true; all = all && annaWins(a, b - 1, c, 0); }
        if (c > 0) { found = true; all = all && annaWins(a, b, c - 1, 0); }
        result = !found || all;
    }
    memo[key] = result;
    return result;
}

int main() {
    int t;
    cin >> t;
    int cap = 6;
    while (t--) {
        long long a, b, c;
        cin >> a >> b >> c;
        int pa = min(a, (long long)cap), pb = min(b, (long long)cap), pc = min(c, (long long)cap);
        memo.clear();
        cout << (annaWins(pa, pb, pc, 0) ? "First" : "Second") << "\n";
    }
}

```

### Why the code is written this way

- The recursion follows the exact rules, so it doubles as a sanity check for the shortcut.
- Piles are capped in this demo version because the real constraints allow piles up to one billion, which the search cannot handle directly.
- Memoization avoids repeated work across the overlapping states within the capped range.

---

## 7. Analyze the Brute Force

The search explores a state for every combination of remaining pile sizes and whose turn it is, which grows very quickly as the piles grow.

> **Time and Space Complexity**
> 
> Time and space are both roughly O(a times b times c) in the worst case before memoization limits repeated states, which is completely impractical for piles up to one billion.

This approach only works for small piles, which is why it is shown here as a correctness check rather than the real submission.

---

## 8. Optimize the Solution

The key insight is that private buttons are a pure resource, pressing your own button never affects the opponent. Whoever has more private buttons can always outlast the other using private buttons alone. The shared pile only matters when the private piles are exactly tied, and in that case the parity of the shared pile decides who runs out first.

- Compare a and b directly.
- If a is greater than b, Anna wins no matter what c is.
- If b is greater than a, Katie wins no matter what c is.
- If a equals b, check whether c is odd or even, odd means Anna wins and even means Katie wins.

---

## 9. Optimized Solution

### Dry run for the optimized approach

For a = 9, b = 3, c = 3, a is greater than b, so we print First right away without even looking at c, matching the earlier simulation. For a = 2, b = 2, c = 8, the piles are tied and c is even, so we print Second.

### Why This Works

The brute force search always agrees with this rule because pressing a private button never changes the opponent's situation, only the size of the tied private piles and the shared pile actually decide the outcome. Everything else in the simulation was just replaying that same fact turn by turn.

![The final comparison and parity check](../images/cf-1858a-buttons/1786229116348-853090841.png)

*The final comparison and parity check*

### Code walkthrough

**python**

```python
import sys

def solve(a, b, c):
    if a > b:
        return "First"
    if a < b:
        return "Second"
    return "First" if c % 2 == 1 else "Second"

def main():
    data = sys.stdin.read().split()
    t = int(data[0])
    idx = 1
    out = []
    for _ in range(t):
        a, b, c = int(data[idx]), int(data[idx + 1]), int(data[idx + 2])
        idx += 3
        out.append(solve(a, b, c))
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
            long a = sc.nextLong();
            long b = sc.nextLong();
            long c = sc.nextLong();
            if (a > b) sb.append("First\n");
            else if (a < b) sb.append("Second\n");
            else sb.append(c % 2 == 1 ? "First\n" : "Second\n");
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
        long long a, b, c;
        cin >> a >> b >> c;
        if (a > b) cout << "First\n";
        else if (a < b) cout << "Second\n";
        else cout << (c % 2 == 1 ? "First" : "Second") << "\n";
    }
}

```

---

## 10. Further Optimization (If Possible)

There is nothing left to optimize here. The comparison and the parity check are both constant time operations per test case.

> **Nothing Left to Optimize**
> 
> Once a game theory problem reduces to comparing two numbers and checking parity, that is already the simplest form the solution can take.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force game search | O(a times b times c) in the worst case, only usable for tiny piles | O(a times b times c) for the memo table | Useful to explain the idea, never to submit |
| Optimized comparison and parity check | O(1) per test case | O(1) | This is the answer to lead with |

---

## 12. Key Takeaways

This problem shows how a seemingly complex turn based game can collapse into a simple comparison once you separate the resources that only help one player from the resource both players fight over.

### Common Mistakes

- Trying to simulate the actual button presses for large values of a, b, and c, which is far too slow.
- Forgetting to check the parity of c when the private piles are exactly tied.
- Assuming the shared pile always matters, when in fact it is irrelevant unless the private piles are equal.

### Edge Cases

| Edge Case | What Happens |
|---|---|
| a and b both equal to 1, c equal to 1 | Private piles tied, c is odd, Anna wins |
| a much larger than b | Anna wins regardless of c |
| a equal to b with c at its largest allowed even value | Katie wins since c is even |

### Interview Tips

Explain why pressing a private button never affects the opponent before jumping to the formula. That reasoning is what shows real understanding of the game.

> **If The Interviewer Says This, Think This**
> 
> If they ask what happens with more than two players or more than one shared pile, think about whether the same separation between private and shared resources still applies, and how the parity argument would need to change.

### Interview Follow up Questions

- How would the answer change if pressing a shared button also removed one button from the opponent's private pile?
- What if there were two separate shared piles instead of one?
- Can you prove that pressing your own private button is never a mistake compared to pressing a shared one, when your pile is strictly larger?

### Pattern Connections

- Games decided by comparing resource counts rather than simulating turns.
- Parity arguments similar to the ones used in Nim-like games.
- Greedy tie breaking rules that show up across many competitive game theory problems.

> **Complexity Summary**
> 
> Brute force search over the piles is only feasible for tiny inputs. The optimized comparison and parity check runs in constant time and space per test case, which is required given piles up to one billion.

---

## 13. Final Summary

- Pattern: game theory decided by a resource comparison and a parity tiebreaker
- Core Idea: whoever has more private buttons wins outright, ties are broken by the parity of the shared pile
- Time: O(1) per test case for the optimized solution
- Space: O(1)
- Most Important Observation: private buttons never affect the opponent, so they decide the game unless they are tied
- Interview Difficulty: Easy
- Memory trick: bigger private pile wins, tied piles hand it to whoever gets the odd shared button

---

# Practice in the code editor

## Problem

Anna and Katie ended up in a secret laboratory. There are a + b + c buttons in the laboratory. It turned out that a buttons can only be pressed by Anna, b buttons can only be pressed by Katie, and c buttons can be pressed by either of them.

Anna and Katie decided to play a game, taking turns pressing these buttons. Anna makes the first move. Each button can only be pressed once, so at some point one of the girls will not be able to make her move. The girl who cannot press a button on her turn loses.

Determine who will win if both girls play optimally.

On every turn the player must press exactly one button that is still unpressed and that she is allowed to press: one of her own buttons or one of the shared buttons. Passing is not allowed.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains three integers a, b and c: the number of buttons only Anna can press, only Katie can press, and both can press.

Output format: For each test case print one line: First if Anna wins, or Second if Katie wins, written exactly with this capitalization.

## Examples

**Example 1**

```
Input:  t = 5, (a, b, c) = [(1, 1, 1), (9, 3, 3), (1, 2, 3), (6, 6, 9), (2, 2, 8)]
Output: First
First
Second
First
Second
```

Test 1: Anna presses the shared button, Katie presses her own button, Anna presses her own button, and Katie has nothing left to press, so Anna wins.
Test 2: Anna has far more private buttons than Katie, so she wins.
Test 3: the 3 shared buttons are split 2 for Anna and 1 for Katie, so each girl effectively has 3 presses; Anna runs out first because she moves first, and Katie wins.
Test 4: the 9 shared buttons give Anna one extra press over Katie, so Anna wins.
Test 5: the 8 shared buttons split evenly, both have 6 presses, and Anna runs out first, so Katie wins.
**Example 2**

```
Input:  a = 5, b = 5, c = 1000000000
Output: Second
```

The shared buttons are pressed alternately, starting with Anna, and an even number of them splits evenly. Both girls then have the same number of presses, so Anna is the first one unable to move and Katie wins: Second.
**Example 3**

```
Input:  a = 5, b = 5, c = 999999999
Output: First
```

With an odd number of shared buttons Anna presses one more of them than Katie, so she has one more press in total and Katie runs out first: First.

## Constraints

- `1 <= t <= 10^4`
- `1 <= a, b, c <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Pressing your own private button never affects your opponent, it only uses up your own supply.

</details>

<details><summary>Hint 2</summary>

If your private pile is strictly larger than the opponent's, you can always outlast them using only your own buttons.

</details>

<details><summary>Hint 3</summary>

When the private piles are exactly equal, the winner is decided by whether the shared pile has an odd or even number of buttons.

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
    // For each a, b, c, print "First" if Anna wins or "Second" if Katie wins.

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
        // For each a, b, c, print "First" if Anna wins or "Second" if Katie wins.
    }
}

```

**python**

```python
def main():
    t = int(input())

    # Write your solution here.
    # For each a, b, c, print "First" if Anna wins or "Second" if Katie wins.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(data[0]);

// Write your solution here.
// For each a, b, c, print "First" if Anna wins or "Second" if Katie wins.

```

## Sample test cases

**Test 1**

Input:

```
5
1 1 1
9 3 3
1 2 3
6 6 9
2 2 8
```

Expected output:

```
First
First
Second
First
Second
```

