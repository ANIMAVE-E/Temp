# Bmail Computer Network

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: trees, dfs-recursion, arrays · Category: Trees

> Trace the path from the first router to the target router, by walking backward through each router's recorded parent and reversing the result.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1057a-bmail-computer-network  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1057a-bmail-computer-network

## Problem Statement

A network of routers started with a single router and grew 1 router at a time, with every new router connecting to exactly 1 previously purchased router. Given each router's connection record, print the sequence of routers forming the path from the very first router to the most recently purchased one.

![Every router connects to exactly 1 earlier router when purchased, forming a tree, and the goal is to trace the path from the first router to the last.](../images/cf-1057a-bmail-computer-network/1786433641904-146778181.png)

*Every router connects to exactly 1 earlier router when purchased, forming a tree, and the goal is to trace the path from the first router to the last.*

| Field | Detail |
|---|---|
| Problem Summary | Print the path of routers from router 1 to router n, given each router's parent connection. |
| Input | The number of routers, followed by each router's parent connection. |
| Output | The sequence of routers forming the path from router 1 to router n. |
| Constraints | The network can be large enough that searching over every possible sequence directly is far too slow. |
| Requirements | Every router beyond the first connects to exactly 1 earlier router, forming a single tree with no cycles. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Parent pointer backtracking, recognizing that since every router records only 1 parent, walking backward from the target router through these records traces out the unique path to the root directly. |
| Difficulty | Beginner |
| Tags | Trees, DFS/Recursion, Arrays |
| Interview Focus | Recognizing that a parent pointer structure gives a direct, unambiguous way to trace a path back to the root, without needing any general graph search technique. |

---

## Understand the Problem

Since every router other than the first records exactly 1 parent, and this parent is always an earlier, already existing router, following this chain of parents from any router always leads, step by step, straight back to the very first router, without ever branching or looping. Walking this chain starting from the target router and reversing the order collected traces out the exact path from the first router to the target.

> **A Simple Way to Picture This**
> 
> Picture retracing your own footsteps home by simply asking each place you visited which place came right before it, until you arrive back at the very start.

---

## Understand with Examples

### Example: 5 routers

With router 2 and router 3 both connecting to router 1, and router 4 and router 5 both connecting to router 3, tracing backward from router 5 gives router 3 as its parent, and router 1 as router 3's own parent, producing the path 1, 3, 5 once this backward walk is reversed into forward order.

![Walking backward from the target router through its recorded parent, one step at a time, and reversing the result gives the full path from the first router.](../images/cf-1057a-bmail-computer-network/1786433644482-15871080.png)

*Walking backward from the target router through its recorded parent, one step at a time, and reversing the result gives the full path from the first router.*

### Example: why the path is always unique

Since every router records exactly 1 parent, there is never more than 1 possible way to walk backward from any router, meaning the traced path is always the unique path connecting that router back to the first one.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every router beyond the first has exactly 1 recorded parent, and this parent is always an earlier router.  
>   
> Observation 2: following this parent record repeatedly, starting from the target router, always eventually reaches the first router, since parents are always strictly earlier.  
>   
> Observation 3: since each router has only 1 parent, this backward walk never branches, meaning it always traces out exactly 1 unique sequence.  
>   
> Observation 4: collecting routers during this backward walk and then reversing the collected order gives the path in its correct forward direction.  
>   
> Observation 5: this entire process only ever needs to walk along the actual path itself, never touching any router outside of it.

![Following the recorded parent backward from the target router, one step at a time, is guaranteed to trace out the unique path to the first router.](../images/cf-1057a-bmail-computer-network/1786433646382-695739996.png)

*Following the recorded parent backward from the target router, one step at a time, is guaranteed to trace out the unique path to the first router.*

This turns the problem into 1 simple backward walk, followed by reversing the collected sequence.

---

## Brute Force Solution

A brute force approach might search through every possible sequence of routers directly, checking whether each sequence forms a valid, connected path from the first router to the target router.

### Step by step algorithm

- Consider every possible sequence of routers starting at the first router and ending at the target router.
- For each sequence, check whether every consecutive pair is actually connected according to the recorded parent relationships.
- Keep only the sequences that form a fully valid, connected path.
- Since exactly 1 such valid sequence exists, report it once found.
- Stop the search as soon as the correct sequence has been confirmed valid.

![Searching through every possible sequence of routers repeats work that a single backward walk through parent records would avoid entirely.](../images/cf-1057a-bmail-computer-network/1786433648293-259334415.png)

*Searching through every possible sequence of routers repeats work that a single backward walk through parent records would avoid entirely.*

**python**

```python
def brute_force(n, parent):
    from itertools import permutations

    all_routers = list(range(1, n + 1))
    for size in range(2, n + 1):
        for seq in permutations(all_routers, size):
            if seq[0] != 1 or seq[-1] != n:
                continue
            valid = all(
                parent[seq[i + 1]] == seq[i] or parent[seq[i]] == seq[i + 1]
                for i in range(len(seq) - 1)
            )
            if valid:
                return list(seq)
    return []
```

**java**

```java
static List<Integer> bruteForce(int n, int[] parent) {
    // Search through every possible sequence of routers directly,
    // far too slow once the network grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new ArrayList<>();
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& parent) {
    // Search through every possible sequence of routers directly,
    // far too slow once the network grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every possible sequence is checked directly, guaranteeing correctness by exhaustive search.
- Verifying each consecutive pair's connection matches the problem's own path definition exactly.
- This approach works correctly on tiny networks, but the number of possible sequences grows explosively as the network grows.

---

## Analyze the Brute Force

Searching through every possible sequence of routers means the total number of sequences grows explosively with the network's size, which becomes utterly impractical well before the given limits are reached, especially since the unique correct path can already be traced directly by simply following each router's own recorded parent.

> **Time and Space Complexity**
> 
> Time: factorial in the number of routers, from checking every possible sequence.  
> Space: O(number of routers), for a candidate sequence.

This motivates walking backward from the target router through its parent records directly, instead of searching over sequences.

---

## Optimize the Solution

Starting at the target router, repeatedly follow its recorded parent, collecting each router visited along the way, until the first router is reached. Reverse this collected sequence to read the path in its correct forward direction.

![Walking backward once through recorded parents, then reversing the result, replaces searching through every possible sequence of routers.](../images/cf-1057a-bmail-computer-network/1786433650036-703141415.png)

*Walking backward once through recorded parents, then reversing the result, replaces searching through every possible sequence of routers.*

- Start a list with just the target router in it.
- While the most recently added router is not the first router, look up its recorded parent and add that parent to the list.
- Continue this process until the first router has been added to the list.
- Reverse the entire list, so it reads from the first router to the target router.
- Report this reversed list as the final path.

---

## Optimized Solution

### Dry run for the earlier 5 router example

Starting at router 5, its parent is router 3, so router 3 is added next. Router 3's own parent is router 1, so router 1 is added, and since router 1 is the first router, the backward walk stops. The collected list, 5, 3, 1, is then reversed to give 1, 3, 5, matching the earlier walkthrough exactly.

### Why This Works

Since every router beyond the first has exactly 1 recorded parent, and every parent is always strictly earlier than the router itself, repeatedly following this single parent record can never branch, never loop, and is guaranteed to reach the first router in a finite number of steps, correctly tracing out the unique path connecting the target router all the way back to the start, which reversing then presents in its proper forward order.

### Code walkthrough

**python**

```python
def solve(n, parent):
    path = [n]
    while path[-1] != 1:
        path.append(parent[path[-1]])
    path.reverse()
    return path
```

**java**

```java
static List<Integer> solve(int n, int[] parent) {
    List<Integer> path = new ArrayList<>();
    path.add(n);
    while (path.get(path.size() - 1) != 1) {
        path.add(parent[path.get(path.size() - 1)]);
    }
    Collections.reverse(path);
    return path;
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& parent) {
    vector<int> path;
    path.push_back(n);
    while (path.back() != 1) {
        path.push_back(parent[path.back()]);
    }
    reverse(path.begin(), path.end());
    return path;
}
```

---

## Further Optimization (If Possible)

Since the backward walk only ever visits routers actually lying on the final path, and never touches any router outside of it, this approach already runs in time proportional only to the length of that path, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every router on the true path must be visited at least once to be included in the output, so no approach can skip fewer than that many steps.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every possible sequence) | Factorial in the number of routers | O(number of routers) | Correct only on tiny networks, utterly infeasible otherwise. |
| Backward walk through parent records | O(length of the resulting path) | O(length of the resulting path) | The expected and correct approach, tracing the unique path directly. |

---

## Key Takeaways

The core idea is that a parent pointer structure gives an immediate, unambiguous way to trace a path back to the root, since following the recorded parent repeatedly can never branch or loop and always reaches the root directly.

### Common Mistakes

- Forgetting to reverse the collected sequence, producing the path backward instead of from the first router to the target.
- Assuming a general graph search technique is needed, when the parent pointer structure already gives a direct, unique path.
- Off by 1 errors when checking whether the walk has reached the first router, causing an extra or missing step.
- Not accounting for router 1 itself having no recorded parent, and mishandling it as a special case incorrectly.

### Edge Cases

| Case | Detail |
|---|---|
| The target router being router 1 itself | Correctly results in a path containing just router 1 alone. |
| Every router forming 1 long single chain | Correctly results in the full chain being the entire path. |
| The target router connecting directly to router 1 | Correctly results in a short path of just 2 routers. |
| A network where many routers share the same parent | Correctly handled, since the backward walk only ever follows the target router's own specific ancestry. |

### Interview Tips

This problem rewards recognizing that a parent pointer array is fundamentally a compact representation of a tree, and that path reconstruction from any node to the root is always a simple, direct backward walk. Clearly explaining why this walk can never branch, since every router has exactly 1 recorded parent, demonstrates a solid grasp of how parent pointer structures behave.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the path between 2 arbitrary routers, not just from the first one, think about how walking backward from both routers until their paths first meet would solve that more general version.  
>   
> If they say what if the network could have cycles by mistake, think about how the strictly earlier parent constraint here is exactly what guarantees no cycles can ever occur.  
>   
> If they say can you answer many such path queries efficiently, think about how precomputing depths or ancestor information once could speed up repeated queries.

### Interview Follow up Questions

- How would you find the path between 2 arbitrary routers, not just from the very first one?
- How would this approach change if the network's parent relationships could theoretically contain a mistake, creating a cycle?
- What would change if you needed to answer many different path queries efficiently on the same network?
- How would you adapt this approach to also report the total number of routers along the path?

### Pattern Connections

- Parent pointer backtracking, a foundational technique whenever a tree is represented by parent references rather than child lists.
- Root path reconstruction, a common building block across many tree and hierarchy based problems.
- Reversing a backward walk, a simple but widely useful trick whenever a path is more naturally traced from its end back to its start.

> **Complexity Summary**
> 
> The backward walk through parent records approach runs in O(length of the resulting path) time, using O(length of the resulting path) space.

---

## Final Summary

- Pattern: parent pointer backtracking to reconstruct a unique path to the root.
- Core Idea: following each router's single recorded parent repeatedly traces the unique path back to the first router directly.
- Time: O(length of the resulting path), from walking backward once.
- Space: O(length of the resulting path), for storing the traced sequence.
- Most Important Observation: since every router has exactly 1 parent, the backward walk can never branch or loop.
- Interview Difficulty: beginner, a clean introduction to parent pointer tree traversal.
- One line memory trick: walk backward from the target through its parent, then reverse the result.

---

# Practice in the code editor

## Problem

Once upon a time there was only one router in the company Bmail. Over the years new routers were purchased. Every time a new router was bought, it was connected to one of the routers bought before it.

Routers are numbered from 1 to n in the order of purchase. You are given the values p_i, the index of the router to which the i-th router was connected after being purchased (p_i < i). Because every router is connected to an earlier one, the routers form a tree rooted at router 1, and there is exactly one simple path between any two routers.

Print the sequence of routers on the path from router 1 to router n.

Input format: The first line contains a single integer n, the total number of routers. The second line contains n - 1 integers p_2, p_3, ..., p_n.

Output format: Print the routers on the path from 1 to n, separated by spaces. The path starts with 1, ends with n, and all its elements are distinct.

## Examples

**Example 1**

```
Input:  n = 5, p = [1,1,3,3]
Output: 1 3 5
```

Router 5 is connected to 3, and router 3 is connected to 1, so the path is 1 3 5.
**Example 2**

```
Input:  n = 2, p = [1]
Output: 1 2
```

Router 2 is connected directly to router 1.
**Example 3**

```
Input:  n = 4, p = [1,2,3]
Output: 1 2 3 4
```

Each router is connected to the previous one, so the path visits every router: 1 2 3 4.

## Constraints

- `2 <= n <= 2 * 10^5`
- `1 <= p_i < i`

## Hints

<details><summary>Hint 1</summary>

Every router beyond the first has exactly 1 recorded parent.

</details>

<details><summary>Hint 2</summary>

Walking backward from router n through its parent always reaches router 1.

</details>

<details><summary>Hint 3</summary>

Reverse the collected backward walk to get the path in forward order.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> parent(n + 1);
    for (int i = 2; i <= n; i++) cin >> parent[i];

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
        int[] parent = new int[n + 1];
        for (int i = 2; i <= n; i++) parent[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    values = list(map(int, input().split()))
    parent = [0] * (n + 1)
    for i in range(2, n + 1):
        parent[i] = values[i - 2]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const values = lines[1].split(' ').map(Number);
const parent = new Array(n + 1).fill(0);
for (let i = 2; i <= n; i++) parent[i] = values[i - 2];

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
1 1 3 3
```

Expected output:

```
1 3 5
```

