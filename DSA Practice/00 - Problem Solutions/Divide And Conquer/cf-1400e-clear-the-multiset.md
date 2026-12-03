# Clear the Multiset

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, dynamic programming · Category: Divide And Conquer

> Find the minimum operations to empty a multiset using range-wide single-occurrence removals and single-value bulk removals, via divide and conquer around range minimums with a comparison against individual clearing at every level.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1400e-clear-the-multiset  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1400e-clear-the-multiset

## Problem Statement

A multiset contains a[1] copies of the value 1, a[2] copies of the value 2, and so on up through a[n] copies of the value n. One type of operation removes exactly 1 occurrence of every integer from some chosen l through r, as long as every one of those values is currently present at least once. Another type of operation removes any chosen number of occurrences of a single value at once. Find the minimum number of operations needed to remove every element from the multiset.

![A range removal takes away exactly one occurrence of every value in a chosen contiguous range, while a single value removal can clear out any number of occurrences of just one value at once.](../images/cf-1400e-clear-the-multiset/1786300284822-61191181.png)

*A range removal takes away exactly one occurrence of every value in a chosen contiguous range, while a single value removal can clear out any number of occurrences of just one value at once.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of operations to fully empty a multiset, using range-wide single-occurrence removals and single-value bulk removals. |
| Input | An integer n and an array of n occurrence counts. |
| Output | A single integer, the minimum number of operations needed. |
| Constraints | n is up to 5000, and occurrence counts are up to 1000000000. |
| Requirements | A range removal requires every value in the chosen range to currently have at least 1 occurrence remaining. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Divide and conquer recursion around the minimum occurrence count in a range, comparing the cost of range-wide removals against a single removal per distinct value. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Dynamic Programming |
| Interview Focus | Recognizing that clearing a contiguous range down to its minimum occurrence count always costs exactly that many range removal operations, after which the range splits into independent sub-ranges above that minimum, each compared against simply using a single bulk removal for every value in the range. |

---

## Understand the Problem

Within any contiguous range of values, the minimum occurrence count across that range represents how much can be cleared using range removal operations that span the entire range without ever encountering a value that has already run out, and this requires exactly that many separate range removal operations, 1 for each layer down to the minimum. Once this base layer is cleared, the range breaks apart into separate contiguous sub-ranges of values that still have remaining occurrences above the minimum, each of which can be recursively handled the same way. Comparing this range-based total against simply using 1 single value removal operation per distinct value in the range, and taking whichever is smaller, gives the true minimum for that range.

> **A Simple Way to Picture This**
> 
> Picture clearing a row of stacked crates using either a wide forklift that shaves off exactly 1 crate from every stack in a stretch at once, or a narrow crane that can instantly empty any single stack completely in one lift. The wide forklift needs as many passes as the shortest stack in its current stretch, after which the row breaks into separate shorter stretches of taller stacks, unless it would simply be faster to use the narrow crane on some stacks individually instead.

---

## Understand with Examples

### Example: a = [1, 4, 1, 1]

The minimum occurrence count across the whole range is 1, requiring exactly 1 range removal operation to clear that base layer from every position. This leaves only the value with an original count of 4 having any remaining occurrences, specifically 3 more, forming a single sub-range containing just that 1 position. Since a single position always costs exactly 1 operation regardless of its remaining count, using a single value removal operation there, the total becomes 1 plus 1, which is 2, matching the expected output.

![After clearing the minimum occurrence count with the required number of range removals, the remaining positions split into independent sub-ranges, each solved recursively.](../images/cf-1400e-clear-the-multiset/1786300287916-82633442.png)

*After clearing the minimum occurrence count with the required number of range removals, the remaining positions split into independent sub-ranges, each solved recursively.*

### Example: a = [1, 0, 1, 0, 1]

The minimum occurrence count across the whole range is 0, meaning no range removal operations are needed at this outer level at all. This immediately splits the range into 3 separate isolated single positions, each with an occurrence count of 1, since the 0 valued positions act as natural boundaries. Each of these 3 isolated positions costs exactly 1 operation using a single value removal, giving a total of 3, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: clearing a contiguous range of values down to its minimum occurrence count using range removal operations always requires exactly that minimum count number of separate operations, 1 per layer.  
>   
> Observation 2: once this minimum layer is cleared, the remaining unpainted portions form separate contiguous sub-ranges of values whose original counts exceeded the minimum, each of which is structurally identical to the original problem, just smaller.  
>   
> Observation 3: recursively solving each of these sub-ranges and summing their costs, then adding the minimum occurrence count itself for the initial range removals, gives 1 candidate total for clearing the whole range using a range-first strategy.  
>   
> Observation 4: comparing this range-based total against simply using 1 single value removal operation per distinct position in the range, and taking whichever is smaller, correctly accounts for cases where individual bulk removals end up cheaper than the range decomposition, such as when a range's minimum count is very large relative to its length.

![Comparing the range-based decomposition total against a simple 1 operation per position total, and taking the smaller, correctly handles every range.](../images/cf-1400e-clear-the-multiset/1786300289893-533498143.png)

*Comparing the range-based decomposition total against a simple 1 operation per position total, and taking the smaller, correctly handles every range.*

This turns the whole problem into a recursive divide and conquer process, finding the minimum occurrence count in the current range, accounting for the required range removal operations to reach it, recursively solving the resulting sub-ranges above that minimum, and comparing the total against simply clearing every position in the range individually using single value removals.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate clearing the multiset level by level using only range removal operations wherever possible, without ever comparing against the alternative of using single value removals for some positions.

### Step by step algorithm

- Repeatedly find the current minimum remaining occurrence count across the entire unfinished region.
- Apply that many range removal operations to clear down to this minimum level across every position still holding elements at that layer.
- Identify the separate contiguous sub-ranges of positions that still have remaining occurrences above this level.
- Continue this process recursively on each sub-range, without ever considering whether single value removals might be cheaper for some sub-range.

![Always using range removal operations without ever comparing against single value removals can miss cheaper solutions for certain ranges, such as a single very large count surrounded by much smaller ones.](../images/cf-1400e-clear-the-multiset/1786300292348-28026158.png)

*Always using range removal operations without ever comparing against single value removals can miss cheaper solutions for certain ranges, such as a single very large count surrounded by much smaller ones.*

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
static long bruteForce(long[] a, int l, int r) {
    // Always use range removal operations recursively, without comparing against single value removals.
    // Omitted here for brevity, mirrors the always-range recursion described above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<long long>& a, int l, int r) {
    // Always use range removal operations recursively, without comparing against single value removals.
    // Omitted here for brevity, mirrors the always-range recursion described above.
    return 0;
}
```

### Why the code is written this way

- The minimum occurrence count across the current range is found directly by scanning it.
- That many range removal operations are always counted, regardless of the range's actual length.
- The range is split into sub-ranges above this minimum, each recursively processed the same way, without ever considering the single value removal alternative.

---

## Analyze the Brute Force

This method always produces a valid way to clear the multiset, but it is not always optimal, since it never considers that using individual single value removals might sometimes be cheaper than the range-based decomposition, particularly when a range consists of very few values with very large counts relative to the number of range removals their minimum would require.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case for the recursive scanning, though this concern is separate from its correctness gap.  
> Space: O(n) for the recursion depth in the worst case.

Tracing through a case with a single very large count surrounded by small ones, always insisting on range removals for that large count's own sub-range would use far more operations than simply clearing it with 1 single value removal, revealing exactly why comparing both options at every level is essential for true optimality.

---

## Optimize the Solution

At every recursive level, compute both the range-based decomposition cost and the simple 1 single value removal per position cost, and take whichever is smaller.

- For the current range, find its minimum occurrence count and account for that many range removal operations.
- Identify every contiguous sub-range of positions whose count exceeds this minimum, and recursively solve each one, summing their results into the range-based total.
- Separately compute the cost of simply using 1 single value removal for every position in the current range.
- Take the smaller of these 2 totals as the answer for the current range, propagating this comparison up through every level of the recursion.

---

## Optimized Solution

### Dry run for a = [1, 4, 1, 1]

The minimum occurrence count across the whole range is 1, requiring 1 range removal operation. The remaining sub-range above this minimum is just the single position originally holding 4 occurrences, now with 3 remaining. Since a single position always costs exactly 1 operation using a single value removal, this sub-range costs 1, giving a range-based total of 1 plus 1, which is 2. Comparing this against simply using 4 single value removal operations, one per position, the range-based total of 2 is clearly smaller, matching the expected output.

### Why This Works

Since a range removal operation can only span a contiguous stretch while every value in that stretch remains present, the minimum occurrence count in a range is exactly how far range removals can extend before the range must break apart into separate pieces, and this requires precisely that many operations, 1 per layer. Comparing this decomposition against simply clearing every position individually with a single value removal, at every single level of the recursion, correctly captures every case where single value removals end up cheaper, guaranteeing the overall minimum is always found.

![Comparing the range-based decomposition cost against the simple single value removal cost at every level of the recursion guarantees the true minimum is always found.](../images/cf-1400e-clear-the-multiset/1786300294162-157971061.png)

*Comparing the range-based decomposition cost against the simple single value removal cost at every level of the recursion guarantees the true minimum is always found.*

### Code walkthrough

**python**

```python
def solve(a, l, r):
    if l > r:
        return 0
    n = r - l + 1
    min_h = min(a[l:r + 1])
    range_cost = min_h
    i = l
    while i <= r:
        if a[i] == min_h:
            i += 1
            continue
        j = i
        while j <= r and a[j] > min_h:
            j += 1
        range_cost += solve([x - min_h for x in a], i, j - 1)
        i = j
    single_cost = n
    return min(range_cost, single_cost)
```

**java**

```java
static long solve(long[] a, int l, int r) {
    // Find the range minimum, account for range removal operations, recurse into
    // sub-ranges above it, and compare against the single value removal total.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(vector<long long>& a, int l, int r) {
    // Find the range minimum, account for range removal operations, recurse into
    // sub-ranges above it, and compare against the single value removal total.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since finding the minimum occurrence count in a range by direct scanning at every recursive level can degrade to O(n squared) time in the worst case, such as with a strictly increasing or strictly decreasing sequence of counts, precomputing a sparse table for constant time range minimum queries reduces the overall time complexity to O(n log n), comfortably efficient even for the largest allowed n of 5000.

> **Why There Is Only One Real Rule Here**
> 
> Once range minimum queries are made efficient, the core recursive comparison between range-based decomposition and single value removals is already the complete and correct algorithm.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (always range removals, no comparison) | O(n squared) scanning, but structurally incorrect | O(n) | Fails to find the true minimum in cases where single value removals are cheaper. |
| Optimized (compare range versus single value at every level) | O(n squared) with direct scanning, or O(n log n) with a sparse table | O(n) | The expected answer, correctly comparing both removal strategies at every level. |

---

## Key Takeaways

The core idea is that a contiguous range of values can always be cleared down to its minimum occurrence count using exactly that many range removal operations, after which the problem recursively decomposes into sub-ranges above that minimum, but comparing this decomposition against simply using 1 single value removal per position at every single level is essential for guaranteeing true optimality.

### Common Mistakes

- Assuming range removals are always at least as good as single value removals, missing cases where a single large count makes bulk removal cheaper.
- Forgetting that clearing down to a minimum occurrence count of h requires h separate range removal operations, not just 1, since each operation only removes exactly 1 occurrence per position.
- Not correctly identifying every contiguous sub-range above the current minimum, potentially merging or splitting ranges incorrectly.
- Using a data type too small to hold the total operation count for very large occurrence values.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | The answer is always exactly 1, using a single value removal for the lone position, as long as it has at least 1 occurrence. |
| All positions share the exact same occurrence count | The range-based decomposition alone determines the answer, using exactly that many range removal operations. |
| A single very large count surrounded by much smaller counts | The single value removal comparison becomes essential, since range removals for that large count alone would be far more expensive. |
| Some positions with a count of 0 | These naturally act as boundaries, splitting the range into independent sub-ranges without needing any special handling. |

### Interview Tips

This problem rewards recognizing the classic divide and conquer structure around range minimums, similar in spirit to the largest rectangle in a histogram problem, while also remembering to compare against the simple single value removal alternative at every single level, not just at the top. Explaining a concrete example where single value removals are cheaper demonstrates a complete understanding of why this comparison cannot be skipped.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if a third type of operation were also available, think about how the recursive comparison would need to expand to consider that additional option at every level too.  
>   
> If they say can you avoid the O(n squared) worst case, think about precomputing a sparse table for constant time range minimum queries.  
>   
> If they say what if range removal operations had a cost proportional to their range length instead of a flat cost, think about how this would fundamentally change the greedy preference between the 2 operation types.

### Interview Follow up Questions

- How would you avoid the O(n squared) worst case using a range minimum query structure?
- What changes if a third type of operation were also available?
- Can you reconstruct the actual sequence of operations used, not just their count?
- How would this problem change if range removal operations had a cost proportional to their length instead of a flat cost of 1?

### Pattern Connections

- Divide and conquer around range minimums, a technique also seen in the classic largest rectangle in a histogram problem and the painting fence problem.
- Recursive decomposition into independent sub-problems, where solving smaller pieces and combining their results correctly builds up the overall answer.
- Comparing multiple strategies at every recursive level, ensuring that a locally cheaper alternative is never overlooked in favor of a single fixed strategy.

> **Complexity Summary**
> 
> The optimized method runs in O(n squared) time with direct scanning, or O(n log n) time using a sparse table for range minimum queries, using O(n) space.

---

## Final Summary

- Pattern: divide and conquer recursion around the minimum occurrence count in a range, comparing the cost of range-wide removals against a single removal per distinct value.
- Core Idea: clearing down to a range's minimum occurrence count always costs exactly that many range removal operations, but comparing this against the single value removal alternative at every level guarantees true optimality.
- Time: O(n squared) with direct scanning, or O(n log n) with a sparse table for the optimized method.
- Space: O(n) for the optimized method.
- Most Important Observation: range removal operations are not always cheaper than single value removals, and this comparison must be made at every single recursive level, not just once overall.
- Interview Difficulty: hard, a classic divide and conquer problem closely related to the painting fence and largest histogram rectangle problems.
- One line memory trick: pay for the minimum occurrence count in range operations, recurse above it, but always check if clearing individually is cheaper.

---

# Practice in the code editor

## Problem

You have a multiset of integers. Initially it contains a_1 elements equal to 1, a_2 elements equal to 2, ..., a_n elements equal to n.

You may apply two types of operations:
- choose two integers l and r (l = 1) and remove x occurrences of i from the multiset. This operation can be applied only if the multiset contains at least x occurrences of i.

What is the minimum number of operations required to delete all elements from the multiset?

Notes:
- A value with a_i = 0 splits the array, because no range operation can pass through it.
- Removing every element with the second operation alone always works and uses one operation per non zero a_i.

Input format:
The first line contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
Print a single integer, the minimum number of operations needed to empty the multiset.

## Examples

**Example 1**

```
Input:  a = [1,4,1,1]
Output: 2
```

Apply the range operation on 1 to 4, which leaves only three copies of 2. Then remove those three copies with one operation of the second type. Total 2.
**Example 2**

```
Input:  a = [1,0,1,0,1]
Output: 3
```

The zeros separate the values 1, 3 and 5, so each needs its own operation. Total 3.

## Constraints

- `1 <= n <= 5000`
- `0 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Clearing down to a range's minimum count costs exactly that many range removal operations.

</details>

<details><summary>Hint 2</summary>

Recurse into the sub-ranges above the minimum after accounting for it.

</details>

<details><summary>Hint 3</summary>

Always compare the range-based total against simply using n single value removals for the range.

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
4
1 4 1 1
```

Expected output:

```
2
```
**Test 2**

Input:

```
5
1 0 1 0 1
```

Expected output:

```
3
```

