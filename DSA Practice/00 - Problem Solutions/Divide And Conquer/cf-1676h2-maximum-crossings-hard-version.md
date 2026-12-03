# Maximum Crossings, Hard Version

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, sorting · Category: Divide And Conquer

> Maximize wire crossings between two terminals by classifying pairs as forced crossings, forced non-crossings, or freely choosable same-target pairs, using merge sort inversion counting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1676h2-maximum-crossings-hard-version  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1676h2-maximum-crossings-hard-version

## Problem Statement

A terminal is a row of n numbered segments, and there are two terminals stacked one above the other. For every segment i on the top terminal, a straight wire connects it to segment a[i] on the bottom terminal, with the exact point chosen freely within each segment. A crossing happens whenever two wires share a point. Find the maximum possible number of crossings achievable by choosing the wire endpoints optimally.

![Wires whose top and bottom segments appear in reversed relative order are forced to cross, while wires sharing the same bottom segment can be freely arranged to cross or not.](../images/cf-1676h2-maximum-crossings-hard-version/1786273024903-203568962.png)

*Wires whose top and bottom segments appear in reversed relative order are forced to cross, while wires sharing the same bottom segment can be freely arranged to cross or not.*

| Field | Detail |
|---|---|
| Problem Summary | Maximize the number of pairwise wire crossings between a top and bottom terminal, given each top segment's target bottom segment. |
| Input | Multiple test cases, each giving n and the array a mapping each top segment to its bottom segment. |
| Output | For each test case, the maximum possible number of crossings. |
| Constraints | n is up to 200000, with the sum of n across all test cases bounded by 200000. |
| Requirements | Wire endpoints may be chosen freely within their assigned segment, but not at a segment boundary shared with another segment. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Classifying every pair of wires as forced to cross, forced not to cross, or freely choosable, then counting using a merge sort based inversion count. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Sorting |
| Interview Focus | Recognizing that 2 wires targeting different bottom segments are forced into crossing or not crossing based purely on the relative order of their segments, while 2 wires targeting the exact same bottom segment can always be arranged to cross, turning the problem into counting non-decreasing pairs. |

---

## Understand the Problem

For 2 wires starting at top segments i and j with i less than j, if their target bottom segments are different, the wires are geometrically forced to cross whenever the target segments appear in the opposite relative order, since 1 wire runs from an earlier top point to a later bottom point while the other runs from a later top point to an earlier bottom point, and such wires must intersect regardless of the exact points chosen within their segments. If the target segments instead preserve the same relative order, the wires are forced to never cross, again regardless of the exact points chosen. Only when 2 wires share the exact same target bottom segment is there genuine freedom, since the specific points within that shared segment can always be arranged to make them cross.

> **A Simple Way to Picture This**
> 
> Picture 2 straight strings tied between an upper rail and a lower rail. If one string's lower end sits entirely to the left of the other's lower end while its upper end sits to the right, the two strings simply must cross somewhere in between, no matter how you nudge either end within its own designated stretch. Only when both strings are heading toward the exact same stretch on the lower rail can you slide their endpoints around freely enough to choose whether they cross.

---

## Understand with Examples

### Example: a = [2, 1]

Wire 1 targets segment 2, and wire 2 targets segment 1, different targets with the relative order reversed compared to their top positions, forcing these 2 wires to cross regardless of exact point choice. This gives exactly 1 forced crossing, matching the expected output.

![Wires with reversed relative target order are geometrically forced to cross, contributing to the total regardless of how the exact endpoints are chosen.](../images/cf-1676h2-maximum-crossings-hard-version/1786273027664-49882.png)

*Wires with reversed relative target order are geometrically forced to cross, contributing to the total regardless of how the exact endpoints are chosen.*

### Example: a = [2, 2, 2]

All 3 wires target the exact same bottom segment, giving complete freedom to arrange their endpoints within that shared segment. Choosing to reverse their relative order within that segment makes every single pair cross each other, giving all 3 possible pairs crossing, matching the expected output of 3.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for 2 wires with different target segments, whether they cross is completely determined by the relative order of their top positions versus their target bottom segments, with no freedom involved at all.  
>   
> Observation 2: a pair with different targets crosses exactly when the earlier top wire targets a later bottom segment, which is precisely the classic definition of an inversion between the top position order and the target value order.  
>   
> Observation 3: for 2 wires sharing the exact same target segment, there is always enough room within that single shared segment to choose endpoints making them cross, so every such pair should be counted toward the maximum as well.  
>   
> Observation 4: the total maximum crossings is therefore the count of strict inversions, pairs with an earlier position but a strictly larger target value, plus the count of pairs sharing the exact same target value, both computable efficiently using a merge sort based counting technique and a simple frequency tally.

![Counting strict inversions for differing targets, plus counting same-target pairs directly, together give the maximum achievable number of crossings.](../images/cf-1676h2-maximum-crossings-hard-version/1786273029917-786591774.png)

*Counting strict inversions for differing targets, plus counting same-target pairs directly, together give the maximum achievable number of crossings.*

This turns the whole problem into counting, using an efficient merge sort based technique, how many pairs have an earlier position with a strictly larger target value, then separately adding the count of pairs that happen to share the exact same target value, since those can always be arranged to cross as well.

---

## Brute Force Solution

A more roundabout way to solve this is to check every possible pair of wires directly, classifying each pair according to their relative target order and summing up the forced and freely chosen crossings.

### Step by step algorithm

- For every possible pair of top positions, with the earlier position always considered first, compare their target bottom segments.
- If the earlier position's target is strictly larger than the later position's target, count this pair as a forced crossing.
- If both positions share the exact same target, count this pair as a freely achievable crossing as well.
- Sum up the total count across every pair to get the maximum number of crossings.

![Checking every possible pair of wires directly and classifying each one finds the answer, but at overwhelming cost as the number of wires grows.](../images/cf-1676h2-maximum-crossings-hard-version/1786273032330-302319297.png)

*Checking every possible pair of wires directly and classifying each one finds the answer, but at overwhelming cost as the number of wires grows.*

**python**

```python
def brute_force(a):
    n = len(a)
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            if a[i] >= a[j]:
                count += 1
    return count
```

**java**

```java
static long bruteForce(int[] a) {
    int n = a.length;
    long count = 0;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if (a[i] >= a[j]) count++;
        }
    }
    return count;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a) {
    int n = a.size();
    long long count = 0;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if (a[i] >= a[j]) count++;
        }
    }
    return count;
}
```

### Why the code is written this way

- Every possible pair of positions is checked directly, covering every conceivable combination.
- For each pair, the condition of the earlier target being at least as large as the later target directly captures both forced crossings and freely achievable same-target crossings.
- The total count across every qualifying pair is accumulated as the final answer.

---

## Analyze the Brute Force

This method is correct, since it directly checks every possible pair, but the number of pairs grows quadratically with n, making this approach infeasible once n grows large, especially given n can reach up to 200000.

> **Time and Space Complexity**
> 
> Time: O(n squared), infeasible for large n.  
> Space: O(1) per pair check.

The brute force wastes enormous effort checking every pair individually, when a merge sort based inversion count, combined with a simple frequency based tally of same-target pairs, computes the same total using well known efficient techniques.

---

## Optimize the Solution

Count strict inversions, pairs with an earlier position and a strictly larger target, using merge sort, then separately add the count of pairs sharing the exact same target value.

- Use a merge sort based divide and conquer approach to count how many pairs have an earlier position with a strictly larger target value than a later position.
- Count the frequency of every distinct target value across the array.
- For each distinct target value, compute how many pairs of positions share that exact value, using the standard formula for choosing 2 from that frequency.
- Sum the strict inversion count and the total same-target pair count to get the final answer.

---

## Optimized Solution

### Dry run for a = [4, 1, 4, 6, 7, 7, 5]

Counting strict inversions, pairs with an earlier position and a strictly larger target value, gives a certain count using the merge sort technique. Separately, the value 4 appears twice, contributing 1 same-target pair, and the value 7 appears twice, contributing another same-target pair, adding 2 more pairs on top of the strict inversion count. Combining both counts gives a total of 6, matching the expected output exactly.

### Why This Works

Since a strict inversion, an earlier position with a strictly larger target, always corresponds to a geometrically forced crossing, and a shared target value always corresponds to a freely achievable crossing through appropriate endpoint placement, summing these 2 separately counted categories exactly captures every possible crossing achievable under an optimal arrangement. The merge sort based technique counts strict inversions in log linear time by tracking, during each merge step, how many elements from the left half exceed the current element being merged from the right half.

![Combining a merge sort based strict inversion count with a direct frequency based same-target pair count gives the true maximum number of crossings.](../images/cf-1676h2-maximum-crossings-hard-version/1786273037665-745849097.png)

*Combining a merge sort based strict inversion count with a direct frequency based same-target pair count gives the true maximum number of crossings.*

### Code walkthrough

**python**

```python
from collections import Counter


def merge_count_strict(arr):
    if len(arr) <= 1:
        return arr, 0
    mid = len(arr) // 2
    left, cl = merge_count_strict(arr[:mid])
    right, cr = merge_count_strict(arr[mid:])
    merged = []
    i = j = 0
    count = cl + cr
    while i < len(left) and j < len(right):
        if left[i] <= right[j]:
            merged.append(left[i])
            i += 1
        else:
            merged.append(right[j])
            j += 1
            count += len(left) - i
    merged.extend(left[i:])
    merged.extend(right[j:])
    return merged, count


def solve(a):
    _, strict_inversions = merge_count_strict(a[:])
    freq = Counter(a)
    same_target_pairs = sum(f * (f - 1) // 2 for f in freq.values())
    return strict_inversions + same_target_pairs
```

**java**

```java
static long solve(int[] a) {
    // Use merge sort to count strict inversions, then add same-target
    // pairs computed directly from value frequencies.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(vector<int>& a) {
    // Use merge sort to count strict inversions, then add same-target
    // pairs computed directly from value frequencies.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since the merge sort based inversion count runs in O(n log n) time and the frequency based same-target pair count runs in O(n) time, this approach already achieves the optimal asymptotic complexity, matching the well known lower bound for comparison based inversion counting.

> **Why There Is Only One Real Rule Here**
> 
> Once the problem is correctly split into a strict inversion count and a same-target pair count, both computed using standard, well known efficient techniques, there is nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair directly) | O(n squared) | O(1) | Correct but infeasible for large n. |
| Optimized (merge sort inversions plus frequency count) | O(n log n) | O(n) | The expected answer, combining 2 well known efficient counting techniques. |

---

## Key Takeaways

The core idea is that wires targeting different bottom segments are geometrically forced to cross or not cross based purely on relative order, forming a classic strict inversion count, while wires sharing the exact same target segment always have the freedom to be arranged to cross, contributing an additional count based purely on value frequency.

### Common Mistakes

- Forgetting to separately handle same-target pairs, incorrectly treating them as either always forced to cross or always forced not to cross.
- Using a strict versus non-strict inequality inconsistently between the inversion count and the same-target pair count, leading to double counting or undercounting.
- Implementing the merge sort based inversion count incorrectly, miscounting the number of remaining elements when a right element is smaller.
- Using a data type too small to hold the total crossing count, since it can be as large as n choose 2 for large n.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | No pairs exist at all, giving an answer of 0 trivially. |
| Every wire targets the exact same segment | The answer becomes exactly n choose 2, since every possible pair can be arranged to cross. |
| The array is already sorted in increasing order | No forced crossings and no same-target pairs exist, giving an answer of 0. |
| The array is sorted in strictly decreasing order | Every possible pair is a forced crossing, giving the maximum possible answer of n choose 2. |

### Interview Tips

This problem rewards recognizing the subtle 3 way classification of every pair, forced crossing, forced non-crossing, or freely choosable, based purely on comparing target segments, and then connecting the forced crossing count directly to the classic inversion counting technique. Explaining why same-target pairs deserve separate treatment, since they represent genuine freedom rather than a forced outcome, demonstrates careful problem decomposition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the minimum number of crossings instead of the maximum, think about how same-target pairs would then always be arranged to avoid crossing instead, changing only that second term.  
>   
> If they say can you also construct the actual optimal wire endpoints, think about how same-target wires would need their endpoints reversed relative to their top order to achieve every possible crossing.  
>   
> If they say what if more than 2 terminals were stacked, think about how the pairwise crossing analysis would need to extend across multiple adjacent terminal pairs.

### Interview Follow up Questions

- How would this approach change if you needed the minimum number of crossings instead of the maximum?
- Can you construct the actual optimal endpoint placement for every wire, not just count the crossings?
- What changes if there were 3 or more stacked terminals instead of just 2?
- How would you count crossings efficiently if wires could also be added or removed dynamically?

### Pattern Connections

- Inversion counting problems, a classic divide and conquer application using a modified merge sort to count out of order pairs efficiently.
- Frequency based pair counting problems, where counting pairs sharing an exact value reduces to a simple combinatorial formula applied per distinct value.
- Forced versus free relationship classification problems generally, where distinguishing which pairs are structurally determined from which pairs offer genuine choice simplifies an optimization problem significantly.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time and O(n) space, dominated by the merge sort based inversion count.

---

## Final Summary

- Pattern: classifying every pair of wires as forced to cross, forced not to cross, or freely choosable, then counting using a merge sort based inversion count.
- Core Idea: pairs with different, reversed order targets are forced to cross, forming a classic strict inversion count, while pairs sharing the exact same target can always be arranged to cross as well.
- Time: O(n log n) for the optimized method, O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: same-target pairs represent genuine freedom and must be counted separately from the geometrically forced strict inversions.
- Interview Difficulty: hard, an elegant combination of geometric reasoning and the classic inversion counting technique.
- One line memory trick: count strict inversions for differing targets, then add same-target pairs by frequency.

---

# Practice in the code editor

## Problem

The only difference between the two versions is that in this version n = a_j: if a_i > a_j their ends are forced to be in opposite order, and if a_i = a_j you may order the two endpoints inside the shared bottom segment so that they cross. If a_i < a_j the wires can never cross.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the array. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one line with a single integer: the maximum number of crossings.

## Examples

**Example 1**

```
Input:  n = 2, a = [2, 1]
Output: 1
```

Wire 1 goes from top segment 1 to bottom segment 2 and wire 2 goes from top segment 2 to bottom segment 1, so the two wires must cross. The answer is 1.
**Example 2**

```
Input:  n = 3, a = [2, 2, 2]
Output: 3
```

All three wires end on bottom segment 2. Placing their bottom endpoints in reverse order (wire 3 leftmost, wire 1 rightmost) makes every pair cross, giving 3 crossings.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 2 * 10^5`
- `1 <= a_i <= n`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

Different-target pairs with reversed relative order are forced to cross.

</details>

<details><summary>Hint 2</summary>

Same-target pairs can always be arranged to cross.

</details>

<details><summary>Hint 3</summary>

Count strict inversions via merge sort, then add same-target pairs by frequency.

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
        vector<int> a(n);
        for (auto &x : a) cin >> x;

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
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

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
        n = int(input())
        a = list(map(int, input().split()))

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
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
2
2 1
```

Expected output:

```
1
```
**Test 2**

Input:

```
1
3
2 2 2
```

Expected output:

```
3
```

