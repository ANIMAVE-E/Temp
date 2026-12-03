# Robin Hood in Town

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: binary-search, sorting, math · Category: Binary Search

> Find the minimum gold added to the richest person so that more than half the town falls below half the average wealth, using binary search or a direct sorted formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1364b-robin-hood-in-town  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1364b-robin-hood-in-town

## Problem Statement

There are n people in a town, the i-th person holding a[i] gold. The richest person finds a pot of gold and may add any non-negative amount x to their own wealth. A person is unhappy if their wealth is strictly less than half of the average wealth of the town, where the average is the total wealth divided by n. Find the minimum value of x so that strictly more than half of the n people are unhappy, or report that it is impossible.

![Only the richest person's wealth grows, everyone else stays exactly as they were.](../images/cf-1364b-robin-hood-in-town/1786230024021-683455570.png)

*Only the richest person's wealth grows, everyone else stays exactly as they were.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum gold x added to the richest person so that more than half the town becomes unhappy, defined as wealth below half the average. |
| Input | Several test cases, each with n followed by n wealth values. |
| Output | For each test case, the minimum x, or -1 if impossible. |
| Constraints | n is up to 200000 total across test cases, and each wealth value is up to 1000000. |
| Requirements | Only the person holding the maximum wealth receives the extra gold, chosen once per test case. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Monotonic threshold search, solvable with binary search or a direct sorted formula. |
| Difficulty | Intermediate |
| Tags | Binary Search, Sorting, Math |
| Interview Focus | Recognizing that increasing x can only ever increase the number of unhappy people, never decrease it, which is exactly the property that makes binary search valid. |

---

## Understand the Problem

Adding gold to the richest person raises the total wealth, which raises the average, which raises the unhappiness threshold for everyone else. Nobody else's wealth changes, so as the threshold rises, people cross below it one at a time, moving from happy to unhappy, and once someone is unhappy at a given x, they stay unhappy for every larger x too. This one-directional crossing is the key structural fact that makes the problem tractable.

> **A Simple Way to Picture This**
> 
> Picture the threshold as rising water. Every person stands at a fixed height equal to their wealth. As the water level rises, people below it get flooded, one by one from the shortest to the tallest, and once flooded they never rise back above the water. We just need to find the smallest water level, controlled indirectly through x, at which more than half the people are underwater.

---

## Understand with Examples

### Example: n = 4, a = 1 2 3 4

The total is 10, so with x added the average is (10+x)/4, and the unhappiness threshold is (10+x)/8. We need at least 3 of the 4 people unhappy, since more than half of 4 means at least 3. Testing x = 15, the average becomes 25/4 and the threshold becomes 25/8, which is 3.125. Comparing each original wealth value 1, 2, 3, 4 against 3.125, three of them, 1, 2 and 3, fall below it, giving exactly 3 unhappy people, satisfying the requirement. No smaller x achieves this, so the answer is 15.

![Raising the threshold to 3.125 pulls three of the four people below the unhappiness line.](../images/cf-1364b-robin-hood-in-town/1786230025962-39954118.png)

*Raising the threshold to 3.125 pulls three of the four people below the unhappiness line.*

### Example: n = 2, a = 2 19

With only 2 people, more than half means both must be unhappy. But the richest person is the one receiving the extra gold, and their wealth only grows, so they can never fall below a threshold that depends on their own contribution to the average. This makes it structurally impossible whenever both people would need to be unhappy at once, so the answer is -1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the richest person, the one receiving x, can never become unhappy themselves, since their own wealth only grows while contributing to the average that defines the threshold.  
>   
> Observation 2: as x increases, the threshold (S+x)/(2n) increases, and since every other person's wealth stays fixed, the number of people below the threshold can only stay the same or grow, never shrink.  
>   
> Observation 3: this one-directional growth is exactly what binary search needs, since we are searching for the smallest x where a monotonic condition first becomes true.  
>   
> Observation 4: for a fixed x, checking how many people are unhappy just means comparing every wealth value against a single computed threshold, an O(n) check.

![As x grows the threshold only ever rises, so the unhappy count only ever grows, never shrinks.](../images/cf-1364b-robin-hood-in-town/1786230027664-92860090.png)

*As x grows the threshold only ever rises, so the unhappy count only ever grows, never shrinks.*

This turns the problem into searching for the minimum x where the count of unhappy people first exceeds half of n, using a monotonic yes or no check at each candidate x.

---

## Brute Force Solution

The most direct way to solve this is to try every possible value of x starting from 0 upward, and for each one check whether more than half the town is unhappy, stopping at the first x that works.

### Step by step algorithm

- Compute the total wealth S and locate the maximum wealth value M.
- For x starting at 0 and increasing by 1 each time, compute the new total S+x and the threshold (S+x)/(2n).
- Count how many of the n people, including the modified richest person, have wealth below that threshold.
- Stop and report the first x where this count exceeds n/2, or give up after a very large number of tries and report -1.

![Trying x one at a time from zero upward eventually finds the first value that satisfies the condition.](../images/cf-1364b-robin-hood-in-town/1786230029253-254588979.png)

*Trying x one at a time from zero upward eventually finds the first value that satisfies the condition.*

**python**

```python
def is_enough(a, s, n, x):
    threshold_double = 2 * n * 1  # comparing 2*n*value < s+x to avoid fractions
    total = s + x
    count = 0
    for v in a:
        if 2 * n * v < total:
            count += 1
    return count * 2 > n


def brute_force(a):
    n = len(a)
    s = sum(a)
    x = 0
    while x <= 4 * 10**12:
        if is_enough(a, s, n, x):
            return x
        x += 1
    return -1
```

**java**

```java
static boolean isEnough(long[] a, long s, int n, long x) {
    long total = s + x;
    int count = 0;
    for (long v : a) {
        if (2L * n * v < total) count++;
    }
    return count * 2 > n;
}

static long bruteForce(long[] a) {
    int n = a.length;
    long s = 0;
    for (long v : a) s += v;
    for (long x = 0; x <= 4_000_000_000_000L; x++) {
        if (isEnough(a, s, n, x)) return x;
    }
    return -1;
}
```

**cpp**

```cpp
bool isEnough(vector<long long>& a, long long s, int n, long long x) {
    long long total = s + x;
    int count = 0;
    for (long long v : a) {
        if (2LL * n * v < total) count++;
    }
    return count * 2 > n;
}

long long bruteForce(vector<long long>& a) {
    int n = a.size();
    long long s = 0;
    for (long long v : a) s += v;
    for (long long x = 0; x <= 4000000000000LL; x++) {
        if (isEnough(a, s, n, x)) return x;
    }
    return -1;
}
```

### Why the code is written this way

- The comparison 2*n*v < s+x avoids fractions entirely by multiplying both sides by 2n instead of dividing.
- Every candidate x requires a fresh O(n) scan to recount how many people are currently unhappy.
- The search stops the instant a working x is found, since we are looking for the smallest one.

---

## Analyze the Brute Force

This method is correct, since it literally checks every candidate x in increasing order and reports the first one that satisfies the condition. But the required x can be enormous, since wealth values reach a million and n reaches two hundred thousand, so trying every integer one at a time is far too slow.

> **Time and Space Complexity**
> 
> Time: O(n times X) where X is the number of candidate values of x tried, which can be astronomically large.  
> Space: O(1) extra beyond the input array.

The scan-every-x approach wastes enormous effort, since we already know the unhappy count only ever grows as x grows. That monotonic structure means we do not need to check every integer one by one.

---

## Optimize the Solution

Since the unhappy count is monotonic in x, never decreasing as x grows, we can binary search directly on the value of x instead of trying every integer. For each candidate x during the search, an O(n) check tells us whether it satisfies the condition, and we shrink the search range based on the answer.

- Set a search range for x from 0 up to a safely large upper bound, since the total wealth and n are both bounded.
- Repeatedly test the middle value of the current range using the O(n) unhappy count check.
- If the middle value satisfies the condition, it might not be the smallest one, so shrink the range to look for a smaller working x.
- If the middle value does not satisfy the condition, every smaller x also fails, so shrink the range to look only at larger values.
- When the range narrows to a single value, that value is the minimum x that works, or the search never succeeds meaning the answer is -1.

---

## Optimized Solution

### Dry run for 1 2 3 4

Total S is 10 and n is 4, so we need at least 3 people unhappy. Binary searching x between 0 and a large upper bound, checking the middle value each time, the search steadily narrows in on x = 15, since at x = 14 only 2 people are unhappy but at x = 15 exactly 3 people are unhappy, matching what we found by hand earlier.

### Why This Works

Binary search is valid here precisely because the unhappy count never decreases as x increases. This means the set of x values that satisfy the condition forms a single unbroken range from some minimum value up to infinity, and binary search can always find the exact boundary of such a range in logarithmic steps.

![Binary search narrows the range of possible x values by testing the midpoint each time.](../images/cf-1364b-robin-hood-in-town/1786230030775-980840644.png)

*Binary search narrows the range of possible x values by testing the midpoint each time.*

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    s = sum(a)

    def unhappy_count(x):
        total = s + x
        return sum(1 for v in a if 2 * n * v < total)

    lo, hi = 0, 2 * 10**14
    if unhappy_count(hi) * 2 <= n:
        return -1
    while lo < hi:
        mid = (lo + hi) // 2
        if unhappy_count(mid) * 2 > n:
            hi = mid
        else:
            lo = mid + 1
    return lo
```

**java**

```java
static long solve(long[] a) {
    int n = a.length;
    long s = 0;
    for (long v : a) s += v;
    long lo = 0, hi = (long) 2e14;
    if (unhappyCount(a, s, n, hi) * 2 <= n) return -1;
    while (lo < hi) {
        long mid = lo + (hi - lo) / 2;
        if (unhappyCount(a, s, n, mid) * 2 > n) hi = mid;
        else lo = mid + 1;
    }
    return lo;
}

static int unhappyCount(long[] a, long s, int n, long x) {
    long total = s + x;
    int count = 0;
    for (long v : a) if (2L * n * v < total) count++;
    return count;
}
```

**cpp**

```cpp
long long unhappyCount(vector<long long>& a, long long s, int n, long long x) {
    long long total = s + x;
    int count = 0;
    for (long long v : a) if (2LL * n * v < total) count++;
    return count;
}

long long solve(vector<long long>& a) {
    int n = a.size();
    long long s = 0;
    for (long long v : a) s += v;
    long long lo = 0, hi = (long long)2e14;
    if (unhappyCount(a, s, n, hi) * 2 <= n) return -1;
    while (lo < hi) {
        long long mid = lo + (hi - lo) / 2;
        if (unhappyCount(a, s, n, mid) * 2 > n) hi = mid;
        else lo = mid + 1;
    }
    return lo;
}
```

---

## Further Optimization (If Possible)

The binary search runs in O(n log X) time, but a closed form removes the search entirely. Sort the array once, and notice that removing the richest person, the one who receives x, leaves the remaining n minus 1 people fixed. Among those fixed people, the ones with the smallest wealth become unhappy first, so we need the k-th smallest value, where k is n divided by 2 rounded down plus 1, to fall below the threshold. Solving that single inequality directly for x gives the answer in one pass after sorting, no repeated searching needed.

![Sorting once and solving directly for the needed threshold value replaces the entire binary search.](../images/cf-1364b-robin-hood-in-town/1786230032291-206145562.png)

*Sorting once and solving directly for the needed threshold value replaces the entire binary search.*

If n is 1 or 2, the answer is always -1, since more than half of the population can never exclude the richest person who is immune to becoming unhappy. Otherwise, letting the array be sorted ascending as b, and k equal n divided by 2 rounded down plus 1, the minimum x is 2 times n times b at position k minus 1, minus the total sum, plus 1, floored at 0 if that value is negative.

**python**

```python
def solve_fast(a):
    n = len(a)
    if n <= 2:
        return -1
    s = sum(a)
    b = sorted(a)
    k = n // 2 + 1
    x = 2 * n * b[k - 1] - s + 1
    return max(0, x)
```

**java**

```java
static long solveFast(long[] a) {
    int n = a.length;
    if (n <= 2) return -1;
    long s = 0;
    for (long v : a) s += v;
    long[] b = a.clone();
    Arrays.sort(b);
    int k = n / 2 + 1;
    long x = 2L * n * b[k - 1] - s + 1;
    return Math.max(0, x);
}
```

**cpp**

```cpp
long long solveFast(vector<long long> a) {
    int n = a.size();
    if (n <= 2) return -1;
    long long s = 0;
    for (long long v : a) s += v;
    sort(a.begin(), a.end());
    int k = n / 2 + 1;
    long long x = 2LL * n * a[k - 1] - s + 1;
    return max(0LL, x);
}
```

> **Why There Is Only One Real Rule Here**
> 
> The whole search collapses into finding one specific rank in the sorted array and solving a single linear inequality, since the unhappy people are always exactly the smallest values once the threshold is fixed.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every x) | O(n times X) | O(1) extra | Correct but far too slow, X can be enormous. |
| Binary search on x | O(n log X) | O(1) extra | A strong, general answer showing the monotonic structure clearly. |
| Direct sorted formula | O(n log n) | O(n) for the sorted copy | The fastest and cleanest, ideal once the k-th smallest insight is spotted. |

---

## Key Takeaways

The core idea is that only the richest person's wealth changes, so the unhappiness threshold rises monotonically with x, and the number of unhappy people among everyone else can only grow, never shrink, making both binary search and a direct sorted formula valid.

### Common Mistakes

- Using floating point division for the threshold instead of cross multiplying, which can introduce precision errors at the boundary.
- Forgetting that the richest person, the one receiving x, can never become unhappy themselves.
- Miscounting more than half as at least half, off by one in the required unhappy count.
- Not special-casing n equal to 1 or 2, where the answer is always -1 regardless of the wealth values.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | Always -1, since the only person is the one receiving the gold. |
| n equals 2 | Always -1, since both people would need to be unhappy, including the one receiving the gold. |
| Already more than half unhappy at x = 0 | The answer is 0, no gold needs to be added. |
| Multiple people share the maximum wealth | Any one of them can be chosen to receive x, the answer is unaffected by which one. |

### Interview Tips

This problem is a clean example of spotting monotonic structure hidden inside a real-world sounding condition. Framing the solution around the observation that the unhappy count never decreases as x grows is the key insight interviewers look for, and moving from a binary search to a closed form formula afterward shows a deeper understanding of exactly which rank in the sorted array controls the answer.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the pot of gold could be split among multiple people instead of just the richest, think about how the monotonic structure might break since more than one value would be changing at once.  
>   
> If they say can you avoid sorting entirely, think about using a selection algorithm to find the k-th smallest value in linear time instead.  
>   
> If they say what if the unhappiness condition used a different fraction than one half, think about how the required rank k would shift accordingly.

### Interview Follow up Questions

- How would you find the minimum x using a linear time selection algorithm instead of sorting?
- What changes if gold could be added to any person, not just the richest one?
- How would the formula change if a person were unhappy below one third of the average instead of one half?
- Can you prove why the richest person, after receiving x, can never become unhappy themselves?

### Pattern Connections

- Binary search on the answer, whenever a yes or no condition is monotonic in some search variable.
- Rank-based threshold problems, where a specific sorted position determines feasibility.
- Any problem involving an average shifting due to a single controlled change to one element.

> **Complexity Summary**
> 
> The binary search method runs in O(n log X) time. The direct sorted formula runs in O(n log n) time. Both use O(n) or less extra space.

---

## Final Summary

- Pattern: monotonic threshold search, solvable with binary search or a direct sorted formula.
- Core Idea: only the richest person's wealth changes, so the unhappiness threshold rises monotonically with x, making the unhappy count monotonic too.
- Time: O(n log n) for the direct sorted formula. O(n log X) for binary search. O(n times X) for brute force.
- Space: O(n) for the sorted copy, or O(1) extra for binary search alone.
- Most Important Observation: the richest person can never become unhappy themselves, and the k-th smallest value among everyone else determines the answer.
- Interview Difficulty: medium, a strong example of recognizing monotonic structure and translating it into either binary search or a closed form.
- One line memory trick: find the smallest value that must fall below a rising threshold, and solve for x directly.

---

# Practice in the code editor

## Problem

There are n people living in a town. The wealth of the i-th person is a_i gold. The richest person has just found an extra pot of gold: choose one person j whose wealth a_j is the maximum of the array (if several people share the maximum, any one of them) and change a_j to a_j + x, where x is a non negative integer, the amount of gold in the pot.

A person is unhappy if their wealth is strictly less than half of the average wealth. The average wealth is the total wealth divided by n, taken as a real number. So person i is unhappy exactly when a_i < (sum of all wealth) / (2 * n), which is the same as 2 * n * a_i < sum.

If strictly more than half of the population, that is more than n / 2 people, are unhappy, Robin Hood will appear. Find the minimum value of x for which Robin Hood appears, or print -1 if it is impossible.

Notes:
- The sum used for the average already includes the extra x gold.
- The person who receives the gold can never be unhappy, so when n is 1 or 2 the answer is always -1.
- x = 0 is allowed, so if more than half of the people are already unhappy the answer is 0.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
For each test case print a single line with the minimum x, or -1 if Robin Hood can never appear.

## Examples

**Example 1**

```
Input:  t = 6, cases: [2], [2,19], [1,3,20], [1,2,3,4], [1,2,3,4,5], [1,2,1,1,1,25]
Output: -1
-1
0
15
16
0
```

Case 1: one person can never be unhappy, answer -1. Case 2: two unhappy people are needed but the richest one can never be unhappy, answer -1. Case 3: sum 24, average 8, half of it is 4; people with 1 and 3 are unhappy, 2 > 1.5, answer 0. Case 4: with x = 15 the sum is 25, half the average is 3.125 and 3 people are unhappy (3 > 2); with x = 14 only 2 are unhappy, so the answer is 15. Case 5: with x = 16 the sum is 31, half the average is 3.1 and 3 people are unhappy (3 > 2.5), answer 16. Case 6: sum 31, half the average is about 2.58 and 5 of 6 people are unhappy, answer 0.
**Example 2**

```
Input:  t = 1, cases: [1,1,1,1,1,1,100]
Output: 0
```

The sum is 106 and half of the average is 106 / 14, about 7.57. The six people with 1 gold are unhappy, and 6 > 3.5, so no extra gold is needed and the answer is 0.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^6`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

The richest person, the one receiving x, can never become unhappy themselves.

</details>

<details><summary>Hint 2</summary>

As x grows, the unhappiness threshold only ever rises, so the unhappy count only ever grows.

</details>

<details><summary>Hint 3</summary>

Sort the array and find the k-th smallest value, where k = n/2 + 1, then solve directly for the minimum x.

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
        // Sort, find the k-th smallest (k = n/2 + 1), solve for minimum x.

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
            int n = Integer.parseInt(sc.nextLine().trim());
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = Long.parseLong(st.nextToken());

            // Write your solution here.
            // Sort, find the k-th smallest (k = n/2 + 1), solve for minimum x.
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
        # Sort, find the k-th smallest (k = n // 2 + 1), solve for minimum x.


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
  // Sort, find the k-th smallest (k = Math.floor(n/2) + 1), solve for minimum x.
}

```

## Sample test cases

**Test 1**

Input:

```
6
1
2
2
2 19
3
1 3 20
4
1 2 3 4
5
1 2 3 4 5
6
1 2 1 1 1 25
```

Expected output:

```
-1
-1
0
15
16
0
```

