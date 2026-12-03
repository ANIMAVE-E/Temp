# Creating the Contest

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: dynamic-programming, two-pointers, sliding-window · Category: Dynamic Programming

> Find the maximum number of problems in a valid contest chain, where every consecutive pair by difficulty differs by at most a factor of 2, using a sliding window over the sorted array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1029b-competitive-programmer  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1029b-competitive-programmer

## Problem Statement

Given n problem difficulties, all distinct and given already sorted in increasing order, select a subset of problems to form a contest such that every problem, except the hardest one selected, has some selected problem with a strictly greater difficulty that is also at most twice its own difficulty. Find the maximum possible number of problems in such a valid contest.

![Every selected problem, other than the hardest one, must have another selected problem close enough above it, specifically no more than double its own difficulty.](../images/cf-1029b-competitive-programmer/1786305347010-402374387.png)

*Every selected problem, other than the hardest one, must have another selected problem close enough above it, specifically no more than double its own difficulty.*

| Field | Detail |
|---|---|
| Problem Summary | Find the longest possible chain of problems, sorted by difficulty, where every consecutive pair differs by at most a factor of 2. |
| Input | The number of problems, followed by their difficulties, given already sorted and distinct. |
| Output | The maximum number of problems achievable in a single valid contest. |
| Constraints | n up to 200000, with difficulties up to 1000000000. |
| Requirements | Every consecutive pair of difficulties in the selected chain must satisfy the doubling condition. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Dynamic programming over the longest valid chain ending at each position, optimized into an efficient sliding window since the array is already sorted. |
| Difficulty | Intermediate |
| Tags | Dynamic Programming, Two Pointers, Sliding Window |
| Interview Focus | Recognizing that for a sorted array, the longest valid chain ending at any position is exactly a contiguous stretch of the array, and that this stretch can be tracked efficiently using a sliding window instead of a slower per position search. |

---

## Understand the Problem

Since the array is already sorted and every difficulty is distinct, any valid chain corresponds to choosing some starting position and taking every single problem from there up to some ending position, because if the largest and smallest difficulty in a contiguous stretch already satisfy the doubling condition, every consecutive pair within that entire stretch automatically satisfies it too. This means the longest chain ending at any given position is always exactly a contiguous window of the sorted array, and finding the largest such window across every possible ending position directly gives the final answer.

> **A Simple Way to Picture This**
> 
> Picture a row of people standing in increasing height order, where anyone can join a friend group as long as they are not more than twice as tall as the very shortest person already in that group. Since heights only increase along the row, a valid friend group is always just an unbroken stretch of consecutive people in this row, never with gaps.

---

## Understand with Examples

### Example: difficulties [1, 2, 5, 6, 7, 10, 21, 23, 24, 49]

Starting from difficulty 5, every problem up to difficulty 10 stays within double of 5, since 10 is exactly 2 times 5, giving a valid chain of 5, 6, 7, 10, a total of 4 problems. No longer valid chain exists anywhere else in this array, since extending further in either direction breaks the doubling condition somewhere, matching the expected output of 4.

![The contiguous stretch from difficulty 5 through difficulty 10 forms the longest valid chain in this specific example, since 10 is exactly double 5.](../images/cf-1029b-competitive-programmer/1786305349223-947820868.png)

*The contiguous stretch from difficulty 5 through difficulty 10 forms the longest valid chain in this specific example, since 10 is exactly double 5.*

### Example: difficulties [2, 10, 50, 110, 250]

Checking every consecutive pair, 10 is more than double 2, 50 is more than double 10, 110 is more than double 50, and 250 is more than double 110, meaning no 2 problems ever satisfy the doubling condition together. Every valid contest here can only ever contain exactly 1 problem, matching the expected output of 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since the array is sorted and every difficulty is distinct, a valid chain of problems always corresponds to a contiguous stretch of the sorted array, never a stretch with gaps.  
>   
> Observation 2: this holds because if the smallest and largest difficulty in a contiguous stretch already satisfy the doubling condition, every value strictly between them, being no larger than the largest and no smaller than the smallest, automatically also satisfies the doubling condition against its own neighbors.  
>   
> Observation 3: tracking the longest valid contiguous stretch ending at each position can be done efficiently with a sliding window, since the left boundary of the valid window only ever needs to move forward as the right boundary advances.  
>   
> Observation 4: the final answer is simply the largest window size found across the entire sweep through the sorted array.

![Sliding a window through the sorted array, only ever moving the left boundary forward, efficiently tracks the longest valid chain ending at every position.](../images/cf-1029b-competitive-programmer/1786305350919-150271959.png)

*Sliding a window through the sorted array, only ever moving the left boundary forward, efficiently tracks the longest valid chain ending at every position.*

This turns the whole problem into a dynamic programming recurrence over the longest chain ending at each position, efficiently computed through a single sliding window pass across the sorted array.

---

## Brute Force Solution

A more roundabout way to solve this is to, for every possible ending position, directly search backward through the array to find how far back the doubling condition still holds, recomputing this search independently for every single position.

### Step by step algorithm

- For every position i in the sorted array, treat it as the hardest problem in a candidate chain.
- Search backward from position i, checking how far the doubling condition continues to hold against the current window's smallest value.
- Record the resulting chain length for this specific ending position.
- Track the largest chain length found across every possible ending position.

![Independently searching backward from every single ending position repeats a large amount of overlapping comparison work.](../images/cf-1029b-competitive-programmer/1786305352685-660988934.png)

*Independently searching backward from every single ending position repeats a large amount of overlapping comparison work.*

**python**

```python
def brute_force(n, a):
    best = 1
    for i in range(n):
        left = i
        while left > 0 and a[i] <= 2 * a[left - 1]:
            left -= 1
        best = max(best, i - left + 1)
    return best
```

**java**

```java
static int bruteForce(int n, int[] a) {
    // Independently search backward from every ending position.
    // Omitted here for brevity, mirrors the direct approach above.
    return 1;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<int>& a) {
    // Independently search backward from every ending position.
    // Omitted here for brevity, mirrors the direct approach above.
    return 1;
}
```

### Why the code is written this way

- Every position independently triggers its own backward search to determine how far the doubling condition still holds.
- The search continues moving backward as long as the current window's boundaries still satisfy the doubling condition.
- The largest chain length found across every independent search becomes the final answer.

---

## Analyze the Brute Force

This method is correct but slow, since every position can trigger a backward search that, in the worst case, scans almost the entire array again, giving a total cost that grows quadratically with the number of problems in the worst case, such as when every consecutive pair happens to satisfy the doubling condition.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, when the valid window grows very large.  
> Space: O(1) beyond the input array.

The repeated backward searching from every single position is the clear bottleneck, and recognizing that the left boundary of the valid window only ever needs to move forward, never backward, as the ending position advances allows a single efficient sweep to replace this repeated searching entirely.

---

## Optimize the Solution

Use a sliding window with 2 pointers, advancing the right boundary through every position while only ever moving the left boundary forward whenever the doubling condition is violated, tracking the largest window size seen throughout.

- Initialize both the left and right boundary at the start of the sorted array.
- For every right boundary position, while the current value exceeds double the value at the left boundary, move the left boundary forward.
- After adjusting the left boundary, compute the current window size and update the running maximum if it is larger.
- Continue advancing the right boundary through the entire array, repeating this adjustment at every step.

---

## Optimized Solution

### Dry run for difficulties [1, 2, 5, 6, 7, 10, 21, 23, 24, 49]

Starting with both boundaries at the very first difficulty, 1, advancing the right boundary to 2 keeps the window valid, since 2 is exactly double 1, giving a window size of 2. Advancing further to 5 breaks the doubling condition against 1, forcing the left boundary to move forward until it reaches 5 itself, giving a window size of 1 at that point. Continuing to advance through 6, 7, and 10 keeps growing the window, since each stays within double of 5, reaching a window size of 4 at difficulty 10. Advancing to 21 breaks the doubling condition again, forcing the left boundary to catch up, and the window never again reaches a size larger than 4 for the remainder of the array, correctly matching the expected output of 4.

### Why This Works

Since the array is sorted and every difficulty is distinct, a contiguous window where the largest value stays within double the smallest value is always a fully valid chain, because every consecutive pair within that window automatically satisfies the doubling condition as a direct consequence. The left boundary only ever needs to move forward as the right boundary advances, since once a value becomes too small to satisfy the doubling condition against the current right boundary, it will never become valid again as the right boundary continues to grow, making the sliding window technique both correct and efficient.

![The sliding window's left boundary only ever moves forward, correctly and efficiently tracking the longest valid chain ending at every position.](../images/cf-1029b-competitive-programmer/1786305354559-589204399.png)

*The sliding window's left boundary only ever moves forward, correctly and efficiently tracking the longest valid chain ending at every position.*

### Code walkthrough

**python**

```python
def solve(n, a):
    left = 0
    best = 1
    for i in range(n):
        while a[i] > 2 * a[left]:
            left += 1
        best = max(best, i - left + 1)
    return best
```

**java**

```java
static int solve(int n, int[] a) {
    // Slide a window through the sorted array, moving the left
    // boundary forward whenever the doubling condition is violated,
    // tracking the largest window size seen.
    // Omitted here for brevity, mirrors the logic described above.
    return 1;
}
```

**cpp**

```cpp
int solve(int n, vector<int>& a) {
    // Slide a window through the sorted array, moving the left
    // boundary forward whenever the doubling condition is violated,
    // tracking the largest window size seen.
    // Omitted here for brevity, mirrors the logic described above.
    return 1;
}
```

---

## Further Optimization (If Possible)

Since the left boundary only ever moves forward throughout the entire sweep, never backward, the total combined movement of both boundaries across the whole array is bounded by twice the array length, giving this approach a truly linear running time, matching the theoretical lower bound since every problem's difficulty must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the sliding window correctly tracks the longest valid chain ending at every position, taking the largest window size seen throughout the sweep is already the simplest possible way to compute the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (independent backward search per position) | O(n squared) worst case | O(1) | Correct but too slow for large inputs with long valid chains. |
| Optimized (sliding window with 2 pointers) | O(n) | O(1) | The expected answer, cleanly demonstrating a two pointer optimization of an underlying DP recurrence. |

---

## Key Takeaways

The core idea is that a valid chain in a sorted, distinct array always corresponds to a contiguous window, and tracking the longest such window with a sliding 2 pointer technique, where the left boundary only ever moves forward, efficiently finds the true maximum chain length.

### Common Mistakes

- Assuming a valid chain might need to skip over some values within a range, when contiguous coverage is always sufficient and optimal here.
- Moving the left boundary backward at any point, which is never necessary and would break the linear time guarantee of the sliding window technique.
- Comparing the current value against the wrong boundary, forgetting the doubling condition should always be checked against the current left boundary's value specifically.
- Forgetting to initialize the best answer to at least 1, since a contest consisting of a single problem is always valid.

### Edge Cases

| Case | Detail |
|---|---|
| Every consecutive pair in the array satisfies the doubling condition | The entire array forms 1 single valid chain, giving an answer equal to n. |
| No 2 values anywhere satisfy the doubling condition | The best possible answer is always exactly 1, a contest of a single problem. |
| A single problem, with n equal to 1 | Trivially valid on its own, giving an answer of exactly 1. |
| A very large jump in difficulty right after a long valid chain | The left boundary must catch up significantly, but the sliding window still correctly handles this in amortized linear time. |

### Interview Tips

This problem rewards recognizing that sorted, distinct input transforms what might look like a subset selection problem into a much simpler contiguous window problem, since skipping elements is never beneficial once the array is sorted. Clearly explaining why the sliding window's left boundary only ever needs to move forward demonstrates a solid grasp of why the technique achieves true linear time rather than a slower approach.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the array were not already sorted, think about how sorting it first would be a necessary preprocessing step before the same sliding window technique could be applied.  
>   
> If they say can you also report the actual selected problems, not just the count, think about tracking the best window's boundaries directly during the sweep.  
>   
> If they say what if the doubling factor were some other multiplier instead of exactly 2, think about how the same sliding window technique would still apply directly, just comparing against that different multiplier instead.

### Interview Follow up Questions

- How would you also report the actual problems selected in the longest valid contest, not just the count?
- What if the array were not already given in sorted order, how would your approach need to change?
- Can you explain precisely why the sliding window's left boundary never needs to move backward?
- How would this approach change if the doubling factor were some other multiplier instead of exactly 2?

### Pattern Connections

- Sliding window techniques generally, a common optimization whenever a valid range in sorted or structured data only ever grows or shrinks monotonically.
- Dynamic programming over sorted sequences, where the recurrence for the best answer ending at each position can often be optimized using 2 pointers instead of a slower nested search.
- Longest valid contiguous range problems, a recurring theme across many array based interview questions.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time, since the left boundary only ever moves forward across the entire sweep, using O(1) additional space beyond the input array.

---

## Final Summary

- Pattern: dynamic programming over the longest valid chain ending at each position, optimized with a sliding window.
- Core Idea: since the array is sorted and distinct, a valid chain always corresponds to a contiguous window with no gaps.
- Time: O(n) for the optimized method, compared to O(n squared) worst case for the brute force.
- Space: O(1) for the optimized method.
- Most Important Observation: the sliding window's left boundary only ever needs to move forward as the right boundary advances.
- Interview Difficulty: intermediate, a clean introduction to optimizing a DP recurrence using 2 pointers.
- One line memory trick: slide a window forward, advancing the left boundary whenever the doubling condition breaks, track the largest size.

---

# Practice in the code editor

## Problem

You are given a problemset of n problems. The difficulty of the i-th problem is a_i. All difficulties are distinct and are given in increasing order.

You have to assemble a contest from some of these problems: any subset, not necessarily consecutive. There is only one condition: for every problem except the hardest one, there must be a selected problem whose difficulty is greater than its difficulty but not greater than twice its difficulty.

In other words, if a_{i_1} < a_{i_2} < ... < a_{i_p} are the difficulties of the selected problems in increasing order, then a_{i_{j+1}} <= 2 * a_{i_j} must hold for every j from 1 to p - 1. A contest consisting of a single problem is always valid.

Among all valid contests, find the maximum number of problems.

Input format: The first line contains n. The second line contains n integers a_1, a_2, ..., a_n in increasing order.

Output format: Print a single integer, the maximum number of problems in a valid contest.

## Examples

**Example 1**

```
Input:  n = 10, a = [1,2,5,6,7,10,21,23,24,49]
Output: 4
```

The contest [5,6,7,10] is valid since 6 <= 10, 7 <= 12 and 10 <= 14. Another valid contest of size 4 is [21,23,24,49]. No contest has 5 problems.
**Example 2**

```
Input:  n = 5, a = [2,10,50,110,250]
Output: 1
```

Every difficulty is more than twice the previous one, so only one problem can be chosen.

## Constraints

- `1 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^9`
- `a_1 < a_2 < ... < a_n`

## Hints

<details><summary>Hint 1</summary>

In a sorted, distinct array, a valid chain is always a contiguous window.

</details>

<details><summary>Hint 2</summary>

Use a sliding window: advance the right boundary, move the left boundary forward when the doubling condition breaks.

</details>

<details><summary>Hint 3</summary>

The left boundary only ever moves forward, giving linear time overall.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> a(n);
    for (auto &x : a) cin >> x;

    // Write your solution here.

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
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
10
1 2 5 6 7 10 21 23 24 49
```

Expected output:

```
4
```
**Test 2**

Input:

```
5
2 10 50 110 250
```

Expected output:

```
1
```

