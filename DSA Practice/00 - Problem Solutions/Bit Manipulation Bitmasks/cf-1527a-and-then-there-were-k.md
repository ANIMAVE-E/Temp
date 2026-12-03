# And Then There Were K

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: bitmasks · Category: Bit Manipulation Bitmasks

> Find the largest k such that the bitwise AND of every integer from n down to k equals zero, by locating the highest set bit of n.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1527a-and-then-there-were-k  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1527a-and-then-there-were-k

## Problem Statement

Given an integer n, find the maximum value of k such that the bitwise AND of every integer from n down to k, taken all together, equals 0.

![Taking the AND of a shrinking range of numbers eventually zeroes out every bit, and we want the largest range that still reaches zero.](../images/cf-1527a-and-then-there-were-k/1786261097964-850882902.png)

*Taking the AND of a shrinking range of numbers eventually zeroes out every bit, and we want the largest range that still reaches zero.*

| Field | Detail |
|---|---|
| Problem Summary | Find the largest k such that AND-ing every integer from n down to k together gives exactly 0. |
| Input | Several test cases, each a single integer n. |
| Output | For each test case, the largest valid k. |
| Constraints | n is between 1 and 1000000000. |
| Requirements | The AND is taken across the full contiguous range from n down to k, inclusive. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Highest set bit isolation. |
| Difficulty | Beginner |
| Tags | Bitmasks |
| Interview Focus | Recognizing that the AND of a range only reaches zero once the range spans a full power-of-two boundary, tying the answer directly to the position of n's highest set bit. |

---

## Understand the Problem

The bitwise AND of a range of consecutive integers only becomes zero once that range includes both a number with the highest bit set and a smaller number where that same bit is not set. Since the largest power of two not exceeding n is the first number below n where the highest bit flips off, the range must extend down to one less than that power of two before the AND can possibly reach zero.

> **A Simple Way to Picture This**
> 
> Picture climbing down a staircase of powers of two, 16, 8, 4, 2, 1. As long as you stay on or above the top step matching n's highest bit, every number you pass still carries that top bit, so the running AND keeps it set. The moment you step below that landing, the top bit finally disappears from the running total, along with the rest, since the range crosses cleanly into the next lower power-of-two block.

---

## Understand with Examples

### Example: n = 5

Written in binary, 5 is 101. The largest power of two not exceeding 5 is 4, which is 100 in binary. AND-ing 5 with 4 gives 100, still nonzero, since both share the top bit. AND-ing that result with 3, which is 011 in binary, finally clears every bit, giving 0. So the answer is 3, one less than 4, matching the expected output.

![The AND stays nonzero until the range crosses below the largest power of two not exceeding n.](../images/cf-1527a-and-then-there-were-k/1786261100119-340938730.png)

*The AND stays nonzero until the range crosses below the largest power of two not exceeding n.*

### Example: n = 17

Written in binary, 17 is 10001. The largest power of two not exceeding 17 is 16, which is 10000. The moment the range reaches down to 15, which is 01111, the top bit finally clears, and every other bit clears too, since 15 is exactly one less than 16. So the answer is 15, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: find the largest power of two that does not exceed n, call it P, which corresponds to n's highest set bit.  
>   
> Observation 2: every integer from n down to P still has that same highest bit set, since P itself is the smallest number in that range still carrying it.  
>   
> Observation 3: the very next number below P, which is P minus 1, does not have that highest bit set at all, and in fact has every lower bit set instead, since P minus 1 in binary is a solid block of 1s one bit shorter than P.  
>   
> Observation 4: AND-ing down to P minus 1 therefore always clears the highest bit, and since P minus 1 contributes no bits of its own beyond that, the entire AND collapses to 0 at that exact point, and never earlier.

![The largest power of two not exceeding n marks the exact boundary where the AND first reaches zero.](../images/cf-1527a-and-then-there-were-k/1786261101898-826441363.png)

*The largest power of two not exceeding n marks the exact boundary where the AND first reaches zero.*

This turns the whole problem into finding the largest power of two not exceeding n, then subtracting one to get the answer directly.

---

## Brute Force Solution

A direct way to solve this is to actually simulate the AND operation, starting from n and moving downward one integer at a time, stopping the moment the running total reaches 0.

### Step by step algorithm

- Start a running total equal to n.
- Move downward one integer at a time, AND-ing each new integer into the running total.
- Stop as soon as the running total reaches 0, and report the integer that caused it.

![Simulating the AND one step at a time eventually reaches zero, but can take many steps for large n.](../images/cf-1527a-and-then-there-were-k/1786261103681-848083483.png)

*Simulating the AND one step at a time eventually reaches zero, but can take many steps for large n.*

**python**

```python
def brute_force(n):
    total = n
    k = n
    while total != 0:
        k -= 1
        total &= k
    return k
```

**java**

```java
static int bruteForce(int n) {
    int total = n;
    int k = n;
    while (total != 0) {
        k--;
        total &= k;
    }
    return k;
}
```

**cpp**

```cpp
int bruteForce(int n) {
    int total = n;
    int k = n;
    while (total != 0) {
        k--;
        total &= k;
    }
    return k;
}
```

### Why the code is written this way

- The running total is updated one integer at a time, exactly mirroring the problem's own definition of the range AND.
- The loop stops the instant the running total first reaches 0, guaranteeing the largest valid k is found.

---

## Analyze the Brute Force

This method is correct, since it directly simulates the AND operation exactly as described. But the number of steps needed can be as large as roughly half of n, since the range must shrink all the way down to just below the nearest power of two, which can be extremely slow when n is close to a billion.

> **Time and Space Complexity**
> 
> Time: O(n) in the worst case, far too slow for n up to a billion.  
> Space: O(1) extra.

The brute force wastes enormous effort stepping downward one integer at a time, when the exact stopping point can be computed directly just by locating n's highest set bit.

---

## Optimize the Solution

Find the largest power of two not exceeding n directly, then subtract one to get the answer, without simulating any AND operations at all.

- Start with a candidate power of two equal to 1.
- Repeatedly double this candidate as long as doubling it would still not exceed n.
- Once the largest such power of two is found, subtract one from it to get the final answer.

---

## Optimized Solution

### Dry run for n = 17

Starting from 1, doubling repeatedly gives 2, 4, 8, and 16, each still not exceeding 17. Doubling once more would give 32, which exceeds 17, so the search stops at 16. Subtracting one from 16 gives 15, matching the expected answer directly, without ever simulating the actual AND operation.

### Why This Works

The largest power of two not exceeding n is exactly the value represented by n's highest set bit alone. Every integer from n down to that power of two shares this same highest bit, keeping the running AND nonzero throughout. The moment the range reaches one less than that power of two, the highest bit finally clears, and since that specific number contributes no other overlapping bits to clash with, the entire AND collapses to 0 at exactly that point, never earlier and never later.

![Doubling a candidate power of two until it would exceed n directly locates the exact stopping boundary.](../images/cf-1527a-and-then-there-were-k/1786261105221-801964610.png)

*Doubling a candidate power of two until it would exceed n directly locates the exact stopping boundary.*

### Code walkthrough

**python**

```python
def solve(n):
    p = 1
    while p * 2 <= n:
        p *= 2
    return p - 1
```

**java**

```java
static int solve(int n) {
    int p = 1;
    while (p * 2 <= n) {
        p *= 2;
    }
    return p - 1;
}
```

**cpp**

```cpp
int solve(int n) {
    int p = 1;
    while (p * 2 <= n) {
        p *= 2;
    }
    return p - 1;
}
```

---

## Further Optimization (If Possible)

Doubling a candidate value until it exceeds n takes only about 30 steps even for the largest allowed n, since values double at every step. This is already logarithmic in n, and using a built in highest-bit-position function would only shave off a small constant factor, since the number of bits involved is already tiny.

> **Why There Is Only One Real Rule Here**
> 
> Once the highest set bit of n is located, the entire answer is a single subtraction. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate the AND step by step) | O(n) | O(1) extra | Correct but far too slow for large n. |
| Optimized (locate the highest set bit directly) | O(log n) | O(1) extra | The expected answer, a handful of doublings instead of a full simulation. |

---

## Key Takeaways

The core idea is that the range AND only reaches zero once it crosses below the largest power of two not exceeding n, tying the entire answer directly to the position of n's highest set bit.

### Common Mistakes

- Simulating the AND operation step by step instead of directly locating the highest set bit.
- Off by one errors, forgetting to subtract one from the located power of two.
- Assuming the answer relates to the lowest set bit of n instead of the highest one.
- Not handling n equal to 1 correctly, where the only power of two not exceeding it is 1 itself, giving an answer of 0.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | The largest power of two not exceeding 1 is 1 itself, giving an answer of 0. |
| n is itself a power of two | The answer is exactly n minus 1. |
| n is one less than a power of two | The answer is n itself, unchanged, since n already equals that boundary. |
| Very large n, near the upper constraint | The doubling approach still finishes in only about 30 steps. |

### Interview Tips

This problem rewards recognizing that the AND of a shrinking range behaves in a very structured way tied to powers of two, rather than needing any actual simulation. Explaining clearly why the highest bit of n stays set until the range crosses a power-of-two boundary, and why it clears completely at exactly that point, demonstrates a solid grasp of how bitwise AND interacts with consecutive integer ranges.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the operation were bitwise OR instead of AND, think about how the answer would change completely, since OR only ever adds bits, never clears them.  
>   
> If they say can you solve this without any loop at all, think about using a built in function that directly returns the position of the highest set bit.  
>   
> If they say what if you needed the smallest k for a different target value instead of 0, think about how the boundary condition would need to change accordingly.

### Interview Follow up Questions

- How would you solve this using a built in highest-bit-position function instead of a doubling loop?
- What changes if the operation were bitwise OR instead of bitwise AND?
- Can you find the minimum k such that the range AND equals some other specific target value, not just 0?
- How would this problem change if n could be much larger, requiring 64-bit or bigger integer handling?

### Pattern Connections

- Highest set bit problems, where locating the most significant bit of a number directly answers the question.
- Range bitwise operation problems, where consecutive integers interact predictably around power-of-two boundaries.
- Any problem where doubling or halving a candidate value replaces an otherwise linear search.

> **Complexity Summary**
> 
> The optimized method runs in O(log n) time and O(1) extra space, locating the highest set bit through repeated doubling.

---

## Final Summary

- Pattern: highest set bit isolation.
- Core Idea: the range AND only reaches zero once it crosses below the largest power of two not exceeding n, so the answer is that power of two minus one.
- Time: O(log n) for the optimized method. O(n) for the brute force simulation.
- Space: O(1) extra for both methods.
- Most Important Observation: every integer down to the largest power of two not exceeding n still shares n's highest bit, which only clears once the range crosses that exact boundary.
- Interview Difficulty: easy, a clean example of connecting bitwise AND behavior to powers of two.
- One line memory trick: find the largest power of two at most n, then subtract one.

---

# Practice in the code editor

## Problem

Given an integer n, find the maximum value of the integer k such that the following condition holds:

n & (n - 1) & (n - 2) & (n - 3) & ... & k = 0

where & denotes the bitwise AND operation. In other words, take the bitwise AND of every integer from n down to k inclusive; the result must be 0, and k must be as large as possible.

Notes:
- k may be equal to 0. For example, for n = 1 the AND of 1 alone is 1, but 1 & 0 = 0, so k = 0.
- If k = n, the AND is just n itself, which is not 0 because n >= 1.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one integer n.

Output format: For each test case print, on its own line, the maximum k that satisfies the condition.

## Examples

**Example 1**

```
Input:  t = 3, n = 2, 5, 17
Output: 1
3
15
```

For n = 2: 2 & 1 = 0, so k = 1. For n = 5: 5 & 4 = 4 and 5 & 4 & 3 = 0, so k = 3. For n = 17: 17 & 16 = 16, and the AND stays non zero until 15 is included, so k = 15.
**Example 2**

```
Input:  t = 1, n = 1
Output: 0
```

The AND of 1 alone is 1, which is not 0. Including 0 gives 1 & 0 = 0, so k = 0.
**Example 3**

```
Input:  t = 1, n = 1000000000
Output: 536870911
```

The highest set bit of n is 2^29 = 536870912. All numbers from n down to 2^29 keep that bit, and adding 2^29 - 1 = 536870911 clears it, so k = 536870911.

## Constraints

- `1 <= t <= 3 * 10^4`
- `1 <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

The AND of the range stays nonzero as long as every number in it shares n's highest set bit.

</details>

<details><summary>Hint 2</summary>

That highest bit clears exactly when the range crosses below the largest power of two not exceeding n.

</details>

<details><summary>Hint 3</summary>

Find that largest power of two, then subtract one to get the answer.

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

        // Write your solution here.
        // Find the largest power of 2 at most n, then subtract 1.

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

            // Write your solution here.
            // Find the largest power of 2 at most n, then subtract 1.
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

        # Write your solution here.
        # Find the largest power of 2 at most n, then subtract 1.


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

  // Write your solution here.
  // Find the largest power of 2 at most n, then subtract 1.
}

```

## Sample test cases

**Test 1**

Input:

```
3
2
5
17
```

Expected output:

```
1
3
15
```

