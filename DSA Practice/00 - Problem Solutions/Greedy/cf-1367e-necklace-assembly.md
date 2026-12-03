# Necklace Assembly

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: greedy, math, number-theory · Category: Greedy

> Find the maximum length necklace that remains unchanged after a given rotation, using greedy divisor search over candidate periods combined with repeat count maximization from available bead counts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1367e-necklace-assembly  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1367e-necklace-assembly

## Problem Statement

A store sells a collection of beads, each labeled with a lowercase letter. A necklace is formed by arranging chosen beads in a circle, and it is called beautiful for a given rotation amount if rotating it clockwise by that many beads leaves it completely unchanged. Determine the maximum possible length of a necklace that is beautiful for the given rotation amount, using any subset of the available beads.

![Selecting the largest possible subset of available beads to arrange into a circle that remains unchanged after rotating by a specific fixed amount.](../images/cf-1367e-necklace-assembly/1786362648314-744992955.png)

*Selecting the largest possible subset of available beads to arrange into a circle that remains unchanged after rotating by a specific fixed amount.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum length necklace that remains unchanged after a given rotation amount, using any subset of available lettered beads. |
| Input | The number of available beads, the rotation amount, and the string listing every available bead's letter. |
| Output | The maximum possible length of a valid rotation invariant necklace. |
| Constraints | The number of available beads stays small enough for a direct divisor based search approach. |
| Requirements | Every bead used must come from the available collection, respecting how many of each letter are actually available, and the final circular arrangement must remain unchanged after the given rotation. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy divisor search combined with a feasibility check, trying every possible repeating period that evenly divides the rotation amount, and for each period greedily finding the largest repeat count achievable given the available bead counts. |
| Difficulty | Intermediate |
| Tags | Greedy, Math, Number Theory |
| Interview Focus | Recognizing that a necklace remains unchanged after a specific rotation exactly when it repeats with some period dividing that rotation amount, transforming the problem into searching over possible periods and, for each one, greedily maximizing how many times that period can be repeated using the available bead counts. |

---

## Understand the Problem

A circular arrangement that remains unchanged after rotating by a specific amount must repeat itself with some period that evenly divides that rotation amount, meaning the arrangement consists of some short repeating pattern copied around the full circle multiple times. For a chosen period, every position within that short pattern needs enough beads of some single letter to be repeated across every copy of the pattern around the circle, and different positions within the pattern may reuse the same letter as long as there are enough total beads of that letter to cover all of them.

> **A Simple Way to Picture This**
> 
> Picture choosing a short repeating pattern length that evenly divides the rotation amount. For that pattern length, figure out how many times it can be repeated around the full circle using the available bead counts, and multiply the pattern length by that repeat count to get a candidate necklace length.

---

## Understand with Examples

### Example: 6 beads spelling out letters a, b, c, b, a, c, with a rotation amount of 3

The rotation amount of 3 has divisors 1 and 3. Trying a period of 3, the goal becomes finding the largest repeat count such that summing, across every letter, the available count divided by that repeat count, still covers at least 3 separate pattern positions. With 2 beads available for each of the letters a, b, and c, a repeat count of 2 allows covering all 3 positions, one per letter, giving a necklace length of 3 times 2, equal to 6, matching the expected result.

![Trying every period that divides the rotation amount, and greedily maximizing the repeat count achievable for each one, finds the best possible necklace length.](../images/cf-1367e-necklace-assembly/1786362650135-627377356.png)

*Trying every period that divides the rotation amount, and greedily maximizing the repeat count achievable for each one, finds the best possible necklace length.*

### Example: 5 beads spelling out letters a, b, a, b, a, with a rotation amount of 4

The rotation amount of 4 has divisors 1, 2, and 4. Trying a period of 2, the largest repeat count achievable using 3 available a beads and 2 available b beads turns out to be 2, giving a necklace length of 2 times 2, equal to 4. Checking the other possible periods does not produce anything better, confirming 4 as the final answer, matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a necklace unchanged after a specific rotation must repeat with some period that evenly divides that rotation amount.  
>   
> Observation 2: for a chosen period, the necklace consists of that many distinct pattern positions, each repeated some number of times around the full circle.  
>   
> Observation 3: for a fixed period and a fixed repeat count, the number of pattern positions that can actually be filled equals the sum, across every available letter, of that letter's count divided by the repeat count, rounded down.  
>   
> Observation 4: for a fixed period, the largest achievable repeat count is the biggest value for which this sum of coverable positions still reaches or exceeds the period itself.  
>   
> Observation 5: trying every divisor of the rotation amount as a candidate period, and greedily maximizing the repeat count for each one, correctly finds the overall best achievable necklace length.

![Trying every divisor of the rotation amount as a candidate period, and greedily finding the best repeat count for each, correctly determines the maximum necklace length.](../images/cf-1367e-necklace-assembly/1786362651690-473205764.png)

*Trying every divisor of the rotation amount as a candidate period, and greedily finding the best repeat count for each, correctly determines the maximum necklace length.*

This turns the problem into iterating over every divisor of the rotation amount as a candidate period, and for each one, searching for the largest repeat count that the available bead counts can support.

---

## Brute Force Solution

A brute force approach might try every possible subset of beads and every possible circular arrangement of that subset, checking directly whether the arrangement remains unchanged after the given rotation, and keeping track of the largest valid subset size found.

### Step by step algorithm

- Try every possible subset size, starting from the largest possible and working downward.
- For each subset size, try every possible combination of beads and every possible circular arrangement of them.
- Check directly whether the arrangement remains unchanged after rotating by the given amount.
- Report the first subset size for which a valid arrangement is found.

![Trying every possible subset and arrangement of beads becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-1367e-necklace-assembly/1786362653257-101622150.png)

*Trying every possible subset and arrangement of beads becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
from itertools import combinations, permutations

def brute_force(n, k, s):
    def is_k_beautiful(necklace, k):
        length = len(necklace)
        if length == 1:
            return True
        shift = k % length
        return necklace == necklace[shift:] + necklace[:shift]

    for length in range(n, 0, -1):
        for combo in combinations(s, length):
            for perm in set(permutations(combo)):
                if is_k_beautiful("".join(perm), k):
                    return length

    return 0
```

**java**

```java
static int bruteForce(int n, int k, String s) {
    // Try every possible subset of beads and every possible
    // circular arrangement, checking rotation invariance directly.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int k, string& s) {
    // Try every possible subset of beads and every possible
    // circular arrangement, checking rotation invariance directly.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

### Why the code is written this way

- Every possible subset size is tried starting from the largest, guaranteeing the correct maximum is found as soon as a valid arrangement appears.
- Every possible arrangement of a given subset is checked directly against the rotation invariance rule.
- This approach only works correctly on very small inputs, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

The number of possible subsets combined with the number of possible arrangements of each subset grows explosively with the number of available beads, making this brute force approach completely impractical at the actual problem's guaranteed scale.

> **Time and Space Complexity**
> 
> Time: grows explosively, combining combinatorial subset selection with factorial arrangement counting.  
> Space: proportional to the subset and arrangement currently being evaluated.

This motivates the greedy divisor search approach, which directly evaluates every meaningful period using simple counting rather than exploring every possible arrangement.

---

## Optimize the Solution

Count the available beads of each letter. For every divisor of the rotation amount, treat it as a candidate period, and find the largest repeat count for which the sum of available counts divided by that repeat count, rounded down, still reaches or exceeds the period. Track the best period times repeat count product found across every divisor tried.

- Count how many beads of each letter are available.
- Iterate over every possible period from 1 up to the smaller of the rotation amount and the total bead count.
- Skip any period that does not evenly divide the rotation amount.
- For each valid period, search for the largest repeat count such that summing available counts divided by that repeat count, rounded down, across every letter, still reaches or exceeds the period.
- Compute the candidate necklace length as the period multiplied by this largest repeat count, and track the best candidate found across every valid period.

---

## Optimized Solution

### Dry run for 6 beads spelling a, b, c, b, a, c, with a rotation amount of 3

The available counts are 2 for each of the letters a, b, and c. The divisors of 3 are 1 and 3. Trying period 1, the largest repeat count achievable turns out to be 2, giving a candidate length of 1 times 2, equal to 2. Trying period 3, checking repeat count 2, the sum of available counts divided by 2 gives 1 plus 1 plus 1, equal to 3, which reaches the period of 3, so repeat count 2 is achievable, giving a candidate length of 3 times 2, equal to 6. Taking the best of these candidates gives a final answer of 6, exactly matching the expected result.

### Why This Works

Since any necklace unchanged after the given rotation must repeat with some period dividing that rotation amount, checking every such divisor as a candidate period covers every possible valid necklace structure. For a fixed period, the largest achievable repeat count directly determines the largest necklace length possible with that specific period, since every pattern position needs exactly that many beads of some single letter, and different positions can share the same letter as long as enough total beads exist to cover all of them. Trying every valid period and keeping the best result correctly finds the true maximum achievable necklace length.

![Checking every divisor of the rotation amount as a candidate period, and maximizing the repeat count for each, correctly finds the true maximum necklace length.](../images/cf-1367e-necklace-assembly/1786362654923-529189644.png)

*Checking every divisor of the rotation amount as a candidate period, and maximizing the repeat count for each, correctly finds the true maximum necklace length.*

### Code walkthrough

**python**

```python
from collections import Counter

def solve(n, k, s):
    counts = list(Counter(s).values())
    best = 0

    for period in range(1, min(k, n) + 1):
        if k % period != 0:
            continue
        best_repeat = 0
        for repeat in range(1, n + 1):
            covered_positions = sum(c // repeat for c in counts)
            if covered_positions >= period:
                best_repeat = repeat
        best = max(best, period * best_repeat)

    return best
```

**java**

```java
static int solve(int n, int k, String s) {
    int[] counts = new int[26];
    for (char c : s.toCharArray()) counts[c - 'a']++;

    int best = 0;
    for (int period = 1; period <= Math.min(k, n); period++) {
        if (k % period != 0) continue;
        int bestRepeat = 0;
        for (int repeat = 1; repeat <= n; repeat++) {
            int coveredPositions = 0;
            for (int c : counts) coveredPositions += c / repeat;
            if (coveredPositions >= period) bestRepeat = repeat;
        }
        best = Math.max(best, period * bestRepeat);
    }
    return best;
}
```

**cpp**

```cpp
int solve(int n, int k, string& s) {
    int counts[26] = {0};
    for (char c : s) counts[c - 'a']++;

    int best = 0;
    for (int period = 1; period <= min(k, n); period++) {
        if (k % period != 0) continue;
        int bestRepeat = 0;
        for (int repeat = 1; repeat <= n; repeat++) {
            int coveredPositions = 0;
            for (int c = 0; c < 26; c++) coveredPositions += counts[c] / repeat;
            if (coveredPositions >= period) bestRepeat = repeat;
        }
        best = max(best, period * bestRepeat);
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Since the number of positions covered for a fixed period only ever decreases as the repeat count increases, a binary search over the repeat count could replace the inner linear scan, but given the problem's small guaranteed constraints, the direct linear search already runs comfortably within acceptable time limits.

> **Why There Is Only One Real Rule Here**
> 
> Since the problem's guaranteed constraints keep the total work small even with a direct linear search over repeat counts, this approach is already sufficiently efficient without needing further refinement.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset and arrangement) | Grows explosively, combining subset and arrangement counting | Proportional to subset and arrangement size | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy divisor search with repeat count maximization | O(bead count squared) in the worst case, from checking divisors and repeat counts | O(1) additional space beyond the letter counts | The expected and correct approach, directly exploiting the periodic structure required for rotation invariance. |

---

## Key Takeaways

The core idea is that rotation invariance forces a periodic structure whose period must divide the rotation amount, transforming the problem into searching over candidate periods and greedily maximizing the achievable repeat count for each one using the available bead counts.

### Common Mistakes

- Forgetting that the candidate period must evenly divide the rotation amount, trying invalid periods that could never produce a truly rotation invariant necklace.
- Forgetting that different pattern positions are allowed to reuse the same letter, as long as enough total beads of that letter are available.
- Searching for the smallest valid repeat count instead of the largest, understating the true maximum achievable necklace length.
- Forgetting to cap the candidate period search at the total available bead count, since a period larger than the bead count can never be achieved.

### Edge Cases

| Case | Detail |
|---|---|
| A necklace of length 1 | Correctly treated as always rotation invariant regardless of the rotation amount. |
| A necklace consisting entirely of a single repeated letter | Correctly treated as rotation invariant for any rotation amount. |
| A rotation amount with very few divisors | Correctly limits the number of candidate periods that need to be checked. |
| Very limited bead counts for every letter | Correctly results in a small maximum achievable necklace length. |

### Interview Tips

This problem rewards recognizing the mathematical fact that rotation invariance under a specific shift forces a periodic structure with period dividing that shift, transforming an otherwise complex arrangement problem into a structured search over divisors. Clearly explaining why different pattern positions can share the same letter, as long as total counts allow it, demonstrates precise combinatorial reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you also needed to output an actual valid necklace achieving the maximum length, think about how the same period and repeat count search already identifies exactly which letters and how many of each are needed to construct one directly.  
>   
> If they say what if the alphabet were much larger than 26 letters, think about how the underlying divisor search and repeat count logic remains unchanged, only the letter counting structure needs to scale accordingly.  
>   
> If they say can you make the repeat count search faster using binary search, think about why the number of coverable positions is monotonically non increasing as the repeat count grows, enabling a binary search instead of a linear scan.

### Interview Follow up Questions

- How would you adapt this approach to also construct an actual valid necklace achieving the maximum length, not just report its length?
- How would this approach need to change if the alphabet were significantly larger than 26 letters?
- Can you speed up the repeat count search using binary search instead of a linear scan?
- Why must the necklace's period always evenly divide the given rotation amount for rotation invariance to hold?

### Pattern Connections

- Greedy divisor search, a useful technique whenever a problem's valid structures are constrained to periods or values dividing some given fixed number.
- Greedy repeat count maximization using available resource counts, a broadly applicable technique whenever a fixed number of positions each need a repeated resource.
- Recognizing periodic structure from an invariance condition, a foundational insight across many problems involving symmetry or rotation.

> **Complexity Summary**
> 
> The greedy divisor search approach runs in O(bead count squared) time in the worst case, using O(1) additional space beyond the 26 letter counts.

---

## Final Summary

- Pattern: greedy divisor search combined with repeat count maximization.
- Core Idea: rotation invariance requires a period dividing the rotation amount, and for each candidate period, the largest achievable repeat count determines the best possible necklace length.
- Time: O(bead count squared) in the worst case, from checking every divisor and every possible repeat count.
- Space: O(1) additional space beyond the 26 letter counts.
- Most Important Observation: different pattern positions within a period may reuse the same letter, as long as the total available count supports it.
- Interview Difficulty: intermediate, combining a number theory insight with a greedy resource maximization step.
- One line memory trick: try every divisor of the rotation amount as a period, and greedily find the largest repeat count the bead counts can support.

---

# Practice in the code editor

## Problem

A store sells n beads. The color of each bead is described by a lowercase English letter. You are given n and the string s of length n, where s_i is the color of the i-th bead.

You want to buy some of the beads (any subset, in any order) to assemble a necklace. A necklace is a set of beads connected in a circle.

A necklace is called k-beautiful if, when it is turned clockwise by k beads, it stays exactly the same. In other words, for a necklace of length L the bead at position i always has the same color as the bead at position (i + k) mod L.

Given n, k and s, find the maximum length of a k-beautiful necklace you can assemble.

Notes:
- Any necklace with all beads of one color is k-beautiful, so the answer is at least 1.
- k may be larger than the length of the necklace; turning it by k beads is the same as turning it by k mod L.
- You do not have to use every bead.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains two integers n and k. The second line contains a string s of n lowercase letters.

Output format:
For each test case print a single line with the maximum length of a k-beautiful necklace that can be assembled.

## Examples

**Example 1**

```
Input:  t = 6, cases: (k = 3, s = "abcbac"), (k = 6, s = "aaa"), (k = 1000, s = "abczgyo"), (k = 4, s = "ababa"), (k = 10, s = "aaebdbabdbbddaadaadc"), (k = 5, s = "ecbedececacbcbccbdec")
Output: 6
3
5
4
15
10
```

Case 1: all 6 beads can form abcabc, which looks the same after turning by 3. Case 2: all 3 beads have the same color. Case 3: a necklace of length 5 turned by 1000 beads is turned by 0, so any 5 beads work, while lengths 6 and 7 would need repeated colors that do not exist. The other cases are found the same way: for length L the necklace splits into gcd(k, L) cycles of length L / gcd(k, L), and each cycle must use one color.

## Constraints

- `1 <= t <= 100`
- `1 <= n, k <= 2000`
- `s consists of lowercase English letters`
- `The sum of n over all test cases does not exceed 2000`

## Hints

<details><summary>Hint 1</summary>

Rotation invariance requires the necklace's period to evenly divide k.

</details>

<details><summary>Hint 2</summary>

For a candidate period, find the largest repeat count m such that sum(count[c] // m) >= period.

</details>

<details><summary>Hint 3</summary>

Try every divisor of k as a candidate period and take the best period * repeat product.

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
        int n, k;
        cin >> n >> k;
        string s;
        cin >> s;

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
            int k = sc.nextInt();
            String s = sc.next();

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
        n, k = map(int, input().split())
        s = input().strip()

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
let idx = 1;
for (let i = 0; i < t; i++) {
  const [n, k] = lines[idx++].split(' ').map(Number);
  const s = lines[idx++].trim();

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
6
6 3
abcbac
3 6
aaa
7 1000
abczgyo
5 4
ababa
20 10
aaebdbabdbbddaadaadc
20 5
ecbedececacbcbccbdec
```

Expected output:

```
6
3
5
4
15
10
```

