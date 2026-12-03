# Social Distance

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: two-pointers, prefix-sum, greedy · Category: Two Pointers And Prefix Sum

> Maximize the number of additional people seated in a row of tables while keeping every occupied table more than k apart, by solving each independent gap directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1a-tp1-social-distance  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1a-tp1-social-distance

## Problem Statement

A row of n tables is described by a string, where each table is either already occupied or empty, and it is guaranteed that every pair of occupied tables already sits more than k tables apart. Seat as many additional people at empty tables as possible, while keeping every pair of occupied tables, old and new together, more than k tables apart at all times.

![Seating as many new people as possible while keeping every occupied table more than k apart from every other is the goal here.](../images/cf-1a-tp1-social-distance/1786441450300-30971372.png)

*Seating as many new people as possible while keeping every occupied table more than k apart from every other is the goal here.*

| Field | Detail |
|---|---|
| Problem Summary | Maximize the number of additional people seated in a row of tables while keeping every occupied table more than k apart from every other. |
| Input | The number of tables, the minimum required distance, and the current occupied and empty tables. |
| Output | The maximum number of additional people that can be seated. |
| Constraints | The row can be long enough that trying every possible combination of new seats directly is far too slow. |
| Requirements | The starting arrangement already satisfies the spacing rule, and every new seating must preserve it for the entire row. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Gap based greedy counting, recognizing that every stretch of empty tables between occupied ones, or at the row's own edges, can be filled completely independently, using a formula based on that stretch's own boundary conditions. |
| Difficulty | Beginner |
| Tags | Two Pointers, Prefix Sum, Greedy |
| Interview Focus | Recognizing that a global spacing constraint often decomposes into independent local segments once the fixed points, here the already occupied tables, are identified, letting each segment be solved with a simple direct formula. |

---

## Understand the Problem

Since every already occupied table stays fixed in place, and the spacing rule only ever concerns pairs of occupied tables, the entire row naturally splits into separate stretches of consecutive empty tables, each bounded either by an occupied table on 1 or both sides, or by the row's own edge. Because these stretches never interact with each other, the maximum number of new people that can be seated in each stretch can be computed completely independently, and then simply added together.

> **A Simple Way to Picture This**
> 
> Picture the occupied tables as fixed fence posts along the row, splitting it into separate fenced off sections, and filling each section with as many new posts as its own boundaries allow, entirely on its own.

---

## Understand with Examples

### Example: 5 empty tables, minimum distance 1

With every table starting empty and a minimum required distance of 1, meaning occupied tables must be at least 2 apart, seating people at the very first, third, and fifth tables achieves the maximum of 3 new seats, since no closer spacing is possible while respecting the rule.

![Every stretch of empty tables, whether bounded by occupied tables or by the row's own edges, is filled independently using its own boundary rules.](../images/cf-1a-tp1-social-distance/1786441452676-962007710.png)

*Every stretch of empty tables, whether bounded by occupied tables or by the row's own edges, is filled independently using its own boundary rules.*

### Example: a stretch tightly boxed in by occupied tables

A short stretch of empty tables squeezed directly between 2 already occupied tables, with a minimum required distance larger than the stretch itself can accommodate, allows no new seating at all, since any new seat placed there would end up too close to 1 of its 2 occupied neighbors.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the already occupied tables split the row into separate stretches of empty tables that never interact with each other.  
>   
> Observation 2: a stretch bounded by an occupied table on both sides loses usable room from both ends, since a new seat must stay far enough from each neighbor.  
>   
> Observation 3: a stretch bounded by the row's own edge on 1 side instead only loses usable room from the 1 side facing an occupied table, since the row's edge places no distance requirement of its own.  
>   
> Observation 4: once a stretch's usable room is determined, the maximum number of new seats fitting within it, spaced far enough apart from each other, follows a simple direct formula.  
>   
> Observation 5: summing this count across every independent stretch gives the total maximum number of new people that can be seated.

![Splitting the row at every occupied table and solving each resulting stretch independently with a direct formula replaces testing every possible seating combination.](../images/cf-1a-tp1-social-distance/1786441454615-238963906.png)

*Splitting the row at every occupied table and solving each resulting stretch independently with a direct formula replaces testing every possible seating combination.*

This turns the problem into 1 scan identifying stretches, followed by a simple formula applied to each.

---

## Brute Force Solution

A brute force approach might try every possible combination of empty tables to fill, checking each combination against the full spacing rule across the entire row, and tracking the largest valid combination found.

### Step by step algorithm

- Consider every possible subset of the currently empty tables, starting from the largest possible subsets.
- For each subset, combine it with the already occupied tables to form a candidate full seating arrangement.
- Check whether every pair of occupied tables in this candidate arrangement is spaced more than the required minimum distance apart.
- Stop at the first, largest subset found to satisfy this rule.
- Report the size of this subset as the maximum number of new people seated.

![Testing every possible combination of empty tables directly repeats work that solving each independent stretch separately would avoid entirely.](../images/cf-1a-tp1-social-distance/1786441456517-386829383.png)

*Testing every possible combination of empty tables directly repeats work that solving each independent stretch separately would avoid entirely.*

**python**

```python
def brute_force(n, k, s):
    from itertools import combinations

    occupied = [i for i in range(n) if s[i] == '1']
    empties = [i for i in range(n) if s[i] == '0']

    for size in range(len(empties), -1, -1):
        for combo in combinations(empties, size):
            positions = sorted(occupied + list(combo))
            valid = all(
                positions[i + 1] - positions[i] > k
                for i in range(len(positions) - 1)
            )
            if valid:
                return size
    return 0
```

**java**

```java
static int bruteForce(int n, int k, String s) {
    // Try every possible combination of empty tables directly,
    // far too slow once the row grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int k, string s) {
    // Try every possible combination of empty tables directly,
    // far too slow once the row grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible combination of empty tables is checked directly, guaranteeing correctness by exhaustive search.
- Verifying the spacing rule across the entire arrangement matches the problem's own requirement exactly.
- This approach works correctly on tiny rows, but the number of possible combinations grows explosively as the row grows.

---

## Analyze the Brute Force

Trying every possible combination of empty tables means the total number of combinations grows exponentially with the row's length, which becomes utterly impractical well before the given limits are reached, especially since the already occupied tables already split the problem into small, independent stretches that never need to be considered together.

> **Time and Space Complexity**
> 
> Time: exponential in the number of empty tables, from checking every combination.  
> Space: O(number of tables), for a candidate arrangement.

This motivates solving each independent stretch of empty tables directly with a simple formula instead.

---

## Optimize the Solution

Scan through the row once, identifying every stretch of empty tables, whether bounded by 2 occupied tables, by 1 occupied table and the row's own edge, or spanning the entire row if it is empty. For each stretch, compute its usable room after accounting for its boundary conditions, then compute how many new seats fit within that usable room using the required spacing, and sum these counts together.

![Computing each stretch's new seat count directly from its own boundary conditions replaces testing every possible combination.](../images/cf-1a-tp1-social-distance/1786441458374-244742739.png)

*Computing each stretch's new seat count directly from its own boundary conditions replaces testing every possible combination.*

- Find every occupied table's position in the row.
- For the stretch before the first occupied table, subtract the required distance from its length to find its usable room, since only the right side faces an occupied table.
- For each stretch strictly between 2 occupied tables, subtract the required distance twice from its length, since both sides face an occupied table.
- For the stretch after the last occupied table, subtract the required distance once, since only the left side faces an occupied table.
- For each stretch's usable room, if positive, compute how many new seats fit using the required spacing, and add this to a running total.

---

## Optimized Solution

### Dry run for 5 empty tables, minimum distance 1

With no occupied tables at all, the entire row of 5 tables forms 1 single open stretch, with no boundary restrictions on either side. Fitting new seats spaced more than 1 apart within this stretch of 5 tables allows exactly 3 new seats, matching the earlier walkthrough exactly.

### Why This Works

Since the already occupied tables remain fixed and the spacing rule only ever concerns pairs of occupied tables, every stretch of empty tables between them, or at the row's edges, can be filled completely independently of every other stretch, and computing each stretch's usable room by accounting for exactly how many of its boundaries face an occupied table, then applying a simple spacing formula within that usable room, correctly and completely determines the maximum number of new seats that stretch can contribute, with the sum across every stretch giving the true overall maximum.

### Code walkthrough

**python**

```python
def count_fit(usable_length, k):
    if usable_length <= 0:
        return 0
    return (usable_length - 1) // (k + 1) + 1

def solve(n, k, s):
    occupied = [i for i in range(n) if s[i] == '1']
    total = 0

    if not occupied:
        return count_fit(n, k)

    total += count_fit(occupied[0] - k, k)

    for i in range(len(occupied) - 1):
        gap = occupied[i + 1] - occupied[i] - 1
        usable = gap - 2 * k
        total += count_fit(usable, k)

    total += count_fit((n - 1) - occupied[-1] - k, k)
    return total
```

**java**

```java
static int countFit(int usableLength, int k) {
    if (usableLength <= 0) return 0;
    return (usableLength - 1) / (k + 1) + 1;
}

static int solve(int n, int k, String s) {
    List<Integer> occupied = new ArrayList<>();
    for (int i = 0; i < n; i++) if (s.charAt(i) == '1') occupied.add(i);

    if (occupied.isEmpty()) return countFit(n, k);

    int total = countFit(occupied.get(0) - k, k);

    for (int i = 0; i < occupied.size() - 1; i++) {
        int gap = occupied.get(i + 1) - occupied.get(i) - 1;
        total += countFit(gap - 2 * k, k);
    }

    total += countFit((n - 1) - occupied.get(occupied.size() - 1) - k, k);
    return total;
}
```

**cpp**

```cpp
int countFit(int usableLength, int k) {
    if (usableLength <= 0) return 0;
    return (usableLength - 1) / (k + 1) + 1;
}

int solve(int n, int k, string s) {
    vector<int> occupied;
    for (int i = 0; i < n; i++) if (s[i] == '1') occupied.push_back(i);

    if (occupied.empty()) return countFit(n, k);

    int total = countFit(occupied[0] - k, k);

    for (int i = 0; i + 1 < (int)occupied.size(); i++) {
        int gap = occupied[i + 1] - occupied[i] - 1;
        total += countFit(gap - 2 * k, k);
    }

    total += countFit((n - 1) - occupied.back() - k, k);
    return total;
}
```

---

## Further Optimization (If Possible)

Since the row is scanned only once to identify occupied tables, and each resulting stretch is processed in constant time, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every table must be examined at least once to determine whether it is occupied, so no approach can do better than 1 full pass over the row.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every combination of empty tables) | Exponential in the number of empty tables | O(number of tables) | Correct only on tiny rows, utterly infeasible otherwise. |
| Independent stretch counting | O(number of tables) | O(number of occupied tables), for storing their positions | The expected and correct approach, solving each stretch with a direct formula. |

---

## Key Takeaways

The core idea is that a global spacing constraint, once its fixed points are identified, decomposes cleanly into independent local segments, each solvable with a simple formula that accounts only for its own specific boundary conditions.

### Common Mistakes

- Subtracting the required distance from a stretch's length only once when it is actually bounded by occupied tables on both sides.
- Forgetting that a stretch bounded by the row's own edge only loses usable room from the 1 side facing an occupied table.
- Using an off by 1 error in the spacing formula, undercounting or overcounting how many new seats fit within a usable range.
- Forgetting to handle the case where the entire row starts out completely empty, with no occupied tables at all.

### Edge Cases

| Case | Detail |
|---|---|
| An entirely empty row | Correctly treated as 1 single open stretch spanning the whole row, with no boundary restrictions. |
| A minimum distance of exactly 1 | Correctly allows new seats to be placed at every other table within a stretch. |
| A stretch too short to fit even 1 new seat | Correctly results in a contribution of 0 from that stretch, without affecting any other stretch. |
| Every table already occupied | Correctly results in an answer of 0, since no empty tables remain to seat anyone new. |

### Interview Tips

This problem rewards recognizing that fixed points within a sequence, here the already occupied tables, naturally decompose a global constraint into independent, separately solvable pieces. Clearly explaining why a stretch's usable room depends on exactly how many of its boundaries face a fixed point demonstrates a solid grasp of this decomposition strategy.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the required minimum distance could differ for each individual person, think about how the simple per stretch formula would need to be replaced with a more careful per person placement strategy.  
>   
> If they say what if you also needed to report the actual new seating positions, not just their count, think about how the same greedy spacing within each stretch already identifies them directly.  
>   
> If they say can you answer this efficiently after the arrangement changes with new updates, think about which specific stretch would need to be recomputed after each individual change.

### Interview Follow up Questions

- How would you also report the actual positions where new people should be seated, not just their count?
- How would this approach change if the required minimum distance could vary from person to person?
- What would change if you needed to answer this efficiently after the arrangement is updated with new occupied tables over time?
- How would you adapt this approach if tables were arranged in a circle instead of a straight row?

### Pattern Connections

- Gap based greedy counting, a recurring technique whenever fixed points in a sequence split a global constraint into independent local segments.
- Spacing formulas within a bounded range, a common building block across many scheduling and placement problems.
- Decomposing a global constraint using fixed anchors, a widely applicable strategy whenever unchanging elements naturally partition a larger structure.

> **Complexity Summary**
> 
> The independent stretch counting approach runs in O(number of tables) time, using O(number of occupied tables) space for storing their positions.

---

## Final Summary

- Pattern: gap based greedy counting using fixed points to split a global constraint.
- Core Idea: every stretch of empty tables between or beside occupied ones can be filled independently, using a formula based on its own boundaries.
- Time: O(number of tables), from 1 scan identifying occupied positions.
- Space: O(number of occupied tables), for storing their positions.
- Most Important Observation: a stretch's usable room depends on exactly how many of its 2 sides face an occupied table.
- Interview Difficulty: beginner, a clean introduction to decomposing a global constraint into independent local pieces.
- One line memory trick: subtract the required distance once per occupied neighbor a stretch actually has, then apply the spacing formula.

---

# Practice in the code editor

## Problem

Polycarp and his friends want to visit a new restaurant. The restaurant has n tables arranged along a straight line and numbered from 1 to n from left to right. People are already sitting at some tables.

The state of the restaurant is described by a string s of length n consisting of the characters 1 (the table is occupied) and 0 (the table is empty).

The restaurant rules forbid people to sit at a distance of k or less from each other. That is, if a person sits at table i, then all tables from i - k to i + k, except table i itself, must be free. In other words, the absolute difference between the numbers of any two occupied tables must be strictly greater than k.

It is guaranteed that the given string already satisfies this rule.

Find the maximum number of free tables that can be newly occupied so that the rule is still satisfied. In other words, find the maximum number of characters 0 that can be replaced by 1 so that the resulting string still satisfies the rule.

Input format: The first line contains an integer t, the number of test cases. The first line of each test case contains two integers n and k. The second line contains the string s of length n.

Output format: For each test case print one line with a single integer, the maximum number of additional tables that can be occupied.

## Examples

**Example 1**

```
Input:  t = 1
n = 6, k = 1, s = "100010"
Output: 1
```

Tables 1 and 5 are occupied. Table 3 is at distance 2 from both of them, which is more than k = 1, so it can be occupied. After that every free table is at distance 1 from an occupied one, so the answer is 1.
**Example 2**

```
Input:  t = 1
n = 5, k = 1, s = "00000"
Output: 3
```

All tables are free. Occupying tables 1, 3 and 5 keeps every pair more than 1 apart, and 4 tables cannot be occupied, so the answer is 3.
**Example 3**

```
Input:  t = 1
n = 6, k = 2, s = "100010"
Output: 0
```

Tables 1 and 5 are occupied. Every free table (2, 3, 4 and 6) is within distance 2 of one of them, so no new table can be occupied and the answer is 0.

## Constraints

- `1 <= t <= 10^4`
- `1 <= k <= n <= 2 * 10^5`
- `s consists of the characters 0 and 1`
- `The given string satisfies the rule: any two 1s are more than k apart`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

The occupied tables split the row into independent stretches of empty tables.

</details>

<details><summary>Hint 2</summary>

A stretch bounded by occupied tables on both sides loses usable room from both ends.

</details>

<details><summary>Hint 3</summary>

Sum the new seats fitting in each stretch's own usable room, using the required spacing.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    string s;
    cin >> s;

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
        int n = sc.nextInt(), k = sc.nextInt();
        String s = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    s = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = lines[0].split(' ').map(Number);
const s = lines[1];

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1
6 1
100010
```

Expected output:

```
1
```

