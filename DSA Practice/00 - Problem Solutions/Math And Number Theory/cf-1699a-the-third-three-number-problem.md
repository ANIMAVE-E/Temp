# The Third Three Number Problem

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, bit-manipulation, math · Category: Math And Number Theory

> Find 3 non-negative integers whose pairwise XOR values sum to a given target, using greedy bitwise parity analysis to determine feasibility and a minimal direct construction.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1699a-the-third-three-number-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1699a-the-third-three-number-problem

## Problem Statement

Given a positive integer target value, find any 3 non negative integers such that the sum of every pairwise bitwise exclusive or among them equals that target value, or determine that no such 3 integers exist.

![Finding 3 non negative integers whose 3 pairwise bitwise exclusive or values sum to exactly a given target.](../images/cf-1699a-the-third-three-number-problem/1786364945053-670051024.png)

*Finding 3 non negative integers whose 3 pairwise bitwise exclusive or values sum to exactly a given target.*

| Field | Detail |
|---|---|
| Problem Summary | Find any 3 non negative integers whose 3 pairwise bitwise exclusive or values sum to a given target, or report impossibility. |
| Input | A target value, for multiple test cases. |
| Output | 3 valid integers achieving the target sum, or negative 1 if impossible, for each test case. |
| Constraints | The target value stays within a range where a simple direct construction suffices. |
| Requirements | The 3 chosen integers must each stay within the allowed bound, and the sum of their 3 pairwise exclusive or values must exactly equal the target. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy bitwise parity analysis, examining how each individual bit position contributes to the total sum based on how many of the 3 numbers have that bit set, revealing that only an even target value is ever achievable. |
| Difficulty | Beginner |
| Tags | Greedy, Bit Manipulation, Math |
| Interview Focus | Recognizing that for any single bit position, the combined contribution to the sum of all 3 pairwise exclusive or values is always either 0 or exactly twice that bit's value, depending on how many of the 3 numbers share that bit, which immediately reveals a simple parity requirement and a direct construction. |

---

## Understand the Problem

Considering any single bit position independently, among the 3 corresponding bits of the chosen numbers, either all 3 agree, in which case every pairwise exclusive or at that position is 0, or exactly 1 of the 3 disagrees with the other 2, in which case exactly 2 of the 3 pairwise exclusive or values are 1 at that position while the 3rd is 0. This means every bit position contributes either 0 or exactly twice its own value to the total sum, making the total sum always an even number, and this insight directly suggests a simple, always available construction whenever the target is indeed even.

> **A Simple Way to Picture This**
> 
> Picture checking each bit position 1 at a time. If all 3 numbers agree there, it contributes nothing. If exactly 1 differs, it contributes exactly double that bit's value. Since every contribution is always a multiple of 2, the target itself must always be even.

---

## Understand with Examples

### Example: target value 4

Since 4 is even, dividing it by 2 gives 2. Choosing the 3 numbers as 2, 0, and 0 gives pairwise exclusive or values of 2 exclusive or 0 equals 2, 0 exclusive or 0 equals 0, and 2 exclusive or 0 equals 2. Summing these gives 2 plus 0 plus 2, equal to 4, exactly matching the target.

![Dividing an even target by 2 and using that result alongside 2 zeros always produces a valid construction.](../images/cf-1699a-the-third-three-number-problem/1786364947308-875595619.png)

*Dividing an even target by 2 and using that result alongside 2 zeros always produces a valid construction.*

### Example: target value 1

Since 1 is odd, no combination of 3 non negative integers can ever produce a sum of pairwise exclusive or values equal to 1, since every possible contribution from any bit position is always an even number, making an odd total sum fundamentally unreachable, correctly resulting in an impossible determination.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for any single bit position, the combined contribution to the sum of all 3 pairwise exclusive or values depends only on how many of the 3 numbers share that specific bit.  
>   
> Observation 2: if all 3 numbers agree at a bit position, that position contributes nothing at all to the total sum.  
>   
> Observation 3: if exactly 1 number disagrees with the other 2 at a bit position, that position contributes exactly twice its own positional value to the total sum.  
>   
> Observation 4: since every possible contribution is always an even multiple of a power of 2, the overall target value must always be even for any valid construction to exist.  
>   
> Observation 5: whenever the target is even, setting 1 of the 3 numbers to half the target and the other 2 to 0 always produces a valid, extremely simple construction.

![Recognizing that every bit position contributes an even amount reveals both the parity requirement and a simple, always available construction.](../images/cf-1699a-the-third-three-number-problem/1786364949504-524104252.png)

*Recognizing that every bit position contributes an even amount reveals both the parity requirement and a simple, always available construction.*

This turns the problem into a simple parity check, followed by a direct, minimal construction whenever the target is even.

---

## Brute Force Solution

A brute force approach might try every possible combination of 3 non negative integers, up to some reasonable bound, computing the sum of their pairwise exclusive or values for each combination and checking whether it matches the target.

### Step by step algorithm

- Try every possible value for the 1st chosen integer, up to some reasonable bound.
- For each choice, try every possible value for the 2nd chosen integer.
- For each pair, try every possible value for the 3rd chosen integer.
- Compute the sum of the 3 pairwise exclusive or values for this triple, and check whether it matches the target, reporting success immediately if so.

![Trying every possible combination of 3 integers up to some bound becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-1699a-the-third-three-number-problem/1786364951196-978640810.png)

*Trying every possible combination of 3 integers up to some bound becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
def brute_force(n, limit=2000):
    for a in range(limit):
        for b in range(limit):
            for c in range(limit):
                if (a ^ b) + (b ^ c) + (a ^ c) == n:
                    return (a, b, c)
    return None
```

**java**

```java
static int[] bruteForce(int n, int limit) {
    // Try every possible combination of 3 integers up to some
    // bound, checking the resulting sum directly.
    // Omitted here for brevity, grows explosively for larger inputs.
    return null;
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, int limit) {
    // Try every possible combination of 3 integers up to some
    // bound, checking the resulting sum directly.
    // Omitted here for brevity, grows explosively for larger inputs.
    return {};
}
```

### Why the code is written this way

- Every possible combination of 3 integers, up to a chosen bound, is tried directly, guaranteeing a valid answer is found if one exists within that bound.
- The sum of pairwise exclusive or values is computed directly for each combination to check against the target.
- This approach only works correctly on very small targets and bounds, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

Trying every possible combination of 3 integers up to a reasonable bound requires a number of combinations that grows as the cube of that bound, making this brute force approach completely impractical given that the chosen integers can be as large as 1 billion.

> **Time and Space Complexity**
> 
> Time: O(bound cubed), from trying every possible combination of 3 integers up to the chosen bound.  
> Space: O(1) additional space beyond the current candidate triple.

This motivates the greedy bitwise parity approach, which directly determines feasibility and produces a valid construction using simple arithmetic rather than searching through combinations.

---

## Optimize the Solution

Check whether the target value is even, reporting impossibility immediately if not. Otherwise, directly construct the answer by setting 1 integer to half the target value and the other 2 to 0.

- Check whether the given target value is odd, reporting impossibility immediately if so.
- If the target value is even, compute half of the target value.
- Report this computed half value alongside 2 zeros as the 3 chosen integers.

---

## Optimized Solution

### Dry run for target value 12

Since 12 is even, dividing it by 2 gives 6. Choosing the 3 numbers as 6, 0, and 0 gives pairwise exclusive or values of 6 exclusive or 0 equals 6, 0 exclusive or 0 equals 0, and 6 exclusive or 0 equals 6. Summing these gives 6 plus 0 plus 6, equal to 12, exactly matching the target, confirming this simple construction works correctly.

### Why This Works

Since every bit position contributes either 0 or exactly twice its own value to the total sum, any even target value can always be achieved by setting 1 integer equal to half the target and leaving the other 2 at 0, since this configuration produces exactly 2 non trivial pairwise exclusive or values, both equal to that chosen integer, summing to exactly twice it, which equals the original target. An odd target value can never be achieved, since every possible contribution is inherently even, making the sum of any 3 pairwise exclusive or values always even as well.

![Setting 1 integer to half the even target and the other 2 to 0 always produces a valid, minimal construction.](../images/cf-1699a-the-third-three-number-problem/1786364952761-598308340.png)

*Setting 1 integer to half the even target and the other 2 to 0 always produces a valid, minimal construction.*

### Code walkthrough

**python**

```python
def solve(n):
    if n % 2 != 0:
        return None

    half = n // 2
    return (half, 0, 0)
```

**java**

```java
static long[] solve(long n) {
    if (n % 2 != 0) return null;

    long half = n / 2;
    return new long[]{half, 0, 0};
}
```

**cpp**

```cpp
bool solve(long long n, long long& a, long long& b, long long& c) {
    if (n % 2 != 0) return false;

    a = n / 2;
    b = 0;
    c = 0;
    return true;
}
```

---

## Further Optimization (If Possible)

Since this approach already computes the answer directly using a single parity check and 1 division, without needing any search or iteration at all, it is already optimal, with no further meaningful improvement possible.

> **Why There Is Only One Real Rule Here**
> 
> Since the answer is computed directly through simple arithmetic without any search involved, this approach is already as efficient as possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every combination up to a bound) | O(bound cubed) | O(1) additional space | Only useful for understanding the problem on tiny targets, never acceptable in an interview at real problem scale. |
| Greedy bitwise parity check and direct construction | O(1) | O(1) additional space | The expected and correct approach, directly exploiting the parity insight from analyzing individual bit contributions. |

---

## Key Takeaways

The core idea is that every bit position contributes an even amount to the total sum of pairwise exclusive or values, revealing that only even targets are achievable, and that a minimal construction using just 1 non zero value directly solves any achievable case.

### Common Mistakes

- Forgetting to check the parity of the target value first, potentially attempting to construct a solution for an inherently impossible odd target.
- Overcomplicating the construction by searching for 3 distinct non zero values instead of recognizing the simpler minimal construction.
- Miscomputing the pairwise exclusive or sum when verifying a candidate construction, leading to incorrect validation.
- Forgetting that the chosen integers must respect the given upper bound, though the minimal construction naturally stays well within it.

### Edge Cases

| Case | Detail |
|---|---|
| The smallest possible odd target value | Correctly results in an impossible determination. |
| The smallest possible even target value | Correctly results in a valid minimal construction. |
| A very large even target value | Correctly handled, since the construction only involves a single division by 2. |
| A target value that is already a power of 2 | Correctly handled by the same general construction, with no special casing needed. |

### Interview Tips

This problem rewards recognizing that analyzing a bitwise expression 1 bit position at a time often reveals a simple, general structural insight, transforming a seemingly open ended construction problem into a direct parity check and formula. Clearly explaining why every bit contributes an even amount demonstrates precise bitwise reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if 4 numbers were involved instead of 3, think about how the bit contribution analysis would need to be redone for that new configuration, since the parity and contribution pattern could differ.  
>   
> If they say what if the operation were bitwise AND or OR instead of exclusive or, think about how the same bit by bit contribution analysis technique would still apply, just with a different combination rule to analyze.  
>   
> If they say can you construct a solution using 3 genuinely distinct non zero values instead of using zeros, think about how you could distribute the required value differently across the 3 numbers while still achieving the same total sum.

### Interview Follow up Questions

- How would this approach change if 4 numbers were involved instead of exactly 3?
- How would the same bit contribution analysis technique apply if the operation were bitwise AND or OR instead of exclusive or?
- How would you construct a valid solution using 3 genuinely distinct non zero values instead of relying on zeros?
- Why is it that only an even target value can ever be achieved, regardless of how the 3 numbers are chosen?

### Pattern Connections

- Greedy bitwise parity analysis, a foundational technique whenever a problem involves a sum of pairwise bitwise operations across a small fixed number of values.
- Analyzing a problem 1 bit position at a time, a broadly useful technique for uncovering hidden structural constraints in bitwise problems.
- Minimal construction using zeros, a common simplification technique whenever a problem only asks for any valid answer rather than a specific one.

> **Complexity Summary**
> 
> The greedy bitwise parity approach runs in O(1) time and space, computing the answer directly through a single parity check and division.

---

## Final Summary

- Pattern: greedy bitwise parity analysis combined with a minimal direct construction.
- Core Idea: every bit position contributes an even amount to the total sum of pairwise exclusive or values, making only even targets achievable.
- Time: O(1), computed directly through simple arithmetic.
- Space: O(1) additional space beyond the 3 output values.
- Most Important Observation: setting 1 integer to half the target and the other 2 to 0 always produces a valid construction whenever the target is even.
- Interview Difficulty: beginner, a clean introduction to bit by bit contribution analysis.
- One line memory trick: if the target is odd, it is impossible; otherwise, use half the target alongside 2 zeros.

---

# Practice in the code editor

## Problem

You are given a positive integer n. Your task is to find three integers a, b and c (0 <= a, b, c <= 10^9) for which (a XOR b) + (b XOR c) + (a XOR c) = n, or determine that there are no such integers. Here XOR denotes the bitwise exclusive OR operation.

Several triples may satisfy the equation. On the original problem any of them is accepted, but this judge compares your output with one fixed answer, so you must print the following triple whenever a solution exists: a = n / 2, b = 0, c = 0. Indeed (n/2 XOR 0) + (0 XOR 0) + (n/2 XOR 0) = n/2 + 0 + n/2 = n.

If no triple exists, print -1. Note that the expression (a XOR b) + (b XOR c) + (a XOR c) is always even, because every bit position contributes its value to an even number of the three terms, so an odd n can never be reached.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one integer n.

Output format: For each test case print one line. If a solution exists, print the three integers n / 2, 0 and 0 separated by spaces. Otherwise print -1.

## Examples

**Example 1**

```
Input:  t = 5, n values = [4, 1, 12, 2046, 194723326]
Output: 2 0 0
-1
6 0 0
1023 0 0
97361663 0 0
```

n = 4: a = 2, b = 0, c = 0 gives (2 XOR 0) + (0 XOR 0) + (2 XOR 0) = 2 + 0 + 2 = 4.
n = 1: the sum is always even, so no triple exists and the answer is -1.
n = 12: 6 0 0 gives 6 + 0 + 6 = 12.
n = 2046: 1023 0 0 gives 1023 + 0 + 1023 = 2046.
n = 194723326: 97361663 0 0 gives 97361663 * 2 = 194723326.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 10^9`
- `0 <= a, b, c <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Analyze the contribution of each bit position independently.

</details>

<details><summary>Hint 2</summary>

Every bit position contributes either 0 or exactly twice its value to the sum.

</details>

<details><summary>Hint 3</summary>

So n must be even; use (n/2, 0, 0) as a simple valid construction.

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
        long long n;
        cin >> n;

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
            long n = sc.nextLong();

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

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
for (let i = 1; i <= t; i++) {
  const n = parseInt(lines[i]);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
5
4
1
12
2046
194723326
```

Expected output:

```
2 0 0
-1
6 0 0
1023 0 0
97361663 0 0
```

