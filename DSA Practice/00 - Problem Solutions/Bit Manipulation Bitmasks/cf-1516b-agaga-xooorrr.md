# AGAGA XOOORRR

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: bitmasks · Category: Bit Manipulation Bitmasks

> Decide whether an array can be reduced, via adjacent XOR merges, to at least 2 equal remaining elements, using the total XOR invariant and a greedy segment count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1516b-agaga-xooorrr  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1516b-agaga-xooorrr

## Problem Statement

You are given an array a of length n. In one operation, you may pick two adjacent elements, remove them, and replace them with their bitwise XOR, reducing the array's length by 1. Determine whether it is possible to repeatedly apply this operation until every remaining element is equal, while leaving at least 2 elements standing.

![Every remaining element after some operations is really just the XOR of one contiguous segment of the original array.](../images/cf-1516b-agaga-xooorrr/1786262296674-712631034.png)

*Every remaining element after some operations is really just the XOR of one contiguous segment of the original array.*

| Field | Detail |
|---|---|
| Problem Summary | Decide whether an array can be reduced, using adjacent XOR merges, to at least 2 remaining elements that are all equal. |
| Input | Several test cases, each with the array length n and the array a. |
| Output | For each test case, YES if the array can be reduced this way, otherwise NO. |
| Constraints | n is up to 2000, and array values are less than 2 to the power 30. |
| Requirements | At least 2 elements must remain, and every remaining element must hold the same value. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Total XOR invariant with greedy segment counting. |
| Difficulty | Intermediate |
| Tags | Bitmasks |
| Interview Focus | Recognizing that every remaining element after repeated merges corresponds exactly to the XOR of some contiguous segment of the original array, and that the XOR of the whole array never changes no matter how merges are performed. |

---

## Understand the Problem

Since merging two adjacent elements with XOR is associative, every element remaining after any sequence of operations is exactly the XOR of one contiguous stretch of the original array, and these stretches together always partition the entire array. The XOR of the whole array therefore never changes throughout the process, since combining pieces with XOR and then XOR-ing everything together gives the same total regardless of the order operations are performed in.

> **A Simple Way to Picture This**
> 
> Picture cutting a long ribbon into several pieces, then reading off one color value per piece. No matter how you make the cuts, gluing the colors of every piece back together in order always reproduces the ribbon's original overall color. The question becomes whether some way of cutting the ribbon makes every piece show the exact same color, using at least two pieces.

---

## Understand with Examples

### Example: a = 0 2 2

The total XOR of the whole array is 0 exclusive or 2 exclusive or 2, which is 0. Splitting the array into the first element alone and the remaining two elements merged together gives a first piece of 0, and a second piece of 2 exclusive or 2, which is also 0. Both pieces equal 0, so the answer is YES, matching the expected output.

![When the total XOR is already 0, splitting the array into any two contiguous pieces always gives two equal pieces.](../images/cf-1516b-agaga-xooorrr/1786262298962-386294078.png)

*When the total XOR is already 0, splitting the array into any two contiguous pieces always gives two equal pieces.*

### Example: a = 2 3 1 10

The total XOR of the whole array is 2 exclusive or 3 exclusive or 1 exclusive or 10, which works out to 10. Since this total is not 0, achieving equal pieces requires an odd number of pieces, each equal to this total, with at least 3 needed to also satisfy the requirement of at least 2 remaining elements. Scanning through the array, no way exists to split it into 3 or more pieces that each XOR to exactly 10, so the answer is NO, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the XOR of the entire array is a fixed invariant, unaffected by any sequence of adjacent merges, since every remaining element together always XORs back to this same total.  
>   
> Observation 2: if this total is 0, splitting the array into any two contiguous pieces always gives two pieces with equal XOR values, since two values that XOR together to 0 must be equal to each other.  
>   
> Observation 3: if this total is not 0, then the remaining elements, whatever their common value, must XOR together to this nonzero total, which is only possible if there is an odd number of them, since XOR-ing the same nonzero value an even number of times always cancels to 0.  
>   
> Observation 4: since at least 2 elements are required, and the count must be odd, the smallest valid count is 3, so the question becomes whether the array can be split into at least 3 contiguous pieces each XOR-ing to exactly the total.

![A zero total always allows an easy two-way split, while a nonzero total requires at least three equal pieces.](../images/cf-1516b-agaga-xooorrr/1786262300695-113568047.png)

*A zero total always allows an easy two-way split, while a nonzero total requires at least three equal pieces.*

This turns the whole problem into computing the total XOR of the array, immediately answering YES if it is 0, and otherwise greedily scanning for at least 3 contiguous pieces that each XOR to exactly this nonzero total.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible way of splitting the array into contiguous pieces, checking whether all the resulting pieces share the same XOR value and whether at least 2 pieces result.

### Step by step algorithm

- Try every possible set of cut points along the array, each set defining one particular way of splitting it into contiguous pieces.
- For each candidate split, compute the XOR of every resulting piece.
- Check whether every piece shares the exact same XOR value, and whether there are at least 2 pieces.
- Report YES the moment any valid split is found, otherwise report NO after trying every possible split.

![Trying every possible way of cutting the array into pieces eventually finds a valid split, if one exists, but at overwhelming cost.](../images/cf-1516b-agaga-xooorrr/1786262302431-136424357.png)

*Trying every possible way of cutting the array into pieces eventually finds a valid split, if one exists, but at overwhelming cost.*

**python**

```python
from itertools import combinations
from functools import reduce


def brute_force(a):
    n = len(a)
    for num_cuts in range(1, n):
        for cuts in combinations(range(1, n), num_cuts):
            bounds = [0] + list(cuts) + [n]
            values = []
            for i in range(len(bounds) - 1):
                segment = a[bounds[i]:bounds[i + 1]]
                values.append(reduce(lambda x, y: x ^ y, segment, 0))
            if len(set(values)) == 1:
                return True
    return False
```

**java**

```java
static boolean bruteForce(int[] a) {
    // Try every possible set of cut points, splitting the array into contiguous
    // pieces, and check whether all pieces share the same XOR value.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(vector<int>& a) {
    // Try every possible set of cut points, splitting the array into contiguous
    // pieces, and check whether all pieces share the same XOR value.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return false;
}
```

### Why the code is written this way

- Every possible combination of cut points is tried directly, covering every conceivable way to split the array into contiguous pieces.
- The XOR of each resulting piece is computed fresh for every candidate split.
- A split is only accepted once every one of its pieces is confirmed to share the exact same XOR value, with at least 2 pieces present.

---

## Analyze the Brute Force

This method is correct, since it checks every possible way of splitting the array directly. But the number of possible splits grows exponentially with the array length, making this approach entirely infeasible for arrays with more than a handful of elements, far short of the up to 2000 elements allowed here.

> **Time and Space Complexity**
> 
> Time: O(2 raised to n), completely infeasible for the given constraints.  
> Space: O(n) per candidate split.

The brute force wastes enormous effort exploring splits that could never work, when the total XOR invariant already narrows the search down to just two simple cases, a trivial split when the total is 0, or a search for exactly 3 or more equal pieces when it is not.

---

## Optimize the Solution

Compute the total XOR of the array once. If it is 0, the answer is immediately YES. Otherwise, scan the array once, greedily counting how many times a running XOR, reset after each match, reaches exactly this nonzero total.

- Compute the XOR of every element in the array to get the total.
- If this total is 0, report YES immediately, since any two-way split works.
- Otherwise, scan through the array while tracking a running XOR, resetting it to 0 and incrementing a counter whenever it reaches the total.
- After the scan, report YES if this counter reached at least 3, otherwise report NO.

---

## Optimized Solution

### Dry run for a = 2 3 1 10

The total XOR of the array is 10. Scanning through the array, the running XOR after 2 is 2, after 2 and 3 is 1, after 2, 3, and 1 is 3, and after all four elements is 10. Only at the very end does the running XOR reach the total, giving a count of just 1, far short of the 3 needed, so the answer is NO, matching the expected output.

### Why This Works

When the total XOR is 0, any split into exactly two contiguous pieces automatically produces two equal pieces, since two values XOR-ing together to 0 must themselves be equal. When the total is nonzero, achieving a set of equal remaining pieces requires an odd count of them, and greedily cutting off a new piece the moment the running XOR reaches the total is always at least as good as waiting longer, since it leaves the most room for further cuts, correctly determining whether 3 or more such equal pieces can be formed.

![A single pass tracking a running XOR, resetting at every match with the total, determines the answer directly.](../images/cf-1516b-agaga-xooorrr/1786262304087-984067141.png)

*A single pass tracking a running XOR, resetting at every match with the total, determines the answer directly.*

### Code walkthrough

**python**

```python
def solve(a):
    total = 0
    for v in a:
        total ^= v
    if total == 0:
        return "YES"
    count = 0
    current = 0
    for v in a:
        current ^= v
        if current == total:
            count += 1
            current = 0
    return "YES" if count >= 3 else "NO"
```

**java**

```java
static String solve(int[] a) {
    int total = 0;
    for (int v : a) total ^= v;
    if (total == 0) return "YES";
    int count = 0, current = 0;
    for (int v : a) {
        current ^= v;
        if (current == total) {
            count++;
            current = 0;
        }
    }
    return count >= 3 ? "YES" : "NO";
}
```

**cpp**

```cpp
string solve(vector<int>& a) {
    int total = 0;
    for (int v : a) total ^= v;
    if (total == 0) return "YES";
    int count = 0, current = 0;
    for (int v : a) {
        current ^= v;
        if (current == total) {
            count++;
            current = 0;
        }
    }
    return count >= 3 ? "YES" : "NO";
}
```

---

## Further Optimization (If Possible)

Computing the total XOR and then performing the greedy scan both take a single pass through the array, and every element must be read at least once to know the answer. This is already the fastest possible approach, with no further speedup available.

> **Why There Is Only One Real Rule Here**
> 
> Once the total XOR is known, the entire remaining check collapses into a single linear scan with a simple counter. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible split) | O(2 raised to n) | O(n) per candidate | Correct but entirely infeasible for the given constraints. |
| Optimized (total XOR plus greedy scan) | O(n) | O(1) extra | The expected answer, two linear passes at most. |

---

## Key Takeaways

The core idea is that the XOR of the whole array is an unbreakable invariant, which either allows a trivial two-way split when it is 0, or forces a search for at least 3 equal pieces when it is not, both checkable in a single pass.

### Common Mistakes

- Forgetting the special case where the total XOR is already 0, which always allows a valid split regardless of the specific values.
- Requiring exactly 2 or exactly 3 pieces instead of recognizing that any count satisfying the parity and minimum requirements works.
- Not resetting the running XOR after each successful match during the greedy scan, which would break the counting.
- Assuming any split into 2 pieces works when the total is nonzero, when it is actually impossible in that case.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Total XOR of the array is 0 | Always YES, regardless of the specific values in the array. |
| Total XOR is nonzero, with fewer than 3 matching greedy segments found | Always NO. |
| All elements are already equal | Whether the answer is YES depends on the total XOR condition, not simply on the elements already matching. |
| n equals 2 | Only a single possible split exists, checked directly by the total XOR condition. |

### Interview Tips

This problem rewards recognizing the XOR invariant early, since it immediately splits the problem into two clean, very different cases. Explaining clearly why a nonzero total forces an odd count of equal pieces, and why greedily cutting as early as possible is always optimal for maximizing the number of pieces found, demonstrates a strong grasp of how invariants and greedy reasoning combine here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the operation combined elements using addition instead of XOR, think about how the invariant argument would need to change completely, since addition does not have the same self-cancelling property.  
>   
> If they say can you also construct the actual sequence of operations, think about how the greedy segment boundaries directly translate into a sequence of adjacent merges.  
>   
> If they say what if you needed the maximum possible number of equal remaining elements, not just at least 2, think about how the full greedy segment count itself already gives this answer directly.

### Interview Follow up Questions

- How would you reconstruct the actual sequence of merge operations that achieves a valid split?
- What is the maximum possible number of equal remaining elements, not just whether at least 2 is achievable?
- What changes if the combining operation were addition instead of exclusive or?
- How would you solve this if elements could be merged in any order, not just adjacent pairs?

### Pattern Connections

- Invariant based problems, where a quantity unaffected by any sequence of operations sharply narrows down the possible outcomes.
- Greedy segment counting problems, where cutting a new piece as early as possible maximizes the total number of pieces found.
- Bitmask cancellation problems, where the self-cancelling property of exclusive or determines feasibility through simple parity arguments.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, using two linear passes at most.

---

## Final Summary

- Pattern: total XOR invariant with greedy segment counting.
- Core Idea: the whole array's XOR never changes under merging, so a zero total allows a trivial two-way split, while a nonzero total requires finding at least 3 equal contiguous pieces.
- Time: O(n) for the optimized method. O(2 raised to n) for the brute force.
- Space: O(1) extra for the optimized method.
- Most Important Observation: a nonzero total forces an odd number of equal remaining pieces, since XOR-ing the same nonzero value an even number of times always cancels to 0.
- Interview Difficulty: medium, a clean example of using an invariant to sharply narrow down a search before applying a simple greedy scan.
- One line memory trick: zero total always works, otherwise greedily count segments matching the total, need at least 3.

---

# Practice in the code editor

## Problem

Baby Ehab is known for his love for a certain operation. He has an array a of length n, and he decided to keep doing the following operation on it:
- he picks 2 adjacent elements, removes them and places a single integer in their place: their bitwise XOR. Note that the length of the array decreases by one.

Now he asks you if he can make all elements of the array equal. Since babies like to make your life harder, he requires that you leave at least 2 elements remaining.

He may perform the operation any number of times, including zero times, as long as at least 2 elements remain at the end and all remaining elements are equal.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, the length of the array, and the second contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print YES on its own line if Baby Ehab can make all remaining elements equal while keeping at least 2 elements, otherwise print NO.

## Examples

**Example 1**

```
Input:  t = 2, cases: a = [0,2,2], a = [2,3,1,10]
Output: YES
NO
```

Case 1: replace the first two elements 0 and 2 by 0 XOR 2 = 2, leaving [2,2]: two equal elements, so YES. Case 2: no sequence of operations leaves at least two equal elements, so NO.

## Constraints

- `1 <= t <= 15`
- `2 <= n <= 2000`
- `0 <= a_i < 2^30`

## Hints

<details><summary>Hint 1</summary>

The XOR of the whole array never changes, no matter how adjacent merges are performed.

</details>

<details><summary>Hint 2</summary>

If this total is 0, splitting into any two contiguous pieces always gives two equal pieces.

</details>

<details><summary>Hint 3</summary>

If the total is nonzero, greedily count contiguous pieces whose XOR equals the total; you need at least 3 such pieces.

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
        // Compute total XOR; if 0 print YES, else greedily count segments matching it.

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
            // Compute total XOR; if 0 print YES, else greedily count segments matching it.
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
        # Compute total XOR; if 0 print YES, else greedily count segments matching it.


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
  // Compute total XOR; if 0 print YES, else greedily count segments matching it.
}

```

## Sample test cases

**Test 1**

Input:

```
2
3
0 2 2
4
2 3 1 10
```

Expected output:

```
YES
NO
```

