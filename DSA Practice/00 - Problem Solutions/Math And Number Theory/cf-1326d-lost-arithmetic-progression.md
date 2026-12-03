# Lost Arithmetic Progression

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: math, number-theory, gcd-and-lcm · Category: Math And Number Theory

> Count the distinct finite arithmetic progressions A whose overlap with a known B exactly matches a known C, or report infinitely many, using divisor enumeration and safe boundary window counting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1326d-lost-arithmetic-progression  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1326d-lost-arithmetic-progression

## Problem Statement

A known finite arithmetic progression B, and a known finite arithmetic progression C, are given, where C contains exactly the values shared between B and some lost finite arithmetic progression A. Determine how many distinct finite arithmetic progressions could be that lost progression A, where 2 progressions are considered different if they differ in first term, common difference, or number of terms. Report the count modulo 1 billion 7, or report negative 1 if infinitely many such progressions exist.

![A known progression B and a known overlap C together constrain, but do not always uniquely determine, the lost progression A.](../images/cf-1326d-lost-arithmetic-progression/1786387113892-984435751.png)

*A known progression B and a known overlap C together constrain, but do not always uniquely determine, the lost progression A.*

| Field | Detail |
|---|---|
| Problem Summary | Count the distinct finite arithmetic progressions A whose overlap with a known B exactly matches a known C, or report infinitely many. |
| Input | B's first term, common difference, and term count, followed by C's first term, common difference, and term count. |
| Output | The count of valid progressions A modulo 1 billion 7, or negative 1 if infinitely many exist. |
| Constraints | The given values can be large enough that testing candidate progressions directly is far too slow. |
| Requirements | C must be exactly the set of values shared between A and B, no more and no fewer, for every valid A counted. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Overlap structure counting, recognizing that the common difference of any valid A must combine with B's own common difference to reproduce C's difference exactly, and that A's start and end are each confined to a narrow safe window. |
| Difficulty | Advanced |
| Tags | Math, Number Theory, GCD and LCM |
| Interview Focus | Recognizing that the overlap of 2 arithmetic progressions has a common difference equal to the least common multiple of their own differences, and translating the requirement that this overlap exactly matches C into narrow, countable windows for where A can begin and end. |

---

## Understand the Problem

Whenever 2 arithmetic progressions share any values at all, those shared values themselves form an arithmetic progression whose common difference is the least common multiple of the 2 original common differences. For C to be exactly this overlap, A's own common difference must combine with B's common difference to produce C's difference exactly through this least common multiple relationship. Beyond matching the difference, A's starting point must be placed precisely so that it does not accidentally reach a shared value earlier than C's own first term, and A's ending point must likewise be placed so that it does not accidentally reach a shared value later than C's own last term.

> **A Simple Way to Picture This**
> 
> Picture C sitting inside a narrow safe zone at both its start and its end, each zone exactly 1 gap of C's own common difference wide, where A's boundaries can land without accidentally letting in 1 extra shared term from B.

---

## Understand with Examples

### Example: B covers every even number from 2 to 20, C is 10 and 14

B has first term 2, common difference 2, and 10 terms, covering every even number from 2 through 20. C has first term 10, common difference 4, and 2 terms, namely 10 and 14. The only common difference for A that combines correctly with B's difference of 2 to reach C's difference of 4 is 4 itself. Checking the safe window just before 10, only 10 itself, among values congruent to 10 modulo 4, avoids pulling in the earlier shared value 6, and checking the safe window just after 14, only 14 itself avoids reaching forward into 18. This leaves exactly 1 valid progression A, which turns out to be identical to C itself.

![With B covering every even number and C equal to 10 and 14, only 1 possible progression A reproduces this exact overlap.](../images/cf-1326d-lost-arithmetic-progression/1786387116052-521701583.png)

*With B covering every even number and C equal to 10 and 14, only 1 possible progression A reproduces this exact overlap.*

### Example: C has only a single shared term

When C contains only 1 value, its common difference carries no real information, since a single value trivially forms an arithmetic progression with any difference at all. This means an arbitrarily large common difference can always be chosen for A, keeping every other term of A safely outside B's range while still including that single shared value, and since every distinct choice of such a large common difference counts as a genuinely different progression, infinitely many valid progressions A always exist in this case.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the overlap of 2 arithmetic progressions is itself an arithmetic progression whose common difference is the least common multiple of the 2 original differences.  
>   
> Observation 2: for C to be exactly this overlap, A's own common difference must be a divisor of C's difference that combines with B's difference to reach C's difference exactly through this least common multiple relationship.  
>   
> Observation 3: A's starting point must avoid reaching 1 extra shared term before C begins, confining it to a narrow window exactly 1 gap of C's difference wide.  
>   
> Observation 4: A's ending point must similarly avoid reaching 1 extra shared term after C ends, confining it to a matching narrow window at the far end.  
>   
> Observation 5: when C has only a single term, its common difference is meaningless, and an arbitrarily large difference for A always works, making the answer infinite in that specific case.

![Matching the overlap's common difference, then confining A's start and end to narrow safe windows, is what makes this problem countable at all.](../images/cf-1326d-lost-arithmetic-progression/1786387117876-104579939.png)

*Matching the overlap's common difference, then confining A's start and end to narrow safe windows, is what makes this problem countable at all.*

This turns the problem into checking a small set of candidate common differences for A, each contributing a small, directly countable number of valid starting and ending points.

---

## Brute Force Solution

A brute force approach might try every plausible first term, common difference, and term count for A directly, computing the actual overlap with B for each combination and checking whether it matches C exactly.

### Step by step algorithm

- Try every reasonable candidate value for A's first term.
- Try every reasonable candidate value for A's common difference.
- Try every reasonable candidate value for A's term count.
- For each combination, compute the actual set of values shared between A and B.
- Count every combination whose shared values match C exactly.

![Trying every possible combination of starting point, common difference, and term count directly repeats far more work than the overlap structure actually requires.](../images/cf-1326d-lost-arithmetic-progression/1786387119850-919942653.png)

*Trying every possible combination of starting point, common difference, and term count directly repeats far more work than the overlap structure actually requires.*

**python**

```python
def brute_force(b, q, y, c, r, z):
    B = set(b + i * q for i in range(y))
    C = set(c + i * r for i in range(z))
    count = 0

    for p in range(1, r + 1):
        for a in range(1, c + 1):
            for x in range(1, 200):
                A = set(a + i * p for i in range(x))
                if A & B == C:
                    count += 1

    return count
```

**java**

```java
static long bruteForce(long b, long q, long y, long c, long r, long z) {
    // Try every plausible combination of first term, common difference,
    // and term count for A, checking the actual overlap with B directly.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(long long b, long long q, long long y, long long c, long long r, long long z) {
    // Try every plausible combination of first term, common difference,
    // and term count for A, checking the actual overlap with B directly.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every candidate combination is checked directly, guaranteeing correctness by exhaustive comparison against the actual overlap.
- Set intersection mirrors the problem's own definition of what makes a valid progression exactly.
- This approach works correctly on small values, but the number of combinations grows far too quickly, making it completely impractical at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Trying every combination of first term, common difference, and term count means the number of candidates grows extremely quickly, becoming completely impractical once the given values approach the actual problem's guaranteed scale, especially since a safe upper bound on the term count is not obvious without deeper structural reasoning.

> **Time and Space Complexity**
> 
> Time: grows with the product of every candidate range tried, far beyond practical limits at scale.  
> Space: proportional to the size of each candidate progression being checked.

This motivates deriving the exact structural conditions a valid A must satisfy, replacing exhaustive search with a small set of direct candidate checks.

---

## Optimize the Solution

Handle a single term C separately as always infinite. Otherwise, check whether B's range fails to fully surround C's safe boundary windows, reporting infinite in that case too. Otherwise, enumerate every divisor of C's common difference that combines correctly with B's own difference, and for each valid divisor, count the safe starting positions and safe ending positions directly, multiplying them together and summing across every valid divisor.

![Enumerating only the divisors of C's own common difference, and counting safe windows directly, replaces the entire brute force search.](../images/cf-1326d-lost-arithmetic-progression/1786387121689-505369248.png)

*Enumerating only the divisors of C's own common difference, and counting safe windows directly, replaces the entire brute force search.*

- If C has only 1 term, report that infinitely many progressions exist.
- Otherwise, check whether B's range extends far enough backward and forward to surround both of C's safe boundary windows, reporting infinitely many progressions if not.
- Otherwise, enumerate every divisor of C's common difference.
- For each divisor that combines with B's own common difference to reproduce C's difference exactly, count how many safe starting positions and safe ending positions exist, both equal to C's difference divided by that divisor.
- Multiply these 2 counts together for each valid divisor, summing the results across every valid divisor, modulo 1 billion 7.

---

## Optimized Solution

### Dry run for B covering every even number from 2 to 20, C equal to 10 and 14

C's common difference is 4. Checking divisors of 4, only 4 itself combines with B's difference of 2 to reproduce 4 through the least common multiple relationship. For this divisor, both the safe starting window and the safe ending window contain exactly 4 divided by 4, which is 1, position each. Multiplying these gives 1, and since no other divisor of 4 qualifies, the total is 1, matching the earlier worked example exactly.

![The single valid divisor contributes 1 safe start times 1 safe end, giving the final total of 1.](../images/cf-1326d-lost-arithmetic-progression/1786387123468-395312577.png)

*The single valid divisor contributes 1 safe start times 1 safe end, giving the final total of 1.*

### Why This Works

Since the overlap of A and B must have a common difference equal to the least common multiple of their own differences, only divisors of C's difference that recombine correctly with B's own difference can ever produce a valid A. For each such divisor, A's starting point must avoid reaching an extra shared term before C begins, which confines it to exactly as many safe positions as C's difference divided by that divisor, and the same reasoning applies symmetrically to A's ending point. Multiplying these 2 independently countable window sizes together, and summing across every valid divisor, accounts for every distinct valid progression exactly once.

![A single shared term carries no information about a true common difference, since an arbitrarily large one always keeps every other term safely away from B.](../images/cf-1326d-lost-arithmetic-progression/1786387127288-965309531.png)

*A single shared term carries no information about a true common difference, since an arbitrarily large one always keeps every other term safely away from B.*

### Code walkthrough

**python**

```python
from math import gcd

MOD = 10 ** 9 + 7

def lcm(a, b):
    return a * b // gcd(a, b)

def solve(b, q, y, c, r, z):
    if z == 1:
        return -1

    b_end = b + (y - 1) * q
    c_end = c + (z - 1) * r

    if b > c - r or b_end < c_end + r:
        return -1

    total = 0
    p = 1
    while p * p <= r:
        if r % p == 0:
            for candidate in {p, r // p}:
                if lcm(candidate, q) == r:
                    window = r // candidate
                    total = (total + window * window) % MOD
        p += 1

    return total
```

**java**

```java
static final long MOD = 1_000_000_007;

static long gcd(long a, long b) {
    return b == 0 ? a : gcd(b, a % b);
}

static long lcm(long a, long b) {
    return a / gcd(a, b) * b;
}

static long solve(long b, long q, long y, long c, long r, long z) {
    if (z == 1) return -1;

    long bEnd = b + (y - 1) * q;
    long cEnd = c + (z - 1) * r;

    if (b > c - r || bEnd < cEnd + r) return -1;

    long total = 0;
    for (long p = 1; p * p <= r; p++) {
        if (r % p == 0) {
            long other = r / p;
            for (long candidate : new long[]{p, other}) {
                if (lcm(candidate, q) == r) {
                    long window = r / candidate;
                    total = (total + window * window) % MOD;
                }
            }
        }
    }
    return total;
}
```

**cpp**

```cpp
const long long MOD = 1e9 + 7;

long long gcdLL(long long a, long long b) {
    return b == 0 ? a : gcdLL(b, a % b);
}

long long lcmLL(long long a, long long b) {
    return a / gcdLL(a, b) * b;
}

long long solve(long long b, long long q, long long y, long long c, long long r, long long z) {
    if (z == 1) return -1;

    long long bEnd = b + (y - 1) * q;
    long long cEnd = c + (z - 1) * r;

    if (b > c - r || bEnd < cEnd + r) return -1;

    long long total = 0;
    for (long long p = 1; p * p <= r; p++) {
        if (r % p == 0) {
            for (long long candidate : {p, r / p}) {
                if (lcmLL(candidate, q) == r) {
                    long long window = r / candidate;
                    total = (total + window * window) % MOD;
                }
            }
        }
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since only the divisors of C's own common difference are ever examined, and finding them takes time proportional to the square root of that difference, this approach already matches the standard bound for divisor enumeration, so no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Every divisor of C's common difference must be examined at least once to check whether it recombines correctly with B's difference, which is already achieved through standard square root bounded enumeration, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (test every combination directly) | Grows with the product of every candidate range tried | Proportional to each candidate progression's size | Correct on tiny values only, completely impractical at the actual problem's scale. |
| Divisor enumeration with safe window counting | O(square root of C's common difference) | O(1) additional space | The expected and correct approach, built directly from the overlap structure. |

---

## Key Takeaways

The core idea is that the overlap of 2 arithmetic progressions has a common difference equal to their least common multiple, so only divisors of C's difference that recombine correctly with B's difference can produce a valid A, each contributing a directly countable number of safe starting and ending positions.

### Common Mistakes

- Forgetting to handle a single element C as always infinite, since its common difference carries no real information.
- Forgetting to check whether B's range actually surrounds both of C's safe boundary windows before assuming a finite count.
- Miscounting the safe window size, forgetting it equals C's own common difference divided by the candidate difference for A.
- Checking whether a candidate divides C's difference without also checking that it recombines correctly with B's own difference through the least common multiple relationship.

### Edge Cases

| Case | Detail |
|---|---|
| C containing only 1 term | Correctly always reported as infinitely many possible progressions. |
| B's range not reaching far enough before C begins | Correctly reported as infinitely many possible progressions. |
| B's range not reaching far enough after C ends | Correctly reported as infinitely many possible progressions. |
| A's own common difference forced to equal B's own common difference exactly | Correctly handled as just 1 of potentially several valid divisors checked. |

### Interview Tips

This problem rewards recognizing the least common multiple relationship underlying any overlap of 2 arithmetic progressions, then carefully translating the exactness requirement into narrow, independently countable safe windows at each boundary. Clearly explaining why a single shared term forces an infinite answer demonstrates precise attention to when a given quantity truly carries information and when it does not.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if C were guaranteed to always have at least 2 terms, think about how the single element special case would simply never arise, simplifying the overall solution.  
>   
> If they say what if you needed to output 1 explicit example of a valid A rather than just the count, think about how the smallest valid divisor and its corresponding safe window already constructs 1 directly.  
>   
> If they say can you prove why the safe window size is exactly C's difference divided by the candidate difference, think about how many multiples of the candidate difference fit inside 1 gap of C's own difference.

### Interview Follow up Questions

- How would you construct 1 explicit example of a valid progression A, rather than just counting how many exist?
- Can you prove why the safe window size at each boundary equals C's common difference divided by the candidate difference for A?
- What would change if B itself were also unknown, and only A and C were given instead?
- How would this approach need to change if progressions were allowed to have a common difference of 0?

### Pattern Connections

- Overlap structure counting, a technique that recurs whenever the intersection of 2 structured sequences needs to be reasoned about directly.
- Divisor enumeration combined with a least common multiple check, a widely useful combination across number theory counting problems.
- Recognizing when a given quantity is truly informative versus degenerate, as with a single element progression's meaningless common difference.

> **Complexity Summary**
> 
> The divisor enumeration with safe window counting approach runs in O(square root of C's common difference) time, using O(1) additional space.

---

## Final Summary

- Pattern: overlap structure counting through least common multiple and safe window reasoning.
- Core Idea: only divisors of C's common difference that recombine correctly with B's own difference can produce a valid A, each contributing a directly countable number of safe boundary positions.
- Time: O(square root of C's common difference), from divisor enumeration.
- Space: O(1) additional space beyond the running total.
- Most Important Observation: a single element C always yields infinitely many valid progressions, since its common difference carries no real information.
- Interview Difficulty: advanced, since deriving both the least common multiple condition and the safe window sizes takes real number theoretic insight.
- One line memory trick: match the least common multiple, then count safe starts times safe ends for every valid divisor.

---

# Practice in the code editor

## Problem

Long ago, you thought of two finite arithmetic progressions A and B. Then you found another sequence C containing all elements common to both A and B. It is not hard to see that C is also a finite arithmetic progression.

After many years you forgot what A was, but you still remember B and C. Before you begin searching for it, you want to know how many different finite arithmetic progressions exist which can be your lost progression A.

The progression B has first term b, common difference q and y terms: b, b + q, ..., b + (y - 1) q. The progression C has first term c, common difference r and z terms. Every progression considered here has a positive common difference. Two arithmetic progressions are considered different if they differ in their first term, their common difference or their number of terms.

A candidate A is valid when the set of numbers that belong to both A and B is exactly the set of terms of C.

- If no progression A is valid, the answer is 0.
- If there are infinitely many valid progressions A, print -1.
- Otherwise print the number of valid progressions modulo 10^9 + 7.

Input format: the first line contains three integers b, q and y. The second line contains three integers c, r and z.

Output format: print a single integer: -1 if there are infinitely many valid progressions A, otherwise their number modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  b = 2, q = 2, y = 10, c = 10, r = 4, z = 2
Output: 1
```

B = 2, 4, ..., 20 and C = 10, 14. The common difference p of A must satisfy lcm(p, 2) = 4, so p = 4. Extending A to 6 or to 18 would add another common element, because both are in B, so A must be exactly 10, 14. The answer is 1.
**Example 2**

```
Input:  b = 7, q = 3, y = 7, c = 10, r = 3, z = 5
Output: 10
```

B = 7, 10, ..., 25 and C = 10, 13, 16, 19, 22. The common difference p of A must satisfy lcm(p, 3) = 3, so p is 1 or 3. With p = 3, A must be exactly 10, ..., 22 because 7 and 25 are in B: 1 progression. With p = 1, A can start at 8, 9 or 10 and end at 22, 23 or 24 without touching 7 or 25: 3 * 3 = 9 progressions. In total 10.

## Constraints

- `-10^9 <= b, c <= 10^9`
- `1 <= q, r <= 10^9`
- `2 <= y, z <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A single term C always means infinitely many possible A, since its common difference carries no information.

</details>

<details><summary>Hint 2</summary>

The overlap of A and B has a common difference equal to the least common multiple of their own differences.

</details>

<details><summary>Hint 3</summary>

For each valid candidate difference, count the safe starting and safe ending positions, each equal to C's difference divided by that candidate.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long b, q, y, c, r, z;
    cin >> b >> q >> y >> c >> r >> z;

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
        long b = sc.nextLong();
        long q = sc.nextLong();
        long y = sc.nextLong();
        long c = sc.nextLong();
        long r = sc.nextLong();
        long z = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    b, q, y = map(int, input().split())
    c, r, z = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [b, q, y] = lines[0].split(' ').map(Number);
const [c, r, z] = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 2 10
10 4 2
```

Expected output:

```
1
```

