# The Bits

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: math, combinatorics, counting · Category: Dynamic Programming

> Count the number of ways to swap 2 bits in binary string a such that the bitwise OR with string b changes, using combinatorial counting by classifying positions into 4 bit combination types.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1017b-the-bits  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1017b-the-bits

## Problem Statement

Given 2 binary strings a and b, both of length n, count the number of ways to swap 2 bits within a only, such that the bitwise OR of a and b changes as a result. The 2 positions chosen for the swap must be different from each other.

![Every position's pair of bits, one from a and one from b, falls into exactly 1 of 4 possible categories, and swapping only ever matters between certain combinations of these categories.](../images/cf-1017b-the-bits/1786305633103-493956894.png)

*Every position's pair of bits, one from a and one from b, falls into exactly 1 of 4 possible categories, and swapping only ever matters between certain combinations of these categories.*

| Field | Detail |
|---|---|
| Problem Summary | Count the number of position pairs where swapping their bits in a changes the bitwise OR result with b. |
| Input | The length n, followed by the binary strings a and b. |
| Output | A single integer, the count of valid swaps that change the OR result. |
| Constraints | n up to 100000. |
| Requirements | Only bits within a are swapped, b remains entirely unchanged throughout. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Combinatorial counting, classifying every position by its exact pair of bits, then counting how many cross category swaps actually change the OR result using simple multiplication. |
| Difficulty | Intermediate |
| Tags | Math, Combinatorics, Counting |
| Interview Focus | Recognizing that every position falls into exactly 1 of only 4 possible bit combinations, and that carefully analyzing which pairs of combinations actually change the OR result when swapped reduces an apparently complex counting problem into a small handful of multiplications. |

---

## Understand the Problem

Every position in the strings holds a specific pair of bits, 1 from a and 1 from b, giving exactly 4 possible combinations at any position. Swapping the a bits at 2 positions only ever has an effect when those 2 positions hold different a bits to begin with, since swapping 2 identical bits changes nothing at all. Carefully working through every possible pair of differing bit combinations reveals that only certain specific combinations actually cause the OR result to change after the swap, while others leave it entirely unchanged, and counting how many positions fall into each relevant combination allows the total number of valid swaps to be computed directly through simple multiplication.

> **A Simple Way to Picture This**
> 
> Picture sorting people into 4 small groups based on 2 independent yes or no traits they carry. Swapping a trait between 2 people from certain specific pairs of groups always changes something visible about them, while swapping between certain other pairs of groups changes nothing at all, and counting how many people belong to each relevant group lets the total number of meaningful swaps be found without checking every single pair individually.

---

## Understand with Examples

### Example: a equals 01011, b equals 11001

Classifying every position by its pair of bits from a and b gives 1 position holding 0 and 0 together, 1 position holding 0 and 1 together, 1 position holding 1 and 0 together, and 2 positions holding 1 and 1 together. Working through which combinations actually change the OR result when swapped, and multiplying the relevant counts together, gives a total of exactly 4 valid swaps, matching the expected output.

![Classifying every position into 1 of 4 bit combinations, then multiplying the counts of the specific combinations that matter, directly gives the total valid swap count.](../images/cf-1017b-the-bits/1786305635169-879623408.png)

*Classifying every position into 1 of 4 bit combinations, then multiplying the counts of the specific combinations that matter, directly gives the total valid swap count.*

### Example: a equals 011000, b equals 010011

Classifying every position similarly gives 2 positions holding 0 and 0 together, 2 positions holding 0 and 1 together, 1 position holding 1 and 0 together, and 1 position holding 1 and 1 together. Applying the same multiplication logic across the relevant combinations gives a total of exactly 6 valid swaps, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: swapping 2 positions in a only ever has any effect when their a bits actually differ, since swapping identical bits changes absolutely nothing.  
>   
> Observation 2: for positions where the a bits do differ, the resulting OR change depends specifically on the combination of both the a and b bits at each of the 2 positions involved.  
>   
> Observation 3: carefully checking every possible pair of the 4 bit combinations reveals that only a small specific subset of combination pairs actually produce a genuine OR change after swapping.  
>   
> Observation 4: counting how many positions fall into each of these specific relevant combinations, then multiplying the appropriate counts together and summing across every relevant combination pair, directly gives the total valid swap count.

![Identifying exactly which combination pairs cause a genuine OR change, then multiplying their respective counts, avoids ever needing to check individual position pairs directly.](../images/cf-1017b-the-bits/1786305636807-861671315.png)

*Identifying exactly which combination pairs cause a genuine OR change, then multiplying their respective counts, avoids ever needing to check individual position pairs directly.*

This turns the whole problem into a simple classification and counting pass over the 4 possible bit combinations, followed by a small, fixed number of multiplications between the relevant counts.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every single possible pair of positions, actually performing the swap, recomputing the OR result, and checking whether it differs from the original.

### Step by step algorithm

- Compute the original bitwise OR result between a and b at every position.
- For every possible pair of positions in a, swap their bits temporarily.
- Recompute the OR result at just those 2 affected positions and compare against the original.
- Count this pair as valid if the OR result differs at either of the 2 affected positions, then undo the swap and continue.

![Directly trying every single possible pair of positions works correctly but examines far more pairs than are actually necessary.](../images/cf-1017b-the-bits/1786305638340-725046525.png)

*Directly trying every single possible pair of positions works correctly but examines far more pairs than are actually necessary.*

**python**

```python
def brute_force(n, a, b):
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            orig_i = a[i] | b[i]
            orig_j = a[j] | b[j]
            new_i = a[j] | b[i]
            new_j = a[i] | b[j]
            if new_i != orig_i or new_j != orig_j:
                count += 1
    return count
```

**java**

```java
static long bruteForce(int n, int[] a, int[] b) {
    // Directly try every single possible pair of positions,
    // checking whether swapping changes the OR result.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, vector<int>& a, vector<int>& b) {
    // Directly try every single possible pair of positions,
    // checking whether swapping changes the OR result.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible pair of positions is directly checked, one at a time, for whether swapping their bits changes the OR result.
- Only the 2 specifically affected positions need to be rechecked after each hypothetical swap, since nothing else changes.
- The total count of pairs causing an actual OR change becomes the final answer.

---

## Analyze the Brute Force

This method is correct but slow, since checking every single pair of positions directly costs time proportional to the square of the string length, which becomes far too slow for strings approaching this problem's largest allowed length of 100000 characters.

> **Time and Space Complexity**
> 
> Time: O(n squared), far too slow for large n.  
> Space: O(1) beyond the input strings.

The repeated pairwise checking is the clear bottleneck, and recognizing that only the combination of bit values at each position, not the specific position itself, actually determines whether a swap matters allows counting by combination type instead of by individual pair.

---

## Optimize the Solution

Classify every position by its exact pair of bits from a and b, count how many positions fall into each of the 4 possible combinations, then compute the total valid swap count using a small, fixed number of multiplications between the relevant counts.

- Scan through every position once, incrementing a counter for whichever of the 4 possible bit combinations that position holds.
- Determine which specific pairs of combinations actually cause a genuine OR change when swapped, based on careful case analysis.
- For every such relevant combination pair, multiply their respective counts together.
- Sum these products together to get the final total count of valid swaps.

---

## Optimized Solution

### Dry run for a equals 01011, b equals 11001

Classifying every position gives 1 position with bits 0 and 0, 1 position with bits 0 and 1, 1 position with bits 1 and 0, and 2 positions with bits 1 and 1. The relevant combination pairs that cause a genuine OR change, based on careful analysis, are 0 and 0 paired with 1 and 0, 0 and 0 paired with 1 and 1, and 0 and 1 paired with 1 and 0. Multiplying and summing these gives 1 times 1, plus 1 times 2, plus 1 times 1, which totals exactly 4, matching the expected output.

### Why This Works

Since only positions with differing a bits can ever be affected by a swap, and the exact resulting OR change depends entirely on the specific combination of both bits at each of the 2 positions involved, careful case analysis across all 4 possible combinations correctly identifies exactly which pairs of combinations produce a genuine OR change. Counting how many positions fall into each relevant combination, then multiplying and summing appropriately, correctly counts every valid swap without ever needing to examine individual position pairs directly, since the position identity itself never matters, only its combination type.

![Careful case analysis across the 4 possible bit combinations correctly identifies exactly which combination pairs matter, avoiding any need for pairwise position checking.](../images/cf-1017b-the-bits/1786305639979-1388970.png)

*Careful case analysis across the 4 possible bit combinations correctly identifies exactly which combination pairs matter, avoiding any need for pairwise position checking.*

### Code walkthrough

**python**

```python
def solve(n, a, b):
    counts = {'00': 0, '01': 0, '10': 0, '11': 0}
    for i in range(n):
        key = a[i] + b[i]
        counts[key] += 1

    return (counts['00'] * counts['10']
            + counts['00'] * counts['11']
            + counts['01'] * counts['10'])
```

**java**

```java
static long solve(int n, String a, String b) {
    // Classify every position by its bit combination, count each
    // type, then multiply and sum the relevant combination counts.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(int n, string a, string b) {
    // Classify every position by its bit combination, count each
    // type, then multiply and sum the relevant combination counts.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since classifying every position and counting the 4 possible combinations only requires a single linear pass, and computing the final answer only requires a small, fixed number of multiplications afterward, this approach already runs in essentially linear time relative to n, matching the theoretical lower bound since every position must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every position is correctly classified and counted, multiplying and summing the relevant combination counts is already the simplest possible way to compute the final total.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair of positions directly) | O(n squared) | O(1) | Correct but far too slow for large strings. |
| Optimized (classify and count by combination type) | O(n) | O(1) | The expected answer, cleanly demonstrating combinatorial counting by category. |

---

## Key Takeaways

The core idea is that every position's swap relevance depends only on its bit combination type, not its specific location, so classifying and counting positions by their 4 possible combinations, followed by a small number of targeted multiplications, directly computes the total number of valid swaps.

### Common Mistakes

- Attempting to check every individual pair of positions directly, which becomes far too slow for large strings.
- Missing 1 or more of the specific combination pairs that actually cause a genuine OR change during the case analysis.
- Incorrectly including a combination pair that does not actually change the OR result, overcounting the final answer.
- Forgetting that swapping 2 positions with identical a bits never has any effect at all, regardless of their b bits.

### Edge Cases

| Case | Detail |
|---|---|
| Every position has an identical a bit throughout | No swap can ever change anything, giving an answer of 0. |
| Strings a and b are identical to each other everywhere | The specific combination counts still determine the answer correctly through the same formula. |
| Only 2 positions exist in total, with n equal to 2 | The formula still applies directly, checking whether that single possible pair falls into a relevant combination. |
| Every position falls into just 1 of the 4 possible combinations | The other combination counts remain 0, and the formula naturally produces an answer of 0 in that case. |

### Interview Tips

This problem rewards recognizing that a seemingly pairwise counting problem can often be reduced to classifying elements into a small, fixed number of categories, then counting relevant category interactions instead of checking every individual pair directly. Clearly explaining the case analysis behind exactly which combination pairs matter, and why others do not, demonstrates careful and thorough combinatorial reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you could also swap bits in b, not just a, think about how the case analysis would need to be redone from scratch to account for this additional flexibility.  
>   
> If they say can you generalize this to more than 2 binary strings, think about how the number of possible combinations per position would grow, requiring a correspondingly larger case analysis.  
>   
> If they say what if the operation were bitwise AND instead of bitwise OR, think about redoing the same careful case analysis specifically for the AND operation instead.

### Interview Follow up Questions

- How would this change if swaps were also allowed within b, not just within a?
- Can you generalize this approach to more than 2 binary strings combined together?
- What if the operation were bitwise AND or bitwise XOR instead of bitwise OR, how would the case analysis change?
- How would you verify your case analysis is complete, covering every possible combination pair correctly?

### Pattern Connections

- Combinatorial counting by category, a common technique whenever a pairwise counting problem depends only on element type rather than specific identity.
- Bitwise operation case analysis, frequently useful in problems involving swaps, flips, or comparisons across multiple binary strings.
- Reducing quadratic pairwise problems to linear counting, a recurring optimization pattern across many combinatorics focused problems.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time for classification and counting, using O(1) additional space for the small fixed number of combination counters.

---

## Final Summary

- Pattern: combinatorial counting, classifying positions into 4 bit combination types and multiplying relevant counts.
- Core Idea: swap relevance depends only on the bit combination type at each position, never on the specific position itself.
- Time: O(n) for the optimized method, compared to O(n squared) for the brute force.
- Space: O(1) for the optimized method.
- Most Important Observation: only specific pairs of bit combinations actually cause a genuine OR change when swapped.
- Interview Difficulty: intermediate, requiring careful case analysis translated into simple counting.
- One line memory trick: count each of the 4 bit combination types, multiply and sum the specific relevant pairs.

---

# Practice in the code editor

## Problem

Rudolf is on his way to the castle. Before he can enter, the security staff ask him a question.

You are given two binary numbers a and b, each of length n. How many different ways are there to swap two digits of a (only of a, not of b) so that the bitwise OR of the two numbers changes? In other words, let c = a OR b; count the ways of swapping two bits of a such that the new a OR b is not equal to c.

A way is a pair of positions i < j whose bits in a are swapped. Two ways are different if their pairs of positions differ. Note that the numbers may contain leading zeros, so each has exactly n digits.

Bitwise OR gives a binary number with a one in each digit where at least one of the two numbers has a one. For example, 01010 OR 10011 = 11011.

Input format: The first line contains a single integer n. The second line contains the binary number a of length n. The third line contains the binary number b of length n.

Output format: Print a single integer, the number of ways to swap two bits of a so that the bitwise OR changes.

## Examples

**Example 1**

```
Input:  n = 5, a = "01011", b = "11001"
Output: 4
```

The swaps of positions (1,4), (2,3), (3,4) and (3,5) change the OR. For example swapping positions 1 and 4 turns a into 11001 and the OR from 11011 into 11001. Every other swap keeps the OR equal to 11011.
**Example 2**

```
Input:  n = 6, a = "011000", b = "010011"
Output: 6
```

The valid swaps are (1,2), (1,3), (2,4), (3,4), (3,5) and (3,6), so the answer is 6.

## Constraints

- `2 <= n <= 10^5`
- `a and b consist only of the characters 0 and 1`
- `|a| = |b| = n`

## Hints

<details><summary>Hint 1</summary>

Swapping identical a bits never changes anything.

</details>

<details><summary>Hint 2</summary>

Classify each position by its (a[i], b[i]) pair into 4 types.

</details>

<details><summary>Hint 3</summary>

Only specific type pairs cause an OR change; count and multiply those.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    string a, b;
    cin >> a >> b;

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
        String a = sc.next();
        String b = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = input().strip()
    b = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1];
const b = lines[2];

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
01011
11001
```

Expected output:

```
4
```
**Test 2**

Input:

```
6
011000
010011
```

Expected output:

```
6
```

