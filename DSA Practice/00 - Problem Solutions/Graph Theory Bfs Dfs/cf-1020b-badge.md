# Badge

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: graph-theory, dfs, cycle-detection · Category: Graph Theory Bfs Dfs

> For every possible starting student, find who gets revisited first when following each student's single pointer, using functional graph cycle detection via a 3-state DFS coloring.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1020b-badge  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1020b-badge

## Problem Statement

A group of students are numbered from 1 to n, and every student points to exactly 1 other student, possibly themselves. Starting from any given student, a teacher repeatedly moves to the student pointed at by the current one, stopping the very first time a student is visited for a 2nd time. For every possible starting student, determine which student ends up being the 1 who receives this 2nd visit.

![Every student points to exactly 1 other student, forming chains that eventually merge into a repeating cycle somewhere within the structure.](../images/cf-1020b-badge/1786345379906-830444079.png)

*Every student points to exactly 1 other student, forming chains that eventually merge into a repeating cycle somewhere within the structure.*

| Field | Detail |
|---|---|
| Problem Summary | For every possible starting student, determine which student is the first one revisited when repeatedly following each student's single pointed to student. |
| Input | The number of students and each student's single pointed to student. |
| Output | For every student from 1 to n, the student who ends up revisited first when starting from that student. |
| Constraints | Up to 1000 students, with every student pointing to exactly 1 other student, including possibly themselves. |
| Requirements | Every student has exactly 1 outgoing pointer, guaranteeing the resulting structure always eventually revisits some student. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Functional graph cycle detection using depth first search with 3 way state coloring, distinguishing tail nodes that eventually merge into a cycle from the cycle nodes themselves, since these 2 categories require fundamentally different answers. |
| Difficulty | Intermediate |
| Tags | Graph Theory, DFS, Cycle Detection |
| Interview Focus | Recognizing that since every node has exactly 1 outgoing pointer, the entire structure decomposes into several separate cycles with tail chains feeding into them, and that a depth first search using a 3 state coloring scheme, unvisited, currently being explored, and fully resolved, correctly identifies both the exact cycle boundary and the first revisited student for every possible starting point in a single linear pass. |

---

## Understand the Problem

Since every student points to exactly 1 other student, following these pointers from any starting student traces out a path that must eventually revisit some student, because there are only finitely many students available. This structure always consists of 1 or more separate cycles, with additional tail chains of students feeding into these cycles from outside. A student who is themselves already part of a cycle, when used as the starting point, will always end up revisiting themselves first, after tracing all the way around their own cycle. A student on a tail chain, however, will end up revisiting whichever specific cycle student their chain first merges into, not themselves.

> **A Simple Way to Picture This**
> 
> Picture several separate closed loops scattered around, each with extra strands of students feeding into them from outside. Starting on a loop always brings you right back to where you started, but starting on a feeding strand always leads you to whichever loop student the strand first connects to.

---

## Understand with Examples

### Example: 3 students with pointers 2, 3, 2

Student 2 points to student 3, and student 3 points back to student 2, forming a 2 student cycle between them. Student 1 points to student 2, making it a tail chain feeding into this cycle. Starting from student 1 traces the path 1, 2, 3, 2, revisiting student 2 first. Starting from student 2, already part of the cycle, traces 2, 3, 2, revisiting student 2 itself. Starting from student 3, also part of the cycle, traces 3, 2, 3, revisiting student 3 itself, matching the expected result of 2, 2, 3 respectively.

![Cycle students always revisit themselves first, while tail students always revisit the specific cycle student their own chain first merges into.](../images/cf-1020b-badge/1786345382259-839680219.png)

*Cycle students always revisit themselves first, while tail students always revisit the specific cycle student their own chain first merges into.*

### Example: 3 students each pointing directly to themselves

Every single student here points directly back to themselves, forming 3 completely separate cycles of size 1. Starting from any student immediately revisits that exact same student right away, correctly matching the expected result of 1, 2, 3.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since every student has exactly 1 outgoing pointer, the overall structure always decomposes into 1 or more cycles, each potentially fed by additional tail chains from outside.  
>   
> Observation 2: a student who is already part of a cycle, when used as a starting point, always traces all the way back around to themselves before revisiting anyone else.  
>   
> Observation 3: a student on a tail chain always ends up revisiting the specific cycle student where their own chain first merges into that cycle, not themselves.  
>   
> Observation 4: a depth first search using 3 distinct states for every student, unvisited, currently being explored along the active path, and fully resolved, correctly identifies exactly where a newly explored path first re enters an already active path, revealing the true cycle boundary.  
>   
> Observation 5: once a cycle is correctly identified during this search, every tail node leading into it can be assigned the specific cycle entry point directly, while every cycle node itself is assigned its own value.

![A 3 state depth first search correctly distinguishes tail nodes from cycle nodes, allowing each to receive its own correctly determined answer.](../images/cf-1020b-badge/1786345384230-47774082.png)

*A 3 state depth first search correctly distinguishes tail nodes from cycle nodes, allowing each to receive its own correctly determined answer.*

This turns the problem into a single depth first search pass using 3 way state coloring, correctly identifying and separately handling cycle nodes and tail nodes as they are discovered.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate the described process independently for every possible starting student, tracking every visited student along the way until a repeat is found.

### Step by step algorithm

- For every possible starting student, begin an independent simulation from that student.
- Repeatedly move to the currently pointed to student, tracking every student visited so far.
- Stop as soon as a student is visited for a 2nd time, and record this student as the answer for this particular starting point.
- Repeat this entire independent simulation process for every possible starting student.

![Independently simulating the process for every possible starting student works correctly but repeats significant overlapping work whenever different starting points eventually merge onto the same path.](../images/cf-1020b-badge/1786345385952-844485311.png)

*Independently simulating the process for every possible starting student works correctly but repeats significant overlapping work whenever different starting points eventually merge onto the same path.*

**python**

```python
def brute_force(n, p):
    result = []
    for start in range(1, n + 1):
        visited = set()
        current = start
        while current not in visited:
            visited.add(current)
            current = p[current - 1]
        result.append(current)
    return result
```

**java**

```java
static int[] bruteForce(int n, int[] p) {
    // Independently simulate the process for every possible
    // starting student, tracking visited students directly.
    // Omitted here for brevity, mirrors the approach above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& p) {
    // Independently simulate the process for every possible
    // starting student, tracking visited students directly.
    // Omitted here for brevity, mirrors the approach above.
    return {};
}
```

### Why the code is written this way

- Every possible starting student triggers its own completely independent simulation.
- A tracking set records every student visited so far within the current simulation.
- The simulation stops and records its answer the instant a student is visited for a 2nd time.

---

## Analyze the Brute Force

This method is correct and runs efficiently enough given this problem's small constraints, but it repeats significant overlapping work whenever different starting students eventually merge onto the exact same downstream path, since each simulation is run completely independently from scratch.

> **Time and Space Complexity**
> 
> Time: O(student count squared) in the worst case, from independently simulating every starting point.  
> Space: O(student count) for tracking visited students within each individual simulation.

Since a single depth first search pass can correctly determine every student's answer at once, using proper cycle detection, there is no need to ever repeat overlapping simulation work independently for every starting point.

---

## Optimize the Solution

Perform a single depth first search across all students, using a 3 state coloring scheme to correctly detect cycles as they are found, assigning every cycle node its own value and every tail node the specific cycle entry point their chain first merges into.

- Initialize every student's state as unvisited.
- For every unvisited student, trace their path forward, marking each newly visited student as currently in progress and recording the path taken.
- Stop this trace either upon reaching an already fully resolved student, or upon reaching a student that is currently in progress within this very same trace, which reveals the exact cycle boundary.
- Assign every cycle node along the discovered boundary its own value as the answer, assign every tail node before that boundary the cycle entry point, and mark every processed student as fully resolved.

---

## Optimized Solution

### Dry run for 3 students with pointers 2, 3, 2

Starting the search from student 1, the trace visits 1, then 2, then 3, then attempts to move to 2 again, discovering that student 2 is already currently in progress within this very trace. This reveals the cycle boundary starting at student 2, meaning students 2 and 3 are cycle nodes, each receiving themselves as their own answer, while student 1, appearing before the cycle boundary in the trace, receives student 2 as its answer, exactly matching the expected result.

### Why This Works

The 3 state coloring scheme precisely distinguishes between a student that has never been touched, a student currently on the active exploration path, and a student whose final answer has already been fully determined. Discovering a currently in progress student during exploration exactly identifies the true cycle boundary within the current trace, correctly separating genuine cycle members from tail chain members feeding into that cycle, letting each receive its own correctly determined answer without ever needing to repeat overlapping simulation work.

![The 3 state coloring scheme precisely identifies the true cycle boundary, correctly separating cycle members from tail chain members in a single pass.](../images/cf-1020b-badge/1786345387536-61513443.png)

*The 3 state coloring scheme precisely identifies the true cycle boundary, correctly separating cycle members from tail chain members in a single pass.*

### Code walkthrough

**python**

```python
def solve(n, p):
    color = [0] * (n + 1)  # 0 unvisited, 1 in progress, 2 resolved
    answer = [0] * (n + 1)

    for start in range(1, n + 1):
        if color[start] != 0:
            continue
        path = []
        current = start
        while color[current] == 0:
            color[current] = 1
            path.append(current)
            current = p[current - 1]

        if color[current] == 1:
            entry_index = path.index(current)
            for i in range(entry_index, len(path)):
                answer[path[i]] = path[i]
            for i in range(entry_index):
                answer[path[i]] = current
        else:
            resolved_answer = answer[current]
            for node in path:
                answer[node] = resolved_answer

        for node in path:
            color[node] = 2

    return [answer[i] for i in range(1, n + 1)]
```

**java**

```java
static int[] solve(int n, int[] p) {
    int[] color = new int[n + 1];
    int[] answer = new int[n + 1];

    for (int start = 1; start <= n; start++) {
        if (color[start] != 0) continue;
        List<Integer> path = new ArrayList<>();
        int current = start;
        while (color[current] == 0) {
            color[current] = 1;
            path.add(current);
            current = p[current - 1];
        }
        if (color[current] == 1) {
            int entryIndex = path.indexOf(current);
            for (int i = entryIndex; i < path.size(); i++) answer[path.get(i)] = path.get(i);
            for (int i = 0; i < entryIndex; i++) answer[path.get(i)] = current;
        } else {
            int resolvedAnswer = answer[current];
            for (int node : path) answer[node] = resolvedAnswer;
        }
        for (int node : path) color[node] = 2;
    }

    int[] result = new int[n];
    for (int i = 1; i <= n; i++) result[i - 1] = answer[i];
    return result;
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& p) {
    vector<int> color(n + 1, 0), answer(n + 1, 0);

    for (int start = 1; start <= n; start++) {
        if (color[start] != 0) continue;
        vector<int> path;
        int current = start;
        while (color[current] == 0) {
            color[current] = 1;
            path.push_back(current);
            current = p[current - 1];
        }
        if (color[current] == 1) {
            int entryIndex = find(path.begin(), path.end(), current) - path.begin();
            for (int i = entryIndex; i < (int)path.size(); i++) answer[path[i]] = path[i];
            for (int i = 0; i < entryIndex; i++) answer[path[i]] = current;
        } else {
            int resolvedAnswer = answer[current];
            for (int node : path) answer[node] = resolvedAnswer;
        }
        for (int node : path) color[node] = 2;
    }

    vector<int> result(n);
    for (int i = 1; i <= n; i++) result[i - 1] = answer[i];
    return result;
}
```

---

## Further Optimization (If Possible)

Since every student is processed only once across the entire search, ever transitioning from unvisited to in progress to fully resolved exactly 1 time, this approach already runs in time directly proportional to the student count, matching the theoretical lower bound since every student's pointer must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the 3 state coloring scheme is correctly implemented, a single depth first search pass across every student is already the simplest and fastest possible way to determine every student's correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (independently simulate every starting student) | O(student count squared) | O(student count) | Correct but repeats significant overlapping work across different starting points. |
| Optimized (single DFS pass with 3 state coloring) | O(student count) | O(student count) | The expected answer, correctly identifying every cycle in a single linear pass. |

---

## Key Takeaways

The core idea is that the functional graph structure formed by every student pointing to exactly 1 other student always decomposes into cycles fed by tail chains, and a single depth first search using 3 way state coloring correctly identifies both, letting every student's answer be determined without repeating overlapping simulation work.

### Common Mistakes

- Assigning the discovered cycle entry point to every node along the traced path, including the actual cycle nodes themselves, instead of giving cycle nodes their own value.
- Using only a simple visited or unvisited marking instead of a full 3 state scheme, making it impossible to correctly distinguish a currently active path from an already fully resolved 1.
- Independently simulating every starting student from scratch, missing the opportunity to reuse already determined answers for students merging onto an already resolved path.
- Forgetting that a student pointing directly to themselves forms a valid cycle of size 1, correctly requiring no special case handling if the coloring scheme is implemented properly.

### Edge Cases

| Case | Detail |
|---|---|
| A student pointing directly to themselves | Correctly forms a cycle of size 1, giving that exact student as their own answer. |
| Several completely separate cycles with no tail chains at all | Correctly handled, since each cycle is discovered and resolved independently during the search. |
| A single long tail chain feeding into 1 shared cycle | Correctly handled, since every tail node along the chain receives the same correct cycle entry point. |
| Every student pointing to the exact same single student | Correctly handled, forming 1 large tail structure feeding into whatever cycle that shared target student belongs to. |

### Interview Tips

This problem rewards recognizing that a functional graph, where every node has exactly 1 outgoing edge, has a very specific and predictable structure, cycles fed by tail chains, that a properly designed depth first search can exploit directly. Clearly explaining why a 3 state coloring scheme, rather than a simple binary visited marking, is essential for correctly distinguishing active exploration from fully resolved results demonstrates a solid grasp of cycle detection technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if a student could point to more than 1 other student instead of just 1, think about how the clean functional graph structure, with each node having a single deterministic next step, would be lost entirely, requiring a fundamentally different graph algorithm.  
>   
> If they say can you determine just the cycle sizes instead of every student's individual answer, think about how the exact same 3 state coloring search already naturally reveals every cycle's full membership and size as a byproduct.  
>   
> If they say what if you needed to answer many queries about specific starting students without knowing the answers for every student in advance, think about how the exact same single precomputation pass still efficiently answers every possible query afterward.

### Interview Follow up Questions

- How would this approach need to change if a student could point to more than 1 other student instead of just 1?
- Can you determine the size of every distinct cycle using the same search technique?
- How would you efficiently answer individual starting student queries without recomputing everything from scratch each time?
- Why is a 3 state coloring scheme essential here, rather than a simpler binary visited or unvisited marking?

### Pattern Connections

- Functional graph cycle detection, a classic technique whenever every node has exactly 1 deterministic outgoing connection.
- 3 state depth first search coloring, a broadly reusable technique for distinguishing active exploration paths from fully resolved results during cycle detection.
- Tail and cycle decomposition, a recurring structural pattern across problems involving repeated deterministic transitions eventually looping back on themselves.

> **Complexity Summary**
> 
> The optimized method runs in O(student count) time using a single depth first search pass, with O(student count) additional space for the coloring and answer arrays.

---

## Final Summary

- Pattern: functional graph cycle detection through a single depth first search pass with 3 way state coloring.
- Core Idea: cycle nodes always answer themselves, while tail nodes always answer the specific cycle entry point their chain first merges into.
- Time: O(student count) for the optimized single pass, compared to O(student count squared) for independently simulating every starting point.
- Space: O(student count) for the coloring and answer tracking arrays.
- Most Important Observation: a 3 state coloring scheme is essential to correctly distinguish an actively explored path from an already fully resolved 1 during cycle detection.
- Interview Difficulty: intermediate, requiring careful cycle detection logic to correctly separate tail nodes from genuine cycle members.
- One line memory trick: trace each unvisited student's path, and when a currently active student is hit again, that marks the cycle boundary for the whole trace.

---

# Practice in the code editor

## Problem

In a summer school, if a student does not behave well, teachers make a hole in his badge. Today one of the teachers caught a group of n students, numbered from 1 to n, doing yet another trick.

The teacher came to student a and put a hole in his badge. The student, however, claimed that the main culprit was some other student p_a. The teacher then came to student p_a and made a hole in his badge as well. That student said the main culprit was student p_{p_a}, and so on.

Since the number of students is finite, eventually the teacher comes to a student who already has a hole in his badge. The teacher puts a second hole in that student's badge and stops. Note that p_i may equal i, in which case student i blames himself.

You do not know which student was caught first, but you know all the numbers p_i. For every student a from 1 to n, find the student who would end up with two holes in his badge if the first caught student was a.

Input format: The first line contains a single integer n. The second line contains n integers p_1, p_2, ..., p_n.

Output format: Print n integers separated by spaces; the i-th of them is the student who gets two holes if the teacher starts with student i.

## Examples

**Example 1**

```
Input:  n = 3, p = [2,3,2]
Output: 2 2 3
```

Starting with 1 the teacher visits 1, 2, 3 and then 2 again, so student 2 gets two holes. Starting with 2 the order is 2, 3, 2, so again student 2. Starting with 3 the order is 3, 2, 3, so student 3.
**Example 2**

```
Input:  n = 3, p = [1,2,3]
Output: 1 2 3
```

Every student blames himself, so the first caught student immediately gets the second hole.

## Constraints

- `1 <= n <= 1000`
- `1 <= p_i <= n`

## Hints

<details><summary>Hint 1</summary>

The structure decomposes into cycles fed by tail chains.

</details>

<details><summary>Hint 2</summary>

A cycle node's own answer is always itself.

</details>

<details><summary>Hint 3</summary>

Use a 3-state DFS (unvisited, in-progress, resolved) to find the cycle boundary for each trace.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> p(n);
    for (auto &v : p) cin >> v;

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
        int[] p = new int[n];
        for (int i = 0; i < n; i++) p[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    p = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const p = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
2 3 2
```

Expected output:

```
2 2 3
```
**Test 2**

Input:

```
3
1 2 3
```

Expected output:

```
1 2 3
```

