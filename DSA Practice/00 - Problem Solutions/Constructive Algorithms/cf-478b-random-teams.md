# Random Teams

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: constructive algorithms, math · Category: Constructive Algorithms

> Find the minimum and maximum number of same-team friend pairs when splitting n participants into m teams, using an evenly balanced distribution for the minimum and a maximally concentrated one for the maximum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-478b-random-teams  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-478b-random-teams

## Problem Statement

There are n participants split into m teams, each team having at least one participant. Every pair of participants on the same team becomes friends. Find the minimum and the maximum possible total number of friend pairs across every possible way of splitting the n participants into m teams.

![The number of friend pairs formed depends entirely on how evenly or unevenly the participants are distributed across the m teams.](../images/cf-478b-random-teams/1786265616137-75731594.png)

*The number of friend pairs formed depends entirely on how evenly or unevenly the participants are distributed across the m teams.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum and maximum total number of same-team pairs when splitting n participants into m teams, each of size at least one. |
| Input | Two integers n and m, the number of participants and the number of teams. |
| Output | Two integers, the minimum and maximum possible total number of friend pairs. |
| Constraints | n and m are up to 1000000000, with m at most n. |
| Requirements | Every team must contain at least one participant, and every pair within the same team counts exactly once. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive extremal reasoning about how to distribute a fixed total across a fixed number of groups to minimize or maximize the sum of pairwise combinations. |
| Difficulty | Intermediate |
| Tags | Constructive Algorithms, Math |
| Interview Focus | Recognizing that the number of pairs within a team of size s is s choose 2, and that distributing sizes as evenly as possible minimizes this sum while distributing as unevenly as possible maximizes it. |

---

## Understand the Problem

The number of friend pairs formed within a single team of size s is exactly s choose 2, which grows quadratically with team size. Since squaring a larger number grows faster than squaring several smaller numbers that sum to the same total, spreading participants as evenly as possible across all m teams minimizes the total number of pairs, while concentrating as many participants as possible into a single team, leaving every other team with just one participant, maximizes the total number of pairs.

> **A Simple Way to Picture This**
> 
> Picture splitting a bag of marbles into several smaller piles. Spreading them out evenly creates the fewest total pairwise connections within piles, since no single pile grows large enough to dominate. Dumping almost all the marbles into one giant pile, while every other pile gets just a single marble, creates the most connections, since pairwise connections grow much faster inside one big pile than they do inside several small ones.

---

## Understand with Examples

### Example: n = 6, m = 3

For the minimum, splitting evenly into three teams of size 2 each gives 3 times 2 choose 2, which is 3 times 1, giving a total of 3 friend pairs. For the maximum, using two teams of size 1 and one team of size 4 gives 4 choose 2, which is 6, since teams of size 1 contribute no pairs at all. Both results match the expected output of 3 and 6.

![Even splitting minimizes total pairs, while concentrating participants into one large team and leaving the rest as singletons maximizes total pairs.](../images/cf-478b-random-teams/1786265618940-137513303.png)

*Even splitting minimizes total pairs, while concentrating participants into one large team and leaving the rest as singletons maximizes total pairs.*

### Example: n = 3, m = 2

With 3 participants split into 2 teams, the only possible split has sizes 2 and 1, giving 2 choose 2, which is 1 pair, and no other split is possible. Since both the minimum and maximum arrangements coincide here, the answer is 1 and 1, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the number of friend pairs formed within one team of size s equals s times s minus 1, divided by 2, which is the standard formula for choosing 2 items out of s.  
>   
> Observation 2: for a fixed total number of participants split across a fixed number of teams, the sum of s choose 2 across all teams is minimized when every team size is as close to equal as possible, since uneven distributions waste potential by having some very large teams whose quadratic contribution dominates.  
>   
> Observation 3: splitting n participants as evenly as possible into m teams means using n divided by m, using integer division, as the base team size, with the remainder distributed as one extra participant each to exactly that many teams.  
>   
> Observation 4: the maximum total is achieved by making every team as small as possible except one, meaning m minus 1 teams get exactly one participant each, contributing zero pairs, while the remaining single team absorbs all the leftover participants, contributing the largest possible quadratic term.

![Distributing team sizes as evenly as possible minimizes total pairs, while concentrating everything into one team except for m minus 1 singleton teams maximizes total pairs.](../images/cf-478b-random-teams/1786265620762-750849975.png)

*Distributing team sizes as evenly as possible minimizes total pairs, while concentrating everything into one team except for m minus 1 singleton teams maximizes total pairs.*

This turns the whole problem into computing two specific team size distributions directly, one as even as possible for the minimum, and one as concentrated as possible for the maximum, then summing the pairwise combination formula across each.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible way of splitting n participants into m positive team sizes, computing the total pairs for each split, and tracking the minimum and maximum found.

### Step by step algorithm

- Generate every possible way of partitioning n into exactly m positive integer parts.
- For each partition, compute the sum of s choose 2 across every part.
- Track the smallest and largest sums found across every partition.
- Report the tracked minimum and maximum as the final answer.

![Trying every possible partition of n into m parts directly finds the answer, but at overwhelming cost as n and m grow.](../images/cf-478b-random-teams/1786265623033-483651927.png)

*Trying every possible partition of n into m parts directly finds the answer, but at overwhelming cost as n and m grow.*

**python**

```python
def brute_force(n, m):
    def partitions(total, parts):
        if parts == 1:
            yield (total,)
            return
        for first in range(1, total - parts + 2):
            for rest in partitions(total - first, parts - 1):
                yield (first,) + rest

    best_min, best_max = None, None
    for p in partitions(n, m):
        s = sum(x * (x - 1) // 2 for x in p)
        if best_min is None or s < best_min:
            best_min = s
        if best_max is None or s > best_max:
            best_max = s
    return best_min, best_max
```

**java**

```java
static long[] bruteForce(int n, int m) {
    // Try every possible partition of n into m positive parts.
    // Omitted here for brevity, mirrors the recursive enumeration described above.
    return new long[]{0, 0};
}
```

**cpp**

```cpp
pair<long long, long long> bruteForce(int n, int m) {
    // Try every possible partition of n into m positive parts.
    // Omitted here for brevity, mirrors the recursive enumeration described above.
    return {0, 0};
}
```

### Why the code is written this way

- Every possible way of partitioning n into exactly m positive parts is generated directly through recursive enumeration.
- The pairwise combination formula is summed across each partition's parts.
- The smallest and largest sums encountered are tracked as the running minimum and maximum.

---

## Analyze the Brute Force

This method is correct, since it checks every possible partition directly. But the number of ways to partition n into m parts grows explosively fast, making this approach entirely infeasible for anything beyond very small values, especially given that n and m can be as large as 1000000000.

> **Time and Space Complexity**
> 
> Time: exponential in n and m, completely infeasible for large inputs.  
> Space: O(m) per candidate partition.

The brute force wastes enormous effort exploring partitions that are structurally guaranteed to be suboptimal, when the specific evenly split and maximally concentrated distributions can be computed directly using simple arithmetic.

---

## Optimize the Solution

Compute the minimum using an evenly split distribution, and the maximum using a maximally concentrated distribution, both directly through arithmetic.

- For the minimum, compute the base team size as n divided by m using integer division, and the remainder as n modulo m.
- Exactly that many teams, equal to the remainder, get one extra participant, while the rest use the base size.
- Sum the pairwise combination formula across these two group sizes, weighted by how many teams use each size.
- For the maximum, use m minus 1 teams of size 1, contributing zero pairs each, and one team absorbing all the remaining participants, contributing the pairwise combination formula on that single large size.

---

## Optimized Solution

### Dry run for n = 6, m = 3

For the minimum, 6 divided by 3 gives a base size of 2 with a remainder of 0, meaning all 3 teams use size 2 exactly, giving 3 times 2 choose 2, which is 3 times 1, totaling 3. For the maximum, 2 teams of size 1 contribute 0 pairs each, and the remaining team absorbs 6 minus 2, which is 4 participants, giving 4 choose 2, which is 6. Both results, 3 and 6, match the expected output exactly.

### Why This Works

Since s choose 2 grows quadratically with s, keeping all team sizes as close together as possible minimizes the total sum for a fixed total number of participants, which is exactly what the evenly split distribution achieves by using only two adjacent team sizes, the base size and the base size plus one. Conversely, concentrating all extra participants into a single team while leaving every other team at the minimum possible size of one maximizes the quadratic contribution of that single large team, which dominates the total far more than any more balanced distribution could.

![The evenly split distribution minimizes the sum of quadratic contributions, while the maximally concentrated distribution maximizes it.](../images/cf-478b-random-teams/1786265624807-660395191.png)

*The evenly split distribution minimizes the sum of quadratic contributions, while the maximally concentrated distribution maximizes it.*

### Code walkthrough

**python**

```python
def solve(n, m):
    q, r = divmod(n, m)
    k_min = r * (q + 1) * q // 2 + (m - r) * q * (q - 1) // 2
    biggest = n - (m - 1)
    k_max = biggest * (biggest - 1) // 2
    return k_min, k_max
```

**java**

```java
static long[] solve(long n, long m) {
    long q = n / m;
    long r = n % m;
    long kMin = r * (q + 1) * q / 2 + (m - r) * q * (q - 1) / 2;
    long biggest = n - (m - 1);
    long kMax = biggest * (biggest - 1) / 2;
    return new long[]{kMin, kMax};
}
```

**cpp**

```cpp
pair<long long, long long> solve(long long n, long long m) {
    long long q = n / m;
    long long r = n % m;
    long long kMin = r * (q + 1) * q / 2 + (m - r) * q * (q - 1) / 2;
    long long biggest = n - (m - 1);
    long long kMax = biggest * (biggest - 1) / 2;
    return {kMin, kMax};
}
```

---

## Further Optimization (If Possible)

Since both the minimum and maximum are already computed using a fixed, constant number of arithmetic operations, there is no meaningful further optimization to pursue. Care should be taken to use a wide enough integer type, since the result can reach roughly the square of a billion, exceeding what a standard 32 bit integer can represent.

> **Why There Is Only One Real Rule Here**
> 
> Once the evenly split and maximally concentrated distributions are identified, computing their totals is a single direct formula application, with no further simplification possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (enumerate every partition) | Exponential in n and m | O(m) | Correct but entirely infeasible for the given constraints. |
| Optimized (direct formula for both extremes) | O(1) | O(1) | The expected answer, using a single quadratic formula application for each extreme. |

---

## Key Takeaways

The core idea is that the quadratic nature of the pairwise combination formula means an evenly balanced distribution minimizes the total, while a maximally lopsided distribution maximizes it, and both extremes can be computed directly without ever enumerating actual partitions.

### Common Mistakes

- Using a 32 bit integer type that overflows when n and m are close to their upper bound of 1000000000.
- Forgetting to distribute the remainder correctly when computing the evenly split minimum, causing an incorrect team size mix.
- Assuming the maximum requires trying multiple different concentrated splits, rather than recognizing the single dominant team case is always optimal.

### Edge Cases

| Case | Detail |
|---|---|
| m equals 1 | All participants form a single team, and the minimum and maximum are identical, equal to n choose 2. |
| m equals n | Every team has exactly one participant, giving both a minimum and maximum of 0 pairs. |
| n evenly divisible by m | The minimum uses identical team sizes throughout, with no remainder distribution needed. |
| m equals n minus 1 | Exactly one team has 2 participants and the rest have 1, making the minimum and maximum coincide at exactly 1 pair. |

### Interview Tips

This problem rewards recognizing the general principle that for a fixed sum split across a fixed number of parts, a quadratic or convex function of each part is minimized by balancing the parts and maximized by concentrating them. Explaining this general convexity argument, rather than just stating the specific formulas, demonstrates deeper mathematical understanding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the pairwise formula involved cubes instead of squares, think about how the same balancing and concentrating principles would still apply, just with a different growth rate.  
>   
> If they say can you prove that balancing truly minimizes the sum, think about a direct exchange argument, showing that moving a participant from a larger team to a smaller one always reduces or maintains the total.  
>   
> If they say what if teams needed a minimum size greater than one, think about how the maximum's single dominant team construction would need to be adjusted to respect that new minimum.

### Interview Follow up Questions

- Can you prove using an exchange argument that the evenly split distribution truly minimizes the total?
- What changes if every team needed at least two participants instead of just one?
- How would the formulas change if the pairwise relationship formed triangles among three participants instead of pairs?
- Can you compute the minimum and maximum efficiently if m could exceed n, allowing some teams to be empty?

### Pattern Connections

- Convexity based extremal distribution problems, where balancing minimizes and concentrating maximizes a sum of convex terms.
- Direct formula construction problems, where recognizing the optimal structure avoids any need for search or enumeration.
- Combinatorial counting problems generally, where the choose 2 formula frequently appears when counting pairs within groups.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time and O(1) space, using a fixed number of arithmetic operations regardless of the size of n and m.

---

## Final Summary

- Pattern: constructive extremal reasoning about how to distribute a fixed total across a fixed number of groups to minimize or maximize the sum of pairwise combinations.
- Core Idea: an evenly split distribution minimizes total pairs, while a maximally concentrated distribution, with all other teams reduced to size one, maximizes total pairs.
- Time: O(1) for the optimized method.
- Space: O(1).
- Most Important Observation: the quadratic growth of the pairwise combination formula means balancing minimizes and concentrating maximizes the total sum.
- Interview Difficulty: medium, a clean example of convexity based extremal reasoning applied directly through formulas.
- One line memory trick: spread evenly to minimize, dump into one team to maximize.

---

# Practice in the code editor

## Problem

n participants of a competition were split into m teams in some manner, so that each team has at least one participant. After the competition, every pair of participants from the same team became friends. Participants from different teams do not become friends.

Find the minimum and the maximum number of pairs of friends that could have formed by the end of the competition.

A team of s participants produces s(s - 1) / 2 pairs of friends.
- The minimum is reached when the team sizes are as equal as possible: n mod m teams of size floor(n / m) + 1 and the rest of size floor(n / m).
- The maximum is reached when m - 1 teams have one participant each and the last team has n - m + 1 participants.

The values can be close to 5 * 10^17, so use 64 bit integers.

Input format: a single line with two integers n and m, the number of participants and the number of teams.

Output format: print two integers separated by a space: the minimum and the maximum possible number of pairs of friends.

## Examples

**Example 1**

```
Input:  n = 6, m = 3
Output: 3 6
```

The minimum comes from three teams of 2, giving 1 + 1 + 1 = 3 pairs. The maximum comes from teams of 4, 1 and 1, giving 6 + 0 + 0 = 6 pairs.
**Example 2**

```
Input:  n = 5, m = 1
Output: 10 10
```

All 5 participants are in one team, so there are always 5 * 4 / 2 = 10 pairs.
**Example 3**

```
Input:  n = 3, m = 2
Output: 1 1
```

The only possible team sizes are 2 and 1, which always give exactly 1 pair.

## Constraints

- `1 <= m <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

The number of pairs in a team of size s is s times (s-1) divided by 2.

</details>

<details><summary>Hint 2</summary>

For the minimum, split n as evenly as possible across the m teams.

</details>

<details><summary>Hint 3</summary>

For the maximum, use m-1 teams of size 1 and one team holding all the remaining participants.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, m;
    cin >> n >> m;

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
        long n = sc.nextLong(), m = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [n, m] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(s => BigInt(s));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 1
```

Expected output:

```
10 10
```
**Test 2**

Input:

```
3 2
```

Expected output:

```
1 1
```
**Test 3**

Input:

```
6 3
```

Expected output:

```
3 6
```

