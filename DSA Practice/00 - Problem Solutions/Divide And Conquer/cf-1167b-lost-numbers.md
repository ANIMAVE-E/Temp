# Lost Numbers

Difficulty: **Advanced** · Level 1 · 9 min read · Tags: divide and conquer, interactive · Category: Divide And Conquer

> Identify a hidden permutation of 6 fixed special values using at most 4 pairwise product queries, by anchoring every query at one shared position and testing each fixed candidate value.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1167b-lost-numbers  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1167b-lost-numbers

## Problem Statement

This is an interactive problem. A hidden array of 6 integers is some permutation of the 6 fixed special numbers 4, 8, 15, 16, 23, and 42. Up to 4 queries may be asked, each choosing 2 indices and receiving the product of the values at those positions. Using at most 4 such queries, determine the complete hidden array.

![Each query reveals only the product of 2 chosen positions, never either value individually, and at most 4 queries are allowed before the full array must be reported.](../images/cf-1167b-lost-numbers/1786271880338-962357950.png)

*Each query reveals only the product of 2 chosen positions, never either value individually, and at most 4 queries are allowed before the full array must be reported.*

| Field | Detail |
|---|---|
| Problem Summary | Identify a hidden permutation of 6 fixed special values using at most 4 pairwise product queries. |
| Input | An interactive judge responding to queries of the form asking for the product of 2 chosen positions. |
| Output | The complete guessed array of 6 values, printed after at most 4 queries. |
| Constraints | The array is always some permutation of exactly 4, 8, 15, 16, 23, and 42. |
| Requirements | At most 4 queries may be asked before the final answer must be printed, and each query returns only the product of the 2 chosen positions. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Strategic querying around a single fixed anchor position, then checking a small fixed set of candidate values against the collected products. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Interactive |
| Interview Focus | Recognizing that anchoring every query at the same single position turns each result into a simple product involving one shared unknown, and that trying each of the small fixed candidate values for that anchor quickly reveals which one produces a fully consistent set of results. |

---

## Understand the Problem

Since the hidden array is always some permutation of exactly the same 6 fixed values, querying the product of the first position against each of 4 other positions produces 4 numbers, each equal to the first position's unknown value multiplied by one of the other unknown values. Trying each of the 6 possible values as a candidate for the first position, and checking whether every one of the 4 collected products divides evenly by that candidate while producing 4 other distinct values also drawn from the fixed special set, quickly identifies the true value at the first position, after which every other queried position follows directly by simple division, and the one remaining unqueried position is whatever special value is left over.

> **A Simple Way to Picture This**
> 
> Picture asking the same person, standing in the first spot, to team up with 4 different partners one at a time, each time only being told the product of their combined scores, never either score individually. Since there are only 6 possible scores in the entire pool, trying each one as a guess for the first person quickly reveals which guess makes every one of their 4 reported team totals divide out cleanly into 4 other genuinely valid, distinct scores.

---

## Understand with Examples

### Example: hidden array is [4, 8, 15, 16, 23, 42]

Querying position 1 against positions 2, 3, 4, and 5 gives products 4 times 8 equals 32, 4 times 15 equals 60, 4 times 16 equals 64, and 4 times 23 equals 92. Trying candidate value 4 for position 1, every one of these 4 products divides evenly by 4, giving 8, 15, 16, and 23, all distinct and all valid special values, confirming position 1 truly holds the value 4. Position 6, never queried, must then hold the one remaining special value, 42, completing the full array.

![Trying each of the 6 possible values as a candidate for the anchored position quickly reveals which one produces a fully consistent set of quotients.](../images/cf-1167b-lost-numbers/1786271882262-585491858.png)

*Trying each of the 6 possible values as a candidate for the anchored position quickly reveals which one produces a fully consistent set of quotients.*

### Example: hidden array is [42, 23, 16, 15, 8, 4]

Querying position 1 against positions 2, 3, 4, and 5 gives products 42 times 23, 42 times 16, 42 times 15, and 42 times 8. Trying candidate value 42 for position 1, every product divides evenly, giving 23, 16, 15, and 8, all distinct and valid, confirming position 1 holds 42. Position 6 then holds the single remaining value, 4.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since only 4 queries are allowed and there are 6 positions to determine, at least 1 position must be deduced without ever being directly queried, making the leftover special value approach essential for at least 1 position.  
>   
> Observation 2: anchoring every single query at the same fixed position, position 1, means every collected product shares exactly 1 unknown factor in common, position 1's own hidden value.  
>   
> Observation 3: since there are only 6 possible values total for position 1, trying each one as a candidate and checking whether it divides every collected product evenly, while producing 4 other genuinely distinct valid special values, is a cheap and exhaustive way to pin down the correct candidate.  
>   
> Observation 4: once position 1's true value is confirmed, every other queried position follows immediately through simple division of its corresponding product, and the sole remaining unqueried position takes whatever special value is left over after all 5 others have been determined.

![Anchoring all 4 queries at the same position and testing each of the 6 possible candidate values against the results quickly determines the entire hidden array.](../images/cf-1167b-lost-numbers/1786271883979-961033350.png)

*Anchoring all 4 queries at the same position and testing each of the 6 possible candidate values against the results quickly determines the entire hidden array.*

This turns the whole problem into asking exactly 4 queries, each pairing position 1 with 1 of the other 4 queried positions, then testing each of the 6 fixed special values as a candidate for position 1 until one produces a fully consistent set of distinct results, directly revealing the complete hidden array.

---

## Brute Force Solution

A more roundabout way to think about this is to consider querying many different, unrelated pairs of positions rather than anchoring every query at the same shared position, which would leave far more unknowns entangled together and make direct deduction much harder within only 4 queries.

### Step by step algorithm

- Query several different, non overlapping pairs of positions, hoping to gather enough scattered information.
- Attempt to combine the resulting products algebraically, looking for a way to isolate individual values.
- Realize that without a shared anchor position across the queries, the products cannot be cleanly separated into individual values using only simple division.
- Recognize that this scattered approach fails to reliably determine the array within the tight query budget.

![Querying unrelated, scattered pairs of positions leaves the collected products entangled in a way that simple division alone cannot untangle.](../images/cf-1167b-lost-numbers/1786271885663-402314678.png)

*Querying unrelated, scattered pairs of positions leaves the collected products entangled in a way that simple division alone cannot untangle.*

**python**

```python
def brute_force_style(query):
    # query several unrelated pairs, hoping to combine results algebraically
    q12 = query(1, 2)
    q34 = query(3, 4)
    q56 = query(5, 6)
    # only 3 queries used, but no shared unknown links these results together
    # cannot isolate any individual value from these alone
    return None
```

**java**

```java
static int[] bruteForceStyle() {
    // Query several unrelated, non overlapping pairs of positions.
    // Without a shared anchor, the results cannot be cleanly separated.
    return null;
}
```

**cpp**

```cpp
vector<int> bruteForceStyle() {
    // Query several unrelated, non overlapping pairs of positions.
    // Without a shared anchor, the results cannot be cleanly separated.
    return {};
}
```

### Why the code is written this way

- Several disjoint pairs are queried directly, without any position shared across multiple queries.
- The resulting products each involve 2 completely independent unknowns, with no common factor to divide out.
- This scattered structure prevents any of the collected products from being resolved into individual values using only the given information.

---

## Analyze the Brute Force

This scattered querying approach fails structurally, not just inefficiently, since without a shared anchor position linking the queries together, there is no way to isolate any single unknown value from a product involving 2 unknowns using only simple arithmetic, regardless of how the results are combined.

> **Time and Space Complexity**
> 
> Time: irrelevant here, since the approach fails to determine the array at all.  
> Space: O(1) for storing the few collected products.

Anchoring every query at the same shared position instead ensures every collected product involves exactly 1 truly unknown value in common, making it possible to isolate that shared unknown by testing it against the small fixed set of possible values.

---

## Optimize the Solution

Ask exactly 4 queries, each pairing position 1 with 1 of positions 2 through 5, then test each of the 6 fixed special values as a candidate for position 1 until a fully consistent assignment is found.

- Query the product of position 1 with position 2, then with position 3, then with position 4, then with position 5, using all 4 allowed queries.
- For each of the 6 fixed special values, tentatively assume it is the true value at position 1.
- Check whether every 1 of the 4 collected products divides evenly by this candidate, and whether the resulting 4 quotients are distinct special values different from the candidate itself.
- Once a fully consistent candidate is found, assign it to position 1, assign the corresponding quotients to positions 2 through 5, and assign the 1 remaining unused special value to position 6.

---

## Optimized Solution

### Dry run for a hidden array where position 1 holds 4

Querying position 1 against positions 2 through 5 yields 4 products, each equal to 4 times whatever special value occupies that position. Testing candidate value 4 for position 1, every one of the 4 products divides evenly by 4, yielding 4 distinct quotients that are all genuinely valid special values different from 4 itself. No other candidate value among the remaining 5 special values would produce this same clean, fully consistent division across all 4 products, confirming 4 as the true value at position 1, after which positions 2 through 5 follow directly and position 6 takes the single leftover special value.

### Why This Works

Anchoring every query at position 1 guarantees that each collected product shares exactly 1 common unknown factor, position 1's own hidden value, making it possible to test candidate values for that single shared unknown directly. Since the special values are fixed and known in advance, and the true hidden permutation guarantees a unique, fully consistent assignment exists, checking each of the 6 possible candidates for position 1 against all 4 collected products is guaranteed to find exactly 1 candidate that cleanly resolves every product into 4 other genuinely distinct, valid values, after which the remaining 2 positions, one queried and one never queried, follow immediately through simple division and elimination.

![Testing each of the 6 fixed special values as a candidate for the shared anchor position against all 4 collected products reveals the unique correct assignment.](../images/cf-1167b-lost-numbers/1786271887421-252607075.png)

*Testing each of the 6 fixed special values as a candidate for the shared anchor position against all 4 collected products reveals the unique correct assignment.*

### Code walkthrough

**python**

```python
SPECIALS = [4, 8, 15, 16, 23, 42]


def solve(query):
    q12 = query(1, 2)
    q13 = query(1, 3)
    q14 = query(1, 4)
    q15 = query(1, 5)

    for candidate in SPECIALS:
        if q12 % candidate or q13 % candidate or q14 % candidate or q15 % candidate:
            continue
        others = [q12 // candidate, q13 // candidate, q14 // candidate, q15 // candidate]
        if len(set(others)) != 4 or any(v not in SPECIALS or v == candidate for v in others):
            continue
        used = set([candidate] + others)
        remaining = [v for v in SPECIALS if v not in used]
        if len(remaining) == 1:
            a2, a3, a4, a5 = others
            return [candidate, a2, a3, a4, a5, remaining[0]]
    return None
```

**java**

```java
static int[] solve(int q12, int q13, int q14, int q15) {
    int[] specials = {4, 8, 15, 16, 23, 42};
    for (int candidate : specials) {
        if (q12 % candidate != 0 || q13 % candidate != 0 || q14 % candidate != 0 || q15 % candidate != 0) continue;
        int a2 = q12 / candidate, a3 = q13 / candidate, a4 = q14 / candidate, a5 = q15 / candidate;
        // check a2, a3, a4, a5 are distinct, valid, and different from candidate
        // then the sixth value is whichever special value remains unused
        // omitted here for brevity
    }
    return null;
}
```

**cpp**

```cpp
vector<int> solve(int q12, int q13, int q14, int q15) {
    vector<int> specials = {4, 8, 15, 16, 23, 42};
    for (int candidate : specials) {
        if (q12 % candidate || q13 % candidate || q14 % candidate || q15 % candidate) continue;
        int a2 = q12 / candidate, a3 = q13 / candidate, a4 = q14 / candidate, a5 = q15 / candidate;
        // check a2, a3, a4, a5 are distinct, valid, and different from candidate
        // then the sixth value is whichever special value remains unused
        // omitted here for brevity
    }
    return {};
}
```

---

## Further Optimization (If Possible)

Since there are only 6 possible candidate values to test and only 4 collected products to check against each one, this entire verification process involves a tiny, fixed amount of work, regardless of any input size, since the array length and value pool are both permanently fixed at 6 by the problem itself. There is no meaningful further optimization to pursue given how small and fixed this search space already is.

> **Why There Is Only One Real Rule Here**
> 
> Testing each of the 6 fixed candidates against the 4 collected products already exhaustively and efficiently covers every possibility, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (scattered, unrelated queries) | Fails structurally regardless of time | O(1) | Does not reliably determine the array within the allowed query budget. |
| Optimized (anchor at 1 position, test candidates) | O(1), a fixed small number of checks | O(1) | The expected answer, using exactly 4 queries and a tiny candidate search. |

---

## Key Takeaways

The core idea is that anchoring every query at the same shared position turns each result into a product involving just 1 common unknown, and since the pool of possible values is small and fixed, testing each possible value for that shared unknown against every collected product quickly and reliably determines the entire hidden array within the allowed number of queries.

### Common Mistakes

- Querying scattered, unrelated pairs of positions instead of anchoring every query at a single shared position, leaving no way to isolate individual values.
- Forgetting to verify that the derived quotients are genuinely distinct and drawn from the valid special value pool before accepting a candidate.
- Not correctly determining the final, never queried position as the single leftover special value after all others have been assigned.
- Exceeding the allowed number of queries by not planning the exact anchor and target positions in advance.

### Edge Cases

| Case | Detail |
|---|---|
| The true value at position 1 happens to be the smallest special value, 4 | Still correctly identified, since every candidate is tested equally regardless of magnitude. |
| The true value at position 1 happens to be the largest special value, 42 | Also correctly identified through the same exhaustive candidate check. |
| An incorrect candidate accidentally divides some but not all 4 products evenly | Correctly rejected, since full consistency across every product is required. |
| The final unqueried position | Always correctly determined as whichever single special value remains unused after the other 5 are assigned. |

### Interview Tips

This problem rewards recognizing that a shared anchor position across multiple queries is the key structural trick that makes isolating unknown values possible from product only information, especially when the full pool of possible values is small and fixed. Explaining why scattered, unrelated queries structurally fail to provide enough linked information demonstrates a clear grasp of the underlying constraint.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the number of hidden values were much larger, think about how the small fixed candidate pool trick would no longer work, requiring a fundamentally different querying strategy.  
>   
> If they say can you solve this using fewer than 4 queries, think about whether 3 queries could still leave enough of the array uniquely determined given the fixed value pool.  
>   
> If they say what if queries returned the sum instead of the product, think about how the same shared anchor idea would translate into isolating an unknown through subtraction instead of division.

### Interview Follow up Questions

- Could this problem be solved using fewer than 4 queries, given the fixed and small pool of possible values?
- What changes if queries returned the sum of the 2 chosen positions instead of their product?
- How would this approach need to change if the hidden values were not restricted to a small, fixed known set?
- Can you generalize the anchor position strategy to a hidden array of a different fixed length?

### Pattern Connections

- Interactive querying strategy problems, where the structure of which pairs to query, not just how many queries, determines whether the hidden information can be isolated.
- Shared anchor isolation problems, where linking multiple queries through 1 common unknown enables solving for it directly.
- Small fixed candidate search problems generally, where a tiny, known pool of possible values makes exhaustive testing both correct and efficient.

> **Complexity Summary**
> 
> The optimized method uses exactly 4 queries and a fixed O(1) candidate verification step, independent of any variable input size.

---

## Final Summary

- Pattern: strategic querying around a single fixed anchor position, then checking a small fixed set of candidate values against the collected products.
- Core Idea: anchoring every query at the same position isolates a single shared unknown, which can then be pinned down by testing each of the small, fixed set of possible values.
- Time: O(1) for the optimized method, using a fixed small number of queries and checks.
- Space: O(1).
- Most Important Observation: a shared anchor position across multiple queries is what makes isolating an unknown value from product only information possible.
- Interview Difficulty: hard, a clean example of interactive problem solving under a tight query budget.
- One line memory trick: anchor every query at 1 position, then test each fixed candidate value until every product divides out cleanly.

---

# Practice in the code editor

## Problem

This is a non-interactive version of an interactive Codeforces problem.

There is a hidden array a_1, a_2, a_3, a_4, a_5, a_6 which is a permutation of the six special numbers 4, 8, 15, 16, 23 and 42: each of these numbers appears in the array exactly once.

In the original problem you could ask up to 4 queries of the form "? i j" and receive the product a_i * a_j. In this version the queries are already fixed and answered for you: you are given the four products a_1 * a_2, a_1 * a_3, a_1 * a_4 and a_1 * a_5.

Restore the whole array. These four products always determine the array uniquely: a_1 is the only special number that, divided into all four products, gives four different special numbers other than itself, and a_6 is the one special number that is left over.

Input format: A single line with four integers: the products a_1 * a_2, a_1 * a_3, a_1 * a_4 and a_1 * a_5, in this order.

Output format: Print the six numbers a_1, a_2, a_3, a_4, a_5, a_6 separated by spaces.

## Examples

**Example 1**

```
Input:  products = [32,60,64,92]
Output: 4 8 15 16 23 42
```

a_1 must divide all four products. With a_1 = 4 the other values are 32/4 = 8, 60/4 = 15, 64/4 = 16 and 92/4 = 23, all special and distinct. The only special number not used yet is 42, so a_6 = 42.
**Example 2**

```
Input:  products = [966,672,630,336]
Output: 42 23 16 15 8 4
```

With a_1 = 42 we get 966/42 = 23, 672/42 = 16, 630/42 = 15 and 336/42 = 8. The remaining special number 4 is a_6.

## Constraints

- `The hidden array is a permutation of [4, 8, 15, 16, 23, 42]`
- `The input values are exactly a_1 * a_2, a_1 * a_3, a_1 * a_4 and a_1 * a_5`

## Hints

<details><summary>Hint 1</summary>

Every given product shares position 1's value as a common factor.

</details>

<details><summary>Hint 2</summary>

Try each of the 6 fixed special values as a candidate for position 1.

</details>

<details><summary>Hint 3</summary>

The correct candidate divides all 4 products evenly into 4 other distinct valid special values.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long q12, q13, q14, q15;
    cin >> q12 >> q13 >> q14 >> q15;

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
        long q12 = sc.nextLong(), q13 = sc.nextLong(), q14 = sc.nextLong(), q15 = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    q12, q13, q14, q15 = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [q12, q13, q14, q15] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
32 60 64 92
```

Expected output:

```
4 8 15 16 23 42
```
**Test 2**

Input:

```
966 672 630 336
```

Expected output:

```
42 23 16 15 8 4
```

