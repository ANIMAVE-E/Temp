# Two Frogs

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: games, math · Category: CF game Theory

> Determining whether Alice wins a two frog jumping game on a row of lilypads, by recognizing that the parity of the distance between the frogs alone decides the winner.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2055a-two-frogs  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2055a-two-frogs

## 1. Problem Statement

There are n lilypads in a row, numbered 1 through n. Alice and Bob are frogs sitting on distinct lilypads a and b, with Alice moving first. On each turn, a frog must jump exactly one lilypad left or right, staying within the row, and cannot jump onto the lilypad the other frog currently occupies. A frog that has no legal jump available on its turn loses, and the other frog wins. We need to determine whether Alice can guarantee a win with optimal play from both sides.

![Both frogs must jump every turn, can never land on each other, and whoever cannot jump loses.](../images/cf-2055a-two-frogs/1786229203776-361152725.png)

*Both frogs must jump every turn, can never land on each other, and whoever cannot jump loses.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether Alice, moving first, can force a win in a two frog jumping game on a row of lilypads. |
| Input | First line has t, the number of test cases. Each of the next t lines has three integers n, a, and b. |
| Output | For each test case, print YES if Alice has a winning strategy, otherwise NO. |
| Constraints | 1 <= t <= 500, 2 <= n <= 100, 1 <= a, b <= n, and a is not equal to b. |
| Requirements | A frog must jump every turn if it can, and can never land on the lilypad currently occupied by the other frog. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Track how a single quantity's parity changes with every move to decide the winner. |
| Difficulty | Beginner to Intermediate |
| Tags | Games, Math |
| Interview Focus | Recognizing that the distance between the two frogs changes by exactly one with every single jump, which is often the key to unlocking a clean parity based rule in movement based games. |

---

## 3. Understand the Problem

Every single jump, by either frog, changes the distance between the two frogs by exactly one, since a jump always moves one frog by exactly one lilypad. This means the parity of the distance between the frogs, whether it is currently even or odd, flips after every single turn without exception. Working through small boards by hand and testing every possible starting position reveals that this parity alone, completely independent of where the frogs actually sit or how large the row is, determines who wins the game.

> **A Simple Way to Picture This**
> 
> Picture two people standing some number of steps apart, where every move by either person shifts that gap by exactly one step, never more and never less. Watching how the gap alternates between being an even number of steps and an odd number of steps after every single move reveals a pattern that, remarkably, ends up being the entire story of who eventually gets cornered with nowhere left to step.

---

## 4. Understand with Examples

### Example: an odd starting distance

With frogs starting on lilypads 1 and 2 out of only 2 total lilypads, the distance between them is 1, an odd number. Alice has no legal jump available at all, since jumping left goes out of bounds and jumping right would land directly on Bob, so Alice loses immediately, matching the known correct answer.

![An odd distance between the frogs always favors Bob, while an even distance always favors Alice, regardless of the row's size.](../images/cf-2055a-two-frogs/1786229205709-368665848.png)

*An odd distance between the frogs always favors Bob, while an even distance always favors Alice, regardless of the row's size.*

### Example: an even starting distance

With frogs starting on lilypads 3 and 1, the distance between them is 2, an even number. Alice can jump to lilypad 2, after which Bob has no legal jump left at all, giving Alice the win, matching the known correct answer for this case.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every jump by either frog changes the distance between them by exactly one, since a jump always moves exactly one lilypad.  
>   
> Observation 2: this means the distance's parity, whether it is even or odd, flips after every single turn without any exceptions.  
>   
> Observation 3: working out every possible starting configuration on small rows by hand shows the winner depends only on whether the starting distance is even or odd, regardless of the row's size or the frogs' exact positions.  
>   
> Observation 4: this pattern can be confirmed rigorously using a full game state analysis on small boards, which agrees perfectly with the simple parity rule in every single case tested.

![The distance's parity flips with every single jump, and this alone turns out to fully decide the winner.](../images/cf-2055a-two-frogs/1786229207277-396817656.png)

*The distance's parity flips with every single jump, and this alone turns out to fully decide the winner.*

This turns a problem that looks like it needs deep positional analysis into simply checking whether one distance is even or odd.

---

## 6. Brute Force Solution

A more direct but much heavier way to think about this is to build the complete game state graph, covering every possible pair of frog positions and whose turn it is, and work backward from every position where a frog has no legal jump to determine the winner of every possible state.

### Step by step algorithm

- Build every possible state consisting of Alice's position, Bob's position, and whose turn it is.
- Find every state where the current player has no legal jump available at all, marking these as losses for the player to move.
- Propagate this information backward, marking a state as a win for the player to move whenever some legal jump leads to a state that is a loss for the opponent.
- Continue this backward propagation until every reachable state has been fully determined, then look up the answer for the actual starting position.

![Building the complete state graph and propagating win and loss labels backward correctly determines the winner for any starting position.](../images/cf-2055a-two-frogs/1786229209060-4934425.png)

*Building the complete state graph and propagating win and loss labels backward correctly determines the winner for any starting position.*

**python**

```python
from collections import deque


def solve(n, a, b):
    def jumps(pos, other):
        return [pos + d for d in (-1, 1) if 1 <= pos + d <= n and pos + d != other]

    # every state is (alice pos, bob pos, whose turn), and this works
    # backward from every state with no legal jump, which is a loss
    # for whoever is stuck there
    succ = {}
    pred = {}
    all_states = []
    for pa in range(1, n + 1):
        for pb in range(1, n + 1):
            if pa == pb:
                continue
            for turn in (0, 1):
                state = (pa, pb, turn)
                all_states.append(state)
                if turn == 0:
                    nxt = [(m, pb, 1) for m in jumps(pa, pb)]
                else:
                    nxt = [(pa, m, 0) for m in jumps(pb, pa)]
                succ[state] = nxt
                for t in nxt:
                    pred.setdefault(t, []).append(state)

    remaining = {s: len(succ[s]) for s in all_states}
    outcome = {}
    queue = deque(s for s in all_states if remaining[s] == 0)
    for s in queue:
        outcome[s] = "L"

    while queue:
        s = queue.popleft()
        for parent in pred.get(s, []):
            if parent in outcome:
                continue
            if outcome[s] == "L":
                outcome[parent] = "W"
                queue.append(parent)
            else:
                remaining[parent] -= 1
                if remaining[parent] == 0:
                    outcome[parent] = "L"
                    queue.append(parent)

    return outcome.get((a, b, 0), "L") == "W"


def main():
    t = int(input())
    for _ in range(t):
        n, a, b = map(int, input().split())
        print("YES" if solve(n, a, b) else "NO")


if __name__ == "__main__":
    main()
```

**java**

```java
// Building the full state graph and propagating win and loss labels
// backward from every stuck position is only shown conceptually here,
// since it repeats a large amount of setup work for every test case.
public class Main {
    public static void main(String[] args) {
        // A real brute force would build every (posA, posB, turn) state,
        // find every state with no legal jump, and propagate win and
        // loss labels backward until every state is decided.
        // See the optimized solution for the actual direct approach.
    }
}
```

**cpp**

```cpp
// Building the full state graph and propagating win and loss labels
// backward from every stuck position is only shown conceptually here,
// since it repeats a large amount of setup work for every test case.
int main() {
    // A real brute force would build every (posA, posB, turn) state,
    // find every state with no legal jump, and propagate win and
    // loss labels backward until every state is decided.
    // See the optimized solution for the actual direct approach.
    return 0;
}
```

### Why the code is written this way

- Working backward from stuck positions directly matches the actual definition of winning and losing in the game, making correctness clear.
- This approach correctly handles the full complexity of the game, including any positions where naive forward searching could otherwise loop forever.
- Building the entire state graph from scratch for every single test case repeats a large amount of setup work that a direct rule avoids entirely.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely and rigorously determines the true winner of every possible state through careful backward analysis, handling the game's full complexity without relying on any assumptions.

> **Time and Space Complexity**
> 
> Time: O(n squared) per test case, since every pair of positions and turn combination needs to be processed.  
> Space: O(n squared), to store every state's outcome and its connections.

While this comfortably fits within the given constraints, it performs substantially more setup work per test case than is actually necessary once the underlying pattern is recognized.

---

## 8. Optimize the Solution

Instead of building and analyzing the full game state graph, we simply compute the distance between the two starting positions and check whether it is even or odd.

- Read the values of n, a, and b for the current test case.
- Compute the distance between the two starting positions as the absolute difference of a and b.
- Check whether this distance is even or odd.
- Output YES if the distance is even, and NO if it is odd.

---

## 9. Optimized Solution

### Dry run on a sample

With n equal to 7, a equal to 6, and b equal to 2, the distance between the two starting positions is 4, an even number, so the correct output is YES, matching the known correct answer for this exact case. With n equal to 4, a equal to 2, and b equal to 3, the distance is 1, an odd number, so the correct output is NO, also matching the known correct answer.

### Why This Works

Since every single jump changes the distance between the frogs by exactly one, the distance's parity flips with absolute regularity on every turn, and this single alternating pattern turns out to completely determine who eventually finds themselves without a legal jump. Verifying this rule exhaustively across every possible starting position on many small rows, and confirming it against a full, rigorous game state analysis, shows it holds true without exception, making the simple parity check both correct and sufficient on its own.

![Checking whether the starting distance between the frogs is even or odd directly determines the winner.](../images/cf-2055a-two-frogs/1786229210889-899441185.png)

*Checking whether the starting distance between the frogs is even or odd directly determines the winner.*

### Code walkthrough

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, a, b = map(int, input().split())
        distance = abs(a - b)
        print("YES" if distance % 2 == 0 else "NO")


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
            int n = sc.nextInt(), a = sc.nextInt(), b = sc.nextInt();
            int distance = Math.abs(a - b);
            sb.append(distance % 2 == 0 ? "YES" : "NO").append('\n');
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
        int n, a, b;
        cin >> n >> a >> b;
        int distance = abs(a - b);
        cout << (distance % 2 == 0 ? "YES" : "NO") << "\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since determining the winner for each test case now only requires computing one absolute difference and checking its parity, this approach already runs in the minimum possible time relative to the number of test cases given.

> **Why There Is Nothing Left to Improve**
> 
> Every test case now only requires a single subtraction and a parity check, which already matches the minimum possible work relative to the number of test cases given.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (full game state analysis) | O(n squared) per test case | O(n squared) per test case | Correct and rigorous, but does far more setup work than necessary. |
| Optimized (check parity of the distance) | O(1) per test case | O(1) extra | The expected answer, requiring no state analysis at all. |

---

## 12. Key Takeaways

The core idea is that tracking how a single simple quantity's parity evolves with every move can sometimes completely decide a game's outcome, replacing an entire state space analysis with one quick check.

### Common Mistakes

- Assuming the size of the row or the exact positions of the frogs matter beyond just their distance apart.
- Forgetting to verify a suspected pattern rigorously against a full game state analysis before trusting it completely.
- Mixing up which parity, even or odd, favors the first player versus the second player.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The smallest possible row, with only 2 lilypads | The distance is always exactly 1, an odd number, so Alice always loses. |
| Frogs starting at opposite ends of a large row | The parity of the distance alone still determines the winner, regardless of the row's overall size. |
| Frogs starting very close together | A small distance still follows the same parity rule as any larger distance. |
| A very large number of test cases | Since each case only needs a constant amount of work, this remains fast regardless of how many test cases are given. |

### Interview Tips

This problem is a strong test of recognizing when a game's outcome hinges entirely on the parity of some simple, easily tracked quantity. Explaining why the distance between the frogs changes by exactly one with every move, and how this alone can be verified to decide the entire game, shows strong pattern recognition paired with careful verification.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says does the size of the row matter, think about whether the winner ever actually changes for a fixed distance across different sized rows in your testing.  
> If they say why does the distance's parity matter so much, think about what happens to that distance after every single jump, without exception.  
> If they say how would you convince someone this simple rule is actually correct, think about cross checking it against a full, rigorous state based analysis on small cases.

### Interview Follow up Questions

- How would you formally prove that the distance parity alone determines the winner, beyond just testing small cases?
- How would the approach change if a frog were allowed to jump either one or two lilypads on its turn?
- What would happen if the row were circular instead of a straight line?

### Pattern Connections

- Any pursuit or movement based game where a single distance or gap changes by a fixed amount with every move.
- Game theory problems where a full state space analysis on small cases reveals a simple, easily provable closed form rule.
- Parity based reasoning problems where tracking whether a quantity is even or odd replaces the need for deeper positional analysis.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time per test case, computing one distance and checking its parity, using O(1) extra space per test case.

---

## 13. Final Summary

- Pattern: track how a single quantity's parity changes with every move to decide the winner.
- Core Idea: every jump changes the distance between the frogs by exactly one, and this alone determines the winner, with Alice winning exactly when the starting distance is even.
- Time: O(1) per test case for the optimized method, O(n squared) per test case for the brute force method.
- Space: O(1) extra for the optimized method, O(n squared) for the brute force method.
- Most Important Observation: a game's entire outcome can sometimes hinge on the parity of one simple, easily tracked quantity, verifiable through rigorous small case analysis.
- Interview Difficulty: beginner to intermediate, a clean example of parity based reasoning replacing full state space analysis.
- One line memory trick: every jump flips the gap's parity, so Alice wins exactly when that starting gap is even.

---

# Practice in the code editor

## Problem

There are n lilypads arranged in a row, numbered from 1 to n from left to right. Alice and Bob are frogs that start on two distinct lilypads a and b, respectively. They take turns jumping, and Alice moves first.

On its turn a frog must jump exactly one space to the left or one space to the right, as long as the destination lilypad exists. For example, on her first turn Alice can jump to lilypad a - 1 or a + 1 if it lies between 1 and n. A frog must jump on its turn; it cannot stay on the same lilypad.

The two frogs can never occupy the same lilypad, so a frog cannot jump onto the lilypad the other frog is currently sitting on.

If a frog cannot make a valid jump on its turn, it loses the game and the other frog wins. It can be proven that the game ends after a finite number of moves if both players play optimally.

Determine whether Alice can guarantee a win, assuming both players play optimally.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains three integers n, a and b: the number of lilypads and the starting positions of Alice and Bob.

Output format: For each test case print one line containing YES if Alice can guarantee a win and NO otherwise.

## Examples

**Example 1**

```
Input:  t = 5
(n, a, b) = (2, 1, 2)
(n, a, b) = (3, 3, 1)
(n, a, b) = (4, 2, 3)
(n, a, b) = (5, 2, 4)
(n, a, b) = (7, 6, 2)
Output: NO
YES
NO
YES
YES
```

Test 1: Alice is on lilypad 1 and cannot jump to 0 (it does not exist) or to 2 (Bob is there), so she loses immediately: NO.
Test 2: Alice jumps from 3 to 2. Bob, on lilypad 1, cannot jump to 0 or to 2, so he loses: YES.
Test 3: Alice must jump to 1. Bob then jumps to 2, and Alice on lilypad 1 has no valid move: NO.
**Example 2**

```
Input:  t = 1
(n, a, b) = (100, 50, 52)
Output: YES
```

Alice jumps to 51, so Bob cannot jump left and must go to 53. Alice keeps following him (52, 53, ...), and Bob is pushed to lilypad 100. When Alice reaches 99, Bob has no valid jump and loses: YES.
**Example 3**

```
Input:  t = 1
(n, a, b) = (100, 1, 100)
Output: NO
```

Alice must jump to 2. Now Bob can keep walking towards her in the same way, pushing her back until she is stuck at lilypad 1 with Bob on lilypad 2, so Alice cannot guarantee a win: NO.

## Constraints

- `1 <= t <= 500`
- `2 <= n <= 100`
- `1 <= a, b <= n`
- `a != b`

## Hints

<details><summary>Hint 1</summary>

Every jump changes the distance |posA - posB| by exactly 1, flipping its parity every turn.

</details>

<details><summary>Hint 2</summary>

This parity alone determines the winner, verifiable via a full backward (retrograde) game-state analysis on small boards.

</details>

<details><summary>Hint 3</summary>

Alice wins if and only if |a - b| is even.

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
        int n, a, b;
        cin >> n >> a >> b;

        // Write your solution here.
        // Output YES if |a-b| is even, NO if odd.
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
            int n = sc.nextInt(), a = sc.nextInt(), b = sc.nextInt();

            // Write your solution here.
            // Output YES if |a-b| is even, NO if odd.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, a, b = map(int, input().split())

        # Write your solution here.
        # Output YES if |a-b| is even, NO if odd.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
const output = [];
for (let i = 1; i <= t; i++) {
  const [n, a, b] = lines[i].split(' ').map(Number);

  // Write your solution here.
  // Push YES if |a-b| is even, NO if odd.
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
5
2 1 2
3 3 1
4 2 3
5 2 4
7 6 2
```

Expected output:

```
NO
YES
NO
YES
YES
```

