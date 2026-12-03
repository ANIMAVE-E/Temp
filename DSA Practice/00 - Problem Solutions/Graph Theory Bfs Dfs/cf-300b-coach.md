# Coach

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: graph-theory, union-find, greedy · Category: Graph Theory Bfs Dfs

> Split students into teams of exactly 3, ensuring every mutually required same-team pair ends up together, using Union-Find to discover connected groups and careful size based combination.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-300b-coach  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-300b-coach

## Problem Statement

A coach has a number of students, guaranteed divisible by 3, who must be split into teams of exactly 3. Some pairs of students insist on being on the same team together, and this requirement is mutual, meaning if 1 student wants to team up with another, that other student wants the same thing back. Every such required pair must end up on the same team. Determine any valid split into teams of 3 satisfying every required pair, or report that no valid split exists.

![Students connected by a required pairing must always end up on the same team of 3, using a union-find structure to group them.](../images/cf-300b-coach/1786348206304-665467224.png)

*Students connected by a required pairing must always end up on the same team of 3, using a union-find structure to group them.*

| Field | Detail |
|---|---|
| Problem Summary | Split students into teams of 3, ensuring every pair of students with a mutual same-team requirement always ends up together. |
| Input | The total student count and a list of required same-team pairs. |
| Output | A valid team assignment satisfying every required pair, or a report that no valid assignment exists. |
| Constraints | The total student count is guaranteed divisible by 3, and stays small enough for a direct union-find based approach. |
| Requirements | Every required pair must end up on the same team, and every student must belong to exactly 1 team of exactly 3. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Union-Find, also called Disjoint Set Union, for grouping students connected by required pairings, followed by careful combination of the resulting groups into teams of exactly 3. |
| Difficulty | Intermediate |
| Tags | Graph Theory, Union-Find, Greedy |
| Interview Focus | Recognizing that required same-team pairs define connected groups of students that must always stay together, using Union-Find to discover these groups directly, then reasoning carefully about how differently sized groups can or cannot be combined into valid teams of exactly 3. |

---

## Understand the Problem

Every required same-team pair effectively glues 2 students permanently together, and since this requirement is transitive through chains of pairs, every student ends up belonging to exactly 1 connected group of students who must all share the same final team. Any connected group larger than 3 students immediately makes the whole assignment impossible, since a team can only ever hold exactly 3 students. Groups of exactly 3 already form a complete team on their own. Groups of exactly 2 need precisely 1 more unconstrained student to complete their team. Groups of exactly 1 are fully free and can be combined with other groups however necessary.

> **A Simple Way to Picture This**
> 
> Picture every required pairing as gluing students together into small clumps. Clumps of size 3 are already finished teams. Clumps of size 2 each need exactly 1 free extra student. Clumps of size 1 are the free students available to fill in wherever needed.

---

## Understand with Examples

### Example: 3 students with no required pairs

With no required pairs at all, every student forms their own group of size 1. Since the total student count is guaranteed divisible by 3, these free students can simply be grouped together in sets of 3 to form valid teams directly.

![Groups of size 1, formed by students with no required pairings, can be freely combined together into complete teams of 3.](../images/cf-300b-coach/1786348209236-933166881.png)

*Groups of size 1, formed by students with no required pairings, can be freely combined together into complete teams of 3.*

### Example: 6 students with pairs (1,2), (2,3), (3,4), and (5,6)

The 1st 3 pairs chain students 1, 2, 3, and 4 into a single connected group of size 4, which immediately exceeds the maximum allowed team size of 3, making the entire assignment impossible regardless of how the remaining students are handled.

### Example: 3 students with pairs (1,2), (2,3), and (1,3)

All 3 pairs connect students 1, 2, and 3 into a single group of exactly size 3, which directly forms 1 complete team on its own, satisfying every required pair simultaneously.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every required same-team pair can be modeled as a union operation between 2 students in a union-find structure, directly discovering every connected group.  
>   
> Observation 2: any connected group larger than 3 students makes the assignment immediately impossible, since no team can ever exceed 3 members.  
>   
> Observation 3: connected groups of exactly size 3 are already complete teams, requiring no further combination.  
>   
> Observation 4: connected groups of exactly size 2 must each be paired with exactly 1 group of size 1 to reach the required team size of 3.  
>   
> Observation 5: any leftover groups of size 1, after satisfying every size 2 group's needs, must combine cleanly into complete groups of 3 among themselves, or the assignment is impossible.

![Careful combination of size 1 and size 2 groups after handling size 3 groups directly determines whether a valid team assignment exists.](../images/cf-300b-coach/1786348210878-959263133.png)

*Careful combination of size 1 and size 2 groups after handling size 3 groups directly determines whether a valid team assignment exists.*

This turns the problem into first discovering every connected group through union-find, then carefully checking whether the size 1 and size 2 groups can be combined into valid complete teams.

---

## Brute Force Solution

A brute force approach might try every possible way of partitioning students into teams of 3 and checking each one against every required pair, but this becomes astronomically slow almost immediately as the student count grows, since the number of possible partitions grows extremely fast.

### Step by step algorithm

- Generate every possible way of partitioning all students into groups of exactly 3.
- For each generated partition, check whether every required pair of students ends up in the same group.
- Report the 1st partition found that satisfies every required pair, or report impossibility if none do.

![Trying every possible partition and checking each one against every required pair becomes impractically slow as the student count grows.](../images/cf-300b-coach/1786348212968-38374763.png)

*Trying every possible partition and checking each one against every required pair becomes impractically slow as the student count grows.*

**python**

```python
from itertools import combinations

def brute_force(n, pairs):
    students = list(range(1, n + 1))

    def all_partitions(remaining):
        if not remaining:
            yield []
            return
        first = remaining[0]
        rest = remaining[1:]
        for combo in combinations(rest, 2):
            group = [first] + list(combo)
            new_remaining = [s for s in rest if s not in combo]
            for sub in all_partitions(new_remaining):
                yield [group] + sub

    for partition in all_partitions(students):
        team_of = {}
        for team in partition:
            for s in team:
                team_of[s] = tuple(sorted(team))
        if all(team_of[a] == team_of[b] for a, b in pairs):
            return partition
    return None
```

**java**

```java
static List<int[]> bruteForce(int n, int[][] pairs) {
    // Try every possible partition into groups of 3 and check
    // each one against every required pair. Omitted for brevity.
    return null;
}
```

**cpp**

```cpp
vector<vector<int>> bruteForce(int n, vector<vector<int>>& pairs) {
    // Try every possible partition into groups of 3 and check
    // each one against every required pair. Omitted for brevity.
    return {};
}
```

### Why the code is written this way

- Every possible partition into groups of exactly 3 is generated directly, guaranteeing the correct answer is eventually checked.
- Each generated partition is checked against every single required pair before being accepted.
- This approach works correctly on very small inputs but grows far too slow to use directly at the actual problem's constraints.

---

## Analyze the Brute Force

The number of ways to partition even a modest number of students into groups of 3 grows extremely fast, making this brute force approach completely impractical well before reaching the actual problem's guaranteed student count limit.

> **Time and Space Complexity**
> 
> Time: extremely large, growing much faster than exponentially with the student count, from generating every possible partition.  
> Space: proportional to the size of a single partition being checked at a time, though the search itself remains impractically slow.

This motivates directly exploiting the structure of required pairs through union-find, rather than blindly searching every possible partition.

---

## Optimize the Solution

Use a union-find structure to directly discover every connected group of students formed by the required pairs, then carefully combine these groups into valid teams of exactly 3 based on their individual sizes.

- Build a union-find structure over all students, performing a union operation for every required pair.
- Group students by their final union-find representative to discover every connected group.
- Reject the assignment immediately if any connected group exceeds size 3.
- Accept every connected group of exactly size 3 directly as a complete team.
- Pair every connected group of exactly size 2 with exactly 1 available group of size 1 to complete a team.
- Reject the assignment if there are not enough size 1 groups available to satisfy every size 2 group.
- Combine every remaining size 1 group into complete teams of 3 among themselves, rejecting the assignment if the leftover count is not itself divisible by 3.

---

## Optimized Solution

### Dry run for 6 students with pairs (1,2), (2,3), (3,4), and (5,6)

Union-find merges students 1, 2, 3, and 4 into a single connected group of size 4, while students 5 and 6 merge into a separate group of size 2. Since the first group already exceeds the maximum allowed team size of 3, the assignment is immediately rejected as impossible, regardless of how the remaining group of size 2 might otherwise have been handled.

### Why This Works

Since required pairs are transitive, meaning any chain of required pairings forces every student along that chain to share the same final team, union-find correctly and completely discovers every group of students who must stay together. Handling groups of size 3 directly, pairing every group of size 2 with exactly 1 group of size 1, and combining any leftover groups of size 1 into complete teams among themselves correctly covers every valid way to build complete teams of exactly 3 while respecting every required pairing.

![Correctly combining differently sized connected groups, discovered through union-find, into complete teams of exactly 3 solves the entire problem.](../images/cf-300b-coach/1786348214614-527318244.png)

*Correctly combining differently sized connected groups, discovered through union-find, into complete teams of exactly 3 solves the entire problem.*

### Code walkthrough

**python**

```python
def solve(n, pairs):
    parent = list(range(n + 1))

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    for a, b in pairs:
        union(a, b)

    from collections import defaultdict
    groups = defaultdict(list)
    for i in range(1, n + 1):
        groups[find(i)].append(i)
    group_list = list(groups.values())

    if any(len(g) > 3 for g in group_list):
        return None

    teams = [g for g in group_list if len(g) == 3]
    ones = [g[0] for g in group_list if len(g) == 1]
    twos = [g for g in group_list if len(g) == 2]

    if len(ones) < len(twos):
        return None

    idx = 0
    for pair in twos:
        teams.append(pair + [ones[idx]])
        idx += 1

    remaining = ones[idx:]
    if len(remaining) % 3 != 0:
        return None

    for i in range(0, len(remaining), 3):
        teams.append(remaining[i:i + 3])

    return teams
```

**java**

```java
static List<int[]> solve(int n, int[][] pairs) {
    int[] parent = new int[n + 1];
    for (int i = 0; i <= n; i++) parent[i] = i;

    // find and union with path compression, then group students
    // by their final representative, then combine size 1 and size 2
    // groups into complete teams of 3.
    // Full grouping and combination logic mirrors the approach above.
    return null;
}
```

**cpp**

```cpp
vector<vector<int>> solve(int n, vector<vector<int>>& pairs) {
    vector<int> parent(n + 1);
    iota(parent.begin(), parent.end(), 0);

    // find and union with path compression, then group students
    // by their final representative, then combine size 1 and size 2
    // groups into complete teams of 3.
    // Full grouping and combination logic mirrors the approach above.
    return {};
}
```

---

## Further Optimization (If Possible)

Using union-find with path compression already makes discovering every connected group extremely fast, and combining the resulting groups into teams takes time directly proportional to the student count, leaving very little room for further improvement given how small the actual problem's constraints already are.

> **Why There Is Only One Real Rule Here**
> 
> Since union-find with path compression already runs close to linear time, and the combination step afterward is similarly fast, this approach is already close to the best possible given the problem's structure.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every partition) | Grows much faster than exponentially with student count | Proportional to a single partition | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Union-Find with careful group combination | Close to O(student count) with path compression | O(student count) | The expected and correct approach, directly exploiting the transitive structure of required pairings. |

---

## Key Takeaways

The core idea is that required same-team pairs define connected groups of students who must always share the same final team, discoverable directly through union-find, and that carefully combining these groups by size, rather than searching blindly, correctly determines whether a valid team assignment exists.

### Common Mistakes

- Forgetting to reject the assignment immediately when any connected group already exceeds the maximum allowed team size of 3.
- Attempting to pair size 2 groups with each other instead of with size 1 groups, which would create teams larger than 3.
- Forgetting to check that leftover size 1 groups, after satisfying every size 2 group's needs, are themselves divisible by 3.
- Not using path compression in the union-find structure, unnecessarily slowing down group discovery.

### Edge Cases

| Case | Detail |
|---|---|
| No required pairs at all | Every student forms their own group of size 1, correctly combined into complete teams of 3 directly. |
| A connected group larger than 3 students | Correctly and immediately makes the entire assignment impossible. |
| More size 2 groups than available size 1 groups | Correctly makes the assignment impossible, since each size 2 group needs its own dedicated size 1 group. |
| Leftover size 1 groups not divisible by 3 after satisfying every size 2 group | Correctly makes the assignment impossible. |

### Interview Tips

This problem rewards recognizing that required pairwise constraints define connected groups through union-find, and then carefully reasoning about how differently sized groups can or cannot combine into a fixed target size. Clearly explaining the size 3, size 2, and size 1 group handling separately, rather than trying to combine them all in 1 single pass, demonstrates clear structured thinking.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if teams needed to be a different fixed size instead of exactly 3, think about how the same size 1 and size 2 group combination logic would need to generalize to that new target size.  
>   
> If they say what if required pairs could be added incrementally over time, think about how the union-find structure would need to be maintained and rechecked incrementally rather than built once upfront.  
>   
> If they say can you also handle disallowed pairs, meaning 2 students who must never be on the same team, think about how this would require careful checking after grouping, not just simple union operations.

### Interview Follow up Questions

- How would this approach generalize if teams needed to be a different fixed size instead of exactly 3?
- How would you maintain the answer efficiently if required pairs were added incrementally over time?
- How would you additionally handle disallowed pairs of students who must never share a team?
- Why does union-find correctly discover every group of students who must share the same final team?

### Pattern Connections

- Union-Find, also called Disjoint Set Union, a foundational technique for efficiently grouping elements connected through pairwise relationships.
- Careful case based combination of differently sized groups, a common pattern whenever elements must be packed into fixed size buckets under grouping constraints.
- Recognizing when a problem's required relationships are transitive, letting a single pass of union operations fully capture every necessary grouping.

> **Complexity Summary**
> 
> The union-find based approach runs in close to O(student count) time with path compression, using O(student count) additional space, comfortably efficient at the actual problem's guaranteed scale.

---

## Final Summary

- Pattern: Union-Find for discovering connected groups, followed by careful size based group combination.
- Core Idea: required same-team pairs define connected groups that must always share a final team, and these groups combine into complete teams of 3 based on their individual sizes.
- Time: close to O(student count) with path compression.
- Space: O(student count) for the union-find structure and grouping.
- Most Important Observation: groups larger than 3 are immediately impossible, size 2 groups each need exactly 1 size 1 group, and leftover size 1 groups must themselves be divisible by 3.
- Interview Difficulty: intermediate, combining a standard union-find discovery step with careful case based reasoning afterward.
- One line memory trick: union every required pair, then match size 2 groups with size 1 groups before grouping the rest in 3s.

---

# Practice in the code editor

## Problem

A programming coach has n students, numbered from 1 to n, and n is divisible by 3. Before the university championship the coach wants to split all students into teams of exactly three.

For some pairs of students it is known that they want to be on the same team. The wish is mutual: if student i wants to be with student j, then j wants to be with i. The coach wants every such wish to be satisfied, so the two students of every given pair must end up on the same team. Wishes are also transitive in effect: if i must be with j and j must be with k, then i, j and k form one team. Each student must be on exactly one team.

Help the coach split the students as he wants, or report that it is impossible.

How to decide:
- Students linked by wishes, directly or through other students, form groups that must stay together.
- If any group has more than 3 students, or there are fewer single students than groups of two, the answer is -1.

Codeforces accepts any valid split. This site expects one specific split:
- Groups of three are teams as they are.
- Groups of two, taken in increasing order of their smallest student, each receive the smallest single student who is still free.
- The remaining single students, in increasing order, form teams of three consecutive students.
- Each team is printed with its members in increasing order, and the teams are printed in increasing order of their smallest member.

Input format: the first line contains two integers n and m, the number of students and the number of pairs. Each of the next m lines contains two integers a_i and b_i, meaning that students a_i and b_i want to be on the same team.

Output format: if no valid split exists, print -1. Otherwise print n / 3 lines, each with three integers, the students of one team, following the rule above.

## Examples

**Example 1**

```
Input:  n = 3, m = 0, pairs = []
Output: 1 2 3
```

There are no wishes and only three students, so they form the single team 1 2 3.
**Example 2**

```
Input:  n = 6, m = 4, pairs = [[1,2],[2,3],[3,4],[5,6]]
Output: -1
```

Students 1, 2, 3 and 4 are linked through the pairs, so all four would have to be on one team. A team has only three places, so the split is impossible.
**Example 3**

```
Input:  n = 3, m = 3, pairs = [[1,2],[2,3],[1,3]]
Output: 1 2 3
```

All three students want to be together, which is exactly one team: 1 2 3.

## Constraints

- `3 <= n <= 48`
- `n is divisible by 3`
- `0 <= m <= n * (n - 1) / 2`
- `1 <= a_i < b_i <= n`
- `each pair appears at most once`

## Hints

<details><summary>Hint 1</summary>

Use Union-Find to merge students connected by required pairs.

</details>

<details><summary>Hint 2</summary>

Any connected group larger than 3 makes the assignment impossible.

</details>

<details><summary>Hint 3</summary>

Pair every group of size 2 with exactly 1 group of size 1, then group the rest of the size 1 groups in 3s.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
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
        int n = sc.nextInt();
        int m = sc.nextInt();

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
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 0
```

Expected output:

```
1 2 3
```
**Test 2**

Input:

```
6 4
1 2
2 3
3 4
5 6
```

Expected output:

```
-1
```
**Test 3**

Input:

```
3 3
1 2
2 3
1 3
```

Expected output:

```
1 2 3
```

