# Powered Addition

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, math, bit-manipulation · Category: Greedy

> Find the minimum number of seconds needed to make an array non-decreasing, where each second allows adding the next power of 2 to any chosen positions, using greedy running maximum and largest shortfall tracking.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1338a-powered-addition  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1338a-powered-addition

## Problem Statement

Given an array of integers, during the x-th second, any chosen subset of positions may each have 2 raised to the power of x minus 1 added to them. Determine the minimum number of seconds needed so that the array can be made non decreasing, meaning every element is at least as large as the one before it.

![Choosing which positions receive each successive power of 2 addition, across successive seconds, aiming to make the array non decreasing as quickly as possible.](../images/cf-1338a-powered-addition/1786363476184-129754875.png)

*Choosing which positions receive each successive power of 2 addition, across successive seconds, aiming to make the array non decreasing as quickly as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of seconds needed to make an array non decreasing, where each second allows adding the next power of 2 to any chosen subset of positions. |
| Input | The array length and the array of integers itself. |
| Output | The minimum number of seconds needed to make the array non decreasing. |
| Constraints | The array length stays large enough to require an efficient single pass approach. |
| Requirements | Every position can independently receive any subset of the available powers of 2 up to the chosen number of seconds, and the final array must be non decreasing. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy running maximum tracking, scanning left to right and computing the largest deficit ever needed to catch a smaller element up to the running maximum, since the available powers of 2 can combine to form any total addition up to a value directly tied to the number of seconds used. |
| Difficulty | Beginner |
| Tags | Greedy, Math, Bit Manipulation |
| Interview Focus | Recognizing that having access to the first T powers of 2 as available additions for each position is equivalent to being able to add any integer value from 0 up to 2 to the power T minus 1, transforming the problem into finding the largest required deficit across the array and determining how many bits are needed to represent it. |

---

## Understand the Problem

Since every position can independently receive any subset of the first T powers of 2, and any non negative integer up to 2 to the power T minus 1 can be represented as a sum of distinct powers of 2 within that range, each position effectively gains the ability to add any value from 0 up to that maximum during the given number of seconds. Scanning through the array from left to right, whenever a position's value falls below the running maximum established so far, it needs to be raised by some deficit amount to at least match that running maximum, and the largest such deficit encountered anywhere in the array determines exactly how many seconds are needed.

> **A Simple Way to Picture This**
> 
> Picture walking through the array while remembering the highest value reached so far. Whenever a later value falls short of that running highest value, note exactly how much it falls short by. The very largest such shortfall anywhere determines how many seconds are needed.

---

## Understand with Examples

### Example: array 1, 7, 6, 5

Scanning from left to right, the running maximum starts at 1, then rises to 7 at the 2nd position. The 3rd position, holding 6, falls short of the running maximum of 7 by exactly 1, and after raising it to 7, the running maximum stays at 7. The 4th position, holding 5, falls short of 7 by exactly 2. The largest shortfall encountered is 2, and since 3 is the smallest value strictly greater than 2, achievable using 2 seconds, worth 1 and 2, the answer is 2, matching the expected result.

![Tracking the running maximum while scanning left to right, and noting the largest shortfall encountered, directly determines the minimum number of seconds needed.](../images/cf-1338a-powered-addition/1786363478023-344974618.png)

*Tracking the running maximum while scanning left to right, and noting the largest shortfall encountered, directly determines the minimum number of seconds needed.*

### Example: array 0, negative 4

The running maximum starts at 0. The 2nd position, holding negative 4, falls short of the running maximum of 0 by exactly 4. Since 4 seconds worth of powers, 1, 2, and 4, sum to a maximum addable value of 7, which is at least 4, but 3 seconds worth, summing to a maximum of 3, falls short of 4, exactly 3 seconds are needed, matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: having access to the first T powers of 2 as available additions is equivalent to being able to add any integer value from 0 up to 2 to the power T minus 1, since every such value has a unique binary representation using those exact powers.  
>   
> Observation 2: scanning the array from left to right and tracking a running maximum reveals exactly how much each subsequent position needs to be raised to maintain the non decreasing property.  
>   
> Observation 3: raising a position exactly to the running maximum, rather than any higher value, is always the best choice, since it minimizes the shortfall that needs to be covered without unnecessarily raising the bar for later positions.  
>   
> Observation 4: the single largest shortfall encountered anywhere in the array directly determines the minimum number of seconds needed, since every position's shortfall must be individually coverable by the same fixed number of available seconds.  
>   
> Observation 5: finding the smallest number of seconds whose maximum addable value meets or exceeds this largest shortfall completes the solution.

![Tracking the running maximum and finding the largest shortfall encountered directly determines the minimum number of seconds needed.](../images/cf-1338a-powered-addition/1786363479649-80084866.png)

*Tracking the running maximum and finding the largest shortfall encountered directly determines the minimum number of seconds needed.*

This turns the problem into a single left to right pass tracking a running maximum, followed by determining how many bits are needed to cover the largest shortfall found.

---

## Brute Force Solution

A brute force approach might try every possible small number of seconds, starting from 0, and for each candidate, check whether some valid assignment of additions to each position can make the array non decreasing.

### Step by step algorithm

- Try every possible candidate number of seconds, starting from 0 and increasing.
- For each candidate, compute the maximum addable value achievable using that many seconds.
- Scan through the array, greedily raising each position that falls short of the running maximum by exactly enough to match it, checking whether the needed amount ever exceeds the maximum addable value.
- Report the smallest candidate number of seconds for which every position can be successfully raised without exceeding the maximum addable value.

![Trying every possible candidate number of seconds one at a time involves more repeated work than necessary given the problem's underlying structure.](../images/cf-1338a-powered-addition/1786363481350-487238283.png)

*Trying every possible candidate number of seconds one at a time involves more repeated work than necessary given the problem's underlying structure.*

**python**

```python
def brute_force(a):
    def is_achievable(a, seconds):
        max_add = (1 << seconds) - 1
        running_max = a[0]
        for i in range(1, len(a)):
            target = max(a[i], running_max)
            if target - a[i] > max_add:
                return False
            running_max = target
        return True

    seconds = 0
    while not is_achievable(a, seconds):
        seconds += 1

    return seconds
```

**java**

```java
static int bruteForce(int[] a) {
    // Try every candidate number of seconds one at a time,
    // checking achievability directly for each candidate.
    // Omitted here for brevity, repeats work unnecessarily.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a) {
    // Try every candidate number of seconds one at a time,
    // checking achievability directly for each candidate.
    // Omitted here for brevity, repeats work unnecessarily.
    return 0;
}
```

### Why the code is written this way

- Every candidate number of seconds is tried directly, starting from the smallest, guaranteeing the correct minimum is eventually found.
- Checking achievability directly against the maximum addable value confirms whether a given number of seconds suffices.
- This approach works correctly but repeats a full array scan for every single candidate number of seconds, growing slower than necessary.

---

## Analyze the Brute Force

Trying every candidate number of seconds one at a time, each requiring a full pass through the array, requires time proportional to the array length multiplied by the actual answer value, which becomes noticeably slower than necessary as the required number of seconds grows.

> **Time and Space Complexity**
> 
> Time: O(array length times the actual answer value), from repeating a full array scan for each candidate.  
> Space: O(1) additional space beyond the input array.

This motivates computing the largest shortfall directly in a single pass, then determining the required number of seconds from that value alone, rather than repeatedly testing candidates.

---

## Optimize the Solution

Scan through the array once, tracking a running maximum and the largest shortfall encountered whenever a position falls below it. After the scan, determine the smallest number of seconds whose maximum addable value meets or exceeds this largest shortfall.

- Initialize the running maximum to the first element of the array, and the largest shortfall found so far to 0.
- For each subsequent element, if it is at least the running maximum, update the running maximum to this element.
- Otherwise, compute how far short this element falls from the running maximum, and update the largest shortfall found so far if this is bigger.
- After scanning the entire array, if the largest shortfall found is 0, report 0 seconds needed.
- Otherwise, find the smallest number of seconds such that the maximum addable value using that many seconds meets or exceeds the largest shortfall found.

---

## Optimized Solution

### Dry run for array 1, 7, 6, 5

The running maximum starts at 1. At the 2nd position, 7 is at least the running maximum, so the running maximum updates to 7. At the 3rd position, 6 falls short of 7 by 1, updating the largest shortfall to 1. At the 4th position, 5 falls short of 7 by 2, updating the largest shortfall to 2. After the scan, the largest shortfall is 2, and since 2 seconds provide a maximum addable value of 3, which meets or exceeds 2, while 1 second only provides a maximum of 1, falling short, the final answer is 2 seconds, exactly matching the expected result.

### Why This Works

Since every position can independently receive any total addition value achievable by the available powers of 2, and the maximum such value achievable with a given number of seconds is 1 less than 2 raised to that power, checking whether the single largest shortfall anywhere in the array fits within this maximum addable value directly determines feasibility for a given number of seconds. Always raising a falling position exactly to the running maximum, rather than any higher value, never wastes addition capacity and never unnecessarily raises the bar for later positions, making the largest shortfall found this way the true limiting factor.

![Tracking the running maximum and the largest shortfall in a single pass correctly determines the minimum number of seconds needed.](../images/cf-1338a-powered-addition/1786363483027-710248264.png)

*Tracking the running maximum and the largest shortfall in a single pass correctly determines the minimum number of seconds needed.*

### Code walkthrough

**python**

```python
def solve(a):
    running_max = a[0]
    largest_shortfall = 0

    for i in range(1, len(a)):
        if a[i] >= running_max:
            running_max = a[i]
        else:
            shortfall = running_max - a[i]
            largest_shortfall = max(largest_shortfall, shortfall)

    if largest_shortfall == 0:
        return 0

    seconds = 0
    while (1 << seconds) - 1 < largest_shortfall:
        seconds += 1

    return seconds
```

**java**

```java
static int solve(int[] a) {
    long runningMax = a[0];
    long largestShortfall = 0;

    for (int i = 1; i < a.length; i++) {
        if (a[i] >= runningMax) {
            runningMax = a[i];
        } else {
            largestShortfall = Math.max(largestShortfall, runningMax - a[i]);
        }
    }

    if (largestShortfall == 0) return 0;

    int seconds = 0;
    while ((1L << seconds) - 1 < largestShortfall) seconds++;

    return seconds;
}
```

**cpp**

```cpp
int solve(vector<long long>& a) {
    long long runningMax = a[0];
    long long largestShortfall = 0;

    for (size_t i = 1; i < a.size(); i++) {
        if (a[i] >= runningMax) {
            runningMax = a[i];
        } else {
            largestShortfall = max(largestShortfall, runningMax - a[i]);
        }
    }

    if (largestShortfall == 0) return 0;

    int seconds = 0;
    while ((1LL << seconds) - 1 < largestShortfall) seconds++;

    return seconds;
}
```

---

## Further Optimization (If Possible)

Since the array is scanned exactly once to determine the largest shortfall, and finding the required number of seconds from that single value takes only a small number of additional steps proportional to the number of bits involved, this approach is already optimal, with no further meaningful improvement possible.

> **Why There Is Only One Real Rule Here**
> 
> Since every element must be examined at least once to determine the largest shortfall, and the final bit count computation is extremely fast, this single pass approach is already optimal.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (test each candidate number of seconds) | O(array length times the actual answer value) | O(1) additional space | Correct but noticeably slower than necessary, unlikely to be preferred in an interview setting. |
| Greedy running maximum with largest shortfall tracking | O(array length) | O(1) additional space | The expected and correct approach, directly exploiting that available powers of 2 sum to any value up to a known maximum. |

---

## Key Takeaways

The core idea is that the first T powers of 2 available as additions are equivalent to being able to add any value up to 2 to the power T minus 1, transforming the problem into finding the single largest shortfall needed anywhere in the array and determining how many bits are needed to cover it.

### Common Mistakes

- Forgetting that raising a falling position exactly to the running maximum, rather than any higher value, is always the optimal choice.
- Confusing the number of seconds with the maximum addable value, forgetting the off by 1 relationship between them.
- Only tracking the shortfall at 1 specific position instead of tracking the single largest shortfall across the entire array.
- Forgetting to handle the case where the array is already non decreasing, requiring exactly 0 seconds.

### Edge Cases

| Case | Detail |
|---|---|
| An already non decreasing array | Correctly results in 0 seconds needed, since no shortfall is ever encountered. |
| A strictly decreasing array | Correctly results in the largest shortfall being determined by the very first drop from the running maximum. |
| An array containing negative numbers | Correctly handled, since shortfalls are computed as simple differences regardless of sign. |
| A single element array | Correctly results in 0 seconds needed, since there is nothing to compare against. |

### Interview Tips

This problem rewards recognizing that a set of distinct powers of 2 can represent any integer within a specific range through binary representation, transforming a seemingly complex scheduling problem into a straightforward greedy shortfall tracking exercise. Clearly explaining why raising a position exactly to the running maximum is always optimal demonstrates precise greedy reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the available additions were not powers of 2 but some other fixed sequence of values, think about how the achievable range of total additions would need to be recomputed based on that specific sequence.  
>   
> If they say what if you also needed to output the actual assignment of powers to each position, think about how the standard binary representation of each required shortfall directly identifies which specific seconds to use.  
>   
> If they say can you prove why raising a position exactly to the running maximum is optimal, think through why raising it any higher would only ever increase future shortfall requirements without any compensating benefit.

### Interview Follow up Questions

- How would this approach need to change if the available additions each second were not powers of 2 but some other fixed sequence of values?
- How would you adapt this approach to also output the specific seconds used to raise each position?
- Can you prove why raising a falling position exactly to the running maximum, rather than higher, is always optimal?
- How would the approach change if multiple different additions could be applied within the same second instead of just 1 per position?

### Pattern Connections

- Greedy running maximum tracking, a widely applicable technique whenever a sequence must be adjusted to satisfy a non decreasing or similar ordering property.
- Binary representation reasoning, a foundational technique whenever a set of powers of 2 needs to be understood as representing an achievable range of values.
- Reducing a scheduling style problem to a single critical bottleneck value, a common pattern across many greedy optimization problems.

> **Complexity Summary**
> 
> The greedy running maximum approach runs in O(array length) time, from a single linear pass, using O(1) additional space beyond the running maximum and largest shortfall values.

---

## Final Summary

- Pattern: greedy running maximum tracking combined with largest shortfall determination.
- Core Idea: the available powers of 2 across a given number of seconds are equivalent to being able to add any value up to a known maximum, and the largest shortfall anywhere in the array determines the minimum seconds needed.
- Time: O(array length) for a single linear pass.
- Space: O(1) additional space beyond the running maximum and largest shortfall tracking.
- Most Important Observation: raising a falling position exactly to the running maximum is always the optimal choice, never higher.
- Interview Difficulty: beginner, a clean introduction to binary representation reasoning combined with greedy tracking.
- One line memory trick: track the running maximum, find the biggest shortfall, then count how many bits are needed to cover it.

---

# Practice in the code editor

## Problem

You have an array a of length n. For every positive integer x you are going to perform the following operation during the x-th second:
- select some distinct indices i_1, i_2, ..., i_k between 1 and n inclusive, and add 2^(x-1) to each corresponding position of a. Formally, a_(i_j) := a_(i_j) + 2^(x-1) for j = 1, 2, ..., k.

You are allowed to select no indices at all during a second.

You have to make a non-decreasing as fast as possible. Find the smallest number T such that you can make the array non-decreasing after at most T seconds. The array a is non-decreasing if a_1 <= a_2 <= ... <= a_n. If the array is already non-decreasing, T = 0.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each test case takes two lines: the first contains n, and the second contains n integers a_1, a_2, ..., a_n separated by spaces.

Output format: for each test case print one line with the minimum number of seconds T.

## Examples

**Example 1**

```
Input:  t = 3, arrays = [[1,7,6,5], [1,2,3,4,5], [0,-4]]
Output: 2
0
3
```

Test 1: in second 1 add 1 to a_3 and a_4, giving [1,7,7,6]; in second 2 add 2 to a_4, giving [1,7,7,8], so T = 2. Test 2 is already non-decreasing, so T = 0. Test 3: a_2 must grow by at least 4, and within 2 seconds at most 1 + 2 = 3 can be added, while in 3 seconds we can add 4, so T = 3.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 10^5`
- `-10^9 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

T seconds let each position add any value from 0 to 2^T - 1.

</details>

<details><summary>Hint 2</summary>

Scan left to right tracking a running maximum; raising a falling element exactly to the running maximum is always optimal.

</details>

<details><summary>Hint 3</summary>

The largest shortfall encountered determines the minimum T needed.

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
const t = parseInt(lines[0]);
let idx = 1;
for (let i = 0; i < t; i++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
3
4
1 7 6 5
5
1 2 3 4 5
2
0 -4
```

Expected output:

```
2
0
3
```

