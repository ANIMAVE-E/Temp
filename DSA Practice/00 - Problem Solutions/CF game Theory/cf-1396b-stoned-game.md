# Stoned Game

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: games, greedy, math · Category: CF game Theory

> Determining the winner of a no-repeat-pile stone removal game by comparing the largest pile against the combined rest, falling back to a total stone count parity check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1396b-stoned-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1396b-stoned-game

## 1. Problem Statement

T and HL play a game with n piles of stones, T moving first. On a turn, the current player removes a single stone from a non empty pile, but cannot choose the same pile the other player just used on the previous turn, though the very first turn has no such restriction. Whoever cannot choose a valid pile on their turn loses the game. We need to determine the winner for each of t given starting configurations, assuming both players play optimally.

![Each turn removes one stone from a pile, but never the same pile the opponent just used, and whoever gets stuck loses.](../images/cf-1396b-stoned-game/1786229005362-391290956.png)

*Each turn removes one stone from a pile, but never the same pile the opponent just used, and whoever gets stuck loses.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the winner of a stone removal game where the same pile can never be chosen on two consecutive turns. |
| Input | First line has t. Each test case has n on one line, followed by the n pile sizes on the next line. |
| Output | For each test case, print T or HL, whoever wins. |
| Constraints | 1 <= t <= 100, 1 <= n <= 100, and 1 <= a_i <= 100. |
| Requirements | T always moves first, and no player may choose the exact pile the opponent used on the immediately preceding turn. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Compare the largest pile against the rest, then fall back to a simple parity check. |
| Difficulty | Intermediate |
| Tags | Games, Greedy, Math |
| Interview Focus | Recognizing that one dominant pile can be revisited every other turn without ever truly emptying, while a more balanced set of piles forces every single stone to eventually get used, reducing the outcome to a simple total count check. |

---

## 3. Understand the Problem

If one pile is strictly larger than the combined total of every other pile, the player who benefits from repeatedly targeting that pile can keep returning to it every other turn, using the remaining smaller piles purely to satisfy the no repeat rule in between, and this dominant pile can never actually run out before every other pile does. If no single pile is this dominant, the piles are balanced enough that the game naturally forces essentially every stone across the whole board to eventually be removed, and the outcome then comes down to nothing more than whether that total number of stones is odd or even.

> **A Simple Way to Picture This**
> 
> Picture one enormous woodpile next to several much smaller kindling piles. Whoever wants that big woodpile gone can keep chipping away at it every other turn, always grabbing a piece of kindling in between to satisfy the no repeat rule, and the big woodpile simply outlasts everything else. But if no single pile towers over the rest like that, the whole collection behaves more like one evenly spread pile, where the game grinds on until every single stone everywhere is gone, and only the total count then decides who runs out of moves first.

---

## 4. Understand with Examples

### Example: a single pile

With just one pile containing 2 stones, T removes a stone first, leaving 1 stone in that same pile. Since HL cannot choose that exact pile again right after T just used it, HL has no valid move at all and loses immediately, matching the known correct answer of T winning.

![A dominant pile can be revisited every other turn, while a balanced set of piles empties out completely, leaving only a total count to check.](../images/cf-1396b-stoned-game/1786229007621-474282715.png)

*A dominant pile can be revisited every other turn, while a balanced set of piles empties out completely, leaving only a total count to check.*

### Example: two equal piles

With two piles each containing exactly 1 stone, T removes a stone from one of them, and HL is then forced to remove the stone from the other pile, since it is the only one left with anything in it and it was not the pile T just used. After this, both piles are empty, and T cannot move, giving HL the win, matching the known correct answer.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: if the single largest pile is strictly bigger than the combined total of every other pile, the player targeting it can keep coming back to it every other turn, using the rest purely as filler moves, and this pile simply never runs out first.  
>   
> Observation 2: whenever no pile is this dominant, the piles are close enough in size that the game is forced to consume essentially every stone across the entire board before anyone gets stuck.  
>   
> Observation 3: in this balanced situation, the total number of turns played always equals the total number of stones, since each turn removes exactly one stone, so whichever player runs out of moves depends purely on whether this total is odd or even.  
>   
> Observation 4: since T always moves first, an odd total means T takes the very last possible turn, while an even total means HL does, directly deciding the winner in the balanced case.

![A dominant pile guarantees a win outright, while a balanced set of piles reduces the outcome to a simple total stone count parity check.](../images/cf-1396b-stoned-game/1786229009985-139913999.png)

*A dominant pile guarantees a win outright, while a balanced set of piles reduces the outcome to a simple total stone count parity check.*

This turns a problem that looks like it needs tracking a complicated no repeat restriction into a single comparison followed by, at most, one parity check.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to recursively try removing a stone from every currently allowed pile, carefully tracking which specific pile was used on the previous turn.

### Step by step algorithm

- Track the current sizes of every pile, along with the index of whichever pile was used on the immediately preceding turn.
- Find every pile that is currently non empty and was not the one used last turn.
- If no such pile exists, the current player loses immediately in this branch.
- Otherwise, try removing a stone from each valid pile in turn, recursively checking whether any of these choices leaves the opponent stuck.

![Recursively trying every allowed pile while tracking the previous turn's choice eventually determines the winner, but the number of reachable states explodes very quickly.](../images/cf-1396b-stoned-game/1786229012778-972239175.png)

*Recursively trying every allowed pile while tracking the previous turn's choice eventually determines the winner, but the number of reachable states explodes very quickly.*

**python**

```python
def current_player_wins(vals, last_idx, memo):
    key = (tuple(vals), last_idx)
    if key in memo:
        return memo[key]

    n = len(vals)
    options = [i for i in range(n) if vals[i] > 0 and i != last_idx]
    if not options:
        memo[key] = False
        return False

    # trying every allowed pile to remove a stone from is correct
    # but explodes far too quickly as the pile sizes grow
    result = False
    for i in options:
        new_vals = list(vals)
        new_vals[i] -= 1
        if not current_player_wins(tuple(new_vals), i, memo):
            result = True
            break

    memo[key] = result
    return result


def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))
        memo = {}
        winner = current_player_wins(tuple(a), -1, memo)
        print("T" if winner else "HL")


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively trying every allowed pile at every single turn, while
// tracking exactly which pile was used last, is only shown
// conceptually here, since the number of reachable states explodes
// far too quickly as pile sizes grow.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively try every pile other
        // than the one used last turn, checking whether any choice
        // leaves the opponent completely stuck.
        // See the optimized solution for the actual direct approach.
    }
}
```

**cpp**

```cpp
// Recursively trying every allowed pile at every single turn, while
// tracking exactly which pile was used last, is only shown
// conceptually here, since the number of reachable states explodes
// far too quickly as pile sizes grow.
int main() {
    // A real brute force would recursively try every pile other
    // than the one used last turn, checking whether any choice
    // leaves the opponent completely stuck.
    // See the optimized solution for the actual direct approach.
    return 0;
}
```

### Why the code is written this way

- Tracking the previously used pile directly matches the game's own no repeat restriction, making correctness obvious.
- The number of distinct reachable combinations of pile sizes and previous choices grows extremely quickly as the pile sizes increase.
- This makes the recursive search completely impractical for anything beyond tiny pile sizes.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely tracks the no repeat restriction precisely and explores every possible sequence of moves to determine the true winner.

> **Time and Space Complexity**
> 
> Time: exponential in the total number of stones, since every distinct reachable combination of pile sizes and last used pile could be explored.  
> Space: equally exponential, to store every distinct state's computed result.

With pile sizes and counts both allowed up to 100, this exponential search is far too slow to ever complete within a reasonable time limit.

---

## 8. Optimize the Solution

Instead of simulating the game at all, we find the largest pile and compare it against the combined total of every other pile, falling back to a simple parity check on the overall total when no pile dominates.

- Find the largest pile among all n piles.
- Compute the combined total of every other pile by subtracting the largest pile's size from the overall total.
- If the largest pile is strictly greater than this combined total of the rest, T wins outright.
- Otherwise, check whether the overall total number of stones is odd or even, and declare T the winner if it is odd, or HL the winner if it is even.

---

## 9. Optimized Solution

### Dry run on the second sample

With two piles each containing 1 stone, the largest pile is 1, and the combined total of the rest is also 1, so no pile dominates. The overall total number of stones is 2, which is even, so HL wins, matching the known correct answer exactly.

### Why This Works

When one pile strictly exceeds the combined size of every other pile, the player favoring that pile can always alternate between it and the smaller piles without ever being forced to abandon it early, guaranteeing a win regardless of the exact smaller pile sizes. When no pile dominates like this, the piles are balanced enough that the entire game is forced to consume every single stone before either player gets stuck, turning the outcome into a pure parity question about the total stone count, with T winning on an odd total and HL winning on an even one, since T always takes the first turn.

![Comparing the largest pile against the rest, and falling back to a total count parity check, directly determines the winner.](../images/cf-1396b-stoned-game/1786229014924-435767542.png)

*Comparing the largest pile against the rest, and falling back to a total count parity check, directly determines the winner.*

### Code walkthrough

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))

        largest = max(a)
        total = sum(a)
        rest = total - largest

        if largest > rest:
            print("T")
        else:
            print("T" if total % 2 == 1 else "HL")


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
            long largest = 0, total = 0;
            for (int i = 0; i < n; i++) {
                long v = sc.nextLong();
                total += v;
                largest = Math.max(largest, v);
            }
            long rest = total - largest;

            if (largest > rest) {
                sb.append("T\n");
            } else {
                sb.append(total % 2 == 1 ? "T" : "HL").append('\n');
            }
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
        long long largest = 0, total = 0;
        for (int i = 0; i < n; i++) {
            long long v;
            cin >> v;
            total += v;
            largest = max(largest, v);
        }
        long long rest = total - largest;

        if (largest > rest) {
            cout << "T\n";
        } else {
            cout << (total % 2 == 1 ? "T" : "HL") << "\n";
        }
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since finding the largest pile and computing the total only requires a single pass through the piles, this approach already runs in the minimum possible time relative to the number of piles given.

> **Why There Is Nothing Left to Improve**
> 
> Every pile must be read at least once to find the largest one and compute the overall total, which already matches the minimum possible work relative to the number of piles given.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively track every allowed move) | Exponential in total stones | Exponential in total stones | Only useful for confirming correctness on tiny pile sizes, utterly infeasible otherwise. |
| Optimized (compare largest pile to the rest, then parity) | O(n) | O(1) extra | The expected answer, requiring only a single pass and a couple of comparisons. |

---

## 12. Key Takeaways

The core idea is that a no repeat restriction, which looks like it demands careful sequential tracking, actually collapses into a simple structural comparison once the special case of one dominant pile is separated from the balanced case.

### Common Mistakes

- Forgetting to check the dominant pile condition first, and jumping straight to the parity check even when one pile clearly outweighs all the others.
- Using a non strict comparison when checking pile dominance, instead of requiring the largest pile to be strictly greater than the rest.
- Assuming the specific arrangement or exact sizes of the smaller piles matter in the balanced case, when only their total count actually does.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single pile by itself | It trivially dominates, since there are no other piles to compare against, so T always wins. |
| All piles exactly equal in size | No pile dominates, so the outcome depends purely on whether the total stone count is odd or even. |
| One pile exactly equal to the combined total of the rest | The dominance condition requires a strict inequality, so this case falls back to the parity check instead. |
| Many small piles with one moderately larger one | The exact comparison against the combined total correctly decides whether that pile truly dominates or not. |

### Interview Tips

This problem is a strong test of recognizing when a restrictive game rule, like never repeating the same pile, actually has very little effect once one resource clearly dominates all the others combined. Explaining clearly why a dominant pile guarantees a win, and why the balanced case reduces entirely to a total count parity check, shows strong structural reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says does the no repeat rule actually complicate things much, think about what happens once one pile is large enough to always be revisited every other turn.  
> If they say why does the balanced case reduce to just a parity check, think about how many total turns get played if every single stone across all the piles eventually gets removed.  
> If they say what if three piles could tie for being the largest, think about whether the same dominance comparison would still correctly apply.

### Interview Follow up Questions

- How would you formally prove that a dominant pile always guarantees a win regardless of the smaller piles' exact sizes?
- How would the approach change if two consecutive turns needed to avoid the same pile instead of just the immediately preceding one?
- What would happen if players were allowed to remove more than one stone per turn?

### Pattern Connections

- Any game with a no repeat or cooldown style restriction where one clearly dominant resource can bypass the restriction's real impact entirely.
- Turn based games that reduce to a simple parity check on a total count once a special dominant case has been ruled out.
- Problems where separating a single dominant outlier from a otherwise balanced set of values simplifies the entire analysis.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time, finding the largest pile and computing the total in a single pass, using O(1) extra space.

---

## 13. Final Summary

- Pattern: compare the largest pile against the rest, then fall back to a simple parity check.
- Core Idea: a pile strictly larger than the combined total of every other pile guarantees a win by being endlessly revisitable, while a balanced set of piles forces every stone to be used, reducing the outcome to whether the total stone count is odd or even.
- Time: O(n) for the optimized method, exponential for the brute force method.
- Space: O(1) extra for the optimized method, exponential for the brute force method.
- Most Important Observation: a genuinely dominant pile bypasses the no repeat restriction's real impact entirely, while a balanced set of piles reduces the whole game to one parity check.
- Interview Difficulty: intermediate, a clean example of separating a special dominant case from a balanced parity based fallback.
- One line memory trick: a pile bigger than all the rest combined always wins for T, otherwise just check if the total is odd.

---

# Practice in the code editor

## Problem

T is playing a game with his friend HL. There are n piles of stones, and the i-th pile initially has a_i stones.

T and HL take alternating turns, with T going first. In each turn a player chooses a non empty pile and removes a single stone from it. However, a player cannot choose the pile that was chosen in the previous turn (the pile chosen by the other player). On the very first turn any non empty pile may be chosen.

The player who cannot choose a pile on his turn loses, and the game ends. Assuming both players play optimally, determine the winner of each game.

Notes:
- If one pile has more stones than all the other piles together, T can keep taking from it and win.
- Otherwise the game lasts until every stone is removed, so the winner depends on the parity of the total number of stones.

Input format:
The first line contains an integer t, the number of games. The first line of each game contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
For each game print T if T wins and HL if HL wins, each on its own line.

## Examples

**Example 1**

```
Input:  t = 2, cases: [2], [1,1]
Output: T
HL
```

Game 1: T takes a stone from the only pile, and HL cannot use that same pile, so HL loses. Game 2: T empties one pile, HL empties the other, and T has no allowed pile left, so HL wins.
**Example 2**

```
Input:  t = 1, cases: [10,1,1]
Output: T
```

The pile of 10 is bigger than the other two piles together. T always takes from it, and HL runs out of other piles first, so T wins.
**Example 3**

```
Input:  t = 1, cases: [2,2,2]
Output: HL
```

No pile dominates and the total of 6 stones is even, so HL removes the last stone and T is left without a move.

## Constraints

- `1 <= t <= 100`
- `1 <= n <= 100`
- `1 <= a_i <= 100`

## Hints

<details><summary>Hint 1</summary>

If the largest pile is strictly greater than the sum of all other piles, T can keep revisiting it every other turn and always wins.

</details>

<details><summary>Hint 2</summary>

Otherwise the piles are balanced enough that every stone eventually gets removed, so the total turn count equals the total stone count.

</details>

<details><summary>Hint 3</summary>

In the balanced case, T wins iff the total stone count is odd (since T moves first).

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
        vector<long long> a(n);
        for (auto& x : a) cin >> x;

        // Write your solution here.
        // If max > sum-of-rest, print T. Otherwise print T if total is odd, else HL.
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
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

            // Write your solution here.
            // If max > sum-of-rest, print T. Otherwise print T if total is odd, else HL.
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
        # If max > sum-of-rest, print T. Otherwise print T if total is odd, else HL.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
const output = [];
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // If max > sum-of-rest, push T. Otherwise push T if total is odd, else HL.
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
2
1
2
2
1 1
```

Expected output:

```
T
HL
```

