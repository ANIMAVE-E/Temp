# Bewitching Stargazer

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, math · Category: Divide And Conquer

> Compute the sum of middle positions across a recursive segment halving process with a length threshold, by tracking a count and sum of starting positions per level instead of individual segments.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2053c-bewitching-stars  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2053c-bewitching-stars

## Problem Statement

Starting with the segment from 1 to n, a recursive process repeatedly finds the middle position of the current segment. If the segment length is even, it splits directly into 2 equal halves for further processing. If the segment length is odd, the middle position is added to a running total, and then, unless the segment was a single position, it splits into the portion strictly before the middle and the portion strictly after the middle. Any segment shorter than a given threshold k is never processed at all. Find the final total after this entire process completes.

![Segments shorter than the threshold k are skipped entirely, while every other segment either splits evenly or contributes its middle position before splitting further.](../images/cf-2053c-bewitching-stars/1786273855211-846905475.png)

*Segments shorter than the threshold k are skipped entirely, while every other segment either splits evenly or contributes its middle position before splitting further.*

| Field | Detail |
|---|---|
| Problem Summary | Compute the sum of every processed segment's middle position across a recursive halving process, skipping any segment shorter than a given threshold. |
| Input | Multiple test cases, each giving n and the threshold k. |
| Output | For each test case, the final total sum of middle positions. |
| Constraints | n and k are each up to 2000000000, with k always at most n. |
| Requirements | A segment is skipped entirely, contributing nothing, whenever its length is strictly less than k. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Level by level divide and conquer simulation, exploiting that every active segment at the same recursion depth always shares the exact same length. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Math |
| Interview Focus | Recognizing that all segments at the same recursion depth always have identical length, allowing the entire set of segments at a level to be tracked using just a count and a sum of starting positions, rather than needing to track every individual segment explicitly. |

---

## Understand the Problem

Since every segment either splits into 2 exactly equal halves, when its length is even, or splits into 2 halves of exactly equal length after removing the middle position, when its length is odd, every segment present at a given recursion depth always shares the exact same length as every other segment at that same depth. This means the potentially exponential number of segments at deep recursion levels never actually needs to be tracked individually, since only the total count of segments and the sum of their starting positions is needed to compute both this level's contribution to the total and the aggregate information needed for the next level.

> **A Simple Way to Picture This**
> 
> Picture an army of identical sized tents being pitched in neat rows, where every tent at a given row is exactly the same size, differing only in exactly where each one starts. Rather than tracking every single tent's exact position individually, simply knowing how many tents there are and the sum of their starting points is enough to compute this row's total contribution and to figure out how many, and where, the next smaller row of tents will be.

---

## Understand with Examples

### Example: n = 7, k = 2

The segment from 1 to 7 has odd length 7, so its middle position, 4, is added to the total, then it splits into the segments from 1 to 3 and from 5 to 7, both of odd length 3. Each of these contributes its own middle position, 2 and 6 respectively, then splits further into segments of length 1, which are still at least the threshold of 2 minus 1... actually these length 1 segments fall below the threshold of 2 and are skipped. The total becomes 4 plus 2 plus 6, which is 12, matching the expected output.

![At each recursion depth, every active segment shares the exact same length, allowing the whole level to be summarized using just a count and a sum of starting positions.](../images/cf-2053c-bewitching-stars/1786273857438-167258198.png)

*At each recursion depth, every active segment shares the exact same length, allowing the whole level to be summarized using just a count and a sum of starting positions.*

### Example: n = 8765432, k = 1

With a threshold of 1, every single segment down to individual positions gets fully processed, meaning the final total simply becomes the sum of every integer from 1 to 8765432, which evaluates to a very large number, matching the expected output exactly.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since every segment splits into 2 pieces of exactly equal length, whether directly for even lengths or after removing a single middle position for odd lengths, all segments present at any given recursion depth always share the exact same length.  
>   
> Observation 2: tracking just the count of segments at a level, and the sum of their starting positions, is enough information to compute that level's contribution to the total whenever the length is odd, since the sum of middle positions equals the sum of starting positions plus the count times a fixed offset determined by the length.  
>   
> Observation 3: this same count and sum information can also be transformed directly into the count and sum needed for the next level, without ever needing to track individual segment positions explicitly.  
>   
> Observation 4: since the segment length roughly halves at every recursion depth, the total number of levels needed is only logarithmic in n, making this level by level aggregate tracking extremely efficient even though the actual number of individual segments could otherwise grow exponentially.

![Since segment length roughly halves at every level, only a logarithmic number of levels ever need to be processed, each handled using just a count and a sum.](../images/cf-2053c-bewitching-stars/1786273859291-916363671.png)

*Since segment length roughly halves at every level, only a logarithmic number of levels ever need to be processed, each handled using just a count and a sum.*

This turns the whole problem into a level by level simulation, tracking only the count of active segments and the sum of their starting positions at each level, computing that level's contribution whenever the length is odd, and transforming this aggregate information into the next level's count and sum, stopping as soon as the length would fall below the given threshold.

---

## Brute Force Solution

A more roundabout way to solve this is to simulate the recursive process directly, exploring every individual segment one at a time using genuine recursive calls, without aggregating same-length segments together.

### Step by step algorithm

- Define a recursive function taking the current left and right boundaries of a segment.
- If the segment's length is less than the given threshold, return immediately without doing anything.
- Compute the middle position, and if the segment length is odd, add this middle position to the running total.
- Recurse into the appropriate left and right sub-segments based on whether the length was even or odd, unless the segment was already a single position.

![Recursing individually into every single segment explores the exact same logic, but the sheer number of segments at deep recursion levels can grow exponentially large.](../images/cf-2053c-bewitching-stars/1786273861084-515655495.png)

*Recursing individually into every single segment explores the exact same logic, but the sheer number of segments at deep recursion levels can grow exponentially large.*

**python**

```python
def brute_force(n, k):
    total = 0

    def rec(l, r):
        nonlocal total
        if r - l + 1 < k:
            return
        m = (l + r) // 2
        if (r - l + 1) % 2 == 0:
            rec(l, m)
            rec(m + 1, r)
        else:
            total += m
            if l != r:
                rec(l, m - 1)
                rec(m + 1, r)

    rec(1, n)
    return total
```

**java**

```java
static long bruteForce(long n, long k) {
    // Recurse individually into every single segment, exploring the full tree.
    // Omitted here for brevity, mirrors the direct recursion described above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(long long n, long long k) {
    // Recurse individually into every single segment, exploring the full tree.
    // Omitted here for brevity, mirrors the direct recursion described above.
    return 0;
}
```

### Why the code is written this way

- Every segment is checked against the threshold before any further processing occurs.
- The middle position is computed directly, and added to the running total whenever the segment length is odd.
- Recursive calls explore both resulting sub-segments individually, mirroring the exact process described in the problem.

---

## Analyze the Brute Force

This method is correct, since it directly implements the described recursive process, but the number of individual segments can double at every recursion level, growing exponentially large, making this approach infeasible once n grows large relative to the threshold, especially given n can reach up to 2000000000.

> **Time and Space Complexity**
> 
> Time: O(n) or worse in the number of individual segments explored, infeasible for large n with a small threshold.  
> Space: O(log n) for the recursion depth, but the total work across all recursive calls can be exponential.

Aggregating all same-length segments at each level into just a count and a sum avoids ever needing to explore individual segments explicitly, reducing the total work to a small, logarithmic number of levels instead.

---

## Optimize the Solution

Track the count of active segments and the sum of their starting positions at each level, computing contributions and transitioning to the next level using this aggregate information directly.

- Initialize the count to 1 and the sum of starting positions to 1, representing the single starting segment from 1 to n.
- While the current segment length is at least the threshold, check whether the length is odd or even.
- If odd, add to the total the sum of starting positions plus the count times the offset to each segment's middle position, then compute the next level's count and sum based on splitting around each middle position.
- If even, compute the next level's count and sum based on splitting each segment directly in half.
- Stop as soon as the next level's segment length would fall below the threshold, or immediately if the current length is exactly 1.

---

## Optimized Solution

### Dry run for n = 7, k = 2

Starting with count 1, sum of starting positions 1, and length 7, since the length is odd, the middle offset is 3, so the total gains 1 plus 1 times 3, which is 4. Since the length is greater than 1 and the next length, 3, is at least the threshold of 2, the count becomes 2 and the sum of starting positions becomes 2 times 1 plus 1 times 4, which is 6, with the new length being 3. At this next level, the length 3 is odd with middle offset 1, so the total gains 6 plus 2 times 1, which is 8, bringing the running total to 4 plus 8, which is 12. The next length would be 1, below the threshold of 2, so the process stops, giving a final total of 12, matching the expected output.

### Why This Works

Since every segment at a given level shares the exact same length, the sum of their middle positions can be computed directly from the count and sum of starting positions using simple arithmetic, without ever needing to know each individual segment's exact position. Transforming this count and sum into the next level's equivalent values, using the same splitting logic that applies uniformly to every segment at the current level, correctly propagates the aggregate information forward through the entire process, all while the number of levels stays small since the segment length roughly halves at every step.

![Tracking only a count and a sum of starting positions at each level correctly captures every segment's contribution without ever exploring them individually.](../images/cf-2053c-bewitching-stars/1786273862836-890419375.png)

*Tracking only a count and a sum of starting positions at each level correctly captures every segment's contribution without ever exploring them individually.*

### Code walkthrough

**python**

```python
def solve(n, k):
    if n < k:
        return 0
    count = 1
    sum_l = 1
    length = n
    total = 0
    while length >= k:
        if length % 2 == 1:
            mid_offset = (length - 1) // 2
            total += sum_l + count * mid_offset
            if length == 1:
                break
            new_length = (length - 1) // 2
            if new_length < k:
                break
            new_count = count * 2
            new_sum_l = 2 * sum_l + count * (mid_offset + 1)
        else:
            new_length = length // 2
            if new_length < k:
                break
            new_count = count * 2
            new_sum_l = 2 * sum_l + count * new_length
        count, sum_l, length = new_count, new_sum_l, new_length
    return total
```

**java**

```java
static long solve(long n, long k) {
    if (n < k) return 0;
    long count = 1, sumL = 1, length = n, total = 0;
    while (length >= k) {
        long newCount, newSumL, newLength;
        if (length % 2 == 1) {
            long midOffset = (length - 1) / 2;
            total += sumL + count * midOffset;
            if (length == 1) break;
            newLength = (length - 1) / 2;
            if (newLength < k) break;
            newCount = count * 2;
            newSumL = 2 * sumL + count * (midOffset + 1);
        } else {
            newLength = length / 2;
            if (newLength < k) break;
            newCount = count * 2;
            newSumL = 2 * sumL + count * newLength;
        }
        count = newCount; sumL = newSumL; length = newLength;
    }
    return total;
}
```

**cpp**

```cpp
long long solve(long long n, long long k) {
    if (n < k) return 0;
    long long count = 1, sumL = 1, length = n, total = 0;
    while (length >= k) {
        long long newCount, newSumL, newLength;
        if (length % 2 == 1) {
            long long midOffset = (length - 1) / 2;
            total += sumL + count * midOffset;
            if (length == 1) break;
            newLength = (length - 1) / 2;
            if (newLength < k) break;
            newCount = count * 2;
            newSumL = 2 * sumL + count * (midOffset + 1);
        } else {
            newLength = length / 2;
            if (newLength < k) break;
            newCount = count * 2;
            newSumL = 2 * sumL + count * newLength;
        }
        count = newCount; sumL = newSumL; length = newLength;
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since the segment length roughly halves at every level, and n is capped at 2000000000, only about 31 levels are ever processed for any single test case, each requiring only a constant amount of arithmetic work. This already runs extremely quickly, and there is no meaningful further optimization to pursue given how small this logarithmic bound already is.

> **Why There Is Only One Real Rule Here**
> 
> Once the count and sum tracking at each level is established, the transition rules for odd and even lengths already fully determine the entire computation, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recurse into every individual segment) | Exponential in the number of levels | O(log n) recursion depth, exponential total work | Correct but entirely infeasible for large n with a small threshold. |
| Optimized (count and sum tracking per level) | O(log n) | O(1) | The expected answer, processing only a logarithmic number of levels. |

---

## Key Takeaways

The core idea is that every segment at a given recursion depth always shares the exact same length, allowing the entire level to be summarized using just a count and a sum of starting positions, avoiding the exponential blowup that tracking individual segments would otherwise cause.

### Common Mistakes

- Attempting to track individual segments explicitly, causing exponential blowup for large n with a small threshold.
- Forgetting to check the threshold before computing the next level, potentially processing a level that should have been skipped entirely.
- Miscomputing the middle offset or the next level's sum of starting positions, especially confusing the odd and even length transition formulas.
- Using a data type too small to hold the accumulated total, since it can grow extremely large for big n with a small threshold.

### Edge Cases

| Case | Detail |
|---|---|
| n equals k | Only the single starting segment is processed, contributing at most its own middle position if its length is odd. |
| k equals 1 | Every position eventually gets processed, and the total becomes the sum of every integer from 1 to n. |
| n is a power of 2 | Every level has even length until reaching length 1, meaning most levels contribute nothing until the very end. |
| The threshold immediately exceeds n | No processing occurs at all, correctly giving a total of 0. |

### Interview Tips

This problem rewards recognizing the powerful structural invariant that every active segment at a given recursion depth shares the exact same length, which transforms what looks like an exponentially branching recursive process into a small, logarithmic number of aggregate level computations. Explaining this invariant clearly, and how it enables tracking just a count and a sum instead of individual segments, demonstrates strong divide and conquer insight.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if segments could split into more than 2 unequal pieces, think about how the same-length-per-level invariant would break down, requiring a fundamentally different tracking approach.  
>   
> If they say can you also determine exactly how many total positions get processed, not just their sum, think about tracking the count similarly across levels and summing it up whenever a contribution is made.  
>   
> If they say what if the threshold could change dynamically during the process, think about how the level by level aggregation would need to check the threshold freshly at every single level rather than using one fixed value.

### Interview Follow up Questions

- How would you also compute the total count of positions that get processed, not just the sum of their positions?
- What changes if segments could split into more than 2 unequal sized pieces instead of exactly 2 equal ones?
- Can you prove rigorously why every segment at a given recursion depth always shares the exact same length?
- How would this approach need to change if the threshold could be different for different parts of the array?

### Pattern Connections

- Level by level divide and conquer aggregation problems, where tracking summary statistics per recursion depth avoids exponential blowup from individual element tracking.
- Logarithmic depth recursive halving problems generally, where a length or size roughly halving at every step bounds the total number of meaningful levels.
- Threshold based early termination problems, where stopping processing once a size falls below a given bound keeps the computation efficient.

> **Complexity Summary**
> 
> The optimized method runs in O(log n) time and O(1) space, processing only a small, logarithmic number of levels per test case.

---

## Final Summary

- Pattern: level by level divide and conquer simulation, exploiting that every active segment at the same recursion depth always shares the exact same length.
- Core Idea: track only the count of active segments and the sum of their starting positions at each level, avoiding the need to explore individual segments explicitly.
- Time: O(log n) for the optimized method, exponential for the brute force in the worst case.
- Space: O(1) for the optimized method.
- Most Important Observation: every segment at a given recursion depth always shares the exact same length, since splitting is always perfectly symmetric.
- Interview Difficulty: hard, a clean example of exploiting a structural invariant to collapse exponential branching into logarithmic aggregate tracking.
- One line memory trick: track count and sum of starts per level, add contributions when odd, transition using simple arithmetic, stop below the threshold.

---

# Practice in the code editor

## Problem

There are n stars in the sky, arranged in a row and numbered from 1 to n. Iris has a telescope, which she uses to look at the stars.

Initially Iris observes the stars in the segment [1, n], and her lucky value is 0. For every segment [l, r] she observes, she wants to look at the star in the middle, using the following recursive procedure:
- First she calculates m = floor((l + r) / 2).
- If the length of the segment, r - l + 1, is even, she divides it into the two equally long segments [l, m] and [m + 1, r] and continues observing both of them.
- Otherwise (the length is odd) she aims the telescope at star m and her lucky value increases by m. Then, if l != r, she continues observing the two segments [l, m - 1] and [m + 1, r].

Iris is a bit lazy, and her laziness is described by an integer k: she will not continue to observe any segment [l, r] whose length is strictly less than k. Such a segment is skipped completely, so it adds nothing to the lucky value and is not split further.

Predict Iris's final lucky value.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains two integers n and k.

Output format: For each test case print one line with a single integer, the final lucky value. The value can be far larger than 2^31, so use a 64 bit integer.

## Examples

**Example 1**

```
Input:  t = 6
(n, k) = (7, 2)
(n, k) = (11, 3)
(n, k) = (55, 13)
(n, k) = (5801, 6)
(n, k) = (8919, 64)
(n, k) = (8765432, 1)
Output: 12
18
196
1975581
958900
38416403456028
```

Test 1: [1, 7] has odd length 7, so m = 4 and the lucky value becomes 4; then [1, 3] and [5, 7] are observed. [1, 3] has odd length, m = 2, the lucky value grows by 2, and its parts [1, 1] and [3, 3] have length 1 < k = 2, so they are skipped. [5, 7] adds 6 in the same way. The final lucky value is 4 + 2 + 6 = 12.
Test 6: with k = 1 nothing is skipped and every star is eventually aimed at, so the answer is 1 + 2 + ... + 8765432 = 38416403456028.

## Constraints

- `1 <= t <= 10^5`
- `1 <= k <= n <= 2 * 10^9`

## Hints

<details><summary>Hint 1</summary>

Every segment at the same recursion depth always has the exact same length.

</details>

<details><summary>Hint 2</summary>

Track only a count of segments and the sum of their starting positions per level.

</details>

<details><summary>Hint 3</summary>

Stop once the next level's length would fall below the threshold.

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
        long long n, k;
        cin >> n >> k;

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
        int t = sc.nextInt();
        while (t-- > 0) {
            long n = sc.nextLong(), k = sc.nextLong();

            // Write your solution here.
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

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [n, k] = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
6
7 2
11 3
55 13
5801 6
8919 64
8765432 1
```

Expected output:

```
12
18
196
1975581
958900
38416403456028
```

