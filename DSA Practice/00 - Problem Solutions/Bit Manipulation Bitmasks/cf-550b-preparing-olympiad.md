# Preparing Olympiad

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: bitmasks, brute-force, implementation · Category: Bit Manipulation Bitmasks

> Count subsets of problems meeting a size, total difficulty range, and hardest-easiest gap requirement, using direct bitmask enumeration over the small number of problems.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-550b-preparing-olympiad  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-550b-preparing-olympiad

## Problem Statement

You have n problems, the i-th with difficulty c[i]. A problemset for a contest must use at least 2 of these problems, must have a total difficulty between l and r inclusive, and the difference between the hardest and easiest chosen problem must be at least x. Count the number of ways to choose such a problemset.

![Every subset of problems either satisfies all three conditions together or fails at least one of them.](../images/cf-550b-preparing-olympiad/1786262113492-857614042.png)

*Every subset of problems either satisfies all three conditions together or fails at least one of them.*

| Field | Detail |
|---|---|
| Problem Summary | Count subsets of at least 2 problems whose total difficulty lies within a range and whose hardest-easiest gap meets a minimum threshold. |
| Input | Four integers n, l, r, x, followed by n problem difficulties. |
| Output | The number of valid problemsets. |
| Constraints | n is at most 15, l and r are up to 1000000000, and difficulties are up to 1000000. |
| Requirements | Every valid problemset must use at least 2 problems. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bitmask enumeration over small subsets. |
| Difficulty | Beginner |
| Tags | Bitmasks, Brute Force, Implementation |
| Interview Focus | Recognizing that with only up to 15 problems, every possible subset can be represented as a small bitmask and checked directly against all three conditions. |

---

## Understand the Problem

Since there are at most 15 problems, every possible subset of them can be represented as a bitmask with at most 15 bits, one bit per problem indicating whether it is included. There are at most 2 raised to the 15th power such subsets, a little over 32000, small enough to check every single one directly against the three required conditions, size at least 2, total difficulty within range, and a large enough gap between the hardest and easiest chosen problem.

> **A Simple Way to Picture This**
> 
> Picture a row of 15 light switches, one per problem, each either on, meaning included, or off, meaning excluded. There are only a modest number of possible switch combinations, few enough to flip through every single one, checking each resulting selection against the three rules for a valid contest problemset.

---

## Understand with Examples

### Example: n = 3, l = 5, r = 6, x = 1, difficulties 1 2 3

Checking the subset containing problems with difficulty 2 and 3, the total is 5, within the range 5 to 6, and the gap between them is 1, meeting the minimum of 1, so this subset qualifies. Checking the subset containing all three problems, the total is 6, within range, and the gap between the hardest, 3, and easiest, 1, is 2, meeting the minimum, so this subset also qualifies. These are the only two qualifying subsets, matching the expected answer of 2.

![Checking every possible subset directly reveals exactly which ones satisfy all three required conditions at once.](../images/cf-550b-preparing-olympiad/1786262115709-997402657.png)

*Checking every possible subset directly reveals exactly which ones satisfy all three required conditions at once.*

### Example: n = 5, l = 25, r = 35, x = 10, difficulties 10 10 20 10 20

Every subset consisting of exactly one problem with difficulty 10 and one problem with difficulty 20 has a total of 30, within range, and a gap of 10, meeting the minimum exactly. With three problems of difficulty 10 and two of difficulty 20, there are 3 times 2, which is 6, such pairs, matching the expected answer of 6.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since n is capped at 15, every possible subset of the problems can be represented directly as a bitmask, with each bit deciding whether that specific problem is included.  
>   
> Observation 2: there are at most 2 raised to the 15th power possible bitmasks, a small enough number to check every single one without any cleverness needed.  
>   
> Observation 3: for each candidate bitmask, the subset size, total difficulty, and the gap between the hardest and easiest included problem can all be computed directly by examining which bits are set.  
>   
> Observation 4: counting how many bitmasks satisfy all three required conditions at once, size at least 2, total difficulty within range, and a large enough gap, directly answers the question.

![Every bitmask directly determines a subset's size, total difficulty, and hardest-easiest gap all at once.](../images/cf-550b-preparing-olympiad/1786262117316-175614839.png)

*Every bitmask directly determines a subset's size, total difficulty, and hardest-easiest gap all at once.*

This turns the whole problem into enumerating every one of the at most 32768 possible bitmasks, checking each against all three conditions, and counting how many pass.

---

## Brute Force Solution

The direct way to solve this, given how small n is capped at, is to enumerate every possible non-empty bitmask over the n problems and check each one against the three required conditions.

### Step by step algorithm

- For every possible bitmask from 1 up to 2 raised to the n minus 1, representing one possible subset of problems.
- Collect the difficulties of every problem included in this subset, based on which bits are set.
- Check whether the subset has at least 2 problems, whether its total difficulty falls between l and r, and whether the gap between its hardest and easiest problem is at least x.
- Count this bitmask if all three conditions hold, and report the total count after checking every bitmask.

![Checking every possible bitmask directly against all three conditions finds every valid problemset.](../images/cf-550b-preparing-olympiad/1786262118934-104278929.png)

*Checking every possible bitmask directly against all three conditions finds every valid problemset.*

**python**

```python
def solve(n, l, r, x, c):
    count = 0
    for mask in range(1, 1 << n):
        chosen = [c[i] for i in range(n) if (mask >> i) & 1]
        if len(chosen) < 2:
            continue
        total = sum(chosen)
        if l <= total <= r and (max(chosen) - min(chosen)) >= x:
            count += 1
    return count
```

**java**

```java
static long solve(int n, long l, long r, long x, int[] c) {
    long count = 0;
    for (int mask = 1; mask < (1 << n); mask++) {
        int size = 0, mn = Integer.MAX_VALUE, mx = Integer.MIN_VALUE;
        long total = 0;
        for (int i = 0; i < n; i++) {
            if ((mask & (1 << i)) != 0) {
                size++;
                total += c[i];
                mn = Math.min(mn, c[i]);
                mx = Math.max(mx, c[i]);
            }
        }
        if (size >= 2 && total >= l && total <= r && (mx - mn) >= x) count++;
    }
    return count;
}
```

**cpp**

```cpp
long long solve(int n, long long l, long long r, long long x, vector<int>& c) {
    long long count = 0;
    for (int mask = 1; mask < (1 << n); mask++) {
        int size = 0, mn = INT_MAX, mx = INT_MIN;
        long long total = 0;
        for (int i = 0; i < n; i++) {
            if (mask & (1 << i)) {
                size++;
                total += c[i];
                mn = min(mn, c[i]);
                mx = max(mx, c[i]);
            }
        }
        if (size >= 2 && total >= l && total <= r && (mx - mn) >= x) count++;
    }
    return count;
}
```

### Why the code is written this way

- Every non-empty bitmask is tried directly, covering every possible non-empty subset of problems.
- The subset's size, total, minimum, and maximum are all computed together in a single scan over the bits of the current mask.
- A subset is only counted once all three conditions, size, total range, and gap, are confirmed to hold simultaneously.

---

## Analyze the Brute Force

This method is correct, since it checks every possible subset directly against all three required conditions. It is also already fast, since n is capped at 15, giving at most 32768 subsets to check, each taking time proportional to n, resulting in a small, bounded amount of total work.

> **Time and Space Complexity**
> 
> Time: O(2 raised to n times n), already fast given the small cap on n.  
> Space: O(n) for tracking the current subset's chosen difficulties.

Given how small n is capped at, this direct enumeration is already essentially the intended solution, and there is little practical benefit to optimizing further, since the total work is already minimal regardless of the specific input values.

---

## Optimize the Solution

Since the enumeration itself is already fast enough, the main refinement available is avoiding unnecessary repeated work inside the loop, such as tracking the running total, minimum, and maximum incrementally rather than rescanning the whole subset from scratch for every bitmask.

- For every possible bitmask, scan through the bit positions once, accumulating the total, minimum, and maximum difficulty as each set bit is encountered.
- Track the number of set bits alongside this accumulation to know the subset size.
- Check the three required conditions using these accumulated values.
- Count this bitmask if it passes, and report the total count after checking every bitmask.

---

## Optimized Solution

### Dry run for n = 4, l = 40, r = 50, x = 10, difficulties 10 20 30 25

Checking the subset containing difficulties 10 and 30, the total is 40, within range, and the gap is 20, meeting the minimum of 10, so this subset qualifies. Checking the subset containing difficulties 20 and 30, the total is 50, within range, and the gap is 10, exactly meeting the minimum, so this subset also qualifies. No other subset satisfies all three conditions simultaneously, giving a total of 2, matching the expected answer.

### Why This Works

Since every possible subset of the problems is represented exactly once as a distinct bitmask, and every bitmask is checked directly and completely against all three required conditions, no valid problemset is ever missed, and no invalid one is ever miscounted. The small cap on n guarantees this exhaustive check remains fast enough to run comfortably within the time limit.

![Checking every bitmask completely and directly guarantees every valid problemset is found exactly once.](../images/cf-550b-preparing-olympiad/1786262120564-298033098.png)

*Checking every bitmask completely and directly guarantees every valid problemset is found exactly once.*

### Code walkthrough

**python**

```python
def solve(n, l, r, x, c):
    count = 0
    for mask in range(1, 1 << n):
        size = 0
        total = 0
        mn = float("inf")
        mx = float("-inf")
        for i in range(n):
            if (mask >> i) & 1:
                size += 1
                total += c[i]
                mn = min(mn, c[i])
                mx = max(mx, c[i])
        if size >= 2 and l <= total <= r and (mx - mn) >= x:
            count += 1
    return count
```

**java**

```java
static long solve(int n, long l, long r, long x, int[] c) {
    long count = 0;
    for (int mask = 1; mask < (1 << n); mask++) {
        int size = 0, mn = Integer.MAX_VALUE, mx = Integer.MIN_VALUE;
        long total = 0;
        for (int i = 0; i < n; i++) {
            if ((mask & (1 << i)) != 0) {
                size++;
                total += c[i];
                mn = Math.min(mn, c[i]);
                mx = Math.max(mx, c[i]);
            }
        }
        if (size >= 2 && total >= l && total <= r && (mx - mn) >= x) count++;
    }
    return count;
}
```

**cpp**

```cpp
long long solve(int n, long long l, long long r, long long x, vector<int>& c) {
    long long count = 0;
    for (int mask = 1; mask < (1 << n); mask++) {
        int size = 0, mn = INT_MAX, mx = INT_MIN;
        long long total = 0;
        for (int i = 0; i < n; i++) {
            if (mask & (1 << i)) {
                size++;
                total += c[i];
                mn = min(mn, c[i]);
                mx = max(mx, c[i]);
            }
        }
        if (size >= 2 && total >= l && total <= r && (mx - mn) >= x) count++;
    }
    return count;
}
```

---

## Further Optimization (If Possible)

Given that n is capped at 15, the entire search space of 32768 bitmasks, each costing at most 15 operations to check, already finishes essentially instantly. There is no meaningful further speedup available here, since the search space itself is already as small as it needs to be.

> **Why This Rarely Needs Further Work**
> 
> With such a small cap on n, the direct bitmask enumeration is already essentially instant, leaving no real room or need for further optimization.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Bitmask enumeration | O(2 raised to n times n) | O(1) extra beyond loop variables | Simple, direct, and already fast enough given the small cap on n. |

---

## Key Takeaways

The core idea is that with only up to 15 problems, every possible subset can be represented as a small bitmask and checked directly against all three required conditions in a single exhaustive pass.

### Common Mistakes

- Forgetting to exclude subsets with fewer than 2 problems, which the problem explicitly disallows.
- Miscomputing the total difficulty, minimum, or maximum by not scanning every bit of the current mask correctly.
- Using the wrong comparison direction for the range check, mixing up which bound is l and which is r.
- Not using a wide enough data type for the total difficulty, since l and r can reach up to a billion.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | No valid problemset can ever be formed, since at least 2 problems are required, giving an answer of 0. |
| Every problem has the same difficulty | The gap between hardest and easiest is always 0, so only subsets qualify if x is also 0, but x is guaranteed at least 1, so no subset from identical difficulties ever qualifies. |
| Very large l and r spanning every possible total | Every subset with a large enough gap automatically qualifies, regardless of exact difficulty sum. |
| x larger than any possible difference in the array | No subset can ever satisfy the gap requirement, giving an answer of 0. |

### Interview Tips

This problem rewards recognizing that a tiny upper bound on n, just 15, immediately makes full bitmask enumeration over every possible subset completely practical, even though such brute force would never scale to larger inputs. Explicitly pointing out this constraint and explaining why it justifies direct enumeration here shows good judgment about matching the approach to the actual problem size.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if n could be as large as 40, think about how full bitmask enumeration would become far too slow, requiring sorting and a different search strategy instead.  
>   
> If they say can you also list the actual qualifying subsets, not just count them, think about storing or printing the chosen indices for each successful bitmask.  
>   
> If they say what if the gap condition were replaced with an average difficulty condition instead, think about how the check inside the loop would need to change accordingly.

### Interview Follow up Questions

- How would your approach need to change if n could be as large as 40?
- Can you list the actual qualifying problemsets, not just count them?
- What if the condition involved the average difficulty of the chosen problems instead of the gap between hardest and easiest?
- How would you solve this efficiently if n were much larger, using sorting and two pointers instead of full enumeration?

### Pattern Connections

- Bitmask enumeration problems, where a small number of items allows every possible subset to be checked directly.
- Multi-condition subset counting problems, where several independent conditions must all hold simultaneously for a subset to count.
- Small input size recognition problems, where a tight upper bound signals that full enumeration is both acceptable and often the simplest correct approach.

> **Complexity Summary**
> 
> The solution runs in O(2 raised to n times n) time and O(1) extra space beyond simple loop variables, fully practical given the small cap on n.

---

## Final Summary

- Pattern: bitmask enumeration over small subsets.
- Core Idea: with at most 15 problems, every possible subset can be represented as a small bitmask and checked directly against all three required conditions.
- Time: O(2 raised to n times n).
- Space: O(1) extra beyond loop variables.
- Most Important Observation: the small upper bound on n makes full enumeration of every possible subset completely practical.
- Interview Difficulty: easy, a clean example of recognizing when a small input bound justifies brute force bitmask enumeration.
- One line memory trick: try every subset as a bitmask, check size, total, and gap all at once.

---

# Practice in the code editor

## Problem

You have n problems. You have estimated the difficulty of the i-th one as the integer c_i. Now you want to prepare a problemset for a contest, using some of the problems you have made.

A problemset for the contest must consist of at least two problems. You think that the total difficulty of the problems of the contest must be at least l and at most r. Also, you think that the difference between the difficulties of the easiest and the hardest of the chosen problems must be at least x.

Find the number of ways to choose a problemset for the contest.

Notes:
- A problemset is a set of problems, so the order of problems does not matter. Two problemsets are different if they use a different set of problem indices.
- Problems with equal difficulty are still different problems. Choosing problem 1 or problem 2 when both have the same difficulty gives two different problemsets.

Input format:
The first line contains four integers n, l, r and x separated by spaces. The second line contains n integers c_1, c_2, ..., c_n, the difficulties of the problems.

Output format:
Print a single integer, the number of ways to choose a suitable problemset.

## Examples

**Example 1**

```
Input:  n = 3, l = 5, r = 6, x = 1, c = [1,2,3]
Output: 2
```

The valid problemsets are {2, 3} (total 5, hardest minus easiest is 1) and {1, 2, 3} (total 6, difference 2). The sets {1, 2} and {1, 3} have totals 3 and 4, which are below l = 5.
**Example 2**

```
Input:  n = 4, l = 40, r = 50, x = 10, c = [10,20,30,25]
Output: 2
```

The valid problemsets are {10, 30} (total 40, difference 20) and {20, 30} (total 50, difference 10). For example {20, 25} has total 45 but difference only 5, and {10, 20, 25} has total 55, above r.
**Example 3**

```
Input:  n = 5, l = 25, r = 35, x = 10, c = [10,10,20,10,20]
Output: 6
```

Any pair made of one problem of difficulty 10 and one of difficulty 20 has total 30 and difference 10. There are 3 * 2 = 6 such pairs. The three problems of difficulty 10 together have total 30 but difference 0, and every other larger set has a total above 35.

## Constraints

- `1 <= n <= 15`
- `1 <= l <= r <= 10^9`
- `1 <= x <= 10^6`
- `1 <= c_i <= 10^6`

## Hints

<details><summary>Hint 1</summary>

With n at most 15, every possible subset can be represented as a bitmask.

</details>

<details><summary>Hint 2</summary>

For each bitmask, compute the subset size, total difficulty, minimum, and maximum in one scan.

</details>

<details><summary>Hint 3</summary>

Count the bitmask if size is at least 2, total is within [l, r], and max minus min is at least x.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long l, r, x;
    cin >> n >> l >> r >> x;
    vector<int> c(n);
    for (auto &v : c) cin >> v;

    // Write your solution here.
    // Enumerate every non-empty bitmask, check size, total, and gap.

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
        long l = sc.nextLong(), r = sc.nextLong(), x = sc.nextLong();
        int[] c = new int[n];
        for (int i = 0; i < n; i++) c[i] = sc.nextInt();

        // Write your solution here.
        // Enumerate every non-empty bitmask, check size, total, and gap.
    }
}

```

**python**

```python
def main():
    n, l, r, x = map(int, input().split())
    c = list(map(int, input().split()))

    # Write your solution here.
    # Enumerate every non-empty bitmask, check size, total, and gap.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, l, r, x] = lines[0].split(' ').map(Number);
const c = lines[1].split(' ').map(Number);

// Write your solution here.
// Enumerate every non-empty bitmask, check size, total, and gap.

```

## Sample test cases

**Test 1**

Input:

```
3 5 6 1
1 2 3
```

Expected output:

```
2
```
**Test 2**

Input:

```
4 40 50 10
10 20 30 25
```

Expected output:

```
2
```
**Test 3**

Input:

```
5 25 35 10
10 10 20 10 20
```

Expected output:

```
6
```

