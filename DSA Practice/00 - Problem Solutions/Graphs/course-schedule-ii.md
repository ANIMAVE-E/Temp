# Course Schedule II

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: graph, topological sort, bfs · Category: Graphs

> Brute force to optimized: DFS-based topological sort with reversal versus Kahn's algorithm recording the processing order directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/course-schedule-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/course-schedule-ii

## 1. Problem Statement

**Problem Summary:** Given numCourses and prerequisite pairs [a, b] (b before a), return ONE valid ordering of courses that satisfies all prerequisites, or an empty array if no valid ordering exists (a cycle).

![](../images/course-schedule-ii/1785435102667-679970413.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | numCourses, prerequisites |
| Output | A valid course order, or an empty array if impossible |
| Key Insight | Kahn's algorithm (BFS via in-degrees) naturally produces a valid topological order as its PROCESSING order, directly |
| Constraints | Up to 2000 courses |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Return ONE valid ordering respecting prerequisite constraints" | Topological sort: Kahn's algorithm (BFS via in-degrees) directly produces such an ordering, or DFS with post-order reversal |

---

## 3. Understand the Problem

This directly extends Course Schedule I: instead of just checking WHETHER all courses can be finished, record the ACTUAL order courses get processed in during Kahn's algorithm. Since a course only becomes eligible for processing (reaches in-degree 0) once all its prerequisites have already been processed, the resulting processing order automatically respects every prerequisite constraint.

> **Analogy: Producing an Actual Valid Task Schedule Respecting Prerequisites**
> 
> Picture not just checking whether a set of tasks with prerequisites CAN all be completed, but producing one concrete, valid SCHEDULE listing tasks in an order that never asks for a task before its prerequisites are done. Recording tasks in the exact order they become eligible naturally produces such a schedule.

![](../images/course-schedule-ii/1785435104625-767803984.png)

*The processing order in Kahn's algorithm IS a valid topological (course) order*

---

## 4. Understand with Examples

### Example: numCourses = 2, prerequisites = [[1,0]]

Result: [0,1].

### Example: numCourses = 4, prerequisites = [[1,0],[2,0],[3,1],[3,2]]

Result: [0,1,2,3].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Building the adjacency list and in-degree array works EXACTLY as in Course Schedule I.  
>   
> Observation 2: Seeding the BFS queue with every zero-in-degree course and processing it works identically as well.  
>   
> Observation 3: The ONLY addition needed is to APPEND each processed course to a result list, in the exact order it gets dequeued and processed.  
>   
> Observation 4: If the final result list's length equals numCourses, it is a complete, valid ordering; otherwise (some courses never got processed due to a cycle), return an empty array instead.

This leads to reusing Kahn's algorithm exactly as before, simply recording the processing order as the answer.

---

## 6. Brute Force Solution

Use a DFS-based topological sort instead: after fully exploring a node's descendants (post-order), prepend it to the front of the result list.

**python**

```python
def find_order_dfs(num_courses, prerequisites):
    adj = [[] for _ in range(num_courses)]
    for a, b in prerequisites:
        adj[b].append(a)
    state = [0] * num_courses                              # 0=unvisited, 1=in progress, 2=done
    result = []
    def dfs(u):
        if state[u] == 1:
            return False                                        # cycle detected
        if state[u] == 2:
            return True
        state[u] = 1
        for v in adj[u]:
            if not dfs(v):
                return False
        state[u] = 2
        result.append(u)                                          # post-order: append AFTER descendants
        return True
    for i in range(num_courses):
        if not dfs(i):
            return []
    return result[::-1]                                       # reverse the post-order
```

**java**

```java
// Conceptually: DFS-based topological sort, appending each node to the
// result AFTER fully exploring its descendants (post-order), then
// reversing the final result. Correct, and equally efficient, but
// requires careful three-state cycle detection and a final reversal
// step, slightly more intricate than Kahn's algorithm.
```

### Why the code is written this way

- DFS-based topological sort correctly produces a valid order via post-order traversal and reversal.
- This requires careful three-state cycle tracking AND a final reversal step; Kahn's algorithm (BFS via in-degrees) produces the order directly, in the correct direction, without needing reversal.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(courses plus prerequisites).  
> **Space:** O(courses) recursion depth.

**Limitation:** Kahn's algorithm achieves the same complexity with simpler, more direct bookkeeping (no reversal needed, and cycle detection is a simple final count check).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build the adjacency list and in-degree array exactly as in Course Schedule I. Seed a queue with every zero-in-degree course. Process the queue: dequeue a course, APPEND it to the result list, and for each course it points to, decrement its in-degree, enqueueing it if it reaches 0. After the queue empties, if the result list's length equals numCourses, return it; otherwise, return an empty array (a cycle prevented some courses from ever being processed).

Reuse Kahn's algorithm, appending each processed course directly to the result list.

---

## 9. Optimized Solution

### Dry run for numCourses=4, prerequisites=[[1,0],[2,0],[3,1],[3,2]]

| Step | Action |
|---|---|
| Initial zero in-degree | course 0 |
| Process 0 | result=[0], decrement 1 and 2, both reach 0, enqueue both |
| Process 1, then 2 | result=[0,1,2], decrement 3 twice, reaches 0, enqueue |
| Process 3 | result=[0,1,2,3], complete |

**python**

```python
def find_order(num_courses, prerequisites):
    adj = [[] for _ in range(num_courses)]
    indeg = [0] * num_courses
    for a, b in prerequisites:
        adj[b].append(a)
        indeg[a] += 1
    queue = [i for i in range(num_courses) if indeg[i] == 0]
    order = []
    while queue:
        u = queue.pop(0)
        order.append(u)                                        # record the processing order directly
        for v in adj[u]:
            indeg[v] -= 1
            if indeg[v] == 0:
                queue.append(v)
    return order if len(order) == num_courses else []
```

**java**

```java
import java.util.*;

public class Main {
    static int[] findOrder(int numCourses, int[][] prerequisites) {
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i < numCourses; i++) adj.add(new ArrayList<>());
        int[] indeg = new int[numCourses];
        for (int[] pr : prerequisites) {
            adj.get(pr[1]).add(pr[0]);
            indeg[pr[0]]++;
        }
        Queue<Integer> queue = new LinkedList<>();
        for (int i = 0; i < numCourses; i++) if (indeg[i] == 0) queue.add(i);
        int[] order = new int[numCourses];
        int idx = 0;
        while (!queue.isEmpty()) {
            int u = queue.poll();
            order[idx++] = u;                                        // record the processing order directly
            for (int v : adj.get(u)) {
                if (--indeg[v] == 0) queue.add(v);
            }
        }
        return idx == numCourses ? order : new int[0];
    }
}
```

**cpp**

```cpp
vector<int> findOrder(int numCourses, vector<vector<int>>& prerequisites) {
    vector<vector<int>> adj(numCourses);
    vector<int> indeg(numCourses, 0);
    for (auto& pr : prerequisites) {
        adj[pr[1]].push_back(pr[0]);
        indeg[pr[0]]++;
    }
    queue<int> q;
    for (int i = 0; i < numCourses; i++) if (indeg[i] == 0) q.push(i);
    vector<int> order;
    while (!q.empty()) {
        int u = q.front(); q.pop();
        order.push_back(u);                                              // record the processing order directly
        for (int v : adj[u]) {
            if (--indeg[v] == 0) q.push(v);
        }
    }
    return (int)order.size() == numCourses ? order : vector<int>();
}
```

### Why This Works

A course only ever gets dequeued and appended to the result AFTER every one of its prerequisites has already been dequeued (its in-degree only reaches 0 once all incoming edges from prerequisites have been "consumed" by their own processing), so the resulting order automatically and correctly respects every prerequisite constraint; if a cycle exists, some courses never reach in-degree 0 at all, and the final result length falls short of numCourses, correctly signaled by returning an empty array.

> **Time and Space Complexity**
> 
> **Time:** O(courses plus prerequisites).  
> **Space:** O(courses plus prerequisites) for the adjacency list and in-degree array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| DFS-based topological sort with reversal | O(courses plus prerequisites) | O(courses) recursion depth | Correct, equally efficient, slightly more intricate. |
| Kahn's algorithm (BFS via in-degrees) | O(courses plus prerequisites) | O(courses plus prerequisites) | The expected, direct solution. |

---

## 11. Key Takeaways

Course Schedule II directly extends Course Schedule I: the processing order of Kahn's algorithm is itself a valid topological order, requiring no extra work beyond recording it.

### Common Mistakes

- Forgetting to check the final result length against numCourses, incorrectly returning a partial (invalid) order when a cycle exists.
- Using the DFS-based approach without remembering to REVERSE the post-order result at the end.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No prerequisites at all | Any order works; courses are processed in whatever order they appear with zero in-degree. |
| A cycle exists somewhere in the graph | Returns an empty array, since a complete valid order is impossible. |

### Interview Tips

Explicitly stating "the processing order of Kahn's algorithm IS the answer, nothing extra is needed" demonstrates that this is a direct, minimal extension of Course Schedule I.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"return an actual valid ordering respecting prerequisites"**, think: Kahn's algorithm, recording the processing order directly.

### Interview Follow-up Questions

- How would you return ALL possible valid orderings, not just one?

### Pattern Connections

- Course Schedule and Alien Dictionary, both direct applications of the same topological sort technique.

> **Complexity Summary**
> 
> Both the DFS-based and Kahn's algorithm approaches cost O(courses plus prerequisites); Kahn's algorithm is generally the more direct implementation here.

---

## 12. Final Summary

- **Pattern:** topological sort via Kahn's algorithm (BFS using in-degrees).
- **Core Idea:** the order courses get processed in during Kahn's algorithm IS a valid topological order, recorded directly.
- **Time:** O(courses plus prerequisites) for both approaches.
- **Space:** O(courses) recursion depth for DFS, O(courses plus prerequisites) for Kahn's algorithm.
- **Most Important Observation:** no extra work is needed beyond recording Kahn's algorithm's processing order.
- **Interview Difficulty:** a very frequently asked, direct extension of a foundational medium-level graph problem.
- **One line memory trick:** record the order you process courses in.

---

# Practice in the code editor

## Problem

There are a total of numCourses courses you have to take, labeled from 0 to numCourses - 1. You are given an array prerequisites where prerequisites[i] = [ai, bi] indicates that you must take course bi first if you want to take course ai.

- For example, the pair [0, 1] indicates that to take course 0 you have to first take course 1.

Return the ordering of courses you should take to finish all courses. The ordering must contain every course exactly once, and for every pair [ai, bi] course bi must appear before course ai. If it is impossible to finish all courses (the prerequisites contain a cycle), return an empty array.

On LeetCode any valid ordering is accepted. This judge expects one specific ordering: the lexicographically smallest valid one. You get it by repeatedly taking, among all courses whose prerequisites are already taken, the one with the smallest label (Kahn's topological sort with a min heap instead of a plain queue).

Input format: the first line contains numCourses. The second line contains m, the number of prerequisite pairs. Each of the next m lines contains two integers a b, meaning course b must be taken before course a.

Output format: print the course labels of the ordering on one line, separated by single spaces. If it is impossible to finish all courses, print an empty line.

## Examples

**Example 1**

```
Input:  numCourses = 2, prerequisites = [[1,0]]
Output: [0,1]
```

There are a total of 2 courses to take. To take course 1 you should have finished course 0. So the correct course order is [0,1].
**Example 2**

```
Input:  numCourses = 4, prerequisites = [[1,0],[2,0],[3,1],[3,2]]
Output: [0,1,2,3]
```

Course 0 has no prerequisites, so it is taken first. After that both course 1 and course 2 are available and the smaller label 1 is taken, then course 2. Course 3 needs both 1 and 2, so it comes last. [0,2,1,3] is also a valid order, but [0,1,2,3] is the lexicographically smallest one, which is what this judge expects.

## Constraints

- `1 <= numCourses <= 2000`
- `0 <= prerequisites.length <= numCourses * (numCourses - 1)`
- `prerequisites[i].length == 2`
- `0 <= ai, bi < numCourses`
- `ai != bi`
- `All the pairs [ai, bi] are distinct.`

## Hints

<details><summary>Hint 1</summary>

Reuse Kahn's algorithm from Course Schedule.

</details>

<details><summary>Hint 2</summary>

Append each processed course to a result list directly.

</details>

<details><summary>Hint 3</summary>

If the result length equals numCourses, return it; otherwise return empty.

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
0 1
```

