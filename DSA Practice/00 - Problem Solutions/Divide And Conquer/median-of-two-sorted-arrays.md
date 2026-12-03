# Median of Two Sorted Arrays

Difficulty: **Advanced** · Level 2 · 14 min read · Tags: binary-search, divide-and-conquer · Category: Divide And Conquer

> Brute force to optimized: merging both arrays and reading the middle versus a binary search for a valid partition point, reading the median off just 4 boundary values.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/median-of-two-sorted-arrays  
Code editor: https://algorithmxlr8.io/solve-dsa/median-of-two-sorted-arrays

## 1. Problem Statement

**Problem Summary:** Given two sorted arrays nums1 and nums2, of sizes m and n, return the median of the two arrays combined, in O(log(m plus n)) time.

![](../images/median-of-two-sorted-arrays/1785405557046-781986700.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums1, nums2 (both sorted) |
| Output | The median of the combined sorted sequence |
| Goal | Find the median in logarithmic time, without ever fully merging the arrays |
| Constraints | 0 <= m, n <= 1000; 1 <= m + n <= 2000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| O(log(m+n)) time is explicitly required | A binary search, not a linear merge |
| The median only depends on where a specific SPLIT POINT falls in both arrays | Binary search directly on the partition point of the smaller array |

---

## 3. Understand the Problem

Find the value that would sit in the middle if nums1 and nums2 were merged into one sorted sequence (or the average of the two middle values, if the combined length is even), without necessarily building that merged sequence.

> **Analogy: Splitting Two Sorted Card Piles Into Matching Halves**
> 
> Picture two separately sorted piles of numbered cards, and needing to slide a divider through EACH pile so that all the cards to the left of both dividers, combined, form exactly the smaller (or equal) half of the combined deck, and everything on the left is still no larger than anything on the right.

![](../images/median-of-two-sorted-arrays/1785405558772-778234150.png)

*Split both arrays so the combined left portion is exactly half; the median follows directly*

---

## 4. Understand with Examples

### Example: nums1 = [1,3], nums2 = [2]

Merged, the sequence is [1,2,3], an odd total length of 3; the median is the middle value, 2.0.

### Example: nums1 = [1,2], nums2 = [3,4]

Merged, the sequence is [1,2,3,4], an even total length of 4; the median is the average of the two middle values, 2.5.

---

## 5. How Should We Think?

Before merging both arrays fully, notice the median can be found purely by locating the right SPLIT POINT in each array, without ever combining or sorting anything.

> 💡 **Building the Intuition**
> 
> Observation 1: If a partition point i in nums1 and a partition point j in nums2 are chosen so that i plus j equals exactly half (rounded appropriately) of the combined length, then the combined "left of both partitions" and "right of both partitions" groups have the correct sizes for computing the median.  
>   
> Observation 2: That partition is VALID exactly when the largest value on the left side of nums1 is no greater than the smallest value on the right side of nums2, and vice versa, ensuring every left-side value is truly no larger than every right-side value.  
>   
> Observation 3: As the partition point in nums1 increases, its left side's maximum value only grows, and nums2's corresponding partition point (determined by the size constraint) shifts left, giving a monotonic relationship binary search can exploit.  
>   
> Observation 4: Binary searching on the smaller array's partition point, adjusting based on which side of the validity condition fails, converges on the correct partition in logarithmic time.

This leads to binary searching for the correct partition point in the smaller array, deriving the other array's partition point from the size constraint, and reading the median directly off the four boundary values once a valid partition is found.

---

## 6. Brute Force Solution

Merge both arrays into one combined sorted array, then read off the middle value or values directly.

### Step by step algorithm

- Merge nums1 and nums2 into a single array.
- Sort the merged array (or merge them while already sorted, in linear time).
- If the combined length is odd, return the middle element; if even, return the average of the two middle elements.

![](../images/median-of-two-sorted-arrays/1785405560305-873676755.png)

*Brute force flow: merge, then read off the middle value(s) directly*

**python**

```python
def find_median_sorted_arrays(nums1, nums2):
    merged = sorted(nums1 + nums2)          # merge and sort from scratch
    n = len(merged)
    if n % 2 == 1:
        return float(merged[n // 2])
    return (merged[n // 2 - 1] + merged[n // 2]) / 2
```

**java**

```java
import java.util.*;

public class Main {
    static double findMedianSortedArrays(int[] nums1, int[] nums2) {
        int[] merged = new int[nums1.length + nums2.length];
        System.arraycopy(nums1, 0, merged, 0, nums1.length);
        System.arraycopy(nums2, 0, merged, nums1.length, nums2.length);
        Arrays.sort(merged);                    // merge and sort from scratch
        int n = merged.length;
        if (n % 2 == 1) return merged[n / 2];
        return (merged[n / 2 - 1] + merged[n / 2]) / 2.0;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

double findMedianSortedArrays(vector<int>& nums1, vector<int>& nums2) {
    vector<int> merged = nums1;
    merged.insert(merged.end(), nums2.begin(), nums2.end());
    sort(merged.begin(), merged.end());          // merge and sort from scratch
    int n = merged.size();
    if (n % 2 == 1) return merged[n / 2];
    return (merged[n / 2 - 1] + merged[n / 2]) / 2.0;
}
```

### Why the code is written this way

- Both arrays are combined into one list and sorted from scratch, ignoring that each was already individually sorted.
- The median is read off directly once the combined array is fully in order.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O((m plus n) log(m plus n)), dominated by the sort (O(m plus n) if merging the already-sorted arrays directly instead of re-sorting).  
> **Space:** O(m plus n) for the merged array.

**Limitation:** the problem explicitly asks for O(log(m plus n)) time, which a full merge, even an efficient linear one, cannot achieve; a fundamentally different, partition-based approach is needed.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why merging is too slow: any approach that looks at every element takes at least linear time, but the target complexity is logarithmic in the combined size.  
>   
> What replaces merging: partitioning both arrays directly, choosing split points that guarantee the correct number of elements on each side, without ever combining values.  
>   
> How to find the right partition quickly: binary search on the partition point of the SMALLER array (to keep the search space small), deriving the other array's partition point from the required total size on the left, and adjusting based on whether the boundary values satisfy the validity condition.  
>   
> The core idea: binary search directly for the partition, and once valid, compute the median from just the four boundary values around it, with no merging at all.

Always binary search on the smaller of the two arrays. For a candidate partition i in nums1, compute j in nums2 so the left side across both arrays has exactly half (rounded up) of the total elements. Check whether nums1's left-side max is at most nums2's right-side min, and nums2's left-side max is at most nums1's right-side min; if not, shift the binary search based on which comparison failed. Once valid, compute the median directly from the four boundary values.

---

## 9. Optimized Solution

### Dry run for nums1 = [1,3], nums2 = [2]

| Partition i in nums1 | Partition j in nums2 | Left1/Right1, Left2/Right2 | Valid? |
|---|---|---|---|
| 1 (left=[1], right=[3]) | 1 (left=[2], right=[]) | Left1=1<=Right2=inf, Left2=2<=Right1=3 | yes; median = max(1,2) = 2 (odd total) |

![](../images/median-of-two-sorted-arrays/1785405561674-855595084.png)

*Optimized flow: binary search the partition, read the median off just 4 boundary values*

**python**

```python
def find_median_sorted_arrays(nums1, nums2):
    if len(nums1) > len(nums2):
        nums1, nums2 = nums2, nums1              # always binary search the smaller array
    m, n = len(nums1), len(nums2)
    lo, hi = 0, m
    half = (m + n + 1) // 2
    while lo <= hi:
        i = (lo + hi) // 2
        j = half - i
        left1 = float('-inf') if i == 0 else nums1[i - 1]
        right1 = float('inf') if i == m else nums1[i]
        left2 = float('-inf') if j == 0 else nums2[j - 1]
        right2 = float('inf') if j == n else nums2[j]
        if left1 <= right2 and left2 <= right1:      # valid partition found
            if (m + n) % 2 == 1:
                return float(max(left1, left2))
            return (max(left1, left2) + min(right1, right2)) / 2
        elif left1 > right2:
            hi = i - 1                                   # shrink the partition in nums1
        else:
            lo = i + 1                                    # grow the partition in nums1
```

**java**

```java
public class Main {
    static double findMedianSortedArrays(int[] nums1, int[] nums2) {
        if (nums1.length > nums2.length) { int[] t = nums1; nums1 = nums2; nums2 = t; }  // search the smaller array
        int m = nums1.length, n = nums2.length;
        int lo = 0, hi = m;
        int half = (m + n + 1) / 2;
        while (lo <= hi) {
            int i = (lo + hi) / 2;
            int j = half - i;
            double left1 = i == 0 ? Double.NEGATIVE_INFINITY : nums1[i - 1];
            double right1 = i == m ? Double.POSITIVE_INFINITY : nums1[i];
            double left2 = j == 0 ? Double.NEGATIVE_INFINITY : nums2[j - 1];
            double right2 = j == n ? Double.POSITIVE_INFINITY : nums2[j];
            if (left1 <= right2 && left2 <= right1) {         // valid partition found
                if ((m + n) % 2 == 1) return Math.max(left1, left2);
                return (Math.max(left1, left2) + Math.min(right1, right2)) / 2;
            } else if (left1 > right2) {
                hi = i - 1;                                       // shrink the partition in nums1
            } else {
                lo = i + 1;                                        // grow the partition in nums1
            }
        }
        return 0;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

double findMedianSortedArrays(vector<int>& a, vector<int>& b) {
    if (a.size() > b.size()) swap(a, b);           // always binary search the smaller array
    int m = a.size(), n = b.size();
    int lo = 0, hi = m;
    int half = (m + n + 1) / 2;
    while (lo <= hi) {
        int i = (lo + hi) / 2;
        int j = half - i;
        double left1 = i == 0 ? -1e18 : a[i - 1];
        double right1 = i == m ? 1e18 : a[i];
        double left2 = j == 0 ? -1e18 : b[j - 1];
        double right2 = j == n ? 1e18 : b[j];
        if (left1 <= right2 && left2 <= right1) {          // valid partition found
            if ((m + n) % 2 == 1) return max(left1, left2);
            return (max(left1, left2) + min(right1, right2)) / 2.0;
        } else if (left1 > right2) {
            hi = i - 1;                                        // shrink the partition in nums1
        } else {
            lo = i + 1;                                         // grow the partition in nums1
        }
    }
    return 0;
}
```

### Why This Works

Fixing i plus j to exactly half the combined size guarantees that, once a valid partition is found, the left side across both arrays holds exactly the correct count of the smallest elements, and the right side holds the rest, without ever needing to merge or sort. The validity check, each array's left-side maximum not exceeding the other array's right-side minimum, confirms every left value is truly no greater than every right value, letting the median be read directly from the four boundary values.

> **Time and Space Complexity**
> 
> **Time:** O(log(min(m, n))), binary searching only the smaller array.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (merge and read the middle) | O((m+n) log(m+n)) | O(m+n) | Correct, but does not meet the required logarithmic time. |
| Optimized (binary search the partition) | O(log(min(m,n))) | O(1) | The expected answer, meets the required complexity exactly. |

---

## 11. Key Takeaways

This is one of the most well-known "binary search on the answer's structure, not on a single array" problems: instead of searching for a value, the search is for a valid PARTITION point, and the median is read directly from the boundary values once that partition is found.

### Common Mistakes

- Binary searching the larger array instead of the smaller one, which can push the partition point in the other array out of valid bounds.
- Forgetting to handle empty-side boundaries (partition at 0 or at the array's length) with positive/negative infinity sentinels.
- Mixing up which array's comparison failing means "shrink" versus "grow" the partition.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| One array is empty | The median comes entirely from the other array, found by the same partition logic with i or j fixed at 0. |
| All elements in one array are smaller than all elements in the other | The partition converges to one array's boundary quickly. |

### Interview Tips

Framing the problem as "find a partition, not a value" up front, and explaining the validity condition (left maxes no greater than the opposite right mins) clearly, demonstrates the core insight before any code is written.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the required time is logarithmic, not linear"**, think: binary search a partition point, not a merge.  
> If the interviewer says **"why search the smaller array"**, think: it keeps the binary search range small and guarantees the other array's partition point stays in valid bounds.

### Interview Follow-up Questions

- How would this generalize to finding the kth smallest element across two sorted arrays, not just the median?
- Why must the partition search happen on the smaller array specifically?

### Pattern Connections

- Any "binary search for a valid partition/boundary" problem, a broader binary search variant beyond simple value lookups.
- Kth smallest element across two (or more) sorted sequences, a direct generalization.

> **Complexity Summary**
> 
> The brute force runs in O((m+n) log(m+n)) time and O(m+n) space. The optimized partition-based binary search runs in O(log(min(m,n))) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search for a valid partition point across two sorted arrays.
- **Core Idea:** choose partitions in both arrays summing to exactly half the combined size, and binary search until every left-side value is no greater than every right-side value; the median follows directly from the boundary values.
- **Time:** O((m+n) log(m+n)) for the brute force, O(log(min(m,n))) for the optimized partition search.
- **Space:** O(m+n) for the brute force, O(1) for the optimized approach.
- **Most Important Observation:** the median can be found from a valid partition's boundary values alone, with no merging required.
- **Interview Difficulty:** a classic hard problem; the partition validity condition and infinity sentinels are the trickiest details to get exactly right.
- **One line memory trick:** binary search the smaller array's partition; the median lives at its boundary.

---

# Practice in the code editor

## Problem

Given two sorted arrays nums1 and nums2 of size m and n respectively, return the median of the two sorted arrays.

The overall run time complexity should be O(log (m+n)).

The median is the middle value of the combined sorted list of all m + n numbers. If m + n is odd, it is the single middle element. If m + n is even, it is the average of the two middle elements. One of the arrays may be empty, but not both.

Input format: the first line contains two integers m and n. The second line contains the m integers of nums1 in non-decreasing order (the line is empty when m = 0). The third line contains the n integers of nums2 in non-decreasing order (the line is empty when n = 0).

Output format: print the median as a decimal number with exactly 5 digits after the decimal point, for example 2.50000.

## Examples

**Example 1**

```
Input:  nums1 = [1,3], nums2 = [2]
Output: 2.00000
```

merged array = [1,2,3] and median is 2.
**Example 2**

```
Input:  nums1 = [1,2], nums2 = [3,4]
Output: 2.50000
```

merged array = [1,2,3,4] and median is (2 + 3) / 2 = 2.5.
**Example 3**

```
Input:  nums1 = [], nums2 = [5]
Output: 5.00000
```

nums1 is empty, so the merged array is [5] and its median is 5.

## Constraints

- `nums1.length == m`
- `nums2.length == n`
- `0 <= m <= 1000`
- `0 <= n <= 1000`
- `1 <= m + n <= 2000`
- `-10^6 <= nums1[i], nums2[i] <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Binary search on the partition point of the SMALLER array.

</details>

<details><summary>Hint 2</summary>

Derive the other array's partition point so the combined left side has exactly half the total elements.

</details>

<details><summary>Hint 3</summary>

A partition is valid when each array's left-side max is at most the other array's right-side min; use sentinels for empty sides.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m, n;
    cin >> m >> n;
    vector<int> nums1(m), nums2(n);
    for (auto& x : nums1) cin >> x;
    for (auto& x : nums2) cin >> x;

    // Write your solution here.
    // Print the median of the combined array, formatted to 5 decimal places.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int m = sc.nextInt(), n = sc.nextInt();
        int[] nums1 = new int[m], nums2 = new int[n];
        for (int i = 0; i < m; i++) nums1[i] = sc.nextInt();
        for (int i = 0; i < n; i++) nums2[i] = sc.nextInt();

        // Write your solution here.
        // Print the median of the combined array, formatted to 5 decimal places.
    }
}

```

**python**

```python
def main():
    m, n = map(int, input().split())
    nums1 = list(map(int, input().split())) if m else []
    nums2 = list(map(int, input().split())) if n else []

    # Write your solution here.
    # Print the median of the combined array, formatted to 5 decimal places.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [m, n] = data[0].split(/\s+/).map(Number);
const nums1 = m ? data[1].split(/\s+/).map(Number) : [];
const nums2 = n ? data[2].split(/\s+/).map(Number) : [];

// Write your solution here.
// Print the median of the combined array, formatted to 5 decimal places.

```

## Sample test cases

**Test 1**

Input:

```
2 1
1 3
2
```

Expected output:

```
2.00000
```
**Test 2**

Input:

```
2 2
1 2
3 4
```

Expected output:

```
2.50000
```

