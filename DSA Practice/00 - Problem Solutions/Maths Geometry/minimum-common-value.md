# Minimum Common Value

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: arrays, two pointers, binary search · Category: Maths Geometry

> Brute force to optimized: comparing every pair versus walking both sorted arrays with two pointers.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-common-value  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-common-value

## 1. Problem Statement

**Problem Summary:** Given two sorted arrays, return the smallest value that appears in both, or -1 if there is none.

| Aspect | Detail |
|---|---|
| Input | Two arrays sorted in non-decreasing order |
| Output | The minimum common value, or -1 |
| Key Insight | With sorted arrays, the first match found by two pointers is the smallest |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Two sorted arrays | Two pointers moving forward |
| "Minimum common" | The first match in sorted order |
| Large arrays | Avoid O(n * m) |

---

## 3. Understand the Problem

Start at the front of both arrays. If the two current values are equal, we found a common value, and since both arrays are sorted it is the smallest possible one. If they differ, the smaller value cannot be in the other array at or after the other pointer, so we skip it by moving its pointer.

> **Analogy: Two Sorted Guest Lists**
> 
> Two event organisers hold alphabetically sorted guest lists and want the first name on both. They read their lists together, and whoever is behind in the alphabet reads the next name. The first time they read the same name, they stop.

---

## 4. Understand with Examples

### Example: nums1 = [1,2,3], nums2 = [2,4]

1 < 2, move pointer 1. 2 == 2, return 2.

### Example: nums1 = [4,5,6], nums2 = [1,2,3]

Pointer 2 keeps moving until it falls off the end. No match, return -1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If nums1[i] = nums2[j].  
>   
> Observation 2: So skipping the smaller value never loses a common value.  
>   
> Observation 3: The first equal pair seen is the smallest common value.

This gives an O(n + m) walk with O(1) extra memory.

---

## 6. Brute Force Solution

For each value of nums1 in order, scan all of nums2 to see whether it appears. The first value found is the answer because nums1 is sorted.

**python**

```python
def get_common(nums1, nums2):
    for x in nums1:
        for y in nums2:
            if x == y:
                return x
    return -1
```

**java**

```java
class Solution {
    public int getCommon(int[] nums1, int[] nums2) {
        for (int x : nums1) {
            for (int y : nums2) {
                if (x == y) return x;
            }
        }
        return -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int getCommon(vector<int>& nums1, vector<int>& nums2) {
        for (int x : nums1) {
            for (int y : nums2) {
                if (x == y) return x;
            }
        }
        return -1;
    }
};
```

### Why the code is written this way

- Visiting nums1 in order means the first common value found is the smallest.
- The inner loop checks whether x exists in nums2.
- -1 is returned only after every pair has been checked.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n * m), up to 10^10 operations.  
> **Space:** O(1).

**Limitation:** it ignores that nums2 is sorted. A hash set gives O(n + m) with extra memory, and two pointers give O(n + m) with no extra memory.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Use the sortedness of both arrays. Keep i in nums1 and j in nums2. If the values are equal, return it. Otherwise advance whichever pointer has the smaller value. Each step moves one pointer forward, so the loop runs at most n + m times.

Two pointers find the first common value in linear time and constant space.

---

## 9. Optimized Solution

### Dry run for nums1 = [1,2,3,6], nums2 = [2,3,4,5]

| i | j | nums1[i] | nums2[j] | Action |
|---|---|---|---|---|
| 0 | 0 | 1 | 2 | 1 < 2, i++ |
| 1 | 0 | 2 | 2 | equal, return 2 |

**python**

```python
def get_common(nums1, nums2):
    i = j = 0
    while i < len(nums1) and j < len(nums2):
        if nums1[i] == nums2[j]:
            return nums1[i]
        if nums1[i] < nums2[j]:
            i += 1
        else:
            j += 1
    return -1
```

**java**

```java
class Solution {
    public int getCommon(int[] nums1, int[] nums2) {
        int i = 0, j = 0;
        while (i < nums1.length && j < nums2.length) {
            if (nums1[i] == nums2[j]) return nums1[i];
            if (nums1[i] < nums2[j]) i++;
            else j++;
        }
        return -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int getCommon(vector<int>& nums1, vector<int>& nums2) {
        int i = 0, j = 0;
        while (i < (int)nums1.size() && j < (int)nums2.size()) {
            if (nums1[i] == nums2[j]) return nums1[i];
            if (nums1[i] < nums2[j]) i++;
            else j++;
        }
        return -1;
    }
};
```

### Why This Works

Before every step, no common value smaller than min(nums1[i], nums2[j]) exists, because every skipped value was smaller than some value of the other array that came after all equal candidates. When the two values are equal, that value is common and nothing smaller is, so it is the minimum.

> **Time and Space Complexity**
> 
> **Time:** O(n + m).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Compare every pair | O(n * m) | O(1) | Too slow for 10^5. |
| Hash set of one array | O(n + m) | O(n) | Fine, but uses memory. |
| Binary search each value | O(n log m) | O(1) | Good when one array is tiny. |
| Two pointers | O(n + m) | O(1) | Recommended. |

---

## 11. Key Takeaways

Two sorted sequences almost always mean two pointers. Advance the pointer at the smaller value, and you visit every element at most once.

### Common Mistakes

- Advancing both pointers when the values differ.
- Using a set and then taking the minimum of the whole intersection, which works but wastes time and memory.
- Running out of one array and forgetting to stop.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No common values | -1. |
| Duplicates in both arrays | The first equal pair is still the minimum. |
| Common value at the very end | The loop reaches it before either pointer ends. |

### Interview Tips

Mention the binary search alternative when one array is much shorter than the other. It shows you choose the method by input shape.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"return all common values"**, think: Intersection of Two Arrays II, the same two pointer walk collecting every match.

### Interview Follow-up Questions

- How would you return all common values?
- What if there were k sorted arrays?
- What if one array is huge and stored on disk?

### Pattern Connections

- Intersection of Two Arrays II (collect every match).
- Merge Sorted Array (two pointers on sorted inputs).
- Find the Distance Value Between Two Arrays.

> **Complexity Summary**
> 
> Pairwise comparison is O(n * m); two pointers are O(n + m) with O(1) extra space.

---

## 12. Final Summary

- **Pattern:** two pointers on sorted arrays.
- **Move:** the pointer with the smaller value.
- **Stop:** at the first equal pair.
- **Time:** O(n + m); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given two integer arrays nums1 and nums2, sorted in non-decreasing order, return the minimum integer common to both arrays. If there is no common integer amongst nums1 and nums2, return -1.

Note that an integer is said to be common to nums1 and nums2 if both arrays have at least one occurrence of that integer.

Input format: the first line is n1, the second line has nums1, the third line is n2 and the fourth line has nums2.

Output format: a single integer, the minimum common value or -1.

## Examples

**Example 1**

```
Input:  nums1 = [1,2,3], nums2 = [2,4]
Output: 2
```

The smallest element common to both arrays is 2, so we return 2.
**Example 2**

```
Input:  nums1 = [1,2,3,6], nums2 = [2,3,4,5]
Output: 2
```

There are two common elements, 2 and 3. 2 is the smaller one.

## Constraints

- `1 <= nums1.length, nums2.length <= 10^5`
- `1 <= nums1[i], nums2[j] <= 10^9`
- `Both nums1 and nums2 are sorted in non-decreasing order.`

## Hints

<details><summary>Hint 1</summary>

Both arrays are sorted, so walk them together with two pointers.

</details>

<details><summary>Hint 2</summary>

Move the pointer that points to the smaller value.

</details>

<details><summary>Hint 3</summary>

The first time the values are equal, that value is the answer.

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
3
1 2 3
2
2 4
```

Expected output:

```
2
```
**Test 2**

Input:

```
4
1 2 3 6
4
2 3 4 5
```

Expected output:

```
2
```

