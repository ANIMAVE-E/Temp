# Number of Pairs Satisfying Inequality

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: fenwick-tree, array, binary-search · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: reducing a two-array inequality to a single derived array, then counting pairs with a Fenwick tree scan.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-pairs-satisfying-inequality  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-pairs-satisfying-inequality

## 1. Problem Statement

**Problem Summary:** Given two integer arrays nums1 and nums2 of equal length, and an integer diff, count the number of pairs (i, j) with 0 <= i < j < n such that nums1[i] minus nums1[j] is less than or equal to nums2[i] minus nums2[j] plus diff.

![](../images/number-of-pairs-satisfying-inequality/1785415248728-442160491.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums1, nums2 (equal length arrays), diff (an integer) |
| Output | The count of index pairs i < j satisfying the inequality |
| Goal | Count efficiently by reducing the inequality to a single-array comparison |
| Constraints | 2 <= n <= 10^5, values and diff bounded by 10^4 in magnitude |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| An inequality mixing two arrays at two different indices | Algebraically rearrange into a single derived array, turning it into a classic "count pairs satisfying an inequality" problem |
| Counting index pairs i < j satisfying value comparisons | A Fenwick tree over the value range, scanning left to right and counting matches so far |

---

## 3. Understand the Problem

Rearranging nums1[i] - nums1[j] <= nums2[i] - nums2[j] + diff gives (nums1[i] - nums2[i]) <= (nums1[j] - nums2[j]) + diff. Defining arr[k] = nums1[k] - nums2[k], the condition becomes simply arr[i] <= arr[j] + diff, a single-array pairwise comparison.

> **Analogy: Comparing Net Scores**
> 
> Picture each index as a player with a "net score" (nums1 minus nums2). The original two-array inequality is really just asking: is an earlier player's net score within "diff" of (or below) a later player's net score? Once you compute everyone's net score, it becomes one simple comparison per pair.

![](../images/number-of-pairs-satisfying-inequality/1785415250614-405033138.png)

*Algebraic rearrangement turns the two-array inequality into a single derived array comparison*

---

## 4. Understand with Examples

### Example: nums1 = [3, 2, 5], nums2 = [2, 2, 1], diff = 1

arr = [nums1[k]-nums2[k]] = [1, 0, 4]. Valid pairs (i,j) with arr[i] <= arr[j] + 1: (0,1): 1<=0+1 true; (0,2): 1<=4+1 true; (1,2): 0<=4+1 true. Total = 3.

---

## 5. How Should We Think?

Before counting pairs directly, notice the algebraic rearrangement collapses the two-array condition into a single derived array, turning this into the well-known "count pairs i<j with arr[i] <= arr[j] + diff" pattern, solvable with a Fenwick tree while scanning left to right.

> 💡 **Building the Intuition**
> 
> Observation 1: The inequality mixes nums1 and nums2 at BOTH indices i and j, but moving all i-terms to one side and all j-terms to the other reveals it only depends on the derived value arr[k] = nums1[k]-nums2[k] at each index.  
>   
> Observation 2: After this rearrangement, the task becomes: for each j, count how many earlier i (i<j) have arr[i] <= arr[j] + diff.  
>   
> Observation 3: Scanning j from left to right and maintaining a Fenwick tree (a frequency structure) over the values of arr seen so far lets each such count be answered with a prefix-sum query in O(log range).  
>   
> Observation 4: After counting for index j, add arr[j] into the Fenwick tree so it is available for future j values.

This leads to computing arr[k] = nums1[k]-nums2[k] for every index, then scanning left to right, using a Fenwick tree over arr's value range to count, for each j, how many earlier values satisfy arr[i] <= arr[j] + diff.

---

## 6. Brute Force Solution

Check every pair i < j directly against the original inequality.

### Step by step algorithm

- Loop over every pair of indices i < j.
- Check nums1[i]-nums1[j] <= nums2[i]-nums2[j]+diff directly.
- Count every pair that satisfies it.

**python**

```python
def number_of_pairs(nums1, nums2, diff):
    n = len(nums1)
    count = 0
    for i in range(n):
        for j in range(i + 1, n):                                     # every pair, checked directly
            if nums1[i] - nums1[j] <= nums2[i] - nums2[j] + diff:
                count += 1
    return count
```

**java**

```java
public class Main {
    static int numberOfPairs(int[] nums1, int[] nums2, int diff) {
        int n = nums1.length, count = 0;
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++)                                // every pair, checked directly
                if (nums1[i] - nums1[j] <= nums2[i] - nums2[j] + diff) count++;
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numberOfPairs(vector<int>& nums1, vector<int>& nums2, int diff) {
    int n = nums1.size(), count = 0;
    for (int i = 0; i < n; i++)
        for (int j = i + 1; j < n; j++)                                    // every pair, checked directly
            if (nums1[i] - nums1[j] <= nums2[i] - nums2[j] + diff) count++;
    return count;
}
```

### Why the code is written this way

- Every pair is checked directly against the original two-array inequality, without any algebraic simplification.
- No structure is reused between different values of i for a fixed j.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), every pair examined directly.  
> **Space:** O(1) extra.

**Limitation:** the inequality can be rearranged into a single derived array comparison, turning "count pairs satisfying a two-array condition" into the well-known "count pairs i<j with arr[i] <= arr[j] + diff" pattern, solvable in O(n log n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the two-array form is misleading: once you move all i-indexed terms to one side and all j-indexed terms to the other, the condition becomes a single-array comparison, arr[i] <= arr[j] + diff, where arr[k] = nums1[k]-nums2[k].  
>   
> Why a left-to-right scan with a Fenwick tree works: processing j in increasing order means every arr[i] for i<j has already been inserted into the Fenwick tree by the time j is processed, so a single prefix-sum query up to (arr[j]+diff) gives the exact count needed for that j.  
>   
> Handling negative values: since arr[k] can be negative, all values are shifted by a fixed constant before being used as Fenwick tree indices, so every index stays non-negative.  
>   
> The core idea: algebraic rearrangement first, then a standard left-to-right Fenwick-tree counting scan.

Compute arr[k] = nums1[k]-nums2[k] for every k. Scan j from left to right, querying the Fenwick tree (shifted to handle negatives) for the count of previously-inserted values <= arr[j]+diff, then insert arr[j].

---

## 9. Optimized Solution

### Dry run for arr = [1, 0, 4], diff = 1

| j | arr[j] | Query bound (arr[j]+diff) | Count of earlier arr[i] <= bound | Fenwick tree after insert |
|---|---|---|---|---|
| 0 | 1 | 2 | 0 (nothing inserted yet) | {1} |
| 1 | 0 | 1 | 1 (just the value 1) | {1,0} |
| 2 | 4 | 5 | 2 (both 1 and 0) | {1,0,4} |

![](../images/number-of-pairs-satisfying-inequality/1785415253701-414133111.png)

*Scan left to right; query the Fenwick tree for matches so far, then insert the current value*

**python**

```python
def number_of_pairs(nums1, nums2, diff):
    n = len(nums1)
    arr = [nums1[k] - nums2[k] for k in range(n)]
    shift = 200000  # arr[k] can range roughly -1e5..1e5
    size = 400001
    bit = [0] * (size + 2)

    def update(i):
        i += 1
        while i <= size + 1:
            bit[i] += 1
            i += i & (-i)

    def prefix(i):
        if i < 0:
            return 0
        i += 1
        s = 0
        while i > 0:
            s += bit[i]
            i -= i & (-i)
        return s

    count = 0
    for j in range(n):
        bound = min(arr[j] + diff + shift, size)
        count += prefix(bound)              # earlier values satisfying arr[i] <= arr[j]+diff
        update(arr[j] + shift)
    return count
```

**java**

```java
public class Main {
    static int[] bit;
    static int size;
    static void update(int i) { for (i++; i <= size + 1; i += i & (-i)) bit[i]++; }
    static int prefixSum(int i) { if (i < 0) return 0; int s = 0; for (i++; i > 0; i -= i & (-i)) s += bit[i]; return s; }

    static int numberOfPairs(int[] nums1, int[] nums2, int diff) {
        int n = nums1.length;
        int[] arr = new int[n];
        for (int k = 0; k < n; k++) arr[k] = nums1[k] - nums2[k];
        int shift = 200000;
        size = 400001;
        bit = new int[size + 2];
        long count = 0;
        for (int j = 0; j < n; j++) {
            int bound = Math.min(arr[j] + diff + shift, size);
            count += prefixSum(bound);
            update(arr[j] + shift);
        }
        return (int) count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> bit;
int sz;
void update(int i) { for (i++; i <= sz + 1; i += i & (-i)) bit[i]++; }
int prefixSum(int i) { if (i < 0) return 0; int s = 0; for (i++; i > 0; i -= i & (-i)) s += bit[i]; return s; }

long long numberOfPairs(vector<int>& nums1, vector<int>& nums2, int diff) {
    int n = nums1.size();
    vector<int> arr(n);
    for (int k = 0; k < n; k++) arr[k] = nums1[k] - nums2[k];
    int shift = 200000;
    sz = 400001;
    bit.assign(sz + 2, 0);
    long long count = 0;
    for (int j = 0; j < n; j++) {
        int bound = min(arr[j] + diff + shift, sz);
        count += prefixSum(bound);
        update(arr[j] + shift);
    }
    return count;
}
```

### Why This Works

After the algebraic rearrangement, the problem becomes exactly "count pairs i<j with arr[i] <= arr[j]+diff", the standard "count of valid earlier elements" pattern. Scanning left to right guarantees that when j is processed, the Fenwick tree contains exactly the arr values for all i<j, so a single prefix-sum query up to arr[j]+diff (after shifting to handle negative values) gives the correct count in one step.

> **Time and Space Complexity**
> 
> **Time:** O(n log range), one Fenwick query and update per index.  
> **Space:** O(range) for the Fenwick tree array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every pair directly) | O(n squared) | O(1) | Correct, but far too slow for n up to 10^5. |
| Rearrange + Fenwick tree scan | O(n log range) | O(range) | The expected, efficient solution. |

---

## 11. Key Takeaways

Number of Pairs Satisfying Inequality is a strong example of "algebra first, data structure second": recognizing that a two-array inequality collapses into a single derived array is what unlocks the standard Fenwick-tree counting technique.

### Common Mistakes

- Attempting to apply a Fenwick tree directly to the original two-array condition without first rearranging it algebraically.
- Forgetting to shift values before using them as Fenwick tree indices, since arr[k] and arr[k]+diff can both be negative.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| diff is very large (larger than any possible arr difference) | Every pair counts, since the inequality is always satisfied. |
| diff is very negative | Very few or zero pairs may satisfy the inequality. |

### Interview Tips

Leading with the algebraic rearrangement (moving all i-terms to one side) before mentioning any data structure shows the interviewer the key insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"this inequality mixes two arrays at two indices"**, think: rearrange algebraically into a single derived array, then apply the standard pair-counting Fenwick tree technique.

### Interview Follow-up Questions

- How would you solve this using merge sort instead of a Fenwick tree?
- How would coordinate compression change the approach if values had a much larger range?

### Pattern Connections

- Count of Smaller Numbers After Self and Reverse Pairs, both solved with the same left-to-right Fenwick-tree counting technique.
- Any inequality-based pair-counting problem involving two related arrays that can be algebraically reduced to one.

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time; the rearrange-plus-Fenwick-tree approach runs in O(n log range) time and O(range) space.

---

## 12. Final Summary

- **Pattern:** algebraic rearrangement into a single derived array, then a standard Fenwick-tree pair-counting scan.
- **Core Idea:** arr[k] = nums1[k]-nums2[k] reduces the condition to arr[i] <= arr[j]+diff; scan left to right, querying and inserting into a Fenwick tree.
- **Time:** O(n squared) for the brute force, O(n log range) for the optimized approach.
- **Space:** O(1) versus O(range).
- **Most Important Observation:** the two-array inequality is really a single-array comparison in disguise.
- **Interview Difficulty:** the algebra is the hard part; the Fenwick-tree counting technique itself is standard once recognized.
- **One line memory trick:** subtract the arrays first, then count pairs with a Fenwick tree.

---

# Practice in the code editor

## Problem

You are given two 0-indexed integer arrays nums1 and nums2, each of size n, and an integer diff. Find the number of pairs (i, j) such that:
- 0 <= i < j <= n - 1 and
- nums1[i] - nums1[j] <= nums2[i] - nums2[j] + diff.

Return the number of pairs that satisfy the conditions.

Moving terms around, the condition is the same as (nums1[i] - nums2[i]) <= (nums1[j] - nums2[j]) + diff. So if d[k] = nums1[k] - nums2[k], you must count pairs i < j with d[i] <= d[j] + diff. diff can be negative, zero or positive.

With n up to 10^5, checking every pair is too slow, and the answer can be as large as n * (n - 1) / 2, which does not fit in a 32-bit integer, so use a 64-bit type.

Input format: The first line contains an integer n. The second line contains n space-separated integers, the elements of nums1. The third line contains n space-separated integers, the elements of nums2. The fourth line contains the integer diff.

Output format: Print a single integer: the number of pairs (i, j) that satisfy the conditions.

## Examples

**Example 1**

```
Input:  nums1 = [3,2,5], nums2 = [2,2,1], diff = 1
Output: 3
```

There are 3 pairs that satisfy the conditions. i = 0, j = 1: 3 - 2 <= 2 - 2 + 1, since 1 <= 1. i = 0, j = 2: 3 - 5 <= 2 - 1 + 1, since -2 <= 2. i = 1, j = 2: 2 - 5 <= 2 - 1 + 1, since -3 <= 2. Therefore, the answer is 3.
**Example 2**

```
Input:  nums1 = [3,-1], nums2 = [-2,2], diff = -1
Output: 0
```

The only pair is i = 0, j = 1. The left side is 3 - (-1) = 4 and the right side is -2 - 2 + (-1) = -5. Since 4 <= -5 is false, no pair satisfies the conditions.

## Constraints

- `n == nums1.length == nums2.length`
- `2 <= n <= 10^5`
- `-10^4 <= nums1[i], nums2[i] <= 10^4`
- `-10^4 <= diff <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Rearrange the inequality: define arr[k] = nums1[k]-nums2[k], the condition becomes arr[i] <= arr[j]+diff.

</details>

<details><summary>Hint 2</summary>

Scan j left to right, maintaining a Fenwick tree of arr values seen so far.

</details>

<details><summary>Hint 3</summary>

Shift all values by a fixed constant to keep Fenwick tree indices non-negative.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums1(n), nums2(n);
    for (int i = 0; i < n; i++) cin >> nums1[i];
    for (int i = 0; i < n; i++) cin >> nums2[i];
    int diff;
    cin >> diff;

    // Write your solution here.
    // Print the count of valid pairs.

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
        int[] nums1 = new int[n], nums2 = new int[n];
        for (int i = 0; i < n; i++) nums1[i] = sc.nextInt();
        for (int i = 0; i < n; i++) nums2[i] = sc.nextInt();
        int diff = sc.nextInt();

        // Write your solution here.
        // Print the count of valid pairs.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums1 = list(map(int, input().split()))
    nums2 = list(map(int, input().split()))
    diff = int(input())

    # Write your solution here.
    # Print the count of valid pairs.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums1 = data[1].split(/\s+/).map(Number);
const nums2 = data[2].split(/\s+/).map(Number);
const diff = parseInt(data[3]);

// Write your solution here.
// Print the count of valid pairs.

```

## Sample test cases

**Test 1**

Input:

```
3
3 2 5
2 2 1
1
```

Expected output:

```
3
```

