# Orac and Models

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: dynamic-programming, number-theory, arrays · Category: Sorting And Searching

> Find the longest chain of model numbers connected by a multiple relationship with strictly increasing sizes, using divisor chain dynamic programming.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1350c-orac-and-models  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1350c-orac-and-models

## Problem Statement

There are n models, numbered 1 through n, each with a given size. An arrangement of chosen models is considered beautiful if, for every 2 consecutive chosen models in the arrangement, the later model's number is an exact multiple of the earlier model's number, and the later model's size is strictly greater than the earlier model's size. Find the maximum number of models that can be included in such a beautiful arrangement.

![A beautiful arrangement chains models together where each later model's number is a multiple of the earlier one's, and its size is strictly larger.](../images/cf-1350c-orac-and-models/1786397107836-486889213.png)

*A beautiful arrangement chains models together where each later model's number is a multiple of the earlier one's, and its size is strictly larger.*

| Field | Detail |
|---|---|
| Problem Summary | Find the longest chain of model numbers where each later number is a multiple of the one before it, and its size strictly increases along the chain. |
| Input | The count of models, followed by each model's size, indexed starting from 1. |
| Output | The maximum length of a beautiful arrangement. |
| Constraints | The number of models stays large enough that checking every possible pair directly is far too slow. |
| Requirements | Both the divisibility relationship between consecutive positions and the strict size increase must hold together. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Divisor chain dynamic programming, recognizing this as a longest chain problem similar to longest increasing subsequence, but restricted to positions connected by a multiple relationship instead of any later position. |
| Difficulty | Advanced |
| Tags | Dynamic Programming, Number Theory, Arrays |
| Interview Focus | Recognizing when a chain building problem's connections are restricted by a structural relationship, here divisibility, and exploiting that structure to visit far fewer position pairs than a full quadratic scan would require. |

---

## Understand the Problem

Since a beautiful arrangement only ever connects a position to another position that is an exact multiple of it, the best possible chain ending at any given position depends only on the best chains ending at its divisors, not on every earlier position in general. This mirrors a longest increasing subsequence style problem, but with the allowed transitions restricted specifically to divisor relationships.

> **A Simple Way to Picture This**
> 
> Picture every model number connected only to its multiples, like 2 connecting to 4, 6, and 8, and building the longest possible increasing size path through this restricted web of connections.

---

## Understand with Examples

### Example: sizes 3, 6, 7, 7, 3, 3 for models 1 through 6

Starting a chain at model 1 with size 3, moving to model 2, a multiple of 1, with size 6, which is larger, then moving to model 4, a multiple of 2, with size 7, also larger, gives a beautiful arrangement of 3 models. No longer valid chain exists here, since extending further would require a multiple of 4 within range whose size still increases, and none exists, making 3 the best possible answer.

![Chaining through models 1, 2, and 4, each a multiple of the one before it with a strictly larger size, gives the longest beautiful arrangement here.](../images/cf-1350c-orac-and-models/1786397110073-58176804.png)

*Chaining through models 1, 2, and 4, each a multiple of the one before it with a strictly larger size, gives the longest beautiful arrangement here.*

### Example: why divisibility alone is not enough

Even though model 6 is a multiple of model 2, chaining from model 2 with size 6 to model 6 with size 3 fails, since size 3 is not strictly larger than size 6, illustrating that both the divisibility condition and the strict size increase must hold together for a connection to be valid.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a beautiful arrangement only ever connects a position to 1 of its multiples, never to an arbitrary later position.  
>   
> Observation 2: this means the best chain length ending at any position only depends on the best chain lengths ending at that position's divisors.  
>   
> Observation 3: processing positions in increasing order, and for each 1, updating every 1 of its multiples within range, correctly propagates chain information forward.  
>   
> Observation 4: each update only applies when the current position's size is strictly smaller than its multiple's size, preserving the required strict increase.  
>   
> Observation 5: the final answer is simply the best chain length found across every single position.

![Processing each position and updating every 1 of its multiples, only when sizes strictly increase, correctly builds every valid beautiful arrangement.](../images/cf-1350c-orac-and-models/1786397111809-65261414.png)

*Processing each position and updating every 1 of its multiples, only when sizes strictly increase, correctly builds every valid beautiful arrangement.*

This turns the problem into a single dynamic programming pass, visiting each position's multiples instead of every possible pair.

---

## Brute Force Solution

A brute force approach might check every possible pair of positions directly, verifying whether 1 divides the other and whether their sizes strictly increase, building a dynamic programming table from these pairwise checks.

### Step by step algorithm

- Start every position's best chain length at 1, representing that position alone.
- For every pair of positions where the later one exceeds the earlier one, check whether the later position's number is a multiple of the earlier one.
- If so, and the later position's size is strictly greater than the earlier position's size, consider extending the earlier position's best chain length by 1.
- Update the later position's best chain length if this extension improves it.
- Report the largest best chain length found across every position.

![Checking every possible pair of positions directly repeats work that visiting only actual multiples would avoid entirely.](../images/cf-1350c-orac-and-models/1786397113418-828558275.png)

*Checking every possible pair of positions directly repeats work that visiting only actual multiples would avoid entirely.*

**python**

```python
def brute_force(s):
    n = len(s)
    dp = [1] * (n + 1)

    for i in range(1, n + 1):
        for j in range(1, i):
            if i % j == 0 and s[j - 1] < s[i - 1]:
                dp[i] = max(dp[i], dp[j] + 1)

    return max(dp[1:])
```

**java**

```java
static int bruteForce(int[] s) {
    int n = s.length;
    int[] dp = new int[n + 1];
    Arrays.fill(dp, 1);

    for (int i = 1; i <= n; i++) {
        for (int j = 1; j < i; j++) {
            if (i % j == 0 && s[j - 1] < s[i - 1]) {
                dp[i] = Math.max(dp[i], dp[j] + 1);
            }
        }
    }

    int best = 0;
    for (int i = 1; i <= n; i++) best = Math.max(best, dp[i]);
    return best;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& s) {
    int n = s.size();
    vector<int> dp(n + 1, 1);

    for (int i = 1; i <= n; i++) {
        for (int j = 1; j < i; j++) {
            if (i % j == 0 && s[j - 1] < s[i - 1]) {
                dp[i] = max(dp[i], dp[j] + 1);
            }
        }
    }

    return *max_element(dp.begin() + 1, dp.end());
}
```

### Why the code is written this way

- Every possible pair is checked directly, guaranteeing correctness by exhaustive comparison.
- Checking both the divisibility and size conditions together matches the problem's own requirement exactly.
- This approach works correctly, but checking every pair, including the vast majority that are not actually multiples, becomes far too slow once the model count grows large.

---

## Analyze the Brute Force

Checking every possible pair of positions means the total work grows with the square of the model count, which becomes impractical once that count grows large, especially since the vast majority of these pairs are not actually connected by a multiple relationship at all, and so contribute nothing useful to the search.

> **Time and Space Complexity**
> 
> Time: O(model count squared), from checking every pair.  
> Space: O(model count), for the dynamic programming table.

This motivates visiting only actual multiples of each position instead of every possible pair.

---

## Optimize the Solution

Process every position from 1 to n in increasing order, and for each 1, walk forward only to its actual multiples within range, updating each multiple's best chain length whenever the current position's size is strictly smaller than that multiple's size.

![Walking forward only to actual multiples of each position, instead of checking every later position, replaces the full pairwise search.](../images/cf-1350c-orac-and-models/1786397115062-582839511.png)

*Walking forward only to actual multiples of each position, instead of checking every later position, replaces the full pairwise search.*

- Start every position's best chain length at 1.
- Process positions from 1 to n in increasing order.
- For each position, walk forward through its multiples within range, 1 step of that position's value at a time.
- For each such multiple, if the current position's size is strictly smaller than the multiple's size, consider extending the current position's best chain length by 1 into that multiple.
- Track the largest best chain length seen across every position, and report it as the final answer.

---

## Optimized Solution

### Dry run for sizes 3, 6, 7, 7, 3, 3

Processing position 1 with size 3, its multiples are 2, 3, 4, 5, 6. Since 3 is smaller than every 1 of their sizes except position 5 and 6, positions 2, 3, and 4 all get their best chain length updated to 2. Processing position 2 with size 6 and best chain length 2, its multiples are 4 and 6. Since 6 is smaller than position 4's size of 7, position 4's best chain length updates to 3, the best result found overall.

### Why This Works

Since a beautiful arrangement only ever connects a position to 1 of its actual multiples, and every position is processed before any of its multiples are ever visited, propagating each position's best chain length forward only to its multiples correctly builds every valid beautiful arrangement, while completely skipping the vast majority of position pairs that could never have been connected in the first place.

### Code walkthrough

**python**

```python
def solve(s):
    n = len(s)
    dp = [1] * (n + 1)

    for j in range(1, n + 1):
        i = 2 * j
        while i <= n:
            if s[j - 1] < s[i - 1]:
                dp[i] = max(dp[i], dp[j] + 1)
            i += j

    return max(dp[1:])
```

**java**

```java
static int solve(int[] s) {
    int n = s.length;
    int[] dp = new int[n + 1];
    Arrays.fill(dp, 1);

    for (int j = 1; j <= n; j++) {
        for (int i = 2 * j; i <= n; i += j) {
            if (s[j - 1] < s[i - 1]) {
                dp[i] = Math.max(dp[i], dp[j] + 1);
            }
        }
    }

    int best = 0;
    for (int i = 1; i <= n; i++) best = Math.max(best, dp[i]);
    return best;
}
```

**cpp**

```cpp
int solve(vector<int>& s) {
    int n = s.size();
    vector<int> dp(n + 1, 1);

    for (int j = 1; j <= n; j++) {
        for (int i = 2 * j; i <= n; i += j) {
            if (s[j - 1] < s[i - 1]) {
                dp[i] = max(dp[i], dp[j] + 1);
            }
        }
    }

    return *max_element(dp.begin() + 1, dp.end());
}
```

---

## Further Optimization (If Possible)

Since each position's multiples are visited a total number of times across the entire scan proportional to the harmonic sum of the model count, which grows only slightly faster than linearly, this approach already runs close to optimal, dominated only by this naturally small harmonic total.

> **Why There Is Only One Real Rule Here**
> 
> Every position must be examined at least once to determine its own base chain length, so no approach can skip fewer than 1 pass over every position.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every pair of positions) | O(model count squared) | O(model count) | Correct but far too slow once the model count grows large. |
| Divisor chain dynamic programming | O(model count times the logarithm of the model count) | O(model count), for the dynamic programming table | The expected and correct approach, visiting only actual multiples. |

---

## Key Takeaways

The core idea is that a chain building problem restricted by a structural relationship, here divisibility, only needs to propagate information along that specific structure, letting a harmonic sum style scan replace a full quadratic search over every possible pair.

### Common Mistakes

- Checking every later position instead of only actual multiples, falling back into the slow quadratic approach.
- Forgetting to also enforce the strict size increase condition alongside the divisibility condition.
- Processing positions out of increasing order, breaking the guarantee that a position's own best chain length is finalized before its multiples are updated from it.
- Off by 1 errors when starting the multiple walk, such as beginning at the position itself rather than at twice its value.

### Edge Cases

| Case | Detail |
|---|---|
| Only 1 model given | Correctly results in an answer of 1, since a single model always forms a valid arrangement by itself. |
| Every model sharing the identical size | Correctly results in an answer of 1, since no strict size increase is ever possible between any pair. |
| Sizes strictly increasing by position number directly | Correctly allows long chains wherever the divisibility relationship also happens to hold. |
| A model with no multiples within range | Correctly handled, since that position simply never gets to extend any chain forward. |

### Interview Tips

This problem rewards recognizing that restricting a chain building problem's connections to a specific structural relationship, here divisibility, lets far fewer position pairs be visited than a naive quadratic search would require. Clearly explaining why processing positions in increasing order guarantees correctness, since every position's chain length is finalized before it propagates forward, demonstrates a solid grasp of dependency ordering in dynamic programming.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the connection needed to be any common factor relationship, not strictly a multiple, think about how the harmonic sum efficiency argument would no longer directly apply.  
>   
> If they say what if sizes needed to be non-decreasing instead of strictly increasing, think about how the update condition alone would need to change, not the overall structure.  
>   
> If they say can you also reconstruct 1 actual longest beautiful arrangement, think about how tracking each position's predecessor during the updates would answer that directly.

### Interview Follow up Questions

- How would this approach change if the connection required any shared factor rather than strict divisibility?
- How would you reconstruct an actual longest beautiful arrangement, not just its length?
- What would change if sizes needed to be non-decreasing instead of strictly increasing along the chain?
- How would you adapt this approach if model numbers could be queried and updated dynamically over time?

### Pattern Connections

- Divisor chain dynamic programming, a recurring technique whenever a chain building problem's valid connections follow a divisibility relationship.
- Harmonic sum traversal, a common efficiency argument whenever every position visits its own multiples across a full scan.
- Longest increasing subsequence style reasoning, a foundational pattern across many chain and sequence length maximization problems.

> **Complexity Summary**
> 
> The divisor chain dynamic programming approach runs in O(model count times the logarithm of the model count) time, using O(model count) space for the dynamic programming table.

---

## Final Summary

- Pattern: divisor chain dynamic programming for a structurally restricted longest chain problem.
- Core Idea: a position's best chain length only needs to propagate forward to its actual multiples, never to every later position.
- Time: O(model count times the logarithm of the model count), from the harmonic sum of multiple visits.
- Space: O(model count), for the dynamic programming table.
- Most Important Observation: both the divisibility relationship and the strict size increase must hold together for a valid connection.
- Interview Difficulty: advanced, a rewarding exercise in exploiting structural restrictions on chain connections.
- One line memory trick: for each position, update only its actual multiples, whenever the size strictly increases.

---

# Practice in the code editor

## Problem

There are n models in the shop numbered from 1 to n, with sizes s_1, s_2, ..., s_n.

Orac will buy some of the models and will arrange them in the order of increasing numbers (indices, not sizes).

Orac thinks that the obtained arrangement is beautiful if for any two adjacent models with indices i_j and i_(j+1) (note that i_j < i_(j+1), because Orac arranged them properly), i_(j+1) is divisible by i_j and s_(i_j) < s_(i_(j+1)).

For example, for 6 models with sizes {3, 6, 7, 7, 7, 7}, he can buy models with indices 1, 2 and 6, and the obtained arrangement will be beautiful. An arrangement with exactly one model is also considered beautiful.

Orac wants to know the maximum number of models that he can buy.

The original Codeforces problem has several test cases per input; this version reads a single test case.

Input format: the first line contains an integer n. The second line contains n integers s_1, s_2, ..., s_n separated by spaces.

Output format: print a single integer, the maximum number of models in a beautiful arrangement.

## Examples

**Example 1**

```
Input:  n = 6, s = [3,6,7,7,3,3]
Output: 3
```

Take indices 1, 2 and 4: 2 is divisible by 1 and 4 is divisible by 2, and the sizes 3 < 6 < 7 increase. No beautiful arrangement has 4 models.
**Example 2**

```
Input:  n = 5, s = [5,4,3,2,1]
Output: 1
```

Sizes strictly decrease with the index, so no two models can be adjacent in a beautiful arrangement and the answer is 1.

## Constraints

- `1 <= n <= 10^5`
- `1 <= s_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A beautiful arrangement only ever connects a position to 1 of its actual multiples.

</details>

<details><summary>Hint 2</summary>

Process positions in increasing order and propagate each one's best chain length to its multiples.

</details>

<details><summary>Hint 3</summary>

Only update a multiple when the current position's size is strictly smaller than that multiple's size.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> s(n);
    for (auto &v : s) cin >> v;

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] s = new int[n];
        for (int i = 0; i < n; i++) s[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    s = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const s = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
6
3 6 7 7 3 3
```

Expected output:

```
3
```

