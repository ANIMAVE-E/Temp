# Course Schedule

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: graph, topological sort, bfs · Category: Graphs

> Brute force to optimized: DFS with three-state cycle detection versus Kahn's algorithm (BFS via in-degrees).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/course-schedule  
Code editor: https://algorithmxlr8.io/solve-dsa/course-schedule

## 1. Problem Statement

**Problem Summary:** Given numCourses and a list of prerequisite pairs [a, b] (meaning course b must be taken before course a), return true if it is possible to finish all courses.

![](../images/course-schedule/1785434368988-746255945.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | numCourses, prerequisites |
| Output | true if all courses can be finished (no circular dependency exists) |
| Key Insight | This is exactly asking whether the prerequisite directed graph has a CYCLE; a cycle makes it impossible |
| Constraints | Up to 2000 courses |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Some tasks must come before others, can everything be completed?" | A directed graph cycle detection problem, solvable via Kahn's algorithm (BFS using in-degrees) or DFS with a recursion-stack check |

---

## 3. Understand the Problem

Model each course as a node, and each prerequisite pair [a, b] as a directed edge from b to a (b must come before a). All courses can be finished exactly when this directed graph has NO CYCLE, since a cycle would mean a group of courses that all (indirectly) require each other, an impossible situation.

> **Analogy: Scheduling Tasks With Prerequisites, Detecting an Impossible Circular Dependency**
> 
> Picture scheduling tasks where some tasks require others to be done first. If task A requires B, B requires C, and C circles back to requiring A, none of these three tasks could ever actually be started, an impossible circular dependency. Detecting whether any such cycle exists tells whether the whole schedule is achievable.

![](../images/course-schedule/1785434371120-882626824.png)

*All courses finishable exactly when the prerequisite graph has no cycle*

---

## 4. Understand with Examples

### Example: numCourses = 2, prerequisites = [[1,0]]

Result: true (take course 0, then course 1).

### Example: numCourses = 2, prerequisites = [[1,0],[0,1]]

Result: false (course 1 needs course 0, and course 0 needs course 1, a cycle).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Build a directed graph where an edge from b to a means "b must be completed before a".  
>   
> Observation 2: Compute the IN-DEGREE of every node (how many prerequisites it still has); a node with in-degree 0 can be taken immediately, with no unmet prerequisites.  
>   
> Observation 3: Repeatedly process nodes with in-degree 0 (Kahn's algorithm): removing such a node conceptually "completes" it, decrementing the in-degree of everything it points to, potentially freeing up NEW zero-in-degree nodes.  
>   
> Observation 4: If EVERY node eventually gets processed this way, the graph has no cycle, and all courses can be finished; if some nodes are NEVER reached (their in-degree never drops to 0), a cycle exists among them, making completion impossible.

This leads to Kahn's algorithm: a BFS-style topological sort processing zero-in-degree nodes, checking if all nodes get processed.

---

## 6. Brute Force Solution

Use DFS, tracking which nodes are currently on the ACTIVE recursion path (the current path being explored); revisiting a node still on this active path indicates a cycle.

**python**

```python
def can_finish_dfs(num_courses, prerequisites):
    adj = [[] for _ in range(num_courses)]
    for a, b in prerequisites:
        adj[b].append(a)
    state = [0] * num_courses                              # 0=unvisited, 1=in progress, 2=done
    def has_cycle(u):
        if state[u] == 1:
            return True                                          # revisited on the ACTIVE path: cycle
        if state[u] == 2:
            return False
        state[u] = 1
        for v in adj[u]:
            if has_cycle(v):
                return True
        state[u] = 2
        return False
    for i in range(num_courses):
        if has_cycle(i):
            return False
    return True
```

**java**

```java
// Conceptually: DFS from every unvisited node, tracking a three-state
// marker per node (unvisited, in progress on the current path, fully
// done), detecting a cycle whenever a node still marked 'in progress' is
// revisited. Correct, and actually similarly efficient to Kahn's
// algorithm, but requires careful three-state tracking to implement
// correctly.
```

### Why the code is written this way

- Tracking three states per node during DFS correctly detects cycles via the "in progress" marker.
- This requires careful state management (unvisited, in-progress, done) to avoid subtle bugs; Kahn's algorithm (BFS via in-degrees) achieves the same result with a conceptually simpler queue-based process.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(courses plus prerequisites), similar to Kahn's algorithm.  
> **Space:** O(courses) recursion depth.

**Limitation:** Kahn's algorithm (BFS via in-degrees) achieves the same complexity with simpler iterative bookkeeping, avoiding the three-state DFS tracking.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build the adjacency list and in-degree array from the prerequisites. Initialize a queue with every node having in-degree 0. Process the queue: dequeue a node, count it as completed, and for each course it points to, decrement that course's in-degree; if it reaches 0, enqueue it. After the queue empties, check if the total completed count equals numCourses; if so, no cycle exists and all courses can be finished.

Use Kahn's algorithm: BFS processing zero-in-degree nodes, checking if all nodes get processed.

---

## 9. Optimized Solution

### Dry run for numCourses=2, prerequisites=[[1,0]]

| Step | Action |
|---|---|
| Initial in-degrees | course 0: 0, course 1: 1 |
| Queue starts with course 0 | process it, count=1, decrement course 1's in-degree to 0, enqueue it |
| Process course 1 | count=2, equals numCourses, all courses finishable |

**python**

```python
def can_finish(num_courses, prerequisites):
    adj = [[] for _ in range(num_courses)]
    indeg = [0] * num_courses
    for a, b in prerequisites:
        adj[b].append(a)
        indeg[a] += 1
    queue = [i for i in range(num_courses) if indeg[i] == 0]     # start with zero in-degree
    count = 0
    while queue:
        u = queue.pop(0)
        count += 1
        for v in adj[u]:
            indeg[v] -= 1
            if indeg[v] == 0:
                queue.append(v)                                      # newly freed up
    return count == num_courses
```

**java**

```java
import java.util.*;

public class Main {
    static boolean canFinish(int numCourses, int[][] prerequisites) {
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i < numCourses; i++) adj.add(new ArrayList<>());
        int[] indeg = new int[numCourses];
        for (int[] pr : prerequisites) {
            adj.get(pr[1]).add(pr[0]);
            indeg[pr[0]]++;
        }
        Queue<Integer> queue = new LinkedList<>();
        for (int i = 0; i < numCourses; i++) if (indeg[i] == 0) queue.add(i);     // start with zero in-degree
        int count = 0;
        while (!queue.isEmpty()) {
            int u = queue.poll();
            count++;
            for (int v : adj.get(u)) {
                if (--indeg[v] == 0) queue.add(v);                                  // newly freed up
            }
        }
        return count == numCourses;
    }
}
```

**cpp**

```cpp
bool canFinish(int numCourses, vector<vector<int>>& prerequisites) {
    vector<vector<int>> adj(numCourses);
    vector<int> indeg(numCourses, 0);
    for (auto& pr : prerequisites) {
        adj[pr[1]].push_back(pr[0]);
        indeg[pr[0]]++;
    }
    queue<int> q;
    for (int i = 0; i < numCourses; i++) if (indeg[i] == 0) q.push(i);              // start with zero in-degree
    int count = 0;
    while (!q.empty()) {
        int u = q.front(); q.pop();
        count++;
        for (int v : adj[u]) {
            if (--indeg[v] == 0) q.push(v);                                            // newly freed up
        }
    }
    return count == numCourses;
}
```

### Why This Works

A node can only ever reach in-degree 0 (and thus be processed) once ALL of its prerequisites have themselves already been processed; if the graph is a DAG (no cycle), every node eventually reaches in-degree 0 through this chain reaction, and the total count of processed nodes reaches numCourses. If a cycle exists, every node WITHIN that cycle can never reach in-degree 0 (each depends circularly on another in the same cycle), so the final count falls short, correctly signaling impossibility.

> **Time and Space Complexity**
> 
> **Time:** O(courses plus prerequisites).  
> **Space:** O(courses plus prerequisites) for the adjacency list and in-degree array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| DFS with three-state cycle detection | O(courses plus prerequisites) | O(courses) recursion depth | Correct, equally efficient, but more intricate state tracking. |
| Kahn's algorithm (BFS via in-degrees) | O(courses plus prerequisites) | O(courses plus prerequisites) | The expected, conceptually simpler solution. |

---

## 11. Key Takeaways

Course Schedule is the foundational topological-sort / cycle-detection problem, directly modeling prerequisite chains as a directed graph.

### Common Mistakes

- Reversing the edge direction (from a to b instead of from b to a), inverting the entire in-degree computation.
- Forgetting to check the FINAL processed count against numCourses, instead assuming the queue simply emptying means success (it does not, if a cycle exists, some nodes are simply never enqueued at all).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No prerequisites at all | Every course starts at in-degree 0, trivially finishable. |
| A self-loop prerequisite (a course requiring itself) | That course can never reach in-degree 0, correctly returning false. |

### Interview Tips

Explicitly stating "this is cycle detection in a directed graph, solvable via topological sort" connects this problem immediately to a very well-known technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"some tasks require others first, can everything be completed?"**, think: cycle detection via topological sort (Kahn's algorithm or DFS).

### Interview Follow-up Questions

- How would you also return ONE valid course order (not just whether completion is possible), which is exactly Course Schedule II?

### Pattern Connections

- Course Schedule II and Alien Dictionary, both direct extensions of this same topological sort technique.

> **Complexity Summary**
> 
> Both the DFS and Kahn's algorithm approaches cost O(courses plus prerequisites); Kahn's algorithm is generally considered the more straightforward implementation.

---

## 12. Final Summary

- **Pattern:** topological sort / cycle detection in a directed graph.
- **Core Idea:** repeatedly process zero-in-degree nodes; all courses are finishable exactly when every node eventually gets processed.
- **Time:** O(courses plus prerequisites) for both approaches.
- **Space:** O(courses) recursion depth for DFS, O(courses plus prerequisites) for Kahn's algorithm.
- **Most Important Observation:** a cycle means some nodes never reach in-degree 0, directly detectable via the final processed count.
- **Interview Difficulty:** a very frequently asked, foundational medium-level graph problem.
- **One line memory trick:** process zero in-degree nodes; a cycle leaves some unprocessed.

---

# Practice in the code editor

## Problem

There are a total of numCourses courses you have to take, labeled from 0 to numCourses - 1. You are given an array prerequisites where prerequisites[i] = [ai, bi] indicates that you must take course bi first if you want to take course ai.

- For example, the pair [0, 1] indicates that to take course 0 you have to first take course 1.

Return true if you can finish all courses. Otherwise, return false.

Think of every pair [ai, bi] as a directed edge from bi to ai. All courses can be finished exactly when this graph has no directed cycle, because a cycle means every course in it waits for another course in the same cycle. Courses that appear in no pair have no requirements and can be taken at any time. When there are no pairs at all the answer is always true.

Input format: the first line contains numCourses. The second line contains m, the number of prerequisite pairs. Each of the next m lines contains two integers a b, meaning course b must be taken before course a.

Output format: print true if all courses can be finished, otherwise print false (in lowercase).

## Examples

**Example 1**

```
Input:  numCourses = 2, prerequisites = [[1,0]]
Output: true
```

There are a total of 2 courses to take. To take course 1 you should have finished course 0. So it is possible.
**Example 2**

```
Input:  numCourses = 2, prerequisites = [[1,0],[0,1]]
Output: false
```

There are a total of 2 courses to take. To take course 1 you should have finished course 0, and to take course 0 you should also have finished course 1. So it is impossible.

## Constraints

- `1 <= numCourses <= 2000`
- `0 <= prerequisites.length <= 5000`
- `prerequisites[i].length == 2`
- `0 <= ai, bi < numCourses`
- `All the pairs prerequisites[i] are unique.`

## Hints

<details><summary>Hint 1</summary>

Model prerequisites as a directed graph.

</details>

<details><summary>Hint 2</summary>

Use Kahn's algorithm: repeatedly process zero-in-degree nodes.

</details>

<details><summary>Hint 3</summary>

All courses are finishable exactly when every node eventually gets processed.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2
1
1 0
```

Expected output:

```
true
```

