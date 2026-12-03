# Sort an Array (Merge Sort)

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: divide-and-conquer, sorting, array, merge-sort · Category: Divide And Conquer

> Brute force to optimized: selection sort versus merge sort, the classic O(n log n) divide-and-conquer algorithm.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sort-an-array  
Code editor: https://algorithmxlr8.io/solve-dsa/sort-an-array

## 1. Problem Statement

**Problem Summary:** Given an array of integers nums, sort it in ascending order and return it, without using any built-in sorting function.

![](../images/sort-an-array/1785417119059-354447809.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, an unsorted array of integers |
| Output | nums sorted in ascending order |
| Goal | Implement a comparison-based sort achieving O(n log n) time |
| Constraints | 1 <= nums.length <= 5 * 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Sort an array without built-in functions," at scale (up to 5*10^4 elements) | A divide-and-conquer O(n log n) sort, such as merge sort |
| Two already-sorted halves need combining | A two-pointer merge step, the core of merge sort |

---

## 3. Understand the Problem

The task is to reorder nums into ascending order. Since a simple O(n squared) sort would be too slow at 5*10^4 elements, an O(n log n) divide-and-conquer sort (merge sort) is the expected approach: split the array in half, recursively sort each half, then merge the two sorted halves back together.

> **Analogy: Merging Two Sorted Piles of Sorted Cards**
> 
> Picture splitting a deck of cards in half, having someone else sort each half independently, and then merging the two already-sorted piles back together by repeatedly taking the smaller of the two piles' top cards, this merge step is fast and simple once both piles are individually sorted.

![](../images/sort-an-array/1785417120781-36254588.png)

*Merge sort divides in half recursively, then merges sorted halves back together*

---

## 4. Understand with Examples

### Example: nums = [5, 2, 3, 1]

Result: [1, 2, 3, 5], sorted ascending.

---

## 5. How Should We Think?

Before considering simple comparison-swap sorts (which cost O(n squared)), notice that if two halves of the array were ALREADY sorted, merging them into one fully sorted array takes only O(n) using a two-pointer sweep, which is exactly what enables an O(n log n) divide-and-conquer sort.

> 💡 **Building the Intuition**
> 
> Observation 1: Sorting the whole array can be broken into sorting its left half, sorting its right half, and then MERGING the two sorted halves, a classic divide-and-conquer decomposition.  
>   
> Observation 2: The merge step, given two already-sorted sequences, can produce a single sorted sequence in O(n) by repeatedly comparing the fronts of each sequence and taking the smaller one.  
>   
> Observation 3: Recursively applying this same divide-and-merge process down to single-element subarrays (which are trivially "sorted") builds the full sort from the bottom up.  
>   
> Observation 4: Since the array is halved at each recursive level (O(log n) levels), and each level does O(n) total work merging, the overall time complexity is O(n log n).

This leads to merge sort: recursively split the array in half, sort each half, then merge the two sorted halves using a two-pointer sweep, giving O(n log n) overall.

---

## 6. Brute Force Solution

Use a simple comparison-based sort like selection sort: repeatedly find the minimum of the remaining unsorted portion and swap it into place.

### Step by step algorithm

- For each position i from left to right, find the index of the minimum value among positions i to the end.
- Swap that minimum value into position i.
- Repeat until the whole array is sorted.

**python**

```python
def sort_array_brute(nums):
    n = len(nums)
    for i in range(n):
        min_idx = i
        for j in range(i + 1, n):                    # scan for the minimum, every position
            if nums[j] < nums[min_idx]:
                min_idx = j
        nums[i], nums[min_idx] = nums[min_idx], nums[i]
    return nums
```

**java**

```java
public class Main {
    static int[] sortArrayBrute(int[] nums) {
        int n = nums.length;
        for (int i = 0; i < n; i++) {
            int minIdx = i;
            for (int j = i + 1; j < n; j++)              // scan for the minimum, every position
                if (nums[j] < nums[minIdx]) minIdx = j;
            int temp = nums[i]; nums[i] = nums[minIdx]; nums[minIdx] = temp;
        }
        return nums;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> sortArrayBrute(vector<int>& nums) {
    int n = nums.size();
    for (int i = 0; i < n; i++) {
        int minIdx = i;
        for (int j = i + 1; j < n; j++)                  // scan for the minimum, every position
            if (nums[j] < nums[minIdx]) minIdx = j;
        swap(nums[i], nums[minIdx]);
    }
    return nums;
}
```

### Why the code is written this way

- Selection sort directly implements "find the minimum, place it, repeat," which is simple and correct.
- It does O(n) work to find the minimum at EVERY one of the n positions, giving O(n squared) total, too slow for n up to 5*10^4.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), scanning for the minimum at every position.  
> **Space:** O(1) extra (in-place).

**Limitation:** O(n squared) is too slow for n up to 5*10^4 (2.5 billion operations); merge sort achieves O(n log n) by exploiting that merging two already-sorted halves is fast.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why comparison-swap sorts are limited: any sort that only compares and swaps ADJACENT or nearby elements needs many passes to move an element far from its correct position, costing O(n squared) in the worst case.  
>   
> The divide-and-conquer insight: instead of sorting the WHOLE array directly, sort two HALVES independently (recursively, down to single elements which are trivially sorted), then merge them.  
>   
> Why merging is fast: given two sorted sequences, a two-pointer sweep comparing their fronts and always taking the smaller one produces the fully sorted combination in exactly O(length of both sequences combined).  
>   
> The core idea: recursively divide, then merge, giving O(log n) levels of recursion each doing O(n) total merge work, for O(n log n) overall.

Recursively split nums into two halves, sort each half, then merge the two sorted halves using a two-pointer sweep into a temporary array, copying it back into the original range.

---

## 9. Optimized Solution

### Dry run for nums = [5, 2, 3, 1]

| Step | Action |
|---|---|
| Split [5,2,3,1] | into [5,2] and [3,1] |
| Split [5,2] | into [5] and [2]; merge -> [2,5] |
| Split [3,1] | into [3] and [1]; merge -> [1,3] |
| Merge [2,5] and [1,3] | -> [1,2,3,5] |

![](../images/sort-an-array/1785417123832-410378805.png)

*Merge sort: divide recursively to single elements, merge sorted halves back together*

**python**

```python
def sort_array(nums):
    def merge_sort(l, r):
        if l >= r:
            return
        mid = (l + r) // 2
        merge_sort(l, mid)                      # sort left half
        merge_sort(mid + 1, r)                   # sort right half
        merged = []
        i, j = l, mid + 1
        while i <= mid and j <= r:               # two-pointer merge
            if nums[i] <= nums[j]:
                merged.append(nums[i]); i += 1
            else:
                merged.append(nums[j]); j += 1
        while i <= mid:
            merged.append(nums[i]); i += 1
        while j <= r:
            merged.append(nums[j]); j += 1
        for k in range(l, r + 1):
            nums[k] = merged[k - l]

    merge_sort(0, len(nums) - 1)
    return nums
```

**java**

```java
public class Main {
    static int[] sortArray(int[] nums) {
        mergeSort(nums, 0, nums.length - 1);
        return nums;
    }

    static void mergeSort(int[] nums, int l, int r) {
        if (l >= r) return;
        int mid = (l + r) / 2;
        mergeSort(nums, l, mid);                   // sort left half
        mergeSort(nums, mid + 1, r);                 // sort right half
        int[] merged = new int[r - l + 1];
        int i = l, j = mid + 1, k = 0;
        while (i <= mid && j <= r) {                  // two-pointer merge
            merged[k++] = nums[i] <= nums[j] ? nums[i++] : nums[j++];
        }
        while (i <= mid) merged[k++] = nums[i++];
        while (j <= r) merged[k++] = nums[j++];
        for (int idx = 0; idx < merged.length; idx++) nums[l + idx] = merged[idx];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void mergeSort(vector<int>& nums, int l, int r) {
    if (l >= r) return;
    int mid = (l + r) / 2;
    mergeSort(nums, l, mid);                        // sort left half
    mergeSort(nums, mid + 1, r);                       // sort right half
    vector<int> merged;
    int i = l, j = mid + 1;
    while (i <= mid && j <= r) {                        // two-pointer merge
        if (nums[i] <= nums[j]) merged.push_back(nums[i++]);
        else merged.push_back(nums[j++]);
    }
    while (i <= mid) merged.push_back(nums[i++]);
    while (j <= r) merged.push_back(nums[j++]);
    for (int k = l; k <= r; k++) nums[k] = merged[k - l];
}

vector<int> sortArray(vector<int>& nums) {
    mergeSort(nums, 0, (int)nums.size() - 1);
    return nums;
}
```

### Why This Works

Recursively splitting down to single elements (trivially sorted) and merging back up guarantees that every merge step combines two already-correctly-sorted sequences. The two-pointer merge correctly interleaves them in ascending order in O(combined length) time, and since there are O(log n) levels of recursion, each contributing O(n) total merge work across all its subarrays, the overall time is O(n log n).

> **Time and Space Complexity**
> 
> **Time:** O(n log n), O(log n) recursive levels each doing O(n) total merge work.  
> **Space:** O(n) for the temporary merge arrays (plus O(log n) recursion stack).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Selection sort | O(n squared) | O(1) | Correct, but far too slow for n up to 5*10^4. |
| Merge sort (divide and conquer) | O(n log n) | O(n) | The expected, standard, efficient solution. |

---

## 11. Key Takeaways

Sort an Array is the canonical introduction to merge sort, the quintessential divide-and-conquer algorithm: divide until trivial, then merge sorted results back together in linear time per level.

### Common Mistakes

- Forgetting to copy the merged temporary array back into the original array range, leaving the original unsorted.
- Using a strict "<" instead of "<=" when comparing during the merge, which can unnecessarily reorder equal elements (though correctness for VALUE ordering is unaffected, stability can be affected).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| nums has a single element | Trivially already sorted, no merging needed. |
| nums is already sorted | Merge sort still runs in O(n log n), correctly confirming it is sorted. |

### Interview Tips

Explaining WHY merge sort achieves O(n log n) (O(log n) levels, each doing O(n) total merge work) rather than just reciting the algorithm demonstrates deeper algorithmic understanding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"sort without a built-in function, at scale"**, think: merge sort, divide and conquer with an O(n) merge step.

### Interview Follow-up Questions

- How would you implement this in-place, avoiding the O(n) extra space for merging?
- How does merge sort compare to quicksort in terms of worst-case guarantees and stability?

### Pattern Connections

- Count of Smaller Numbers After Self and Reverse Pairs, both solvable using a modified merge sort that counts inversions during the merge step.
- Any "divide, solve independently, combine" problem, the general template merge sort exemplifies.

> **Complexity Summary**
> 
> Selection sort runs in O(n squared) time and O(1) space; merge sort runs in O(n log n) time and O(n) space, making it the practical choice for large inputs.

---

## 12. Final Summary

- **Pattern:** merge sort, the canonical divide-and-conquer sorting algorithm.
- **Core Idea:** recursively split in half down to single elements, then merge sorted halves back together using a two-pointer sweep.
- **Time:** O(n squared) for selection sort, O(n log n) for merge sort.
- **Space:** O(1) versus O(n).
- **Most Important Observation:** merging two already-sorted sequences takes only linear time, which is what makes the divide-and-conquer decomposition pay off.
- **Interview Difficulty:** a foundational algorithm every engineer should be able to implement from memory.
- **One line memory trick:** split in half, sort each half, merge with two pointers.

---

# Practice in the code editor

## Problem

Given an array of integers nums, sort the array in ascending order and return it.

You must solve the problem without using any built-in functions in O(nlog(n)) time complexity and with the smallest space complexity possible.

Duplicate values are kept, so the result has exactly the same elements as nums, just in non-decreasing order. Merge sort is a natural fit: split the array in two halves, sort each half recursively and merge the two sorted halves.

Input format: The first line contains an integer n, the length of nums. The second line contains the n elements of nums separated by single spaces.

Output format: Print the sorted array on one line, with the elements separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [5,2,3,1]
Output: [1,2,3,5]
```

After sorting the array, the positions of some numbers are not changed (for example, 2 and 3), while the positions of other numbers are changed (for example, 1 and 5).
**Example 2**

```
Input:  nums = [5,1,1,2,0,0]
Output: [0,0,1,1,2,5]
```

Note that the values of nums are not necessarily unique; both copies of 0 and of 1 are kept.

## Constraints

- `1 <= nums.length <= 5 * 10^4`
- `-5 * 10^4 <= nums[i] <= 5 * 10^4`

## Hints

<details><summary>Hint 1</summary>

Recursively split the array in half.

</details>

<details><summary>Hint 2</summary>

Sort each half, then merge them using a two-pointer sweep.

</details>

<details><summary>Hint 3</summary>

Copy the merged result back into the original array range.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the sorted array, space-separated.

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the sorted array, space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the sorted array, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the sorted array, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
4
5 2 3 1
```

Expected output:

```
1 2 3 5
```

