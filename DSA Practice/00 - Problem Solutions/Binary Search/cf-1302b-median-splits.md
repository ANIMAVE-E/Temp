# Median Splits

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: binary-search, greedy, sortings, implementation · Category: Binary Search

> Decide if an array can be split into three parts whose median of medians is at most k, by checking two-of-three pairings using parity-split prefix sum minimums.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1302b-median-splits  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1302b-median-splits

## Problem Statement

The median of an array of m numbers is its ceil of m over 2, smallest element. You are given an array a of n integers and an integer k. Determine whether the array can be split into three contiguous, non-empty parts, using two cut points l and r with 1 less than or equal to l, less than r, less than n, such that the median of the three parts' individual medians is less than or equal to k.

![Splitting the array into three contiguous parts, we ask whether the median of their three medians can be kept small.](../images/cf-1302b-median-splits/1786229346118-193660244.png)

*Splitting the array into three contiguous parts, we ask whether the median of their three medians can be kept small.*

| Field | Detail |
|---|---|
| Problem Summary | Decide whether some way of splitting the array into three contiguous parts makes the median of the three part-medians at most k. |
| Input | Several test cases, each with n, k, and the array a. |
| Output | For each test case, YES if such a split exists, otherwise NO. |
| Constraints | n is up to 200000, and values are up to 1000000000. |
| Requirements | All three parts must be non-empty, and the split must use two increasing cut points strictly between the array's ends. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Threshold subarray existence using parity-split running minimums. |
| Difficulty | Advanced |
| Tags | Binary Search, Greedy, Sortings, Implementation |
| Interview Focus | Recognizing that the median of three medians is at most k exactly when at least two of the three parts individually have a median at most k, which turns the problem into a threshold-subarray search. |

---

## Understand the Problem

The median of exactly three numbers is at most k precisely when at least two of those three numbers are at most k, since sorting three values and taking the middle one only exceeds k if two or more of the values already exceed k. This means the entire problem reduces to deciding whether at least two of the three parts can simultaneously have a part-median at most k, without caring what the third part's median actually is.

> **A Simple Way to Picture This**
> 
> Picture three teams competing, each reporting whether their own performance meets a target. We do not need every team to meet the target, only a majority of two out of three. This turns the problem from tracking every team's exact score into simply asking whether at least two teams can be arranged to succeed together.

---

## Understand with Examples

### Example: a = 3 2 1, k = 2

With n equal to 3, the only possible split places each element into its own part, giving parts 3, 2, and 1, with medians 3, 2, and 1. The median of these three medians is 2, which is at most k, so the answer is YES.

![With only one possible split available, checking its three medians directly decides the answer.](../images/cf-1302b-median-splits/1786229348643-260094927.png)

*With only one possible split available, checking its three medians directly decides the answer.*

### Example: a = 10 7 12 16 3 15 6 11, k = 7

Splitting into 10, 7, then 12, 16, 3, 15, then 6, 11 gives part medians 7, 12, and 6. Sorting these medians gives 6, 7, 12, and the middle value is 7, which is at most k, so the answer is YES. Here parts one and three both have medians at most k, while the middle part's median exceeds k, but that does not matter since only two of the three parts needed to succeed.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: mark every element as plus 1 if it is at most k, or minus 1 otherwise. A part's median is at most k exactly when the sum of its marks is at least 1 if the part's length is odd, or at least 0 if the part's length is even.  
>   
> Observation 2: since only two of the three parts need to succeed, there are exactly three cases to consider, parts one and two succeeding, parts one and three succeeding, or parts two and three succeeding, and finding any one working case answers YES.  
>   
> Observation 3: for the case where parts one and three succeed, since the middle part is completely unconstrained, we simply need the smallest possible cut point where a prefix succeeds, and the largest possible cut point where a suffix succeeds, and check whether the prefix cut comes before the suffix cut.  
>   
> Observation 4: for the cases involving the middle part, whether a middle subarray succeeds depends on both its total mark sum and the parity of its length, and this can be checked efficiently by tracking, while sweeping through the array, the smallest prefix sum seen so far separately for even and odd starting positions.

![Splitting into plus and minus marks turns the median condition into a sum threshold that depends on the part's length parity.](../images/cf-1302b-median-splits/1786229350609-269698633.png)

*Splitting into plus and minus marks turns the median condition into a sum threshold that depends on the part's length parity.*

This turns the whole problem into computing three independent checks, one for each pairing of two parts, each solvable with a single linear sweep using prefix sums and a small amount of parity bookkeeping.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible pair of cut points directly, compute all three part medians exactly, and check whether their median is at most k.

### Step by step algorithm

- Try every possible first cut point l, from 1 up to n minus 2.
- For each choice of l, try every possible second cut point r, from l plus 1 up to n minus 1.
- For each pair of cut points, extract the three parts, sort each one to find its median, then find the median of the three medians.
- Report YES the moment any pair of cut points achieves a median of medians at most k, otherwise report NO after trying every pair.

![Testing every possible pair of cut points and computing exact medians eventually finds a valid split, if one exists, but at large cost.](../images/cf-1302b-median-splits/1786229352676-2280263.png)

*Testing every possible pair of cut points and computing exact medians eventually finds a valid split, if one exists, but at large cost.*

**python**

```python
def median_of(sub):
    s = sorted(sub)
    idx = -(-len(sub) // 2)
    return s[idx - 1]


def brute_force(n, k, a):
    for l in range(1, n - 1):
        for r in range(l + 1, n):
            parts = [a[0:l], a[l:r], a[r:n]]
            meds = sorted(median_of(p) for p in parts)
            if meds[1] <= k:
                return True
    return False
```

**java**

```java
static boolean bruteForce(int n, int k, int[] a) {
    // Try every pair of cut points, compute the three part medians exactly,
    // and check whether their median is at most k.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(int n, int k, vector<int>& a) {
    // Try every pair of cut points, compute the three part medians exactly,
    // and check whether their median is at most k.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return false;
}
```

### Why the code is written this way

- Every pair of cut points is tried directly, covering every possible way to split the array into three parts.
- Each part is sorted fresh to find its exact median for that specific split.
- The search stops the instant a working pair of cut points is found.

---

## Analyze the Brute Force

This method is correct, since it checks every possible split directly. But there are roughly n squared pairs of cut points, and sorting each of the three parts for every pair takes additional time, making this approach far too slow for arrays with up to 200000 elements.

> **Time and Space Complexity**
> 
> Time: O(n cubed log n) in the worst case, considering every pair of cut points and sorting each part.  
> Space: O(n) for storing each candidate split's parts.

The brute force wastes enormous effort recomputing exact medians for every possible split. Recognizing that only a threshold condition, not the exact median value, ever matters removes almost all of this redundant work.

---

## Optimize the Solution

Convert the array into a sequence of plus 1 and minus 1 marks based on whether each element is at most k, then check each of the three possible pairings of two succeeding parts using prefix sums and parity-based running minimums.

- Convert every element to plus 1 if it is at most k, or minus 1 otherwise, and build a prefix sum array over these marks.
- For the pairing where the first and third parts must succeed, find the smallest cut point where a prefix succeeds and the largest cut point where a suffix succeeds, then check if the prefix cut comes before the suffix cut.
- For the pairing where the first and second parts must succeed, sweep through possible second cut points, tracking the smallest prefix sum seen so far among valid first-part cut points, separated by whether that cut point's position is even or odd, and check the parity-appropriate threshold at each step.
- For the pairing where the second and third parts must succeed, sweep in a similar way, tracking the smallest prefix sum seen so far at every position, again separated by parity, and check against the threshold whenever a valid suffix cut point is found.
- Report YES if any of the three pairings succeeds, otherwise report NO.

---

## Optimized Solution

### Dry run for a = 10 7 12 16 3 15 6 11, k = 7

Marking each element as plus 1 if at most 7, or minus 1 otherwise, gives minus 1, plus 1, minus 1, minus 1, plus 1, minus 1, plus 1, minus 1. Checking the pairing where the first and third parts must succeed, the smallest prefix cut point where the prefix succeeds turns out to be at position 2, since the parts 10, 7 has median 7, at most k. The largest suffix cut point where the suffix succeeds turns out to be at position 6, since the part 6, 11 has median 6, at most k. Since the prefix cut point 2 comes before the suffix cut point 6, this pairing succeeds, matching the expected YES answer.

### Why This Works

Since a part's median is at most k exactly when its plus and minus marks sum to at least 1 for an odd length or at least 0 for an even length, checking whether some subarray meets this sum threshold becomes a search for a starting point whose prefix sum is small enough relative to the ending point's prefix sum, and this threshold depends only on whether the starting and ending points share the same or different parity. Tracking the smallest prefix sum separately for even and odd positions while sweeping through the array captures both possible threshold cases in a single pass, without ever needing to check every possible starting point individually for every possible ending point.

![Tracking the smallest prefix sum separately by position parity lets every possible middle-part ending point be checked in constant time.](../images/cf-1302b-median-splits/1786229354758-795802290.png)

*Tracking the smallest prefix sum separately by position parity lets every possible middle-part ending point be checked in constant time.*

### Code walkthrough

**python**

```python
def solve(n, k, a):
    b = [1 if x <= k else -1 for x in a]
    S = [0] * (n + 1)
    for i in range(1, n + 1):
        S[i] = S[i - 1] + b[i - 1]

    def pre_ok(l):
        need = 1 if l % 2 == 1 else 0
        return S[l] >= need

    def suf_ok(r):
        m = n - r
        need = 1 if m % 2 == 1 else 0
        return S[n] - S[r] >= need

    L = next((l for l in range(1, n - 1) if pre_ok(l)), None)
    R = next((r for r in range(n - 1, 1, -1) if suf_ok(r)), None)
    if L is not None and R is not None and L < R:
        return True

    INF = float("inf")
    min_same = [INF, INF]
    for r in range(2, n):
        l = r - 1
        if pre_ok(l):
            p = l % 2
            min_same[p] = min(min_same[p], S[l])
        rp = r % 2
        dp = 1 - rp
        if min_same[rp] <= S[r] or min_same[dp] <= S[r] - 1:
            return True

    min_any = [INF, INF]
    for r in range(2, n):
        j = r - 1
        p = j % 2
        min_any[p] = min(min_any[p], S[j])
        if suf_ok(r):
            rp = r % 2
            dp = 1 - rp
            if min_any[rp] <= S[r] or min_any[dp] <= S[r] - 1:
                return True

    return False
```

**java**

```java
static boolean solve(int n, int k, int[] a) {
    int[] b = new int[n];
    for (int i = 0; i < n; i++) b[i] = a[i] <= k ? 1 : -1;
    long[] S = new long[n + 1];
    for (int i = 1; i <= n; i++) S[i] = S[i - 1] + b[i - 1];

    int L = -1;
    for (int l = 1; l <= n - 2; l++) {
        long need = (l % 2 == 1) ? 1 : 0;
        if (S[l] >= need) { L = l; break; }
    }
    int R = -1;
    for (int r = n - 1; r >= 2; r--) {
        int m = n - r;
        long need = (m % 2 == 1) ? 1 : 0;
        if (S[n] - S[r] >= need) { R = r; break; }
    }
    if (L != -1 && R != -1 && L < R) return true;

    long INF = Long.MAX_VALUE / 2;
    long[] minSame = {INF, INF};
    for (int r = 2; r <= n - 1; r++) {
        int l = r - 1;
        long need = (l % 2 == 1) ? 1 : 0;
        if (S[l] >= need) {
            int p = l % 2;
            minSame[p] = Math.min(minSame[p], S[l]);
        }
        int rp = r % 2, dp = 1 - rp;
        if (minSame[rp] <= S[r] || minSame[dp] <= S[r] - 1) return true;
    }

    long[] minAny = {INF, INF};
    for (int r = 2; r <= n - 1; r++) {
        int j = r - 1;
        int p = j % 2;
        minAny[p] = Math.min(minAny[p], S[j]);
        int m = n - r;
        long need = (m % 2 == 1) ? 1 : 0;
        if (S[n] - S[r] >= need) {
            int rp = r % 2, dp = 1 - rp;
            if (minAny[rp] <= S[r] || minAny[dp] <= S[r] - 1) return true;
        }
    }
    return false;
}
```

**cpp**

```cpp
bool solve(int n, int k, vector<int>& a) {
    vector<int> b(n);
    for (int i = 0; i < n; i++) b[i] = a[i] <= k ? 1 : -1;
    vector<long long> S(n + 1, 0);
    for (int i = 1; i <= n; i++) S[i] = S[i - 1] + b[i - 1];

    int L = -1;
    for (int l = 1; l <= n - 2; l++) {
        long long need = (l % 2 == 1) ? 1 : 0;
        if (S[l] >= need) { L = l; break; }
    }
    int R = -1;
    for (int r = n - 1; r >= 2; r--) {
        int m = n - r;
        long long need = (m % 2 == 1) ? 1 : 0;
        if (S[n] - S[r] >= need) { R = r; break; }
    }
    if (L != -1 && R != -1 && L < R) return true;

    const long long INF = LLONG_MAX / 2;
    long long minSame[2] = {INF, INF};
    for (int r = 2; r <= n - 1; r++) {
        int l = r - 1;
        long long need = (l % 2 == 1) ? 1 : 0;
        if (S[l] >= need) minSame[l % 2] = min(minSame[l % 2], S[l]);
        int rp = r % 2, dp = 1 - rp;
        if (minSame[rp] <= S[r] || minSame[dp] <= S[r] - 1) return true;
    }

    long long minAny[2] = {INF, INF};
    for (int r = 2; r <= n - 1; r++) {
        int j = r - 1;
        minAny[j % 2] = min(minAny[j % 2], S[j]);
        int m = n - r;
        long long need = (m % 2 == 1) ? 1 : 0;
        if (S[n] - S[r] >= need) {
            int rp = r % 2, dp = 1 - rp;
            if (minAny[rp] <= S[r] || minAny[dp] <= S[r] - 1) return true;
        }
    }
    return false;
}
```

---

## Further Optimization (If Possible)

Each of the three pairing checks already runs in a single linear pass over the array using only constant extra work per position. Since every element must be inspected at least once to know the answer, this is already the fastest possible approach.

> **Why There Is Only One Real Rule Here**
> 
> Once the prefix sums and their parity-split running minimums are tracked, every possible cut point pairing is checked in constant time. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every pair of cut points) | O(n cubed log n) | O(n) | Correct but far too slow for the given constraints. |
| Optimized (parity-split running minimums) | O(n) | O(n) | The expected answer, three linear sweeps using prefix sums. |

---

## Key Takeaways

The core idea is that the median of three medians is at most k exactly when two of the three parts individually succeed, and each of the three possible pairings can be checked efficiently using prefix sums and running minimums split by position parity.

### Common Mistakes

- Forgetting that the median condition only needs at least two of the three parts to succeed, not all three.
- Using the wrong threshold, treating every subarray as needing a sum of at least 1 regardless of its length's parity.
- Mixing up which parity of starting position corresponds to which threshold when checking the middle-part pairings.
- Forgetting to check all three pairings, missing a valid split that only works through the middle part.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 3 | Only one possible split exists, checking it directly is equivalent to the general algorithm. |
| Every element is at most k | Every possible split trivially succeeds, since every part's median is at most k. |
| No element is at most k | No split can ever succeed, since every part's median exceeds k. |
| A valid split only works through the middle part pairing | The parity-split running minimum check specifically catches this case. |

### Interview Tips

This problem rewards recognizing the reduction from a three-way median condition down to a simpler two-out-of-three threshold condition, and then further recognizing that a length-parity-dependent sum threshold can still be checked efficiently by splitting a running minimum tracker by position parity. Explaining this two-step reduction clearly shows a strong grasp of how seemingly complex conditions often decompose into simpler, independently checkable pieces.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the array needed to be split into four parts instead of three, think about how the two-out-of-three simplification would need to generalize to a majority-based condition over four parts.  
>   
> If they say can you also report the actual cut points achieving a valid split, think about tracking not just the minimum prefix sum but also which position achieved it during each sweep.  
>   
> If they say what if k could vary between the three parts, think about how the plus and minus mark conversion would need to be recomputed separately for each part's own threshold.

### Interview Follow up Questions

- How would you also report the actual cut points l and r that achieve a valid split?
- What changes if the array needed to be split into four or more parts with a similar median condition?
- Can you adapt this approach if the threshold k were different for each of the three parts?
- How would you solve this if you needed to answer many queries about different subarrays of the same array?

### Pattern Connections

- Threshold subarray existence problems, where a sum condition depending on length parity is checked using parity-split running minimums.
- Majority-of-conditions problems, where only some subset of several conditions needs to hold, simplifying a seemingly strict requirement.
- Prefix sum and running minimum problems, where converting values to plus and minus marks turns a counting condition into a sum condition solvable in linear time.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, using prefix sums and three linear sweeps with parity-split running minimums.

---

## Final Summary

- Pattern: threshold subarray existence using parity-split running minimums.
- Core Idea: the median of three medians is at most k exactly when two of the three parts succeed, and each pairing can be checked in linear time using prefix sums and parity-based running minimums.
- Time: O(n) for the optimized method. O(n cubed log n) for the brute force.
- Space: O(n) for the optimized method, to store prefix sums.
- Most Important Observation: a subarray's median-at-most-k condition depends on both its total mark sum and the parity of its length, which can be tracked separately during a single sweep.
- Interview Difficulty: hard, a strong example of decomposing a three-way condition into independently checkable pairings.
- One line memory trick: two of three parts must succeed, and each pairing reduces to a parity-aware sum threshold check.

---

# Practice in the code editor

## Problem

The median of an array b_1, b_2, ..., b_m, written med(b), is the ceil(m / 2)-th smallest element of b. For example, the median of [3, 1, 2] is 2 and the median of [4, 1] is 1 (the first smallest of two elements).

You are given an array a of n integers and an integer k. Determine whether there exists a pair of indices 1 <= l < r < n such that

med(med(a_1, ..., a_l), med(a_{l+1}, ..., a_r), med(a_{r+1}, ..., a_n)) <= k.

In other words, split a into a prefix, a middle part and a suffix, all non-empty, take the median of each part, and then take the median of these three medians. You need to decide whether some split makes this final value at most k.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each test case takes two lines: the first contains two integers n and k, and the second contains n integers a_1, a_2, ..., a_n.

Output format: for each test case print one line with YES if such a pair (l, r) exists, otherwise NO.

## Examples

**Example 1**

```
Input:  t = 6, cases = [[n = 3, k = 2, a = [3,2,1]], [n = 3, k = 1, a = [3,2,1]], [n = 6, k = 3, a = [8,5,3,1,6,4]], [n = 8, k = 7, a = [10,7,12,16,3,15,6,11]], [n = 6, k = 8, a = [7,11,12,4,9,17]], [n = 3, k = 500000000, a = [1000,1000000000,1000]]]
Output: [YES,NO,NO,YES,YES,YES]
```

Case 1: the only split is [3] | [2] | [1], with medians 3, 2, 1 and final median 2  1, so NO. Case 3: no split of [8,5,3,1,6,4] makes the median of medians at most 3. Case 4: the split [10,7] | [12,16] | [3,15,6,11] has medians 7, 12 and 6, whose median is 7 <= 7, so YES. Case 5: the split [7,11] | [12,4] | [9,17] has medians 7, 4 and 9, whose median is 7 <= 8. Case 6: [1000] | [1000000000] | [1000] has medians 1000, 1000000000, 1000 and final median 1000 <= 500000000.

## Constraints

- `1 <= t <= 10^4`
- `3 <= n <= 2 * 10^5`
- `1 <= k <= 10^9`
- `1 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

The median of three numbers is at most k exactly when at least two of them are at most k.

</details>

<details><summary>Hint 2</summary>

Mark each element as +1 if it is at most k, or -1 otherwise. A part's median is at most k when its mark sum meets a threshold depending on its length's parity.

</details>

<details><summary>Hint 3</summary>

Check three cases: parts 1 and 3 succeed (independent, use the earliest valid prefix and latest valid suffix), or parts 1 and 2 succeed, or parts 2 and 3 succeed (both checkable in one linear sweep using parity-split running minimums of the prefix sum).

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
        int n, k;
        cin >> n >> k;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
        // Check the three pairings using prefix sums and parity-split running minimums.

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
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int n = Integer.parseInt(st.nextToken());
            int k = Integer.parseInt(st.nextToken());
            StringTokenizer st2 = new StringTokenizer(sc.nextLine());
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = Integer.parseInt(st2.nextToken());

            // Write your solution here.
            // Check the three pairings using prefix sums and parity-split running minimums.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, k = map(int, input().split())
        a = list(map(int, input().split()))

        # Write your solution here.
        # Check the three pairings using prefix sums and parity-split running minimums.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [n, k] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Check the three pairings using prefix sums and parity-split running minimums.
}

```

## Sample test cases

**Test 1**

Input:

```
6
3 2
3 2 1
3 1
3 2 1
6 3
8 5 3 1 6 4
8 7
10 7 12 16 3 15 6 11
6 8
7 11 12 4 9 17
3 500000000
1000 1000000000 1000
```

Expected output:

```
YES
NO
NO
YES
YES
YES
```

