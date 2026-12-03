# Berry Jam

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: data-structures, dp, greedy, implementation · Category: Binary Search

> Find the minimum jars to empty from both sides of the middle so the remaining jars split evenly between two jam types, using a hash map of prefix and suffix sums.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1278c-berry-jam  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1278c-berry-jam

## Problem Statement

There are 2n jam jars in a row, each holding either strawberry jam, marked 1, or blueberry jam, marked 2. A person stands exactly in the middle, with n jars to their left and n jars to their right. Each minute, they empty either the nearest non-empty jar to their left or the nearest non-empty jar to their right. Find the minimum number of jars that must be emptied so that the remaining full jars have an equal number of strawberry and blueberry jars.

![Jars can only be emptied from the two ends closest to the middle, working outward in both directions.](../images/cf-1278c-berry-jam/1786229129284-882692838.png)

*Jars can only be emptied from the two ends closest to the middle, working outward in both directions.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of jars to empty from both ends of the middle so the remaining full jars split evenly between the two jam types. |
| Input | Several test cases, each with n and the 2n jar types, 1 for strawberry or 2 for blueberry. |
| Output | For each test case, the minimum number of jars that must be emptied. |
| Constraints | n is up to 100000, and the sum of n across test cases is bounded. |
| Requirements | Jars can only be emptied from the two positions closest to the middle, expanding outward one at a time. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Balanced-sum matching using a hash map of prefix and suffix sums. |
| Difficulty | Advanced |
| Tags | Data Structures, DP, Greedy, Implementation |
| Interview Focus | Recognizing that emptying jars from the middle outward only ever removes a suffix of the left half and a prefix of the right half, turning the problem into matching two independently computed sums. |

---

## Understand the Problem

Since jars can only be emptied starting from the two positions nearest the middle, the jars removed from the left half always form a contiguous block ending exactly at the middle, and the jars removed from the right half always form a contiguous block starting exactly at the middle. Mapping strawberry jars to plus 1 and blueberry jars to minus 1, the remaining jars are balanced exactly when their total sum is zero, which means the sum of the removed jars must exactly equal the sum of the entire row.

> **A Simple Way to Picture This**
> 
> Picture the row of jars as a see-saw balanced around the middle. Each jar tips the see-saw slightly toward strawberry or blueberry. Removing jars from both sides near the middle changes how tipped the remaining see-saw is, and we want to find the smallest number of removals, from each side working outward, that brings the whole remaining row back to perfectly level.

---

## Understand with Examples

### Example: n = 3, jars = 1 1 1 2 2 1

Converting to plus and minus 1 gives 1, 1, 1, negative 1, negative 1, 1, with a total sum of 2. Removing the single jar closest to the middle on the left, the third jar, and the single jar closest to the middle on the right, the fourth jar, removes a value 1 plus negative 1, summing to 0, which is not what is needed. Trying instead to remove just the third jar on the left and nothing on the right removes a sum of 1, leaving a remaining sum of 1, still unbalanced. Removing the second and third jars from the left, summing to 1 plus 1 equals 2, exactly matches the total sum, leaving the remaining jars, positions 1, 4, 5, and 6, perfectly balanced with two strawberry and two blueberry jars. This uses 2 jars removed, which turns out to be the minimum possible.

![Removing jars whose combined value exactly matches the total sum of the row leaves the remainder perfectly balanced.](../images/cf-1278c-berry-jam/1786229131720-882477455.png)

*Removing jars whose combined value exactly matches the total sum of the row leaves the remainder perfectly balanced.*

### Example: n = 3, jars = 1 1 1 1 1 1

Every jar here is strawberry, so no matter how many jars remain, they can never include any blueberry jars to balance against, unless every single jar is removed. This forces all 6 jars to be emptied, matching the only possible way to reach a balanced count of zero and zero.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: mapping strawberry to plus 1 and blueberry to minus 1, the remaining jars are balanced exactly when their total sum is zero, which means the removed jars must sum to exactly the total sum of the whole row.  
>   
> Observation 2: the removed jars always form a suffix of the left half, of some length i from 0 to n, together with a prefix of the right half, of some length j from 0 to n, so every possible removal is fully described by just the two numbers i and j.  
>   
> Observation 3: for every possible left-removal length i, the sum removed from the left is fixed and can be precomputed, and similarly for every possible right-removal length j, the sum removed from the right is fixed and can be precomputed.  
>   
> Observation 4: for a fixed left-removal length i, the required right-removal sum is exactly the total sum minus the left-removal sum, so looking this required value up directly among the precomputed right sums instantly tells us the smallest valid j to pair with that i.

![Precomputing every possible left-removal sum and right-removal sum lets any valid pairing be found with a direct lookup.](../images/cf-1278c-berry-jam/1786229133330-780641320.png)

*Precomputing every possible left-removal sum and right-removal sum lets any valid pairing be found with a direct lookup.*

This turns the whole problem into precomputing, for every possible removed sum value, the fewest jars needed to reach it from the left side and separately from the right side, then combining the two lookups to find the overall minimum total removal.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible combination of how many jars to remove from the left and how many to remove from the right, checking after each combination whether the remaining jars are balanced.

### Step by step algorithm

- Try every possible number of jars removed from the left, from 0 up to n.
- For each choice, try every possible number of jars removed from the right, from 0 up to n.
- For each pair of choices, count the remaining strawberry and blueberry jars directly and check if they are equal.
- Keep track of the smallest total number of jars removed across every balanced pair found.

![Trying every possible combination of left and right removals eventually finds the smallest balanced one, but at large cost.](../images/cf-1278c-berry-jam/1786229134983-107818697.png)

*Trying every possible combination of left and right removals eventually finds the smallest balanced one, but at large cost.*

**python**

```python
def brute_force(n, a):
    best = None
    for l in range(0, n + 1):
        for r in range(0, n + 1):
            remaining = a[0:n - l] + a[n + r:2 * n]
            c1 = remaining.count(1)
            c2 = remaining.count(2)
            if c1 == c2:
                total = l + r
                if best is None or total < best:
                    best = total
    return best
```

**java**

```java
static int bruteForce(int n, int[] a) {
    int best = Integer.MAX_VALUE;
    for (int l = 0; l <= n; l++) {
        for (int r = 0; r <= n; r++) {
            int c1 = 0, c2 = 0;
            for (int i = 0; i < n - l; i++) if (a[i] == 1) c1++; else c2++;
            for (int i = n + r; i < 2 * n; i++) if (a[i] == 1) c1++; else c2++;
            if (c1 == c2) best = Math.min(best, l + r);
        }
    }
    return best;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<int>& a) {
    int best = INT_MAX;
    for (int l = 0; l <= n; l++) {
        for (int r = 0; r <= n; r++) {
            int c1 = 0, c2 = 0;
            for (int i = 0; i < n - l; i++) { if (a[i] == 1) c1++; else c2++; }
            for (int i = n + r; i < 2 * n; i++) { if (a[i] == 1) c1++; else c2++; }
            if (c1 == c2) best = min(best, l + r);
        }
    }
    return best;
}
```

### Why the code is written this way

- Every combination of left-removal and right-removal lengths is tried directly, covering every possible outcome.
- The remaining jars are recounted fully for each combination to check the balance condition.
- The smallest total removal across every balanced combination is kept as the final answer.

---

## Analyze the Brute Force

This method is correct, since it checks every possible pair of removal lengths directly. But recounting the remaining jars from scratch for every combination takes time proportional to n for each of the roughly n squared combinations, and n can reach 100000, making this approach far too slow.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the worst case, considering every pair of removal lengths and recounting each time.  
> Space: O(n) for storing the jar array.

The brute force wastes enormous effort recomputing counts that could instead be precomputed once for every possible removal length on each side. Precomputing sums for both sides removes almost all of this redundant work.

---

## Optimize the Solution

Precompute, for every possible removal length from the left, the exact sum removed, and separately for every possible removal length from the right, the exact sum removed, storing only the smallest length needed to reach each distinct sum value. Then for every left-removal length, look up the required right-removal sum directly.

- Convert every jar to plus 1 for strawberry or minus 1 for blueberry, and compute the total sum of the entire row.
- Sweep from the middle outward on the left side, tracking the cumulative removed sum for each possible removal length, and record the smallest length needed to reach each sum value.
- Sweep from the middle outward on the right side, doing the same for possible removal lengths on that side.
- For every possible left-removal length, compute the required right-removal sum as the total sum minus the left-removal sum, and look it up among the recorded right sums.
- Track the smallest combined total across every valid pairing found this way.

---

## Optimized Solution

### Dry run for jars = 1 1 1 2 2 1

Converting to plus and minus 1 gives 1, 1, 1, negative 1, negative 1, 1, with total sum 2. Sweeping left from the middle, removing 0 jars gives sum 0, removing 1 jar, the third one, gives sum 1, removing 2 jars, the second and third, gives sum 2. Sweeping right from the middle, removing 0 jars gives sum 0, removing 1 jar gives sum negative 1, removing 2 jars gives sum negative 2, removing 3 jars gives sum negative 1. For left-removal length 2, the removed sum is 2, so the required right-removal sum is 2 minus 2, which is 0, achieved with right-removal length 0. This gives a total of 2 plus 0, equal to 2, matching what we found earlier by hand, and checking all other left-removal lengths confirms none produces a smaller total.

### Why This Works

Since the remaining jars are balanced exactly when the removed jars sum to the total row sum, and every valid removal is fully described by an independent left length and right length, precomputing the smallest length needed to reach every possible sum on each side lets every valid pairing be checked with a single direct lookup, rather than a nested search. Keeping only the smallest length for each sum value guarantees that every lookup finds the tightest possible removal for that particular combination.

![Matching a left-removal sum against the required right-removal sum through direct lookups replaces the nested search entirely.](../images/cf-1278c-berry-jam/1786229136685-184939068.png)

*Matching a left-removal sum against the required right-removal sum through direct lookups replaces the nested search entirely.*

### Code walkthrough

**python**

```python
def solve(n, a):
    vals = [1 if x == 1 else -1 for x in a]
    left = vals[0:n]
    right = vals[n:2 * n]
    total = sum(vals)

    best_len_for_sum_left = {0: 0}
    cur = 0
    for i in range(1, n + 1):
        cur += left[n - i]
        if cur not in best_len_for_sum_left:
            best_len_for_sum_left[cur] = i

    best_len_for_sum_right = {0: 0}
    cur = 0
    for j in range(1, n + 1):
        cur += right[j - 1]
        if cur not in best_len_for_sum_right:
            best_len_for_sum_right[cur] = j

    best = None
    for removed_left_sum, i in best_len_for_sum_left.items():
        needed = total - removed_left_sum
        if needed in best_len_for_sum_right:
            total_removed = i + best_len_for_sum_right[needed]
            if best is None or total_removed < best:
                best = total_removed
    return best
```

**java**

```java
static int solve(int n, int[] a) {
    int[] vals = new int[2 * n];
    for (int i = 0; i < 2 * n; i++) vals[i] = (a[i] == 1) ? 1 : -1;
    int total = 0;
    for (int v : vals) total += v;

    Map<Integer, Integer> bestLeft = new HashMap<>();
    bestLeft.put(0, 0);
    int cur = 0;
    for (int i = 1; i <= n; i++) {
        cur += vals[n - i];
        bestLeft.putIfAbsent(cur, i);
    }

    Map<Integer, Integer> bestRight = new HashMap<>();
    bestRight.put(0, 0);
    cur = 0;
    for (int j = 1; j <= n; j++) {
        cur += vals[n + j - 1];
        bestRight.putIfAbsent(cur, j);
    }

    int best = Integer.MAX_VALUE;
    for (Map.Entry<Integer, Integer> e : bestLeft.entrySet()) {
        int needed = total - e.getKey();
        if (bestRight.containsKey(needed)) {
            best = Math.min(best, e.getValue() + bestRight.get(needed));
        }
    }
    return best;
}
```

**cpp**

```cpp
int solve(int n, vector<int>& a) {
    vector<int> vals(2 * n);
    for (int i = 0; i < 2 * n; i++) vals[i] = (a[i] == 1) ? 1 : -1;
    int total = 0;
    for (int v : vals) total += v;

    unordered_map<int,int> bestLeft;
    bestLeft[0] = 0;
    int cur = 0;
    for (int i = 1; i <= n; i++) {
        cur += vals[n - i];
        if (!bestLeft.count(cur)) bestLeft[cur] = i;
    }

    unordered_map<int,int> bestRight;
    bestRight[0] = 0;
    cur = 0;
    for (int j = 1; j <= n; j++) {
        cur += vals[n + j - 1];
        if (!bestRight.count(cur)) bestRight[cur] = j;
    }

    int best = INT_MAX;
    for (auto& [sumLeft, i] : bestLeft) {
        int needed = total - sumLeft;
        auto it = bestRight.find(needed);
        if (it != bestRight.end()) {
            best = min(best, i + it->second);
        }
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Both sweeps and the final combination pass each run in time proportional to n, using hash maps for constant time average lookups. Since every jar must be read at least once to know the answer, this is already close to the fastest possible approach.

> **Why There Is Only One Real Rule Here**
> 
> Once both sides' reachable sums and their minimum lengths are known, combining them is a single pass with direct lookups. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every pair of removal lengths) | O(n cubed) | O(n) | Correct but far too slow for the given constraints. |
| Optimized (precomputed sums with hash map lookups) | O(n) | O(n) | The expected answer, two linear sweeps plus a linear combination pass. |

---

## Key Takeaways

The core idea is that valid removals are fully described by an independent left length and right length, and mapping jar types to plus and minus 1 turns the balance condition into a sum-matching problem solvable with precomputed hash map lookups.

### Common Mistakes

- Forgetting that removals must start exactly at the middle and expand outward, not from arbitrary positions.
- Overwriting the recorded minimum length for a sum value with a larger length instead of keeping the smallest one found first.
- Forgetting to include the zero-removal case, length 0 with sum 0, on both sides before starting the sweep.
- Mixing up which side's sum needs to be subtracted from the total when computing the required matching value.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Jars already balanced | The answer is 0, no removal needed. |
| All jars are the same type | Every jar must be removed, giving 2n as the answer. |
| n equals 1 | Only a single jar exists on each side, limiting the possible removal lengths to 0 or 1 on each. |
| Multiple pairings achieve the same minimum total | Any one of them is an acceptable answer, only the count matters. |

### Interview Tips

This problem rewards recognizing that a seemingly two dimensional search, over both a left length and a right length, can be decoupled into two independent one dimensional sweeps joined by a single sum-matching lookup. Explaining why mapping the two jar types to plus and minus 1 turns a counting condition into a sum condition demonstrates the exact kind of representation change that makes an otherwise complex search tractable.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were three jar types instead of two, think about how the simple plus and minus 1 mapping would need to be replaced with a more general balance condition.  
>   
> If they say can you also report which specific jars remain, think about reconstructing the exact left and right lengths that achieved the minimum, not just the count.  
>   
> If they say what if removals could also happen from a middle point that shifts over time, think about how the fixed split point assumption would need to be revisited.

### Interview Follow up Questions

- How would you also report the exact positions of the jars that remain after the optimal removal?
- What changes if there were three or more distinct jar types instead of two?
- Can you adapt this approach if removals were allowed to start from any position, not just the middle outward?
- How would you solve this if you needed to answer many queries about different starting positions in the same row?

### Pattern Connections

- Sum-matching problems, where two independently computable sums are joined through a shared hash map lookup.
- Prefix and suffix sum problems, where precomputing cumulative values from both ends avoids redundant recomputation.
- Representation change problems, where mapping categorical values to plus and minus 1 turns a counting balance condition into a numeric sum condition.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, using two linear sweeps and hash map lookups to combine them.

---

## Final Summary

- Pattern: balanced-sum matching using a hash map of prefix and suffix sums.
- Core Idea: mapping jar types to plus and minus 1 turns the balance condition into a sum condition, and removals from the middle outward are fully described by independent left and right lengths, matched through precomputed sums.
- Time: O(n) for the optimized method. O(n cubed) for the brute force.
- Space: O(n) for the optimized method, to store the reachable sums on each side.
- Most Important Observation: the removed jars must sum to exactly the total sum of the row, and this can be checked with two independent sweeps joined by a single lookup.
- Interview Difficulty: hard, a strong example of decoupling a two-sided search into independent sweeps joined by sum matching.
- One line memory trick: map jar types to plus and minus 1, then match left and right removal sums against the total.

---

# Practice in the code editor

## Problem

Karlsson found 2n jars of jam in the basement, each either strawberry or blueberry. The jars stand in a row, and the stairs are exactly in the middle of that row, so when Karlsson comes down he sees exactly n jars to his left and n jars to his right. The jars are numbered 1 to 2n from left to right, so jars 1 to n are on his left and jars n + 1 to 2n are on his right.

Karlsson stays in the middle and empties jars one per minute. Each minute he chooses either the first non-empty jar to his left or the first non-empty jar to his right and empties it. So in total he empties some number of jars at the end of the left half (the ones closest to him) and some number of jars at the start of the right half.

He wants to stop when the number of full strawberry jars equals the number of full blueberry jars. Find the minimum number of jars he has to empty to reach this. Emptying all jars is always possible and leaves 0 jars of each kind.

Each jar is described by a number: 1 means strawberry and 2 means blueberry.

Input format: the first line contains an integer t, the number of test cases. Each test case takes two lines: the first contains an integer n, and the second contains 2n integers a_1, a_2, ..., a_{2n}, each equal to 1 or 2.

Output format: for each test case print one line with a single integer, the minimum number of jars Karlsson has to empty.

## Examples

**Example 1**

```
Input:  t = 2, cases = [[n = 3, jars = [1,1,1,2,2,1]], [n = 3, jars = [1,1,1,1,1,1]]]
Output: [2,6]
```

Case 1: there are four strawberry jars and two blueberry ones. Emptying the two left jars closest to the middle (jars 3 and 2, both strawberry) leaves jars 1, 4, 5, 6 with two of each kind, and one jar is not enough. Case 2: all jars are strawberry, so all 6 must be emptied.
**Example 2**

```
Input:  t = 1, n = 3, jars = [1,2,1,2,1,2]
Output: 0
```

There are already three strawberry and three blueberry jars, so nothing has to be emptied.
**Example 3**

```
Input:  t = 1, n = 2, jars = [1,1,2,1]
Output: 2
```

There are three strawberry jars and one blueberry jar. Emptying both left jars (two strawberry) leaves one jar of each kind. Emptying one jar is not enough.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 10^5`
- `a_i is 1 or 2`
- `The sum of n over all test cases does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

Map strawberry to plus 1 and blueberry to minus 1. The remaining jars are balanced exactly when their sum is zero.

</details>

<details><summary>Hint 2</summary>

Removals always form a suffix of the left half and a prefix of the right half, each independently describable by a length.

</details>

<details><summary>Hint 3</summary>

Precompute the smallest length needed to reach every possible sum on each side, then match a left sum against the required right sum using the total row sum.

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
        vector<int> a(2 * n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
        // Precompute reachable sums on both sides, then match them against the total.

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
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            int n = Integer.parseInt(sc.nextLine().trim());
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int[] a = new int[2 * n];
            for (int i = 0; i < 2 * n; i++) a[i] = Integer.parseInt(st.nextToken());

            // Write your solution here.
            // Precompute reachable sums on both sides, then match them against the total.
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
        # Precompute reachable sums on both sides, then match them against the total.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Precompute reachable sums on both sides, then match them against the total.
}

```

## Sample test cases

**Test 1**

Input:

```
2
3
1 1 1 2 2 1
3
1 1 1 1 1 1
```

Expected output:

```
2
6
```

