# Find First and Last Position of Element in Sorted Array

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: arrays, binary-search · Category: Binary Search

> A linear scan versus two independently biased binary searches for the leftmost and rightmost occurrence.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-first-and-last-position  
Code editor: https://algorithmxlr8.io/solve-dsa/find-first-and-last-position

## 1. Problem Statement

**Problem Summary:** Given an array of integers nums sorted in non decreasing order and a target value, find the first and last index at which target appears. If target does not appear anywhere in the array, return minus 1, minus 1.

![](../images/find-first-and-last-position/1786174773462-162001119.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | nums, a sorted array of integers, and target, the value being searched for. |
| Output | A pair of indices, the first and last position of target, or minus 1, minus 1 if target is not present. |
| Constraint | The array is already sorted, and the same value may appear many times in a row. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary search with a bias, running it twice, once tuned to find the leftmost match, once tuned to find the rightmost match. |
| Difficulty | Intermediate |
| Tags | Arrays, Binary Search |
| Interview Focus | Adjusting ordinary binary search so that, instead of stopping the moment a match is found, it keeps narrowing toward one particular edge of a block of equal values. |

---

## 3. Understand the Problem

Since the array is sorted, every occurrence of target sits together as one contiguous block. Finding the first and last index of that block is really just finding its left edge and its right edge.

> **Imagine a straight road where a stretch of cars is stopped in a jam, and every car before and after the jam is moving. Finding where the jam starts and where it ends can be done efficiently by checking a middle point and deciding which half of the road to search next, rather than walking past every single car.**
> 
> Analogy: Finding The Start And End Of A Traffic Jam On A Straight Road

![](../images/find-first-and-last-position/1786174774417-911266718.png)

*The target 8 occupies a whole contiguous block, first index 3, last index 5*

---

## 4. Understand with Examples

### Example: nums equal to 5, 7, 7, 8, 8, 8, 10, target equal to 8

| Step | Result |
|---|---|
| First index of 8 | 3 |
| Last index of 8 | 5 |
| Answer | 3, 5 |

### Example: nums equal to 5, 7, 7, 8, 8, 8, 10, target equal to 6

| Step | Result |
|---|---|
| 6 does not appear anywhere in the array | not found |
| Answer | -1, -1 |

### Edge case: an empty array

With no elements at all, target can never be found, so the answer is always minus 1, minus 1.

---

## 5. How Should We Think?

A plain linear scan can find both edges of the block in one pass, but binary search can find each edge far faster by using the sorted order directly.

> 💡 **How Should We Think?**
> 
> Observation 1: Because the array is sorted, every occurrence of target sits in one unbroken block, so finding its two edges is enough to describe every occurrence.  
>   
> Observation 2: Ordinary binary search stops the instant it finds any value equal to target, but it can instead be adjusted to keep narrowing further even after finding a match.  
>   
> Observation 3: To find the leftmost occurrence, whenever the middle value equals target, remember this index and keep searching the left half for an even earlier one.  
>   
> Observation 4: To find the rightmost occurrence, the same idea works in reverse, whenever the middle value equals target, remember this index and keep searching the right half for a later one.

![](../images/find-first-and-last-position/1786174775052-720955070.png)

*Two separate binary searches, one biased to find the leftmost match, one for the rightmost*

Running two independently biased binary searches is what lets both edges be found without ever scanning the whole array.

---

## 6. Brute Force Solution

Scan the array once from left to right, recording the first index where target is seen and continuously updating the last index where it is seen.

### Step by step algorithm

- Walk through the array from the beginning.
- The first time a value equal to target is seen, record that index as the first position.
- Keep updating the last position every time target is seen again, until the scan finishes.

![](../images/find-first-and-last-position/1786174775715-979091009.png)

*Brute force, a plain linear scan across the whole array*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> searchRange(vector<int>& nums, int target) {
    int first = -1, last = -1;
    for (int i = 0; i < (int)nums.size(); i++) {
        if (nums[i] == target) {
            if (first == -1) first = i;
            last = i;
        }
    }
    return {first, last};
}

int main() {
    vector<int> nums = {5, 7, 7, 8, 8, 8, 10};
    vector<int> result = searchRange(nums, 8);
    cout << result[0] << " " << result[1] << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int[] searchRange(int[] nums, int target) {
        int first = -1, last = -1;
        for (int i = 0; i < nums.length; i++) {
            if (nums[i] == target) {
                if (first == -1) first = i;
                last = i;
            }
        }
        return new int[]{first, last};
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] result = solution.searchRange(new int[]{5, 7, 7, 8, 8, 8, 10}, 8);
        System.out.println(result[0] + " " + result[1]);
    }
}
```

**python**

```python
def search_range(nums, target):
    first, last = -1, -1
    for i, val in enumerate(nums):
        if val == target:
            if first == -1:
                first = i
            last = i
    return [first, last]


if __name__ == "__main__":
    print(search_range([5, 7, 7, 8, 8, 8, 10], 8))
```

### Why the code is written this way

- A single pass is enough, since the first occurrence is recorded once and the last occurrence is simply kept up to date as the scan continues.
- This is simple and obviously correct, useful for explaining the problem before introducing binary search.

---

## 7. Analyze the Brute Force

This always finds the correct first and last index, since it checks every value directly.

> **Note**
> 
> **Time:** O(n), a single pass through the array.  
> **Space:** O(1), only two index variables are used.

**Limitation:** the problem specifically expects a solution faster than linear time, since the array being sorted is meant to be taken advantage of, which a plain scan does not do.

---

## 8. Optimize the Solution

> 💡 **Why Two Biased Binary Searches Are Faster**
> 
> Why a linear scan does not use the sorted property: checking every element ignores the fact that a sorted array allows entire halves to be eliminated at once, exactly what makes binary search fast.  
>   
> What changes: run binary search twice, once biased to keep moving left after finding a match, to find the first occurrence, and once biased to keep moving right after finding a match, to find the last occurrence.

For the first occurrence, whenever the middle value equals target, record this index and continue searching only the left half. For the last occurrence, whenever the middle value equals target, record this index and continue searching only the right half. In both cases, continue narrowing the search range as usual whenever the middle value is smaller or larger than target.

---

## 9. Optimized Solution

Each of the two searches only ever looks at O(log n) positions, since every step still eliminates half of the remaining range, exactly like ordinary binary search.

### Dry run for nums equal to 5, 7, 7, 8, 8, 8, 10, target equal to 8, searching for the leftmost occurrence

| Left | Right | Middle Value | Action |
|---|---|---|---|
| 0 | 6 | 8 (index 3) | match, remember index 3, search left half for an earlier one |
| 0 | 2 | 7 (index 1) | too small, search right half |
| 2 | 2 | 7 (index 2) | too small, search stops, no earlier match found |

![](../images/find-first-and-last-position/1786174776366-121846838.png)

*Two independent binary searches, each narrowing toward one edge of the target block*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findBound(vector<int>& nums, int target, bool findFirst) {
    int left = 0, right = (int)nums.size() - 1;
    int result = -1;
    while (left <= right) {
        int mid = left + (right - left) / 2;
        if (nums[mid] == target) {
            result = mid;                          // remember this match
            if (findFirst) right = mid - 1;         // keep searching left for an earlier one
            else left = mid + 1;                    // keep searching right for a later one
        } else if (nums[mid] < target) {
            left = mid + 1;
        } else {
            right = mid - 1;
        }
    }
    return result;
}

vector<int> searchRange(vector<int>& nums, int target) {
    int first = findBound(nums, target, true);
    if (first == -1) return {-1, -1};
    int last = findBound(nums, target, false);
    return {first, last};
}

int main() {
    vector<int> nums = {5, 7, 7, 8, 8, 8, 10};
    vector<int> result = searchRange(nums, 8);
    cout << result[0] << " " << result[1] << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int findBound(int[] nums, int target, boolean findFirst) {
        int left = 0, right = nums.length - 1;
        int result = -1;
        while (left <= right) {
            int mid = left + (right - left) / 2;
            if (nums[mid] == target) {
                result = mid;                        // remember this match
                if (findFirst) right = mid - 1;       // keep searching left for an earlier one
                else left = mid + 1;                  // keep searching right for a later one
            } else if (nums[mid] < target) {
                left = mid + 1;
            } else {
                right = mid - 1;
            }
        }
        return result;
    }

    int[] searchRange(int[] nums, int target) {
        int first = findBound(nums, target, true);
        if (first == -1) return new int[]{-1, -1};
        int last = findBound(nums, target, false);
        return new int[]{first, last};
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] result = solution.searchRange(new int[]{5, 7, 7, 8, 8, 8, 10}, 8);
        System.out.println(result[0] + " " + result[1]);
    }
}
```

**python**

```python
def find_bound(nums, target, find_first):
    left, right = 0, len(nums) - 1
    result = -1
    while left <= right:
        mid = left + (right - left) // 2
        if nums[mid] == target:
            result = mid                       # remember this match
            if find_first:
                right = mid - 1                # keep searching left for an earlier one
            else:
                left = mid + 1                 # keep searching right for a later one
        elif nums[mid] < target:
            left = mid + 1
        else:
            right = mid - 1
    return result


def search_range(nums, target):
    first = find_bound(nums, target, True)
    if first == -1:
        return [-1, -1]
    last = find_bound(nums, target, False)
    return [first, last]


if __name__ == "__main__":
    print(search_range([5, 7, 7, 8, 8, 8, 10], 8))
```

### Why This Works

Each search still behaves exactly like ordinary binary search whenever the middle value is not equal to target, correctly eliminating half the range. The only change is what happens on a match, instead of stopping immediately, the search deliberately keeps going toward one specific side, guaranteeing that by the time the search range is empty, the most extreme matching index on that side has been found.

> **Note**
> 
> **Time:** O(log n), two separate binary searches, each taking logarithmic time.  
> **Space:** O(1), only a few variables are used.

---

## 10. Complexity Comparison

![](../images/find-first-and-last-position/1786174777866-89770073.png)

*Binary search finds both edges far faster than scanning the whole array*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Linear scan | O(n) | O(1) | Correct but does not use the sorted property the problem provides. |
| Two biased binary searches | O(log n) | O(1) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is the standard template for finding a range boundary using binary search, a pattern that reappears whenever a sorted structure needs its first or last matching position found quickly.

### Common Mistakes

- Stopping the search the instant a match is found, which finds some occurrence of target but not necessarily the first or last one.
- Reusing the same search logic for both bounds without changing which half is explored after a match, which would find the same index twice instead of two different edges.
- Forgetting to check whether the first search even found target before running the second search.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Target appears exactly once | The first and last index returned are the same. |
| Target does not appear at all | The answer is minus 1, minus 1. |
| Every element equals target | The first index is 0 and the last index is the final index of the array. |

### Interview Tips

Clearly explain the small but important change from ordinary binary search, continuing to search one particular side after a match instead of stopping, since this exact detail is what the interviewer is testing.

> **Note**
> 
> If the interviewer asks **"can you find both bounds with a single binary search instead of two"**, think: it is possible with more complex bookkeeping, but two separate, clearly biased binary searches are simpler to write correctly and just as fast.

### Interview Follow-up Questions

- How would you count the total number of times target appears, using these two bounds?
- How would you adapt this to find the first or last index satisfying a general condition, not just equality?
- What changes if the array could contain duplicate values in an unsorted order?

### Pattern Connections

- Binary Search, the basic building block this problem adapts into two differently biased versions.
- Search Insert Position and Find Peak Element, which also rely on adjusting the standard binary search narrowing rule for a specific boundary condition.

> **Note**
> 
> Brute force: O(n) time, O(1) space. Optimized: O(log n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search biased toward one edge, run twice to find both the first and last occurrence.
- **Core Idea:** on a match, keep narrowing toward the desired side instead of stopping immediately, which finds the true edge of the matching block.
- **Time:** O(n) for the brute force, O(log n) for the optimized version.
- **Space:** O(1) for both solutions.
- **Most Important Observation:** since matching values form one contiguous block in a sorted array, only its two edges need to be found.
- **Interview Difficulty:** medium, the bias applied after a match is the detail that separates this from plain binary search.
- **One line memory trick:** on a match, do not stop, keep narrowing toward the edge you actually want.

---

# Practice in the code editor

## Problem

Given an array of integers nums sorted in non-decreasing order, find the starting and ending position of a given target value.

If target is not found in the array, return [-1, -1].

You must write an algorithm with O(log n) runtime complexity.

Positions are 0 based. Because the array is sorted, all copies of target sit next to each other, so the answer is the index of the first copy and the index of the last copy. When target occurs only once, both numbers are the same index.

Input format: the first line is n, the second line has the n values of nums separated by spaces (it is empty when n is 0), and the third line is target.

Output format: print two integers separated by a space: the first and the last index of target, or -1 -1 if it does not occur.

## Examples

**Example 1**

```
Input:  nums = [5,7,7,8,8,10], target = 8
Output: [3,4]
```

8 first appears at index 3 and last appears at index 4.
**Example 2**

```
Input:  nums = [5,7,7,8,8,10], target = 6
Output: [-1,-1]
```

6 does not occur in nums.
**Example 3**

```
Input:  nums = [2,2,2,2,2], target = 2
Output: [0,4]
```

Every element is 2, so the range covers the whole array, from index 0 to index 4.

## Constraints

- `0 <= nums.length <= 10^5`
- `-10^9 <= nums[i] <= 10^9`
- `nums is a non-decreasing array`
- `-10^9 <= target <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Use binary search twice.

</details>

<details><summary>Hint 2</summary>

The first search finds the leftmost index with nums[i] >= target.

</details>

<details><summary>Hint 3</summary>

The second finds the leftmost index with nums[i] > target; the last position is one before it.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
6
5 7 7 8 8 10
8
```

Expected output:

```
3 4
```

