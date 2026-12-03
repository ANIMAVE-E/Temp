# Books

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: two-pointers, sliding-window, prefix-sum · Category: Two Pointers And Prefix Sum

> Find the maximum number of consecutive books readable within a fixed time budget, using a 2-pointer sliding window over positive reading times.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1276c-books  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1276c-books

## Problem Statement

Valera has t free minutes and n books in a row, where book i takes a_i minutes to read. He picks a starting book and reads consecutively forward, book after book, only ever reading a book if he has enough remaining time to finish it completely, stopping the moment he cannot. Find the maximum number of books Valera can read this way, over all possible starting books.

![Valera reads books consecutively starting from some chosen book, stopping the moment the next book would exceed his remaining free time.](../images/cf-1276c-books/1786444119667-764667201.png)

*Valera reads books consecutively starting from some chosen book, stopping the moment the next book would exceed his remaining free time.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum number of consecutive books that can be fully read within a fixed total time budget. |
| Input | The number of books n and the time budget t, followed by the n reading times. |
| Output | The maximum number of consecutive books readable within t minutes. |
| Constraints | 1 <= n <= 10^5, 1 <= t <= 10^9, 1 <= a_i <= 10^4. |
| Requirements | Books must be read in consecutive order starting from some chosen position, and every read book must be fully completed within the time budget. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sliding window over positive values, recognizing that finding the longest contiguous subarray with a bounded sum can be solved with 2 pointers when every value is positive. |
| Difficulty | Beginner |
| Tags | Two Pointers, Sliding Window, Prefix Sum |
| Interview Focus | Recognizing that positive values guarantee a window's sum only grows as it expands, making a 2-pointer sliding window directly applicable. |

---

## Understand the Problem

Since every reading time is a positive number, the total time to read a consecutive stretch of books only ever grows as more books are added to that stretch, and only ever shrinks as books are removed from its start. This means the problem is exactly asking for the longest contiguous subarray whose sum does not exceed t, a shape of problem that a sliding window handles naturally.

> **A Simple Way to Picture This**
> 
> Picture a window sliding across the row of books, growing forward whenever there is still enough time left, and pulling its back edge forward the moment the total time inside it runs over budget.

---

## Understand with Examples

### Example: reading times [3, 1, 2, 1], budget 5 minutes

Starting from the second book, reading times 1, 2, 1 total exactly 4 minutes, fitting within the 5 minute budget across 3 consecutive books, which turns out to be the best possible stretch, giving an answer of 3.

![The sliding window grows across the books while the total reading time stays within budget, and shrinks from the left the moment it does not.](../images/cf-1276c-books/1786444121835-171203424.png)

*The sliding window grows across the books while the total reading time stays within budget, and shrinks from the left the moment it does not.*

### Example: reading times [2, 2, 3], budget 3 minutes

No 2 consecutive books can be read together within 3 minutes here, since every adjacent pair totals at least 4 minutes, so the best Valera can do is read exactly 1 book at a time, giving an answer of 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since every reading time is positive, extending a window to include 1 more book can only ever increase its total reading time.  
>   
> Observation 2: this means once a window's total exceeds t, removing books from its start is guaranteed to eventually bring the total back within budget.  
>   
> Observation 3: because both edges of the window only ever move forward, expanding the right edge and only ever shrinking from the left, the total work across the whole scan stays proportional to the number of books.  
>   
> Observation 4: tracking the running total as the window slides, rather than recomputing it from scratch, is what keeps each step efficient.

![Since both the window's edges only ever move forward across the entire scan, the total work stays proportional to the number of books.](../images/cf-1276c-books/1786444123780-909778765.png)

*Since both the window's edges only ever move forward across the entire scan, the total work stays proportional to the number of books.*

This turns the problem into a single 2-pointer sliding window pass across the books, tracking a running total as it slides.

---

## Brute Force Solution

A brute force approach might try every possible starting book directly, reading forward from each one and recomputing the running total from scratch, tracking how many books can be read before running out of time.

### Step by step algorithm

- For each possible starting book index.
- Read forward from that starting book, accumulating the total reading time.
- Stop accumulating once the total would exceed the time budget.
- Track how many books were read starting from this position.
- Return the maximum count found across all possible starting positions.

![Recomputing the running total from scratch for every possible starting book repeats work that a sliding window would avoid.](../images/cf-1276c-books/1786444125538-523919366.png)

*Recomputing the running total from scratch for every possible starting book repeats work that a sliding window would avoid.*

**python**

```python
def brute_force(a, t):
    n = len(a)
    best = 0
    for i in range(n):
        total = 0
        for j in range(i, n):
            total += a[j]
            if total <= t:
                best = max(best, j - i + 1)
            else:
                break
    return best
```

**java**

```java
static int bruteForce(int[] a, long t) {
    int n = a.length;
    int best = 0;
    for (int i = 0; i < n; i++) {
        long total = 0;
        for (int j = i; j < n; j++) {
            total += a[j];
            if (total <= t) best = Math.max(best, j - i + 1);
            else break;
        }
    }
    return best;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a, long long t) {
    int n = a.size();
    int best = 0;
    for (int i = 0; i < n; i++) {
        long long total = 0;
        for (int j = i; j < n; j++) {
            total += a[j];
            if (total <= t) best = max(best, j - i + 1);
            else break;
        }
    }
    return best;
}
```

### Why the code is written this way

- Every possible starting book is tried directly, matching the problem's requirement of checking any valid starting position.
- The running total is accumulated incrementally within each starting index's inner loop.
- This approach correctly finds the answer, but repeats overlapping accumulation work across many different starting indices.

---

## Analyze the Brute Force

Since every possible starting book triggers its own inner scan forward, this approach takes time proportional to n squared in the worst case, which becomes far too slow once n reaches up to 10^5, especially since a sliding window can track the exact same running total incrementally without ever restarting from scratch.

> **Time and Space Complexity**
> 
> Time: O(n^2) in the worst case, from the nested scan over every starting index.  
> Space: O(1), beyond the input array itself.

This motivates using a single sliding window across the books, maintaining a running total instead of recomputing it for every starting position.

---

## Optimize the Solution

Slide a window across the books, expanding the right edge and adding each book's reading time to a running total. Whenever this running total exceeds the time budget, shrink the window from the left, subtracting reading times, until it fits within budget again.

![A single sliding window pass, maintaining a running total, replaces recomputing the total from scratch for every starting book.](../images/cf-1276c-books/1786444127355-711264630.png)

*A single sliding window pass, maintaining a running total, replaces recomputing the total from scratch for every starting book.*

- Read the number of books n, the time budget t, and the reading times.
- Maintain a running total of the current window's reading times, initialized to 0.
- Expand the window's right edge, adding the new book's reading time to the running total.
- While the running total exceeds t, shrink the window's left edge, subtracting reading times as books leave the window.
- Track the longest window length seen throughout the scan.
- Output the longest window length found.

---

## Optimized Solution

### Dry run for reading times [3, 1, 2, 1], budget 5 minutes

Starting with an empty window, adding the first book, 3 minutes, keeps the total at 3, within budget, giving a window length of 1. Adding the second book, 1 minute, brings the total to 4, still within budget, giving a window length of 2. Adding the third book, 2 minutes, brings the total to 6, exceeding budget, so the left edge shrinks past the first book, bringing the total down to 3, giving a window length of 2. Adding the fourth book, 1 minute, brings the total to 4, within budget, giving a window length of 3, the best found overall.

### Why This Works

Since every reading time is strictly positive, the window's running total can only increase as the right edge expands, meaning the left edge only ever needs to move forward, never backward, to bring an over-budget window back within range. Because both edges only ever move forward across the entire scan, and the running total is maintained incrementally through simple addition and subtraction, the total work across the whole pass stays proportional to the number of books.

### Code walkthrough

**python**

```python
def solve(a, t):
    n = len(a)
    left = 0
    total = 0
    best = 0

    for right in range(n):
        total += a[right]
        while total > t:
            total -= a[left]
            left += 1
        best = max(best, right - left + 1)

    return best
```

**java**

```java
static int solve(int[] a, long t) {
    int n = a.length;
    int left = 0;
    long total = 0;
    int best = 0;

    for (int right = 0; right < n; right++) {
        total += a[right];
        while (total > t) {
            total -= a[left];
            left++;
        }
        best = Math.max(best, right - left + 1);
    }

    return best;
}
```

**cpp**

```cpp
int solve(vector<int>& a, long long t) {
    int n = a.size();
    int left = 0;
    long long total = 0;
    int best = 0;

    for (int right = 0; right < n; right++) {
        total += a[right];
        while (total > t) {
            total -= a[left];
            left++;
        }
        best = max(best, right - left + 1);
    }

    return best;
}
```

---

## Further Optimization (If Possible)

Since every book must be examined at least once as the right edge of the window, and each book is added and removed from the running total at most once across the entire scan, this sliding window approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every book must be considered at least once as a potential right edge of the window, so no approach can process fewer than n books.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recompute from every starting book) | O(n^2) | O(1) beyond input | Too slow for the given constraints, though simple to reason about. |
| Sliding window with a running total | O(n) | O(1), beyond the input array | The expected and correct approach, exploiting that all reading times are positive. |

---

## Key Takeaways

The core idea is that when every value in an array is positive, the longest contiguous subarray with a sum bounded by some budget can always be found with a 2-pointer sliding window, since the window's total only ever grows as it expands and shrinks as it contracts from the left.

### Common Mistakes

- Recomputing the window's total from scratch after every shrink, instead of maintaining it incrementally through subtraction.
- Forgetting that the sliding window technique relies specifically on all values being positive, and misapplying it to arrays that could contain non-positive values.
- Shrinking the window by more than necessary, instead of stopping as soon as the total fits within budget again.
- Using the wrong comparison, allowing the total to exceed the budget rather than strictly enforcing it stays within budget.

### Edge Cases

| Case | Detail |
|---|---|
| A single book that alone exceeds the time budget | Correctly handled, since the window shrinks back to length 0 before growing again from the next book. |
| Every book fitting comfortably within the budget together | Correctly handled, since the window simply grows to cover the entire array. |
| The time budget being exactly equal to the total of all books | Correctly handled, since the window can grow to include every book without ever exceeding budget. |
| A single book in the entire input | Correctly handled, since the sliding window logic works identically regardless of array length. |

### Interview Tips

This problem rewards recognizing that positivity of the input values is exactly what makes a 2-pointer sliding window valid, since it guarantees the window's total moves in a single predictable direction as each edge moves. Clearly explaining why this monotonic behavior justifies never moving the left edge backward demonstrates strong sliding window intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if some reading times could be 0 or negative, think about how the sliding window's core guarantee, that the total only grows as the window expands, would break down entirely.  
>   
> If they say what if you needed to report which books were actually read in the best window, not just the count, think about tracking the best window's start and end indices alongside its length.  
>   
> If they say can you solve this with prefix sums and binary search instead, think about how that alternative approach would also work correctly here, though with a slightly higher time complexity.

### Interview Follow up Questions

- How would this approach need to change if some reading times could be 0?
- How would you modify the solution to also report the actual starting and ending book of the optimal stretch?
- What would change if Valera were allowed to skip at most 1 book while still reading consecutively otherwise?
- How would you solve this using prefix sums combined with binary search instead of a sliding window?

### Pattern Connections

- Sliding window over positive values, a recurring technique whenever the longest or shortest subarray satisfying a sum-based condition needs to be found.
- 2-pointer techniques with monotonic movement, a widely useful idea whenever both window edges are guaranteed to only ever move forward.
- Running totals maintained incrementally, a common theme whenever recomputing a sum from scratch at every step would be wasteful.

> **Complexity Summary**
> 
> The sliding window with a running total approach runs in O(n) time, using O(1) space beyond the input array.

---

## Final Summary

- Pattern: sliding window over an array of positive values with a bounded sum condition.
- Core Idea: since all reading times are positive, the window's total only grows as it expands, letting the left edge advance safely to restore validity.
- Time: O(n), since both window edges only ever move forward across the entire scan.
- Space: O(1), beyond the input array itself.
- Most Important Observation: positivity of every value is exactly what guarantees the sliding window technique is valid here.
- Interview Difficulty: beginner, a clean introduction to sliding window over positive-valued arrays.
- One line memory trick: expand the window and add, shrink from the left and subtract, while the total stays within budget.

---

# Practice in the code editor

## Problem

When Valera has some free time, he goes to the library to read books. Today he has t free minutes.

Valera took n books from the library, numbered from 1 to n, and for each book he estimated the time he needs to read it: the i-th book takes a_i minutes.

Valera chooses any book with number i and reads the books one by one starting from it: first book i, then book i + 1, then book i + 2, and so on. He continues until he either runs out of free time or finishes reading book n. Valera always reads a book to the end, so he does not start a book if he does not have enough free time left to finish it.

In other words, Valera reads a contiguous block of books starting at the book he chose, and the total reading time of that block must not exceed t. Print the maximum number of books Valera can read.

Input format: the first line contains two integers n and t, the number of books and the number of free minutes. The second line contains n integers a_1, a_2, ..., a_n, the reading times of the books.

Output format: print a single integer, the maximum number of books Valera can read.

## Examples

**Example 1**

```
Input:  n = 4, t = 5, a = [3,1,2,1]
Output: 3
```

If Valera starts with book 2, he reads books 2, 3 and 4 in 1 + 2 + 1 = 4 minutes, which fits into 5 minutes. Reading 4 books would take 7 minutes, so 3 is the maximum.
**Example 2**

```
Input:  n = 3, t = 3, a = [2,2,3]
Output: 1
```

Any two consecutive books take at least 4 minutes, which is more than 3, so Valera can read only one book, for example book 1.

## Constraints

- `1 <= n <= 10^5`
- `1 <= t <= 10^9`
- `1 <= a_i <= 10^4`

## Hints

<details><summary>Hint 1</summary>

This is the longest contiguous subarray with sum at most t.

</details>

<details><summary>Hint 2</summary>

Since all reading times are positive, a 2-pointer sliding window applies directly.

</details>

<details><summary>Hint 3</summary>

Expand the right edge adding to a running total, shrink the left edge while the total exceeds t.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long t;
    cin >> n >> t;
    vector<int> a(n);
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
        long t = sc.nextLong();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, t = map(int, input().split())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, t] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 5
3 1 2 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
3 3
2 2 3
```

Expected output:

```
1
```

