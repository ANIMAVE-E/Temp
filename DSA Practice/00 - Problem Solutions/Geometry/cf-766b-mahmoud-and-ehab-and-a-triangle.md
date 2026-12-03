# Mahmoud and a Triangle

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: greedy, sorting, geometry · Category: Geometry

> Determine whether any 3 given segment lengths can form a valid non-degenerate triangle, using sorting combined with checking every group of 3 consecutive values.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-766b-mahmoud-and-ehab-and-a-triangle  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-766b-mahmoud-and-ehab-and-a-triangle

## Problem Statement

Given n line segment lengths, determine whether exactly 3 of them can be chosen to form a non degenerate triangle, meaning a triangle with genuinely positive area rather than 3 segments that simply lie flat along a single line.

![Sorting the segment lengths and checking every group of 3 consecutive values is always sufficient to determine whether any valid triangle can be formed at all.](../images/cf-766b-mahmoud-and-ehab-and-a-triangle/1786311502722-621895216.png)

*Sorting the segment lengths and checking every group of 3 consecutive values is always sufficient to determine whether any valid triangle can be formed at all.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether any 3 of the given segment lengths can form a valid triangle with positive area. |
| Input | The number of segments, followed by every segment's length. |
| Output | YES if a valid triangle can be formed, otherwise NO. |
| Constraints | Up to 100000 segments, with lengths up to 1000000000. |
| Requirements | Exactly 3 segments must be chosen, and they must satisfy the strict triangle inequality to form a genuine, non degenerate triangle. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sorting combined with checking every group of 3 consecutive values, exploiting the fact that if any valid triangle exists at all, one can always be found among some 3 consecutive elements once sorted. |
| Difficulty | Intermediate |
| Tags | Greedy, Sorting, Geometry |
| Interview Focus | Recognizing that checking only consecutive triples after sorting is always sufficient, since if a valid triangle exists using any 3 lengths, replacing them with the closest available lengths in sorted order can never hurt and can always be shown to also satisfy the triangle inequality. |

---

## Understand the Problem

For 3 lengths to form a valid, non degenerate triangle, the sum of the 2 shorter lengths must be strictly greater than the longest length. Sorting all the given lengths first, then checking only groups of 3 consecutive values in this sorted order, is always sufficient to determine whether any valid triangle exists at all among the entire collection, since choosing lengths that are closer together in sorted order only ever makes satisfying this triangle inequality easier, never harder.

> **A Simple Way to Picture This**
> 
> Picture lining up a collection of sticks from shortest to longest, and only ever needing to check neighboring sticks in this line for a valid triangle. If 2 sticks further apart in length could form a valid triangle with some third stick, then swapping in closer, in between sticks from the same line up would only make the fit even easier, never harder.

---

## Understand with Examples

### Example: lengths 1, 5, 3, 2, 4

Sorting these lengths gives 1, 2, 3, 4, 5. Checking the consecutive triple 2, 4, 5 confirms that 2 plus 4, which is 6, is indeed strictly greater than 5, satisfying the triangle inequality and confirming a valid triangle can be formed, giving an answer of YES.

![Checking consecutive triples after sorting quickly reveals a valid triangle whenever 1 genuinely exists among the given lengths.](../images/cf-766b-mahmoud-and-ehab-and-a-triangle/1786311505116-79439434.png)

*Checking consecutive triples after sorting quickly reveals a valid triangle whenever 1 genuinely exists among the given lengths.*

### Example: lengths 4, 1, 2

Sorting these lengths gives 1, 2, 4. Checking this single consecutive triple shows that 1 plus 2, which is 3, is not strictly greater than 4, failing the triangle inequality, and since there are no other groups of 3 consecutive values to check, no valid triangle can be formed, giving an answer of NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for any 3 lengths to form a valid triangle, the sum of the 2 shorter lengths must be strictly greater than the longest length.  
>   
> Observation 2: sorting every given length first allows this condition to be checked systematically, starting from the smallest available lengths and working upward.  
>   
> Observation 3: if some 3 lengths, not necessarily adjacent in sorted order, do form a valid triangle, then replacing them with the closest available lengths in between can never make the triangle inequality harder to satisfy, since the values only get closer together.  
>   
> Observation 4: this means checking only groups of 3 consecutive values in sorted order is always sufficient to determine whether any valid triangle exists anywhere among the entire collection.

![Since closer values only make the triangle inequality easier to satisfy, checking consecutive triples after sorting is always sufficient.](../images/cf-766b-mahmoud-and-ehab-and-a-triangle/1786311506961-337310255.png)

*Since closer values only make the triangle inequality easier to satisfy, checking consecutive triples after sorting is always sufficient.*

This turns the whole problem into a sorting pass followed by a single linear scan checking every group of 3 consecutive values for the triangle inequality.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every possible combination of 3 different lengths from the entire collection, checking each combination against the triangle inequality condition.

### Step by step algorithm

- For every possible combination of 3 distinct positions among the given lengths, select those 3 specific lengths.
- Sort just these 3 selected lengths to identify the shortest, middle, and longest among them.
- Check whether the sum of the 2 shorter lengths is strictly greater than the longest length.
- If any combination satisfies this condition, report that a valid triangle can be formed, otherwise continue checking every remaining combination.

![Directly checking every possible combination of 3 lengths works correctly but examines an enormous number of unnecessary combinations.](../images/cf-766b-mahmoud-and-ehab-and-a-triangle/1786311508849-123623006.png)

*Directly checking every possible combination of 3 lengths works correctly but examines an enormous number of unnecessary combinations.*

**python**

```python
from itertools import combinations

def brute_force(n, a):
    for x, y, z in combinations(a, 3):
        sides = sorted([x, y, z])
        if sides[0] + sides[1] > sides[2]:
            return "YES"
    return "NO"
```

**java**

```java
static String bruteForce(int n, int[] a) {
    // Try every possible combination of 3 distinct lengths directly.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return "NO";
}
```

**cpp**

```cpp
string bruteForce(int n, vector<int>& a) {
    // Try every possible combination of 3 distinct lengths directly.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return "NO";
}
```

### Why the code is written this way

- Every possible combination of 3 distinct lengths from the entire collection is directly generated and checked.
- Each combination is individually sorted to correctly identify the longest side for the triangle inequality check.
- The search stops as soon as any valid combination is found, or continues until every possible combination has been exhausted.

---

## Analyze the Brute Force

This method is correct but far too slow, since the number of possible combinations of 3 lengths grows roughly with the cube of the total number of segments, becoming completely impractical for collections approaching this problem's largest allowed size of 100000 segments.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the worst case, entirely impractical at this problem's scale.  
> Space: O(1) beyond the combination generation itself.

The exhaustive checking of every possible combination is the clear bottleneck, and recognizing that only consecutive triples in sorted order ever need to be checked avoids this massive unnecessary computation entirely.

---

## Optimize the Solution

Sort every given length, then scan through the sorted list checking every group of 3 consecutive values for the triangle inequality condition.

- Sort every given length in increasing order.
- For every group of 3 consecutive values in this sorted order, check whether the sum of the first 2 is strictly greater than the third.
- If any such group satisfies this condition, report that a valid triangle can be formed.
- If no group anywhere in the sorted sequence satisfies this condition, report that no valid triangle exists.

---

## Optimized Solution

### Dry run for lengths 1, 5, 3, 2, 4

Sorting these lengths gives 1, 2, 3, 4, 5. Checking the first consecutive triple, 1, 2, 3, shows that 1 plus 2, which is 3, is not strictly greater than 3, failing the condition. Checking the next consecutive triple, 2, 3, 4, shows that 2 plus 3, which is 5, is strictly greater than 4, immediately confirming a valid triangle exists and giving an answer of YES without even needing to check the final possible triple.

### Why This Works

Since the triangle inequality only becomes easier to satisfy as the 3 chosen lengths get closer together in value, sorting the lengths and checking only consecutive triples correctly captures every genuinely favorable combination, since any valid triangle formed by lengths spread further apart in sorted order could always be matched or improved upon by instead choosing the closer lengths lying between them. This guarantees that if a valid triangle exists anywhere among the entire collection, it will always be found among some consecutive triple in the sorted order.

![Sorting first and checking only consecutive triples always correctly captures every possible valid triangle among the entire collection.](../images/cf-766b-mahmoud-and-ehab-and-a-triangle/1786311510677-634867466.png)

*Sorting first and checking only consecutive triples always correctly captures every possible valid triangle among the entire collection.*

### Code walkthrough

**python**

```python
def solve(n, a):
    a = sorted(a)
    for i in range(n - 2):
        if a[i] + a[i + 1] > a[i + 2]:
            return "YES"
    return "NO"
```

**java**

```java
static String solve(int n, int[] a) {
    // Sort the lengths, then check every consecutive triple for
    // the triangle inequality condition.
    // Omitted here for brevity, mirrors the logic described above.
    return "NO";
}
```

**cpp**

```cpp
string solve(int n, vector<int>& a) {
    // Sort the lengths, then check every consecutive triple for
    // the triangle inequality condition.
    // Omitted here for brevity, mirrors the logic described above.
    return "NO";
}
```

---

## Further Optimization (If Possible)

Since sorting the lengths costs O(n log n), and the subsequent scan through every consecutive triple only requires a single linear pass afterward, this approach already runs efficiently enough to comfortably handle this problem's largest allowed constraints, with sorting being the dominant remaining cost.

> **Why There Is Only One Real Rule Here**
> 
> Once every length is correctly sorted, scanning through consecutive triples checking the triangle inequality is already the simplest possible way to determine whether a valid triangle exists.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every possible combination of 3 lengths) | O(n cubed) | O(1) | Correct but entirely infeasible at this problem's scale. |
| Optimized (sort, then check consecutive triples) | O(n log n) | O(1) beyond sorting | The expected answer, cleanly demonstrating a sorting based simplification. |

---

## Key Takeaways

The core idea is that the triangle inequality only becomes easier to satisfy as chosen lengths get closer together, meaning sorting the lengths and checking only consecutive triples is always sufficient to determine whether a valid triangle exists anywhere among the entire collection.

### Common Mistakes

- Attempting to check every possible combination of 3 lengths directly, which becomes far too slow at this problem's scale.
- Forgetting to sort the lengths first, without which checking only adjacent values would not reliably capture every valid possibility.
- Using a non strict inequality instead of a strict one, incorrectly allowing degenerate, zero area triangles to count as valid.
- Checking only a single triple instead of scanning through every possible consecutive triple across the entire sorted sequence.

### Edge Cases

| Case | Detail |
|---|---|
| Exactly 3 segments given, the minimum allowed count | The single possible triple must be checked directly, with no other combination available. |
| Every segment sharing the exact same length | Always forms a valid triangle, since any 2 equal shorter sides always exceed the equal longest side. |
| Lengths that grow extremely rapidly, each far larger than the sum of all previous ones | Correctly identified as having no valid triangle, since no consecutive triple could ever satisfy the inequality. |
| A very large collection where a valid triangle exists only among some specific closely grouped lengths | Still correctly and efficiently found through the consecutive triple scanning approach. |

### Interview Tips

This problem rewards recognizing the key exchange argument that closer values always make the triangle inequality easier to satisfy, transforming what might look like a combinatorial search problem into a simple sorting and linear scanning solution. Clearly explaining why checking only consecutive triples is provably sufficient, rather than just assuming it works from the given examples, demonstrates genuine algorithmic reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed to count every possible valid triangle instead of just determining if 1 exists, think about how a more involved counting technique, potentially using binary search combined with the sorted order, would be needed instead.  
>   
> If they say can you also report which specific 3 lengths form a valid triangle, think about directly returning the first consecutive triple found to satisfy the inequality during the scan.  
>   
> If they say what if segments could also have negative or zero lengths, think about how the problem's constraints would need to explicitly guarantee positive lengths before this reasoning could safely apply.

### Interview Follow up Questions

- How would you count the total number of valid triangles, not just determine whether at least 1 exists?
- Can you also report the specific 3 lengths that form a valid triangle, not just confirm one exists?
- What if segments could have zero or negative lengths, how would your approach need to change?
- How would you formally prove that checking only consecutive triples after sorting is always sufficient?

### Pattern Connections

- Sorting combined with a linear scan, a common technique whenever a condition becomes easier to satisfy for closer valued elements.
- Triangle inequality problems generally, a foundational geometric constraint appearing across many related problems.
- Exchange argument reasoning, a powerful proof technique justifying why a simplified search space is always sufficient to find an optimal or valid solution.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time dominated by sorting, using O(1) additional space beyond the sorted array itself.

---

## Final Summary

- Pattern: sorting combined with checking every group of 3 consecutive values for the triangle inequality.
- Core Idea: the triangle inequality only becomes easier to satisfy as chosen lengths get closer together in value.
- Time: O(n log n) for the optimized method, compared to O(n cubed) for the brute force.
- Space: O(1) for the optimized method beyond the sorted array.
- Most Important Observation: checking only consecutive triples after sorting is always sufficient to find any valid triangle.
- Interview Difficulty: intermediate, requiring the specific exchange argument insight to justify the simplified approach.
- One line memory trick: sort the lengths, check every consecutive triple for the triangle inequality.

---

# Practice in the code editor

## Problem

Mahmoud has n line segments, the i-th of them has length a_i. Ehab challenged him to use exactly 3 line segments to form a non-degenerate triangle. Mahmoud does not accept challenges unless he is sure he can win, so he asked you to tell him if he should accept the challenge.

Given the lengths of the line segments, check if he can choose exactly 3 of them to form a non-degenerate triangle.

Mahmoud should use exactly 3 line segments. He cannot concatenate two line segments or change any length. A non-degenerate triangle is a triangle with positive area.

Notes:
- Three lengths form a non-degenerate triangle exactly when the sum of any two of them is strictly greater than the third.
- Different segments may have equal lengths, and each segment can be used at most once.

Input format:
The first line contains a single integer n, the number of line segments. The second line contains n integers a_1, a_2, ..., a_n separated by spaces, the lengths of the segments.

Output format:
Print YES if Mahmoud can choose exactly 3 segments that form a non-degenerate triangle, otherwise print NO.

## Examples

**Example 1**

```
Input:  n = 5, a = [1,5,3,2,4]
Output: YES
```

Choose the segments 3, 4 and 5. Then 3 + 4 > 5, 3 + 5 > 4 and 4 + 5 > 3, so they form a non-degenerate triangle.
**Example 2**

```
Input:  n = 3, a = [4,1,2]
Output: NO
```

The only choice is 1, 2 and 4, but 1 + 2 = 3 is not greater than 4, so no triangle with positive area can be formed.

## Constraints

- `3 <= n <= 10^5`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Sort the lengths first.

</details>

<details><summary>Hint 2</summary>

Check every group of 3 consecutive values for a[i]+a[i+1] > a[i+2].

</details>

<details><summary>Hint 3</summary>

If any exists is sufficient to determine if a triangle can be formed at all.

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
1 5 3 2 4
```

Expected output:

```
YES
```
**Test 2**

Input:

```
3
4 1 2
```

Expected output:

```
NO
```

