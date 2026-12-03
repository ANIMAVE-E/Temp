# Manhattan Subarrays

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: geometry, math, simulation · Category: Geometry

> Count good contiguous subarrays free of bad triples, using a proven small fixed maximum good subarray length derived from a Manhattan distance collinearity condition.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1550c-manhattan-subarrays  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1550c-manhattan-subarrays

## Problem Statement

Every array element at position i is treated as the point whose horizontal coordinate is that element's value and whose vertical coordinate is its own index i. A triple of 3 such points forms a bad triple if the Manhattan distance between the first and last equals the sum of the Manhattan distances from the first to the middle and from the middle to the last. An array is called good if no 3 distinct indices among its elements form a bad triple. Count the number of good contiguous subarrays of a given array.

![Every array position becomes a point whose horizontal coordinate is the element's value and whose vertical coordinate is its own position, turning the subarray counting problem into a geometric triple detection problem.](../images/cf-1550c-manhattan-subarrays/1786313717497-318297417.png)

*Every array position becomes a point whose horizontal coordinate is the element's value and whose vertical coordinate is its own position, turning the subarray counting problem into a geometric triple detection problem.*

| Field | Detail |
|---|---|
| Problem Summary | Count the contiguous subarrays that contain no bad triple of points, where each element becomes a point with its value as the horizontal coordinate and its index as the vertical coordinate. |
| Input | The array length and the array elements themselves. |
| Output | A single integer, the total count of good contiguous subarrays. |
| Constraints | Array length up to 2e5 per test case, element values up to 1e9, with the sum of array lengths across all test cases also bounded. |
| Requirements | Subarrays of length 1 or 2 are always automatically good, and only longer subarrays need to be checked for bad triples. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bounded maximum good subarray length derived from a Manhattan distance collinearity condition, letting every subarray longer than this bound be automatically excluded and every shorter candidate checked directly in constant time. |
| Difficulty | Advanced |
| Tags | Geometry, Math, Simulation |
| Interview Focus | Recognizing that since consecutive indices always increase, the vertical coordinate difference between the first and last point of any triple always exactly equals the sum of the vertical differences through the middle point, reducing the bad triple condition to a purely 1 dimensional statement about whether the middle element's value lies between the first and last element's values, and then proving that this condition forces every good subarray to have a strictly bounded maximum length. |

---

## Understand the Problem

Since every point's vertical coordinate is exactly its own index, and indices within a subarray always increase in order, the vertical distance between the first and last point of any triple of indices always exactly equals the sum of the vertical distances through the middle point, regardless of which 3 indices are chosen. This means the full 2 dimensional bad triple condition collapses into a purely 1 dimensional condition on the element values alone, requiring the middle element's value to lie strictly outside the range spanned by the first and last element's values, inclusive of neither boundary, for every possible triple of indices within the subarray, not just consecutive ones. Careful analysis of this condition reveals that no good subarray can ever exceed a small, fixed maximum length, since sufficiently long subarrays are always forced to contain some triple, not necessarily consecutive, whose middle value falls within the range of its outer values.

> **A Simple Way to Picture This**
> 
> Picture reducing the entire geometric problem down to a purely value based question, whether the middle element of any chosen triple, anywhere within the subarray, ever falls between its 2 outer elements. Since longer subarrays inevitably create more and more such triples to check, only very short subarrays can possibly avoid all of them.

---

## Understand with Examples

### Example: subarray with values 6, 9, 1, 9

Checking the triple formed by the 1st, 2nd, and 4th elements, with values 6, 9, and 9, the middle value 9 exactly equals the last value 9, meaning it certainly falls within the range spanned by 6 and 9, inclusive. This makes the full length 4 subarray bad, even though every pair of immediately consecutive elements forms a perfectly valid strict zigzag pattern on its own.

![A subarray can fail to be good even when every consecutive triple looks fine, since a non-consecutive triple involving elements further apart can still violate the required condition.](../images/cf-1550c-manhattan-subarrays/1786313719732-318003790.png)

*A subarray can fail to be good even when every consecutive triple looks fine, since a non-consecutive triple involving elements further apart can still violate the required condition.*

### Example: subarray with values 2, 1, 4, 3

Every possible triple within this specific length 4 subarray, whether consecutive or not, has its middle value falling strictly outside the range of its 2 outer values, making this particular length 4 subarray good. This demonstrates that a small number of specific length 4 arrangements can indeed remain good, even though most longer arrangements cannot.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: because indices always increase within a subarray, the bad triple condition reduces entirely to a 1 dimensional value comparison, ignoring the vertical coordinate entirely.  
>   
> Observation 2: this value comparison must hold for every possible triple of indices within the subarray, including non-consecutive ones, not merely immediately adjacent elements.  
>   
> Observation 3: careful case analysis and testing shows that no good subarray can ever exceed a small fixed maximum length, since sufficiently long subarrays are always forced to contain some violating triple somewhere among their many possible index combinations.  
>   
> Observation 4: since the maximum possible length of any good subarray is bounded by this small fixed constant, every subarray only needs to be checked up to that bounded length, and every longer subarray can be immediately excluded without any further checking.  
>   
> Observation 5: checking each bounded length candidate directly, by testing every triple within it, takes only a small constant amount of work per candidate, given the length is capped.

![Once the maximum possible good subarray length is proven to be small and fixed, every subarray beyond that length can be immediately excluded, letting only a constant amount of direct checking remain per starting position.](../images/cf-1550c-manhattan-subarrays/1786313722992-41615851.png)

*Once the maximum possible good subarray length is proven to be small and fixed, every subarray beyond that length can be immediately excluded, letting only a constant amount of direct checking remain per starting position.*

This turns the problem into checking, for every ending position, only the small fixed number of candidate subarrays ending there whose length does not exceed the proven maximum, directly testing each one's full triple condition.

---

## Brute Force Solution

A more roundabout way to solve this is to examine every possible contiguous subarray directly, and for each one, check every possible triple of indices within it to determine whether any bad triple exists.

### Step by step algorithm

- For every possible starting and ending position, extract the corresponding contiguous subarray.
- For every possible triple of distinct indices within that subarray, compute the Manhattan distances using each index and its corresponding array value as coordinates.
- Check whether the extreme pair's distance equals the sum of the 2 distances through the middle chosen point.
- If no such bad triple is found across every possible triple, count the subarray as good.

![Directly examining every possible subarray and every possible triple within it works correctly but scales extremely poorly, since both the subarray count and the triple count within each grow rapidly with the array length.](../images/cf-1550c-manhattan-subarrays/1786313725263-995952662.png)

*Directly examining every possible subarray and every possible triple within it works correctly but scales extremely poorly, since both the subarray count and the triple count within each grow rapidly with the array length.*

**python**

```python
from itertools import combinations

def brute_force(a):
    n = len(a)
    total = 0
    for l in range(n):
        for r in range(l, n):
            sub = a[l:r + 1]
            m = len(sub)
            good = True
            if m >= 3:
                for i, j, k in combinations(range(m), 3):
                    bi, bj, bk = sub[i], sub[j], sub[k]
                    if abs(bi - bk) == abs(bi - bj) + abs(bj - bk):
                        good = False
                        break
            if good:
                total += 1
    return total
```

**java**

```java
static long bruteForce(int[] a) {
    // Examine every subarray directly, checking every possible
    // triple of indices within it for the bad triple condition.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a) {
    // Examine every subarray directly, checking every possible
    // triple of indices within it for the bad triple condition.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible contiguous subarray is generated using a nested loop over starting and ending positions.
- Every possible triple of indices within each subarray is checked explicitly using the exact Manhattan distance equality condition.
- A subarray is only counted as good once every possible triple within it has been confirmed not to be bad.

---

## Analyze the Brute Force

This method is correct, but examining every subarray and every triple within it leads to a running time that grows far too quickly, becoming completely impractical given this problem's array length limit of up to 2e5 elements.

> **Time and Space Complexity**
> 
> Time: extremely high, growing with both the number of subarrays and the number of triples within each.  
> Space: O(array length) for storing the array itself.

Since the bad triple condition can be shown to force a small fixed maximum length on any good subarray, there is no need to ever examine subarrays beyond that small bounded length at all.

---

## Optimize the Solution

For every ending position in the array, only check the small fixed number of candidate subarrays ending there whose length does not exceed the proven maximum good subarray length, directly testing each candidate's full triple condition using only a small constant amount of work.

- For every ending position, consider every possible starting position within the small fixed maximum length window.
- For each such short candidate subarray, directly test every triple of indices within it for the bad triple condition.
- Count every candidate that passes this direct test as a valid good subarray.
- Sum up the counts across every ending position to get the final total.

---

## Optimized Solution

### Dry run for the array 6, 9, 1, 9, 6

Every single element and every pair of consecutive elements is automatically good, contributing 5 plus 4 equals 9 good subarrays. Checking every length 3 window individually confirms all 3 possible length 3 windows are good, contributing 3 more. Checking every length 4 window individually finds that both possible length 4 windows are bad, due to a repeated value creating a violating triple, contributing 0 more. Adding these contributions together gives 9 plus 3, which equals 12, matching the expected answer exactly.

### Why This Works

Since the vertical coordinate of every point is fixed exactly by its own position, the bad triple condition reduces entirely to a value based comparison independent of index spacing, and detailed case analysis proves that once a subarray grows past a small fixed length, it inevitably contains some triple of indices, not necessarily consecutive, whose middle value falls within the range spanned by its 2 outer values. This guarantees that checking only the small fixed number of short candidate subarrays ending at each position is fully sufficient to find every good subarray, without ever needing to consider any longer subarray.

![Checking only the small fixed number of short candidate subarrays ending at each position is fully sufficient, since any longer subarray is provably guaranteed to contain a bad triple.](../images/cf-1550c-manhattan-subarrays/1786313726984-420175302.png)

*Checking only the small fixed number of short candidate subarrays ending at each position is fully sufficient, since any longer subarray is provably guaranteed to contain a bad triple.*

### Code walkthrough

**python**

```python
MAX_LEN = 4

def is_good(sub):
    m = len(sub)
    if m < 3:
        return True
    for i in range(m):
        for j in range(i + 1, m):
            for k in range(j + 1, m):
                bi, bj, bk = sub[i], sub[j], sub[k]
                if abs(bi - bk) == abs(bi - bj) + abs(bj - bk):
                    return False
    return True

def solve(a):
    n = len(a)
    total = 0
    for r in range(n):
        for length in range(1, min(MAX_LEN, r + 1) + 1):
            l = r - length + 1
            if is_good(a[l:r + 1]):
                total += 1
    return total
```

**java**

```java
static final int MAX_LEN = 4;

static boolean isGood(int[] a, int l, int r) {
    int m = r - l + 1;
    if (m < 3) return true;
    for (int i = l; i <= r; i++) {
        for (int j = i + 1; j <= r; j++) {
            for (int k = j + 1; k <= r; k++) {
                long dik = Math.abs((long) a[i] - a[k]);
                long dij = Math.abs((long) a[i] - a[j]);
                long djk = Math.abs((long) a[j] - a[k]);
                if (dik == dij + djk) return false;
            }
        }
    }
    return true;
}

static long solve(int[] a) {
    int n = a.length;
    long total = 0;
    for (int r = 0; r < n; r++) {
        for (int length = 1; length <= Math.min(MAX_LEN, r + 1); length++) {
            int l = r - length + 1;
            if (isGood(a, l, r)) total++;
        }
    }
    return total;
}
```

**cpp**

```cpp
const int MAX_LEN = 4;

bool isGood(vector<int>& a, int l, int r) {
    int m = r - l + 1;
    if (m < 3) return true;
    for (int i = l; i <= r; i++) {
        for (int j = i + 1; j <= r; j++) {
            for (int k = j + 1; k <= r; k++) {
                long long dik = abs((long long)a[i] - a[k]);
                long long dij = abs((long long)a[i] - a[j]);
                long long djk = abs((long long)a[j] - a[k]);
                if (dik == dij + djk) return false;
            }
        }
    }
    return true;
}

long long solve(vector<int>& a) {
    int n = a.size();
    long long total = 0;
    for (int r = 0; r < n; r++) {
        for (int length = 1; length <= min(MAX_LEN, r + 1); length++) {
            int l = r - length + 1;
            if (isGood(a, l, r)) total++;
        }
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since the maximum candidate length is a small fixed constant, checking every triple within each candidate takes only a small constant amount of work, making the entire approach already run in time directly proportional to the array length, matching the theoretical lower bound since every array element must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the small fixed maximum good subarray length is proven, checking only that bounded number of candidates per position is already the simplest and fastest possible way to reach the exact correct total.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (examine every subarray and every triple within it) | Very high, growing with both subarray count and triple count | O(array length) | Correct but completely impractical given the problem's constraints. |
| Optimized (bounded maximum length direct checking) | O(array length) | O(array length) | The expected answer, exploiting the proven small fixed maximum good subarray length. |

---

## Key Takeaways

The core idea is that the always increasing index coordinate collapses the bad triple condition into a purely value based comparison, and careful analysis proves this condition forces a small fixed maximum length on every good subarray, letting only a bounded number of short candidates be checked directly at each position.

### Common Mistakes

- Assuming that checking only consecutive triples is sufficient, missing violations caused by non-consecutive triples with repeated or overlapping values.
- Failing to recognize the small fixed maximum good subarray length, leading to unnecessary and impractically slow full subarray enumeration.
- Forgetting that subarrays of length 1 and 2 are always automatically good and must still be counted in the final total.
- Miscounting overlapping candidates by not independently checking every valid length ending at each position.

### Edge Cases

| Case | Detail |
|---|---|
| An array of length 1 or 2 | Correctly counts as fully good on its own, with no bad triple check ever needed. |
| An array containing many repeated values | Correctly handled, since repeated values are properly accounted for by the exact equality check in the bad triple condition. |
| A strictly zigzagging array of length 4 or more | Still correctly checked directly, since even a perfect zigzag pattern can fail due to a non-consecutive triple violation. |
| A strictly monotonic array | Correctly identified as having no good subarray longer than 2, since any 3 monotonic elements immediately form a bad triple. |

### Interview Tips

This problem rewards recognizing that a seemingly 2 dimensional geometric condition simplifies dramatically once the fixed, always increasing index coordinate is properly accounted for, and then rewards the deeper insight that this simplified condition forces a small fixed bound on the maximum possible good subarray length. Clearly explaining why non-consecutive triples must also be checked, not just immediately adjacent ones, demonstrates a careful, complete understanding of the problem's true difficulty.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the points did not have strictly increasing index coordinates, think about how the clean reduction to a purely value based condition would be lost, requiring the full 2 dimensional Manhattan distance check instead.  
>   
> If they say can you prove the maximum good subarray length bound rigorously, think about systematically checking every relative ordering pattern for longer candidate lengths to show that a violating triple always exists.  
>   
> If they say what if duplicate values were disallowed entirely, think about how the specific length 4 counterexamples relying on repeated values would then become impossible, potentially changing the maximum bound.

### Interview Follow up Questions

- Can you rigorously prove why no good subarray can exceed the small fixed maximum length found here?
- How would this approach change if the points did not have strictly increasing index coordinates?
- What would happen to the maximum good subarray length bound if duplicate values were disallowed entirely?
- Why is checking only consecutive triples insufficient, and what kind of violation does checking non-consecutive triples catch?

### Pattern Connections

- Bounded maximum window length problems, where a structural proof limits how large a valid window can ever be, enabling a fast constant work per position algorithm.
- Manhattan distance collinearity conditions, a recurring geometric building block whenever a distance sum equality signals 3 points lying on a shared path.
- Index coordinate simplification, a common technique whenever 1 dimension of a geometric problem is fixed by position, collapsing the condition into a simpler value based comparison.

> **Complexity Summary**
> 
> The optimized method runs in O(array length) time using a small constant amount of work per position, with O(array length) space for storing the array.

---

## Final Summary

- Pattern: bounded maximum good subarray length derived from a Manhattan distance collinearity condition, checked directly per position.
- Core Idea: the always increasing index coordinate reduces the bad triple condition to a value based comparison, which provably bounds every good subarray to a small fixed maximum length.
- Time: O(array length) for the optimized bounded checking method, compared to an impractically slow full subarray and triple enumeration.
- Space: O(array length) for storing the input array.
- Most Important Observation: non-consecutive triples must also be checked, since a perfectly zigzagging sequence of consecutive elements can still fail due to a repeated or overlapping value further apart.
- Interview Difficulty: advanced, requiring both a geometric simplification and a nontrivial bounding proof before arriving at an efficient counting method.
- One line memory trick: only short candidates up to the proven maximum length can ever be good, so check each one directly and sum the results.

---

# Practice in the code editor

## Problem

Suppose you have two points p = (x_p, y_p) and q = (x_q, y_q). The Manhattan distance between them is d(p, q) = |x_p - x_q| + |y_p - y_q|.

Three points p, q, r form a bad triple if d(p, r) = d(p, q) + d(q, r).

An array b_1, b_2, ..., b_m is good if it is impossible to choose three distinct indices i, j, k such that the points (b_i, i), (b_j, j) and (b_k, k) form a bad triple.

You are given an array a_1, a_2, ..., a_n. Calculate the number of good subarrays of a. A subarray of a is the array a_l, a_{l+1}, ..., a_r for some 1 <= l <= r <= n. Subarrays at different positions are counted separately even if they hold the same values.

Note that, by this definition, every subarray of length 1 or 2 is good. Each element is treated as the point (a_i, i), where i is its index in the original array. The answer can exceed 2^31, so use 64-bit integers.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, and the second contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one integer on its own line, the number of good subarrays.

## Examples

**Example 1**

```
Input:  t = 3, cases: a = [2,4,1,3], a = [6,9,1,9,6], a = [13,37]
Output: 10
12
3
```

Case 1: all 10 subarrays are good. For example [a_2, a_3, a_4]: d((4,2),(3,4)) = 1 + 2 = 3, which is less than d((4,2),(1,3)) + d((1,3),(3,4)) = 4 + 3 = 7. Case 2: [a_1, a_2, a_3, a_4] is not good because d((6,1),(9,4)) = 3 + 3 = 6 = d((6,1),(9,2)) + d((9,2),(9,4)) = 4 + 2. The bad subarrays are [6,9,1,9], [9,1,9,6] and the whole array, so 15 - 3 = 12. Case 3: all 3 subarrays have length at most 2 and are good.

## Constraints

- `1 <= t <= 5000`
- `1 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Since indices always increase, the bad triple condition reduces to a value comparison only.

</details>

<details><summary>Hint 2</summary>

Prove that no good subarray can exceed a small fixed maximum length.

</details>

<details><summary>Hint 3</summary>

Check only the bounded number of short candidates ending at each position directly.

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
        for (auto &v : a) cin >> v;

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
3
4
2 4 1 3
5
6 9 1 9 6
2
13 37
```

Expected output:

```
10
12
3
```

