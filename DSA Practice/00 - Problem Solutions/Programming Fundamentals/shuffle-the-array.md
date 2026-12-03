# Shuffle the Array

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: arrays, two pointers, bit manipulation · Category: Programming Fundamentals

> Brute force to optimized: building a new interleaved array versus doing it in place by packing two values into one integer.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/shuffle-the-array  
Code editor: https://algorithmxlr8.io/solve-dsa/shuffle-the-array

## 1. Problem Statement

**Problem Summary:** An array of 2n numbers holds x1..xn in the first half and y1..yn in the second half. Rearrange it into x1, y1, x2, y2, ..., xn, yn.

| Aspect | Detail |
|---|---|
| Input | An array nums of length 2n and the integer n |
| Output | The interleaved array [x1, y1, x2, y2, ..., xn, yn] |
| Key Insight | x_i is at index i and y_i is at index i + n; they belong at 2i and 2i + 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Two halves that must be merged alternately | Index arithmetic with two pointers |
| Output size equals input size | Possible to do it in place |
| Small value bound (nums[i] <= 1000) | Bit packing to store two values in one slot |

---

## 3. Understand the Problem

Think of the array as two lists glued together. Position i of the first list and position i of the second list must end up next to each other, at positions 2i and 2i + 1. With a second array this is a direct copy. Without one, we must make sure we never overwrite a value before we have read it.

> **Analogy: Riffle Shuffling Cards**
> 
> Split a deck into a left pile and a right pile. Take one card from the left, then one from the right, and repeat. The new deck alternates left, right, left, right. Shuffle the Array is a perfect riffle shuffle.

---

## 4. Understand with Examples

### Example: nums = [2,5,1,3,4,7], n = 3

x = [2,5,1] and y = [3,4,7]. Interleaving gives [2,3,5,4,1,7].

### Example: nums = [1,1,2,2], n = 2

x = [1,1] and y = [2,2]. The answer is [1,2,1,2].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The value that must go to position 2i is nums[i]; the value for 2i + 1 is nums[i + n].  
>   
> Observation 2: Writing in place naively overwrites values we still need.  
>   
> Observation 3: Every value is at most 1000, which needs only 10 bits, while an int has 31 usable bits.

So with extra memory the problem is trivial, and the interesting follow up is doing it with O(1) extra space.

---

## 6. Brute Force Solution

Create a new array of size 2n. For every i from 0 to n - 1, copy nums[i] to position 2i and nums[i + n] to position 2i + 1.

**python**

```python
def shuffle(nums, n):
    result = [0] * (2 * n)
    for i in range(n):
        result[2 * i] = nums[i]
        result[2 * i + 1] = nums[i + n]
    return result
```

**java**

```java
class Solution {
    public int[] shuffle(int[] nums, int n) {
        int[] result = new int[2 * n];
        for (int i = 0; i < n; i++) {
            result[2 * i] = nums[i];
            result[2 * i + 1] = nums[i + n];
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> shuffle(vector<int>& nums, int n) {
        vector<int> result(2 * n);
        for (int i = 0; i < n; i++) {
            result[2 * i] = nums[i];
            result[2 * i + 1] = nums[i + n];
        }
        return result;
    }
};
```

### Why the code is written this way

- One loop of n steps fills two output positions per step.
- Reading from nums and writing to result keeps every original value safe.
- The formulas 2i and 2i + 1 place x_i and y_i side by side.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for the new array.

**Limitation:** it needs a second array of size 2n. The usual follow up asks for O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Values are at most 1000 > 10, and write them to positions 2i and 2i + 1. Going backwards is safe because positions 2i and 2i + 1 are always at or after i, and any packed slot we still need (indices smaller than i) is never overwritten.

Bit packing lets the first half temporarily hold both halves, so the rearrangement needs no second array.

---

## 9. Optimized Solution

### Dry run for nums = [2,5,1,3,4,7], n = 3

| Step | Action | Array |
|---|---|---|
| Pack | nums[i] \|= nums[i + 3] << 10 for i = 0..2 | [2 + 3*1024, 5 + 4*1024, 1 + 7*1024, 3, 4, 7] |
| i = 2 | unpack (1, 7) into positions 4, 5 | [.., .., .., .., 1, 7] |
| i = 1 | unpack (5, 4) into positions 2, 3 | [.., .., 5, 4, 1, 7] |
| i = 0 | unpack (2, 3) into positions 0, 1 | [2, 3, 5, 4, 1, 7] |

**python**

```python
def shuffle(nums, n):
    for i in range(n):
        nums[i] |= nums[i + n] << 10
    for i in range(n - 1, -1, -1):
        x = nums[i] & 1023
        y = nums[i] >> 10
        nums[2 * i] = x
        nums[2 * i + 1] = y
    return nums
```

**java**

```java
class Solution {
    public int[] shuffle(int[] nums, int n) {
        for (int i = 0; i < n; i++) nums[i] |= nums[i + n] << 10;
        for (int i = n - 1; i >= 0; i--) {
            int x = nums[i] & 1023;
            int y = nums[i] >> 10;
            nums[2 * i] = x;
            nums[2 * i + 1] = y;
        }
        return nums;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> shuffle(vector<int>& nums, int n) {
        for (int i = 0; i < n; i++) nums[i] |= nums[i + n] << 10;
        for (int i = n - 1; i >= 0; i--) {
            int x = nums[i] & 1023;
            int y = nums[i] >> 10;
            nums[2 * i] = x;
            nums[2 * i + 1] = y;
        }
        return nums;
    }
};
```

### Why This Works

After packing, slot i holds x_i in its low 10 bits and y_i in the bits above. When we process i from high to low, we only write to positions 2i and 2i + 1, which are both >= i, so no slot with index < i (still packed and still needed) is touched. Each pair is unpacked exactly once and lands in its final place.

> **Time and Space Complexity**
> 
> **Time:** O(n), two passes over half the array.  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| New array | O(n) | O(n) | Start here; it is clear and correct. |
| In place bit packing | O(n) | O(1) | Recommended follow up answer when memory matters. |

---

## 11. Key Takeaways

When values are small, one integer can carry two values at once. That trick, plus processing indices in an order that never overwrites unread data, turns many "use extra space" problems into in place ones.

### Common Mistakes

- Unpacking from i = 0 upwards, which overwrites packed slots that are still needed.
- Packing with too few bits (values up to 1000 need 10 bits).
- Mixing up 2i + 1 and 2i - 1 for the y position.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | The array [x1, y1] is already in the right order. |
| Values equal to 1000 | 1000 < 1024, so 10 bits are enough. |
| All values equal | The output equals the input. |

### Interview Tips

Give the simple O(n) space version first, then offer the O(1) space version and explain why iterating backwards is safe.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"no extra array and no bit tricks"**, think: cycle leader rotation, where each element is moved along its permutation cycle, marking visited positions.

### Interview Follow-up Questions

- How would you undo the shuffle (unshuffle) in place?
- What if values could be as large as 10^9?
- How does this relate to an in place perfect shuffle of a deck of cards?

### Pattern Connections

- Build Array from Permutation (in place with value encoding).
- Rearrange Array Elements by Sign (interleaving two groups).
- Merge Sorted Array (writing from the back to avoid overwriting).

> **Complexity Summary**
> 
> Both approaches run in O(n) time; the bit packing version reduces extra space from O(n) to O(1).

---

## 12. Final Summary

- **Pattern:** index arithmetic and in place encoding.
- **Mapping:** nums[i] goes to 2i, nums[i + n] goes to 2i + 1.
- **Trick:** pack y into the high bits, unpack from the back.
- **Time:** O(n); **Space:** O(1) extra.

---

# Practice in the code editor

## Problem

Given the array nums consisting of 2n elements in the form [x1, x2, ..., xn, y1, y2, ..., yn].

Return the array in the form [x1, y1, x2, y2, ..., xn, yn].

In other words, the first half of the array holds the x values and the second half holds the y values, and you must interleave them so that each x is immediately followed by the y with the same index.

Input format: the first line is n. The second line has the 2n values of nums.

Output format: print the 2n values of the shuffled array separated by spaces.

## Examples

**Example 1**

```
Input:  nums = [2,5,1,3,4,7], n = 3
Output: [2,3,5,4,1,7]
```

x1 = 2, x2 = 5, x3 = 1, y1 = 3, y2 = 4, y3 = 7, so the answer is [2,3,5,4,1,7].
**Example 2**

```
Input:  nums = [1,2,3,4,4,3,2,1], n = 4
Output: [1,4,2,3,3,2,4,1]
```

The first half is [1,2,3,4] and the second half is [4,3,2,1]; they are interleaved one by one.
**Example 3**

```
Input:  nums = [1,1,2,2], n = 2
Output: [1,2,1,2]
```

## Constraints

- `1 <= n <= 500`
- `nums.length == 2n`
- `1 <= nums[i] <= 10^3`

## Hints

<details><summary>Hint 1</summary>

The i-th x is nums[i] and the i-th y is nums[i + n].

</details>

<details><summary>Hint 2</summary>

Write them into a new array at positions 2i and 2i + 1.

</details>

<details><summary>Hint 3</summary>

For O(1) extra space, values are at most 1000, so two values fit in one integer using 10 bits each.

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
2 5 1 3 4 7
```

Expected output:

```
2 3 5 4 1 7
```
**Test 2**

Input:

```
4
1 2 3 4 4 3 2 1
```

Expected output:

```
1 4 2 3 3 2 4 1
```
**Test 3**

Input:

```
2
1 1 2 2
```

Expected output:

```
1 2 1 2
```

