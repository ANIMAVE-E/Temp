# Vasya and Books

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: math, number-theory, simulation · Category: Math And Number Theory

> Given a stack of books and a sequence of requests, report how many books are moved on each request, where taking a book also takes every book above it, using position mapping with a running frontier.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1073b-vasya-and-books  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1073b-vasya-and-books

## Problem Statement

Vasya has n books arranged in a stack, with book a_1 on top and book a_n at the bottom, and every book number appearing exactly once. He performs n steps. In step i he wants to move book b_i into his backpack. If book b_i is still in the stack, he takes it together with every book currently above it in a single motion; if book b_i has already been taken during an earlier step, he does nothing that step. For each of the n steps, report how many books were moved into the backpack during that step.

![Vasya removes a requested book together with every book still sitting above it, in one motion.](../images/cf-1073b-vasya-and-books/1786375849361-507254059.png)

*Vasya removes a requested book together with every book still sitting above it, in one motion.*

| Field | Detail |
|---|---|
| Problem Summary | For each of n requests, report how many books get moved when the requested book and everything above it are taken from the stack. |
| Input | The number of books n, the stack order a from top to bottom, and the request order b. |
| Output | n integers, the count of books moved during each of the n steps. |
| Constraints | The number of books stays large enough that a per step rescan of the stack is too slow. |
| Requirements | Every book number in a and every book number in b is distinct, and every value from 1 to n appears exactly once in each. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Position mapping with a running frontier, recognizing that taking a book always removes a prefix of the still remaining stack, so tracking only the deepest position ever reached is enough to answer every future request instantly. |
| Difficulty | Beginner |
| Tags | Math, Number Theory, Simulation |
| Interview Focus | Recognizing that once a book at some depth is taken, every book above it is gone too, so the set of remaining books is always a contiguous suffix of the original stack, describable by a single running boundary value. |

---

## Understand the Problem

Each book's position in the stack, counted from the top starting at index 0, never changes. Taking a book at some position removes that book and every book at a shallower position, meaning the set of books still remaining in the stack is always exactly the books whose position is deeper than the deepest position taken so far. Answering a request for book b_i therefore comes down to looking up its position and comparing it against the deepest position taken so far.

> **A Simple Way to Picture This**
> 
> Picture the stack as a vertical line of positions from 0 at the top to n minus 1 at the bottom, and a single marker called the frontier that only ever moves downward. Requesting a book either moves the marker further down, taking every newly passed position with it, or does nothing if the marker has already passed that book's position.

---

## Understand with Examples

### Example: stack 1, 2, 3 with requests 2, 1, 3

Book 1 sits at position 0, book 2 at position 1, and book 3 at position 2. The first request is for book 2, at position 1, which is deeper than the starting frontier of negative 1, so positions 0 and 1 are both taken, moving 2 books, and the frontier becomes 1. The second request is for book 1, at position 0, which is not deeper than the current frontier of 1, so book 1 was already taken and 0 books move. The third request is for book 3, at position 2, deeper than the frontier of 1, so 1 book moves and the frontier becomes 2.

![Following the requests 2, 1, 3 against the stack 1, 2, 3 produces the moved counts 2, 0, 1.](../images/cf-1073b-vasya-and-books/1786375851867-168582504.png)

*Following the requests 2, 1, 3 against the stack 1, 2, 3 produces the moved counts 2, 0, 1.*

### Example: stack 3, 1, 4, 2, 5 with requests 4, 5, 1, 3, 2

Book 3 sits at position 0, book 1 at position 1, book 4 at position 2, book 2 at position 3, and book 5 at position 4. Requesting book 4, at position 2, moves positions 0 through 2, so 3 books move and the frontier becomes 2. Requesting book 5, at position 4, moves positions 3 and 4, so 2 books move and the frontier becomes 4. Every remaining request, book 1 at position 1, book 3 at position 0, and book 2 at position 3, all sit at or before the frontier of 4, so each of those steps moves 0 books.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a book's position in the stack, counted from the top, never changes across the whole process.  
>   
> Observation 2: taking a book always takes every book above it too, so the books remaining in the stack always form a contiguous suffix of the original stack.  
>   
> Observation 3: that suffix is completely described by a single number, the deepest position taken so far, which can only move forward.  
>   
> Observation 4: answering a request means comparing its position to that single number, and updating that number when the request reaches a new deepest position.  
>   
> Observation 5: since every book's position can be looked up directly through a precomputed array, each request is answered in constant time.

![Every request either extends the frontier to a new deepest position, or lands on an already passed position and moves nothing.](../images/cf-1073b-vasya-and-books/1786375853757-20222719.png)

*Every request either extends the frontier to a new deepest position, or lands on an already passed position and moves nothing.*

This turns the problem into building one lookup array up front, then making a single pass over the requests while maintaining one running value.

---

## Brute Force Solution

A brute force approach might keep track of which books have already been removed directly, and for every request, scan from the top of the stack downward, marking every not yet removed book as removed, stopping once the requested book itself has been marked.

### Step by step algorithm

- Keep a boolean marker for every position in the stack, all starting as not removed.
- For each requested book, find its position in the original stack.
- If that position is already marked removed, record 0 books moved for this step.
- Otherwise, scan from position 0 down to the requested position, marking every not yet removed position as removed and counting how many were newly marked.
- Record that count as the books moved for this step, then move to the next request.

![Rescanning from the top of the stack for every single request repeats work that a running frontier value would avoid entirely.](../images/cf-1073b-vasya-and-books/1786375855876-218821035.png)

*Rescanning from the top of the stack for every single request repeats work that a running frontier value would avoid entirely.*

**python**

```python
def brute_force(n, a, b):
    pos = {v: i for i, v in enumerate(a)}
    removed = [False] * n
    result = []

    for x in b:
        p = pos[x]
        if removed[p]:
            result.append(0)
            continue
        count = 0
        for i in range(p + 1):
            if not removed[i]:
                removed[i] = True
                count += 1
        result.append(count)

    return result
```

**java**

```java
static int[] bruteForce(int n, int[] a, int[] b) {
    // Mark positions as removed by scanning from the top for every
    // request, stopping once the requested position itself is reached.
    // Omitted here for brevity, mirrors the direct simulation shown in Python.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& a, vector<int>& b) {
    // Mark positions as removed by scanning from the top for every
    // request, stopping once the requested position itself is reached.
    // Omitted here for brevity, mirrors the direct simulation shown in Python.
    return vector<int>(n);
}
```

### Why the code is written this way

- Every request is answered by directly simulating the removal, guaranteeing correctness by construction.
- A boolean marker per position tracks exactly which books remain, matching the problem's own description closely.
- This approach works correctly, but every request can rescan up to the entire stack, growing quadratically with the number of books.

---

## Analyze the Brute Force

Rescanning from the top of the stack for every request means the total work across all n requests can reach the square of the stack size, which is far too slow given the actual problem's guaranteed scale of up to 200000 books.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, from rescanning up to the whole stack on every request.  
> Space: O(n) for the position lookup and the removed markers.

This motivates replacing the per request rescan with a single running frontier value, since the set of remaining books is always a contiguous suffix that a single number can fully describe.

---

## Optimize the Solution

Precompute the position of every book value in the original stack once, then make a single pass over the requests while maintaining the deepest position taken so far, comparing each request's position against it directly instead of rescanning.

![Precomputing every book's position once turns each request into a single constant time lookup and comparison.](../images/cf-1073b-vasya-and-books/1786375857918-646602108.png)

*Precomputing every book's position once turns each request into a single constant time lookup and comparison.*

- Build a lookup array where the entry for each book value stores its index in the original stack, counted from the top starting at 0.
- Initialize a frontier value to negative 1, meaning no position has been taken yet.
- For each request, look up its position using the array built in the first step.
- If that position is at or before the frontier, record 0 books moved, since that book is already gone.
- Otherwise, record the position minus the frontier as the books moved this step, then update the frontier to that position.

---

## Optimized Solution

### Dry run for stack 3, 1, 4, 2, 5 with requests 4, 5, 1, 3, 2

The position array maps book 3 to index 0, book 1 to index 1, book 4 to index 2, book 2 to index 3, and book 5 to index 4. The frontier starts at negative 1. Requesting book 4 looks up position 2, deeper than the frontier, so 3 books move and the frontier becomes 2. Requesting book 5 looks up position 4, deeper than the frontier, so 2 books move and the frontier becomes 4. The remaining requests, book 1 at position 1, book 3 at position 0, and book 2 at position 3, all sit at or before the frontier of 4, so each moves 0 books, matching the earlier manual trace exactly.

### Why This Works

Since taking a book always takes every book above it too, the books remaining in the stack are always exactly those whose original position is deeper than the deepest position taken so far. A single frontier value fully captures that boundary, so answering any request only needs comparing its precomputed position against that one number, and the frontier only ever moves forward, never backward, since a book once taken can never become untaken.

![The frontier value alone always fully describes which books remain, since taken books always form a prefix of the original stack.](../images/cf-1073b-vasya-and-books/1786375860152-245890032.png)

*The frontier value alone always fully describes which books remain, since taken books always form a prefix of the original stack.*

### Code walkthrough

**python**

```python
def solve(n, a, b):
    pos = [0] * (n + 1)
    for i, v in enumerate(a):
        pos[v] = i

    frontier = -1
    result = []
    for x in b:
        p = pos[x]
        if p <= frontier:
            result.append(0)
        else:
            result.append(p - frontier)
            frontier = p

    return result
```

**java**

```java
static int[] solve(int n, int[] a, int[] b) {
    int[] pos = new int[n + 1];
    for (int i = 0; i < n; i++) pos[a[i]] = i;

    int frontier = -1;
    int[] result = new int[n];
    for (int i = 0; i < n; i++) {
        int p = pos[b[i]];
        if (p <= frontier) {
            result[i] = 0;
        } else {
            result[i] = p - frontier;
            frontier = p;
        }
    }
    return result;
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& a, vector<int>& b) {
    vector<int> pos(n + 1);
    for (int i = 0; i < n; i++) pos[a[i]] = i;

    int frontier = -1;
    vector<int> result(n);
    for (int i = 0; i < n; i++) {
        int p = pos[b[i]];
        if (p <= frontier) {
            result[i] = 0;
        } else {
            result[i] = p - frontier;
            frontier = p;
        }
    }
    return result;
}
```

---

## Further Optimization (If Possible)

Since building the position lookup and making a single pass over the requests each take time proportional to the number of books, with no repeated work anywhere, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Every book's position must be looked up at least once, and every request must be examined at least once, both of which are already achieved in linear passes, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rescan from the top each request) | O(n squared) | O(n) | Correct but far too slow at the actual problem's guaranteed scale of up to 200000 books. |
| Position mapping with a running frontier | O(n) | O(n) | The expected and correct approach, directly exploiting that taken books always form a growing prefix. |

---

## Key Takeaways

The core idea is that taking a book always takes every book above it too, so the remaining stack is always a contiguous suffix fully described by a single frontier value, letting every request be answered in constant time after one linear precomputation pass.

### Common Mistakes

- Rescanning the stack on every request instead of maintaining a single running frontier value.
- Forgetting that the frontier can only move forward, and mistakenly resetting or recomputing it per request.
- Mixing up whether a position counts from the top or the bottom of the stack when building the lookup array.
- Forgetting to update the frontier after a request that does move books, causing later requests to be answered incorrectly.

### Edge Cases

| Case | Detail |
|---|---|
| A single book in the stack | Correctly handled, the one request either moves that 1 book or, if repeated conceptually, would already show 0. |
| The very first request targets the bottom most book | Correctly moves every book in the stack in a single step, matching the full stack size. |
| Requests target books in the exact same order as the stack from top to bottom | Correctly results in every step moving exactly 1 book. |
| A request targets a book whose position has already been passed by the frontier | Correctly results in 0 books moved for that step. |

### Interview Tips

This problem rewards recognizing that a seemingly stateful removal process, taking a book and everything above it, collapses into tracking a single monotonically moving boundary rather than simulating the stack directly. Clearly explaining why the remaining books always form a contiguous suffix demonstrates strong structural reasoning about the problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if requests could also target books already known to be removed and you needed to report that explicitly, think about how the same frontier comparison already tells you that directly.  
>   
> If they say what if the stack could also grow with new books inserted mid process, think about how a single frontier value would no longer be enough, and what structure could still support fast lookups.  
>   
> If they say can you prove the frontier never needs to move backward, think through why a book once taken can never logically return to the stack.

### Interview Follow up Questions

- How would you adapt this approach if books could be reinserted into the stack after being taken?
- Can you prove why the set of remaining books always forms a contiguous suffix of the original stack?
- How would you modify this approach to also report which specific books were moved during each step, not just the count?
- What would change if multiple people were taking books from the same stack concurrently?

### Pattern Connections

- Position mapping through a precomputed lookup array, a widely useful technique whenever values need to be compared by their original location rather than their value directly.
- Monotonic boundary tracking, a pattern that appears whenever a process only ever grows or shrinks in one direction, letting a single value replace an explicit simulation.
- Reducing a stateful simulation into a single comparison per step, a valuable general skill for avoiding unnecessary repeated work.

> **Complexity Summary**
> 
> The position mapping with a running frontier approach runs in O(n) time, from one pass to build the lookup array and one pass to answer every request, using O(n) additional space for that lookup array.

---

## Final Summary

- Pattern: position mapping with a running frontier value.
- Core Idea: taking a book always takes every book above it too, so the remaining stack is always a contiguous suffix describable by a single boundary.
- Time: O(n), from one pass to build the position lookup and one pass over the requests.
- Space: O(n), for the position lookup array.
- Most Important Observation: the frontier only ever moves forward, and comparing a request's position against it answers that request in constant time.
- Interview Difficulty: beginner, a clean introduction to monotonic boundary tracking.
- One line memory trick: taking a book takes everything above it too, so just track the deepest point reached so far.

---

# Practice in the code editor

## Problem

Vasya has n books, numbered from 1 to n, arranged in a stack. The topmost book has number a_1, the next one a_2, and so on; the book at the bottom has number a_n. All numbers are distinct.

Vasya wants to move all the books into his backpack in n steps. During the i-th step he wants to move the book number b_i. If book b_i is still in the stack, he takes it together with all the books above it and puts them into the backpack. Otherwise he does nothing and goes to the next step. All b_i are distinct.

For example, if the books are stacked as [1, 2, 3] (book 1 on top) and Vasya moves them in the order [2, 1, 3], then during the first step he moves two books (1 and 2), during the second step he does nothing because book 1 is already in the backpack, and during the third step he moves one book (book 3).

Find the number of books Vasya puts into his backpack during each step.

Input format: The first line contains n. The second line contains n integers a_1, a_2, ..., a_n, the stack from top to bottom. The third line contains n integers b_1, b_2, ..., b_n, the order of the steps.

Output format: Print n integers separated by spaces; the i-th one is the number of books moved during step i.

## Examples

**Example 1**

```
Input:  n = 3, a = [1,2,3], b = [2,1,3]
Output: 2 0 1
```

Step 1 takes book 2 and book 1 above it. Step 2 finds book 1 already gone. Step 3 takes book 3. The answer is 2 0 1.
**Example 2**

```
Input:  n = 5, a = [3,1,4,2,5], b = [4,5,1,3,2]
Output: 3 2 0 0 0
```

Step 1 takes books 3, 1 and 4. Step 2 takes books 2 and 5. Books 1, 3 and 2 are already gone, so the last three steps move nothing.

## Constraints

- `1 <= n <= 2 * 10^5`
- `1 <= a_i, b_i <= n`
- `All a_i are distinct and all b_i are distinct`

## Hints

<details><summary>Hint 1</summary>

Map each book value to its position in the stack so any request can be looked up in O(1).

</details>

<details><summary>Hint 2</summary>

Track only the deepest position removed so far as a single running frontier value.

</details>

<details><summary>Hint 3</summary>

If a request's position is at or before the frontier, that book is already gone.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n), b(n);
    for (auto &v : a) cin >> v;
    for (auto &v : b) cin >> v;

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
        int[] a = new int[n];
        int[] b = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();
        for (int i = 0; i < n; i++) b[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))
    b = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);
const b = lines[2].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
1 2 3
2 1 3
```

Expected output:

```
2 0 1
```

