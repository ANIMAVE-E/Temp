# Product of Array Except Self

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: arrays, prefix-sum · Category: Arrays

> Brute force to optimized: recomputing the product per position versus prefix and suffix arrays versus reusing the output array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/product-of-array-except-self  
Code editor: https://algorithmxlr8.io/solve-dsa/product-of-array-except-self

## 1. Problem Statement

**Problem Summary:** Given an array nums, return an array answer where answer[i] equals the product of every element in nums except nums[i]. This must be solved without using the division operator, and ideally in O(n) time.

![](../images/product-of-array-except-self/1784797945954-896804213.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return answer[i] as the product of every value in nums except nums[i], without division. |
| Input | nums, an array of integers of size n, n at least 2. |
| Output | answer, an array of size n. |
| Constraints | 2 <= nums.length <= 100000, the product of any prefix or suffix fits in a 32 bit integer, division is not allowed. |
| Requirements | The answer array itself is required output space, so any extra space beyond it is what counts toward the space complexity of a solution. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prefix and suffix products, later folded into the output array itself as scratch space. |
| Difficulty | Intermediate |
| Tags | Arrays, Prefix Sum |
| Interview Focus | Recognizing that the forbidden division operator is a hint to precompute prefix and suffix products instead, and that an already-required output array can double as extra scratch space. |

---

## 3. Understand the Problem

Given an array **nums**, return an array **answer** where answer[i] equals the product of every element in nums except nums[i]. This must be solved without using the division operator, and ideally in O(n) time.

> **Analogy: Everyone's Contribution Except Their Own**
> 
> Imagine splitting a group photo credit where each person's number represents how much they contributed, and each person wants to know the combined contribution of everyone else in the room, excluding themselves.

![](../images/product-of-array-except-self/1784664065843-49726699.png)

*Each output position needs the product of every other value, without dividing*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3, 4]

| Position | Product of every other value | Why |
|---|---|---|
| index 0 | 2 times 3 times 4 equals 24 | every value except nums[0] is multiplied in |
| index 1 | 1 times 3 times 4 equals 12 | every value except nums[1] is multiplied in |
| index 2 | 1 times 2 times 4 equals 8 | every value except nums[2] is multiplied in |
| index 3 | 1 times 2 times 3 equals 6 | every value except nums[3] is multiplied in |

### Example: nums = [-1, 1, 0, -3, 3]

| Step | Result | Why |
|---|---|---|
| Only index 2, value 0, is excluded from the single zero factor | every position except index 2 includes the 0 | multiplying anything by 0 gives 0 |
| Answer | [0, 0, 9, 0, 0] | index 2 skips the zero, leaving -1 times 1 times -3 times 3 equals 9 |

### Edge case: nums = [1, 2]

With just two elements, each output position is simply the other single value, giving **[2, 1]**.

---

## 5. How Should We Think?

The instruction "without division" is not an arbitrary restriction, it is a strong hint about which technique the problem wants.

> 💡 **How Should We Think?**
> 
> Observation 1: The obvious shortcut, total product divided by nums[i], is explicitly banned, and would also break the moment any value is 0, since division by zero is undefined.  
>   
> Observation 2: Best Time to Buy and Sell Stock already showed the power of a single running value swept across the array (a running minimum), rather than rescanning from scratch for every position.  
>   
> Observation 3: Here, that idea splits into two separate running products, everything strictly to the left of a position, and everything strictly to the right of it. Precomputing both in one pass each, then multiplying them together, replaces the O(n squared) rescanning entirely.  
>   
> Observation 4: Since the problem already requires an output array of size n, that same array can be reused as the prefix products storage, and the suffix side can shrink down to a single running variable swept from right to left, exactly the same "one running value, one pass" instinct as the stock problem, just applied twice.

Treating "no division allowed" as a signal to precompute left and right products, rather than as a mere inconvenience, is what leads directly to the prefix and suffix product pattern.

---

## 6. Brute Force Solution

For every position, multiply together every other value by scanning the rest of the array.

### Step by step algorithm

- For every index i, start a running product at 1.
- Multiply in every value at index j not equal to i.
- Store that running product as answer[i].

**python**

```python
def product_except_self(nums):
    n = len(nums)
    answer = [1] * n
    for i in range(n):                                      # for every output position
        product = 1
        for j in range(n):                                    # multiply in every other value
            if j != i:
                product *= nums[j]
        answer[i] = product
    return answer


if __name__ == "__main__":
    nums = [1, 2, 3, 4]
    print(product_except_self(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int[] productExceptSelf(int[] nums) {
        int n = nums.length;
        int[] answer = new int[n];
        for (int i = 0; i < n; i++) {                             // for every output position
            long product = 1;
            for (int j = 0; j < n; j++) {                           // multiply in every other value
                if (j != i) product *= nums[j];
            }
            answer[i] = (int) product;
        }
        return answer;
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3, 4};
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.productExceptSelf(nums)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> productExceptSelf(vector<int>& nums) {
    int n = (int)nums.size();
    vector<int> answer(n);
    for (int i = 0; i < n; i++) {                              // for every output position
        long long product = 1;
        for (int j = 0; j < n; j++) {                            // multiply in every other value
            if (j != i) product *= nums[j];
        }
        answer[i] = (int)product;
    }
    return answer;
}

int main() {
    vector<int> nums = {1, 2, 3, 4};
    vector<int> result = productExceptSelf(nums);
    for (int val : result) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Every output position rescans the entire array, deliberately skipping only its own index, so no product is ever reused between positions.
- A long running product is used in the Java and C++ versions to avoid overflow while accumulating, only narrowed to a 32 bit int at the very end.
- The result is correct and never touches division, but recomputes overlapping work at every single position.

---

## 7. Analyze the Brute Force

Every position correctly multiplies together every value except its own, so the result is correct and never uses division.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), an inner scan of the whole array for every output position.  
> **Space:** O(1) extra, not counting the output array.

**Limitation:** the product to the left of a position and the product to the right of it are each recomputed from scratch for every single output position, when they could instead be built up once and reused.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: the product to the left of a position and the product to the right of it are each rebuilt from nothing at every position, even though most of that work is shared between neighboring positions.  
>   
> What a prefix and suffix pass fixes directly: build a prefix products array where prefix[i] holds the product of everything before i, and a suffix products array where suffix[i] holds the product of everything after i, each in a single left to right or right to left pass.  
>   
> Can the suffix array itself be avoided: yes, once the output array already holds the prefix products, the suffix side only ever needs a single running value swept backward, not a whole second array.  
>   
> The core idea: answer[i] is exactly prefix[i] times suffix[i], so precomputing each side once, in one pass apiece, replaces the O(n squared) rescanning with two O(n) passes.

The product except self at position i is exactly the product of everything to its left multiplied by the product of everything to its right. Both of those can be precomputed in a single pass each: a prefix products array where prefix[i] holds the product of everything before i, and a suffix products array where suffix[i] holds the product of everything after i. Multiplying the two together at each position gives the answer directly.

---

## 9. Optimized Solution

Build a prefix product array and a suffix product array, then multiply them position by position.

### Dry run for nums = [1, 2, 3, 4]

| Index | Prefix product (everything before) | Suffix product (everything after) | Answer |
|---|---|---|---|
| 0 | 1 (nothing before) | 2 times 3 times 4 equals 24 | 1 times 24 equals 24 |
| 1 | 1 | 3 times 4 equals 12 | 1 times 12 equals 12 |
| 2 | 1 times 2 equals 2 | 4 | 2 times 4 equals 8 |
| 3 | 1 times 2 times 3 equals 6 | 1 (nothing after) | 6 times 1 equals 6 |

![](../images/product-of-array-except-self/1784664067810-116234799.png)

*Optimized: multiply a prefix products array with a suffix products array*

**python**

```python
def product_except_self(nums):
    n = len(nums)
    prefix = [1] * n
    suffix = [1] * n
    for i in range(1, n):
        prefix[i] = prefix[i - 1] * nums[i - 1]                # product of everything before i
    for i in range(n - 2, -1, -1):
        suffix[i] = suffix[i + 1] * nums[i + 1]                 # product of everything after i
    return [prefix[i] * suffix[i] for i in range(n)]


if __name__ == "__main__":
    nums = [1, 2, 3, 4]
    print(product_except_self(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int[] productExceptSelf(int[] nums) {
        int n = nums.length;
        int[] prefix = new int[n];
        int[] suffix = new int[n];
        Arrays.fill(prefix, 1);
        Arrays.fill(suffix, 1);
        for (int i = 1; i < n; i++) {
            prefix[i] = prefix[i - 1] * nums[i - 1];                   // product of everything before i
        }
        for (int i = n - 2; i >= 0; i--) {
            suffix[i] = suffix[i + 1] * nums[i + 1];                    // product of everything after i
        }
        int[] answer = new int[n];
        for (int i = 0; i < n; i++) answer[i] = prefix[i] * suffix[i];
        return answer;
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3, 4};
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.productExceptSelf(nums)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> productExceptSelf(vector<int>& nums) {
    int n = (int)nums.size();
    vector<int> prefix(n, 1), suffix(n, 1);
    for (int i = 1; i < n; i++) {
        prefix[i] = prefix[i - 1] * nums[i - 1];                    // product of everything before i
    }
    for (int i = n - 2; i >= 0; i--) {
        suffix[i] = suffix[i + 1] * nums[i + 1];                     // product of everything after i
    }
    vector<int> answer(n);
    for (int i = 0; i < n; i++) answer[i] = prefix[i] * suffix[i];
    return answer;
}

int main() {
    vector<int> nums = {1, 2, 3, 4};
    vector<int> result = productExceptSelf(nums);
    for (int val : result) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Why This Works

This works because every value in nums lies either strictly to the left or strictly to the right of any given position, never both, so multiplying the complete left side product by the complete right side product accounts for every other value exactly once, with no overlap and no omission.

| Case | What Happens | Result |
|---|---|---|
| Building the prefix array left to right | Each prefix[i] is the previous prefix times the value just passed | prefix[i] ends up holding the product of every value strictly before i |
| Building the suffix array right to left | Each suffix[i] is the previous suffix times the value just passed | suffix[i] ends up holding the product of every value strictly after i |
| Combining prefix[i] times suffix[i] | Every value except nums[i] itself is included exactly once | answer[i] is correct for every position, including where nums[i] is 0 |

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to build each array plus one pass to combine them.  
> **Space:** O(n), for the prefix and suffix arrays, on top of the O(n) output array.

---

## 10. Further Optimization: Reusing the Output Array

The suffix array does not need to exist as its own separate array. The output array can first be filled with prefix products directly, and then a second pass from the right, keeping just a single running suffix product variable instead of a whole array, can multiply that running value into each position as it goes. This drops the extra space down to a single variable, beyond the output array the problem already requires.

### Dry run for nums = [1, 2, 3, 4]

| Step | Output array state | Running suffix product |
|---|---|---|
| Fill with prefix products | [1, 1, 2, 6] | not started yet |
| Multiply index 3 by running suffix, starts at 1 | [1, 1, 2, 6] | 1, then becomes 1 times 4 equals 4 |
| Multiply index 2 by running suffix, 4 | [1, 1, 8, 6] | becomes 4 times 3 equals 12 |
| Multiply index 1 by running suffix, 12 | [1, 12, 8, 6] | becomes 12 times 2 equals 24 |
| Multiply index 0 by running suffix, 24 | [24, 12, 8, 6] | done |

![](../images/product-of-array-except-self/1784664069357-449515746.png)

*Further optimization: fill prefix products in place, then sweep a single running suffix variable*

**python**

```python
def product_except_self(nums):
    n = len(nums)
    answer = [1] * n
    for i in range(1, n):
        answer[i] = answer[i - 1] * nums[i - 1]                 # answer[i] holds the prefix product so far
    running_suffix = 1
    for i in range(n - 1, -1, -1):
        answer[i] *= running_suffix                              # bring in the suffix product for this position
        running_suffix *= nums[i]
    return answer


if __name__ == "__main__":
    nums = [1, 2, 3, 4]
    print(product_except_self(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int[] productExceptSelf(int[] nums) {
        int n = nums.length;
        int[] answer = new int[n];
        answer[0] = 1;
        for (int i = 1; i < n; i++) {
            answer[i] = answer[i - 1] * nums[i - 1];                    // answer[i] holds the prefix product so far
        }
        int runningSuffix = 1;
        for (int i = n - 1; i >= 0; i--) {
            answer[i] *= runningSuffix;                                  // bring in the suffix product for this position
            runningSuffix *= nums[i];
        }
        return answer;
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3, 4};
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.productExceptSelf(nums)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> productExceptSelf(vector<int>& nums) {
    int n = (int)nums.size();
    vector<int> answer(n, 1);
    for (int i = 1; i < n; i++) {
        answer[i] = answer[i - 1] * nums[i - 1];                     // answer[i] holds the prefix product so far
    }
    int runningSuffix = 1;
    for (int i = n - 1; i >= 0; i--) {
        answer[i] *= runningSuffix;                                   // bring in the suffix product for this position
        runningSuffix *= nums[i];
    }
    return answer;
}

int main() {
    vector<int> nums = {1, 2, 3, 4};
    vector<int> result = productExceptSelf(nums);
    for (int val : result) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Code walkthrough

- The first left to right pass fills the output array with prefix products directly, exactly as the standalone prefix array did before.
- The second right to left pass multiplies each position by a single running suffix product, then updates that running value with the current element, never needing a whole second array.
- By the end, every position holds prefix[i] times suffix[i], identical to the two array version, but using only one extra variable beyond the required output array.

> **Time and Space Complexity**
> 
> **Time:** O(n), the same two passes.  
> **Space:** O(1) extra, beyond the output array the problem already requires.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (rescan for every position) | O(n squared) | O(1) extra | Preserves index order by construction | Correct, but recomputes shared work at every single position. |
| Optimized (separate prefix and suffix arrays) | O(n) | O(n) extra | Preserves index order by construction | A clear, easy to explain O(n) solution. |
| Further optimized (output array reused as prefix storage) | O(n) | O(1) extra beyond the output | Preserves index order by construction | The strongest answer, reusing required output space as scratch space. |

---

## 12. Key Takeaways

This problem is the classic introduction to the prefix and suffix product pattern, and its further round shows how the output array itself can double as scratch space, a trick worth watching for whenever a problem already requires an output array of the same size as the input.

### Common Mistakes

- Reaching for division, total product divided by nums[i], which the problem explicitly forbids, and which also breaks whenever any element is zero.
- Forgetting to handle zeros carefully, though the prefix and suffix approach naturally produces the correct 0 results without any special casing.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Exactly one zero in the array | Every position except that zero's own position becomes 0. |
| Two or more zeros in the array | Every single output position becomes 0. |

### Interview Tips

Mention the division based approach first to show awareness of it, then explain clearly why it is disallowed (division by zero, and the constraint itself forbids it) before moving to the prefix and suffix product approach.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this without any extra array"**, think: fill the output array with prefix products, then sweep a single running suffix variable from the right.  
> If the interviewer says **"what if the array contains a zero"**, think: the prefix and suffix approach already handles it correctly, with no special casing needed.  
> If the interviewer says **"why can't you just divide"**, think: division is explicitly forbidden and breaks entirely whenever any value is 0.

### Interview Follow-up Questions

- Why does multiplying prefix[i] by suffix[i] correctly exclude only nums[i] itself?
- How would using a running suffix variable instead of a suffix array change the space complexity?
- How would you adapt this approach to a running sum instead of a running product?
- What would you change if you additionally needed to know how many zeros appear in the array?
- How would you solve this if the array were streamed and you could not revisit earlier elements?

### Pattern Connections

- Best Time to Buy and Sell Stock, whose single running minimum swept in one pass is the same instinct behind sweeping a single running suffix product here.
- Prefix sum problems throughout this sheet, which apply the identical precompute once, reuse many times idea to sums instead of products.
- Any problem that already requires an output array of the same size as the input, where that output array can double as scratch space instead of allocating a new one.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) extra space. Optimized: O(n) time, O(n) extra space. Further optimized: O(n) time, O(1) extra space beyond the output array.

---

## 13. Final Summary

- **Pattern:** prefix and suffix products, later folded into the output array itself as scratch space.
- **Core Idea:** answer[i] is exactly the product of everything strictly before i multiplied by everything strictly after i, so precomputing both sides once replaces rescanning the array for every position.
- **Time:** O(n squared) for the brute force, O(n) for both optimized versions.
- **Space:** O(1) extra for the brute force, O(n) extra for the separate prefix and suffix arrays, O(1) extra once the output array is reused.
- **Most Important Observation:** the "no division" constraint is a direct signal to precompute left and right products, and an already-required output array can double as scratch space.
- **Interview Difficulty:** the prefix and suffix idea is easy to state; folding the suffix pass into the output array in place is what shows a deeper grasp of space optimization.
- **One line memory trick:** answer equals prefix times suffix, and the output array can hold the prefix products itself.

---

# Practice in the code editor

## Problem

Given an integer array nums, return an array answer such that answer[i] is equal to the product of all the elements of nums except nums[i].

The input is generated such that answer[i] fits in a 32-bit integer.

You must write an algorithm that runs in O(n) time and without using the division operation.

Some cases to keep in mind:
- nums may contain zeros. If nums contains exactly one zero, every answer[i] is 0 except at the position of that zero, which gets the product of all the other elements. If nums contains two or more zeros, every answer[i] is 0.
- nums may contain negative numbers, so the sign of each product matters.

A standard approach multiplies the product of everything to the left of i (a prefix product) by the product of everything to the right of i (a suffix product).

Follow up: Can you solve the problem in O(1) extra space complexity? (The output array does not count as extra space for space complexity analysis.)

Input format: the first line contains n, the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: print answer[0] to answer[n - 1] on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,4]
Output: [24,12,8,6]
```

answer[0] = 2 * 3 * 4 = 24, answer[1] = 1 * 3 * 4 = 12, answer[2] = 1 * 2 * 4 = 8 and answer[3] = 1 * 2 * 3 = 6.
**Example 2**

```
Input:  nums = [-1,1,0,-3,3]
Output: [0,0,9,0,0]
```

nums contains one zero, at index 2. Every product that includes it is 0, and answer[2] = (-1) * 1 * (-3) * 3 = 9.
**Example 3**

```
Input:  nums = [0,0,4]
Output: [0,0,0]
```

There are two zeros, so every product of the other elements still includes at least one zero and is 0.

## Constraints

- `2 <= nums.length <= 10^5`
- `-30 <= nums[i] <= 30`
- `The input is generated such that answer[i] is guaranteed to fit in a 32-bit integer`

## Hints

<details><summary>Hint 1</summary>

Not being able to use division rules out the obvious 'divide the total product by this element' shortcut, so think about what answer[i] really needs: the product of everything to its LEFT times the product of everything to its RIGHT.

</details>

<details><summary>Hint 2</summary>

Compute, in one left-to-right pass, a running prefix product up to (but not including) each position, and store that directly into the answer array.

</details>

<details><summary>Hint 3</summary>

Then, in a second right-to-left pass, multiply each answer[i] by a running suffix product of everything after position i, building both halves of the answer without ever dividing.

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
    // Print an array where each position holds the product of every other
    // element, without using division, space-separated.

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
        // Print an array where each position holds the product of every other
        // element, without using division, space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print an array where each position holds the product of every other
    # element, without using division, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print an array where each position holds the product of every other
// element, without using division, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
4
1 2 3 4
```

Expected output:

```
24 12 8 6
```
**Test 2**

Input:

```
5
-1 1 0 -3 3
```

Expected output:

```
0 0 9 0 0
```

