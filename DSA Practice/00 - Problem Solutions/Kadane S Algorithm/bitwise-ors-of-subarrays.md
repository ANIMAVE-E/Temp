# Bitwise ORs of Subarrays

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: computing every subarray's OR directly versus a Kadane's-style bounded set tracking, exploiting OR's monotonicity.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/bitwise-ors-of-subarrays  
Code editor: https://algorithmxlr8.io/solve-dsa/bitwise-ors-of-subarrays

## 1. Problem Statement

Given an integer array **arr**, return the number of distinct values achievable as the bitwise OR of some non-empty contiguous subarray of arr.

![](../images/bitwise-ors-of-subarrays/1785010821667-345197831.png)

*Track a set of OR values ending at each position, not just a single running value*

| Aspect | Detail |
|---|---|
| Input | An integer array arr |
| Output | The count of distinct bitwise-OR values achievable across all non-empty contiguous subarrays of arr |
| Goal | Find this without literally computing and storing every possible subarray's OR value |
| Constraints | 1 <= arr.length <= 5 * 10^4; 0 <= arr[i] <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the count of DISTINCT values across all subarrays, not a single maximum | Kadane's "extend or restart" recurrence, generalized from a single running value to a SET of running values |
| Bitwise OR only ever SETS bits, never clears them | The number of distinct values ending at any position is naturally bounded by the number of bits (about 30 for typical constraints), keeping the tracked set small |
| The set of OR values ending at position i is built directly from the set ending at position i-1 | Extend every previous value with the current element (via OR), plus include the current element alone as a fresh start |

---

## 3. Understand the Problem

Given an integer array arr, count how many distinct values can be produced by taking the bitwise OR of some non-empty contiguous subarray.

> **Analogy: Every Way to Combine a Row of Colored Light Filters**
> 
> Like having a row of light filters, each letting through a fixed combination of colors, and wanting to know every distinct combination of colors achievable by stacking any contiguous run of filters together (stacking only ever adds more colors through, never removes any, since each filter's colors OR together). Rather than testing every possible stretch of filters individually, tracking only the combinations achievable ending at each position (and how they build directly from the position before) is enough, since stacking on one more filter can only grow, never shrink, the set of colors let through.

![](../images/bitwise-ors-of-subarrays/1785010823506-242463741.png)

*A value can only gain bits as it grows, bounding how many distinct values can ever end at one position*

---

## 4. Understand with Examples

### Example: arr = [1,2,4]

| Step | Result | Why |
|---|---|---|
| Values ending at index 0: {1}. Ending at index 1: {2, 1\|2=3}. Ending at index 2: {4, 2\|4=6, 3\|4=7} | Distinct values overall: {1,2,3,4,6,7} | Every one of these values is achievable by some contiguous subarray |
| Answer | 6 | There are 6 distinct achievable OR values across every subarray of arr |

### Example: arr = [0]

| Step | Result | Why |
|---|---|---|
| The only subarray is [0] itself, with OR value 0 | Distinct values: {0} | Only one possible non-empty subarray exists |
| Answer | 1 | Only a single distinct value, 0, is ever achievable |

---

## 5. How Should We Think?

Before computing every subarray's OR value individually, notice this is Kadane's "extend or restart" idea, but tracking a whole SET of possibilities ending at each position instead of just one.

> 💡 **Building the Intuition**
> 
> Observation 1: The set of achievable OR values for subarrays ENDING exactly at position i can be built directly from the set ending at position i-1: take every value in that previous set, OR it with arr[i], and also include arr[i] alone (the subarray starting fresh at position i).  
>   
> Observation 2: This mirrors Kadane's single-value "extend or restart" recurrence exactly, generalized to track a SET of "best" (here, all distinct achievable) values instead of just one.  
>   
> Observation 3: Since OR only ever adds bits and never removes them, the set of distinct values ending at any single position can never exceed the number of bits in the values involved (about 30 for typical 32-bit integers), keeping each position's set small regardless of how large arr is.  
>   
> Observation 4: Union every position's set of ending values into one overall result set across the whole array, and the answer is simply that result set's size.  
>   
> Recognizing that "OR is monotonic" bounds the set size is the key insight that keeps this approach efficient, turning an apparently exponential search into a near-linear one.

This is Kadane's Algorithm generalized from tracking a single running value to tracking a bounded SET of running values, exploiting that bitwise OR only ever grows (never shrinks) as more elements are included.

---

## 6. Brute Force Solution

For every possible starting index, extend forward one element at a time, OR-ing in each new element and recording every distinct value seen.

### Step by step algorithm

- For every possible starting index, walk forward, maintaining a running OR value.
- Add every intermediate OR value encountered to a global set of seen values.

**python**

```python
def subarray_bitwise_ors(arr):
    n = len(arr)
    seen = set()
    for start in range(n):
        value = 0
        for end in range(start, n):
            value |= arr[end]                                              # extend the subarray by one and OR in the new element directly
            seen.add(value)
    return len(seen)


if __name__ == "__main__":
    print(subarray_bitwise_ors([1, 2, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    int subarrayBitwiseORs(int[] arr) {
        int n = arr.length;
        Set<Integer> seen = new HashSet<>();
        for (int start = 0; start < n; start++) {
            int value = 0;
            for (int end = start; end < n; end++) {
                value |= arr[end];                                               // extend the subarray by one and OR in the new element directly
                seen.add(value);
            }
        }
        return seen.size();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.subarrayBitwiseORs(new int[]{1, 2, 4}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int subarrayBitwiseORs(vector<int>& arr) {
    int n = (int)arr.size();
    unordered_set<int> seen;
    for (int start = 0; start < n; start++) {
        int value = 0;
        for (int end = start; end < n; end++) {
            value |= arr[end];                                                 // extend the subarray by one and OR in the new element directly
            seen.insert(value);
        }
    }
    return (int)seen.size();
}

int main() {
    vector<int> arr = {1, 2, 4};
    cout << subarrayBitwiseORs(arr) << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh running OR value is used for every starting position, since each independent walk accumulates its own subarray OR.
- seen naturally deduplicates every distinct value encountered, across every starting position and extension.
- The |= operator is used directly, since OR-ing a value into itself repeatedly correctly accumulates the running subarray OR.

---

## 7. Analyze the Brute Force

Every possible subarray's OR value is computed directly, so every distinct achievable value is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since each of the n starting positions walks forward up to n elements.  
> **Space:** O(n squared) in the worst case, for storing every intermediate value seen.

**Limitation:** restarting the running OR from scratch at every new starting position ignores that the set of achievable values ending at any position can be built directly and compactly from the set ending at the position right before it.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force restarts its running OR value from scratch at every starting position. Instead, maintain current, the SET of distinct OR values achievable by subarrays ending exactly at the current position. At each step, build the new current set from the previous one: OR every previous value with the new element, and also add the new element alone (a fresh start). Since OR only ever sets bits, this set never grows beyond around 30 distinct values, keeping the whole pass efficient. Union every position's current set into an overall result set, and return its size.

Maintain a set current, representing every distinct OR value achievable ending at the current position, and a set result, accumulating every distinct value seen anywhere. At each element x, build the new current as {x} unioned with {prev | x for every prev in the old current}, then merge current into result.

---

## 9. Optimized Solution

Track a small, bounded set of OR values ending at each position, built directly from the previous position's set.

### Dry run for arr = [1,2,4]

| x | New current = {x} union {prev\|x for prev in old current} | result so far |
|---|---|---|
| 1 | {1} (old current was empty) | {1} |
| 2 | {2} union {1\|2=3} = {2, 3} | {1, 2, 3} |
| 4 | {4} union {2\|4=6, 3\|4=7} = {4, 6, 7} | {1, 2, 3, 4, 6, 7} |

> **Final answer**
> 
> The overall result set has 6 distinct values: {1, 2, 3, 4, 6, 7}, matching the expected answer.

**python**

```python
def subarray_bitwise_ors(arr):
    current = set()                                                         # every distinct OR value achievable by a subarray ENDING here
    result = set()                                                          # every distinct OR value seen across the whole array so far
    for x in arr:
        current = {x} | {prev | x for prev in current}                     # extend every previous ending value, plus start fresh with just x
        result |= current
    return len(result)


if __name__ == "__main__":
    print(subarray_bitwise_ors([1, 2, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    int subarrayBitwiseORs(int[] arr) {
        Set<Integer> current = new HashSet<>();                                   // every distinct OR value achievable by a subarray ENDING here
        Set<Integer> result = new HashSet<>();                                   // every distinct OR value seen across the whole array so far
        for (int x : arr) {
            Set<Integer> next = new HashSet<>();
            next.add(x);
            for (int prev : current) next.add(prev | x);                          // extend every previous ending value, plus start fresh with just x
            current = next;
            result.addAll(current);
        }
        return result.size();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.subarrayBitwiseORs(new int[]{1, 2, 4}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int subarrayBitwiseORs(vector<int>& arr) {
    unordered_set<int> current;                                                // every distinct OR value achievable by a subarray ENDING here
    unordered_set<int> result;                                                // every distinct OR value seen across the whole array so far
    for (int x : arr) {
        unordered_set<int> next;
        next.insert(x);
        for (int prev : current) next.insert(prev | x);                         // extend every previous ending value, plus start fresh with just x
        current = next;
        for (int v : current) result.insert(v);
    }
    return (int)result.size();
}

int main() {
    vector<int> arr = {1, 2, 4};
    cout << subarrayBitwiseORs(arr) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n * 30) which simplifies to O(n), since each position's set holds at most about 30 distinct values (bounded by the bit width), and building the next set costs O(30) work.  
> **Space:** O(n * 30) for the result set in the worst case (still effectively linear).

### Why This Works

Every subarray ending at position i either starts fresh at i (contributing just arr[i] to the set) or extends some subarray ending at position i-1 (contributing prev | arr[i] for each such prev). Since OR-ing never removes a bit once set, repeated OR operations can only ever increase (or leave unchanged) a value, which caps how many distinct values can possibly exist in any one position's set: at most as many as the number of bits, since each additional distinct value must differ by at least one newly-set bit along some chain of extensions.

| Case | What happens |
|---|---|
| Building the new "current" set | Union of {the current element alone} and {every previous ending value OR-ed with the current element} |
| Merging into "result" | Every value in the new current set is added to the overall running result set |

### Code walkthrough

- current is completely rebuilt at each step, since every subarray ending at the previous position could still extend into the current one.
- The current element alone is always included, representing a subarray that starts fresh at this position.
- result accumulates values across the ENTIRE array's history, while current only ever reflects the most recent position.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (OR from every start) | O(n squared) | O(n squared) | Each starting position independently re-walks, discarding shared work |
| Optimized (Kadane's-style bounded set tracking) | O(n) (technically O(n * bit-width)) | O(n) (technically O(n * bit-width)) | The set of ending values at any position is bounded by the number of bits, keeping the whole pass efficient |

---

## 11. Key Takeaways

This problem generalizes Kadane's Algorithm from tracking a single running value to tracking a small, BOUNDED set of running values, made efficient specifically because bitwise OR is monotonic (only ever sets bits, never clears them).

### Common mistakes

- Not realizing the "current" set stays small (bounded by bit-width) and instead fearing the algorithm might blow up in size, leading to an unnecessarily complicated alternative approach.
- Forgetting to include the current element alone (a fresh start) when building the new current set, missing subarrays that begin exactly at the current position.
- Confusing "current" (values ending exactly here) with "result" (all values seen anywhere so far); only current needs to be rebuilt each step, while result simply accumulates.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| arr has only 1 element | The answer is always 1, since that single element is the only possible subarray |
| arr is entirely zeros | The answer is 1, since every subarray's OR value is 0 |
| arr has many repeated identical values | The set of distinct OR values may end up quite small, since repeating an OR with the same value never changes it |

### Interview tips

- Explicitly justify WHY tracking a set instead of a single value stays efficient here (the monotonic, bit-setting nature of OR bounds the set size), since this justification is the crux of why the approach works at all.

> **If The Interviewer Says This, Think This**
> 
> "Count distinct values achievable by some monotonic combining operation (OR, AND, GCD) over all subarrays" points toward Kadane's-style tracking of a bounded SET of values ending at each position, exploiting the operation's monotonicity to keep that set small.

### Interview Follow-up Questions

- Would this same technique work for bitwise AND instead of OR? Yes, AND is also monotonic (only ever clears bits), so the same bounded-set technique applies directly, just swapping OR for AND in the recurrence.
- Would this technique work for addition instead of OR? No, addition is not bit-bounded in the same way; the set of achievable sums ending at any position could grow much larger, since there's no equivalent "at most 30 distinct values" guarantee.
- How would you find the actual subarrays achieving a specific OR value, not just count distinct values? Additional bookkeeping (e.g., tracking one representative starting index per achievable value at each position) would be needed alongside the value itself.

### Pattern Connections

- A generalization of Kadane's Algorithm from a single running value to a small, bounded set of running values, made tractable by exploiting the monotonicity of the OR operation, in the same broad family as Maximum Subarray and Longest Continuous Increasing Subsequence.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(n squared) space.  
> Optimized (Kadane's-style bounded set tracking): O(n * bit-width) time and space, effectively O(n).

---

## 12. Final Summary

- **Pattern:** Kadane's-style tracking of a bounded SET of values ending at each position, instead of a single running value
- **Core Idea:** The set of OR values ending at position i extends every value from position i-1 (via OR) plus the current element alone; OR's monotonicity keeps this set small
- **Time:** O(n) (technically O(n * bit-width))
- **Space:** O(n) (technically O(n * bit-width))
- **Most Important Observation:** Bitwise OR only ever sets bits, never clears them, bounding how many distinct values can end at any single position
- **Interview Difficulty:** Hard
- **One-line memory trick:** Track a small set of "OR values ending here"; extend each with the new element, plus the element alone

---

# Practice in the code editor

## Problem

Given an integer array arr, return the number of distinct bitwise ORs of all the non-empty subarrays of arr.

The bitwise OR of a subarray is the bitwise OR of each integer in the subarray. The bitwise OR of a subarray of one integer is that integer.

A subarray is a contiguous non-empty sequence of elements within an array.

Many subarrays can give the same OR value, and each value is counted only once. Extending a subarray to the right can only turn bits on, so for a fixed right end there are at most about 30 different OR values, which makes an O(n * 30) solution possible.

Input format: the first line contains an integer n, the length of arr. The second line contains the n integers of arr separated by spaces.

Output format: print a single integer, the number of distinct OR values.

## Examples

**Example 1**

```
Input:  arr = [0]
Output: 1
```

There is only one possible result: 0.
**Example 2**

```
Input:  arr = [1,1,2]
Output: 3
```

The possible subarrays are [1], [1], [2], [1, 1], [1, 2], [1, 1, 2]. These yield the results 1, 1, 2, 1, 3, 3. There are 3 unique values, so the answer is 3.
**Example 3**

```
Input:  arr = [1,2,4]
Output: 6
```

The possible results are 1, 2, 3, 4, 6, and 7.

## Constraints

- `1 <= arr.length <= 5 * 10^4`
- `0 <= arr[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Bitwise OR only ever sets bits, never clears them, so the set of distinct OR values ending at any single position is bounded by the number of bits (about 30).

</details>

<details><summary>Hint 2</summary>

Track a small set of every distinct OR value achievable by a subarray ending exactly at the current position, built from the previous position's set.

</details>

<details><summary>Hint 3</summary>

At each element, the new set is the current element alone, unioned with every previous ending value OR-ed with the current element; merge this into an overall result set.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print the number of distinct values achievable as the bitwise OR
    // of some non-empty contiguous subarray of arr.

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
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Print the number of distinct values achievable as the bitwise OR
        // of some non-empty contiguous subarray of arr.
    }
}

```

**python**

```python
def main():
    n = int(input())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print the number of distinct values achievable as the bitwise OR
    # of some non-empty contiguous subarray of arr.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const arr = data[1].split(' ').map(Number);

// Write your solution here.
// Print the number of distinct values achievable as the bitwise OR
// of some non-empty contiguous subarray of arr.

```

## Sample test cases

**Test 1**

Input:

```
1
0
```

Expected output:

```
1
```
**Test 2**

Input:

```
3
1 1 2
```

Expected output:

```
3
```
**Test 3**

Input:

```
3
1 2 4
```

Expected output:

```
6
```

