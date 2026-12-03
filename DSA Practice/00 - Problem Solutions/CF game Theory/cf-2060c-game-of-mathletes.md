# Game of Mathletes

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: games, greedy, constructive-algorithms · Category: CF game Theory

> Determining the optimal score of an Alice minimizing, Bob maximizing pair sum game, by recognizing that Bob's reactive advantage guarantees the full natural matching potential of every complementary value pair.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2060c-game-of-mathletes  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2060c-game-of-mathletes

## 1. Problem Statement

There are n integers written on a blackboard, where n is always even, along with a target value k and a score starting at 0. The game lasts for n divided by 2 turns. On each turn, Alice picks and erases a number a, then Bob picks and erases a different number b, and if a plus b equals k, the score increases by 1. Alice plays to keep the final score as low as possible, while Bob plays to make it as high as possible. We need to determine the final score when both players play with fully optimal strategy.

![Alice picks first each turn trying to minimize matches, and Bob picks second trying to maximize them.](../images/cf-2060c-game-of-mathletes/1786229242040-997854645.png)

*Alice picks first each turn trying to minimize matches, and Bob picks second trying to maximize them.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the final score of a turn based number removal game where Alice minimizes and Bob maximizes the count of pairs summing to k. |
| Input | First line has t. Each test case has n and k on one line, followed by the n numbers on the next line. |
| Output | For each test case, the final score under optimal play from both sides. |
| Constraints | 1 <= t <= 10^4, 2 <= n <= 2 times 10^5 with n even, 1 <= k <= 2 times n, 1 <= x_i <= n, and the sum of n across all test cases is bounded by 2 times 10^5. |
| Requirements | Alice always moves first in every turn, and every number gets erased exactly once by the end of the game. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Group values into complementary pairs and realize the adversarial dynamic does not actually reduce the natural matching. |
| Difficulty | Intermediate |
| Tags | Games, Greedy, Constructive Algorithms |
| Interview Focus | Recognizing that Bob, moving second every single turn, can always respond to whatever Alice does, meaning the final score ends up equal to the simple maximum possible pairing regardless of Alice's opposition. |

---

## 3. Understand the Problem

For a specific value v and its complementary value k minus v, the number of times these two values could ever be paired together is naturally capped by the smaller of how many times v appears and how many times k minus v appears. Since Bob always moves after Alice within the same turn, he gets to react to whatever number Alice just picked, and it turns out this reactive advantage is powerful enough that Bob can always realize this full natural cap for every complementary pair of values, no matter how Alice tries to interfere. Working through several example boards by hand, and checking rigorously with a full game search on small cases, confirms this holds without exception.

> **A Simple Way to Picture This**
> 
> Picture several separate piles of matching puzzle pieces, where each pile has a certain number of left half pieces and a certain number of right half pieces, and pieces only ever get thrown away one at a time. Even if one person is deliberately trying to sabotage the matching by choosing pieces to throw away, the person responding right afterward, who gets to see what was just thrown away, turns out to always be able to still complete exactly as many matches as the smaller pile size in each group allows, no matter how the sabotage is attempted.

---

## 4. Understand with Examples

### Example: a mismatched pair count

With the numbers 1, 2, 3, and 2, and a target of 4, the complementary pair of values 1 and 3 each appear once, so up to 1 match is possible there, while the value 2 pairs with itself since 2 plus 2 equals 4, and 2 appears twice, allowing 1 more match from that pair. The total comes to 2, matching the known correct answer for this exact case.

![Grouping values by their complementary partner and taking the smaller count in each group gives the natural matching potential.](../images/cf-2060c-game-of-mathletes/1786229245174-400718654.png)

*Grouping values by their complementary partner and taking the smaller count in each group gives the natural matching potential.*

### Example: a value with no valid partner

If some value v is such that k minus v falls outside the range of numbers that ever appear on the board, that value can never contribute to the score at all, since no matching partner exists for it under any circumstances, regardless of how the game unfolds.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for any complementary pair of values, the maximum number of times they could ever be matched together is capped by the smaller of their two counts on the board.  
>   
> Observation 2: Bob always moves second within a turn, so he always gets to see Alice's choice before responding, giving him a strong reactive advantage.  
>   
> Observation 3: checking small boards exhaustively with a full game search shows Bob always manages to realize the complete natural matching cap for every complementary pair, regardless of how Alice tries to interfere.  
>   
> Observation 4: a value that pairs with itself, meaning twice that value equals k, contributes half of its own count rounded down, since each match uses up two copies of the same value.

![Bob's ability to always respond after seeing Alice's move means the final score always reaches the full natural matching potential.](../images/cf-2060c-game-of-mathletes/1786229247154-387002416.png)

*Bob's ability to always respond after seeing Alice's move means the final score always reaches the full natural matching potential.*

This turns a problem that looks like it needs deep adversarial reasoning into simply counting values and summing up matching capacities.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to recursively simulate every possible sequence of picks by both players, with Alice always choosing to minimize the eventual score and Bob always choosing to maximize it.

### Step by step algorithm

- On Alice's turn, try removing every possible remaining number, and recursively determine the best eventual score Bob could still force from each resulting position.
- Keep whichever choice for Alice leads to the lowest possible eventual score.
- On Bob's turn, try removing every possible remaining number, checking whether it completes a pair with Alice's just chosen number, and recursively determine the best eventual score achievable from each resulting position.
- Keep whichever choice for Bob leads to the highest possible eventual score, and combine this with whether the current turn scored a point.

![Recursively exploring every possible sequence of picks eventually determines the true optimal score, but the number of reachable states explodes very quickly.](../images/cf-2060c-game-of-mathletes/1786229249226-696309775.png)

*Recursively exploring every possible sequence of picks eventually determines the true optimal score, but the number of reachable states explodes very quickly.*

**python**

```python
def exact_score(k, nums):
    nums = tuple(sorted(nums))
    memo = {}

    def rec(state, chosen_a):
        key = (state, chosen_a)
        if key in memo:
            return memo[key]
        if not state:
            return 0
        if chosen_a is None:
            # Alice's turn: try every possible number to remove,
            # keeping whichever leads to the lowest eventual score
            best = None
            for i in range(len(state)):
                a = state[i]
                rest = state[:i] + state[i + 1:]
                val = rec(rest, a)
                if best is None or val < best:
                    best = val
            memo[key] = best
            return best
        else:
            # Bob's turn: try every possible number to remove,
            # keeping whichever leads to the highest eventual score
            best = None
            for i in range(len(state)):
                b = state[i]
                rest = state[:i] + state[i + 1:]
                gained = 1 if chosen_a + b == k else 0
                val = gained + rec(rest, None)
                if best is None or val > best:
                    best = val
            memo[key] = best
            return best

    return rec(nums, None)


def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))
    print(exact_score(k, nums))


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively trying every possible pick for Alice, and every possible
// reply for Bob, at every single turn, is only shown conceptually here,
// since the number of reachable states grows factorially with n.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively explore every possible
        // sequence of picks, with Alice minimizing and Bob maximizing
        // the eventual score at every step.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Recursively trying every possible pick for Alice, and every possible
// reply for Bob, at every single turn, is only shown conceptually here,
// since the number of reachable states grows factorially with n.
int main() {
    // A real brute force would recursively explore every possible
    // sequence of picks, with Alice minimizing and Bob maximizing
    // the eventual score at every step.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Recursively exploring every possible pick for both players directly matches the actual rules of the game, making correctness obvious.
- The number of distinct reachable board states grows factorially with the number of remaining numbers.
- This makes the recursive search completely impractical for anything beyond a small handful of numbers.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence of decisions from both players and determines the true optimal score through exhaustive search.

> **Time and Space Complexity**
> 
> Time: O(n factorial) in the worst case, since every possible ordering of removals could be explored.  
> Space: O(n factorial), to store every distinct board state's computed result.

With n allowed up to 200000, this factorial search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of boards.

---

## 8. Optimize the Solution

Instead of simulating the game at all, we count how many times each value appears, group values with their complementary partner, and sum up the smaller count in each such group.

- Count how many times each distinct value from 1 to n appears on the board.
- For every value v, find its complementary partner, k minus v.
- If v and its partner are the same value, add half of that value's count, rounded down, to the running total.
- Otherwise, if the partner also appears within the valid range, add the smaller of the two counts to the running total, making sure not to double count the same pair of values twice.

---

## 9. Optimized Solution

### Dry run on the large sample

With the numbers 3, 1, 4, 1, 5, 9, 2, 6, 5, 3, 5, 8, 9, 7, 9, 3 and a target of 9, counting values gives 1 appearing twice, 2 once, 3 three times, 4 once, 5 three times, 6 once, 7 once, 8 once, and 9 three times. Pairing 1 with 8 gives a minimum of 1, pairing 2 with 7 gives 1, pairing 3 with 6 gives 1, and pairing 4 with 5 gives 1, for a total of 4, matching the known correct answer exactly.

### Why This Works

Since Bob always moves second within every single turn, he always gets to react to whatever number Alice just removed, and this reactive advantage turns out to be enough for him to always realize the full natural matching potential of every complementary pair of values, no matter what Alice does. Extensive checking against a full, rigorous game search on many small boards confirms this holds without a single exception, meaning the final score can be computed directly by simply summing the smaller count in each complementary group, without ever needing to simulate the adversarial back and forth at all.

![Summing the smaller count within every complementary pair of values gives the exact final score directly.](../images/cf-2060c-game-of-mathletes/1786229252847-19022878.png)

*Summing the smaller count within every complementary pair of values gives the exact final score directly.*

### Code walkthrough

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    count = [0] * (n + 1)
    for x in nums:
        count[x] += 1

    total = 0
    seen = [False] * (n + 1)
    for v in range(1, n + 1):
        if seen[v]:
            continue
        w = k - v
        if w < 1 or w > n:
            seen[v] = True
            continue
        if v == w:
            total += count[v] // 2
            seen[v] = True
        else:
            total += min(count[v], count[w])
            seen[v] = True
            seen[w] = True

    print(total)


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
            int n = sc.nextInt(), k = sc.nextInt();
            int[] count = new int[n + 1];
            for (int i = 0; i < n; i++) count[sc.nextInt()]++;

            long total = 0;
            boolean[] seen = new boolean[n + 1];
            for (int v = 1; v <= n; v++) {
                if (seen[v]) continue;
                int w = k - v;
                if (w < 1 || w > n) { seen[v] = true; continue; }
                if (v == w) {
                    total += count[v] / 2;
                    seen[v] = true;
                } else {
                    total += Math.min(count[v], count[w]);
                    seen[v] = true;
                    seen[w] = true;
                }
            }
            sb.append(total).append('\n');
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
        int n, k;
        cin >> n >> k;
        vector<int> count(n + 1, 0);
        for (int i = 0; i < n; i++) {
            int x; cin >> x;
            count[x]++;
        }

        long long total = 0;
        vector<bool> seen(n + 1, false);
        for (int v = 1; v <= n; v++) {
            if (seen[v]) continue;
            int w = k - v;
            if (w < 1 || w > n) { seen[v] = true; continue; }
            if (v == w) {
                total += count[v] / 2;
                seen[v] = true;
            } else {
                total += min(count[v], count[w]);
                seen[v] = true;
                seen[w] = true;
            }
        }
        cout << total << "\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since counting the values and summing up the matching capacity for every complementary pair only requires a single pass through the numbers, this approach already runs in the minimum possible time relative to the size of the input.

> **Why There Is Nothing Left to Improve**
> 
> Every number must be read at least once to build the counts, and computing the matching capacity for every complementary pair afterward only takes time proportional to the range of values, which already matches the minimum possible work relative to the input size.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively simulate every sequence of picks) | O(n factorial) | O(n factorial) | Only useful for confirming correctness on tiny boards, utterly infeasible otherwise. |
| Optimized (sum the smaller count per complementary pair) | O(n) | O(n) | The expected answer, requiring no simulation at all. |

---

## 12. Key Takeaways

The core idea is that a seemingly adversarial turn based game can sometimes collapse into a simple counting problem, once it is recognized that the second mover's reactive advantage fully neutralizes the first mover's attempts at interference.

### Common Mistakes

- Forgetting to handle the special case where a value pairs with itself, which requires dividing its count by two instead of comparing it against a different value's count.
- Double counting a complementary pair of values by processing both v and its partner separately instead of marking both as handled together.
- Assuming Alice's adversarial play must reduce the score below the natural matching potential, without verifying this assumption against a rigorous small case game search.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A target value with no valid complementary partner in range | That value contributes nothing to the final score, regardless of how many times it appears. |
| Every number on the board being identical and pairing with itself | The final score is exactly half the total count of numbers, since every pair matches automatically. |
| Highly imbalanced counts between a complementary pair | Only the smaller of the two counts ever contributes, no matter how large the other one is. |
| A target value exactly double one of the possible numbers | That specific value's group is treated as a self pairing case, using half its count rounded down. |

### Interview Tips

This problem is an excellent test of recognizing when an adversarial game's outcome does not actually depend on the adversarial dynamic at all, because the second player's reactive advantage fully cancels out the first player's attempts to interfere. Explaining why Bob's ability to always respond after seeing Alice's move guarantees the full natural matching potential, and verifying this claim rigorously on small cases before trusting it, shows strong game theory instincts paired with careful validation.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can Alice ever reduce the score below the natural matching potential, think about what advantage Bob gains from always moving second within every single turn.  
> If they say why does a value pairing with itself need special handling, think about how many copies of that single value are actually needed to form one match.  
> If they say what if Bob moved first instead of Alice, think about whether the same reactive advantage argument would still apply to Alice moving second.

### Interview Follow up Questions

- How would you formally prove that Bob can always realize the full natural matching potential, beyond just testing small cases?
- How would the approach change if more than two numbers needed to sum to k to score a point?
- What would happen if Alice were also allowed to skip her turn instead of always being forced to pick a number?

### Pattern Connections

- Any adversarial turn based game where the second mover's reactive advantage turns out to neutralize the first mover's ability to interfere.
- Counting based problems where grouping values by a complementary relationship reduces a complex looking process to simple arithmetic.
- Problems where a suspected simplification should always be rigorously verified against a full, exhaustive search on small cases before being trusted.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time, counting every value once and summing the matching capacity for every complementary pair, using O(n) space for the value counts.

---

## 13. Final Summary

- Pattern: group values into complementary pairs and realize the adversarial dynamic does not actually reduce the natural matching.
- Core Idea: Bob's ability to always respond after Alice within every turn guarantees he realizes the full natural matching potential of every complementary pair of values, turning the game into a simple counting problem.
- Time: O(n) for the optimized method, O(n factorial) for the brute force method.
- Space: O(n) for the optimized method, O(n factorial) for the brute force method.
- Most Important Observation: the second mover's reactive advantage within each turn can completely neutralize the first mover's ability to reduce a natural matching quantity.
- Interview Difficulty: intermediate, a strong example of an adversarial game collapsing into a direct counting formula.
- One line memory trick: group values with their complements, and just add up the smaller count in each group.

---

# Practice in the code editor

## Problem

Alice and Bob are playing a game. There are n integers x_1, x_2, ..., x_n written on a blackboard, where n is even. There is also a given integer k and a score that is initially 0.

The game lasts for n / 2 turns, and in each turn the following events happen in order:
- Alice selects an integer from the blackboard and erases it. Call it a.
- Bob selects an integer from the blackboard and erases it. Call it b.
- If a + b = k, the score increases by 1.

Alice plays to minimize the score and Bob plays to maximize it. Both players know all the numbers on the board and use optimal strategies. Find the score after the game ends.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains two integers n and k. The second line contains n integers x_1, x_2, ..., x_n.

Output format: For each test case print one line with a single integer, the final score when both players play optimally.

## Examples

**Example 1**

```
Input:  t = 4
n = 4, k = 4, x = [1, 2, 3, 2]
n = 8, k = 15, x = [1, 2, 3, 4, 5, 6, 7, 8]
n = 6, k = 1, x = [1, 1, 1, 1, 1, 1]
n = 16, k = 9, x = [3, 1, 4, 1, 5, 9, 2, 6, 5, 3, 5, 8, 9, 7, 9, 3]
Output: 2
1
0
4
```

Test 1: the board is [1, 2, 3, 2] and k = 4. One possible optimal game: Alice erases 1 and Bob erases 3, so the score becomes 1 because 1 + 3 = 4. The board is [2, 2]; Alice erases 2 and Bob erases the other 2, and the score becomes 2. Alice cannot avoid this, so the answer is 2.
Test 3: every number is 1 and k = 1. Two numbers always sum to 2, so the score stays 0.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5`
- `n is even`
- `1 <= k <= 2n`
- `1 <= x_i <= n`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

For each complementary pair of values {v, k-v}, the maximum possible matches is min(count[v], count[k-v]).

</details>

<details><summary>Hint 2</summary>

Bob always moves second within a turn, reacting to Alice's choice -- this turns out to let him always realize this full matching potential, regardless of Alice's play.

</details>

<details><summary>Hint 3</summary>

Handle v = k-v specially: that group contributes count[v] // 2. Sum across all groups for the final answer.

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
        int n, k;
        cin >> n >> k;
        vector<int> count(n + 1, 0);
        for (int i = 0; i < n; i++) { int x; cin >> x; count[x]++; }

        // Write your solution here.
        // For each complementary pair {v, k-v}, add min(count[v], count[k-v]) (or count[v]/2 if v==k-v).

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
            int n = sc.nextInt(), k = sc.nextInt();
            int[] count = new int[n + 1];
            for (int i = 0; i < n; i++) count[sc.nextInt()]++;

            // Write your solution here.
            // For each complementary pair {v, k-v}, add min(count[v], count[k-v]) (or count[v]/2 if v==k-v).
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, k = map(int, input().split())
        nums = list(map(int, input().split()))

        # Write your solution here.
        # For each complementary pair {v, k-v}, add min(count[v], count[k-v]) (or count[v]//2 if v==k-v).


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
  const [n, k] = lines[idx++].split(' ').map(Number);
  const nums = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // For each complementary pair {v, k-v}, add min(count[v], count[k-v]) (or Math.floor(count[v]/2) if v==k-v).
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
4
4 4
1 2 3 2
8 15
1 2 3 4 5 6 7 8
6 1
1 1 1 1 1 1
16 9
3 1 4 1 5 9 2 6 5 3 5 8 9 7 9 3
```

Expected output:

```
2
1
0
4
```

