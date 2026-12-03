# Maximum Product Subarray

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: arrays · Category: Arrays

> Brute force to optimized: checking every subarray directly versus tracking a running max and min together.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-product-subarray  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-product-subarray

## 1. Problem Statement

**Problem Summary:** Given an array nums of integers, find a contiguous subarray whose product is the largest among all possible contiguous subarrays, and return that largest product.

![](../images/maximum-product-subarray/1784798470285-740549968.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the largest product achievable by any contiguous subarray of nums. |
| Input | nums, an array of integers of size n, which may include negative numbers and zeros. |
| Output | A single integer, the maximum product over all contiguous subarrays. |
| Constraints | 1 <= nums.length <= 20000, values can be negative, zero, or positive, the answer fits in a 32 bit integer. |
| Requirements | A subarray must be contiguous; the subarray can be a single element, so the answer is never undefined. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A Kadane style single pass, but tracking both a running maximum and a running minimum ending at each position. |
| Difficulty | Intermediate |
| Tags | Arrays |
| Interview Focus | Recognizing that a negative number can flip the smallest running product into the largest one, so the running minimum must be tracked alongside the running maximum. |

---

## 3. Understand the Problem

Given an array **nums** of integers, find a contiguous subarray whose product is the largest among all possible contiguous subarrays, and return that largest product.

> **Analogy: A Chain of Multipliers That Can Flip Sign**
> 
> Like a chain of gain and loss multipliers where a negative multiplier does not just reduce the total, it flips whatever has been building up from a loss into a gain, or from a gain into a loss, which means the best chain so far is not always the one that looks best right now.

![](../images/maximum-product-subarray/1784664264179-211057562.png)

*Find the contiguous subarray whose product is the largest possible*

---

## 4. Understand with Examples

### Example: nums = [2, 3, -2, 4]

| Step | Result | Why |
|---|---|---|
| Subarray [2, 3] | product is 6 | both values are positive, so multiplying them directly grows the product |
| Including -2 or 4 individually does not beat it | 6 remains the best | the negative value would need a second negative to its right to flip back positive, and none follows it here |
| Answer | 6 | no other contiguous subarray reaches a higher product |

### Example: nums = [-2, 0, -1]

| Step | Result | Why |
|---|---|---|
| Every subarray either includes the 0 or a single negative value | no positive product is reachable | a lone negative number or any subarray touching 0 cannot exceed 0 |
| Answer | 0 | the subarray containing just the 0 gives the largest possible product |

### Edge case: nums = [-2, 3, -4]

Taking the whole array multiplies two negative numbers together, flipping the sign back to positive: -2 times 3 times -4 equals **24**, larger than any shorter subarray.

---

## 5. How Should We Think?

It is worth asking why a technique that tracks just one running value, the way it does for a running sum or a running minimum price, is not enough here.

> 💡 **How Should We Think?**
> 
> Observation 1: Best Time to Buy and Sell Stock showed the power of tracking a single running extreme value in one pass, there a running minimum, to avoid rescanning the array.  
>   
> Observation 2: A first instinct might be to track only a running maximum product ending at each position, the way a running sum based approach would. But multiplying by a negative number does not just shrink a running value, it can flip its sign entirely.  
>   
> Observation 3: That means the most negative running product ending at a position is just as dangerous, or valuable, as the most positive one, since multiplying it by another negative number can vault it straight to the new best.  
>   
> Observation 4: Tracking both a running maximum and a running minimum ending at each position, and swapping the two before extending them whenever the current number is negative, correctly captures both possibilities in a single pass, confirmed by tracing nums equal to [2, 3, -2, 4] through to its correct answer, 6.

Recognizing that multiplication by a negative number can flip which running value is "best" is what motivates tracking a running minimum alongside the running maximum, rather than just one running value.

---

## 6. Brute Force Solution

Check every possible contiguous subarray, computing its product directly, and keep track of the largest product found.

### Step by step algorithm

- For every starting index i, start a running product at 1.
- Extend the subarray one element at a time to every ending index j, multiplying the running product by nums[j].
- Keep the largest product seen across every subarray.

**python**

```python
def max_product(nums):
    best = nums[0]
    n = len(nums)
    for i in range(n):                                      # every possible starting index
        product = 1
        for j in range(i, n):                                 # extend the subarray one step at a time
            product *= nums[j]
            best = max(best, product)
    return best


if __name__ == "__main__":
    nums = [2, 3, -2, 4]
    print(max_product(nums))
```

**java**

```java
public class Main {
    int maxProduct(int[] nums) {
        int best = nums[0];
        int n = nums.length;
        for (int i = 0; i < n; i++) {                             // every possible starting index
            long product = 1;
            for (int j = i; j < n; j++) {                           // extend the subarray one step at a time
                product *= nums[j];
                best = Math.max(best, (int) product);
            }
        }
        return best;
    }

    public static void main(String[] args) {
        int[] nums = {2, 3, -2, 4};
        Main solution = new Main();
        System.out.println(solution.maxProduct(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxProduct(vector<int>& nums) {
    int best = nums[0];
    int n = (int)nums.size();
    for (int i = 0; i < n; i++) {                              // every possible starting index
        long long product = 1;
        for (int j = i; j < n; j++) {                            // extend the subarray one step at a time
            product *= nums[j];
            best = max(best, (int)product);
        }
    }
    return best;
}

int main() {
    vector<int> nums = {2, 3, -2, 4};
    cout << maxProduct(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- Every possible starting index is tried, and for each one, the subarray is extended one element at a time, recomputing the product as it grows.
- A long running product is used in the Java and C++ versions to avoid overflow while accumulating, only narrowed to a 32 bit int when comparing against best.
- This approach checks every subarray directly, so it correctly handles sign flips, but it does not yet expose any structure to solve the problem faster.

---

## 7. Analyze the Brute Force

Every contiguous subarray is directly checked, so the true maximum product is guaranteed to be found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), for every pair of start and end indices.  
> **Space:** O(1), no extra data structure is used.

**Limitation:** this does not use any structure to avoid recomputation, and does not yet expose the actual difficulty of this problem, which is handling negative numbers whose product with another negative number can suddenly become the new best.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: recomputing the product from scratch for every start and end index pair repeats almost all of the same multiplications many times over.  
>   
> What a single running maximum, Kadane style, would normally fix: extend a running best product ending at the current position instead of recomputing from every start index.  
>   
> Why a running maximum alone is not sufficient here: a negative current number multiplied against a very negative running minimum can produce a large positive product, one a running maximum alone would never have kept around.  
>   
> The core idea: track both a running maximum and a running minimum ending at the current position, swap the two whenever the current number is negative, and then extend each with the current value, or restart at the current value if that is larger.

Walk through the array once, but keep track of two running values ending at the current position, not just one: the maximum product so far, and the minimum product so far. A negative current number can turn the smallest running product (likely negative) into the largest one, and vice versa, so both must be tracked and possibly swapped before extending them with the current value.

---

## 9. Optimized Solution

Track both a running maximum and a running minimum product ending at each position, since a negative number can flip which one becomes the new best.

### Dry run for nums = [2, 3, -2, 4]

| Value | Swap first? | Max ending here | Min ending here | Best overall |
|---|---|---|---|---|
| 2 (start) | no | 2 | 2 | 2 |
| 3 | no | max(3, 2 times 3) = 6 | min(3, 2 times 3) = 3 | max(2, 6) = 6 |
| -2 | yes, swap 6 and 3 first | max(-2, 3 times -2 = -6) = -2 | min(-2, 6 times -2 = -12) = -12 | max(6, -2) = 6 |
| 4 | no | max(4, -2 times 4 = -8) = 4 | min(4, -12 times 4 = -48) = -48 | max(6, 4) = 6 |

![](../images/maximum-product-subarray/1784664265722-796592830.png)

*Optimized: track both a running max and a running min, since a negative flips them*

**python**

```python
def max_product(nums):
    max_ending = nums[0]
    min_ending = nums[0]
    best = nums[0]
    for num in nums[1:]:
        if num < 0:
            max_ending, min_ending = min_ending, max_ending           # a negative number swaps which is which
        max_ending = max(num, max_ending * num)
        min_ending = min(num, min_ending * num)
        best = max(best, max_ending)
    return best


if __name__ == "__main__":
    nums = [2, 3, -2, 4]
    print(max_product(nums))
```

**java**

```java
public class Main {
    int maxProduct(int[] nums) {
        int maxEnding = nums[0];
        int minEnding = nums[0];
        int best = nums[0];
        for (int i = 1; i < nums.length; i++) {
            int num = nums[i];
            if (num < 0) {
                int temp = maxEnding;
                maxEnding = minEnding;                                     // a negative number swaps which is which
                minEnding = temp;
            }
            maxEnding = Math.max(num, maxEnding * num);
            minEnding = Math.min(num, minEnding * num);
            best = Math.max(best, maxEnding);
        }
        return best;
    }

    public static void main(String[] args) {
        int[] nums = {2, 3, -2, 4};
        Main solution = new Main();
        System.out.println(solution.maxProduct(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxProduct(vector<int>& nums) {
    int maxEnding = nums[0];
    int minEnding = nums[0];
    int best = nums[0];
    for (int i = 1; i < (int)nums.size(); i++) {
        int num = nums[i];
        if (num < 0) {
            swap(maxEnding, minEnding);                                   // a negative number swaps which is which
        }
        maxEnding = max(num, maxEnding * num);
        minEnding = min(num, minEnding * num);
        best = max(best, maxEnding);
    }
    return best;
}

int main() {
    vector<int> nums = {2, 3, -2, 4};
    cout << maxProduct(nums) << endl;
    return 0;
}
```

### Why This Works

This works because swapping the running maximum and minimum before applying a negative number correctly anticipates the sign flip: the previous running minimum, likely a large negative number, becomes the candidate for the new maximum once multiplied by another negative, and the previous running maximum becomes the candidate for the new minimum.

| Case | What Happens | Result |
|---|---|---|
| The current number is negative | The running maximum and minimum are swapped before extending | A large negative running minimum correctly becomes eligible to produce the new largest product |
| The running product ending here would be smaller than the current number alone | The max or min restarts at the current number instead of extending | A fresh subarray starting here is correctly considered, exactly like Kadane's restart step for sums |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant work per element.  
> **Space:** O(1), only a few running values are kept.

---

## 10. Complexity Comparison

| Solution | Time | Space | Handles Sign Flips | Interview Recommendation |
|---|---|---|---|---|
| Brute force (every subarray directly) | O(n squared) | O(1) | Yes, by definition, but far too slow | Correct, but does not scale and hides the real insight. |
| Optimized (running max and min together) | O(n) | O(1) | Yes, via the swap before extending on a negative number | The expected answer, the standard variant of Kadane for products. |

---

## 11. Key Takeaways

This is a variant of the running maximum subarray pattern, but the twist of tracking a running minimum alongside the running maximum, purely to handle the sign flipping behavior of negative numbers, is the key insight that separates this from a plain Kadane style sum problem.

### Common Mistakes

- Tracking only a running maximum, the way sum based subarray problems do, which silently produces wrong answers whenever two negative numbers should combine into a large positive product.
- Forgetting to swap the running maximum and minimum before extending them when the current number is negative.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single zero anywhere in the array | Resets both running values back to the current element, effectively splitting the array into independent segments. |
| An array with an odd number of negative numbers overall | The best product may need to exclude one negative number from either end to keep the sign positive. |

### Interview Tips

Walk through a small example with two negative numbers out loud, showing explicitly how the running minimum becomes the new running maximum, since this is the detail interviewers most want to see reasoned through.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"why not just track a running maximum like for sums"**, think: a negative number can flip a very negative running minimum into the new largest product.  
> If the interviewer says **"what happens with a zero in the array"**, think: both running values reset to the current element, splitting the array into independent segments.  
> If the interviewer says **"can you do this without extra arrays"**, think: only three running variables, max ending here, min ending here, and best overall, are ever needed.

### Interview Follow-up Questions

- Why is a running minimum needed here but not in a sum based maximum subarray problem?
- How would you also return the actual subarray, not just its product?
- What happens to this approach if the array can contain very large numbers that risk overflow?
- How would you adapt this to find the maximum product subarray in a circular array?
- How would you count how many subarrays achieve the maximum product, not just find its value?

### Pattern Connections

- Best Time to Buy and Sell Stock, whose single running extreme value in one pass is the simpler ancestor of tracking two running extremes here.
- Kadane's algorithm for maximum subarray sum, whose single running maximum and restart logic is directly extended here with a paired running minimum.
- Any problem where an operation can flip sign or reverse an ordering (multiplication by a negative, for instance), where tracking both extremes together, not just one, is often required.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** a Kadane style single pass, but tracking both a running maximum and a running minimum ending at each position.
- **Core Idea:** a negative number can flip the most negative running product into the largest one, so swapping the running maximum and minimum before extending them on a negative number correctly captures every possible sign flip in a single pass.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(1) for both approaches.
- **Most Important Observation:** multiplication, unlike addition, can flip sign, so the smallest running value matters just as much as the largest one.
- **Interview Difficulty:** stating the single running maximum idea is easy; recognizing and correctly handling the sign flip with a paired running minimum is what shows real depth.
- **One line memory trick:** track the max and the min together, and swap them whenever a negative number shows up.

---

# Practice in the code editor

## Problem

Given an integer array nums, find a subarray that has the largest product, and return the product.

The test cases are generated so that the answer will fit in a 32-bit integer.

A subarray is a contiguous non-empty sequence of elements within an array. A negative value flips the sign of a product, so two negatives can combine into a large positive product, and a 0 makes every product that spans it equal to 0. The subarray must be non-empty, so for an array like [-2] the answer is -2.

Input format: The first line contains the integer n. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the largest product of a subarray.

## Examples

**Example 1**

```
Input:  nums = [2,3,-2,4]
Output: 6
```

[2,3] has the largest product 6.
**Example 2**

```
Input:  nums = [-2,0,-1]
Output: 0
```

The result cannot be 2, because [-2,-1] is not a subarray. The best product is 0, from the subarray [0].
**Example 3**

```
Input:  nums = [-2,3,-4]
Output: 24
```

The whole array has two negatives, so its product (-2) * 3 * (-4) = 24 is positive and the largest.

## Constraints

- `1 <= nums.length <= 2 * 10^4`
- `-10 <= nums[i] <= 10`
- `The product of any subarray of nums is guaranteed to fit in a 32-bit integer`

## Hints

<details><summary>Hint 1</summary>

Unlike a maximum SUM subarray, a single negative number can flip a very negative running product into a very positive one, so tracking only a running maximum is not enough.

</details>

<details><summary>Hint 2</summary>

At every position, track both a running maximum product and a running minimum product ending there, since the minimum (likely very negative) could become the new maximum after multiplying by another negative number.

</details>

<details><summary>Hint 3</summary>

At each step, the new maximum and minimum are computed by considering three candidates: the current element alone, the previous maximum times the current element, and the previous minimum times the current element.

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
    // Print the largest product achievable by any contiguous subarray of nums.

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
        // Print the largest product achievable by any contiguous subarray of nums.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the largest product achievable by any contiguous subarray of nums.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the largest product achievable by any contiguous subarray of nums.

```

## Sample test cases

**Test 1**

Input:

```
4
2 3 -2 4
```

Expected output:

```
6
```
**Test 2**

Input:

```
3
-2 0 -1
```

Expected output:

```
0
```

