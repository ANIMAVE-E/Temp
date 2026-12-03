# Elimination

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: math, number-theory, pigeonhole-principle · Category: Math And Number Theory

> Find the smallest possible value of the combined 100th place cutoff score across 2 contests, given partial standings information, using a pigeonhole guarantee argument.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1445b-elimination  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1445b-elimination

## Problem Statement

An olympiad elimination stage consists of 2 separate contests, and each participant's overall result is their combined total score across both. The 100th place participant in the first contest scored a points, and every participant ranked from 1st through 100th in the first contest is known to have scored at least b points in the second contest. Symmetrically, the 100th place participant in the second contest scored c points, and every participant ranked from 1st through 100th in the second contest is known to have scored at least d points in the first contest. Determine the smallest possible value that the true combined cutoff score, the 100th place total score overall, could actually be.

![Only partial standing information from 2 separate contests is known, and the true combined cutoff must be deduced from it.](../images/cf-1445b-elimination/1786379078981-895956818.png)

*Only partial standing information from 2 separate contests is known, and the true combined cutoff must be deduced from it.*

| Field | Detail |
|---|---|
| Problem Summary | Find the smallest possible value of the combined 100th place total score, given partial information about each contest's own top 100. |
| Input | The values a, b, c, and d describing the 2 contests' top 100 groups. |
| Output | The smallest possible value of the true combined cutoff score. |
| Constraints | There are always at least 100 participants overall, and the given information is guaranteed to be consistent with some valid set of standings. |
| Requirements | The combined cutoff is defined as the 100th highest total score across every participant, once both contests are combined. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pigeonhole guarantee reasoning, recognizing that a known group of at least 100 participants, each individually guaranteed a certain minimum combined score, forces the true cutoff to be at least that guaranteed minimum. |
| Difficulty | Beginner |
| Tags | Math, Number Theory, Pigeonhole Principle |
| Interview Focus | Recognizing that 2 separate partial guarantees each produce a lower bound on the true cutoff, and that the smallest value consistent with both is exactly the larger of those 2 lower bounds. |

---

## Understand the Problem

Every participant ranked in the top 100 of the first contest has a first contest score of at least a, since they rank at or above the 100th place, and is also known to have a second contest score of at least b. This means every 1 of these at least 100 participants has a combined total of at least a plus b, so the true combined cutoff can never fall below a plus b. The exact same reasoning applies symmetrically using the second contest's top 100 group, giving a second guaranteed lower bound of c plus d. Since both guarantees must hold simultaneously, the true cutoff can never fall below the larger of the 2, and this larger value turns out to always be achievable exactly, making it the smallest possible value the cutoff could be.

> **A Simple Way to Picture This**
> 
> Picture 2 separate groups of at least 100 people each, one guaranteed a certain minimum combined score from the first contest's perspective, the other guaranteed a minimum combined score from the second contest's perspective, and the true cutoff has to respect whichever guarantee demands more.

---

## Understand with Examples

### Example: a equals 1, b equals 2, c equals 3, d equals 4

The top 100 of the first contest are each guaranteed a combined total of at least 1 plus 2, which is 3. The top 100 of the second contest are each guaranteed a combined total of at least 3 plus 4, which is 7. Since the true cutoff must respect both guarantees at once, and 7 is the larger of the 2, the smallest possible value of the true cutoff is 7.

![Comparing the 2 guaranteed minimums, 3 from the first contest and 7 from the second, the true cutoff must be at least the larger value, 7.](../images/cf-1445b-elimination/1786379080977-440750567.png)

*Comparing the 2 guaranteed minimums, 3 from the first contest and 7 from the second, the true cutoff must be at least the larger value, 7.*

### Example: a equals 5, b equals 5, c equals 1, d equals 1

The top 100 of the first contest are each guaranteed a combined total of at least 5 plus 5, which is 10. The top 100 of the second contest are each guaranteed a combined total of at least 1 plus 1, which is 2. The larger of these 2 guarantees is 10, so the smallest possible value of the true cutoff is 10.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every participant in a contest's top 100 has that contest's score at least equal to the 100th place value, by definition of ranking.  
>   
> Observation 2: combined with the known minimum score in the other contest for that same group, every 1 of these at least 100 participants has a guaranteed minimum combined total.  
>   
> Observation 3: since at least 100 participants meet or exceed this guaranteed minimum, the true 100th place combined total can never fall below it.  
>   
> Observation 4: the exact same argument applies independently using the other contest's top 100 group, producing a second guaranteed minimum.  
>   
> Observation 5: the true cutoff must satisfy both guarantees simultaneously, and taking the larger of the 2 always turns out to be exactly achievable, making it the smallest possible value consistent with everything given.

![2 independent pigeonhole guarantees, one from each contest's top group, together pin down the smallest possible true cutoff.](../images/cf-1445b-elimination/1786379082854-781872612.png)

*2 independent pigeonhole guarantees, one from each contest's top group, together pin down the smallest possible true cutoff.*

This turns the problem into computing 2 simple sums and reporting the larger of the 2.

---

## Brute Force Solution

A brute force approach might try constructing many different detailed sets of standings consistent with the given values, computing the actual combined cutoff for each constructed scenario, and searching for the smallest cutoff value that ever appears across every scenario tried.

### Step by step algorithm

- Construct a detailed set of individual scores for many participants, consistent with the given values a, b, c, and d.
- Rank the constructed participants separately by their first contest scores and by their second contest scores, checking the construction matches the given 100th place and minimum guarantee values.
- Compute each participant's combined total score.
- Rank participants by combined total score and read off the 100th place value as this scenario's cutoff.
- Repeat with different constructions, searching for the smallest cutoff value that ever appears.

![Constructing entire detailed standings just to search for the smallest possible cutoff repeats far more work than the guaranteed minimum reasoning requires.](../images/cf-1445b-elimination/1786379084529-968095551.png)

*Constructing entire detailed standings just to search for the smallest possible cutoff repeats far more work than the guaranteed minimum reasoning requires.*

**python**

```python
def brute_force_style_reasoning(a, b, c, d):
    # Constructing full standings and searching over many scenarios is
    # impractical to fully enumerate; this direct reasoning replaces it.
    guarantee_from_first = a + b
    guarantee_from_second = c + d
    return max(guarantee_from_first, guarantee_from_second)
```

**java**

```java
static long bruteForceStyleReasoning(long a, long b, long c, long d) {
    // Constructing full standings and searching many scenarios directly
    // is impractical; a guarantee based argument replaces it entirely.
    return Math.max(a + b, c + d);
}
```

**cpp**

```cpp
long long bruteForceStyleReasoning(long long a, long long b, long long c, long long d) {
    // Constructing full standings and searching many scenarios directly
    // is impractical; a guarantee based argument replaces it entirely.
    return max(a + b, c + d);
}
```

### Why the code is written this way

- Even a supposedly brute force attempt here quickly collapses into the same guaranteed minimum reasoning, since constructing and checking full standings for every possible scenario is not practical.
- This highlights that the real work in this problem is the reasoning itself, not a computational search.
- Recognizing this early avoids wasted effort trying to simulate standings that were never necessary to construct in full detail.

---

## Analyze the Brute Force

Attempting to construct and check many full standings scenarios directly is impractical, since there are effectively unlimited ways to fill in individual scores consistent with just 4 given summary values, and searching over them offers no advantage over reasoning about the guaranteed minimums directly.

> **Time and Space Complexity**
> 
> Time: impractical to bound meaningfully, since full standings constructions are not uniquely determined by the given summary values.  
> Space: would grow with however many participants a given construction includes.

This motivates working directly with the 2 guaranteed minimums, which fully determine the answer without needing to construct any actual standings.

---

## Optimize the Solution

Compute the guaranteed minimum combined total for the first contest's top 100 group as a plus b, compute the guaranteed minimum for the second contest's top 100 group as c plus d, and report the larger of these 2 values directly.

![The entire answer reduces to comparing 2 simple sums, each representing a guaranteed lower bound from 1 of the 2 contests.](../images/cf-1445b-elimination/1786379086307-333795758.png)

*The entire answer reduces to comparing 2 simple sums, each representing a guaranteed lower bound from 1 of the 2 contests.*

- Read the 4 given values a, b, c, and d.
- Compute a plus b, the guaranteed minimum combined total for the first contest's top 100 group.
- Compute c plus d, the guaranteed minimum combined total for the second contest's top 100 group.
- Compare these 2 sums directly.
- Report the larger of the 2 as the smallest possible value of the true cutoff.

---

## Optimized Solution

### Dry run for a equals 5, b equals 5, c equals 1, d equals 1

The guaranteed minimum from the first contest's top 100 group is 5 plus 5, which is 10. The guaranteed minimum from the second contest's top 100 group is 1 plus 1, which is 2. Comparing these directly, 10 is larger, so the smallest possible value of the true cutoff is 10, matching the earlier worked example.

### Why This Works

Since at least 100 participants are individually guaranteed a combined total of at least a plus b, from the first contest's own top group, the true cutoff can never be lower than that value, because at least 100 people already reach it. The same holds for c plus d from the second contest's group. Since both guarantees must hold at once, the true cutoff cannot fall below whichever guarantee is larger, and a valid standings construction can always be built where the cutoff equals exactly that larger value, with every other participant's scores kept low enough to avoid pushing the cutoff any higher, confirming it as the smallest possible value consistent with everything given.

![A valid standings construction can always achieve exactly the larger guarantee, confirming the bound is tight, not just valid.](../images/cf-1445b-elimination/1786379087982-100456043.png)

*A valid standings construction can always achieve exactly the larger guarantee, confirming the bound is tight, not just valid.*

### Code walkthrough

**python**

```python
def solve(a, b, c, d):
    return max(a + b, c + d)
```

**java**

```java
static long solve(long a, long b, long c, long d) {
    return Math.max(a + b, c + d);
}
```

**cpp**

```cpp
long long solve(long long a, long long b, long long c, long long d) {
    return max(a + b, c + d);
}
```

---

## Further Optimization (If Possible)

Since the answer is computed directly from the 4 given values using only 2 additions and 1 comparison, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> The answer depends only on the 2 guaranteed minimums, computed directly in constant time, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (construct and search full standings) | Impractical to bound, not a real search space | Grows with construction size | Not a viable approach, since full standings are never uniquely determined. |
| Direct guaranteed minimum comparison | O(1) | O(1) | The expected and correct approach, built directly from the pigeonhole guarantee argument. |

---

## Key Takeaways

The core idea is that each contest's top 100 group provides an independent, guaranteed lower bound on the true combined cutoff, and the smallest possible value of that cutoff consistent with both guarantees is exactly the larger of the 2 bounds.

### Common Mistakes

- Adding all 4 values together instead of pairing them correctly by which contest each guarantee comes from.
- Taking the smaller of the 2 sums instead of the larger, misunderstanding which bound the true cutoff must respect.
- Assuming the answer requires actually constructing detailed standings, rather than reasoning about guaranteed minimums directly.
- Confusing which value represents the 100th place score and which represents the minimum score in the other contest.

### Edge Cases

| Case | Detail |
|---|---|
| Both guarantees exactly equal | Correctly handled, since taking the larger of 2 equal values gives that same value directly. |
| 1 contest's values much larger than the other's | Correctly picks out the larger guarantee regardless of which contest it comes from. |
| All 4 values equal to 0 | Correctly results in a cutoff of 0, the smallest possible. |
| Very large given values | Correctly handled by the same direct addition and comparison, with no special casing needed. |

### Interview Tips

This problem rewards recognizing a pigeonhole style guarantee argument rather than reaching for simulation or construction, since only summary information is given, not full standings. Clearly explaining why at least 100 participants are forced to reach a certain combined total demonstrates precise, confident reasoning under partial information.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the top group size were something other than 100, think about how the same guarantee argument applies unchanged, just with a different group size.  
>   
> If they say what if 3 contests were combined instead of 2, think about how a similar guarantee would need to be computed for each contest's own top group.  
>   
> If they say can you prove the larger guarantee is actually achievable, think about constructing a scenario where only the winning group's scores are set precisely, with every other participant kept safely out of the way.

### Interview Follow up Questions

- How would this approach change if 3 or more contests needed to be combined instead of just 2?
- Can you construct an explicit set of standings showing that the larger guarantee is always achievable exactly?
- What would change if the qualifying group size differed between the 2 contests?
- How would you handle this problem if ties needed to be broken by a rule other than passport number?

### Pattern Connections

- Pigeonhole guarantee reasoning, a foundational technique for deducing lower bounds from partial ranking information.
- Combining independent lower bounds by taking their maximum, a pattern that recurs whenever multiple guarantees must all hold simultaneously.
- Reasoning about achievability alongside a lower bound, confirming a bound is tight rather than just valid.

> **Complexity Summary**
> 
> The direct guaranteed minimum comparison approach runs in O(1) time and O(1) space, computing the answer directly from the 4 given values.

---

## Final Summary

- Pattern: pigeonhole guarantee reasoning applied to 2 independent contest groups.
- Core Idea: each contest's top 100 group guarantees a minimum combined total, and the true cutoff must respect the larger of the 2 guarantees.
- Time: O(1), from 2 additions and 1 comparison.
- Space: O(1), no additional data structures needed.
- Most Important Observation: at least 100 participants are forced to reach a guaranteed minimum combined total from each contest's own top group.
- Interview Difficulty: beginner, once the pigeonhole guarantee argument is recognized.
- One line memory trick: take the larger of a plus b and c plus d.

---

# Practice in the code editor

## Problem

There is a famous olympiad with more than a hundred participants. The olympiad has two stages: the elimination stage and the final stage. At least a hundred participants advance to the final stage. The elimination stage consists of two contests.

The result of the elimination stage is the total score over the two contests, but the jury lost the final standings and has only the standings of the first and of the second contest separately. In each contest the participants are ranked by score in non-increasing order. When two participants have the same score, they are ranked by passport number (all passport numbers are distinct).

In the first contest, the participant in 100th place scored a points. The jury also checked every participant from 1st to 100th place (inclusive) in the first contest and found that all of them have at least b points in the second contest.

Similarly, in the second contest the participant in 100th place has c points, and every participant from 1st to 100th place (inclusive) in the second contest has at least d points in the first contest.

After both contests, all participants are ranked by their total score in non-increasing order, with ties broken by passport number. The cutoff score for the final stage is the total score of the participant in 100th place.

Given a, b, c and d, find the smallest possible value of the cutoff score over all olympiads consistent with this information. It is guaranteed that d <= a and b <= c, so at least one consistent olympiad exists.

On Codeforces the input holds t scenarios; here the input holds a single scenario, and the task is otherwise the same.

Input format: One line with four integers a, b, c and d separated by spaces.

Output format: Print one integer, the smallest possible cutoff score.

## Examples

**Example 1**

```
Input:  a = 1, b = 2, c = 2, d = 1
Output: 3
```

In the first contest the 100th place scored a = 1, and everyone in the top 100 scored at least b = 2 in the second contest, so at least 100 participants have a total of 3 or more. A scenario where exactly 101 participants each score 1 and 2 reaches a cutoff of 3, so the answer is max(a + b, c + d) = 3.
**Example 2**

```
Input:  a = 4, b = 8, c = 9, d = 2
Output: 12
```

The top 100 of the first contest have at least 4 + 8 = 12 points, and the top 100 of the second contest have at least 9 + 2 = 11. The cutoff can be made exactly max(12, 11) = 12.

## Constraints

- `0 <= a, b, c, d <= 9`
- `d <= a`
- `b <= c`

## Hints

<details><summary>Hint 1</summary>

Every participant in a contest's top 100 has that contest's score at least the 100th place value.

</details>

<details><summary>Hint 2</summary>

Combined with the known minimum score in the other contest, this gives a guaranteed minimum total for at least 100 people.

</details>

<details><summary>Hint 3</summary>

The true cutoff must respect the larger of the 2 guarantees, one from each contest.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long a, b, c, d;
    cin >> a >> b >> c >> d;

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
        long a = sc.nextLong();
        long b = sc.nextLong();
        long c = sc.nextLong();
        long d = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    a, b, c, d = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [a, b, c, d] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 2 3 1
```

Expected output:

```
6
```

