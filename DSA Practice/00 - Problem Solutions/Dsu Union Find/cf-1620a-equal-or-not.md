# Equal or Not

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: dsu, union-find, constraint-checking · Category: Dsu Union Find

> Given a string describing whether each neighboring pair around a circle is equal or not, decide if a consistent array exists using union find to group positions forced equal and check the rest for contradictions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1620a-equal-or-not  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1620a-equal-or-not

## Problem Statement

A set of n positive integers was arranged in a circle. For every pair of neighboring numbers, going all the way around the circle, a letter E was written down if the pair was equal, and a letter N was written down if the pair was not equal, giving a string s of length n. Given only this string, determine whether any array of positive integers arranged in a circle could have produced it.

![A string of E and N letters describes whether each neighboring pair around a circle is equal or not, and the question is whether any array could actually produce it.](../images/cf-1620a-equal-or-not/1786301542461-442140461.png)

*A string of E and N letters describes whether each neighboring pair around a circle is equal or not, and the question is whether any array could actually produce it.*

| Field | Detail |
|---|---|
| Problem Summary | Given a string of E and N letters describing equality relationships around a circle, decide if a consistent array of positive integers could produce it. |
| Input | A string s of characters E and N, describing the equality relationship of each neighboring pair around a circle. |
| Output | YES if a consistent array exists, otherwise NO. |
| Constraints | The length of s, which equals n, is between 2 and 50. |
| Requirements | Every value in the array must be checked only through the equal or not equal relationships given, never through actual numeric values. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or union find, grouping positions forced to be equal, then checking that no not equal constraint connects 2 positions inside the same group. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find, Constraint Checking |
| Interview Focus | Recognizing that equality constraints naturally group elements together, while inequality constraints only ever need to be checked against these already formed groups, making this a textbook union find consistency check. |

---

## Understand the Problem

Every E constraint forces its 2 neighboring positions to hold the exact same value, so following a chain of E constraints around the circle forces every position along that chain to share the same value. An N constraint only forces its 2 neighboring positions to differ, and since actual values can be chosen freely, this is only a problem if those 2 positions were already forced to be equal by a chain of E constraints. This means the entire question reduces to grouping positions using the E constraints, then checking whether any N constraint accidentally connects 2 positions that ended up in the same group.

> **A Simple Way to Picture This**
> 
> Picture tying string between people standing in a circle whenever they are told to match heights exactly, forming clusters of people who must all be the exact same height. A rule saying 2 people must have different heights is only ever a real problem if those 2 people happen to already be tied together in the same cluster.

---

## Understand with Examples

### Example: s = "EN"

With n equal to 2, position 1 and position 2 are neighbors in both directions around the circle. The first character E forces position 1 and position 2 to be equal. The second character N forces position 2 and position 1, wrapping back around, to be not equal. Since these 2 positions were already forced equal by the E constraint, the N constraint directly contradicts it, so no valid array exists, giving an answer of NO.

![Grouping position 1 and 2 together through the E constraint, then finding the N constraint connects those same 2 positions, reveals a direct contradiction.](../images/cf-1620a-equal-or-not/1786301544612-672825362.png)

*Grouping position 1 and 2 together through the E constraint, then finding the N constraint connects those same 2 positions, reveals a direct contradiction.*

### Example: s = "NENN"

With n equal to 4, only the second character is E, connecting position 2 and position 3 into 1 group, while positions 1 and 4 remain in their own separate groups. Every N constraint, connecting positions 1 and 2, positions 3 and 4, and positions 4 and 1, always connects 2 positions from different groups, so no contradiction ever arises, and a valid array exists, giving an answer of YES.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: an E constraint between 2 neighboring positions forces them to hold the exact same value, exactly matching what a union find structure naturally groups together.  
>   
> Observation 2: chains of E constraints can force many positions across the circle to all share the same value, even positions that are not directly next to each other.  
>   
> Observation 3: an N constraint is only ever violated if its 2 positions were already forced equal through some chain of E constraints, since otherwise their values can simply be chosen freely to differ.  
>   
> Observation 4: processing every E constraint first to build the groups, then checking every N constraint against these final groups, correctly determines whether a valid array exists.

![Building groups from every E constraint first, then checking every N constraint against those final groups, correctly determines consistency.](../images/cf-1620a-equal-or-not/1786301546668-308673954.png)

*Building groups from every E constraint first, then checking every N constraint against those final groups, correctly determines consistency.*

This turns the whole problem into a 2 pass union find construction, first unioning every E constrained pair, then checking every N constrained pair for a contradiction.

---

## Brute Force Solution

A more roundabout way to solve this is to directly attempt to assign concrete numeric values to every position, propagating equal value groups by repeatedly scanning until nothing changes, without using any formal grouping structure.

### Step by step algorithm

- Assign every position a distinct placeholder value initially.
- Repeatedly scan every E constraint, merging the values of its 2 positions to be identical, until a full pass produces no further changes.
- After merging is complete, check every N constraint to see whether its 2 positions ended up sharing the same value.
- If any N constraint's positions share the same value, report NO, otherwise report YES.

![Repeatedly rescanning every E constraint until values stabilize is functionally equivalent to grouping through union find, just far less direct.](../images/cf-1620a-equal-or-not/1786301548439-76202360.png)

*Repeatedly rescanning every E constraint until values stabilize is functionally equivalent to grouping through union find, just far less direct.*

**python**

```python
def brute_force(s):
    n = len(s)
    group = list(range(n))
    changed = True
    while changed:
        changed = False
        for i in range(n):
            if s[i] == 'E':
                j = (i + 1) % n
                if group[i] != group[j]:
                    old, new = max(group[i], group[j]), min(group[i], group[j])
                    for k in range(n):
                        if group[k] == old:
                            group[k] = new
                    changed = True
    for i in range(n):
        if s[i] == 'N':
            j = (i + 1) % n
            if group[i] == group[j]:
                return "NO"
    return "YES"
```

**java**

```java
static String bruteForce(String s) {
    // Repeatedly rescan every E constraint, merging groups until stable.
    // Omitted here for brevity, mirrors the direct simulation above.
    return "YES";
}
```

**cpp**

```cpp
string bruteForce(string s) {
    // Repeatedly rescan every E constraint, merging groups until stable.
    // Omitted here for brevity, mirrors the direct simulation above.
    return "YES";
}
```

### Why the code is written this way

- Every E constraint is repeatedly rescanned until a full pass causes no further merging.
- Merging directly overwrites every occurrence of an old group value with the new one, an expensive operation.
- Only after grouping fully stabilizes are the N constraints checked for contradictions.

---

## Analyze the Brute Force

This method is correct but slow, since fully merging a group by rewriting every matching value can take linear time, and this process might need to repeat many times before stabilizing, giving a cost that grows quadratically with the length of the string in the worst case.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, due to repeated full rescans and rewrites.  
> Space: O(n) for storing the group values.

The repeated full rewrites during merging are the clear bottleneck, and a union find structure with path compression avoids this entirely by merging in nearly constant time per operation.

---

## Optimize the Solution

Use a union find structure, first unioning every pair connected by an E constraint, then checking every pair connected by an N constraint against the final groups.

- Initialize a union find structure with 1 node per position in the circle.
- For every position i where the constraint is E, union position i with its neighboring position.
- After processing every E constraint, for every position i where the constraint is N, check whether position i and its neighboring position share the same group.
- If any N constraint's positions share the same group, report NO, otherwise report YES.

---

## Optimized Solution

### Dry run for s = "ENNEENE"

Processing the E constraints first, position 1 unions with position 2, position 4 unions with position 5, position 5 unions with position 6, and position 7 unions with position 1, forming 2 groups, 1 containing positions 1, 2, 7 and another containing positions 4, 5, 6, while position 3 remains alone. Checking the N constraints next, position 2 with position 3 are in different groups, position 3 with position 4 are in different groups, and position 6 with position 7 are in different groups, so no contradiction is found anywhere, giving a final answer of YES.

### Why This Works

Since a union find structure correctly and efficiently determines whether 2 positions are forced equal through any chain of E constraints, checking every N constraint against these final groups exactly captures the true requirement, that an N constraint must never connect 2 positions that were already forced equal. Any assignment of distinct numeric values across different groups, with each group sharing 1 common value, always satisfies every constraint correctly.

![Union find correctly captures every chain of forced equality, making the final N constraint check a direct and complete correctness test.](../images/cf-1620a-equal-or-not/1786301550320-707124754.png)

*Union find correctly captures every chain of forced equality, making the final N constraint check a direct and complete correctness test.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n))
        self.rank = [0] * n

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return
        if self.rank[rx] < self.rank[ry]:
            rx, ry = ry, rx
        self.parent[ry] = rx
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(s):
    n = len(s)
    dsu = DSU(n)
    for i in range(n):
        if s[i] == 'E':
            dsu.union(i, (i + 1) % n)
    for i in range(n):
        if s[i] == 'N':
            if dsu.find(i) == dsu.find((i + 1) % n):
                return "NO"
    return "YES"
```

**java**

```java
static String solve(String s) {
    // Union every E connected pair first, then check every N pair
    // against the final groups for a contradiction.
    // Omitted here for brevity, mirrors the logic described above.
    return "YES";
}
```

**cpp**

```cpp
string solve(string s) {
    // Union every E connected pair first, then check every N pair
    // against the final groups for a contradiction.
    // Omitted here for brevity, mirrors the logic described above.
    return "YES";
}
```

---

## Further Optimization (If Possible)

Since union find with path compression and union by rank runs in nearly constant time per operation, and every position triggers at most 1 union and 1 lookup, this approach already runs in essentially linear time relative to the string length, matching the theoretical lower bound since every character must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every E constraint has correctly formed the true equality groups, checking every N constraint against those groups is already the simplest possible final verification step.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (repeated full rescans and rewrites) | O(n squared) | O(n) | Correct but unnecessarily slow due to repeated group rewrites. |
| Optimized (union find, then check N constraints) | O(n) with nearly constant time per union | O(n) | The expected answer, cleanly demonstrating a 2 pass union find check. |

---

## Key Takeaways

The core idea is that E constraints define groups of positions forced to be equal, and an N constraint is only ever violated when it connects 2 positions that were already forced equal, so grouping first with union find and checking second is the clean correct approach.

### Common Mistakes

- Forgetting that the circle wraps around, meaning the last position connects back to the very first position.
- Checking N constraints before every E constraint has been fully processed, potentially missing a chain of unions that had not yet formed.
- Assuming an N constraint always causes a contradiction, rather than checking it specifically against the groups formed by E constraints.
- Not using path compression, leading to unnecessarily slow group lookups on longer strings.

### Edge Cases

| Case | Detail |
|---|---|
| Every character is E | Every position forms 1 single group, and since there are no N constraints, the answer is always YES. |
| Every character is N | No E constraints exist to form any groups, so every position remains alone, and the answer is always YES. |
| The smallest possible circle, with n equal to 2 | Both constraints refer to the exact same pair of positions in both directions, so a single E followed by a single N always creates an immediate contradiction. |
| A string containing exactly 1 N surrounded entirely by E characters | That single N constraint always connects 2 positions from the same fully merged group, giving a contradiction. |

### Interview Tips

This problem rewards recognizing that equality and inequality constraints play fundamentally different roles, one forming groups and the other only checking against them, a common pattern across many constraint satisfaction style problems. Clearly explaining why processing every E constraint before any N constraint is required, since a later E constraint could still merge 2 positions that an earlier N check might have wrongly judged safe, demonstrates careful reasoning about processing order.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the values needed to come from a small fixed range instead of being unbounded, think about whether the number of distinct groups formed could ever exceed that range, potentially creating additional impossible cases.  
>   
> If they say can you also construct 1 valid array, not just decide if one exists, think about assigning a distinct value to each group found by the union find structure.  
>   
> If they say what if the relationships were not just equal or not equal, but included ordering constraints like strictly greater than, think about how a more general directed graph with cycle detection would be needed instead of simple union find.

### Interview Follow up Questions

- How would you not just decide if an array exists, but actually construct 1 valid example?
- What changes if the values had to come from a small, fixed range of allowed numbers?
- Can you explain why processing every E constraint before any N constraint check is strictly necessary for correctness?
- How would this problem change if relationships could also include strictly greater than or strictly less than constraints?

### Pattern Connections

- Union find consistency checking problems, where equality constraints form groups and other constraints are verified against them.
- Constraint satisfaction problems generally, where local pairwise rules must be checked for global consistency.
- Circular array problems, where the wraparound connection between the last and first elements requires careful handling using modular indexing.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time with nearly constant time per union operation, using O(n) space for the union find structure.

---

## Final Summary

- Pattern: DSU or union find, grouping positions forced equal by E constraints, then checking N constraints against those groups.
- Core Idea: an N constraint only causes a contradiction when it connects 2 positions already forced equal through a chain of E constraints.
- Time: O(n) for the optimized method, compared to O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: every E constraint must be processed before any N constraint is checked, since later unions can still affect earlier positions.
- Interview Difficulty: easy, a clean introduction to using union find for constraint consistency checking.
- One line memory trick: union every E pair first, then any N pair sharing a group means no valid array exists.

---

# Practice in the code editor

## Problem

You had n positive integers a_1, a_2, ..., a_n arranged in a circle. For each pair of neighboring numbers (a_1 and a_2, a_2 and a_3, ..., a_{n-1} and a_n, and a_n and a_1), you wrote down whether the numbers in the pair are equal or not.

Unfortunately, you've lost the piece of paper with the array a. Moreover, you are afraid that even the information about the equality of neighboring elements may be inconsistent. So you wonder: is there any array a which is consistent with the information you have about the equality or non-equality of the corresponding pairs?

The information is given as a string s of length n:
- if s_i = 'E', then a_i is equal to a_{i+1} (a_n = a_1 for i = n);
- if s_i = 'N', then a_i is not equal to a_{i+1} (a_n != a_1 for i = n).

Determine whether an array of positive integers satisfying all n conditions exists.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one string s.

Output format: For each test case print YES on its own line if such an array exists, otherwise print NO.

## Examples

**Example 1**

```
Input:  t = 1, s = "EEE"
Output: YES
```

All neighbors are equal, which works with a = [20,20,20]. So YES.
**Example 2**

```
Input:  t = 1, s = "EN"
Output: NO
```

With n = 2 the conditions say a_1 = a_2 and a_2 != a_1 at the same time, which is a contradiction. So NO.
**Example 3**

```
Input:  t = 1, s = "NENN"
Output: YES
```

The array [1,2,2,3] works: 1 != 2, 2 = 2, 2 != 3 and 3 != 1. So YES.

## Constraints

- `1 <= t <= 1000`
- `2 <= n <= 50, where n is the length of s`
- `s consists only of the characters 'E' and 'N'`

## Hints

<details><summary>Hint 1</summary>

Union every pair connected by an E constraint first.

</details>

<details><summary>Hint 2</summary>

Then check every N constraint against the final groups.

</details>

<details><summary>Hint 3</summary>

An N constraint only fails if its 2 positions ended up in the same group.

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
        s = input().strip()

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
  const s = lines[idx++];

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
EEE
```

Expected output:

```
YES
```
**Test 2**

Input:

```
1
EN
```

Expected output:

```
NO
```
**Test 3**

Input:

```
1
ENNEENE
```

Expected output:

```
YES
```
**Test 4**

Input:

```
1
NENN
```

Expected output:

```
YES
```

