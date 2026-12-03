# Maximum Length of Subarray With Positive Product

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: arrays, dynamic-programming, kadane · Category: Kadane S Algorithm

> Computing the actual product of every subarray versus tracking positive and negative run lengths together.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-length-of-subarray-with-positive-product  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-length-of-subarray-with-positive-product

## 1. Problem Statement

**Problem Summary:** Given an array of integers nums, return the length of the longest contiguous subarray whose product of all its elements is positive.

![](../images/maximum-length-of-subarray-with-positive-product/1786174069543-791099400.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | nums, an array of integers, which may include zeros and negative numbers. |
| Output | An integer, the length of the longest subarray with a positive product. |
| Constraint | A zero anywhere in a subarray makes its product zero, which does not count as positive. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Dynamic programming tracking two running lengths together, one for the longest run ending here with a positive product, one for a negative product. |
| Difficulty | Intermediate |
| Tags | Arrays, Dynamic Programming, Greedy |
| Interview Focus | Realising that only the count of negative numbers matters for the sign of a product, not their actual values, and that a zero resets everything. |

---

## 3. Understand the Problem

A product is positive only when it contains an even number of negative values and no zero at all. This means the sign of a subarray's product can be tracked just by counting negatives, without ever computing the actual product, which could otherwise become extremely large.

> **Imagine facing a direction and flipping to face the opposite way every time a negative number is encountered. After an even number of flips, the direction faced is the same as the start, matching a positive product. After an odd number of flips, the direction is reversed, matching a negative product. A zero is like stepping off the path entirely, breaking the run completely.**
> 
> Analogy: An Even Number Of Direction Flips Returns To The Original Direction

![](../images/maximum-length-of-subarray-with-positive-product/1786174071088-257167078.png)

*An even count of negative values inside a subarray keeps its product positive*

---

## 4. Understand with Examples

### Example: nums equal to 1, minus 2, minus 3, 4

| Step | Result |
|---|---|
| Whole array has two negative values, an even count | product is positive |
| Answer | 4 |

### Example: nums equal to 0, 1, minus 2, minus 3, minus 4

| Step | Result |
|---|---|
| The 0 breaks the array into two parts | 1 alone, and minus 2, minus 3, minus 4 |
| Second part has three negative values, an odd count, so drop just one, such as minus 2, minus 3, giving length 2, or minus 3, minus 4, also length 2 |
| Answer | 3, from 1, minus 2, minus 3 |

### Edge case: array with no negative values and no zeros at all

Every subarray already has a positive product in this case, so the whole array itself is the answer.

---

## 5. How Should We Think?

Checking every subarray directly and computing its actual product works but is both slow and risky, since products can grow extremely large or overflow. Tracking the parity of negative counts avoids this completely.

> 💡 **How Should We Think?**
> 
> Observation 1: Only whether the count of negative numbers in a subarray is even or odd matters for the sign of its product, the exact values do not matter at all.  
>   
> Observation 2: Walking through the array once, two running lengths can be tracked together, the length of the current run ending here with a positive product, and the length of the current run ending here with a negative product.  
>   
> Observation 3: When the current value is positive, both running lengths simply extend by one, since multiplying by a positive value does not change the sign. When the current value is negative, the two running lengths swap, since multiplying by a negative value flips the sign of everything in the current run.  
>   
> Observation 4: When the current value is 0, both running lengths reset to 0, since a 0 breaks any run completely, its own product is 0, never positive.

![](../images/maximum-length-of-subarray-with-positive-product/1786174073507-248804534.png)

*Two running lengths are tracked together, one for a positive product run, one for a negative product run*

Reducing the problem to tracking the parity of negative counts, instead of actual products, is what keeps this both fast and safe from overflow.

---

## 6. Brute Force Solution

Check every possible subarray directly, multiplying its values together and keeping track of the longest one whose product turns out positive.

### Step by step algorithm

- For every start index, and every end index at or after it, take that subarray.
- Multiply all its values together.
- If the product is positive, compare its length against the best length found so far.

![](../images/maximum-length-of-subarray-with-positive-product/1786174074240-402715576.png)

*Brute force, check every possible subarray directly*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int getMaxLen(vector<int>& nums) {
    int n = (int)nums.size();
    int best = 0;
    for (int start = 0; start < n; start++) {
        long long product = 1;
        for (int end = start; end < n; end++) {
            product *= nums[end];          // can grow very large or overflow for long subarrays
            if (product > 0) {
                best = max(best, end - start + 1);
            }
        }
    }
    return best;
}

int main() {
    vector<int> nums = {1, -2, -3, 4};
    cout << getMaxLen(nums) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int getMaxLen(int[] nums) {
        int n = nums.length;
        int best = 0;
        for (int start = 0; start < n; start++) {
            long product = 1;
            for (int end = start; end < n; end++) {
                product *= nums[end];          // can grow very large or overflow for long subarrays
                if (product > 0) {
                    best = Math.max(best, end - start + 1);
                }
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.getMaxLen(new int[]{1, -2, -3, 4}));
    }
}
```

**python**

```python
def get_max_len(nums):
    n = len(nums)
    best = 0
    for start in range(n):
        product = 1
        for end in range(start, n):
            product *= nums[end]          # can grow very large for long subarrays
            if product > 0:
                best = max(best, end - start + 1)
    return best


if __name__ == "__main__":
    print(get_max_len([1, -2, -3, 4]))
```

### Why the code is written this way

- The product is built incrementally within the inner loop, so it always reflects exactly the current subarray being considered.
- Checking the sign of the product immediately after each multiplication catches every valid subarray ending at that position.

---

## 7. Analyze the Brute Force

This computes the actual product of every subarray, so its sign check is always correct, as long as the product does not overflow.

> **Note**
> 
> **Time:** O(n squared), for the two nested loops over every possible subarray.  
> **Space:** O(1) extra space, not counting the input.

**Limitation:** beyond being slow for large arrays, actually multiplying out long subarrays risks producing extremely large or overflowing numbers, even though only the sign of the result is ever needed.

---

## 8. Optimize the Solution

> 💡 **Why Tracking Sign Parity Replaces Actual Multiplication**
> 
> Why computing the actual product is unnecessary: only whether the count of negative numbers is even or odd decides the sign of a subarray's product, the magnitude never matters.  
>   
> What changes: track two running lengths together as the array is scanned once, the length of the current run ending here with a positive product, and the length of the current run ending here with a negative product, updating and swapping them based on whether the current value is positive, negative, or zero.

Start both running lengths at 0. For each value, if it is positive, increase the positive run length by one, and increase the negative run length by one only if it was already greater than 0. If the value is negative, swap the two run lengths, then increase the new positive run length by one, and increase the new negative run length by one only if it was already greater than 0. If the value is 0, reset both run lengths to 0. Track the best positive run length seen at every step.

---

## 9. Optimized Solution

Each value only changes the two running lengths in one of three simple ways, extend, swap and extend, or reset, depending on its sign.

### Dry run for nums equal to 1, minus 2, minus 3, 4

| Value | Positive Run Length | Negative Run Length | Best So Far |
|---|---|---|---|
| 1 | 1 | 0 | 1 |
| -2 | 0 | 2 | 1 |
| -3 | 3 | 0 | 3 |
| 4 | 4 | 0 | 4 |

![](../images/maximum-length-of-subarray-with-positive-product/1786174074929-412986897.png)

*Dry run, a zero flips the meaning of negative and positive run lengths*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int getMaxLen(vector<int>& nums) {
    int positiveLen = 0, negativeLen = 0;
    int best = 0;
    for (int val : nums) {
        if (val == 0) {
            positiveLen = 0;
            negativeLen = 0;                   // a zero breaks any running product completely
        } else if (val > 0) {
            positiveLen++;
            negativeLen = (negativeLen > 0) ? negativeLen + 1 : 0;
        } else {
            int newPositiveLen = (negativeLen > 0) ? negativeLen + 1 : 0;
            int newNegativeLen = positiveLen + 1;
            positiveLen = newPositiveLen;      // roles swap because multiplying by a negative flips the sign
            negativeLen = newNegativeLen;
        }
        best = max(best, positiveLen);
    }
    return best;
}

int main() {
    vector<int> nums = {1, -2, -3, 4};
    cout << getMaxLen(nums) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int getMaxLen(int[] nums) {
        int positiveLen = 0, negativeLen = 0;
        int best = 0;
        for (int val : nums) {
            if (val == 0) {
                positiveLen = 0;
                negativeLen = 0;                    // a zero breaks any running product completely
            } else if (val > 0) {
                positiveLen++;
                negativeLen = (negativeLen > 0) ? negativeLen + 1 : 0;
            } else {
                int newPositiveLen = (negativeLen > 0) ? negativeLen + 1 : 0;
                int newNegativeLen = positiveLen + 1;
                positiveLen = newPositiveLen;       // roles swap because multiplying by a negative flips the sign
                negativeLen = newNegativeLen;
            }
            best = Math.max(best, positiveLen);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.getMaxLen(new int[]{1, -2, -3, 4}));
    }
}
```

**python**

```python
def get_max_len(nums):
    positive_len = 0
    negative_len = 0
    best = 0
    for val in nums:
        if val == 0:
            positive_len = 0
            negative_len = 0                  # a zero breaks any running product completely
        elif val > 0:
            positive_len += 1
            negative_len = negative_len + 1 if negative_len > 0 else 0
        else:
            new_positive_len = negative_len + 1 if negative_len > 0 else 0
            new_negative_len = positive_len + 1
            positive_len = new_positive_len   # roles swap because multiplying by a negative flips the sign
            negative_len = new_negative_len
        best = max(best, positive_len)
    return best


if __name__ == "__main__":
    print(get_max_len([1, -2, -3, 4]))
```

### Why This Works

The positive run length always represents a stretch whose product is genuinely positive, and the negative run length always represents a stretch whose product is genuinely negative, both counted from the most recent point the run was broken by a zero. Multiplying by another negative value flips a negative product to positive and a positive product to negative, which is exactly why the two run lengths swap roles when a negative value is seen.

> **Note**
> 
> **Time:** O(n), a single pass updating the two running lengths together.  
> **Space:** O(1), only a few counters are used, no actual product is ever computed.

---

## 10. Complexity Comparison

![](../images/maximum-length-of-subarray-with-positive-product/1786174075624-663712460.png)

*One combined pass replaces many repeated subarray product checks*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every subarray, compute actual product | O(n squared) | O(1) | Correct but slow, and risks overflow on long subarrays. |
| Track positive and negative run lengths | O(n) | O(1) | This is the expected solution, safe from overflow and fast. |

---

## 11. Key Takeaways

This problem is a good demonstration of replacing an expensive numeric computation, an actual product, with a much simpler property, the parity of negative counts, that captures everything actually needed.

### Common Mistakes

- Computing the real product and comparing it to zero, which risks overflow on longer subarrays with many values.
- Forgetting to reset both running lengths to 0 the moment a 0 is encountered in the array.
- Mixing up which running length should extend versus swap when the current value is negative.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Array containing a 0 | Both running lengths reset there, effectively splitting the array into independent parts. |
| All positive values | The positive run length simply grows with every value, matching the whole array length. |
| A single negative value with nothing else | The positive run length stays 0, the negative run length becomes 1, so the answer is 0. |

### Interview Tips

Point out early that only the sign of the product matters, never its actual value, since this is the insight that removes any risk of overflow and turns the problem into simple counting.

> **Note**
> 
> If the interviewer asks **"why do the two run lengths swap instead of just resetting on a negative value"**, think: a negative value does not destroy the existing run, it flips its sign, so a run that was negative becomes positive and vice versa, which is exactly what swapping captures.

### Interview Follow-up Questions

- How would you also return the actual longest subarray, not just its length?
- How would this change if the goal were a negative product instead of a positive one?
- What changes if the array could be a live stream of values instead of a fixed array?

### Pattern Connections

- Maximum Product Subarray, which tracks a similar pair of running maximum and minimum products to handle sign flips from negative values.
- Any problem where a running property depends only on parity or a small state, rather than the full computed value, which usually points toward a fast single pass solution.

> **Note**
> 
> Brute force: O(n squared) time, O(1) space, with a real overflow risk. Optimized: O(n) time, O(1) space, safe from overflow.

---

## 12. Final Summary

- **Pattern:** dynamic programming with two running run lengths, tracking positive and negative product runs together.
- **Core Idea:** only the parity of the negative value count decides the sign of a subarray's product, so tracking run lengths avoids ever computing the actual product.
- **Time:** O(n squared) for the brute force, O(n) for the optimized version.
- **Space:** O(1) for both solutions.
- **Most Important Observation:** a negative value swaps the roles of the positive and negative run lengths, it does not simply reset them.
- **Interview Difficulty:** medium, the swap on a negative value is the detail most likely to be implemented incorrectly at first.
- **One line memory trick:** positive value extends both runs, negative value swaps them, zero resets both to zero.

---

# Practice in the code editor

## Problem

Given an array of integers nums, find the maximum length of a subarray where the product of all its elements is positive.

A subarray of an array is a consecutive sequence of zero or more values taken out of that array.

Return the maximum length of a subarray with positive product.

The product is positive exactly when the subarray contains no 0 and an even number of negative values. A subarray that contains a 0 has product 0, which is not positive. If no subarray has a positive product (for example, when every non-zero value is a lone negative between zeros), the answer is 0.

Input format: The first line contains the integer n. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the maximum length.

## Examples

**Example 1**

```
Input:  nums = [1,-2,-3,4]
Output: 4
```

The array nums already has a positive product of 24.
**Example 2**

```
Input:  nums = [0,1,-2,-3,-4]
Output: 3
```

The longest subarray with positive product is [1,-2,-3] which has a product of 6. Notice that we cannot include 0 in the subarray since that will make the product 0 which is not positive.
**Example 3**

```
Input:  nums = [-1,-2,-3,0,1]
Output: 2
```

The longest subarray with positive product is [-1,-2] or [-2,-3].

## Constraints

- `1 <= nums.length <= 10^5`
- `-10^9 <= nums[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Zeros split the array into independent pieces.

</details>

<details><summary>Hint 2</summary>

Track the longest positive-product and negative-product lengths ending at each index.

</details>

<details><summary>Hint 3</summary>

A negative number swaps the two lengths.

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
1 -2 -3 4
```

Expected output:

```
4
```

