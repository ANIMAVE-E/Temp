# Check if Array Is Sorted and Rotated

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: arrays · Category: Dsa Intro Warmup

> Brute force to optimized: trying every rotation versus counting the descents around the circle.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/check-if-array-is-sorted-and-rotated  
Code editor: https://algorithmxlr8.io/solve-dsa/check-if-array-is-sorted-and-rotated

## 1. Problem Statement

**Problem Summary:** Decide whether nums can be produced by taking a non-decreasing array and rotating it by some number of positions. Duplicates are allowed.

| Aspect | Detail |
|---|---|
| Input | An array nums of length up to 100 |
| Output | true if nums is a rotated sorted array, otherwise false |
| Key Insight | Going around the array as a circle, a rotated sorted array decreases at most once |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Rotated sorted array" | Think of the array as a circle |
| Checking order between neighbours | Count adjacent pairs where nums[i] > nums[i + 1] |
| Small n | Even the brute force is acceptable, but the count is cleaner |

---

## 3. Understand the Problem

A sorted array only goes up or stays the same. Rotating it cuts the circle at some point: the right part moves to the front. If we walk around the array as a circle (from the last element back to the first), we see the values rise, drop once at the cut, and rise again. So nums is valid exactly when the number of drops, counting the wrap around pair, is at most one.

> **Analogy: Hours on a Clock**
> 
> Reading a clock face from any starting hour, the numbers keep increasing except for one jump back from 12 to 1. A rotated sorted array behaves the same: exactly one place where it falls back, or none if every value is equal.

---

## 4. Understand with Examples

### Example: nums = [3,4,5,1,2]

Pairs around the circle: 31 (drop), 1<=2, 2<=3. One drop, so true.

### Example: nums = [2,1,3,4]

Pairs: 2>1 (drop), 12 (drop). Two drops, so false.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A sorted array has zero drops between neighbours.  
>   
> Observation 2: Rotation adds one drop at the cut and removes the one at the wrap around, so around the circle there is still at most one.  
>   
> Observation 3: Two or more drops can never come from a single cut of a sorted circle.

This turns the question into counting comparisons in one pass.

---

## 6. Brute Force Solution

Try every rotation amount k from 0 to n - 1. Rotate nums back by k positions and check whether the result is sorted. If any rotation is sorted, return true.

**python**

```python
def check(nums):
    n = len(nums)
    for k in range(n):
        rotated = nums[k:] + nums[:k]
        if all(rotated[i] <= rotated[i + 1] for i in range(n - 1)):
            return True
    return False
```

**java**

```java
class Solution {
    public boolean check(int[] nums) {
        int n = nums.length;
        for (int k = 0; k < n; k++) {
            boolean sorted = true;
            for (int i = 0; i + 1 < n; i++) {
                if (nums[(k + i) % n] > nums[(k + i + 1) % n]) {
                    sorted = false;
                    break;
                }
            }
            if (sorted) return true;
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool check(vector<int>& nums) {
        int n = nums.size();
        for (int k = 0; k < n; k++) {
            bool sorted = true;
            for (int i = 0; i + 1 < n; i++) {
                if (nums[(k + i) % n] > nums[(k + i + 1) % n]) {
                    sorted = false;
                    break;
                }
            }
            if (sorted) return true;
        }
        return false;
    }
};
```

### Why the code is written this way

- Each k is a possible starting point of the original sorted array.
- Indices are taken modulo n to walk the array as a circle.
- As soon as one starting point gives a sorted walk, the answer is true.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2).  
> **Space:** O(1) in Java and C++, O(n) for the slices in Python.

**Limitation:** every starting point repeats almost the same comparisons. All of them depend on one fact we can count once: how many adjacent pairs go down.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Instead of testing each start, count the drops: positions i where nums[i] > nums[(i + 1) % n]. If the count is 0, every value is equal (or n = 1). If it is 1, starting right after the drop gives a sorted walk. If it is 2 or more, no start can avoid a drop, so the answer is false.

One pass that counts circular descents decides the answer.

---

## 9. Optimized Solution

### Dry run for nums = [3,4,5,1,2]

| i | Pair (nums[i], nums[(i+1)%n]) | Drop? | drops |
|---|---|---|---|
| 0 | (3, 4) | no | 0 |
| 1 | (4, 5) | no | 0 |
| 2 | (5, 1) | yes | 1 |
| 3 | (1, 2) | no | 1 |
| 4 | (2, 3) | no | 1 |

**python**

```python
def check(nums):
    n = len(nums)
    drops = 0
    for i in range(n):
        if nums[i] > nums[(i + 1) % n]:
            drops += 1
    return drops <= 1
```

**java**

```java
class Solution {
    public boolean check(int[] nums) {
        int n = nums.length, drops = 0;
        for (int i = 0; i < n; i++) {
            if (nums[i] > nums[(i + 1) % n]) drops++;
        }
        return drops <= 1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool check(vector<int>& nums) {
        int n = nums.size(), drops = 0;
        for (int i = 0; i < n; i++) {
            if (nums[i] > nums[(i + 1) % n]) drops++;
        }
        return drops <= 1;
    }
};
```

### Why This Works

If nums is a sorted array cut at one point, the only place the circle can go down is at the cut, so drops <= 1. Conversely, if drops is 0 all values are equal, and if drops is 1 then starting right after that single drop the circular walk never goes down, which means that walk is the original sorted array.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every rotation | O(n^2) | O(1) | Good first idea for small n. |
| Count circular drops | O(n) | O(1) | Recommended. |

---

## 11. Key Takeaways

For rotated arrays, think of the array as a circle. Sortedness becomes "at most one descent around the circle", which is easy to count.

### Common Mistakes

- Forgetting the wrap around pair (last element, first element).
- Treating equal neighbours as a drop; only strictly greater counts.
- Returning drops == 1, which wrongly rejects arrays with no rotation.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single element | true, zero drops. |
| All values equal | true, zero drops. |
| Already sorted, rotated by 0 | The wrap around pair is the only possible drop, so drops <= 1. |

### Interview Tips

Explain the circle picture before coding. It makes the drops <= 1 rule obvious, and the interviewer can follow your reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"also return the rotation amount"**, think: the original start is the index right after the single drop (or 0 if there is none).

### Interview Follow-up Questions

- How would you find the minimum element of a rotated sorted array in O(log n)?
- How would you search for a target in a rotated sorted array?
- What changes if the array must be strictly increasing?

### Pattern Connections

- Find Minimum in Rotated Sorted Array (binary search on the cut).
- Search in Rotated Sorted Array (binary search with a rotated order).
- Rotate Array (performing the rotation itself).

> **Complexity Summary**
> 
> Testing every rotation is O(n^2); counting circular descents is O(n) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** treat the array as a circle.
- **Count:** pairs with nums[i] > nums[(i + 1) % n].
- **Answer:** drops <= 1.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given an array nums, return true if the array was originally sorted in non-decreasing order, then rotated some number of positions (including zero). Otherwise, return false.

There may be duplicates in the original array.

Note: An array A rotated by x positions results in an array B of the same length such that B[i] == A[(i + x) % A.length] for every valid index i.

Input format: the first line is n. The second line has the n values of nums.

Output format: print true or false.

## Examples

**Example 1**

```
Input:  nums = [3,4,5,1,2]
Output: true
```

[1,2,3,4,5] is the original sorted array. Rotating it by x = 2 positions gives [3,4,5,1,2].
**Example 2**

```
Input:  nums = [2,1,3,4]
Output: false
```

There is no sorted array that can be rotated to make nums.
**Example 3**

```
Input:  nums = [1,2,3]
Output: true
```

[1,2,3] is the original sorted array. Rotating by x = 0 positions gives the same array.

## Constraints

- `1 <= nums.length <= 100`
- `1 <= nums[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

Look at every adjacent pair, including the pair made of the last and the first element.

</details>

<details><summary>Hint 2</summary>

In a sorted and rotated array there is at most one place where a value is bigger than the next one.

</details>

<details><summary>Hint 3</summary>

Count those drops; the answer is true when the count is 0 or 1.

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
5
3 4 5 1 2
```

Expected output:

```
true
```
**Test 2**

Input:

```
4
2 1 3 4
```

Expected output:

```
false
```
**Test 3**

Input:

```
3
1 2 3
```

Expected output:

```
true
```

