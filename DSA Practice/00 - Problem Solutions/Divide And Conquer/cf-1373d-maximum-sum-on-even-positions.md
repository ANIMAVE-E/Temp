# Maximum Sum on Even Positions

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, dynamic programming · Category: Divide And Conquer

> Maximize the sum of even indexed elements after at most one subarray reversal, by recognizing only even length reversals matter and reducing the problem to a signed maximum subarray sum with a length parity constraint.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1373d-maximum-sum-on-even-positions  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1373d-maximum-sum-on-even-positions

## Problem Statement

Given an array of n integers, indexed starting from 0, at most 1 contiguous subarray may be reversed. Find the maximum possible sum of the elements sitting at every even index, positions 0, 2, 4, and so on, after performing this optional single reversal.

![Reversing a chosen contiguous subarray relocates its elements, potentially shifting some of them onto even index positions while pushing others off.](../images/cf-1373d-maximum-sum-on-even-positions/1786272799600-45346225.png)

*Reversing a chosen contiguous subarray relocates its elements, potentially shifting some of them onto even index positions while pushing others off.*

| Field | Detail |
|---|---|
| Problem Summary | Maximize the sum of elements at even indices by reversing at most 1 contiguous subarray of the array. |
| Input | Multiple test cases, each giving n and the array a. |
| Output | For each test case, the maximum achievable sum of elements at even indices. |
| Constraints | n is up to 200000, with the sum of n across all test cases bounded by 200000, and elements up to 1000000000. |
| Requirements | At most 1 contiguous subarray may be reversed, and doing nothing at all is always a valid option. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Transforming the effect of a reversal into a signed array and applying a maximum subarray sum technique restricted to even length segments. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Dynamic Programming |
| Interview Focus | Recognizing that reversing a subarray only changes which index parity its elements land on when the subarray has even length, and that this reduces the problem to a constrained maximum subarray sum. |

---

## Understand the Problem

Reversing a subarray moves the element originally at position l plus k to position r minus k. Whether an element's index parity, even or odd, changes as a result depends entirely on whether the subarray's total length is even or odd, since an odd length subarray leaves every element's parity unchanged, while an even length subarray flips every single element's parity within it. This means the only reversals that can ever affect the even index sum are those covering an even length subarray, and within such a reversal, every originally odd positioned element newly contributes to the even sum, while every originally even positioned element stops contributing.

> **A Simple Way to Picture This**
> 
> Picture a row of alternating light and dark tiles representing even and odd positions. Flipping a stretch of tiles end to end only swaps every tile's color within that stretch if the stretch itself has an even number of tiles, since an odd stretch flips back onto itself perfectly matching the original coloring, while an even stretch swaps every single tile's shade.

---

## Understand with Examples

### Example: a = [3, 1, 2, 1]

The original sum of even indexed elements, positions 0 and 2, is 3 plus 2, which is 5. Trying the reversal of the subarray from position 1 to position 2, an even length segment covering the values 1 and 2, position 1's originally odd value 1 moves to an even position, while position 2's originally even value 2 moves to an odd position, giving a net change of 1 minus 2, which is negative 1, making this reversal worse than doing nothing. Checking every other possible even length reversal similarly, none improves on the original sum of 5, matching the expected output.

![Only reversals covering an even length segment can ever change which elements contribute to the even index sum, by swapping every element's parity within that segment simultaneously.](../images/cf-1373d-maximum-sum-on-even-positions/1786272803349-48319518.png)

*Only reversals covering an even length segment can ever change which elements contribute to the even index sum, by swapping every element's parity within that segment simultaneously.*

### Example: a = [1, 2, 1, 2, 1]

The original even indexed sum, positions 0, 2, and 4, is 1 plus 1 plus 1, which is 3. Trying the reversal from position 0 to position 3, an even length segment, the originally odd positioned values 2 and 2 move onto even positions, while the originally even positioned values 1 and 1 move onto odd positions, giving a net gain of 2 plus 2 minus 1 minus 1, which is 2, improving the total to 3 plus 2, which is 5, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: only reversals covering an even length subarray can ever change the even index sum, since odd length reversals leave every element's index parity completely unchanged.  
>   
> Observation 2: within a valid even length reversal, the net change to the even index sum is exactly the sum of every originally odd positioned element in that range, minus the sum of every originally even positioned element in that same range, since those roles swap entirely.  
>   
> Observation 3: defining a transformed array where each position holds its own value if originally odd, or the negative of its own value if originally even, turns the net change of any candidate reversal into simply the sum of a contiguous segment of this transformed array.  
>   
> Observation 4: since only even length segments correspond to valid reversals, the problem reduces to finding the maximum sum contiguous segment of the transformed array whose length is even, which is solvable using a dynamic programming variant of the standard maximum subarray technique that tracks both odd and even length running sums.

![Transforming the array by negating even positioned elements and finding the best even length contiguous segment sum directly computes the maximum possible improvement from a single reversal.](../images/cf-1373d-maximum-sum-on-even-positions/1786272805641-323086493.png)

*Transforming the array by negating even positioned elements and finding the best even length contiguous segment sum directly computes the maximum possible improvement from a single reversal.*

This turns the whole problem into building a transformed array based on index parity, then finding the maximum sum among all even length contiguous segments using a dynamic programming approach that tracks running sums by current segment length parity, and adding this maximum improvement, if positive, to the original even index sum.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible pair of subarray boundaries directly, computing the resulting even index sum after actually reversing that specific subarray, and tracking the best result found.

### Step by step algorithm

- Compute the original sum of elements at even indices as a baseline.
- For every possible pair of left and right boundaries defining a candidate subarray, simulate reversing that exact subarray.
- Recompute the sum of elements at even indices for this reversed arrangement.
- Track the maximum sum found across every candidate reversal, including the option of no reversal at all.

![Trying every possible subarray reversal directly and recomputing the even index sum each time finds the answer, but at overwhelming cost as the array grows.](../images/cf-1373d-maximum-sum-on-even-positions/1786272807540-34305819.png)

*Trying every possible subarray reversal directly and recomputing the even index sum each time finds the answer, but at overwhelming cost as the array grows.*

**python**

```python
def brute_force(a):
    n = len(a)
    best = sum(a[i] for i in range(0, n, 2))
    for l in range(n):
        for r in range(l, n):
            reversed_a = a[:l] + a[l:r + 1][::-1] + a[r + 1:]
            total = sum(reversed_a[i] for i in range(0, n, 2))
            best = max(best, total)
    return best
```

**java**

```java
static long bruteForce(int[] a) {
    // Try every possible subarray reversal directly and recompute the even index sum.
    // Omitted here for brevity, mirrors the exhaustive simulation described above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a) {
    // Try every possible subarray reversal directly and recompute the even index sum.
    // Omitted here for brevity, mirrors the exhaustive simulation described above.
    return 0;
}
```

### Why the code is written this way

- Every possible pair of left and right boundaries is tried directly, covering every conceivable subarray to reverse.
- For each candidate, the array is actually reversed within that range, and the even index sum is recomputed from scratch.
- The maximum even index sum found across every candidate, including no reversal at all, is tracked as the answer.

---

## Analyze the Brute Force

This method is correct, since it directly simulates every possible reversal, but both the number of candidate subarrays and the cost of reversing and rescanning each one grow with n, making this approach infeasible once n grows large, especially given n can reach up to 200000.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the most naive form, or O(n squared) with incremental sum tracking, both infeasible for large n.  
> Space: O(n) per candidate reversed array.

The brute force wastes enormous effort actually performing and rescanning full reversals, when transforming the problem into a signed array and finding the best even length segment sum directly computes the same maximum improvement far more efficiently.

---

## Optimize the Solution

Build a transformed array based on index parity, then use a dynamic programming pass tracking running sums by current segment length parity to find the best even length segment sum.

- Compute the baseline sum of elements at even indices.
- Build a transformed array where each position holds its original value if the index is odd, or the negative of its value if the index is even.
- Track, for every position, the best sum of a segment ending there with an odd current length and the best sum of a segment ending there with an even current length, updating both as the array is scanned left to right.
- Track the overall maximum even length segment sum found, and add it to the baseline if it is positive, otherwise keep the baseline unchanged.

---

## Optimized Solution

### Dry run for a = [1, 2, 1, 2, 1]

The baseline even index sum is 1 plus 1 plus 1, which is 3. The transformed array becomes negative 1, 2, negative 1, 2, negative 1, based on flipping the sign of every even positioned value. Scanning this transformed array while tracking odd and even length running sums finds the best even length segment sum to be 2, achieved by the segment covering the first 4 positions. Adding this improvement to the baseline gives 3 plus 2, which is 5, matching the expected output.

### Why This Works

Since only even length reversals can ever change the even index sum, and the net change of any such reversal is exactly the sum of the corresponding segment in the transformed array, finding the maximum sum among all even length segments of this transformed array directly identifies the best possible improvement achievable by any single reversal. Tracking running sums separately for odd and even current segment lengths, updating them together as the array is scanned, correctly captures every valid even length segment's sum in a single linear pass, since an even length segment can only be built by extending an odd length one by exactly 1 more element.

![Tracking running sums separately by current segment length parity, in a single linear scan, finds the best possible even length segment sum efficiently.](../images/cf-1373d-maximum-sum-on-even-positions/1786272809457-147533383.png)

*Tracking running sums separately by current segment length parity, in a single linear scan, finds the best possible even length segment sum efficiently.*

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    base = sum(a[i] for i in range(0, n, 2))
    b = [a[i] if i % 2 == 1 else -a[i] for i in range(n)]

    odd_len = b[0]
    even_len = float("-inf")
    best_delta = 0

    for i in range(1, n):
        new_odd = max(b[i], even_len + b[i])
        new_even = odd_len + b[i]
        odd_len, even_len = new_odd, new_even
        best_delta = max(best_delta, even_len)

    return base + best_delta
```

**java**

```java
static long solve(int[] a) {
    int n = a.length;
    long base = 0;
    for (int i = 0; i < n; i += 2) base += a[i];

    long[] b = new long[n];
    for (int i = 0; i < n; i++) b[i] = (i % 2 == 1) ? a[i] : -a[i];

    long oddLen = b[0];
    long evenLen = Long.MIN_VALUE / 2;
    long bestDelta = 0;

    for (int i = 1; i < n; i++) {
        long newOdd = Math.max(b[i], evenLen + b[i]);
        long newEven = oddLen + b[i];
        oddLen = newOdd;
        evenLen = newEven;
        bestDelta = Math.max(bestDelta, evenLen);
    }

    return base + bestDelta;
}
```

**cpp**

```cpp
long long solve(vector<int>& a) {
    int n = a.size();
    long long base = 0;
    for (int i = 0; i < n; i += 2) base += a[i];

    vector<long long> b(n);
    for (int i = 0; i < n; i++) b[i] = (i % 2 == 1) ? a[i] : -a[i];

    long long oddLen = b[0];
    long long evenLen = LLONG_MIN / 2;
    long long bestDelta = 0;

    for (int i = 1; i < n; i++) {
        long long newOdd = max(b[i], evenLen + b[i]);
        long long newEven = oddLen + b[i];
        oddLen = newOdd;
        evenLen = newEven;
        bestDelta = max(bestDelta, evenLen);
    }

    return base + bestDelta;
}
```

---

## Further Optimization (If Possible)

Since this approach already processes the array in a single linear pass, maintaining only a constant number of running values at each step, it already achieves the optimal linear time complexity, which is the fastest possible given that every element must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Tracking running sums by current segment length parity already fully captures every valid even length segment sum in a single pass, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every reversal directly) | O(n cubed) or O(n squared) with incremental sums | O(n) | Correct but infeasible for large n. |
| Optimized (signed array plus parity tracked running sums) | O(n) | O(n) | The expected answer, computing the best improvement in a single linear pass. |

---

## Key Takeaways

The core idea is that only even length reversals can ever affect the even index sum, and transforming the array by negating even positioned values reduces the problem to finding the maximum sum among all even length contiguous segments, solvable efficiently by tracking running sums separately for odd and even current segment lengths.

### Common Mistakes

- Forgetting that odd length reversals have no effect at all on the even index sum, and mistakenly considering them as valid candidates.
- Building the running sum tracking without correctly alternating between odd and even length states as the scan progresses.
- Forgetting that doing no reversal at all is always a valid option, requiring the best improvement to be compared against 0 before adding it.
- Using a data type too small to hold the accumulated sums, since elements and array length can both be large.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | No even length reversal is possible at all, so the answer is simply the single element itself if at position 0. |
| Every reversal makes the sum worse | The best improvement found is negative or 0, and the answer remains the original baseline sum. |
| The entire array itself is the best reversal | Correctly captured, since the maximum even length segment can span the whole array if its length is even. |
| All elements are equal | Reversing has no effect on the sum at all, correctly resulting in an improvement of exactly 0. |

### Interview Tips

This problem rewards recognizing the subtle but crucial parity argument, that only even length reversals matter, before even considering how to efficiently search for the best one. Explaining this parity insight clearly, then connecting it to a variant of the classic maximum subarray sum technique, demonstrates strong problem transformation skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed to maximize the sum at odd indices instead, think about how the sign transformation would simply flip which positions get negated.  
>   
> If they say can you also report which specific subarray achieves the best improvement, think about tracking the starting position alongside the running sums during the scan.  
>   
> If they say what if 2 separate reversals were allowed instead of just 1, think about how this would require considering combinations of 2 non overlapping or overlapping even length segments.

### Interview Follow up Questions

- How would you modify this approach to maximize the sum at odd indices instead of even indices?
- Can you report the actual subarray boundaries that achieve the best improvement, not just the improvement itself?
- What changes if up to 2 separate reversals were allowed instead of just 1?
- How would you solve this if the array were circular instead of linear?

### Pattern Connections

- Maximum subarray sum problems, a classic dynamic programming technique extended here with an additional length parity constraint.
- Parity based transformation problems, where recognizing which operations actually affect a target quantity based on parity dramatically simplifies the search space.
- Signed array reduction problems generally, where converting a structural question into a signed sum question enables reusing a well known optimization technique.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, processing the array in a single linear pass while tracking a constant number of running values.

---

## Final Summary

- Pattern: transforming the effect of a reversal into a signed array and applying a maximum subarray sum technique restricted to even length segments.
- Core Idea: only even length reversals affect the even index sum, and the best possible improvement is the maximum sum among all even length segments of a sign transformed array.
- Time: O(n) for the optimized method, O(n cubed) or O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: an odd length reversal leaves every element's index parity completely unchanged, making it entirely irrelevant to the even index sum.
- Interview Difficulty: hard, a clean example of a parity insight combined with a constrained maximum subarray sum technique.
- One line memory trick: negate even positions, find the best even length segment sum, add it if positive.

---

# Practice in the code editor

## Problem

You are given an array a of n integers. Indices of the array start from zero, so the elements are a_0, a_1, ..., a_(n-1).

You may reverse at most one subarray (a contiguous segment) of this array. Reversing the subarray with borders l and r turns a_l, a_(l+1), ..., a_r into a_r, a_(r-1), ..., a_l.

Your task is to choose the reversal so that the sum of elements on even positions of the resulting array is as large as possible, that is, the sum of a_0, a_2, ..., a_(2m) where 2m is the largest even index. You may also choose to reverse nothing.

Notes:
- Reversing a segment of odd length keeps every element on a position of the same parity, so only segments of even length can change the sum.
- The answer can exceed the range of a 32 bit integer.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n. The second line contains n integers a_0, a_1, ..., a_(n-1).

Output format:
For each test case print a single line with the maximum possible sum of elements on even positions after at most one reversal.

## Examples

**Example 1**

```
Input:  a = [3,1,2,1]
Output: 5
```

Without any reversal the even positions hold 3 and 2, giving 5. Every reversal of even length moves a smaller value onto an even position, so the best answer stays 5.
**Example 2**

```
Input:  a = [1,2,1,2,1]
Output: 5
```

The even positions initially sum to 1 + 1 + 1 = 3. Reverse a[0..3] = [1,2,1,2] to get [2,1,2,1,1]; the even positions now hold 2, 2 and 1, giving 5.

## Constraints

- `1 <= t <= 2 * 10^4`
- `1 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Only reversals covering an even length subarray affect the even index sum at all.

</details>

<details><summary>Hint 2</summary>

Build a signed array negating even positioned values.

</details>

<details><summary>Hint 3</summary>

Find the maximum sum among even length segments using running sums tracked by current length parity.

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
        int n;
        cin >> n;
        vector<long long> a(n);
        for (auto &x : a) cin >> x;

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
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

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
        n = int(input())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
4
3 1 2 1
```

Expected output:

```
5
```
**Test 2**

Input:

```
1
5
1 2 1 2 1
```

Expected output:

```
5
```

