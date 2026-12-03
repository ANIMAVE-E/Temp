# Young Explorers

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: greedy, sorting, dp · Category: Binary Search

> Find the maximum number of groups that can be formed from explorers with inexperience requirements, using a sort and greedy group-closing sweep.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1355b-young-explorers  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1355b-young-explorers

## Problem Statement

There are n young explorers, and the i-th explorer has an inexperience value e[i]. An explorer with inexperience e can only join a group that has e or more people in it. Not every explorer needs to join a group, some may stay behind. Find the maximum number of groups that can be formed.

![Every explorer needs their group to be at least as large as their own inexperience value.](../images/cf-1355b-young-explorers/1786230101246-902561357.png)

*Every explorer needs their group to be at least as large as their own inexperience value.*

| Field | Detail |
|---|---|
| Problem Summary | Split some or all of n explorers into the maximum number of groups, where every member of a group requires the group to have at least as many people as their own inexperience value. |
| Input | Several test cases, each an integer n followed by n inexperience values. |
| Output | For each test case, the maximum number of groups that can be formed. |
| Constraints | n is up to 200000 per test case, and every inexperience value is between 1 and n. |
| Requirements | Leaving explorers out of any group is allowed, and groups do not need to be equal in size. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sort and greedily close groups as soon as they become valid. |
| Difficulty | Beginner |
| Tags | Greedy, Sorting, DP |
| Interview Focus | Recognizing that sorting by inexperience and closing a group the instant it satisfies its most demanding member is always at least as good as waiting longer. |

---

## Understand the Problem

A group is valid only if its size is at least as large as the largest inexperience value among its members, since every member individually demands a group of at least their own size. To form as many groups as possible, we want to use as few explorers as possible per group, which means grouping people with small inexperience values together whenever we can.

> **A Simple Way to Picture This**
> 
> Picture explorers lining up from least to most nervous. The least nervous explorers are happy to join a group as soon as it has just one or two people. Once a small group of the least nervous people is big enough to satisfy all of them, send that group off immediately, then start building the next group from whoever is left.

---

## Understand with Examples

### Example: e = 1 1 1

Sorting gives 1, 1, 1. The first explorer needs a group of size 1, and a group of exactly 1 person already satisfies them, so that group closes immediately. The same happens for the second and third explorers. Three groups are formed, one person each, giving 3.

![Each explorer here is satisfied by a group of size 1, so every explorer closes their own group immediately.](../images/cf-1355b-young-explorers/1786230103059-829344857.png)

*Each explorer here is satisfied by a group of size 1, so every explorer closes their own group immediately.*

### Example: e = 2 3 1 2 2

Sorting gives 1, 2, 2, 2, 3. Starting a new group, the first explorer needs size 1, and the group already has 1 person, so it closes immediately as a group of just that one explorer. Starting a new group, the next explorer needs size 2, but the group only has 1 person so far, not enough. Adding the next explorer, the group now has 2 people, which satisfies both of them since both need size 2, so this group of two closes. The remaining two explorers, needing sizes 2 and 3, are combined into one group of size 2, but the explorer needing 3 is left unsatisfied, so no more valid groups can close. In total, 2 groups are formed, matching the given answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: sorting the explorers by inexperience means that whenever a group is being built by adding explorers in sorted order, the group's biggest requirement so far is always the inexperience value of the explorer just added.  
>   
> Observation 2: a group can close the very instant its current size reaches the inexperience value of the most recently added explorer, since every earlier member in the group has an inexperience value no larger than that.  
>   
> Observation 3: closing a group as early as possible always leaves the maximum number of remaining explorers available to form future groups, so there is never a benefit to waiting longer than necessary before closing a group.  
>   
> Observation 4: this greedy closing rule can be simulated with a single running counter, reset to zero every time a group closes.

![Closing each group the instant it becomes valid leaves the most explorers behind for future groups.](../images/cf-1355b-young-explorers/1786230104579-85575091.png)

*Closing each group the instant it becomes valid leaves the most explorers behind for future groups.*

This means the whole problem reduces to sorting once, then walking through the sorted list while tracking a running group size, closing a group whenever the running size reaches the current explorer's requirement.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible way of splitting a chosen subset of explorers into groups, checking which valid grouping produces the most groups.

### Step by step algorithm

- Consider every possible way of assigning each explorer to a group label, or to being left out entirely.
- For each assignment, check that every formed group has a size at least as large as every member's inexperience value.
- Count the number of valid, non-empty groups formed by that assignment.
- Keep track of the best count found across every possible assignment.

![Testing every possible way of splitting explorers into groups eventually finds the best grouping, but at enormous cost.](../images/cf-1355b-young-explorers/1786230106220-270573481.png)

*Testing every possible way of splitting explorers into groups eventually finds the best grouping, but at enormous cost.*

**python**

```python
from itertools import product


def brute_force(e):
    n = len(e)
    best = 0
    for assignment in product(range(-1, n), repeat=n):
        groups = {}
        for idx, lab in enumerate(assignment):
            if lab != -1:
                groups.setdefault(lab, []).append(e[idx])
        valid = True
        count = 0
        for members in groups.values():
            if len(members) < max(members):
                valid = False
                break
            count += 1
        if valid:
            best = max(best, count)
    return best
```

**java**

```java
static int bruteForce(int[] e) {
    int n = e.length;
    int best = 0;
    int[] assignment = new int[n];
    best = tryAll(e, assignment, 0, n, best);
    return best;
}

static int tryAll(int[] e, int[] assignment, int pos, int n, int best) {
    if (pos == n) {
        Map<Integer, List<Integer>> groups = new HashMap<>();
        for (int i = 0; i < n; i++) {
            if (assignment[i] != -1) groups.computeIfAbsent(assignment[i], k -> new ArrayList<>()).add(e[i]);
        }
        int count = 0;
        for (List<Integer> members : groups.values()) {
            int mx = Collections.max(members);
            if (members.size() < mx) return best;
            count++;
        }
        return Math.max(best, count);
    }
    for (int lab = -1; lab < n; lab++) {
        assignment[pos] = lab;
        best = tryAll(e, assignment, pos + 1, n, best);
    }
    return best;
}
```

**cpp**

```cpp
int tryAll(vector<int>& e, vector<int>& assignment, int pos, int n, int best) {
    if (pos == n) {
        map<int, vector<int>> groups;
        for (int i = 0; i < n; i++) if (assignment[i] != -1) groups[assignment[i]].push_back(e[i]);
        int count = 0;
        for (auto& [lab, members] : groups) {
            int mx = *max_element(members.begin(), members.end());
            if ((int)members.size() < mx) return best;
            count++;
        }
        return max(best, count);
    }
    for (int lab = -1; lab < n; lab++) {
        assignment[pos] = lab;
        best = tryAll(e, assignment, pos + 1, n, best);
    }
    return best;
}

int bruteForce(vector<int>& e) {
    int n = e.size();
    vector<int> assignment(n);
    return tryAll(e, assignment, 0, n, 0);
}
```

### Why the code is written this way

- Every explorer is independently assigned to a group label or excluded entirely, covering every conceivable grouping.
- A grouping is only counted if every formed group satisfies every one of its members.
- The best count seen across every assignment is kept as the final answer.

---

## Analyze the Brute Force

This method is correct, since it considers literally every possible way of grouping the explorers. But the number of possible assignments grows explosively with n, since each of the n explorers independently has up to n plus one choices, making this completely impractical beyond tiny inputs.

> **Time and Space Complexity**
> 
> Time: O(n raised to the n), completely infeasible for anything beyond a handful of explorers.  
> Space: O(n) for the recursion and grouping structures.

The brute force wastes enormous effort exploring groupings that could never be optimal, such as placing explorers with very different inexperience values together unnecessarily. Sorting first and greedily closing groups avoids this waste entirely.

---

## Optimize the Solution

Sort the explorers by inexperience first, then walk through them while building up one group at a time, closing that group the instant its size reaches the current explorer's requirement.

- Sort all n inexperience values in increasing order.
- Keep a running counter for the size of the group currently being built, starting at zero.
- Walk through the sorted values one at a time, adding one to the running counter for each explorer considered.
- Whenever the running counter reaches or exceeds the current explorer's inexperience value, close the group, increase the group count, and reset the running counter to zero.

---

## Optimized Solution

### Dry run for 2 3 1 2 2

Sorting gives 1, 2, 2, 2, 3. Starting with a running counter of zero, the first explorer needs 1, the counter becomes 1, which meets the requirement, so a group closes and the counter resets to zero. The next explorer needs 2, the counter becomes 1, not enough yet. The next explorer also needs 2, the counter becomes 2, which meets the requirement, so a second group closes and the counter resets. The next explorer needs 2, the counter becomes 1, not enough. The last explorer needs 3, the counter becomes 2, still not enough, and no more explorers remain. Two groups closed in total, matching the expected answer of 2.

### Why This Works

Because the values are processed in increasing order, every explorer already inside the current group has an inexperience value no larger than the one just added, so the group is valid the moment its size reaches that latest explorer's requirement. Closing at that exact moment uses the fewest possible explorers to satisfy the group, which leaves the maximum number of remaining explorers free to form further groups, so no other strategy can ever do strictly better.

![A running counter reset after every closed group replaces the need to search through groupings.](../images/cf-1355b-young-explorers/1786230107712-766715657.png)

*A running counter reset after every closed group replaces the need to search through groupings.*

### Code walkthrough

**python**

```python
def solve(e):
    e = sorted(e)
    groups = 0
    current = 0
    for value in e:
        current += 1
        if current >= value:
            groups += 1
            current = 0
    return groups
```

**java**

```java
static int solve(int[] e) {
    int[] sorted = e.clone();
    Arrays.sort(sorted);
    int groups = 0, current = 0;
    for (int value : sorted) {
        current++;
        if (current >= value) {
            groups++;
            current = 0;
        }
    }
    return groups;
}
```

**cpp**

```cpp
int solve(vector<int> e) {
    sort(e.begin(), e.end());
    int groups = 0, current = 0;
    for (int value : e) {
        current++;
        if (current >= value) {
            groups++;
            current = 0;
        }
    }
    return groups;
}
```

---

## Further Optimization (If Possible)

The optimized method already sorts once and then makes a single linear pass, which is already the fastest possible approach, since the values must be sorted before the greedy rule can be applied correctly.

> **Why There Is Only One Real Rule Here**
> 
> Once sorted, the entire problem reduces to a single running counter and a single comparison per explorer. There is no further work to remove.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every grouping) | O(n raised to the n) | O(n) | Correct only for tiny inputs, hopelessly slow otherwise. |
| Optimized (sort and greedily close groups) | O(n log n) | O(1) extra beyond the sorted array | The expected answer, dominated entirely by the initial sort. |

---

## Key Takeaways

The core idea is that sorting by inexperience and closing each group the instant it becomes valid always uses the fewest explorers necessary, leaving the maximum number of explorers available for future groups.

### Common Mistakes

- Forgetting to sort before applying the greedy rule, which breaks the argument that the group's latest member has the largest requirement so far.
- Closing a group too early, before the running counter actually reaches the current explorer's requirement.
- Forgetting to reset the running counter to zero after a group closes.
- Assuming every explorer must belong to some group, when leaving explorers out is explicitly allowed and often required.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | If the single explorer has inexperience 1, one group of size 1 forms, otherwise 0 groups form. |
| Every explorer has inexperience 1 | Every explorer forms their own group of size 1, giving n groups. |
| Every explorer has inexperience n | Only one group can ever form, using all n explorers together. |
| Leftover explorers at the end | Any explorers who never let the running counter reach their requirement are simply left out, which is allowed. |

### Interview Tips

This problem is a clean example of a greedy exchange argument, closing groups as early as possible never loses compared to waiting longer. Explaining why sorting first is essential, since it guarantees the group's requirement grows in step with its size, demonstrates a solid grasp of why the greedy approach is provably optimal.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you also needed to output which explorers are in each group, think about tracking indices alongside values during the sorted pass instead of just counts.  
>   
> If they say what if groups had a maximum size limit as well as a minimum, think about how the greedy closing rule would need an upper bound check too.  
>   
> If they say can you solve this without fully sorting, think about whether counting sort could apply, since inexperience values are bounded by n.

### Interview Follow up Questions

- How would you also report which explorers belong to each formed group?
- What changes if each group also had a maximum allowed size?
- Could you use counting sort instead of comparison sort here, given the values are bounded by n?
- How would the answer change if explorers could be reused across multiple expeditions?

### Pattern Connections

- Greedy grouping problems, where sorting first exposes the correct order to make locally optimal choices.
- Interval or threshold closing problems, where an accumulating counter is reset every time a condition is satisfied.
- Any problem where using the fewest resources to satisfy a requirement leaves the most resources available for future requirements.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting, and O(1) extra space beyond storing the sorted array.

---

## Final Summary

- Pattern: sort and greedily close groups as soon as they become valid.
- Core Idea: sorting by inexperience lets each group close the instant its size reaches its most recent member's requirement, always using the fewest explorers needed.
- Time: O(n log n) for the optimized method. O(n raised to the n) for the brute force.
- Space: O(1) extra for the optimized method beyond the sorted array, O(n) for the brute force.
- Most Important Observation: closing a group as early as possible never loses compared to waiting, since it leaves the most explorers behind for later groups.
- Interview Difficulty: easy, a textbook greedy exchange argument built on top of sorting.
- One line memory trick: sort, count up, and close a group the moment it satisfies its neediest member.

---

# Practice in the code editor

## Problem

Young wilderness explorers set off on their first expedition led by senior explorer Russell. The explorers went into a forest, set up a camp and decided to split into groups to explore as many interesting locations as possible.

Most of the young explorers are inexperienced, and sending them alone would be a mistake. Russell measured the inexperience of each of the N explorers: the i-th explorer has inexperience e_i. An explorer with inexperience e can only join a group of e or more people.

Russell needs to figure out the maximum number of groups he can organize. It is not necessary to include every explorer in one of the groups: some can stay in the camp. Every explorer belongs to at most one group.

Input format: the first line contains an integer T, the number of test cases. Each test case takes two lines: the first contains N, and the second contains N integers e_1, e_2, ..., e_N separated by spaces.

Output format: for each test case print one line with the maximum number of groups.

## Examples

**Example 1**

```
Input:  T = 2, e = [[1,1,1], [2,3,1,2,2]]
Output: 3
2
```

Test 1: every explorer can go alone, so there are 3 groups. Test 2: form {1} as one group and {2, 2} as another; the explorers with 2 and 3 left over can stay in the camp, so 2 groups.
**Example 2**

```
Input:  T = 1, e = [[1,1,2,2,3,3]]
Output: 3
```

Form {1}, {1} and {2, 2}. The two explorers with inexperience 3 would need a group of at least 3 people, so it is best to leave them in the camp: 3 groups.
**Example 3**

```
Input:  T = 1, e = [[4,4,4,4]]
Output: 1
```

All four explorers must be in a group of at least 4 people, so exactly one group of 4 can be formed.

## Constraints

- `1 <= T <= 2 * 10^5`
- `1 <= N <= 2 * 10^5`
- `1 <= e_i <= N`
- `The sum of N over all test cases does not exceed 3 * 10^5`

## Hints

<details><summary>Hint 1</summary>

A group is valid only if its size is at least as large as every member's inexperience value.

</details>

<details><summary>Hint 2</summary>

Sort the explorers by inexperience so the group's requirement grows in step with its size.

</details>

<details><summary>Hint 3</summary>

Close a group the instant its running size reaches the most recently added explorer's requirement, then reset and continue.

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
        vector<int> e(n);
        for (auto &x : e) cin >> x;

        // Write your solution here.
        // Sort, then sweep with a running counter, closing a group whenever it's satisfied.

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
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            int n = Integer.parseInt(sc.nextLine().trim());
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int[] e = new int[n];
            for (int i = 0; i < n; i++) e[i] = Integer.parseInt(st.nextToken());

            // Write your solution here.
            // Sort, then sweep with a running counter, closing a group whenever it's satisfied.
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
        e = list(map(int, input().split()))

        # Write your solution here.
        # Sort, then sweep with a running counter, closing a group whenever it's satisfied.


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
  const e = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Sort, then sweep with a running counter, closing a group whenever it's satisfied.
}

```

## Sample test cases

**Test 1**

Input:

```
2
3
1 1 1
5
2 3 1 2 2
```

Expected output:

```
3
2
```

