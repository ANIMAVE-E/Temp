# Party

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: trees, dfs-recursion, dynamic-programming · Category: Trees

> Find the minimum number of groups needed so no group contains both a boss and any subordinate, by computing the longest chain of command as a tree depth.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-115a-party  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-115a-party

## Problem Statement

A company has employees, each of whom either has exactly 1 direct boss or has no boss at all. Employees are to be split into groups for a party, such that no single group ever contains both a boss and any of their subordinates, whether that subordinate reports to them directly or through some longer chain of command. Find the minimum number of groups needed.

![No group may ever contain both a boss and any subordinate along their chain of command, and the goal is to minimize the number of groups needed.](../images/cf-115a-party/1786433109536-482445606.png)

*No group may ever contain both a boss and any subordinate along their chain of command, and the goal is to minimize the number of groups needed.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of groups needed so that no group contains both a boss and any of their subordinates. |
| Input | The number of employees, followed by each employee's direct boss, or a marker if they have none. |
| Output | The minimum number of groups needed. |
| Constraints | The company can be large enough that repeatedly walking up every chain of command from scratch for every employee is far too slow. |
| Requirements | The direct boss relationships always form 1 or more separate management trees, never a cycle. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Tree depth computation, recognizing that the minimum number of groups needed equals the longest chain of command found anywhere in the company, computable with a single memoized pass. |
| Difficulty | Beginner |
| Tags | Trees, DFS/Recursion, Dynamic Programming |
| Interview Focus | Recognizing that a hierarchy defined by parent pointers is really a tree, and that a grouping constraint based on ancestor chains reduces directly to computing that tree's depth. |

---

## Understand the Problem

Since no group may ever contain both a boss and any subordinate along their chain of command, every single employee standing along any 1 continuous chain of command must end up in a different group from every other employee on that same chain. This means the number of groups needed is always at least as large as the longest chain of command found anywhere in the company, and assigning each employee a group number equal to their own position along their chain achieves exactly that many groups.

> **A Simple Way to Picture This**
> 
> Picture the company as several separate family trees of command, and imagine coloring each employee by how many steps up leads to the very top of their own tree, employees sharing a color can always safely party together.

---

## Understand with Examples

### Example: 5 employees forming 2 separate trees

With employee 1 having no boss, employee 2 reporting to 1, employee 3 reporting to 2, employee 4 reporting to 1, and employee 5 having no boss, this forms 2 separate management trees. The longest chain of command is employee 1 to employee 2 to employee 3, a chain of length 3, so 3 groups are needed, the minimum possible.

![The longest chain of command found anywhere in the company, counting every employee along it, determines the minimum number of groups needed.](../images/cf-115a-party/1786433111726-508914526.png)

*The longest chain of command found anywhere in the company, counting every employee along it, determines the minimum number of groups needed.*

### Example: why shorter chains do not matter

Even though employee 4 and employee 5 each belong to much shorter chains, this does not reduce the total number of groups needed, since the single longest chain elsewhere in the company already forces that many groups to exist regardless of how short any other chain happens to be.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the direct boss relationships form 1 or more separate trees, since every employee has at most 1 direct boss and no cycles are possible.  
>   
> Observation 2: every employee along a single chain of command must occupy a distinct group from every other employee on that same chain.  
>   
> Observation 3: an employee's own position along their chain is exactly 1 more than their direct boss's position, and an employee with no boss starts their own chain at position 1.  
>   
> Observation 4: computing every employee's chain position once, reusing their boss's already computed position instead of reclimbing from scratch, avoids repeating the same work many times over.  
>   
> Observation 5: the minimum number of groups needed is exactly the largest chain position found across every employee in the company.

![Reusing each employee's boss's already computed chain position, rather than reclimbing from scratch, is what makes this efficient.](../images/cf-115a-party/1786433113565-770483327.png)

*Reusing each employee's boss's already computed chain position, rather than reclimbing from scratch, is what makes this efficient.*

This turns the problem into 1 pass computing every employee's chain position, followed by taking the largest one found.

---

## Brute Force Solution

A brute force approach might, for every employee, walk upward through their entire chain of bosses 1 step at a time, counting how many employees appear along that chain, and track the largest count found.

### Step by step algorithm

- For each employee, start a running count at 1, representing themself.
- Walk upward from that employee through their direct boss, then their boss's boss, and so on.
- Increase the running count by 1 for every boss encountered along this walk.
- Stop once an employee with no boss is reached, and compare this final count against the largest found so far.
- Report the largest count found across every employee.

![Walking upward from scratch for every single employee repeats the same climbing work that reusing previously computed chain positions would avoid.](../images/cf-115a-party/1786433115353-745116480.png)

*Walking upward from scratch for every single employee repeats the same climbing work that reusing previously computed chain positions would avoid.*

**python**

```python
def brute_force(n, boss):
    best = 0
    for start in range(1, n + 1):
        count = 0
        current = start
        while current != -1:
            count += 1
            current = boss[current]
        best = max(best, count)
    return best
```

**java**

```java
static int bruteForce(int n, int[] boss) {
    int best = 0;
    for (int start = 1; start <= n; start++) {
        int count = 0;
        int current = start;
        while (current != -1) {
            count++;
            current = boss[current];
        }
        best = Math.max(best, count);
    }
    return best;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<int>& boss) {
    int best = 0;
    for (int start = 1; start <= n; start++) {
        int count = 0;
        int current = start;
        while (current != -1) {
            count++;
            current = boss[current];
        }
        best = max(best, count);
    }
    return best;
}
```

### Why the code is written this way

- Every employee's full chain is walked directly, guaranteeing correctness by exhaustive climbing.
- Counting employees along the way matches the problem's own chain length definition exactly.
- This approach works correctly, but reclimbing shared portions of overlapping chains repeatedly becomes wasteful once the company grows large and deep.

---

## Analyze the Brute Force

Walking upward from scratch for every single employee means the total work grows with the number of employees multiplied by the depth of the company's hierarchy, which becomes wasteful once the hierarchy is both large and deep, especially since employees sharing a common boss also share most of their climbing path, work that only ever needs to be counted once.

> **Time and Space Complexity**
> 
> Time: O(number of employees times the depth of the hierarchy), from reclimbing shared paths.  
> Space: O(1) additional space beyond the running count.

This motivates computing each employee's chain position once, reusing their boss's already computed value.

---

## Optimize the Solution

Compute every employee's chain position by adding 1 to their direct boss's own chain position, reusing that boss's already computed value instead of reclimbing from scratch, and starting any employee with no boss at position 1. Track the largest chain position found across every employee.

![Reusing each boss's already computed chain position replaces reclimbing the same shared path over and over for different employees.](../images/cf-115a-party/1786433117173-848602545.png)

*Reusing each boss's already computed chain position replaces reclimbing the same shared path over and over for different employees.*

- For each employee, check whether their chain position has already been computed.
- If it has, reuse that stored value directly.
- Otherwise, compute their direct boss's chain position first, if not already known, then set this employee's position to 1 more than their boss's.
- For an employee with no boss, set their chain position directly to 1.
- Track the largest chain position found across every employee, and report it as the final answer.

---

## Optimized Solution

### Dry run for the 5 employee example

Employee 1 has no boss, so their chain position is 1. Employee 2 reports to employee 1, giving a chain position of 2. Employee 3 reports to employee 2, reusing employee 2's already computed position of 2, giving employee 3 a chain position of 3. Employee 4 reports to employee 1, reusing its position of 1, giving employee 4 a chain position of 2. Employee 5 has no boss, giving a chain position of 1. The largest chain position found is 3, matching the earlier walkthrough exactly.

### Why This Works

Since every employee along a chain of command must occupy their own distinct group, and an employee's chain position always equals 1 more than their direct boss's own chain position, computing each employee's position exactly once and reusing it for every subordinate that depends on it correctly captures the full depth of every chain in the company without ever reclimbing the same shared path more than once, and the largest chain position found anywhere is exactly the minimum number of groups needed.

### Code walkthrough

**python**

```python
def solve(n, boss):
    depth = [0] * (n + 1)

    def get_depth(i):
        if depth[i] != 0:
            return depth[i]
        if boss[i] == -1:
            depth[i] = 1
        else:
            depth[i] = 1 + get_depth(boss[i])
        return depth[i]

    return max(get_depth(i) for i in range(1, n + 1))
```

**java**

```java
static int[] depth;
static int[] boss;

static int getDepth(int i) {
    if (depth[i] != 0) return depth[i];
    if (boss[i] == -1) depth[i] = 1;
    else depth[i] = 1 + getDepth(boss[i]);
    return depth[i];
}

static int solve(int n, int[] bossArr) {
    boss = bossArr;
    depth = new int[n + 1];
    int best = 0;
    for (int i = 1; i <= n; i++) best = Math.max(best, getDepth(i));
    return best;
}
```

**cpp**

```cpp
vector<int> depth_;
vector<int> boss_;

int getDepth(int i) {
    if (depth_[i] != 0) return depth_[i];
    if (boss_[i] == -1) depth_[i] = 1;
    else depth_[i] = 1 + getDepth(boss_[i]);
    return depth_[i];
}

int solve(int n, vector<int>& boss) {
    boss_ = boss;
    depth_.assign(n + 1, 0);
    int best = 0;
    for (int i = 1; i <= n; i++) best = max(best, getDepth(i));
    return best;
}
```

---

## Further Optimization (If Possible)

Since each employee's chain position is computed exactly once and then reused by every subordinate that needs it, the total work across all employees is proportional only to the number of employees, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every employee must have their own chain position computed at least once, so no approach can skip fewer than 1 computation per employee.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (reclimb from every employee) | O(number of employees times hierarchy depth) | O(1) additional space | Correct but repeats shared climbing work unnecessarily. |
| Memoized chain position per employee | O(number of employees) | O(number of employees), for storing computed positions | The expected and correct approach, computing each position exactly once. |

---

## Key Takeaways

The core idea is that a hierarchy defined by direct boss pointers is really a tree, and a constraint requiring every ancestor chain to use distinct groups reduces directly to finding that tree's depth, computable efficiently by reusing each employee's already known boss depth.

### Common Mistakes

- Reclimbing an employee's entire chain from scratch instead of reusing their boss's already computed depth.
- Forgetting that the company may form several separate trees, not just 1, and missing employees in a different tree from the one already explored.
- Off by 1 errors, forgetting that an employee with no boss still counts as their own chain of length 1, not 0.
- Assuming the longest chain must start at a top level employee, when what matters is simply the deepest employee found anywhere.

### Edge Cases

| Case | Detail |
|---|---|
| Every employee having no boss | Correctly results in an answer of 1, since every chain has length exactly 1. |
| A single unbroken chain covering every employee | Correctly results in the full employee count as the answer. |
| Several separate, differently sized trees | Correctly handled, since only the single deepest chain across all of them determines the answer. |
| Only 1 employee total | Correctly results in an answer of 1. |

### Interview Tips

This problem rewards recognizing a parent pointer structure as a tree, and translating a grouping constraint over ancestor chains directly into a tree depth computation. Clearly explaining why memoizing each employee's chain position avoids the repeated climbing work of a naive approach demonstrates a solid grasp of reusing overlapping subproblem results.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if an employee could report to more than 1 direct boss, think about how this would no longer form a tree, and a different structure would be needed entirely.  
>   
> If they say what if you also needed to list which employees belong to each group, think about how each employee's already computed chain position already assigns them directly.  
>   
> If they say can you solve this without recursion, in case the hierarchy is extremely deep, think about how an iterative approach processing employees in a safe order could avoid a deep recursive call stack.

### Interview Follow up Questions

- How would you solve this iteratively instead of recursively, to avoid a very deep call stack on a tall hierarchy?
- How would you also report which specific employees belong to each of the resulting groups?
- What would change if the company structure could be updated dynamically, with employees changing bosses over time?
- How would this approach change if the company could contain reporting cycles by mistake, and you needed to detect them?

### Pattern Connections

- Tree depth computation, a foundational pattern whenever a hierarchy defined by parent pointers needs its longest ancestor chain measured.
- Memoization over a tree structure, a widely applicable technique whenever overlapping ancestor paths would otherwise be recomputed repeatedly.
- Forest processing, a common extension whenever a structure may consist of several separate trees rather than just 1.

> **Complexity Summary**
> 
> The memoized chain position per employee approach runs in O(number of employees) time, using O(number of employees) space for storing computed positions.

---

## Final Summary

- Pattern: tree depth computation over a parent pointer hierarchy.
- Core Idea: the minimum number of groups needed equals the longest chain of command found anywhere in the company.
- Time: O(number of employees), from computing each chain position once.
- Space: O(number of employees), for storing computed chain positions.
- Most Important Observation: an employee's chain position always equals 1 more than their direct boss's own chain position.
- Interview Difficulty: beginner, a clean introduction to tree depth via memoized recursion.
- One line memory trick: each employee's depth is 1 plus their boss's depth, and the answer is the largest depth found.

---

# Practice in the code editor

## Problem

A company has n employees numbered from 1 to n. Each employee either has no immediate manager or has exactly one immediate manager, who is another employee with a different number.

An employee A is said to be the superior of another employee B if at least one of the following is true:
- Employee A is the immediate manager of employee B.
- Employee B has an immediate manager C such that employee A is the superior of employee C.

The company has no managerial cycles: no employee is the superior of his or her own immediate manager.

Today the company is going to arrange a party. All n employees must be divided into several groups, so that every employee belongs to exactly one group. Furthermore, within any single group there must not be two employees A and B such that A is the superior of B. Find the minimum number of groups that must be formed.

Input format: The first line contains the integer n. The second line contains n integers p_1, p_2, ..., p_n, where p_i is the immediate manager of employee i, or -1 if employee i has no immediate manager.

Output format: Print a single integer, the minimum number of groups.

## Examples

**Example 1**

```
Input:  n = 5, p = [-1,1,2,1,-1]
Output: 3
```

Employee 1 manages employees 2 and 4, and employee 2 manages employee 3, so 1 is a superior of 2 and 3, and 2 is a superior of 3. These three employees must all be in different groups, so at least 3 groups are needed. Three groups are enough, for example {1, 5}, {2, 4} and {3}.
**Example 2**

```
Input:  n = 4, p = [-1,1,2,3]
Output: 4
```

The employees form one chain 1 -> 2 -> 3 -> 4, and every employee is a superior of all employees below them in the chain, so each employee needs a separate group.
**Example 3**

```
Input:  n = 1, p = [-1]
Output: 1
```

There is a single employee, who forms one group.

## Constraints

- `1 <= n <= 2000`
- `p_i = -1 or 1 <= p_i <= n`
- `p_i != i`
- `There are no managerial cycles`

## Hints

<details><summary>Hint 1</summary>

The boss relationships form 1 or more separate trees.

</details>

<details><summary>Hint 2</summary>

An employee's chain position is always 1 more than their direct boss's chain position.

</details>

<details><summary>Hint 3</summary>

The answer is the largest chain position found across every employee.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> boss(n + 1);
    for (int i = 1; i <= n; i++) cin >> boss[i];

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
        int[] boss = new int[n + 1];
        for (int i = 1; i <= n; i++) boss[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    values = list(map(int, input().split()))
    boss = {i + 1: values[i] for i in range(n)}

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const values = lines[1].split(' ').map(Number);
const boss = { 0: -1 };
for (let i = 0; i < n; i++) boss[i + 1] = values[i];

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
-1 1 2 1 -1
```

Expected output:

```
3
```

