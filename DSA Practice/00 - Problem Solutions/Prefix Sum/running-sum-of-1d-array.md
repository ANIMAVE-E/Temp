# Running Sum of 1d Array

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: prefix-sum · Category: Prefix Sum

> Brute force to optimized: resumming from the start at every position versus carrying a running total forward.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/running-sum-of-1d-array  
Code editor: https://algorithmxlr8.io/solve-dsa/running-sum-of-1d-array

## 1. Problem Statement

Given an array **nums**, return the running sum of nums, where runningSum[i] equals the sum of nums[0] through nums[i], for every index i.

![](../images/running-sum-of-1d-array/1784971424320-832987622.png)

*Each position simply adds its own value onto the running total from the position before it*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array |
| Output | An array of the same length where each position holds the cumulative sum up to and including that position |
| Goal | Compute this efficiently, ideally in a single pass rather than resumming from scratch at every position |
| Constraints | 1 <= nums.length <= 1000, -1000000 <= nums[i] <= 1000000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every output position needs the sum of everything up to and including it | This is literally the definition of a prefix sum, computed directly as the answer itself |
| Recomputing each position's sum independently repeats huge amounts of shared work | Reuse the immediately preceding running total instead of resumming from the start |
| The output array and the prefix sum are the exact same thing here | No separate lookup structure is needed; the output array itself becomes the accumulator |

---

## 3. Understand the Problem

Given an array **nums**, return the running sum of nums, where runningSum[i] equals the sum of nums[0] through nums[i], for every index i.

> **Analogy: A Cash Register's Running Subtotal Receipt**
> 
> Like a cash register that prints a running subtotal after scanning each item, where each new line on the receipt is simply the previous subtotal plus the price of the one new item just scanned, never a full re-addition of everything rung up so far.

![](../images/running-sum-of-1d-array/1784971426709-283579987.png)

*Each new subtotal is just the previous subtotal plus one new item, never a full re-addition*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3, 4]

| Step | Result | Why |
|---|---|---|
| Running total after each element: 1, then 1+2=3, then 3+3=6, then 6+4=10 | [1, 3, 6, 10] | Each position's value is the sum of every element up to and including that position |
| Answer | [1, 3, 6, 10] | This is the complete running sum array |

### Example: nums = [1, 1, 1, 1, 1]

| Step | Result | Why |
|---|---|---|
| Running total after each element: 1, 2, 3, 4, 5 | [1, 2, 3, 4, 5] | With every element equal to 1, the running sum simply counts upward by 1 at each position |
| Answer | [1, 2, 3, 4, 5] | The running sum grows by exactly 1 at every step |

### Edge case: nums = [3, 1, 2, 10, 1]

Varying or larger values work identically; each position still just adds its own value onto the running total already accumulated so far, giving **[3, 4, 6, 16, 17]**.

---

## 5. How Should We Think?

Before summing each position from scratch, notice that two adjacent positions' running sums are almost entirely identical: runningSum[i] and runningSum[i-1] differ by exactly one element, the one at index i.

> 💡 **Building the Intuition**
> 
> Observation 1: runningSum[i] is defined as the sum of nums[0] through nums[i], and runningSum[i-1] is the sum of nums[0] through nums[i-1], so the only difference between these two values is the single element nums[i].  
>   
> Observation 2: This means runningSum[i] can always be computed as runningSum[i-1] plus nums[i], a single addition, rather than by re-adding every element from the very start again.  
>   
> Observation 3: Since this relationship holds for every position, the entire running sum array can be built with one forward pass, carrying a single running total forward and writing it into each position as it goes.  
>   
> Observation 4: Because the output array itself has exactly one slot per running total needed, the accumulation can even be done directly inside a copy of the input array, with no separate structure required at all.  
>   
> Whenever each output value differs from its immediate neighbor by only one small, identifiable piece, compute it incrementally from that neighbor instead of recomputing it from scratch.

This incremental "carry a running total forward" idea is the prefix sum technique in its purest form, and it is the building block every other prefix-sum problem, including range-sum queries over a fixed array, builds on top of.

---

## 6. Brute Force Solution

For every position, sum every element from the start of the array up through that position, computed completely independently each time.

### Step by step algorithm

- For each index i, sum every element from index 0 through index i.
- Store that sum as the running sum for position i.

**python**

```python
def running_sum(nums):
    result = []
    for i in range(len(nums)):
        total = 0
        for j in range(i + 1):                                    # resums from the very start every single time
            total += nums[j]
        result.append(total)
    return result


if __name__ == "__main__":
    print(running_sum([1, 2, 3, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] runningSum(int[] nums) {
        int n = nums.length;
        int[] result = new int[n];
        for (int i = 0; i < n; i++) {
            int total = 0;
            for (int j = 0; j <= i; j++) {                              // resums from the very start every single time
                total += nums[j];
            }
            result[i] = total;
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.runningSum(new int[]{1, 2, 3, 4})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> runningSum(vector<int>& nums) {
    int n = (int)nums.size();
    vector<int> result(n);
    for (int i = 0; i < n; i++) {
        int total = 0;
        for (int j = 0; j <= i; j++) {                                // resums from the very start every single time
            total += nums[j];
        }
        result[i] = total;
    }
    return result;
}

int main() {
    vector<int> nums = {1, 2, 3, 4};
    vector<int> result = runningSum(nums);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The inner loop runs from index 0 through the current outer index i, exactly matching the definition of runningSum[i] as the sum of nums[0] through nums[i].
- A fresh total variable is reset to 0 at the start of every outer iteration, since each position's running sum is computed as an entirely independent calculation in this version.
- The result is built up position by position, appending each newly computed total, since no earlier computed value is reused for the next one.

---

## 7. Analyze the Brute Force

Every position's running sum is computed by directly adding exactly the elements it should include, so the result is always correct.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since position i requires i plus 1 additions, summing to roughly n squared over 2 total additions.  
> **Space:** O(n), for the result array.

**Limitation:** almost the entire sum computed for position i is identical to the sum already computed for position i minus 1, differing by only one element; recomputing all of it from scratch throws away that shared work.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force treats every position's running sum as a brand new, unrelated calculation, but consecutive running sums are almost identical by definition, since runningSum[i] is just runningSum[i-1] with one more element, nums[i], added on. Recomputing the shared portion, everything up through index i minus 1, over and over is pure waste once that exact value was already computed and is still sitting right there from the previous step. Carrying that one running total forward, and updating it with a single addition per position, replaces an entire re-summation with one arithmetic operation, collapsing the total work from proportional to n squared down to proportional to n.

Instead of resumming from the start at every position, keep a single running total. Start with the first element, then for every subsequent position, add that position's value directly onto the running total carried forward from the previous position.

---

## 9. Optimized Solution

Carry a single running total forward across one pass, updating each position in place.

### Dry run for nums = [1, 2, 3, 4]

| Position | Running total before | Update | Running total after | Why |
|---|---|---|---|---|
| 0 | none yet | starts at nums[0] = 1 | 1 | The very first position has nothing before it to add onto, so it simply starts the running total |
| 1 | 1 | 1 + nums[1] = 1 + 2 | 3 | The running total from position 0 is reused directly and extended by exactly one new element |
| 2 | 3 | 3 + nums[2] = 3 + 3 | 6 | Again, the previous running total is carried forward and extended by the one new element at this position |
| 3 | 6 | 6 + nums[3] = 6 + 4 | 10 | The final position's running total correctly includes every element of the array summed together |

**python**

```python
def running_sum(nums):
    result = list(nums)                                         # start as a copy, then accumulate in place
    for i in range(1, len(result)):
        result[i] += result[i - 1]                                   # reuse the immediately preceding running total
    return result


if __name__ == "__main__":
    print(running_sum([1, 2, 3, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] runningSum(int[] nums) {
        int[] result = nums.clone();                                    // start as a copy, then accumulate in place
        for (int i = 1; i < result.length; i++) {
            result[i] += result[i - 1];                                     // reuse the immediately preceding running total
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.runningSum(new int[]{1, 2, 3, 4})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> runningSum(vector<int>& nums) {
    vector<int> result = nums;                                        // start as a copy, then accumulate in place
    for (int i = 1; i < (int)result.size(); i++) {
        result[i] += result[i - 1];                                       // reuse the immediately preceding running total
    }
    return result;
}

int main() {
    vector<int> nums = {1, 2, 3, 4};
    vector<int> result = runningSum(nums);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single forward pass with one addition per position.  
> **Space:** O(n) for the result array, which the problem requires regardless of approach; O(1) truly extra beyond that.

### Why This Works

runningSum[i] equals runningSum[i-1] plus nums[i] by definition, so updating the array in place, left to right, so that each position immediately becomes the sum of itself and its predecessor's already-updated value, correctly builds every running total in order. Because each update only ever depends on the position directly before it, and that position has already been finalized by the time the update happens, no position is ever computed using a stale or incomplete value.

| Position | What its value represents once updated |
|---|---|
| Index 0 | Simply nums[0] itself, since there is nothing before it to accumulate |
| Index i (for i greater than 0) | The sum of nums[0] through nums[i], built from the already-finalized total at index i minus 1 |

### Code walkthrough

- The result array starts as a direct copy of nums, since index 0's running sum is trivially just nums[0] itself, needing no addition at all.
- The loop starts at index 1, not index 0, since index 0 is already correctly set by the initial copy and has no predecessor to add onto.
- Each iteration adds the previous, already-updated position's value directly onto the current position, which is exactly the recurrence runningSum[i] equals runningSum[i-1] plus nums[i].
- No separate accumulator variable is needed at all, since the array itself, updated in place from left to right, serves as the running total at every step.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (resum from the start each time) | O(n squared) | O(n) | Every position independently re-adds everything before it, repeating almost all of the previous position's work |
| Optimized (carry a running total forward) | O(n) | O(n) for the output, O(1) truly extra | A single pass; each position is built from the one directly before it with one addition |

---

## 11. Key Takeaways

This problem is the purest possible illustration of the prefix sum idea: the running sum array IS the prefix sum array, computed incrementally in one linear pass instead of independently at every position.

### Common mistakes

- Resumming from index 0 at every position instead of reusing the immediately preceding running total, needlessly reintroducing the quadratic brute force cost.
- Starting the accumulation loop at index 0 instead of index 1, which would incorrectly try to add a nonexistent "previous" value onto the very first position.
- Using a separate accumulator variable and a separate output array when the input array can simply be copied and updated in place, adding unnecessary bookkeeping.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single element array | Trivially returns that one element unchanged, since there is no predecessor to add onto it |
| An array containing negative numbers | Handled identically, since addition works the same regardless of sign; the running total can decrease as well as increase |

### Interview tips

- Point out immediately that the output array and the prefix sum array are literally the same thing here, since recognizing that identity is what makes the single-pass solution obvious rather than something to search for.

> **If The Interviewer Says This, Think This**
> 
> "Return a running total, cumulative sum, or prefix sum of an array" points directly toward carrying a single accumulator forward across one linear pass, reusing each previous total instead of resumming from scratch.

### Interview Follow-up Questions

- How would you compute this for a stream of numbers arriving one at a time, without knowing the total length in advance? Maintain the same single running total variable, emitting it after each new number arrives, exactly the same incremental update, just without needing the whole array upfront.
- How does this relate to Range Sum Query - Immutable? That problem uses this exact running sum array, just with an extra leading 0 and a subtraction between two entries, to answer arbitrary range sum queries in O(1) instead of only producing the sum up to each position.
- What if you needed the running maximum instead of the running sum? The identical incremental pattern applies, replacing addition with taking the larger of the previous running maximum and the current element.

### Pattern Connections

- The direct, simplest possible instance of the prefix sum pattern, with no subtraction or range logic layered on top, just the raw accumulation itself.
- Same "carry one running value forward across a single pass" incremental technique as Kadane's Algorithm's running best-subarray-sum, just without the reset-to-zero rule.
- Direct foundation for Range Sum Query - Immutable, which is this exact running sum array used to answer O(1) range queries via subtraction.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(n) space.  
> Optimized (running total carried forward): O(n) time, O(n) output space with O(1) truly extra.

---

## 12. Final Summary

- **Pattern:** Incremental prefix sum accumulation in a single forward pass
- **Core Idea:** Each position's running sum is exactly the previous position's running sum plus one new element, so a single carried-forward total builds the entire array in one pass
- **Time:** O(n)
- **Space:** O(n) for the required output, O(1) truly extra
- **Most Important Observation:** When each output differs from its neighbor by only one small piece, build it incrementally from that neighbor instead of recomputing from scratch
- **Interview Difficulty:** Easy
- **One-line memory trick:** The running sum array is the prefix sum array; just carry the total forward

---

# Practice in the code editor

## Problem

Given an array nums. We define a running sum of an array as runningSum[i] = sum(nums[0]...nums[i]).

Return the running sum of nums.

In other words, the i-th value of the answer is the sum of all elements of nums from index 0 up to and including index i. The answer has the same length as nums, its first value equals nums[0], and each later value is the previous running sum plus the current element: runningSum[i] = runningSum[i - 1] + nums[i]. Elements may be negative, so the running sum can go down as well as up. With the given limits every sum fits in a 32-bit integer.

This can be done in one pass, and even in-place by adding each element to the one before it.

Input format: the first line contains an integer n, the length of nums. The second line contains the n integers of nums, separated by spaces.

Output format: print the n running sums on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,4]
Output: [1,3,6,10]
```

Running sum is obtained as follows: [1, 1+2, 1+2+3, 1+2+3+4].
**Example 2**

```
Input:  nums = [1,1,1,1,1]
Output: [1,2,3,4,5]
```

Running sum is obtained as follows: [1, 1+1, 1+1+1, 1+1+1+1, 1+1+1+1+1].
**Example 3**

```
Input:  nums = [3,1,2,10,1]
Output: [3,4,6,16,17]
```

3, then 3 + 1 = 4, then 4 + 2 = 6, then 6 + 10 = 16, then 16 + 1 = 17.

## Constraints

- `1 <= nums.length <= 1000`
- `-10^6 <= nums[i] <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Track a single running total as you scan through nums from left to right.

</details>

<details><summary>Hint 2</summary>

At each position, add the current element to the running total, and that updated total IS the answer for this position.

</details>

<details><summary>Hint 3</summary>

No extra data structure is needed beyond the running total itself and the output array.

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
    // Print the running sum of nums, space-separated.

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
        // Print the running sum of nums, space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the running sum of nums, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the running sum of nums, space-separated.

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
1 3 6 10
```
**Test 2**

Input:

```
5
1 1 1 1 1
```

Expected output:

```
1 2 3 4 5
```
**Test 3**

Input:

```
5
3 1 2 10 1
```

Expected output:

```
3 4 6 16 17
```

