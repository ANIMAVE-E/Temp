# Moderate Modular Mode

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: math, number-theory, constructive · Category: Math And Number Theory

> Find any positive integer n such that n mod x equals y mod n, given even integers x and y, using a direct 2 case construction based on comparing x and y.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1348c-moderate-modular-mode  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1348c-moderate-modular-mode

## Problem Statement

Given 2 even integers x and y, find a positive integer n, no larger than 2 times 10 to the power 18, such that n divided by x leaves the same remainder as y divided by n. Any value of n satisfying this condition is accepted, and it is guaranteed that at least 1 such value always exists.

![Finding a value n whose remainder when divided by x matches y's remainder when divided by n, using x and y both being even.](../images/cf-1348c-moderate-modular-mode/1786379864795-664749713.png)

*Finding a value n whose remainder when divided by x matches y's remainder when divided by n, using x and y both being even.*

| Field | Detail |
|---|---|
| Problem Summary | Find any positive integer n, within the allowed range, such that n mod x equals y mod n. |
| Input | The 2 even integers x and y. |
| Output | Any valid n satisfying the required remainder equality. |
| Constraints | x and y are both guaranteed to be even, and can be large enough that searching for n directly is far too slow. |
| Requirements | The reported n must be a positive integer no larger than 2 times 10 to the power 18, and the remainder equality must hold exactly. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive remainder matching, recognizing that a direct value can be built from x and y using 1 of 2 simple constructions, chosen based on which of x or y is larger, without ever needing to search. |
| Difficulty | Intermediate |
| Tags | Math, Number Theory, Constructive |
| Interview Focus | Recognizing that when x exceeds y, a simple sum already satisfies the condition, and that when y is at least x, landing exactly halfway across y's remainder gap relative to x produces the needed match, relying specifically on that remainder always being even. |

---

## Understand the Problem

When x is larger than y, choosing n equal to x plus y makes n divided by x leave remainder y directly, since y is already smaller than x, and also makes y divided by n leave remainder y directly, since y is smaller than n as well, so both sides match immediately. When y is at least x, the largest multiple of x not exceeding y, together with y itself, defines a gap equal to y's remainder modulo x, and since x and y are both even, this remainder is always itself even, meaning it can be split exactly in half. Landing at the point exactly halfway across that gap gives a value whose remainder relative to x, and whose relationship to y, both work out to that same half sized value.

> **A Simple Way to Picture This**
> 
> Picture 2 different fixes depending on which of x or y is bigger, either simply adding them together, or finding the last multiple of x before y and stepping exactly halfway toward y from there.

---

## Understand with Examples

### Example: x equals 8, y equals 4

Since x is larger than y, using n equal to x plus y gives 12. Checking, 12 divided by 8 leaves a remainder of 4, and 4 divided by 12 leaves a remainder of 4 as well, matching exactly.

![Since x exceeds y here, adding them directly gives a value whose remainders on both sides match automatically.](../images/cf-1348c-moderate-modular-mode/1786379867162-319104800.png)

*Since x exceeds y here, adding them directly gives a value whose remainders on both sides match automatically.*

### Example: x equals 4, y equals 8

Since y is at least x, the largest multiple of 4 not exceeding 8 is 8 itself, giving a remainder gap of 0. Landing halfway across a gap of 0 stays at 8, so n equals 8. Checking, 8 divided by 4 leaves a remainder of 0, and 8 divided by 8 also leaves a remainder of 0, matching exactly.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: when x is larger than y, since y is smaller than both x and any value at least as large as x, choosing n equal to x plus y makes both remainders simply equal y itself.  
>   
> Observation 2: when y is at least x, the position of y relative to the nearest smaller multiple of x defines a fixed gap, which is exactly y's remainder modulo x.  
>   
> Observation 3: since x and y are both guaranteed even, this remainder gap is always itself even, so it can be split exactly in half without any fractional leftover.  
>   
> Observation 4: choosing n exactly halfway across that gap makes n's own remainder modulo x equal to half the gap, since n sits that far past the nearest smaller multiple of x.  
>   
> Observation 5: the same halfway point also makes y's remainder modulo n equal to that same half gap value, since y sits exactly that same distance past n.

![2 clean constructions, chosen by comparing x and y, always produce a value with matching remainders on both sides.](../images/cf-1348c-moderate-modular-mode/1786379869121-838648420.png)

*2 clean constructions, chosen by comparing x and y, always produce a value with matching remainders on both sides.*

This turns the problem into picking 1 of 2 direct formulas, based on comparing x and y, with no searching required.

---

## Brute Force Solution

A brute force approach might try every possible candidate value of n starting from 1 upward, computing both remainders for each candidate and stopping at the first one where they match.

### Step by step algorithm

- Start with a candidate value of n equal to 1.
- Compute n divided by x, taking the remainder.
- Compute y divided by n, taking the remainder.
- Check whether these 2 remainders are equal, and if so, report this candidate as the answer.
- Otherwise, increase the candidate by 1 and repeat, continuing until a match is found.

![Searching candidate values 1 at a time repeats an enormous amount of work that a direct construction avoids entirely.](../images/cf-1348c-moderate-modular-mode/1786379871086-692596134.png)

*Searching candidate values 1 at a time repeats an enormous amount of work that a direct construction avoids entirely.*

**python**

```python
def brute_force(x, y):
    n = 1
    while True:
        if n % x == y % n:
            return n
        n += 1
```

**java**

```java
static long bruteForce(long x, long y) {
    // Try every candidate value of n starting from 1, checking both
    // remainders directly until a match is found.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 1;
}
```

**cpp**

```cpp
long long bruteForce(long long x, long long y) {
    // Try every candidate value of n starting from 1, checking both
    // remainders directly until a match is found.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 1;
}
```

### Why the code is written this way

- Every candidate value is checked directly, guaranteeing correctness by exhaustive search.
- Both remainders are computed fresh for each candidate, matching the problem's requirement exactly.
- This approach works correctly on tiny values, but the first matching candidate can be extremely large, making this search completely impractical at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Searching candidate values 1 at a time offers no guarantee of finding a match quickly, since the smallest valid n can be extremely large relative to x and y, making this approach completely impractical once x and y approach the actual problem's guaranteed scale of up to 2 times 10 to the power 18.

> **Time and Space Complexity**
> 
> Time: unbounded in the worst case, since the smallest valid n is not predictable through incremental search.  
> Space: O(1) additional space beyond the current candidate.

This motivates constructing n directly using the relationship between x and y, rather than searching for it incrementally.

---

## Optimize the Solution

Compare x and y directly. If x is larger, report x plus y immediately. Otherwise, compute y's remainder modulo x, halve it since it is guaranteed even, and add that half back to the largest multiple of x not exceeding y.

![Comparing x and y once, then applying 1 of 2 direct formulas, replaces the incremental search entirely.](../images/cf-1348c-moderate-modular-mode/1786379872951-37265050.png)

*Comparing x and y once, then applying 1 of 2 direct formulas, replaces the incremental search entirely.*

- Compare x and y directly.
- If x is strictly larger than y, report x plus y as the answer immediately.
- Otherwise, compute y's remainder modulo x.
- Halve that remainder, relying on it always being even since both x and y are even.
- Report y minus half of that remainder as the answer.

---

## Optimized Solution

### Dry run for x equals 4, y equals 10

Since y is at least x, compute y's remainder modulo x, which is 10 modulo 4, equal to 2. Halving this gives 1. The answer is y minus this half, which is 10 minus 1, equal to 9. Checking, 9 divided by 4 leaves a remainder of 1, and 10 divided by 9 also leaves a remainder of 1, matching exactly.

### Why This Works

When x is larger than y, both x plus y divided by x, and y divided by x plus y, reduce directly to y itself, since y is smaller than both x and x plus y. When y is at least x, writing y as the largest multiple of x below it plus a remainder, the constructed value sits exactly halfway across that remainder, meaning it exceeds the multiple of x by half the remainder, giving that same half remainder as its own value modulo x, while y itself exceeds the constructed value by that same half remainder, giving the identical value as y modulo n, and the evenness of x and y guarantees this halving always lands on a whole number.

![Landing exactly halfway across y's remainder gap relative to x is the key step that makes both remainders line up.](../images/cf-1348c-moderate-modular-mode/1786379874879-815222925.png)

*Landing exactly halfway across y's remainder gap relative to x is the key step that makes both remainders line up.*

### Code walkthrough

**python**

```python
def solve(x, y):
    if x > y:
        return x + y
    r = y % x
    return y - r // 2
```

**java**

```java
static long solve(long x, long y) {
    if (x > y) return x + y;
    long r = y % x;
    return y - r / 2;
}
```

**cpp**

```cpp
long long solve(long long x, long long y) {
    if (x > y) return x + y;
    long long r = y % x;
    return y - r / 2;
}
```

---

## Further Optimization (If Possible)

Since the answer is computed directly using only 1 comparison, 1 remainder operation, and a couple of basic arithmetic steps, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> The answer depends only on comparing x and y and computing 1 remainder, already achieved in constant time, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search candidate values incrementally) | Unbounded, no reliable bound on the first match | O(1) additional space | Correct in principle but completely impractical, since the answer can be extremely large. |
| Direct 2 case construction | O(1) | O(1) | The expected and correct approach, built directly from comparing x and y. |

---

## Key Takeaways

The core idea is that comparing x and y directly reveals which of 2 simple constructions applies, either summing them when x is larger, or landing exactly halfway across y's remainder gap relative to x when y is at least x, relying on that gap always being even.

### Common Mistakes

- Forgetting to check which of x or y is larger before applying a formula, leading to an invalid construction.
- Assuming the remainder gap can be odd, forgetting that both x and y being even guarantees it is always even.
- Miscomputing the largest multiple of x not exceeding y, leading to an incorrect remainder gap.
- Overflowing a smaller integer type when adding x and y at the largest allowed scale.

### Edge Cases

| Case | Detail |
|---|---|
| x exactly equal to y | Correctly falls into the second case, with a remainder gap of exactly 0, giving n equal to y itself. |
| y an exact multiple of x | Correctly results in a remainder gap of 0, giving n equal to y directly. |
| x and y both at their largest allowed values | Correctly handled by the same direct construction, staying within the allowed output range. |
| The smallest possible even values for x and y | Correctly handled by the same 2 case construction, with no special handling needed. |

### Interview Tips

This problem rewards recognizing that a seemingly search based condition, matching 2 different remainders, actually has a clean direct construction once the relative sizes of x and y are considered separately. Clearly explaining why the evenness of x and y specifically guarantees the halving step always produces a whole number demonstrates careful attention to the given constraints.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if x and y were not guaranteed to be even, think about how the halfway construction would need to be replaced, since the remainder gap might no longer split evenly.  
>   
> If they say what if you needed every possible valid n instead of just 1, think about how the halfway construction represents just 1 point among possibly many valid positions.  
>   
> If they say can you prove why x plus y always works whenever x exceeds y, think about how y being smaller than both x and their sum makes both remainders reduce to y directly.

### Interview Follow up Questions

- How would this approach change if x and y were not guaranteed to be even?
- Can you prove why landing exactly halfway across the remainder gap always produces matching remainders on both sides?
- How would you find every valid value of n instead of just 1, for a given x and y?
- What would change if the roles of x and y in the modular condition were reversed?

### Pattern Connections

- Constructive remainder matching, a technique for building a value directly to satisfy a modular condition rather than searching for it.
- Case splitting based on relative size, a widely useful pattern whenever a problem behaves differently depending on which of 2 quantities is larger.
- Exploiting a guaranteed parity condition to justify an exact halving step, a recurring idea across constructive number theory problems.

> **Complexity Summary**
> 
> The direct 2 case construction approach runs in O(1) time and O(1) space, computing the answer directly from x and y.

---

## Final Summary

- Pattern: constructive remainder matching using 2 direct cases.
- Core Idea: summing x and y works when x is larger, and landing halfway across y's remainder gap relative to x works otherwise, relying on that gap always being even.
- Time: O(1), from a single comparison and a few arithmetic steps.
- Space: O(1), no additional data structures needed.
- Most Important Observation: since x and y are both even, y's remainder modulo x is always even too, making the halving step exact.
- Interview Difficulty: intermediate, since finding the halfway construction takes real insight even though the final formula is simple.
- One line memory trick: sum them if x is bigger, otherwise land halfway across y's remainder gap.

---

# Practice in the code editor

## Problem

You are given two even integers x and y. Find an integer n such that 1  y, print n = x + y (then n mod x = y and y mod n = y);
- otherwise print n = y - (y mod x) / 2.

The original Codeforces problem has several test cases per input; this version reads a single pair x, y.

Input format: a single line with two even integers x and y.

Output format: print the integer n described above.

## Examples

**Example 1**

```
Input:  x = 8, y = 4
Output: 12
```

x > y, so n = 8 + 4 = 12. Check: 12 mod 8 = 4 and 4 mod 12 = 4.
**Example 2**

```
Input:  x = 4, y = 10
Output: 9
```

x <= y, so n = 10 - (10 mod 4) / 2 = 10 - 1 = 9. Check: 9 mod 4 = 1 and 10 mod 9 = 1.
**Example 3**

```
Input:  x = 4, y = 8
Output: 8
```

x <= y and 8 mod 4 = 0, so n = 8. Check: 8 mod 4 = 0 and 8 mod 8 = 0.

## Constraints

- `2 <= x, y <= 10^9`
- `x and y are even`
- `1 <= n <= 2 * 10^18`

## Hints

<details><summary>Hint 1</summary>

When x is larger than y, adding them together already satisfies the condition.

</details>

<details><summary>Hint 2</summary>

When y is at least x, find the largest multiple of x not exceeding y.

</details>

<details><summary>Hint 3</summary>

The gap between that multiple and y is always even, and landing exactly halfway across it gives the answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long x, y;
    cin >> x >> y;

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
        long x = sc.nextLong();
        long y = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    x, y = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [x, y] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
8 4
```

Expected output:

```
12
```

