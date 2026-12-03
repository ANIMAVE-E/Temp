# Pairs

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: graph-theory, dfs, greedy · Category: Graph Theory Bfs Dfs

> Determine whether 2 distinct integers exist covering every given pair, using a fixed candidate restriction derived from the unavoidable constraint of the first pair.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1169b-pairs  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1169b-pairs

## Problem Statement

A given number of pairs of integers are provided, every integer ranging between 1 and a given upper bound. Determine whether there exist 2 distinct chosen integers such that every single given pair contains at least 1 of these 2 chosen integers among its 2 elements.

![Every given pair must contain at least 1 of the 2 chosen integers among its own 2 elements for the answer to be positive.](../images/cf-1169b-pairs/1786345600971-276318080.png)

*Every given pair must contain at least 1 of the 2 chosen integers among its own 2 elements for the answer to be positive.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether 2 distinct integers exist such that every given pair contains at least 1 of them. |
| Input | The upper bound on integer values, the number of pairs, and the pairs themselves. |
| Output | Yes if 2 such covering integers exist, No otherwise. |
| Constraints | Up to 3e5 for both the upper bound and the number of pairs, with every pair containing 2 distinct integers. |
| Requirements | Both chosen integers must be distinct, and every single given pair must contain at least 1 of them. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Fixed candidate restriction using the very first given pair, since 1 of the 2 chosen covering integers must always appear within that specific pair, letting only a small handful of candidate combinations ever need to be directly verified. |
| Difficulty | Intermediate |
| Tags | Graph Theory, DFS, Greedy |
| Interview Focus | Recognizing that the very first given pair itself must be covered by the 2 chosen integers, meaning 1 of the 2 chosen integers is always guaranteed to be 1 of that first pair's own 2 elements, which immediately narrows the search down to trying only a small constant number of candidate combinations rather than every possible pair of integers. |

---

## Understand the Problem

Since every single given pair, including the very first 1, must contain at least 1 of the 2 chosen covering integers, at least 1 of the 2 chosen integers must be exactly 1 of the first pair's own 2 elements. This means only 2 possible choices ever need to be tried for 1 of the covering integers, the first pair's first element or its second element. For each of these 2 fixed choices, the other covering integer is determined by finding the very first later pair that does not already contain the fixed choice, since that pair must then be covered by the 2nd chosen integer instead, leaving only its own 2 elements as valid candidates for that 2nd integer.

> **A Simple Way to Picture This**
> 
> Picture the very first given pair as an unavoidable clue, since 1 of the 2 chosen covering integers absolutely must be hiding somewhere within it. Trying each of the first pair's own 2 possible values in turn, and then quickly figuring out what the other covering integer would need to be from the next pair that clue does not already cover, narrows the entire search down to just a few direct checks.

---

## Understand with Examples

### Example: pairs (1,2), (2,3), (3,4), (4,5)

The first pair is (1,2), so 1 of the 2 chosen covering integers must be either 1 or 2. Trying the choice of 2 first, the next pair not already containing 2 is (3,4), meaning the 2nd covering integer must be either 3 or 4. Trying 4 specifically, checking every given pair confirms that each one contains either 2 or 4, correctly identifying 2 and 4 as a valid covering pair, matching the expected positive result.

![The very first given pair narrows down 1 of the 2 covering integers to just 2 possible choices, and the next uncovered pair further narrows down the 2nd.](../images/cf-1169b-pairs/1786345602944-42389642.png)

*The very first given pair narrows down 1 of the 2 covering integers to just 2 possible choices, and the next uncovered pair further narrows down the 2nd.*

### Example: pairs (1,2), (1,3), (1,4), (2,3), (2,4), (3,4)

Trying every combination derived from the first pair's own elements, 1 and 2, along with the subsequent uncovered pairs, none of the resulting candidate combinations manage to cover every single given pair, correctly leading to the expected negative result, since no 2 integers can ever cover this particular fully saturated set of pairs.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since every given pair must be covered, the very first given pair itself provides an unavoidable constraint, forcing 1 of the 2 chosen covering integers to be exactly 1 of that first pair's own 2 elements.  
>   
> Observation 2: fixing 1 covering integer to 1 of these 2 possible choices, the 2nd covering integer is then forced by whichever later pair is first found not to already contain the fixed choice, since that specific later pair's own 2 elements become the only remaining valid candidates.  
>   
> Observation 3: this reasoning produces only a small constant number of total candidate combinations to check, regardless of how many pairs or how large the integer range actually is.  
>   
> Observation 4: each candidate combination can be directly verified by scanning through every given pair once, checking whether at least 1 of the 2 candidate integers appears in each one.  
>   
> Observation 5: reporting a positive result as soon as any candidate combination successfully verifies, or a negative result once every candidate combination has been tried and failed, fully answers the question.

![The first given pair narrows the search down to only a small constant number of candidate combinations, each directly verifiable with a single full pass through the pairs.](../images/cf-1169b-pairs/1786345604523-63475317.png)

*The first given pair narrows the search down to only a small constant number of candidate combinations, each directly verifiable with a single full pass through the pairs.*

This turns the problem into generating a small handful of candidate covering integer combinations derived from the first pair, then directly verifying each one against every given pair.

---

## Brute Force Solution

A more roundabout way to solve this is to try every single possible pair of distinct integers within the given range directly, checking for each one whether it successfully covers every given pair.

### Step by step algorithm

- Generate every possible pair of distinct integers within the given upper bound.
- For every generated candidate pair, scan through every given pair, checking whether at least 1 of the 2 candidate integers appears in each one.
- Report a positive result as soon as any candidate pair successfully covers every given pair.
- Report a negative result only after every possible candidate pair has been tried and failed.

![Trying every possible pair of distinct integers directly works correctly but scales with the square of the integer range multiplied by the number of given pairs, becoming completely impractical for larger inputs.](../images/cf-1169b-pairs/1786345606106-831024036.png)

*Trying every possible pair of distinct integers directly works correctly but scales with the square of the integer range multiplied by the number of given pairs, becoming completely impractical for larger inputs.*

**python**

```python
def brute_force(n, pairs):
    for x in range(1, n + 1):
        for y in range(x + 1, n + 1):
            if all(a == x or b == x or a == y or b == y for a, b in pairs):
                return True
    return False
```

**java**

```java
static boolean bruteForce(int n, int[][] pairs) {
    // Try every possible pair of distinct integers directly,
    // checking full coverage for each candidate.
    // Omitted here for brevity, mirrors the approach above.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(int n, vector<pair<int,int>>& pairs) {
    // Try every possible pair of distinct integers directly,
    // checking full coverage for each candidate.
    // Omitted here for brevity, mirrors the approach above.
    return false;
}
```

### Why the code is written this way

- Every possible pair of distinct integers within the given range is generated using a nested loop.
- Each candidate pair is directly checked against every given pair for full coverage.
- The search stops as soon as any candidate pair successfully covers every given pair.

---

## Analyze the Brute Force

This method is correct, but trying every possible pair of distinct integers leads to a running time that scales with the square of the integer range multiplied by the number of given pairs, which becomes completely impractical given this problem's limits of up to 3e5 for both the integer range and the number of pairs.

> **Time and Space Complexity**
> 
> Time: O(integer range squared times pair count), from checking every possible candidate pair directly.  
> Space: O(pair count) for storing the given pairs.

Since the very first given pair already restricts 1 of the 2 covering integers to just 2 possible choices, there is no need to ever try every possible pair of distinct integers across the entire range.

---

## Optimize the Solution

Restrict 1 of the 2 covering integers to 1 of the first given pair's own 2 elements, determine the 2nd covering integer from the first later pair not already containing that fixed choice, and directly verify each resulting small candidate combination against every given pair.

- Extract the 2 elements of the very first given pair as the only 2 possible choices for 1 of the covering integers.
- For each of these 2 fixed choices, scan through the given pairs to find the first 1 not already containing that choice.
- Use this found pair's own 2 elements as the only 2 possible candidates for the 2nd covering integer.
- Directly verify each resulting small candidate combination against every given pair, reporting a positive result as soon as any candidate succeeds.

---

## Optimized Solution

### Dry run for pairs (1,2), (2,3), (3,4), (4,5)

Fixing the 1st covering integer as 2, from the first pair, the first later pair not containing 2 is (3,4), giving 3 and 4 as the only 2 candidates for the 2nd covering integer. Testing 4 specifically, every given pair is directly checked and confirmed to contain either 2 or 4, correctly identifying this as a fully valid covering combination.

### Why This Works

Since the very first given pair must itself be covered by the 2 chosen integers, 1 of them is always guaranteed to be 1 of that first pair's own 2 elements, fully justifying the restriction to only 2 possible choices for that 1st covering integer. Once fixed, the 2nd covering integer is similarly forced by whichever later pair is first found uncovered by that fixed choice, since that specific pair must then be covered entirely by the 2nd integer, leaving only its own 2 elements as valid candidates. This produces a small, fully exhaustive set of candidate combinations, each directly and efficiently verifiable.

![The first given pair, followed by the first later uncovered pair, together produce a small, fully exhaustive set of candidate covering integer combinations.](../images/cf-1169b-pairs/1786345607651-306434803.png)

*The first given pair, followed by the first later uncovered pair, together produce a small, fully exhaustive set of candidate covering integer combinations.*

### Code walkthrough

**python**

```python
def check(x, y, pairs):
    return all(a == x or b == x or a == y or b == y for a, b in pairs)

def solve(n, pairs):
    a1, b1 = pairs[0]
    for x in (a1, b1):
        y_candidates = []
        for a, b in pairs:
            if a != x and b != x:
                y_candidates = [a, b]
                break
        if not y_candidates:
            y_candidates = [1 if x != 1 else 2]
        for y in y_candidates:
            if y != x and check(x, y, pairs):
                return "YES"
    return "NO"
```

**java**

```java
static boolean check(int x, int y, int[][] pairs) {
    for (int[] p : pairs) {
        if (p[0] != x && p[1] != x && p[0] != y && p[1] != y) return false;
    }
    return true;
}

static String solve(int n, int[][] pairs) {
    int a1 = pairs[0][0], b1 = pairs[0][1];
    for (int x : new int[]{a1, b1}) {
        int[] yc = null;
        for (int[] p : pairs) {
            if (p[0] != x && p[1] != x) {
                yc = new int[]{p[0], p[1]};
                break;
            }
        }
        if (yc == null) yc = new int[]{x != 1 ? 1 : 2};
        for (int y : yc) {
            if (y != x && check(x, y, pairs)) return "YES";
        }
    }
    return "NO";
}
```

**cpp**

```cpp
bool check(int x, int y, vector<pair<int,int>>& pairs) {
    for (auto& [a, b] : pairs) {
        if (a != x && b != x && a != y && b != y) return false;
    }
    return true;
}

string solve(int n, vector<pair<int,int>>& pairs) {
    int a1 = pairs[0].first, b1 = pairs[0].second;
    for (int x : {a1, b1}) {
        vector<int> yc;
        for (auto& [a, b] : pairs) {
            if (a != x && b != x) {
                yc = {a, b};
                break;
            }
        }
        if (yc.empty()) yc = {x != 1 ? 1 : 2};
        for (int y : yc) {
            if (y != x && check(x, y, pairs)) return "YES";
        }
    }
    return "NO";
}
```

---

## Further Optimization (If Possible)

Since only a small constant number of candidate combinations are ever generated, and each one is verified using a single linear pass through the given pairs, this approach already runs in time directly proportional to the number of given pairs, matching the theoretical lower bound since every pair must be read at least once to determine the final answer.

> **Why There Is Only One Real Rule Here**
> 
> Once the restriction to a small constant number of candidates derived from the first given pair is correctly established, directly verifying each one is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible pair of distinct integers) | O(integer range squared times pair count) | O(pair count) | Correct but completely impractical given the problem's constraints. |
| Optimized (candidates restricted by the first pair) | O(pair count) | O(pair count) | The expected answer, exploiting the unavoidable constraint imposed by the first given pair. |

---

## Key Takeaways

The core idea is that the very first given pair unavoidably restricts 1 of the 2 covering integers to just 2 possible choices, and the first later uncovered pair similarly restricts the 2nd, producing a small, fully exhaustive set of candidate combinations that can each be directly and efficiently verified.

### Common Mistakes

- Attempting to try every possible pair of distinct integers directly, leading to a running time far too slow given the problem's constraints.
- Forgetting to try both of the first pair's own 2 elements as the fixed choice, potentially missing a valid covering combination.
- Forgetting the special case where the fixed choice alone already covers every given pair, requiring any arbitrary distinct value as the 2nd covering integer.
- Verifying a candidate combination incorrectly, forgetting that either element of a given pair matching either covering integer is sufficient for that pair to count as covered.

### Edge Cases

| Case | Detail |
|---|---|
| A single covering integer alone already covers every given pair | Correctly handled by allowing any other arbitrary distinct value to serve as the 2nd covering integer. |
| Every given pair sharing the exact same 2 values | Correctly and immediately identified as coverable using those exact 2 shared values. |
| A fully saturated set of pairs covering every possible combination among a small set of values | Correctly identified as impossible, since no 2 values can ever cover every such pair. |
| Only a single given pair present | Correctly and trivially covered by that pair's own 2 elements directly. |

### Interview Tips

This problem rewards recognizing that a seemingly broad search space, every possible pair of integers within a potentially huge range, collapses down to just a small constant number of candidates once the unavoidable constraint imposed by the very first given pair is properly identified. Clearly explaining this restriction argument, rather than jumping straight to a full search, demonstrates efficient problem simplification.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if 3 covering integers were allowed instead of just 2, think about how the clean restriction argument based on the first pair would need to expand considerably, likely requiring a very different overall strategy.  
>   
> If they say can you also report every valid covering combination, not just whether 1 exists, think about how the small set of candidates already generated could each be checked and collected instead of stopping at the first success.  
>   
> If they say what if pairs could contain duplicate values instead of always being distinct, think about how the verification check itself might need to be reconsidered under that relaxed guarantee.

### Interview Follow up Questions

- How would this approach need to change if 3 covering integers were allowed instead of just 2?
- Can you also report every valid covering combination, not just whether at least 1 exists?
- What would happen to this approach if given pairs could contain duplicate values instead of always being distinct?
- Why does the very first given pair guarantee that 1 of the 2 covering integers must be 1 of its own 2 elements?

### Pattern Connections

- Fixed candidate restriction using an unavoidable early constraint, a broadly reusable technique whenever a specific input element forces a small set of possible answer components.
- Set cover style verification, a recurring theme across problems requiring a small chosen set to intersect every given constraint.
- Candidate generation followed by direct verification, a common 2 phase strategy whenever a large search space can be narrowed down to a small handful of provably sufficient candidates.

> **Complexity Summary**
> 
> The optimized method runs in O(pair count) time using a small constant number of candidate checks, with O(pair count) additional space for storing the given pairs.

---

## Final Summary

- Pattern: fixed candidate restriction derived from the unavoidable constraint imposed by the first given pair.
- Core Idea: 1 covering integer must be 1 of the first pair's own 2 elements, and the 2nd is similarly forced by the first later uncovered pair.
- Time: O(pair count) for the optimized restricted candidate approach, compared to O(integer range squared times pair count) for the brute force full search.
- Space: O(pair count) for storing the given pairs during verification.
- Most Important Observation: the very first given pair unavoidably restricts the search down to only a small constant number of candidate combinations.
- Interview Difficulty: intermediate, requiring a clever restriction argument to avoid an otherwise impractical full search.
- One line memory trick: fix 1 covering integer from the first pair, derive the 2nd from the first later uncovered pair, and verify directly.

---

# Practice in the code editor

## Problem

Toad Ivan has m pairs of integers, each integer is between 1 and n, inclusive. The pairs are (a_1, b_1), (a_2, b_2), ..., (a_m, b_m).

He asks you to check whether there exist two integers x and y (1 <= x < y <= n) such that in each given pair at least one integer is equal to x or y.

In other words, choose two different values x and y so that every pair contains x, or contains y, or contains both. Pairs may repeat.

Input format: The first line contains two integers n and m. Each of the next m lines contains two integers a_i and b_i, the i-th pair.

Output format: Print YES if such x and y exist, and NO otherwise.

## Examples

**Example 1**

```
Input:  n = 4, m = 6, pairs = [[1,2],[1,3],[1,4],[2,3],[2,4],[3,4]]
Output: NO
```

These are all six pairs of numbers from 1 to 4. Whatever x and y are chosen, the pair made of the other two numbers contains neither of them, so the answer is NO.
**Example 2**

```
Input:  n = 5, m = 4, pairs = [[1,2],[2,3],[3,4],[4,5]]
Output: YES
```

Choose x = 2 and y = 4. The pairs (1,2) and (2,3) contain 2, and the pairs (3,4) and (4,5) contain 4.

## Constraints

- `2 <= n <= 3 * 10^5`
- `1 <= m <= 3 * 10^5`
- `1 <= a_i, b_i <= n`
- `a_i != b_i`

## Hints

<details><summary>Hint 1</summary>

The first pair must itself be covered, so one covering integer is one of its two elements.

</details>

<details><summary>Hint 2</summary>

Try both elements of the first pair as the fixed choice.

</details>

<details><summary>Hint 3</summary>

The second covering integer is determined by the first later pair not containing the fixed choice.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<pair<int,int>> pairs(m);
    for (auto &p : pairs) cin >> p.first >> p.second;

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
        int n = sc.nextInt(), m = sc.nextInt();
        int[][] pairs = new int[m][2];
        for (int i = 0; i < m; i++) {
            pairs[i][0] = sc.nextInt();
            pairs[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    pairs = [tuple(map(int, input().split())) for _ in range(m)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m] = lines[idx++].split(' ').map(Number);
const pairs = [];
for (let i = 0; i < m; i++) pairs.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 6
1 2
1 3
1 4
2 3
2 4
3 4
```

Expected output:

```
NO
```
**Test 2**

Input:

```
5 4
1 2
2 3
3 4
4 5
```

Expected output:

```
YES
```

