# Largest Number At Least Twice of Others

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: arrays · Category: Dsa Intro Warmup

> Brute force to optimized: checking the maximum against every element versus tracking the two largest values in one pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/largest-number-at-least-twice-of-others  
Code editor: https://algorithmxlr8.io/solve-dsa/largest-number-at-least-twice-of-others

## 1. Problem Statement

**Problem Summary:** Find the index of the largest element if it is at least twice every other element; otherwise return -1. The largest element is unique.

| Aspect | Detail |
|---|---|
| Input | An array nums with a unique maximum |
| Output | The index of the maximum, or -1 |
| Key Insight | The condition holds for everyone exactly when it holds for the second largest value |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Largest element" compared to all others | Track the top two values |
| A condition that must hold for every other element | Only the hardest case (the second largest) needs checking |
| Return an index | Remember where the maximum was found |

---

## 3. Understand the Problem

Let the largest value be M at index i. We need M >= 2x for every other x. The biggest other value is the hardest to beat, so if M is at least twice the second largest value, it is automatically at least twice all the smaller ones. The problem reduces to finding the largest and second largest values.

> **Analogy: The Tallest Person in the Room**
> 
> To check whether the tallest person is at least twice as tall as everyone else, you do not measure each person. You only measure the second tallest. If the tallest beats them, they beat everyone shorter as well.

---

## 4. Understand with Examples

### Example: nums = [3,6,1,0]

Largest is 6 at index 1, second largest is 3. 6 >= 2 * 3, so the answer is 1.

### Example: nums = [1,2,3,4]

Largest is 4, second largest is 3. 4 < 6, so the answer is -1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Checking every other element repeats comparisons that the second largest already settles.  
>   
> Observation 2: We can keep the largest and second largest values while scanning once.  
>   
> Observation 3: When a new largest value appears, the old largest becomes the second largest.

So a single pass with two variables answers the question.

---

## 6. Brute Force Solution

Find the maximum and its index in one pass. Then loop again and make sure every other element x satisfies max >= 2 * x.

**python**

```python
def dominant_index(nums):
    best = max(range(len(nums)), key=lambda i: nums[i])
    for i, x in enumerate(nums):
        if i != best and nums[best] < 2 * x:
            return -1
    return best
```

**java**

```java
class Solution {
    public int dominantIndex(int[] nums) {
        int best = 0;
        for (int i = 1; i < nums.length; i++) if (nums[i] > nums[best]) best = i;
        for (int i = 0; i < nums.length; i++) {
            if (i != best && nums[best] < 2 * nums[i]) return -1;
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int dominantIndex(vector<int>& nums) {
        int best = 0;
        for (int i = 1; i < (int)nums.size(); i++) if (nums[i] > nums[best]) best = i;
        for (int i = 0; i < (int)nums.size(); i++) {
            if (i != best && nums[best] < 2 * nums[i]) return -1;
        }
        return best;
    }
};
```

### Why the code is written this way

- The first loop finds the unique maximum and remembers its index.
- The second loop checks the condition against every other value.
- Skipping i == best avoids comparing the maximum with itself.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), two passes.  
> **Space:** O(1).

**Limitation:** it is already linear, but it reads the array twice and checks many comparisons that the second largest value alone decides.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Track three things while scanning once: the largest value, its index, and the second largest value. When a value beats the largest, the old largest moves down to second place. When a value only beats the second largest, it replaces it. At the end, compare largest >= 2 * second.

One pass with the top two values is enough.

---

## 9. Optimized Solution

### Dry run for nums = [3,6,1,0]

| i | x | largest (index) | second |
|---|---|---|---|
| 0 | 3 | 3 (0) | -1 |
| 1 | 6 | 6 (1) | 3 |
| 2 | 1 | 6 (1) | 3 |
| 3 | 0 | 6 (1) | 3 |
| end |  | 6 >= 2 * 3 | answer 1 |

**python**

```python
def dominant_index(nums):
    largest, second, index = -1, -1, -1
    for i, x in enumerate(nums):
        if x > largest:
            second = largest
            largest, index = x, i
        elif x > second:
            second = x
    return index if largest >= 2 * second else -1
```

**java**

```java
class Solution {
    public int dominantIndex(int[] nums) {
        int largest = -1, second = -1, index = -1;
        for (int i = 0; i < nums.length; i++) {
            if (nums[i] > largest) {
                second = largest;
                largest = nums[i];
                index = i;
            } else if (nums[i] > second) {
                second = nums[i];
            }
        }
        return largest >= 2 * second ? index : -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int dominantIndex(vector<int>& nums) {
        int largest = -1, second = -1, index = -1;
        for (int i = 0; i < (int)nums.size(); i++) {
            if (nums[i] > largest) {
                second = largest;
                largest = nums[i];
                index = i;
            } else if (nums[i] > second) {
                second = nums[i];
            }
        }
        return largest >= 2 * second ? index : -1;
    }
};
```

### Why This Works

Every value other than the maximum is at most the second largest value. If largest >= 2 * second, then largest >= 2 * x for all those x. If largest < 2 * second, the condition already fails for the second largest element. So the single comparison decides the answer exactly.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Find max, then check everyone | O(n) | O(1) | Correct and easy to explain. |
| Track top two in one pass | O(n) | O(1) | Recommended: one pass, one final check. |

---

## 11. Key Takeaways

When a condition must hold against every other element, find the element that is hardest to satisfy. Here that is the second largest value, and checking it alone is enough.

### Common Mistakes

- Comparing the maximum with itself and always failing.
- Forgetting to move the old largest into second place when a new largest appears.
- Using >= 2 * second the wrong way round (largest must be at least twice the second).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Two elements [0, 1] | 1 >= 2 * 0, so the answer is 1. |
| Second largest is 0 | Any positive largest value works. |
| Largest exactly twice the second, [10, 5] | Equal is allowed, answer 0. |

### Interview Tips

Say the reduction out loud: "if it beats the second largest twice over, it beats everyone". It is a one line proof of why one comparison is enough.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the largest value may not be unique"**, think: then two copies of the maximum exist, the second largest equals the largest, and the answer is -1 unless the maximum is 0.

### Interview Follow-up Questions

- How would you find the third largest distinct value in one pass?
- What if you must return all indices that are at least twice every other element?
- How would you handle a stream of numbers instead of an array?

### Pattern Connections

- Third Maximum Number (tracking the top k values).
- Second Largest Digit in a String.
- Kth Largest Element in an Array (general top k).

> **Complexity Summary**
> 
> Both versions are O(n) time and O(1) space; the top two version needs just one pass.

---

## 12. Final Summary

- **Pattern:** track the top two values.
- **Check:** largest >= 2 * second.
- **Return:** the index of the largest, or -1.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

You are given an integer array nums where the largest integer is unique.

Determine whether the largest element in the array is at least twice as much as every other number in the array. If it is, return the index of the largest element, or return -1 otherwise.

Indices start at 0.

Input format: the first line is n. The second line has the n values of nums.

Output format: a single integer: the index of the largest element, or -1.

## Examples

**Example 1**

```
Input:  nums = [3,6,1,0]
Output: 1
```

6 is the largest integer. For every other number x, 6 is at least twice as big as x. The index of 6 is 1, so we return 1.
**Example 2**

```
Input:  nums = [1,2,3,4]
Output: -1
```

4 is less than twice the value of 3, so we return -1.

## Constraints

- `2 <= nums.length <= 50`
- `0 <= nums[i] <= 100`
- `The largest element in nums is unique.`

## Hints

<details><summary>Hint 1</summary>

Only the second largest value matters: if the largest beats it twice, it beats everyone.

</details>

<details><summary>Hint 2</summary>

Track the largest value, its index, and the second largest value in one pass.

</details>

<details><summary>Hint 3</summary>

Return the index when largest >= 2 * second largest.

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
4
3 6 1 0
```

Expected output:

```
1
```
**Test 2**

Input:

```
4
1 2 3 4
```

Expected output:

```
-1
```

