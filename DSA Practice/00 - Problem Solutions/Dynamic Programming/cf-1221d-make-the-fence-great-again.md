# Make The Fence Great Again

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: dynamic-programming · Category: Dynamic Programming

> Find the minimum cost to raise fence boards so no 2 adjacent boards share the same height, using dynamic programming with exactly 3 possible raise amounts tracked per board.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1221d-make-the-fence-great-again  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1221d-make-the-fence-great-again

## Problem Statement

A fence has n vertical boards, each with a given height and a cost to increase that height by 1, any number of times. The fence is considered great if no 2 adjacent boards ever share the exact same height. Find the minimum total cost needed to make the fence great.

![Each board only ever needs to be raised by 0, 1, or 2 units, since raising it any further never provides additional benefit for resolving a height clash with its neighbors.](../images/cf-1221d-make-the-fence-great-again/1786307456591-126432134.png)

*Each board only ever needs to be raised by 0, 1, or 2 units, since raising it any further never provides additional benefit for resolving a height clash with its neighbors.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total cost to raise some boards so that no 2 adjacent boards share the same height. |
| Input | The number of boards, followed by each board's current height and its per unit raising cost. |
| Output | A single integer, the minimum total cost needed. |
| Constraints | Up to 300000 boards, with heights and costs up to 1000000000. |
| Requirements | Only adjacent boards need to differ in height, non adjacent boards can share the same height freely. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Dynamic programming with a small fixed number of states per board, since raising any board by more than 2 units is never necessary, tracking the minimum cost for each of the 3 possible raise amounts as the boards are processed left to right. |
| Difficulty | Advanced |
| Tags | Dynamic Programming |
| Interview Focus | Recognizing that raising a board by 0, 1, or 2 units is always sufficient to resolve any conflict with its neighbor, since a neighbor also only ever takes 1 of these 3 same options, and building a dynamic programming table over just these 3 possibilities per board keeps the entire problem efficient. |

---

## Understand the Problem

Since every board's neighbor only ever gets raised by 0, 1, or 2 units in an optimal solution, raising any single board by more than 2 units could never be strictly necessary, because raising it by just enough to differ from whatever its neighbor's 3 possible resulting heights are always suffices. This means the entire problem reduces to tracking, for every board, the minimum total cost achievable for each of its 3 possible raise amounts, given the constraint that its chosen resulting height must differ from whichever raise amount was chosen for the previous board.

> **A Simple Way to Picture This**
> 
> Picture painting each fence post 1 of just 3 possible extra heights, short, medium, or tall, and needing every post to end up a visibly different total height from its immediate neighbor. Since neighbors are also limited to these same 3 possible extra heights, checking every combination between adjacent posts is always enough to guarantee a valid, non clashing choice somewhere among them.

---

## Understand with Examples

### Example: boards (2,4), (2,1), (3,5)

The first 2 boards already share the same height of 2, causing a conflict. Raising the second board by 2 units, at a cost of 2 times 1, which is 2 rubles, changes its height to 4, differing from both its neighbors, 2 and 3, resolving every conflict in the fence. This achieves the minimum possible total cost of exactly 2, matching the expected output.

![Raising just the second board by 2 units resolves the height conflict with its left neighbor while still differing from its right neighbor, achieving the minimum cost.](../images/cf-1221d-make-the-fence-great-again/1786307458539-386954855.png)

*Raising just the second board by 2 units resolves the height conflict with its left neighbor while still differing from its right neighbor, achieving the minimum cost.*

### Example: boards (2,3), (2,10), (2,6)

All 3 boards start at the exact same height of 2, causing conflicts everywhere. Raising the first board by 1 unit and the third board by 1 unit, at a combined cost of 1 times 3 plus 1 times 6, which is exactly 9 rubles, results in heights 3, 2, and 3, where the first and second boards differ, and the second and third boards also differ, resolving every conflict. This achieves the minimum possible total cost of exactly 9, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: raising any single board by more than 2 units is never strictly necessary, since its neighbor's resulting height only ever takes 1 of 3 possible values, and raising just enough to differ from all 3 options never requires exceeding a raise of 2 units.  
>   
> Observation 2: this means every board only ever needs to consider exactly 3 possible raise amounts, 0, 1, or 2 units, drastically shrinking the space of choices that need to be tracked.  
>   
> Observation 3: processing boards left to right, and tracking the minimum total cost achievable for each of the current board's 3 possible raise amounts, correctly builds up the answer, since each board's valid choices only depend on the immediately previous board's chosen raise amount.  
>   
> Observation 4: the final answer is simply the minimum cost found among the last board's 3 possible raise amounts after processing every board.

![Tracking the minimum cost for each of a board's 3 possible raise amounts, moving left to right, directly builds up the true minimum total cost.](../images/cf-1221d-make-the-fence-great-again/1786307460188-456344169.png)

*Tracking the minimum cost for each of a board's 3 possible raise amounts, moving left to right, directly builds up the true minimum total cost.*

This turns the whole problem into a dynamic programming sweep with exactly 3 tracked states per board, transitioning based on which combinations of raise amounts avoid a height clash with the previous board.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every possible combination of raise amounts across every single board, checking each complete combination for validity and tracking the cheapest one found.

### Step by step algorithm

- For every board, consider every possible raise amount it could be given, even amounts beyond what might seem necessary.
- For every complete combination of raise amounts across all boards, check whether every pair of adjacent boards ends up with differing heights.
- Compute the total cost of every valid combination found.
- Track the smallest total cost found across every valid combination explored.

![Trying every possible combination of raise amounts across every board works correctly in principle but explores an enormous number of unnecessary possibilities.](../images/cf-1221d-make-the-fence-great-again/1786307461756-703218535.png)

*Trying every possible combination of raise amounts across every board works correctly in principle but explores an enormous number of unnecessary possibilities.*

**python**

```python
def brute_force(n, boards):
    # Try every possible combination of raise amounts across every
    # board, checking each complete combination for validity.
    # This becomes entirely impractical almost immediately, since
    # the number of possible combinations grows exponentially with
    # the number of boards and the range of raise amounts considered.
    pass
```

**java**

```java
static long bruteForce(int n, int[][] boards) {
    // Try every possible combination of raise amounts across every
    // board, checking each complete combination for validity.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, vector<pair<int,int>>& boards) {
    // Try every possible combination of raise amounts across every
    // board, checking each complete combination for validity.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 0;
}
```

### Why the code is written this way

- Every possible raise amount is considered for every single board, without initially limiting the range of amounts explored.
- Every complete combination across all boards is directly checked for validity before its total cost is even considered.
- This approach explores a number of combinations that grows explosively with both the number of boards and the range of amounts considered.

---

## Analyze the Brute Force

This method is correct in principle but entirely impractical, since the number of possible combinations of raise amounts across every board grows exponentially, making direct exploration completely infeasible well before reaching even a small number of boards.

> **Time and Space Complexity**
> 
> Time: exponential in the number of boards, entirely impractical for real inputs.  
> Space: grows just as rapidly, tracking every explored combination.

The key insight that makes this problem tractable is recognizing that only 3 raise amounts ever need to be considered per board, transforming an exponential exploration into a simple, efficient dynamic programming sweep.

---

## Optimize the Solution

Track the minimum total cost for each of the first board's 3 possible raise amounts, then process every subsequent board, updating the minimum cost for each of its 3 possible raise amounts based on whichever of the previous board's raise amounts avoids a height clash.

- Initialize the cost for the first board's 3 possible raise amounts directly from its own raising cost per unit.
- For every subsequent board, and for each of its 3 possible raise amounts, check every one of the previous board's 3 possible raise amounts.
- Whenever a previous raise amount would not cause a height clash with the current board's candidate raise amount, consider it as a valid predecessor, taking the minimum cost among all valid predecessors.
- After processing every board, the final answer is the minimum cost found among the last board's 3 possible raise amounts.

---

## Optimized Solution

### Dry run for boards (2,4), (2,1), (3,5)

For the first board, the costs for raising by 0, 1, or 2 units are 0, 4, and 8 respectively. For the second board, checking every combination against the first board's costs reveals that raising the second board by 1 unit, avoiding a clash with the first board raised by 0 units, achieves a cost of exactly 1. Continuing to the third board, checking every combination against the second board's costs reveals that leaving the third board unraised, avoiding a clash with the second board raised by 2 units, achieves a total cost of exactly 2, matching the expected output.

### Why This Works

Since raising any board by more than 2 units is never strictly necessary, given that its neighbor only ever takes 1 of 3 possible resulting heights, restricting every board to exactly 3 possible raise amounts loses no valid optimal solutions. Correctly tracking the minimum cost for each raise amount, and only transitioning between combinations that avoid a height clash, guarantees that every valid configuration is considered, and the true minimum total cost is always found among the final board's 3 tracked possibilities.

![Restricting every board to exactly 3 possible raise amounts loses no valid optimal solutions, since any neighbor only ever takes 1 of these same 3 possibilities.](../images/cf-1221d-make-the-fence-great-again/1786307463360-701668379.png)

*Restricting every board to exactly 3 possible raise amounts loses no valid optimal solutions, since any neighbor only ever takes 1 of these same 3 possibilities.*

### Code walkthrough

**python**

```python
def solve(n, boards):
    INF = float('inf')
    a0, b0 = boards[0]
    dp = [k * b0 for k in range(3)]

    for i in range(1, n):
        a, b = boards[i]
        prev_a = boards[i - 1][0]
        new_dp = [INF] * 3
        for k in range(3):
            best = INF
            for kp in range(3):
                if a + k != prev_a + kp:
                    best = min(best, dp[kp])
            new_dp[k] = k * b + best
        dp = new_dp

    return min(dp)
```

**java**

```java
static long solve(int n, int[][] boards) {
    // Track the minimum cost for each of 3 possible raise amounts
    // per board, transitioning only between combinations that avoid
    // a height clash with the previous board.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(int n, vector<pair<int,int>>& boards) {
    // Track the minimum cost for each of 3 possible raise amounts
    // per board, transitioning only between combinations that avoid
    // a height clash with the previous board.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since every board only ever tracks exactly 3 possible raise amounts, and each transition only ever checks a fixed 3 by 3 combination of possibilities against the previous board, this approach already runs in time directly proportional to the number of boards, matching the theoretical lower bound since every board must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every board's 3 possible raise amount costs are correctly computed, taking the minimum among the very last board's 3 tracked costs is already the simplest possible way to determine the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every combination of raise amounts) | Exponential, entirely impractical | Exponential, entirely impractical | Correct in principle but infeasible for any real input. |
| Optimized (3 state dynamic programming per board) | O(n) with a small constant factor of 9 | O(1) | The expected answer, cleanly demonstrating a bounded state space dynamic programming reduction. |

---

## Key Takeaways

The core idea is that raising any board by more than 2 units is never necessary, since any neighbor's resulting height only ever falls into 1 of 3 possible values, allowing a small, fixed size dynamic programming table to correctly and efficiently track the minimum cost for every board.

### Common Mistakes

- Assuming a board might need to be raised by more than 2 units, unnecessarily expanding the state space and losing efficiency.
- Forgetting to check every combination of the current and previous board's raise amounts, potentially missing a valid transition.
- Not correctly initializing the very first board's 3 possible raise amount costs before beginning the main sweep.
- Reading the final answer from the wrong location, forgetting it should be the minimum among the last board's 3 tracked costs, not just 1 of them.

### Edge Cases

| Case | Detail |
|---|---|
| A fence that is already great with no adjacent height clashes | The minimum cost correctly comes out to exactly 0, requiring no raises at all. |
| A single board, with n equal to 1 | No adjacent pairs exist at all, so the minimum cost is always exactly 0. |
| Every board sharing the exact same starting height | Requires careful alternating raise choices across the entire fence to resolve every conflict. |
| Boards with very high raising costs concentrated in specific positions | The dynamic programming naturally avoids raising expensive boards whenever a cheaper neighboring board can be raised instead. |

### Interview Tips

This problem rewards recognizing the crucial bounding argument that restricts the number of raise amounts ever worth considering to just 3, a key insight that transforms an apparently unbounded optimization problem into a small, efficient dynamic programming table. Clearly explaining why exceeding a raise of 2 units is never beneficial demonstrates careful and precise reasoning about the problem's true underlying structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if boards further apart than immediate neighbors also needed to differ, think about how the state space and transition logic would need to expand significantly to account for these additional constraints.  
>   
> If they say can you also reconstruct which specific boards were raised and by how much, think about tracking, alongside each board's minimum cost per raise amount, which specific previous raise amount was chosen, then reconstructing backward.  
>   
> If they say what if raising a board had a nonlinear cost instead of a fixed cost per unit, think about how the bounding argument limiting raises to just 3 amounts might no longer hold, requiring a different approach entirely.

### Interview Follow up Questions

- How would you also reconstruct which specific boards were raised, and by how much, to achieve the minimum cost?
- What if non adjacent boards further apart also needed to differ in height, how would the approach need to change?
- Can you formally justify why raising a board by more than 2 units is never necessary?
- What if the cost of raising a board were nonlinear instead of a fixed cost per unit, how would this affect the bounding argument?

### Pattern Connections

- Dynamic programming with a small, bounded state space per element, a recurring pattern whenever a problem can be proven to never require exploring beyond a handful of meaningful choices.
- Adjacent constraint satisfaction problems, where only immediate neighbors matter, allowing efficient left to right processing.
- Cost minimization under local constraints, a common theme across many array based optimization problems solvable through dynamic programming.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time with a small constant factor of 9 combinations checked per board, using O(1) additional space beyond the current board's 3 tracked costs.

---

## Final Summary

- Pattern: dynamic programming with exactly 3 tracked states per board, since raising beyond 2 units is never necessary.
- Core Idea: every board only ever needs to consider raise amounts of 0, 1, or 2 units to resolve any conflict with its neighbor.
- Time: O(n) for the optimized method, compared to exponential time for the brute force.
- Space: O(1) for the optimized method.
- Most Important Observation: since a neighbor also only ever takes 1 of 3 possible raise amounts, checking all 9 combinations always finds a valid choice.
- Interview Difficulty: advanced, requiring the key bounding argument that limits the state space to just 3 possibilities per board.
- One line memory trick: track cost per 3 raise amounts per board, transition avoiding height clashes, answer is the minimum at the last board.

---

# Practice in the code editor

## Problem

You have a fence consisting of n vertical boards. The width of each board is 1. The height of the i-th board is a_i.

The fence is great if there is no pair of adjacent boards with the same height. More formally, the fence is great if and only if a_{i-1} != a_i for every i from 2 to n.

You can increase the height of the i-th board by 1, paying b_i rubles for it. Each board can be increased any number of times (possibly zero). Heights can never be decreased. Calculate the minimum number of rubles you have to spend to make the fence great. You have to answer q independent queries.

A fence with a single board is always great.

Input format: The first line contains an integer q, the number of queries. Each query starts with a line containing n, the number of boards. Each of the next n lines contains two integers a_i and b_i, the height of the i-th board and the price of increasing it by 1.

Output format: For each query print one integer on its own line, the minimum number of rubles needed.

## Examples

**Example 1**

```
Input:  q = 1, boards = [[2,4],[2,1],[3,5]]
Output: 2
```

Increase the second board twice (cost 2 * 1 = 2): the heights become 2, 4, 3 and no adjacent heights are equal. Increasing it only once gives 2, 3, 3, which is not great, and changing any other board costs at least 4.
**Example 2**

```
Input:  q = 1, boards = [[2,3],[2,10],[2,6]]
Output: 9
```

Increase the first board once (cost 3) and the third board once (cost 6): heights 3, 2, 3. The total cost is 9, which is cheaper than touching the middle board.

## Constraints

- `1 <= q <= 3 * 10^5`
- `1 <= n <= 3 * 10^5`
- `1 <= a_i, b_i <= 10^9`
- `The sum of n over all queries does not exceed 3 * 10^5`
- `The answer for each query does not exceed 10^18`

## Hints

<details><summary>Hint 1</summary>

Raising a board by more than 2 units is never necessary.

</details>

<details><summary>Hint 2</summary>

Track the minimum cost for each of 3 possible raise amounts (0, 1, 2) per board.

</details>

<details><summary>Hint 3</summary>

Transition between boards only through combinations that avoid a height clash.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;
    while (q--) {
        int n;
        cin >> n;
        vector<pair<long long,long long>> boards(n);
        for (auto &b : boards) cin >> b.first >> b.second;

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
        int q = sc.nextInt();
        while (q-- > 0) {
            int n = sc.nextInt();
            long[][] boards = new long[n][2];
            for (int i = 0; i < n; i++) { boards[i][0] = sc.nextLong(); boards[i][1] = sc.nextLong(); }

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    q = int(input())
    for _ in range(q):
        n = int(input())
        boards = [tuple(map(int, input().split())) for _ in range(n)]

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const q = parseInt(lines[idx++]);
for (let tc = 0; tc < q; tc++) {
  const n = parseInt(lines[idx++]);
  const boards = [];
  for (let i = 0; i < n; i++) boards.push(lines[idx++].split(' ').map(Number));

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
3
2 4
2 1
3 5
```

Expected output:

```
2
```
**Test 2**

Input:

```
1
3
2 3
2 10
2 6
```

Expected output:

```
9
```

