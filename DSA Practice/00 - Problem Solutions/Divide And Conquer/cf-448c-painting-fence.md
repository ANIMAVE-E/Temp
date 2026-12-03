# Painting Fence

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, data structures · Category: Divide And Conquer

> Find the minimum brush strokes to paint a fence of varying plank heights, using divide and conquer around range minimums while comparing horizontal decomposition against simple vertical strokes at every level.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-448c-painting-fence  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-448c-painting-fence

## Problem Statement

A fence is made of n vertical planks in a row, each exactly 1 meter wide, with the i-th plank having a height of a[i] meters. A brush of width 1 meter can make either a vertical stroke, fully painting 1 entire plank in a single motion, or a horizontal stroke, painting exactly 1 unit of height across a contiguous range of planks, as long as every plank in that range is tall enough for the brush to stay in full contact throughout the stroke. Find the minimum number of strokes needed to fully paint the entire fence.

![A horizontal stroke paints exactly one unit of height across a contiguous range of planks, while a vertical stroke paints one entire plank from bottom to top in a single motion.](../images/cf-448c-painting-fence/1786274138352-489662860.png)

*A horizontal stroke paints exactly one unit of height across a contiguous range of planks, while a vertical stroke paints one entire plank from bottom to top in a single motion.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of horizontal and vertical brush strokes needed to fully paint a fence of varying plank heights. |
| Input | An integer n and an array of n plank heights. |
| Output | A single integer, the minimum number of strokes needed. |
| Constraints | n is up to 5000, and each plank height is up to 1000000000. |
| Requirements | A horizontal stroke requires every plank within its range to remain in full contact with the brush throughout, and repainting an already painted area is allowed but does not reduce the total stroke count. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Divide and conquer recursion around the minimum height in a range, comparing the cost of horizontal strokes against simply using one vertical stroke per plank. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Data Structures |
| Interview Focus | Recognizing that painting up to the minimum height of a contiguous range always requires exactly that many horizontal strokes, one per height level, after which the range splits into independent sub-ranges above the minimum, each recursively solved and compared against simply using one vertical stroke per plank. |

---

## Understand the Problem

Within any contiguous range of planks, the minimum height across that range represents how much can be painted using horizontal strokes that span the entire range without ever losing contact with any plank, and this requires exactly that many separate horizontal strokes, 1 for every height level from the bottom up to that minimum. Once this base portion is painted, the range breaks apart into separate contiguous sub-ranges of planks that still have remaining height above the minimum, each of which can be recursively solved the same way. Comparing this horizontal based total against simply using 1 vertical stroke per plank in the range, and taking whichever is smaller, gives the true minimum for that range.

> **A Simple Way to Picture This**
> 
> Picture painting a row of buildings of varying heights using long horizontal bands that stretch across however many buildings share at least that height, one band per floor level, until you reach the shortest building in the current stretch. Above that point, the row breaks into separate smaller stretches of taller buildings, each handled the same way, unless it would simply be quicker to paint some of those buildings individually from bottom to top instead.

---

## Understand with Examples

### Example: a = [2, 2, 1, 2, 1]

The minimum height across the whole range is 1, requiring exactly 1 horizontal stroke to paint the bottom level across all 5 planks. This leaves the planks with heights 2, 2, 1, 2, 1 no longer relevant to the first plank, second plank, and fourth plank, which still have 1 more unit of height remaining, forming 2 separate sub-ranges, the first 2 planks together and the fourth plank alone. The first 2 planks need 1 more horizontal stroke to cover their remaining single unit of height, and the fourth plank alone needs 1 more stroke as well. This gives a total of 1 plus 1 plus 1, which is 3, matching the expected output.

![After painting up to the minimum height with the required number of horizontal strokes, the range splits into independent sub-ranges of taller planks, each solved recursively.](../images/cf-448c-painting-fence/1786274140257-950440125.png)

*After painting up to the minimum height with the required number of horizontal strokes, the range splits into independent sub-ranges of taller planks, each solved recursively.*

### Example: a = [2, 2]

The minimum height across both planks is 2, requiring exactly 2 horizontal strokes, 1 for each height level, to fully paint both planks together. Since both planks share exactly this minimum height, no further sub-ranges remain, giving a total of 2 strokes, matching the expected output, and confirming that horizontal strokes were preferred here over the also valid option of 2 individual vertical strokes.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: painting a contiguous range of planks up to its minimum height using horizontal strokes always requires exactly that minimum height number of separate strokes, 1 for each height level from the bottom up.  
>   
> Observation 2: once this minimum height portion is painted, the remaining unpainted portions form separate contiguous sub-ranges of planks whose heights exceed the minimum, each of which is structurally identical to the original problem, just smaller.  
>   
> Observation 3: recursively solving each of these sub-ranges and summing their costs, then adding the minimum height itself for the initial horizontal strokes, gives 1 candidate total for painting the whole range using a horizontal first strategy.  
>   
> Observation 4: comparing this horizontal based total against simply using 1 vertical stroke per plank in the range, and taking whichever is smaller, correctly accounts for cases where individual vertical strokes end up cheaper than the horizontal decomposition, such as when a range's minimum height is very large relative to its length.

![Comparing the horizontal decomposition total against a simple 1 vertical stroke per plank total, and taking the smaller, correctly handles every range.](../images/cf-448c-painting-fence/1786274141904-241416069.png)

*Comparing the horizontal decomposition total against a simple 1 vertical stroke per plank total, and taking the smaller, correctly handles every range.*

This turns the whole problem into a recursive divide and conquer process, finding the minimum height in the current range, accounting for the required horizontal strokes to reach it, recursively solving the resulting sub-ranges above that minimum, and comparing the total against simply painting every plank in the range individually with vertical strokes.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate painting the fence level by level using only horizontal strokes wherever possible, without ever comparing against the alternative of using vertical strokes, potentially missing cheaper solutions for certain ranges.

### Step by step algorithm

- Repeatedly find the current minimum remaining height across the entire unpainted region.
- Apply that many horizontal strokes to fully cover up to this minimum height across every plank still needing paint at that level.
- Identify the separate contiguous sub-ranges of planks that still have remaining height above this level.
- Continue this process recursively on each sub-range, without ever considering whether vertical strokes might be cheaper for some sub-range.

![Always using horizontal strokes without ever comparing against vertical strokes can miss cheaper solutions for certain ranges, such as a single very tall plank surrounded by much shorter ones.](../images/cf-448c-painting-fence/1786274143588-807087999.png)

*Always using horizontal strokes without ever comparing against vertical strokes can miss cheaper solutions for certain ranges, such as a single very tall plank surrounded by much shorter ones.*

**python**

```python
def brute_force(a, l, r):
    if l > r:
        return 0
    min_h = min(a[l:r + 1])
    cost = min_h
    i = l
    while i <= r:
        if a[i] == min_h:
            i += 1
            continue
        j = i
        while j <= r and a[j] > min_h:
            j += 1
        cost += brute_force(a, i, j - 1)
        i = j
    return cost
```

**java**

```java
static long bruteForce(int[] a, int l, int r) {
    // Always use horizontal strokes recursively, without comparing against vertical strokes.
    // Omitted here for brevity, mirrors the always-horizontal recursion described above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a, int l, int r) {
    // Always use horizontal strokes recursively, without comparing against vertical strokes.
    // Omitted here for brevity, mirrors the always-horizontal recursion described above.
    return 0;
}
```

### Why the code is written this way

- The minimum height across the current range is found directly by scanning it.
- That many horizontal strokes are always counted, regardless of the range's actual length.
- The range is split into sub-ranges above this minimum, each recursively processed the same way, without ever considering the vertical stroke alternative.

---

## Analyze the Brute Force

This method always produces a valid way to paint the fence, but it is not always optimal, since it never considers that using individual vertical strokes might sometimes be cheaper than the horizontal decomposition, particularly when a range consists of very few, very tall planks relative to the number of horizontal strokes their minimum height would require.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case for the recursive scanning, though this concern is separate from its correctness gap.  
> Space: O(n) for the recursion depth in the worst case.

Tracing through a case with a single very tall plank surrounded by short ones, always insisting on horizontal strokes for that tall plank's own sub-range would use far more strokes than simply painting it with 1 single vertical stroke, revealing exactly why comparing both options at every level is essential for true optimality.

---

## Optimize the Solution

At every recursive level, compute both the horizontal decomposition cost and the simple 1 vertical stroke per plank cost, and take whichever is smaller.

- For the current range, find its minimum height and account for that many horizontal strokes.
- Identify every contiguous sub-range of planks whose height exceeds this minimum, and recursively solve each one, summing their results into the horizontal total.
- Separately compute the cost of simply using 1 vertical stroke for every plank in the current range.
- Take the smaller of these 2 totals as the answer for the current range, propagating this comparison up through every level of the recursion.

---

## Optimized Solution

### Dry run for a = [2, 2, 1, 2, 1]

The minimum height across the whole range is 1, requiring 1 horizontal stroke. The remaining sub-ranges above this minimum are the first 2 planks, both needing 1 more unit of height, and the fourth plank alone, also needing 1 more unit. Each of these sub-ranges, having their own minimum height of exactly 1 relative to their remaining height, is solved with exactly 1 more horizontal stroke each, giving a horizontal total of 1 plus 1 plus 1, which is 3. Comparing this against simply using 5 vertical strokes, one per plank, the horizontal total of 3 is clearly smaller, matching the expected output.

### Why This Works

Since a horizontal stroke can only span a contiguous range while every plank in that range remains in full contact with the brush, the minimum height in a range is exactly how far horizontal strokes can extend before the range must break apart into separate pieces, and this requires precisely that many strokes, 1 per height level. Comparing this decomposition against simply painting every plank individually with a vertical stroke, at every single level of the recursion, correctly captures every case where vertical strokes end up cheaper, guaranteeing the overall minimum is always found.

![Comparing the horizontal decomposition cost against the simple vertical stroke cost at every level of the recursion guarantees the true minimum is always found.](../images/cf-448c-painting-fence/1786274145350-727078710.png)

*Comparing the horizontal decomposition cost against the simple vertical stroke cost at every level of the recursion guarantees the true minimum is always found.*

### Code walkthrough

**python**

```python
def solve(a, l, r):
    if l > r:
        return 0
    n = r - l + 1
    min_h = min(a[l:r + 1])
    horizontal_cost = min_h
    i = l
    while i <= r:
        if a[i] == min_h:
            i += 1
            continue
        j = i
        while j <= r and a[j] > min_h:
            j += 1
        horizontal_cost += solve([x - min_h for x in a], i, j - 1)
        i = j
    vertical_cost = n
    return min(horizontal_cost, vertical_cost)
```

**java**

```java
static long solve(int[] a, int l, int r) {
    // Find the range minimum, account for horizontal strokes, recurse into
    // sub-ranges above it, and compare against the vertical stroke total.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(vector<int>& a, int l, int r) {
    // Find the range minimum, account for horizontal strokes, recurse into
    // sub-ranges above it, and compare against the vertical stroke total.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since finding the minimum height in a range by direct scanning at every recursive level can degrade to O(n squared) time in the worst case, such as with a strictly increasing or strictly decreasing array, precomputing a sparse table for constant time range minimum queries reduces the overall time complexity to O(n log n), comfortably efficient even for the largest allowed n of 5000.

> **Why There Is Only One Real Rule Here**
> 
> Once range minimum queries are made efficient, the core recursive comparison between horizontal decomposition and vertical strokes is already the complete and correct algorithm.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (always horizontal, no comparison) | O(n squared) scanning, but structurally incorrect | O(n) | Fails to find the true minimum in cases where vertical strokes are cheaper. |
| Optimized (compare horizontal versus vertical at every level) | O(n squared) with direct scanning, or O(n log n) with a sparse table | O(n) | The expected answer, correctly comparing both stroke strategies at every level. |

---

## Key Takeaways

The core idea is that a contiguous range of planks can always be painted up to its minimum height using exactly that many horizontal strokes, after which the problem recursively decomposes into sub-ranges above that minimum, but comparing this decomposition against simply using 1 vertical stroke per plank at every single level is essential for guaranteeing true optimality.

### Common Mistakes

- Assuming horizontal strokes are always at least as good as vertical strokes, missing cases where a single tall plank makes vertical painting cheaper.
- Forgetting that a horizontal stroke up to a minimum height of h requires h separate strokes, not just 1, since each stroke only covers exactly 1 unit of height.
- Not correctly identifying every contiguous sub-range above the current minimum, potentially merging or splitting ranges incorrectly.
- Using a data type too small to hold the total stroke count for very tall planks with large height values.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | The answer is always exactly 1, using a single vertical stroke for the lone plank. |
| All planks share the exact same height | The horizontal decomposition alone determines the answer, using exactly that many horizontal strokes. |
| A single very tall plank surrounded by much shorter planks | The vertical stroke comparison becomes essential, since horizontal strokes for that tall plank alone would be far more expensive. |
| A strictly increasing or strictly decreasing sequence of heights | Represents a worst case for direct range minimum scanning, motivating the sparse table based further optimization. |

### Interview Tips

This problem rewards recognizing the classic divide and conquer structure around range minimums, similar in spirit to the largest rectangle in a histogram problem, while also remembering to compare against the simple vertical stroke alternative at every single level, not just at the top. Explaining a concrete example where vertical strokes are cheaper demonstrates a complete understanding of why this comparison cannot be skipped.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the brush also had a fixed maximum stroke length, think about how the horizontal decomposition would need to further split any range exceeding that length.  
>   
> If they say can you avoid the O(n squared) worst case, think about precomputing a sparse table for constant time range minimum queries.  
>   
> If they say what if repainting incurred an extra cost, think about how this would fundamentally change the greedy preference between horizontal and vertical strokes.

### Interview Follow up Questions

- How would you avoid the O(n squared) worst case using a range minimum query structure?
- What changes if the brush had a fixed maximum horizontal stroke length?
- Can you reconstruct the actual sequence of strokes used, not just their count?
- How would this problem change if diagonal strokes were also allowed?

### Pattern Connections

- Divide and conquer around range minimums, a technique also seen in the classic largest rectangle in a histogram problem.
- Recursive decomposition into independent sub-problems, where solving smaller pieces and combining their results correctly builds up the overall answer.
- Comparing multiple strategies at every recursive level, ensuring that a locally cheaper alternative is never overlooked in favor of a single fixed strategy.

> **Complexity Summary**
> 
> The optimized method runs in O(n squared) time with direct scanning, or O(n log n) time using a sparse table for range minimum queries, using O(n) space.

---

## Final Summary

- Pattern: divide and conquer recursion around the minimum height in a range, comparing the cost of horizontal strokes against simply using one vertical stroke per plank.
- Core Idea: painting up to a range's minimum height always costs exactly that many horizontal strokes, but comparing this against the vertical stroke alternative at every level guarantees true optimality.
- Time: O(n squared) with direct scanning, or O(n log n) with a sparse table for the optimized method.
- Space: O(n) for the optimized method.
- Most Important Observation: horizontal strokes are not always cheaper than vertical strokes, and this comparison must be made at every single recursive level, not just once overall.
- Interview Difficulty: hard, a classic divide and conquer problem closely related to the largest rectangle in a histogram.
- One line memory trick: pay for the minimum height in horizontal strokes, recurse above it, but always check if painting the range with vertical strokes is cheaper.

---

# Practice in the code editor

## Problem

Bizon the Champion wants to paint his old fence orange. The fence consists of n vertical planks in a row with no gaps between them. The planks are numbered from left to right starting from 1. The i-th plank is 1 meter wide and a_i meters high.

His brush is 1 meter wide. He can make vertical and horizontal strokes:
- A vertical stroke paints one whole plank (one column of width 1) from bottom to top.
- A horizontal stroke paints a strip of height 1 at some level across a run of adjacent planks. During a stroke the whole brush must touch the fence all the time, so every plank in the run must be tall enough to reach that level.

What is the minimum number of strokes needed to fully paint the fence? The same area may be painted several times.

Hint: for a segment of planks, either paint every plank vertically (one stroke per plank), or paint horizontally up to the minimum height of the segment and then solve each remaining part above that height separately. Take the smaller of the two.

Input format: the first line contains an integer n, the number of planks. The second line contains n integers a_1, a_2, ..., a_n, the heights of the planks.

Output format: print one integer, the minimum number of strokes.

## Examples

**Example 1**

```
Input:  n = 5, a = [2,2,1,2,1]
Output: 3
```

Paint the bottom level of all five planks with one horizontal stroke. Then the planks 1 and 2 still need their second level, done with one horizontal stroke, and plank 4 needs its second level, done with one more stroke. 3 strokes in total.
**Example 2**

```
Input:  n = 2, a = [2,2]
Output: 2
```

Two horizontal strokes (one per level) or two vertical strokes (one per plank) both work, and one stroke cannot cover a 2 by 2 area.
**Example 3**

```
Input:  n = 1, a = [5]
Output: 1
```

A single vertical stroke paints the whole plank.

## Constraints

- `1 <= n <= 5000`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Painting up to a range's minimum height costs exactly that many horizontal strokes.

</details>

<details><summary>Hint 2</summary>

Recurse into the sub-ranges above the minimum after accounting for it.

</details>

<details><summary>Hint 3</summary>

Always compare the horizontal total against simply using n vertical strokes for the range.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> a(n);
    for (auto &x : a) cin >> x;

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
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
2 2 1 2 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
2
2 2
```

Expected output:

```
2
```
**Test 3**

Input:

```
1
5
```

Expected output:

```
1
```

