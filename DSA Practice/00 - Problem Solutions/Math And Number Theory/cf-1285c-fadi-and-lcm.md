# Fadi and LCM

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: math, number-theory, divisors · Category: Math And Number Theory

> Find 2 positive integers with least common multiple exactly X, minimizing the larger of the 2, using a coprime factor search starting from the square root of X.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1285c-fadi-and-lcm  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1285c-fadi-and-lcm

## Problem Statement

Given a target value X, find 2 positive integers a and b whose least common multiple equals X exactly, choosing a and b so that the larger of the 2 is as small as possible.

![Among every pair of positive integers whose least common multiple equals X, the goal is to find the pair whose larger value is smallest.](../images/cf-1285c-fadi-and-lcm/1786377888134-906431553.png)

*Among every pair of positive integers whose least common multiple equals X, the goal is to find the pair whose larger value is smallest.*

| Field | Detail |
|---|---|
| Problem Summary | Find a and b with least common multiple exactly X, minimizing the larger of the 2 values. |
| Input | The target value X. |
| Output | Any valid pair a and b achieving the smallest possible larger value. |
| Constraints | X can be large enough that trying every possible pair of numbers directly is far too slow. |
| Requirements | Both a and b must be positive integers, and their least common multiple must equal X exactly, not merely divide it. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Balanced coprime factor search, recognizing that the optimal pair always comes from splitting X into 2 factors that multiply back to X and share no common prime factor, searched outward from the square root. |
| Difficulty | Intermediate |
| Tags | Math, Number Theory, Divisors |
| Interview Focus | Recognizing that both values must divide X, that a coprime factor pair always achieves the optimal answer, and that searching divisors starting from the square root finds the most balanced such pair efficiently. |

---

## Understand the Problem

Since the least common multiple of a and b must equal X exactly, both a and b must individually divide X, because the least common multiple is always a multiple of each of its inputs. Among every valid pair, the best strategy is to split X into 2 factors that multiply together to give X and share no common prime factor, since such a coprime split automatically satisfies the least common multiple requirement, and choosing the factors as close to equal as possible minimizes the larger of the 2.

> **A Simple Way to Picture This**
> 
> Picture splitting X's prime factorization into 2 separate piles, with every prime's full power going entirely into 1 pile or the other, never split between the 2. The 2 pile totals multiply back to X, and the goal is to divide the piles as evenly as possible.

---

## Understand with Examples

### Example: X equals 6

6 factors as 2 times 3, and 2 and 3 share no common factor, so their least common multiple is exactly 6. The larger of the 2 is 3. Checking every other divisor pair of 6, such as 1 and 6, only produces a larger maximum of 6, so 2 and 3 is the best possible split.

![Splitting 6 into the coprime factors 2 and 3 gives the smallest possible larger value among every valid pair.](../images/cf-1285c-fadi-and-lcm/1786377890362-685997735.png)

*Splitting 6 into the coprime factors 2 and 3 gives the smallest possible larger value among every valid pair.*

### Example: X equals 12

12 factors as 4 times 3, and 4 and 3 share no common factor, so their least common multiple is exactly 12, with a larger value of 4. Trying the more balanced looking split of 6 and 2 fails, since 6 and 2 share a common factor of 2, giving a least common multiple of only 6, not 12. So the coprime requirement, not just closeness to the square root alone, determines which splits are actually valid.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: both a and b must divide X exactly, since the least common multiple is always a multiple of each input value.  
>   
> Observation 2: for any valid pair achieving least common multiple X, reassigning each prime's full required power entirely to whichever of a or b already has it produces a coprime factor pair without ever increasing the larger value.  
>   
> Observation 3: this means the optimal answer can always be found among coprime factor pairs of X, pairs that multiply back to X exactly.  
>   
> Observation 4: among these coprime factor pairs, the 1 closest to the square root of X minimizes the larger of the 2 values.  
>   
> Observation 5: searching divisors of X starting near the square root and moving outward finds this best pair efficiently.

![Every valid pair can be reshaped into a coprime factor pair without making the larger value worse, so only coprime factor pairs need to be searched.](../images/cf-1285c-fadi-and-lcm/1786377892148-390325867.png)

*Every valid pair can be reshaped into a coprime factor pair without making the larger value worse, so only coprime factor pairs need to be searched.*

This turns the problem into searching divisors of X near its square root for the first one whose paired factor is coprime to it.

---

## Brute Force Solution

A brute force approach might try every possible pair of divisors of X directly, computing the least common multiple of each pair, and keeping track of the pair whose least common multiple matches X with the smallest possible larger value.

### Step by step algorithm

- Find every divisor of X by checking every integer from 1 up to X.
- For every pair of divisors found, compute their least common multiple.
- Check whether that least common multiple equals X exactly.
- Among every pair that qualifies, track the 1 with the smallest larger value.
- Report the best pair found once every divisor pair has been checked.

![Checking every possible pair of divisors directly repeats work that a targeted search near the square root avoids.](../images/cf-1285c-fadi-and-lcm/1786377893848-546363704.png)

*Checking every possible pair of divisors directly repeats work that a targeted search near the square root avoids.*

**python**

```python
import math

def brute_force(x):
    divisors = [d for d in range(1, x + 1) if x % d == 0]
    best = None

    for a in divisors:
        for b in divisors:
            if math.lcm(a, b) == x:
                m = max(a, b)
                if best is None or m < best[0]:
                    best = (m, a, b)

    return best[1], best[2]
```

**java**

```java
static int[] bruteForce(long x) {
    // Try every pair of divisors of x directly, checking their least
    // common multiple against x and tracking the best pair found.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new int[]{1, 1};
}
```

**cpp**

```cpp
pair<long long, long long> bruteForce(long long x) {
    // Try every pair of divisors of x directly, checking their least
    // common multiple against x and tracking the best pair found.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {1, 1};
}
```

### Why the code is written this way

- Every pair of divisors is checked directly, guaranteeing correctness by exhaustive search.
- The least common multiple check ensures only genuinely valid pairs are considered.
- This approach works correctly on small values, but finding every divisor and checking every pair grows far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Finding every divisor by checking every integer up to X, and then checking every pair of those divisors, both grow directly with the size of X, which becomes completely impractical once X approaches the actual problem's guaranteed scale of up to 1 trillion.

> **Time and Space Complexity**
> 
> Time: O(X) just to find the divisors, with an additional cost proportional to the square of the divisor count for checking pairs.  
> Space: O(the number of divisors of X).

This motivates searching only coprime factor pairs of X, and only near its square root, rather than checking every divisor against every other divisor.

---

## Optimize the Solution

Search candidate values starting from the integer square root of X and moving downward toward 1, checking at each candidate whether it divides X evenly and whether the resulting paired factor shares no common factor with it, stopping at the first success found.

![Searching only near the square root, checking for a coprime divisor pair, replaces the exhaustive divisor pair search entirely.](../images/cf-1285c-fadi-and-lcm/1786377895692-132165008.png)

*Searching only near the square root, checking for a coprime divisor pair, replaces the exhaustive divisor pair search entirely.*

- Compute the integer square root of X as the starting search point.
- For each candidate value starting there and moving downward, check whether it evenly divides X.
- If it does, compute the paired factor as X divided by the candidate.
- Check whether the candidate and its paired factor share no common factor.
- Stop and report this pair as soon as such a coprime divisor pair is found.

---

## Optimized Solution

### Dry run for X equals 12

The integer square root of 12 is 3. Checking 3, it divides 12 evenly, giving a paired factor of 4. The greatest common factor of 3 and 4 is 1, meaning they share no common factor, so this pair is immediately accepted, giving a equals 3 and b equals 4, with a larger value of 4, matching the earlier worked example.

![Checking 3 against 12 succeeds immediately, since 3 and its paired factor 4 share no common factor.](../images/cf-1285c-fadi-and-lcm/1786377897361-72838811.png)

*Checking 3 against 12 succeeds immediately, since 3 and its paired factor 4 share no common factor.*

### Why This Works

Every valid pair achieving least common multiple X can be reshaped into a coprime factor pair without ever increasing its larger value, so restricting the search to coprime factor pairs never misses the true optimal answer. Searching from the square root downward examines candidates in order of how balanced the resulting split is, so the very first coprime pair found during that search is guaranteed to be the most balanced one achievable, and therefore minimizes the larger value.

### Code walkthrough

**python**

```python
import math

def solve(x):
    d = math.isqrt(x)
    while d >= 1:
        if x % d == 0:
            other = x // d
            if math.gcd(d, other) == 1:
                return d, other
        d -= 1
    return 1, x
```

**java**

```java
static long[] solve(long x) {
    long d = (long) Math.sqrt((double) x);
    while (d * d > x) d--;
    while (d >= 1) {
        if (x % d == 0) {
            long other = x / d;
            if (gcd(d, other) == 1) return new long[]{d, other};
        }
        d--;
    }
    return new long[]{1, x};
}

static long gcd(long a, long b) {
    return b == 0 ? a : gcd(b, a % b);
}
```

**cpp**

```cpp
long long gcdLL(long long a, long long b) {
    return b == 0 ? a : gcdLL(b, a % b);
}

pair<long long, long long> solve(long long x) {
    long long d = (long long) sqrt((double) x);
    while (d * d > x) d--;
    while (d >= 1) {
        if (x % d == 0) {
            long long other = x / d;
            if (gcdLL(d, other) == 1) return {d, other};
        }
        d--;
    }
    return {1, x};
}
```

---

## Further Optimization (If Possible)

Since the search only ever examines candidates from the square root of X down to 1, and each candidate is checked with a constant number of arithmetic operations, this approach already runs proportionally to the square root of X, which is essentially as fast as this style of divisor search can go, so no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Finding a divisor near the square root inherently requires checking candidates in that range, which is already achieved directly, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every divisor pair) | O(X) to find divisors, more to check pairs | O(number of divisors) | Correct on tiny values only, completely impractical at the actual problem's scale. |
| Coprime factor search near the square root | O(square root of X) | O(1) additional space | The expected and correct approach, directly exploiting the coprime factor structure. |

---

## Key Takeaways

The core idea is that the optimal pair always comes from splitting X into 2 coprime factors, and searching for such a split starting from the square root of X and moving downward finds the most balanced, and therefore optimal, split efficiently.

### Common Mistakes

- Forgetting to check that the candidate divisor and its paired factor are actually coprime, not just close to the square root.
- Searching upward from 1 instead of downward from the square root, missing the most balanced split first.
- Using floating point square root without correcting for rounding errors near the true integer square root.
- Forgetting that X itself, paired with 1, is always a valid fallback pair even if no more balanced coprime split exists.

### Edge Cases

| Case | Detail |
|---|---|
| X equal to 1 | Correctly handled, with the only valid pair being 1 and 1. |
| X a prime number | Correctly falls back to 1 and X itself, since no other divisor pair exists. |
| X a perfect square with coprime square root factors | Correctly finds the square root itself paired with X divided by it, if they happen to be coprime. |
| X with many small prime factors | Correctly finds a balanced coprime split efficiently, without needing to check every divisor individually. |

### Interview Tips

This problem rewards recognizing that the least common multiple condition can be reshaped into a coprime factorization question, and that balancing 2 coprime factors as evenly as possible is the same core idea as balancing 2 factors of a plain product. Clearly explaining why any valid pair can be reshaped into a coprime pair without harm demonstrates strong number theoretic reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the greatest common divisor to also equal a specific value, think about how that would add a second constraint on top of the least common multiple requirement.  
>   
> If they say what if 3 numbers were required instead of 2, think about how the coprime factor splitting idea would need to divide X's prime factorization into 3 piles instead of 2.  
>   
> If they say can you prove why restricting to coprime factor pairs never loses the optimal answer, think about reassigning each prime's power entirely to 1 side without ever increasing either side's total.

### Interview Follow up Questions

- How would this approach change if the problem required exactly 3 numbers instead of 2 with the same least common multiple?
- Can you prove why any valid pair can always be reshaped into a coprime factor pair without making the larger value worse?
- How would you factor X directly if the square root search were too slow for an even larger constraint?
- What would change if the goal were to minimize the sum of a and b instead of the larger of the 2?

### Pattern Connections

- Balanced coprime factor search, a pattern that extends the classic balanced factor pair idea with an added coprimality requirement.
- Square root bounded divisor search, a foundational technique for efficiently finding factors of a number.
- Reassigning prime factorization pieces between multiple targets, a useful general technique for least common multiple and greatest common divisor constructions.

> **Complexity Summary**
> 
> The coprime factor search near the square root runs in O(square root of X) time, from checking candidates downward from the square root, using O(1) additional space.

---

## Final Summary

- Pattern: balanced coprime factor search near the square root.
- Core Idea: the optimal pair always comes from splitting X into 2 coprime factors, found by searching downward from the square root.
- Time: O(square root of X), from checking candidate divisors near the square root.
- Space: O(1) additional space beyond the search variables.
- Most Important Observation: any valid pair can be reshaped into a coprime factor pair without ever increasing the larger value.
- Interview Difficulty: intermediate, since recognizing the coprime factorization reshaping takes real insight.
- One line memory trick: split X into 2 coprime factors as close to its square root as possible.

---

# Practice in the code editor

## Problem

You are given an integer X. Find the minimum possible value of max(a, b) over all pairs of positive integers a and b such that LCM(a, b) equals X, and print such a pair.

LCM(a, b) is the smallest positive integer that is divisible by both a and b. For example, LCM(6, 8) = 24, LCM(4, 12) = 12 and LCM(2, 3) = 6.

On Codeforces any optimal pair is accepted; here one specific pair is expected. Print the pair with a <= b, and if several pairs reach the minimum value of max(a, b), print the one with the smallest a. This pair is always made of two coprime numbers whose product is X; for example, for X = 2 the expected answer is 1 2 and not 2 2.

Input format: a single line containing the integer X.

Output format: print two positive integers a and b separated by a space, with a <= b, LCM(a, b) = X and max(a, b) as small as possible, chosen as described above.

## Examples

**Example 1**

```
Input:  X = 6
Output: 2 3
```

LCM(2, 3) = 6 with max(2, 3) = 3. The only other pairs with LCM 6 contain 6 itself, such as (1, 6) or (2, 6), so 3 is the smallest possible maximum.
**Example 2**

```
Input:  X = 12
Output: 3 4
```

LCM(3, 4) = 12 with maximum 4. A pair with maximum 3 or less would have LCM at most 6, and among pairs with maximum 4 only (3, 4) has LCM 12.
**Example 3**

```
Input:  X = 1
Output: 1 1
```

The only pair with LCM 1 is (1, 1).

## Constraints

- `1 <= X <= 10^12`

## Hints

<details><summary>Hint 1</summary>

Both a and b must divide X exactly.

</details>

<details><summary>Hint 2</summary>

The optimal pair always comes from 2 factors of X that share no common factor.

</details>

<details><summary>Hint 3</summary>

Search for such a pair starting from the square root of X and moving downward.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long x;
    cin >> x;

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

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    x = int(input())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const x = Number(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
6
```

Expected output:

```
2 3
```

