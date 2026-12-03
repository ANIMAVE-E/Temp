# Find Minimum in Rotated Sorted Array

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: arrays, binary-search · Category: Arrays

> Brute force to optimized: a full linear scan versus a modified binary search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-minimum-in-rotated-sorted-array  
Code editor: https://algorithmxlr8.io/solve-dsa/find-minimum-in-rotated-sorted-array

## 1. Problem Statement

**Problem Summary:** An array of distinct values, originally sorted in ascending order, has been rotated at some unknown pivot. Given this rotated array nums, find its minimum value in O(log n) time.

![](../images/find-minimum-in-rotated-sorted-array/1784798318305-338260054.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum value in an ascending array that has been rotated at some unknown pivot. |
| Input | nums, an array of n distinct integers. |
| Output | A single integer, the minimum value in nums. |
| Constraints | 1 <= nums.length <= 5000, all values in nums are distinct, the array was originally sorted ascending before some number of rotations. |
| Requirements | The solution should run in O(log n) time, which rules out a plain linear scan as the final answer. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Modified binary search, comparing the middle element to a boundary element instead of to a search target. |
| Difficulty | Intermediate |
| Tags | Arrays, Binary Search |
| Interview Focus | Recognizing that binary search does not require searching for an exact value; it can instead eliminate half the array based on a structural comparison. |

---

## 3. Understand the Problem

An array of distinct values, originally sorted in ascending order, has been rotated at some unknown pivot. Given this rotated array **nums**, find its minimum value in O(log n) time.

> **Analogy: A Clock Face Cut and Reattached**
> 
> Picture a sorted number line bent into a circle and then cut open at a random point to be laid flat again. The smallest value sits exactly at the point where the circle was cut, right where a larger value suddenly drops to a smaller one.

![](../images/find-minimum-in-rotated-sorted-array/1784664260238-66678132.png)

*The array is sorted but rotated, the minimum sits right at the rotation point*

---

## 4. Understand with Examples

### Example: nums = [3, 4, 5, 1, 2]

| Step | Result | Why |
|---|---|---|
| The drop from 5 down to 1 marks the rotation point | the minimum sits right after the drop | a rotation always creates exactly one place where a larger value is immediately followed by a smaller one |
| Answer | 1 | the value right after the drop is the smallest in the array |

### Example: nums = [4, 5, 6, 7, 0, 1, 2]

| Step | Result | Why |
|---|---|---|
| The drop from 7 down to 0 marks the rotation point | the minimum sits right after the drop | a rotation always creates exactly one place where a larger value is immediately followed by a smaller one |
| Answer | 0 | the value right after the drop is the smallest in the array |

### Edge case: nums = [11, 13, 15, 17]

If the array happens to have zero effective rotation, it is already fully sorted, so the minimum is simply its first element, **11**.

---

## 5. How Should We Think?

It helps to ask what "sorted, then rotated" actually preserves, since that structure is exactly what a faster search should exploit.

> 💡 **How Should We Think?**
> 
> Observation 1: A plain linear scan finds the minimum correctly but completely ignores that the array is sorted apart from a single rotation point, information the problem specifically hands over.  
>   
> Observation 2: Sqrt(x) already showed that binary search does not require comparing the middle to an exact target value; it can instead ask a yes or no question and discard half the search space based on the answer.  
>   
> Observation 3: Here that question becomes "does the rotation point lie in the left half or the right half of the current range", answered by comparing the middle element to the rightmost element: if the middle is greater than the rightmost, a wraparound drop must exist somewhere in the right half.  
>   
> Observation 4: Tracing nums equal to [4, 5, 6, 7, 0, 1, 2] confirms it, each comparison of mid against the rightmost value correctly halves the range and converges on index 4, holding the true minimum, 0.

Treating "sorted but rotated" as a structural clue, rather than noise that breaks binary search, is what turns an O(n) scan into an O(log n) search.

---

## 6. Brute Force Solution

Scan the entire array once, keeping track of the smallest value seen.

### Step by step algorithm

- Walk through every element of the array.
- Keep track of the smallest value seen so far.
- Return that value once the scan finishes.

**python**

```python
def find_min(nums):
    smallest = nums[0]
    for num in nums:                                        # check every value directly
        smallest = min(smallest, num)
    return smallest


if __name__ == "__main__":
    nums = [4, 5, 6, 7, 0, 1, 2]
    print(find_min(nums))
```

**java**

```java
public class Main {
    int findMin(int[] nums) {
        int smallest = nums[0];
        for (int num : nums) {                                    // check every value directly
            smallest = Math.min(smallest, num);
        }
        return smallest;
    }

    public static void main(String[] args) {
        int[] nums = {4, 5, 6, 7, 0, 1, 2};
        Main solution = new Main();
        System.out.println(solution.findMin(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findMin(vector<int>& nums) {
    int smallest = nums[0];
    for (int num : nums) {                                     // check every value directly
        smallest = min(smallest, num);
    }
    return smallest;
}

int main() {
    vector<int> nums = {4, 5, 6, 7, 0, 1, 2};
    cout << findMin(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- The running minimum starts at the first element, so a single element array is already handled correctly with no special case.
- Every element is compared against the running minimum in one linear pass, regardless of where the rotation point happens to be.
- This approach never looks at the sorted structure of the array at all, treating it as if it were in arbitrary order.

---

## 7. Analyze the Brute Force

Checking every value directly is guaranteed to find the true minimum.

> **Time and Space Complexity**
> 
> **Time:** O(n), a full linear scan.  
> **Space:** O(1), only the running minimum is kept.

**Limitation:** this completely ignores the fact that the array is sorted apart from a single rotation point, information that should make it possible to locate the minimum in logarithmic time instead of linear.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the linear scan works but is wasteful: it treats a mostly sorted array exactly like a completely unsorted one, throwing away the one piece of structure the problem guarantees.  
>   
> What binary search on a boundary comparison fixes directly: comparing the middle element to the rightmost element tells us, in one comparison, which half of the current range still contains the rotation point.  
>   
> Why the rightmost element specifically: if nums[mid] is greater than nums[right], every value from mid to right must have wrapped around at least once, so the drop, and the minimum, must be strictly after mid.  
>   
> The core idea: repeatedly halve the search range using that single comparison, always keeping the half that must still contain the rotation point, until left and right converge on the minimum itself.

Use binary search, guided by comparing the middle element to the rightmost element rather than the usual comparison to a target value. If the middle element is greater than the rightmost element, the rotation point (and therefore the minimum) must be somewhere in the right half, so search there. Otherwise, the right half is already fully sorted and the minimum is at or before the middle, so search the left half including the middle itself.

---

## 9. Optimized Solution

Binary search comparing the middle element against the rightmost element to decide which half contains the rotation point.

### Dry run for nums = [4, 5, 6, 7, 0, 1, 2]

| Left | Right | Mid | nums[mid] vs nums[right] | Action |
|---|---|---|---|---|
| 0 | 6 | 3 (value 7) | 7 > 2 | minimum is right of mid, search right half |
| 4 | 6 | 5 (value 1) | 1 < 2 | minimum is at or before mid, search left half including mid |
| 4 | 5 | 4 (value 0) | 0 < 1 | minimum is at or before mid, search left half including mid |
| 4 | 4 | left equals right | search ends | answer is nums[4] = 0 |

![](../images/find-minimum-in-rotated-sorted-array/1784664262357-3777606.png)

*Optimized: binary search comparing the middle value to the rightmost value*

**python**

```python
def find_min(nums):
    left, right = 0, len(nums) - 1
    while left < right:
        mid = (left + right) // 2
        if nums[mid] > nums[right]:
            left = mid + 1                                        # rotation point is in the right half
        else:
            right = mid                                            # rotation point is at or before mid
    return nums[left]


if __name__ == "__main__":
    nums = [4, 5, 6, 7, 0, 1, 2]
    print(find_min(nums))
```

**java**

```java
public class Main {
    int findMin(int[] nums) {
        int left = 0, right = nums.length - 1;
        while (left < right) {
            int mid = (left + right) / 2;
            if (nums[mid] > nums[right]) {
                left = mid + 1;                                         // rotation point is in the right half
            } else {
                right = mid;                                             // rotation point is at or before mid
            }
        }
        return nums[left];
    }

    public static void main(String[] args) {
        int[] nums = {4, 5, 6, 7, 0, 1, 2};
        Main solution = new Main();
        System.out.println(solution.findMin(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findMin(vector<int>& nums) {
    int left = 0, right = (int)nums.size() - 1;
    while (left < right) {
        int mid = left + (right - left) / 2;
        if (nums[mid] > nums[right]) {
            left = mid + 1;                                          // rotation point is in the right half
        } else {
            right = mid;                                              // rotation point is at or before mid
        }
    }
    return nums[left];
}

int main() {
    vector<int> nums = {4, 5, 6, 7, 0, 1, 2};
    cout << findMin(nums) << endl;
    return 0;
}
```

### Why This Works

This works because in any sorted-then-rotated array, comparing the middle element to the rightmost element always correctly identifies which half still contains the rotation point: a middle greater than the rightmost means the right half wraps around, while a middle less than or equal to the rightmost means the right half is already fully sorted and the rotation point is at or before the middle.

| Case | What Happens | Result |
|---|---|---|
| nums[mid] is greater than nums[right] | The right half must contain the wraparound drop | left moves to mid plus 1, discarding the left half |
| nums[mid] is less than or equal to nums[right] | The right half is already fully sorted, so the minimum is at or before mid | right moves to mid, keeping mid itself as a candidate |

> **Time and Space Complexity**
> 
> **Time:** O(log n), the search space is halved on every step.  
> **Space:** O(1), only a couple of index variables are kept.

---

## 10. Complexity Comparison

| Solution | Time | Space | Uses Sorted Structure | Interview Recommendation |
|---|---|---|---|---|
| Brute force (linear scan) | O(n) | O(1) | No, ignores the rotation entirely | Correct, but misses the point of the sorted-then-rotated structure. |
| Optimized (modified binary search) | O(log n) | O(1) | Yes, exploits the rotation point directly | The expected answer, the standard modified binary search pattern. |

---

## 11. Key Takeaways

This is the standard "modified binary search on a rotated sorted array" pattern: instead of comparing the middle to a search target, compare it to one of the boundaries to decide which half is guaranteed to still be properly sorted, then recurse into whichever half must contain the answer.

### Common Mistakes

- Comparing the middle element to the leftmost element instead of the rightmost, which does not reliably distinguish which half contains the rotation point.
- Setting right equal to mid minus 1 instead of mid, which can accidentally skip over the minimum itself when it happens to sit at the middle position.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An array with no effective rotation at all | Already fully sorted, its minimum is simply the first element. |
| A rotation by exactly one position | The minimum sits at the very last index. |

### Interview Tips

Draw the rotated array and point out where it stops being sorted, since that visual is exactly what motivates comparing the middle to an endpoint rather than a fixed target value.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the array is sorted but rotated"**, think: modified binary search, compare the middle to a boundary instead of a target.  
> If the interviewer says **"what if there could be duplicate values"**, think: the comparison can become ambiguous when nums[mid] equals nums[right], requiring a linear step to break the tie in the worst case.  
> If the interviewer says **"can you find a target value in this rotated array"**, think: this same rotation point detection extends into full rotated array search.

### Interview Follow-up Questions

- Why does comparing the middle to the rightmost element correctly identify which half contains the rotation point?
- How would the approach change if the array could contain duplicate values?
- How would you extend this to search for an arbitrary target value in the rotated array, not just the minimum?
- What would break if right were set to mid minus 1 instead of mid?
- How would you find the number of times the array has been rotated, given only the array itself?

### Pattern Connections

- Sqrt(x), whose binary search eliminates half the range based on a yes or no comparison rather than an exact match, the same instinct applied here to a boundary instead of a target.
- Search in Rotated Sorted Array, which extends this exact rotation point detection to locate an arbitrary target value, not just the minimum.
- Any problem describing data as "sorted, then something applied to it" (rotated, shifted, or otherwise transformed), where a modified binary search comparison against a boundary is usually the fastest approach.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(1) space. Optimized: O(log n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** modified binary search, comparing the middle element to a boundary element instead of to a search target.
- **Core Idea:** comparing nums[mid] to nums[right] reveals which half of the range still contains the rotation point, letting binary search eliminate half the array on every step even without a target value to search for.
- **Time:** O(n) for the brute force, O(log n) for the optimized binary search.
- **Space:** O(1) for both approaches.
- **Most Important Observation:** binary search only needs a comparison that reliably eliminates half the search space, it does not require searching for an exact target value.
- **Interview Difficulty:** the overall structure is standard; correctly choosing the right boundary to compare against, and using right equals mid rather than mid minus 1, is where most mistakes happen.
- **One line memory trick:** compare the middle to the rightmost value, the greater one points toward the rotation point.

---

# Practice in the code editor

## Problem

Suppose an array of length n sorted in ascending order is rotated between 1 and n times. For example, the array nums = [0,1,2,4,5,6,7] might become:
- [4,5,6,7,0,1,2] if it was rotated 4 times.
- [0,1,2,4,5,6,7] if it was rotated 7 times.

Notice that rotating an array [a[0], a[1], a[2], ..., a[n-1]] 1 time results in the array [a[n-1], a[0], a[1], a[2], ..., a[n-2]].

Given the sorted rotated array nums of unique elements, return the minimum element of this array.

You must write an algorithm that runs in O(log n) time.

Input format: the first line is n. The second line has the n values of nums separated by spaces.

Output format: print a single integer, the minimum element.

## Examples

**Example 1**

```
Input:  nums = [3,4,5,1,2]
Output: 1
```

The original array was [1,2,3,4,5] rotated 3 times.
**Example 2**

```
Input:  nums = [4,5,6,7,0,1,2]
Output: 0
```

The original array was [0,1,2,4,5,6,7] and it was rotated 4 times.
**Example 3**

```
Input:  nums = [11,13,15,17]
Output: 11
```

The original array was [11,13,15,17] and it was rotated 4 times, which brings it back to sorted order.

## Constraints

- `n == nums.length`
- `1 <= n <= 5000`
- `-5000 <= nums[i] <= 5000`
- `All the integers of nums are unique`
- `nums is sorted and rotated between 1 and n times`

## Hints

<details><summary>Hint 1</summary>

A rotated sorted array is still mostly sorted; it is really just two sorted runs joined together, with the second run's values all smaller than the first run's.

</details>

<details><summary>Hint 2</summary>

Compare the middle element to the rightmost element: if the middle is greater than the rightmost, the minimum must be somewhere to the right of the middle; otherwise, it is at the middle or to its left.

</details>

<details><summary>Hint 3</summary>

This comparison lets you discard half the search space at every step, the same binary search idea as searching an ordinary sorted array, just with a different comparison rule.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the minimum element of the rotated sorted array nums.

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
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print the minimum element of the rotated sorted array nums.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum element of the rotated sorted array nums.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimum element of the rotated sorted array nums.

```

## Sample test cases

**Test 1**

Input:

```
5
3 4 5 1 2
```

Expected output:

```
1
```
**Test 2**

Input:

```
7
4 5 6 7 0 1 2
```

Expected output:

```
0
```
**Test 3**

Input:

```
4
11 13 15 17
```

Expected output:

```
11
```

