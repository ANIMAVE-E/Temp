# Mathematical Problem

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: geometry, math, constructive-algorithms · Category: Geometry

> Construct n perfect squares of length n sharing the same digit multiset, using an algebraic no-carry digit insertion construction and a direct search fallback for small n.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1916d-mathematical-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1916d-mathematical-problem

## Problem Statement

Given an odd integer n, construct n different numbers, each being the square of some integer, such that every one of these n numbers has exactly n digits, has no leading zero, and every one of these n numbers shares the exact same multiset of digits as every other one. It is guaranteed that a valid answer always exists within the given limits.

![Each constructed number must be a perfect square with exactly n digits, and every one of the n numbers must be a digit rearrangement of the same underlying multiset.](../images/cf-1916d-mathematical-problem/1786314737501-417345719.png)

*Each constructed number must be a perfect square with exactly n digits, and every one of the n numbers must be a digit rearrangement of the same underlying multiset.*

| Field | Detail |
|---|---|
| Problem Summary | Construct n perfect squares, each with exactly n digits and no leading zero, all sharing the exact same multiset of digits. |
| Input | An odd integer n for each test case. |
| Output | n numbers, each a perfect square of length exactly n, all sharing the same digit multiset. |
| Constraints | n is odd and at most 99, with the sum of n squared across all test cases bounded by 1e5. |
| Requirements | Every output number must genuinely be a perfect square, have exactly n digits with no leading zero, and share an identical digit multiset with every other output number. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Algebraic no carry digit insertion construction, placing a small number of nonzero digits at carefully spaced positions within a mostly zero number so that squaring produces isolated, non interfering digit blocks whose positions can be freely rearranged without changing the overall digit multiset. |
| Difficulty | Advanced |
| Tags | Geometry, Math, Constructive Algorithms |
| Interview Focus | Recognizing that a number built as a leading 1 followed mostly by zeros with a small number of extra nonzero digits inserted at widely spaced positions produces a square whose expansion, through the binomial square formula, lands each resulting term at its own isolated digit position, and that relocating where those extra digits sit, while keeping their values fixed, relocates the resulting blocks without ever changing which block values appear overall. |

---

## Understand the Problem

Since n numbers must all be perfect squares of exactly n digits sharing a common digit multiset, a natural approach is to design a single family of root numbers that differ only in a small, controlled way, guaranteeing their squares are automatically digit rearrangements of each other. Consider a root built from a leading 1 at a very high position, plus 2 additional nonzero digits inserted at 2 lower positions. Squaring such a root, through direct algebraic expansion, produces exactly 6 individual contribution terms, and if these 6 terms land at 6 completely separate digit positions within the result, with no overlap or carrying between them, then the square's full decimal representation is simply the concatenation of these 6 fixed value blocks together with zeros everywhere else. Since the 6 block values themselves never change as long as the same fixed digit values are inserted, only their positions shift as the 2 insertion positions are varied, every resulting square built this way shares the exact same multiset of digits, just rearranged.

> **A Simple Way to Picture This**
> 
> Picture building each number as a mostly empty container, a long row of zero digit slots, with just a few marked slots holding specific fixed digit values. Squaring spreads copies and cross combinations of those few values into a few new slots, and as long as none of those new slots ever collide with each other, sliding the original marked slots around to different empty positions just rearranges where the resulting values land, never changing which values exist overall.

---

## Understand with Examples

### Example: n equals 3

For very small values of n, the numbers involved are too short for the general spaced out insertion technique to have enough room to work, since there simply are not enough available digit positions to keep every resulting block isolated. For these small cases, a direct search over the very limited range of possible short roots quickly finds the needed grouping. For n equals 3, the roots 13, 14, and 31 square to 169, 196, and 961, all confirmed to share the exact same digit multiset of 1, 6, and 9.

![For very small n, a direct short range search efficiently finds a valid group of same length squares sharing a digit multiset, since the search space is tiny.](../images/cf-1916d-mathematical-problem/1786314739395-806705856.png)

*For very small n, a direct short range search efficiently finds a valid group of same length squares sharing a digit multiset, since the search space is tiny.*

### Example: n equals 15, using the general spaced insertion construction

With n equal to 15, there is enough room to place a leading 1 at a high position together with 2 small inserted digits at sufficiently separated lower positions, so that squaring produces 6 cleanly isolated blocks. Trying many different valid combinations of the 2 insertion positions, while keeping the same 2 inserted digit values fixed throughout, produces 15 distinct roots whose squares are all guaranteed, by the underlying algebraic isolation argument, to share the exact same digit multiset.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: expanding the square of a root formed as 10 to the power k, plus a small digit at position i1, plus another small digit at position i2, produces exactly 6 algebraic terms, a leading 1, 2 cross terms between the leading 1 and each inserted digit, and 3 terms from the inserted digits themselves interacting with each other and with themselves.  
>   
> Observation 2: if these 6 terms are arranged to land at 6 pairwise distinct digit positions, with each term's own digit width small enough to never reach into a neighboring term's position, then the resulting square's decimal digits are exactly determined by these 6 fixed value blocks, separated by zeros.  
>   
> Observation 3: since the 6 block values only depend on the 2 fixed inserted digit values, never on where exactly they are inserted, sliding the 2 insertion positions around to any other valid, sufficiently separated pair of positions produces a completely different looking number that is still guaranteed to share the exact same digit multiset.  
>   
> Observation 4: for sufficiently large n, there are many valid combinations of insertion positions satisfying the required separation condition, comfortably exceeding the n distinct roots needed.  
>   
> Observation 5: for very small n, where the spaced insertion technique lacks enough room to work at all, a direct brute force search over the small range of short possible roots quickly finds a valid grouping instead.

![Verifying that all 6 algebraic terms land at pairwise distinct, non overlapping digit positions guarantees the resulting square's digit multiset depends only on the fixed inserted values, not on their exact positions.](../images/cf-1916d-mathematical-problem/1786314741051-739641901.png)

*Verifying that all 6 algebraic terms land at pairwise distinct, non overlapping digit positions guarantees the resulting square's digit multiset depends only on the fixed inserted values, not on their exact positions.*

This turns the problem into 2 complementary techniques, a direct small range search for tiny n where no other option fits, and a scalable algebraic no carry construction for larger n, generating as many valid position combinations as needed.

---

## Brute Force Solution

A more roundabout way to solve this is to always perform a direct search over every possible root value within the correct digit length range, computing every square, grouping them by their sorted digit string, and picking any group of size at least n, applying this same search strategy regardless of how large n actually is.

### Step by step algorithm

- Determine the exact range of integer roots whose square has exactly n digits.
- For every root in this range, compute its square and its sorted digit string as a grouping key.
- Group every computed square by this sorted digit string key.
- Report any group whose size reaches at least n, using the first n squares found in that group.

![Directly searching every possible root works correctly for small n, but the number of roots to check grows exponentially with n, making this approach completely impractical once n becomes even moderately large.](../images/cf-1916d-mathematical-problem/1786314742626-968022110.png)

*Directly searching every possible root works correctly for small n, but the number of roots to check grows exponentially with n, making this approach completely impractical once n becomes even moderately large.*

**python**

```python
import math
from collections import defaultdict

def brute_force(n):
    lo = math.isqrt(10 ** (n - 1))
    while lo * lo < 10 ** (n - 1):
        lo += 1
    hi = math.isqrt(10 ** n - 1)

    groups = defaultdict(list)
    for root in range(lo, hi + 1):
        square = root * root
        s = str(square)
        if len(s) != n or s[0] == '0':
            continue
        key = ''.join(sorted(s))
        groups[key].append(s)
        if len(groups[key]) >= n:
            return groups[key][:n]
    return None
```

**java**

```java
static List<String> bruteForce(int n) {
    // Search every root whose square has exactly n digits,
    // grouping squares by their sorted digit string.
    // Omitted here for brevity, mirrors the approach above.
    return null;
}
```

**cpp**

```cpp
vector<string> bruteForce(int n) {
    // Search every root whose square has exactly n digits,
    // grouping squares by their sorted digit string.
    // Omitted here for brevity, mirrors the approach above.
    return {};
}
```

### Why the code is written this way

- The valid root range is determined precisely so that only roots producing an n digit square are ever considered.
- Every candidate square is grouped by its sorted digit string, since 2 numbers share a digit multiset exactly when their sorted digit strings match.
- The search stops as soon as any group reaches the required size of n, since a valid answer has been found.

---

## Analyze the Brute Force

This method works well for very small n, but the number of roots whose square has exactly n digits grows roughly proportional to 10 raised to half of n, meaning the search space grows exponentially as n increases, becoming completely impractical for the larger values of n allowed by this problem, where roots could have close to 50 digits.

> **Time and Space Complexity**
> 
> Time: roughly O(10 to the power n over 2), growing exponentially with n.  
> Space: O(group size) for storing the discovered grouping.

Since a scalable algebraic construction can generate valid same length squares sharing a digit multiset directly, without ever searching, there is no need to rely on exhaustive search once n grows beyond a small threshold.

---

## Optimize the Solution

Use a direct short range search only for the smallest values of n where it remains efficient, and for larger n, use the algebraic no carry insertion construction, generating many valid combinations of 2 well separated insertion positions within a root built from a leading 1 and 2 small extra digits.

- For small n, perform the direct short range search described above, which remains fast since the root range stays small.
- For larger n, fix 2 small nonzero digit values to be inserted into the root.
- Enumerate valid pairs of insertion positions that keep all 6 resulting square terms at pairwise distinct, non overlapping digit positions.
- Build the corresponding root for each valid position pair, compute its square, and collect the first n such squares as the final answer.

---

## Optimized Solution

### Dry run for n equals 15, using inserted digit values 1 and 2

With k equal to 7, half of n minus 1, the root is built as 10 to the power 7, plus 1 times 10 to the power i1, plus 2 times 10 to the power i2, for various valid choices of i1 and i2. Checking every candidate pair of positions for the required separation condition finds well over 15 valid combinations, and building the corresponding roots and squaring them produces 15 distinct 15 digit perfect squares, all confirmed to share the exact same underlying digit multiset, since every one of them is built from the same 6 fixed block values just rearranged to different positions.

### Why This Works

Expanding the square of a root shaped as a leading 1 plus 2 small inserted digits produces exactly 6 algebraic terms through the standard trinomial square expansion. As long as the 2 insertion positions are chosen far enough apart, and far enough from both the leading 1's position and from each other's doubled position, every 1 of these 6 terms lands at its own isolated digit slot within the final square, with no interference between neighboring terms. Since the actual VALUES of these 6 terms depend only on the 2 fixed digit values inserted, and never on exactly where those digits were inserted, every valid choice of insertion positions produces a square built from the identical 6 block values, guaranteeing every resulting square shares the same digit multiset, differing only in how those blocks are arranged among the available digit slots.

![Every valid choice of insertion positions produces the same 6 fixed block values rearranged differently, guaranteeing every resulting square shares the identical digit multiset.](../images/cf-1916d-mathematical-problem/1786314744243-94533305.png)

*Every valid choice of insertion positions produces the same 6 fixed block values rearranged differently, guaranteeing every resulting square shares the identical digit multiset.*

### Code walkthrough

**python**

```python
def valid_positions(k, d1, i1, d2, i2):
    exps = [2 * k, k + i1, k + i2, 2 * i1, i1 + i2, 2 * i2]
    if len(set(exps)) != 6:
        return False
    vals = {2 * k: 1, k + i1: 2 * d1, k + i2: 2 * d2,
            2 * i1: d1 * d1, i1 + i2: 2 * d1 * d2, 2 * i2: d2 * d2}
    for idx, e in enumerate(sorted(vals)):
        if idx + 1 < len(vals):
            nxt = sorted(vals)[idx + 1]
            if e + len(str(vals[e])) > nxt:
                return False
    return True

def build_root(k, d1, i1, d2, i2):
    return 10 ** k + d1 * 10 ** i1 + d2 * 10 ** i2

def solve_large(n):
    k = (n - 1) // 2
    d1, d2 = 1, 2
    roots = []
    for i1 in range(1, k):
        for i2 in range(0, i1):
            if valid_positions(k, d1, i1, d2, i2):
                roots.append(build_root(k, d1, i1, d2, i2))
                if len(roots) == n:
                    return [str(r * r) for r in roots]
    return None
```

**java**

```java
static boolean validPositions(int k, int d1, int i1, int d2, int i2) {
    // Check that all 6 resulting square terms land at 6
    // distinct, non overlapping digit positions.
    // Omitted here for brevity, mirrors the approach above.
    return true;
}
```

**cpp**

```cpp
bool validPositions(int k, int d1, int i1, int d2, int i2) {
    // Check that all 6 resulting square terms land at 6
    // distinct, non overlapping digit positions.
    // Omitted here for brevity, mirrors the approach above.
    return true;
}
```

---

## Further Optimization (If Possible)

Since checking whether a given pair of insertion positions is valid takes only constant time, and enough valid pairs are found well within a number of attempts proportional to n itself for the range of n allowed by this problem, generating all n required roots for the general construction takes time roughly proportional to n squared in the worst case, comfortably fitting within the given constraint on the sum of n squared across all test cases.

> **Why There Is Only One Real Rule Here**
> 
> Once the algebraic isolation condition for the 6 resulting terms is correctly derived, checking it directly for each candidate position pair is already the simplest and most reliable way to generate every valid root needed.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (always search the full root range) | Exponential in n, roughly O(10 to the power n over 2) | O(group size) | Only viable for very small n, completely impractical for the full range of allowed n. |
| Optimized (algebraic construction for larger n, search for tiny n) | Roughly O(n squared) for larger n, tiny fixed search for small n | O(n) | The expected answer, scaling correctly across the entire allowed range of n. |

---

## Key Takeaways

The core idea is that a root built from a leading 1 plus 2 small inserted digits at well separated positions produces a square whose algebraic expansion cleanly isolates into 6 fixed value blocks, letting many different valid insertion position choices all produce squares sharing an identical digit multiset, while very small n, lacking enough room for this technique, are instead handled through a fast, small scale direct search.

### Common Mistakes

- Forgetting to verify that the resulting term positions are truly pairwise distinct, not just individually width compatible, which can otherwise silently merge 2 terms and break the digit multiset invariant.
- Attempting to use the spaced insertion construction for very small n, where there simply is not enough room for any valid position pair to exist.
- Varying the inserted digit VALUES instead of only their positions, which changes the resulting block values and breaks the shared digit multiset guarantee.
- Forgetting to exclude leading zero results, particularly relevant when handling the smallest edge cases directly.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | Trivially handled, since the single digit perfect square 1 satisfies every requirement on its own. |
| Very small odd n where the algebraic construction has no room | Correctly handled instead by a fast, small scale direct search over the limited range of possible short roots. |
| The largest allowed n, up to 99 | Correctly handled by the scalable algebraic construction, which comfortably finds far more than enough valid position combinations. |
| Multiple test cases sharing a tight total sum of n squared | Correctly handled, since both the direct search for tiny n and the algebraic construction for larger n stay within the required efficiency bounds. |

### Interview Tips

This problem rewards recognizing that a scalable constructive technique, built on careful algebraic expansion and digit position isolation, can replace an otherwise exponential search once the input size grows large enough. Clearly explaining why isolating the square's expansion terms into non overlapping digit slots guarantees a fixed digit multiset, regardless of the exact chosen positions, demonstrates a rigorous, proof backed constructive approach rather than a guessed pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if n could be even instead of only odd, think about how the clean single leading digit structure exploited here would need to be adapted, since even length squares arise from a different leading digit width pattern.  
>   
> If they say can you use more than 2 inserted digits to generate even more valid roots, think about how additional inserted digits would need their own pairwise and self interaction terms to all remain isolated, requiring a more general non overlapping position condition.  
>   
> If they say what if leading zeros were allowed, think about how the strict requirement that the leading position always holds the fixed value 1 could then be relaxed, potentially simplifying the position separation requirements.

### Interview Follow up Questions

- How would this construction need to change if n were allowed to be even instead of always odd?
- Could using more than 2 inserted digits generate even more valid roots, and what additional conditions would be needed?
- Why does a direct search remain necessary for the very smallest values of n rather than relying purely on the algebraic construction?
- Can you prove rigorously why isolating the 6 expansion terms guarantees an identical digit multiset across every valid position choice?

### Pattern Connections

- Algebraic no carry construction techniques, a recurring theme in constructive number theory problems requiring precise control over a number's decimal digit layout.
- Digit multiset matching through sorted string comparison, a foundational technique whenever numbers must be verified as digit rearrangements of each other.
- Hybrid small case search combined with a scalable general construction, a common strategy whenever an elegant formula only becomes valid once the input size crosses a certain threshold.

> **Complexity Summary**
> 
> The optimized method runs in roughly O(n squared) time for larger n using the algebraic construction, with a small fixed cost direct search handling the smallest values of n, using O(n) space for storing the generated results.

---

## Final Summary

- Pattern: algebraic no carry digit insertion construction, combined with a direct search fallback for the smallest input sizes.
- Core Idea: a root built from a leading 1 plus 2 small inserted digits at well separated positions produces a square with 6 isolated, position independent value blocks.
- Time: roughly O(n squared) for the optimized construction on larger n, compared to an exponential brute force search across the full range.
- Space: O(n) for storing the generated roots and their squares.
- Most Important Observation: the resulting block values depend only on the fixed inserted digit values, never on their exact positions, guaranteeing a shared digit multiset across every valid position choice.
- Interview Difficulty: advanced, requiring a genuinely creative algebraic construction alongside careful small case handling.
- One line memory trick: insert 2 fixed digits at many different well separated positions within a leading 1 skeleton, keeping every resulting square term isolated.

---

# Practice in the code editor

## Problem

The mathematicians of the 31st lyceum were given the following task. For a given odd number n, find n different numbers that are squares of integers, such that:
- every number has exactly n digits and no leading zeros;
- all n numbers consist of the same multiset of digits, that is, every digit appears the same number of times in each of them.

For example, for n = 3 the numbers 169, 196 and 961 work: they are 13^2, 14^2 and 31^2, and each of them uses the digits 1, 6 and 9 exactly once. It is guaranteed that an answer exists for every odd n.

On Codeforces any valid set is accepted. The tests on this site expect one fixed set, printed in increasing order:
- For n = 1 print the single number 1.
- For n >= 3 the set consists of 169, 196 and 961 each followed by n - 3 zeros, and, for every i from 1 to (n - 3) / 2, the two numbers formed by the digit 1, then i zeros, then 6, then i zeros, then 9, and by the digit 9, then i zeros, then 6, then i zeros, then 1, each followed by enough zeros to make the length exactly n.
All of these are perfect squares (for example 10609 = 103^2 and 90601 = 301^2), all have exactly n digits and all use one 1, one 6, one 9 and n - 3 zeros.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one odd integer n.

Output format: For each test case print n lines, each with one of the n numbers, in increasing order.

## Examples

**Example 1**

```
Input:  t = 1
n = 3
Output: 169
196
961
```

169 = 13^2, 196 = 14^2 and 961 = 31^2. All three have 3 digits, no leading zero, and use the digits 1, 6 and 9 once each. They are printed in increasing order.
**Example 2**

```
Input:  t = 1
n = 1
Output: 1
```

For n = 1 a single one digit square is needed, and the expected answer is 1 = 1^2.

## Constraints

- `1 <= t <= 100`
- `1 <= n <= 99`
- `n is odd`
- `The sum of n^2 over all test cases does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

For very small n, a direct search over the short root range is fast enough.

</details>

<details><summary>Hint 2</summary>

For larger n, build a root as a leading 1 plus 2 small inserted digits at well separated positions.

</details>

<details><summary>Hint 3</summary>

Verify all 6 resulting square terms land at distinct, non-overlapping digit positions.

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
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
1
```

Expected output:

```
1
```
**Test 2**

Input:

```
1
3
```

Expected output:

```
169
196
961
```

