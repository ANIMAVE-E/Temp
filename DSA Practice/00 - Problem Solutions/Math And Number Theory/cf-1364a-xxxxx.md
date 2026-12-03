# XXXXX

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: greedy, math, number-theory · Category: Math And Number Theory

> Find the longest contiguous subarray whose sum is not divisible by a given value, using greedy minimal endpoint trimming based on individually non-divisible elements.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1364a-xxxxx  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1364a-xxxxx

## Problem Statement

Given an array of integers and a specific divisor value, find the length of the longest contiguous subarray whose sum is not divisible by that value, or determine that no such subarray exists.

![Finding the longest contiguous stretch of an array whose total sum avoids being a multiple of a given divisor.](../images/cf-1364a-xxxxx/1786370034405-808184121.png)

*Finding the longest contiguous stretch of an array whose total sum avoids being a multiple of a given divisor.*

| Field | Detail |
|---|---|
| Problem Summary | Find the longest contiguous subarray whose sum is not divisible by a given value, or report impossibility. |
| Input | The array length, the divisor value, and the array itself. |
| Output | The length of the longest valid subarray, or negative 1 if none exists. |
| Constraints | The array length stays large enough to require an efficient linear approach. |
| Requirements | The chosen subarray must be contiguous, and its total sum must not be evenly divisible by the given divisor. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy minimal endpoint trimming, recognizing that if the entire array's sum is already divisible by the divisor, the longest valid subarray is found by trimming the fewest possible elements from either the front or the back. |
| Difficulty | Beginner |
| Tags | Greedy, Math, Number Theory |
| Interview Focus | Recognizing that when the whole array's sum is divisible by the divisor, the best strategy is to remove either a minimal prefix or a minimal suffix, and that this minimal removal is directly determined by locating the first individual element from the front, or the first individual element from the back, that is itself not divisible by the divisor. |

---

## Understand the Problem

If the sum of the entire array is not divisible by the given divisor, the entire array itself is already the longest possible valid subarray, requiring no further work. If the entire array's sum is divisible by the divisor, at least 1 element must be excluded, and the best strategy is to exclude as few elements as possible from either the very front or the very back, whichever allows a shorter exclusion, since removing from an end always preserves the maximum possible remaining contiguous stretch.

> **A Simple Way to Picture This**
> 
> Picture checking whether the whole array already works. If not, try trimming just enough from the front to break the divisibility, and separately try trimming just enough from the back, then take whichever trim leaves the longer remaining stretch.

---

## Understand with Examples

### Example: array 1, 2, 3 with divisor 3

The sum of the entire array is 6, which is divisible by 3. Looking from the front, the first element, 1, is itself not divisible by 3, so trimming just this 1 element from the front leaves a remaining subarray of length 2. Looking from the back, the last element, 3, is itself divisible by 3, but the 2nd to last element, 2, is not, so trimming from the back requires removing both the last 2 elements, leaving a remaining subarray of length 1. Taking the better of these 2 options gives a final answer of 2, matching the expected result.

![Trimming the minimal number of elements from either the front or the back, based on where the first individually non divisible element appears, finds the longest valid remaining subarray.](../images/cf-1364a-xxxxx/1786370036849-301397118.png)

*Trimming the minimal number of elements from either the front or the back, based on where the first individually non divisible element appears, finds the longest valid remaining subarray.*

### Example: array 0, 6 with divisor 2

The sum of the entire array is 6, which is divisible by 2. Checking every individual element, both 0 and 6 are themselves divisible by 2, meaning no amount of trimming from either end can ever produce a remaining subarray with a sum not divisible by 2, correctly resulting in an impossible determination.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: if the entire array's sum is not divisible by the given divisor, the whole array is immediately the best possible answer.  
>   
> Observation 2: if the entire array's sum is divisible by the divisor, some elements must be excluded, and the best exclusions always come from 1 of the 2 ends, never from the middle.  
>   
> Observation 3: the minimal number of elements to trim from the front is determined by the position of the very first individual element that is not itself divisible by the divisor.  
>   
> Observation 4: the minimal number of elements to trim from the back is determined similarly, by the position of the very last individual element that is not itself divisible by the divisor.  
>   
> Observation 5: taking the better of these 2 minimal trimming options gives the true longest valid subarray, and if no element anywhere in the array is individually non divisible, no valid subarray can ever exist.

![Comparing the minimal trim from the front against the minimal trim from the back, based on the positions of individually non divisible elements, finds the true longest valid subarray.](../images/cf-1364a-xxxxx/1786370038772-759338669.png)

*Comparing the minimal trim from the front against the minimal trim from the back, based on the positions of individually non divisible elements, finds the true longest valid subarray.*

This turns the problem into locating the first and last individually non divisible elements in a single pass, then comparing 2 simple trimming candidates.

---

## Brute Force Solution

A brute force approach might try every possible contiguous subarray directly, computing its sum and checking whether that sum is divisible by the given divisor, keeping track of the longest subarray found whose sum is not divisible.

### Step by step algorithm

- Try every possible starting position for the subarray.
- For each starting position, try every possible ending position, extending the subarray 1 element at a time while tracking its running sum.
- Check whether the running sum is not divisible by the given divisor, updating the best length found so far whenever it is.
- Report the best length found once every possible subarray has been checked.

![Trying every possible contiguous subarray directly involves far more comparisons than necessary given the problem's underlying structure.](../images/cf-1364a-xxxxx/1786370040481-14738422.png)

*Trying every possible contiguous subarray directly involves far more comparisons than necessary given the problem's underlying structure.*

**python**

```python
def brute_force(n, x, a):
    best = -1

    for i in range(n):
        current_sum = 0
        for j in range(i, n):
            current_sum += a[j]
            if current_sum % x != 0:
                best = max(best, j - i + 1)

    return best
```

**java**

```java
static int bruteForce(int n, int x, int[] a) {
    // Try every possible contiguous subarray directly, tracking
    // the running sum and checking divisibility each time.
    // Omitted here for brevity, examines every subarray directly.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(int n, int x, vector<int>& a) {
    // Try every possible contiguous subarray directly, tracking
    // the running sum and checking divisibility each time.
    // Omitted here for brevity, examines every subarray directly.
    return -1;
}
```

### Why the code is written this way

- Every possible contiguous subarray is examined directly, guaranteeing the correct longest valid length is eventually found.
- The running sum is tracked incrementally as the ending position extends, avoiding recomputation from scratch.
- This approach works correctly but examines every possible subarray, growing quadratically with the array length.

---

## Analyze the Brute Force

Examining every possible contiguous subarray directly requires time proportional to the square of the array length, which becomes far too slow given the actual problem's guaranteed scale of up to 100000 elements.

> **Time and Space Complexity**
> 
> Time: O(array length squared), from examining every possible contiguous subarray directly.  
> Space: O(1) additional space beyond the running sum.

This motivates the greedy minimal endpoint trimming approach, which directly determines the longest valid subarray using a single linear pass rather than examining every possible subarray.

---

## Optimize the Solution

Check whether the entire array's sum is already not divisible by the given divisor, reporting the full array length immediately if so. Otherwise, find the first and last individually non divisible elements in a single pass, and report the better of the 2 resulting minimal trim candidates.

- Compute the sum of the entire array, and check whether it is already not divisible by the given divisor, reporting the full array length immediately if so.
- Otherwise, scan through the array once, recording the position of the first element that is itself not divisible by the divisor.
- Continue scanning to also record the position of the last element that is itself not divisible by the divisor.
- If no such element exists anywhere in the array, report that no valid subarray exists.
- Otherwise, compute the remaining length after trimming from the front up to and including the first such element, and the remaining length after trimming from the back up to and including the last such element, and report the larger of these 2 values.

---

## Optimized Solution

### Dry run for a 12 element array with divisor 2, where the first and last elements are both individually odd

The entire array's sum turns out to be divisible by 2, so trimming is required. Scanning from the front, the very first element is itself odd, meaning trimming just this 1 element leaves the remaining 11 elements as a candidate. Scanning from the back, the very last element is also itself odd, meaning trimming just this 1 element from the back also leaves 11 remaining elements as a candidate. Taking the better, in this case equal, of these 2 candidates gives a final answer of 11.

### Why This Works

Since the entire array's sum is divisible by the divisor, any valid remaining subarray must exclude at least 1 element, and removing elements from either end while keeping the middle intact always preserves the longest possible contiguous stretch compared to removing from the middle. Trimming from the front up to and including the first individually non divisible element is the minimal such trim, since everything before that element is individually divisible and would not change the divisibility outcome on its own, meaning trimming any less would leave a still divisible remaining sum. The same reasoning applies symmetrically to trimming from the back.

![Trimming the minimal amount from either the front or the back, based on individually non divisible elements, correctly finds the longest valid remaining subarray.](../images/cf-1364a-xxxxx/1786370042683-839278914.png)

*Trimming the minimal amount from either the front or the back, based on individually non divisible elements, correctly finds the longest valid remaining subarray.*

### Code walkthrough

**python**

```python
def solve(n, x, a):
    total = sum(a)
    if total % x != 0:
        return n

    first_bad = None
    last_bad = None
    for i in range(n):
        if a[i] % x != 0:
            if first_bad is None:
                first_bad = i
            last_bad = i

    if first_bad is None:
        return -1

    trim_from_front = n - first_bad - 1
    trim_from_back = last_bad

    return max(trim_from_front, trim_from_back)
```

**java**

```java
static int solve(int n, int x, int[] a) {
    long total = 0;
    for (int v : a) total += v;
    if (total % x != 0) return n;

    int firstBad = -1, lastBad = -1;
    for (int i = 0; i < n; i++) {
        if (a[i] % x != 0) {
            if (firstBad == -1) firstBad = i;
            lastBad = i;
        }
    }

    if (firstBad == -1) return -1;

    int trimFromFront = n - firstBad - 1;
    int trimFromBack = lastBad;

    return Math.max(trimFromFront, trimFromBack);
}
```

**cpp**

```cpp
int solve(int n, int x, vector<int>& a) {
    long long total = 0;
    for (int v : a) total += v;
    if (total % x != 0) return n;

    int firstBad = -1, lastBad = -1;
    for (int i = 0; i < n; i++) {
        if (a[i] % x != 0) {
            if (firstBad == -1) firstBad = i;
            lastBad = i;
        }
    }

    if (firstBad == -1) return -1;

    int trimFromFront = n - firstBad - 1;
    int trimFromBack = lastBad;

    return max(trimFromFront, trimFromBack);
}
```

---

## Further Optimization (If Possible)

Since computing the total sum and locating the first and last individually non divisible elements each require only a single linear pass, and no further computation is needed beyond simple comparisons, this approach is already optimal, with no further meaningful improvement possible.

> **Why There Is Only One Real Rule Here**
> 
> Since every element must be examined at least once to determine the total sum and locate the relevant positions, and this is already achieved in a single combined pass, no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (examine every contiguous subarray) | O(array length squared) | O(1) additional space | Correct but far too slow at the actual problem's guaranteed scale of up to 100000 elements. |
| Greedy minimal endpoint trimming | O(array length) | O(1) additional space | The expected and correct approach, directly exploiting that optimal trimming always happens from 1 of the 2 ends. |

---

## Key Takeaways

The core idea is that when the entire array's sum is already divisible by the given divisor, the longest valid remaining subarray is always found by trimming the minimal amount from either the front or the back, determined directly by locating the first and last individually non divisible elements.

### Common Mistakes

- Forgetting to first check whether the entire array's sum is already valid before searching for a trimming strategy.
- Miscomputing the remaining length after trimming from the back, forgetting that the trimmed portion must include the located element itself.
- Assuming the best trim must come from only 1 of the 2 ends, without comparing both candidates before choosing.
- Forgetting to correctly report impossibility when every individual element happens to be divisible by the given divisor.

### Edge Cases

| Case | Detail |
|---|---|
| The entire array's sum is already not divisible by the given divisor | Correctly results in the full array length being reported immediately. |
| Every individual element is divisible by the given divisor | Correctly results in an impossible determination, since no subarray could ever avoid being divisible. |
| Only the very first or very last element is individually non divisible | Correctly results in a minimal trim of just 1 element from the corresponding end. |
| A single element array | Correctly handled, reducing directly to checking whether that single element itself is divisible. |

### Interview Tips

This problem rewards recognizing that when a full range constraint fails, the best fix often involves minimal trimming from an endpoint rather than searching internally, since removing from the middle can never produce a longer contiguous result. Clearly explaining why the minimal trim is determined by locating individually non divisible elements demonstrates precise structural reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the shortest valid subarray instead of the longest, think about how the same first and last individually non divisible element positions could be used differently to find a minimal length instead.  
>   
> If they say what if multiple divisors needed to be avoided simultaneously, think about how the individual element check would need to expand to consider divisibility by every given divisor at once.  
>   
> If they say can you prove why trimming from the middle is never beneficial, think through why any valid subarray obtained by trimming internally could always be extended further by instead trimming only from 1 end.

### Interview Follow up Questions

- How would this approach change if you needed the shortest valid subarray instead of the longest?
- How would the approach need to change if multiple divisors needed to be avoided simultaneously?
- Can you prove why the optimal trimming strategy never needs to remove elements from the middle of the array?
- How would you adapt this approach to also report the actual starting and ending indices of the longest valid subarray?

### Pattern Connections

- Greedy minimal endpoint trimming, a widely applicable technique whenever a full range fails a condition and the best fix involves removing the fewest possible elements from 1 of the 2 ends.
- Prefix and suffix based reasoning, a foundational technique across many array problems involving divisibility, sums, or other cumulative properties.
- Reducing an exhaustive subarray search into a small number of direct candidate comparisons, a valuable skill for avoiding unnecessary quadratic complexity.

> **Complexity Summary**
> 
> The greedy minimal endpoint trimming approach runs in O(array length) time, from a single combined pass to compute the sum and locate relevant positions, using O(1) additional space.

---

## Final Summary

- Pattern: greedy minimal endpoint trimming based on individually non divisible elements.
- Core Idea: when the whole array's sum is divisible, the longest valid subarray comes from trimming the minimal amount from either the front or the back.
- Time: O(array length), from a single pass to compute the sum and locate the first and last individually non divisible elements.
- Space: O(1) additional space beyond a few tracked positions.
- Most Important Observation: the minimal trim from an end is determined by the position of the first individually non divisible element encountered from that end.
- Interview Difficulty: beginner, a clean introduction to endpoint based trimming reasoning.
- One line memory trick: if the whole sum already works, use it, otherwise trim from whichever end reaches its first bad element sooner.

---

# Practice in the code editor

## Problem

Ehab loves number theory, but for some reason he hates the number x. You are given an array a of n integers. Find the length of its longest subarray such that the sum of its elements is not divisible by x, or determine that such a subarray does not exist.

An array b is a subarray of a if b can be obtained from a by deleting several (possibly zero) elements from the beginning and several (possibly zero) elements from the end. A subarray here must be non empty.

If every non empty subarray has a sum divisible by x, the answer is -1.

Notes:
- Elements may be 0, so a long subarray can still have a sum divisible by x.
- Only the length of the best subarray is asked for, not its position.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains two integers n and x. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
For each test case print a single line with the length of the longest subarray whose sum is not divisible by x, or -1 if there is no such subarray.

## Examples

**Example 1**

```
Input:  t = 3, cases: (x = 3, a = [1,2,3]), (x = 4, a = [1,2,3]), (x = 2, a = [0,6])
Output: 2
3
-1
```

Case 1: the whole array has sum 6, which is divisible by 3, but the subarray [2,3] has sum 5, so the answer is 2. Case 2: the whole array has sum 6, which is not divisible by 4, so the answer is 3. Case 3: every subarray ([0], [6], [0,6]) has an even sum, so the answer is -1.

## Constraints

- `1 <= t <= 5`
- `1 <= n <= 10^5`
- `1 <= x <= 10^4`
- `0 <= a_i <= 10^4`

## Hints

<details><summary>Hint 1</summary>

If the total sum is not divisible by x, the whole array works.

</details>

<details><summary>Hint 2</summary>

Otherwise, find the first and last individual elements not divisible by x.

</details>

<details><summary>Hint 3</summary>

Trim from whichever end reaches its first non-divisible element with fewer removals.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n, x;
        cin >> n >> x;
        vector<int> a(n);
        for (auto &v : a) cin >> v;

        // Write your solution here.
    }

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            int x = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, x = map(int, input().split())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
let idx = 1;
for (let i = 0; i < t; i++) {
  const [n, x] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
3
3 3
1 2 3
3 4
1 2 3
2 2
0 6
```

Expected output:

```
2
3
-1
```

