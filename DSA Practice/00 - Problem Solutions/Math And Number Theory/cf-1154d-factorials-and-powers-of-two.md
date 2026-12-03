# Factorials and Powers of Two

Difficulty: **Advanced** · Level 2 · 9 min read · Tags: math, number-theory, bit-manipulation · Category: Math And Number Theory

> Find the minimum number of distinct powerful numbers, powers of 2 or factorial values, summing exactly to n, by enumerating small factorial subsets and covering the remainder with binary representation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1154d-factorials-and-powers-of-two  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1154d-factorials-and-powers-of-two

## Problem Statement

A number is called powerful if it is either a power of 2 or a factorial value. Given a target value n, find the minimum number of distinct powerful numbers that sum exactly to n, or determine that no such combination exists.

![Choosing a small collection of distinct powerful numbers, some powers of 2 and some factorial values, that together sum exactly to n.](../images/cf-1154d-factorials-and-powers-of-two/1786378414129-282515151.png)

*Choosing a small collection of distinct powerful numbers, some powers of 2 and some factorial values, that together sum exactly to n.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum count of distinct powerful numbers, powers of 2 or factorial values, summing exactly to n. |
| Input | The target value n. |
| Output | The minimum number of distinct powerful numbers needed. |
| Constraints | n can be large enough that trying every possible combination of powerful numbers directly is far too slow. |
| Requirements | Every powerful number used in the sum must be distinct, and 2 powerful numbers that happen to share the same value only count once. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Small factorial subset enumeration combined with binary representation, recognizing that factorial values grow so quickly that only a handful ever fit under n, while any leftover amount can always be covered by its own unique binary representation. |
| Difficulty | Advanced |
| Tags | Math, Number Theory, Bit Manipulation |
| Interview Focus | Recognizing that factorial values quickly outgrow the useful range, that the smallest 2 factorial values duplicate powers of 2 and can be safely ignored, and that any leftover amount is always representable with a number of powers of 2 exactly equal to its bit count. |

---

## Understand the Problem

Since 1 equals both the factorial of 0 and the factorial of 1, and also equals 2 to the power of 0, and 2 equals both the factorial of 2 and 2 to the power of 1, the smallest 2 factorial values never unlock any amount that ordinary powers of 2 could not already reach. This means only factorial values starting from 6, the factorial of 3, ever need to be considered as their own separate choice, and factorial values grow so quickly that only a small handful of them ever fit under even the largest allowed n. Any amount left over after choosing some subset of these larger factorial values can always be covered using its own binary representation, since every non negative integer has a unique representation as a sum of distinct powers of 2.

> **A Simple Way to Picture This**
> 
> Picture picking a small handful of the big, fast growing factorial values first, then covering whatever amount is left over using ordinary binary digits, since binary digits can represent any remaining amount using exactly as many terms as it has 1 bits.

---

## Understand with Examples

### Example: n equals 726

720 is the factorial of 6, a powerful number, and using it leaves 726 minus 720, which is 6. 6 is itself the factorial of 3, also a powerful number, and using it leaves nothing remaining. This uses exactly 2 powerful numbers in total, and no single powerful number equals 726 directly, so 2 is the minimum possible.

![726 splits cleanly into 720 plus 6, both factorial values, using just 2 powerful numbers total.](../images/cf-1154d-factorials-and-powers-of-two/1786378416078-768375523.png)

*726 splits cleanly into 720 plus 6, both factorial values, using just 2 powerful numbers total.*

### Example: n equals 721

720 is the factorial of 6, and using it leaves 721 minus 720, which is 1. 1 is a power of 2, specifically 2 to the power of 0, so this uses 720 plus 1, a total of 2 powerful numbers, since no single powerful number equals 721 directly.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the factorial values 1 and 2 already coincide with powers of 2, so they never provide any advantage over just using ordinary powers of 2 instead.  
>   
> Observation 2: factorial values grow extremely quickly, so only a small, fixed number of them, starting from 6 upward, ever fit under any allowed target value.  
>   
> Observation 3: for any fixed choice of which larger factorial values to use, the amount left over is a specific number that can always be represented using its own binary digits.  
>   
> Observation 4: representing a remaining amount using distinct powers of 2 always takes exactly as many terms as that amount has 1 bits in binary, since binary representation is unique.  
>   
> Observation 5: trying every possible small subset of the larger factorial values, and combining each with its own binary bit count, finds the true overall minimum.

![Only a handful of large factorial values ever matter, and every remaining amount has exactly 1 correct binary representation to fall back on.](../images/cf-1154d-factorials-and-powers-of-two/1786378417658-882310287.png)

*Only a handful of large factorial values ever matter, and every remaining amount has exactly 1 correct binary representation to fall back on.*

This turns the problem into trying a small number of factorial subsets directly, combined with a simple bit counting step for whatever remains.

---

## Brute Force Solution

A brute force approach might consider every powerful number up to n, including every power of 2 and every factorial value, and try every possible subset of them directly, checking which subsets sum exactly to n and tracking the smallest such subset.

### Step by step algorithm

- List every power of 2 and every factorial value that does not exceed n.
- Generate every possible subset of this combined list.
- For each subset, compute its total sum.
- Check whether that sum equals n exactly, and if so, track the size of that subset.
- Report the smallest subset size found across every subset that summed exactly to n.

![Trying every subset of every powerful number, including all the small powers of 2, is far more work than the structure of the problem actually requires.](../images/cf-1154d-factorials-and-powers-of-two/1786378419327-301604501.png)

*Trying every subset of every powerful number, including all the small powers of 2, is far more work than the structure of the problem actually requires.*

**python**

```python
def brute_force(n):
    powers = []
    d = 0
    while 2 ** d <= n:
        powers.append(2 ** d)
        d += 1

    factorials = []
    d = 0
    f = 1
    while f <= n:
        factorials.append(f)
        d += 1
        f *= d

    values = sorted(set(powers) | set(factorials))
    best = [None]

    def rec(idx, remaining, count):
        if remaining == 0:
            if best[0] is None or count < best[0]:
                best[0] = count
            return
        if idx >= len(values) or (best[0] is not None and count >= best[0]):
            return
        if values[idx] <= remaining:
            rec(idx + 1, remaining - values[idx], count + 1)
        rec(idx + 1, remaining, count)

    rec(0, n, 0)
    return best[0]
```

**java**

```java
static int bruteForce(long n) {
    // Try every subset of every powerful number up to n directly,
    // tracking the smallest subset that sums exactly to n.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(long long n) {
    // Try every subset of every powerful number up to n directly,
    // tracking the smallest subset that sums exactly to n.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every subset of every powerful number is explored directly, guaranteeing correctness by exhaustive search.
- Pruning stops exploring a branch once its count already matches or exceeds the best found so far.
- This approach works correctly on small values, but including every power of 2 individually in the search makes the number of subsets explode far too quickly at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Including every individual power of 2 in the subset search means the number of combinations to explore grows exponentially with how many powers of 2 fit under n, which becomes completely impractical once n approaches the actual problem's guaranteed scale of up to 1 trillion.

> **Time and Space Complexity**
> 
> Time: exponential in the number of powers of 2 and factorials considered together.  
> Space: proportional to the recursion depth during the search.

This motivates separating the 2 kinds of powerful numbers, since powers of 2 never need individual searching at all once binary representation is used directly.

---

## Optimize the Solution

Restrict the subset search to only the factorial values starting from 6 upward, since the smaller factorial values duplicate powers of 2 and never help. For each small subset of these larger factorial values, subtract its sum from n and count the 1 bits in whatever remains, then keep the combination with the smallest total count.

![Searching only the handful of large factorial values, and covering the remainder with a direct bit count, replaces the exponential subset search entirely.](../images/cf-1154d-factorials-and-powers-of-two/1786378421059-792990628.png)

*Searching only the handful of large factorial values, and covering the remainder with a direct bit count, replaces the exponential subset search entirely.*

- List every factorial value from 6, the factorial of 3, up to n, noting there are only a small handful of these.
- Try every possible subset of this short list of factorial values.
- For each subset, compute its sum and check that the sum does not exceed n.
- Compute the remaining amount as n minus that subset's sum, and count the number of 1 bits in its binary representation.
- Add the subset size and the bit count together, and track the smallest total found across every subset tried.

---

## Optimized Solution

### Dry run for n equals 1000

Trying the empty subset of factorials leaves 1000 itself, whose binary representation has 6 one bits, giving a total of 6. Trying the subset containing just 720, the factorial of 6, leaves 280, whose binary representation has 4 one bits, giving a total of 1 plus 4, which is 5. Trying the subset containing both 720 and 24, the factorial of 4, leaves 1000 minus 744, which is 256, exactly 2 to the power of 8, a single 1 bit, giving a total of 2 plus 1, which is 3. Trying every other small subset never beats this, so 3 is the true minimum.

### Why This Works

Since factorial values grow so quickly, only a handful of them ever fit under any reasonable target value, making it entirely feasible to try every one of their small subsets directly. For any fixed choice of which factorial values to use, the amount left over is a specific fixed number, and since binary representation is the unique way to write any non negative integer as a sum of distinct powers of 2, the smallest number of powers of 2 needed is always exactly its bit count. Trying every factorial subset and combining each with its own remainder's bit count is therefore guaranteed to find the true overall minimum.

![Every candidate subset of factorials reduces to a simple bit count for its remainder, and the smallest combined total across every candidate is the answer.](../images/cf-1154d-factorials-and-powers-of-two/1786378422755-65033225.png)

*Every candidate subset of factorials reduces to a simple bit count for its remainder, and the smallest combined total across every candidate is the answer.*

### Code walkthrough

**python**

```python
def solve(n):
    factorials = []
    d = 3
    f = 6
    while f <= n:
        factorials.append(f)
        d += 1
        f *= d

    best = None
    m = len(factorials)
    for mask in range(1 << m):
        total_sum = 0
        count = 0
        for i in range(m):
            if mask & (1 << i):
                total_sum += factorials[i]
                count += 1
        if total_sum > n:
            continue
        remaining = n - total_sum
        total = count + bin(remaining).count("1")
        if best is None or total < best:
            best = total

    return best
```

**java**

```java
static int solve(long n) {
    List<Long> factorials = new ArrayList<>();
    long f = 6;
    int d = 3;
    while (f <= n) {
        factorials.add(f);
        d++;
        f *= d;
    }

    int m = factorials.size();
    int best = Integer.MAX_VALUE;
    for (int mask = 0; mask < (1 << m); mask++) {
        long sum = 0;
        int count = 0;
        for (int i = 0; i < m; i++) {
            if ((mask & (1 << i)) != 0) {
                sum += factorials.get(i);
                count++;
            }
        }
        if (sum > n) continue;
        long remaining = n - sum;
        int total = count + Long.bitCount(remaining);
        best = Math.min(best, total);
    }
    return best;
}
```

**cpp**

```cpp
int solve(long long n) {
    vector<long long> factorials;
    long long f = 6;
    long long d = 3;
    while (f <= n) {
        factorials.push_back(f);
        d++;
        f *= d;
    }

    int m = factorials.size();
    int best = INT_MAX;
    for (int mask = 0; mask < (1 << m); mask++) {
        long long sum = 0;
        int count = 0;
        for (int i = 0; i < m; i++) {
            if (mask & (1 << i)) {
                sum += factorials[i];
                count++;
            }
        }
        if (sum > n) continue;
        long long remaining = n - sum;
        int total = count + __builtin_popcountll(remaining);
        best = min(best, total);
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Since the number of factorial values ever worth considering is a small fixed constant regardless of how large n is, trying every subset of them and combining each with a direct bit count already runs in essentially constant time relative to n, so no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> The number of relevant factorial values is bounded by a small constant no matter how large n grows, so trying every subset of them is already about as fast as this approach can go, and no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (subset of every power of 2 and factorial) | Exponential in the number of powers of 2 considered | Grows with recursion depth | Correct on tiny values only, completely impractical at the actual problem's guaranteed scale. |
| Small factorial subset plus binary bit count | O(a small constant number of subsets, each processed in constant time) | O(the small number of relevant factorial values) | The expected and correct approach, directly exploiting how quickly factorials outgrow the useful range. |

---

## Key Takeaways

The core idea is that factorial values grow so quickly that only a handful ever matter, the smallest 2 factorial values are redundant with powers of 2, and any leftover amount is always covered optimally by its own unique binary representation.

### Common Mistakes

- Including the factorial values 1 and 2 in the subset search, wasting effort on values that powers of 2 already cover.
- Forgetting to check that a candidate factorial subset's sum does not exceed n before computing the remainder.
- Miscounting the number of 1 bits in the remaining value, especially for very large remainders.
- Assuming more factorial values are always better, without checking whether their sum actually improves the total count.

### Edge Cases

| Case | Detail |
|---|---|
| n itself is a power of 2 | Correctly answered with a single powerful number, giving a minimum of 1. |
| n itself is a factorial value | Correctly answered with a single powerful number, giving a minimum of 1. |
| n too small for any factorial value of 6 or above to fit | Correctly falls back entirely to the binary bit count of n itself. |
| n exactly equal to the sum of several factorial values with no remainder | Correctly finds this exact combination during the subset search. |

### Interview Tips

This problem rewards recognizing that 2 very different kinds of building blocks, factorials and powers of 2, need very different treatment, since 1 grows explosively and the other tiles every integer perfectly through binary representation. Clearly explaining why the smallest factorial values can be safely ignored demonstrates careful attention to redundant structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if repeated powerful numbers were allowed instead of requiring distinctness, think about how the answer would essentially always reduce to using n itself if it happens to be powerful, or otherwise become more flexible.  
>   
> If they say what if a third kind of powerful number were introduced, think about how the subset search would need to extend to also enumerate combinations of that new kind.  
>   
> If they say can you prove why binary representation is always optimal for the leftover amount, think about how any other representation using distinct powers of 2 summing to the same value would have to be identical to the binary one.

### Interview Follow up Questions

- How would this approach change if a third family of powerful numbers, such as perfect squares, were added?
- Can you prove why the binary representation of the leftover amount is always the optimal way to cover it with powers of 2?
- How would you handle this problem if n could be as large as needed, beyond what fits in a standard integer type?
- What would change if the problem asked for the maximum number of distinct powerful numbers instead of the minimum?

### Pattern Connections

- Small subset enumeration, a technique that works whenever 1 category of building blocks is naturally bounded to a tiny count.
- Binary representation as an optimal covering, a foundational number theory idea used across many bit manipulation problems.
- Splitting a search space into a fast growing part and a densely tiling part, a useful general technique for combined number theory problems.

> **Complexity Summary**
> 
> The small factorial subset plus binary bit count approach runs in time proportional to a small constant number of subsets, each processed in constant time, using space proportional to the small number of relevant factorial values.

---

## Final Summary

- Pattern: small factorial subset enumeration combined with binary representation for the remainder.
- Core Idea: only a handful of large factorial values ever matter, and any leftover amount is optimally covered by its own binary bit count.
- Time: proportional to a small constant number of factorial subsets, each processed quickly.
- Space: proportional to the small number of relevant factorial values.
- Most Important Observation: the factorial values 1 and 2 duplicate powers of 2 and never need separate consideration.
- Interview Difficulty: advanced, since recognizing which building blocks actually matter takes real insight.
- One line memory trick: try every small combination of big factorials, then finish the rest with binary digits.

---

# Practice in the code editor

## Problem

A positive integer m is called powerful if it is a power of two or a factorial. In other words, m is powerful if there exists a non-negative integer d such that m = 2^d or m = d!, where d! = 1 * 2 * ... * d and in particular 0! = 1. For example 1, 4 and 6 are powerful (1 = 1!, 4 = 2^2, 6 = 3!), while 7, 10 and 18 are not.

You are given a positive integer n. Find the minimum number k such that n can be written as the sum of k distinct powerful numbers.

The numbers in the sum must be pairwise distinct as values. For example the value 1 is both 2^0 and 0! (and 1!), but it can still be used only once, and the value 2 (which is 2^1 and also 2!) can also be used only once.

The original Codeforces problem also asks to report that no such k exists, but that never happens: every positive integer is a sum of distinct powers of two (its binary representation), so an answer always exists. The original problem also has several test cases per input, while here the input contains a single value of n.

Input format: A single line containing one integer n.

Output format: Print a single integer, the minimum number of distinct powerful numbers whose sum equals n.

## Examples

**Example 1**

```
Input:  n = 726
Output: 2
```

726 = 720 + 6 = 6! + 3!. The number 726 itself is neither a power of two nor a factorial, so one number is not enough and the answer is 2.
**Example 2**

```
Input:  n = 1000
Output: 3
```

1000 = 720 + 256 + 24 = 6! + 2^8 + 4!. No single powerful number equals 1000, and for every powerful p below 1000 the value 1000 - p is not a different powerful number, so two numbers are not enough.
**Example 3**

```
Input:  n = 720
Output: 1
```

720 = 6! is itself powerful, so one number suffices.

## Constraints

- `1 <= n <= 10^12`

## Hints

<details><summary>Hint 1</summary>

The factorial values 1 and 2 duplicate powers of 2 and never need separate consideration.

</details>

<details><summary>Hint 2</summary>

Only a small handful of factorial values, starting from 6, ever fit under n.

</details>

<details><summary>Hint 3</summary>

Any leftover amount after choosing some factorial values is optimally covered by its own binary bit count.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n;
    cin >> n;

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
        long n = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const n = Number(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
726
```

Expected output:

```
2
```

