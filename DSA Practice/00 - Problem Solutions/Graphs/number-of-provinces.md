# Number of Provinces

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: graph, dfs, bfs · Category: Graphs

> Brute force to optimized: repeated full-matrix merging scans versus DFS/BFS from each unvisited city.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-provinces  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-provinces

## 1. Problem Statement

**Problem Summary:** Given an n by n matrix isConnected, where isConnected[i][j] = 1 means city i and city j are directly connected, return the number of provinces (a province is a group of directly or indirectly connected cities, not connected to any other group).

![](../images/number-of-provinces/1785434525905-591443081.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | isConnected adjacency matrix |
| Output | Number of connected components (provinces) |
| Goal | For every unvisited city, run DFS/BFS to mark its entire connected group visited, counting how many such searches start |
| Constraints | Up to 200 cities |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Count groups of directly or indirectly connected items" | A classic connected-components counting problem, solvable via DFS/BFS (or Union-Find), counting how many separate searches are needed to cover the whole graph |

---

## 3. Understand the Problem

This is exactly a connected-components counting problem: treat isConnected as an adjacency matrix representing a graph, and count how many separate connected components exist. Each time a city is found unvisited, it must belong to a NEW province, so a search from it marks its entire group visited, and the count increments.

> **Analogy: Counting Isolated Social Circles From a Direct-Friendship Chart**
> 
> Picture a chart showing which people are direct friends. Counting the number of separate, isolated friend circles (where everyone in a circle is connected to everyone else, directly or through mutual friends, but no circle connects to another) is exactly the same counting task.

![](../images/number-of-provinces/1785434527800-181231806.png)

*Each unvisited city starts a new province; DFS/BFS marks its entire connected group visited*

---

## 4. Understand with Examples

### Example: isConnected = [[1,1,0],[1,1,0],[0,0,1]]

Result: 2 (cities 0 and 1 form one province; city 2 forms its own).

### Example: isConnected = [[1,0,0],[0,1,0],[0,0,1]]

Result: 3 (every city is its own separate province).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Any city not yet visited must belong to a province that has not yet been counted.  
>   
> Observation 2: Running DFS (or BFS) from that city, following every direct connection recursively, correctly marks EVERY city in its entire connected group as visited, in one search.  
>   
> Observation 3: Repeating this process (find an unvisited city, search its whole group, increment the count) for every city in the matrix correctly counts every distinct province exactly once.

This leads to iterating over every city, running DFS/BFS from each still-unvisited one, and counting how many such searches are started.

---

## 6. Brute Force Solution

Conceptually, repeatedly scan the entire matrix, merging any newly discovered connections between groups, looping until a full scan produces no further merges.

**python**

```python
def find_circle_num_brute(is_connected):
    n = len(is_connected)
    group = list(range(n))                                 # each city's current group id
    changed = True
    while changed:
        changed = False
        for i in range(n):
            for j in range(n):
                if is_connected[i][j] == 1 and group[i] != group[j]:
                    old, new = group[i], group[j]
                    for k in range(n):
                        if group[k] == old:
                            group[k] = new                        # repeated full scans to merge
                    changed = True
    return len(set(group))
```

**java**

```java
// Conceptually: repeatedly scan the entire matrix, merging any two
// cities' groups whenever a direct connection is found between
// different groups, looping until a full pass makes no further merges.
// Correct, but this repeats many redundant full scans compared to a
// single DFS/BFS per unvisited city.
```

### Why the code is written this way

- Repeatedly merging groups until no changes occur eventually reaches the correct grouping.
- This costs many redundant full-matrix scans; a single DFS/BFS per unvisited city directly and efficiently discovers each entire province in one pass.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n cubed) or worse, due to repeated full scans and merges.  
> **Space:** O(n) for the group array.

**Limitation:** a single DFS/BFS from every still-unvisited city directly discovers each province in one pass, without repeated scanning.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Maintain a visited array, initially all false. For each city from 0 to n-1, if it is not yet visited, this must be a NEW province: increment the province count, then run DFS (or BFS) from this city, marking every reachable city (via direct connections in isConnected) as visited. After processing every city this way, the final count is the number of provinces.

Iterate over every city, running DFS/BFS from each still-unvisited one, counting how many searches are started.

---

## 9. Optimized Solution

### Dry run for isConnected = [[1,1,0],[1,1,0],[0,0,1]]

| City | Visited? | Action |
|---|---|---|
| 0 | no | new province, DFS marks 0 and 1 visited, count=1 |
| 1 | yes (already marked) | skip |
| 2 | no | new province, DFS marks just 2 visited, count=2 |

**python**

```python
def find_circle_num(is_connected):
    n = len(is_connected)
    visited = [False] * n
    count = 0
    def dfs(u):
        visited[u] = True
        for v in range(n):
            if is_connected[u][v] == 1 and not visited[v]:
                dfs(v)                                              # spread to the whole connected group
    for i in range(n):
        if not visited[i]:
            count += 1                                                # a NEW province found
            dfs(i)
    return count
```

**java**

```java
public class Main {
    static boolean[] visited;
    static int[][] isConnected;

    static int findCircleNum(int[][] matrix) {
        isConnected = matrix;
        int n = matrix.length;
        visited = new boolean[n];
        int count = 0;
        for (int i = 0; i < n; i++) {
            if (!visited[i]) {
                count++;                                                  // a NEW province found
                dfs(i, n);
            }
        }
        return count;
    }

    static void dfs(int u, int n) {
        visited[u] = true;
        for (int v = 0; v < n; v++) {
            if (isConnected[u][v] == 1 && !visited[v]) dfs(v, n);           // spread to the whole connected group
        }
    }
}
```

**cpp**

```cpp
vector<vector<int>> isConnected;
vector<bool> visited;

void dfs(int u, int n) {
    visited[u] = true;
    for (int v = 0; v < n; v++) {
        if (isConnected[u][v] == 1 && !visited[v]) dfs(v, n);              // spread to the whole connected group
    }
}

int findCircleNum(vector<vector<int>>& matrix) {
    isConnected = matrix;
    int n = matrix.size();
    visited.assign(n, false);
    int count = 0;
    for (int i = 0; i < n; i++) {
        if (!visited[i]) {
            count++;                                                       // a NEW province found
            dfs(i, n);
        }
    }
    return count;
}
```

### Why This Works

Since a DFS (or BFS) from any city correctly visits every city reachable from it via direct or indirect connections (its entire connected component), starting a fresh search only when an UNVISITED city is encountered correctly guarantees each distinct province is discovered exactly once, and the running count of such fresh searches exactly equals the number of provinces.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since the adjacency matrix itself requires examining all n squared entries across all searches combined.  
> **Space:** O(n) for the visited array and recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Repeated full-matrix scans until no changes | O(n^3) or worse | O(n) | Correct, but far slower. |
| DFS/BFS per unvisited city | O(n squared) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Number of Provinces is the foundational connected-components counting problem, directly applicable to any adjacency-matrix or adjacency-list graph.

### Common Mistakes

- Forgetting that isConnected[i][i] is always 1 (a city is trivially connected to itself), though this does not affect correctness since it is handled naturally by the visited check.
- Re-running DFS from an already-visited city, wastefully rediscovering the same province multiple times.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No city is connected to any other | Every city is its own province, the answer equals n. |
| All cities are mutually connected | The answer is 1, a single province. |

### Interview Tips

Explicitly stating "count connected components via DFS/BFS from each unvisited node" connects this problem immediately to a very standard graph technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"count groups of directly or indirectly connected items"**, think: connected-components counting via DFS, BFS, or Union-Find.

### Interview Follow-up Questions

- How would you solve this using Union-Find instead of DFS/BFS, and when might that be preferable?

### Pattern Connections

- Number of Islands and Find if Path Exists in Graph, other classic connected-components problems.

> **Complexity Summary**
> 
> The repeated-scanning brute force costs O(n cubed) or worse; the DFS/BFS-per-unvisited-city approach costs O(n squared), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** connected-components counting via DFS/BFS.
- **Core Idea:** every unvisited city starts a new province; DFS/BFS marks its entire connected group visited.
- **Time:** O(n cubed) or worse for the brute force, O(n squared) for the DFS/BFS approach.
- **Space:** O(n) for both.
- **Most Important Observation:** a fresh search should only start from a genuinely unvisited node.
- **Interview Difficulty:** a foundational, easy to medium graph connectivity problem.
- **One line memory trick:** one search per unvisited node, count the searches.

---

# Practice in the code editor

## Problem

There are n cities. Some of them are connected, while some are not. If city a is connected directly with city b, and city b is connected directly with city c, then city a is connected indirectly with city c.

A province is a group of directly or indirectly connected cities and no other cities outside of the group.

You are given an n x n matrix isConnected where isConnected[i][j] = 1 if the ith city and the jth city are directly connected, and isConnected[i][j] = 0 otherwise.

Return the total number of provinces.

The matrix is symmetric and every city is connected to itself (isConnected[i][i] = 1). A city with no connection to any other city forms a province on its own, so the answer is between 1 and n.

Input format: The first line contains an integer n, the number of cities. Each of the next n lines contains n space-separated values, each 0 or 1, giving one row of isConnected.

Output format: Print a single integer: the number of provinces.

## Examples

**Example 1**

```
Input:  isConnected = [[1,1,0],[1,1,0],[0,0,1]]
Output: 2
```

Cities 0 and 1 are directly connected and form one province. City 2 is not connected to anyone else and forms a second province.
**Example 2**

```
Input:  isConnected = [[1,0,0],[0,1,0],[0,0,1]]
Output: 3
```

No two different cities are connected, so each of the 3 cities is its own province.

## Constraints

- `1 <= n <= 200`
- `n == isConnected.length`
- `n == isConnected[i].length`
- `isConnected[i][j] is 1 or 0`
- `isConnected[i][i] == 1`
- `isConnected[i][j] == isConnected[j][i]`

## Hints

<details><summary>Hint 1</summary>

Treat isConnected as an adjacency matrix.

</details>

<details><summary>Hint 2</summary>

For every unvisited city, run DFS/BFS to mark its entire connected group.

</details>

<details><summary>Hint 3</summary>

Count how many separate searches are started.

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
3
1 1 0
1 1 0
0 0 1
```

Expected output:

```
2
```

