# Possible Bipartition

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: graphs, dfs, graph colouring, bipartite · Category: Graphs

> Brute force to optimized: backtracking over every split of the people versus a forced two colouring of the dislike graph.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/possible-bipartition  
Code editor: https://algorithmxlr8.io/solve-dsa/possible-bipartition

## 1. Problem Statement

**Problem Summary:** Given n people and pairs of people who dislike each other, decide whether everyone can be placed into two groups so that no two people in the same group dislike each other.

| Aspect | Detail |
|---|---|
| Input | An integer n and a list of dislike pairs [ai, bi] |
| Output | true if such a split into two groups exists, otherwise false |
| Key Insight | People are nodes and dislikes are edges; the split exists exactly when the graph is bipartite |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Split into two groups" with "these pairs must be apart" | Bipartite graph check |
| Pairs given as an edge list with labels 1 to n | Build an adjacency list first, sized n + 1 |
| Some people may have no dislikes | The graph can be disconnected, so start from every uncoloured person |

---

## 3. Understand the Problem

Turn people into nodes and every dislike pair into an edge. A valid split puts the two ends of each edge into different groups, which is exactly a two colouring of the graph. In each connected part of the graph, once we put one person into group 0, the group of everyone they dislike is forced, and so on outward. So we never really choose; we propagate and look for a contradiction.

> **Analogy: Two Rival Camps**
> 
> Picture a summer camp with two cabins. If Alice is in cabin A, everyone who dislikes her must go to cabin B, everyone who dislikes them goes back to A, and so on. The plan fails only if two people who dislike each other are forced into the same cabin, which happens when the dislikes form a loop of odd length.

---

## 4. Understand with Examples

### Example: n = 4, dislikes = [[1,2],[1,3],[2,4]]

Put 1 in group 0. Then 2 and 3 go to group 1, and 4, who dislikes 2, goes to group 0. Groups {1, 4} and {2, 3}: true.

### Example: n = 3, dislikes = [[1,2],[1,3],[2,3]]

Put 1 in group 0, so 2 and 3 go to group 1. But 2 and 3 dislike each other: false.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The answer only depends on the graph of dislikes, not on the labels.  
>   
> Observation 2: Inside a connected part, one person's group forces everyone else's group.  
>   
> Observation 3: A conflict appears exactly when the dislikes contain a cycle of odd length, like the triangle in example 2.

So the task is a bipartite check, done in O(n + m) with one traversal per component.

---

## 6. Brute Force Solution

Place people 1, 2, ..., n one by one. For each person try group 0 and then group 1, accepting a group only when nobody already placed there dislikes them, and backtrack when both groups fail.

**python**

```python
def possible_bipartition(n, dislikes):
    adj = [[] for _ in range(n + 1)]
    for a, b in dislikes:
        adj[a].append(b)
        adj[b].append(a)
    group = [-1] * (n + 1)

    def place(p):
        if p > n:
            return True
        for g in (0, 1):
            if all(group[q] != g for q in adj[p]):
                group[p] = g
                if place(p + 1):
                    return True
                group[p] = -1
        return False

    return place(1)
```

**java**

```java
import java.util.*;

class Solution {
    private List<List<Integer>> adj;
    private int[] group;
    private int n;

    private boolean place(int p) {
        if (p > n) return true;
        for (int g = 0; g < 2; g++) {
            boolean ok = true;
            for (int q : adj.get(p)) {
                if (group[q] == g) {
                    ok = false;
                    break;
                }
            }
            if (!ok) continue;
            group[p] = g;
            if (place(p + 1)) return true;
            group[p] = -1;
        }
        return false;
    }

    public boolean possibleBipartition(int n, int[][] dislikes) {
        this.n = n;
        adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
        for (int[] d : dislikes) {
            adj.get(d[0]).add(d[1]);
            adj.get(d[1]).add(d[0]);
        }
        group = new int[n + 1];
        Arrays.fill(group, -1);
        return place(1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    vector<vector<int>> adj;
    vector<int> group;
    int n;

    bool place(int p) {
        if (p > n) return true;
        for (int g = 0; g < 2; g++) {
            bool ok = true;
            for (int q : adj[p]) {
                if (group[q] == g) {
                    ok = false;
                    break;
                }
            }
            if (!ok) continue;
            group[p] = g;
            if (place(p + 1)) return true;
            group[p] = -1;
        }
        return false;
    }

public:
    bool possibleBipartition(int n, vector<vector<int>>& dislikes) {
        this->n = n;
        adj.assign(n + 1, {});
        for (auto& d : dislikes) {
            adj[d[0]].push_back(d[1]);
            adj[d[1]].push_back(d[0]);
        }
        group.assign(n + 1, -1);
        return place(1);
    }
};
```

### Why the code is written this way

- Every split of the people can be produced by the recursion, so a valid split is found if it exists.
- A group is rejected only when someone already in it dislikes the new person, so a completed placement is always valid.
- When all branches fail, no split into two groups works.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^n * (n + m)) in the worst case.  
> **Space:** O(n + m) for the adjacency list, the groups and the recursion depth.

**Limitation:** with n up to 2000 the search can branch on almost every person. It ignores the fact that one placement forces all the others in the same connected part.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build the adjacency list. For each person who has no group yet, put them in group 0 and run an iterative DFS with a stack. When a person u is popped, every disliked person v without a group goes to group 1 - group[u] and is pushed. If some v is already in the same group as u, return false at once. After all people are placed without a conflict, return true. An explicit stack avoids deep recursion on long chains of dislikes.

Two colouring of the dislike graph with an iterative DFS gives the answer in O(n + m).

---

## 9. Optimized Solution

### Dry run for n = 4, dislikes = [[1,2],[1,3],[2,4]]

| Pop | Disliked people | Action | Stack after | Groups of 1, 2, 3, 4 |
|---|---|---|---|---|
| start | - | person 1 goes to group 0 | [1] | 0, -, -, - |
| 1 | 2, 3 | 2 and 3 go to group 1, push both | [2, 3] | 0, 1, 1, - |
| 3 | 1 | 1 is in the other group, fine | [2] | 0, 1, 1, - |
| 2 | 1, 4 | 1 is fine; 4 goes to group 0, push 4 | [4] | 0, 1, 1, 0 |
| 4 | 2 | 2 is in the other group, fine | [] | 0, 1, 1, 0 |
| end | - | persons 2, 3, 4 already placed, no conflict | - | true, groups {1, 4} and {2, 3} |

**python**

```python
def possible_bipartition(n, dislikes):
    adj = [[] for _ in range(n + 1)]
    for a, b in dislikes:
        adj[a].append(b)
        adj[b].append(a)
    group = [-1] * (n + 1)
    for start in range(1, n + 1):
        if group[start] != -1:
            continue
        group[start] = 0
        stack = [start]
        while stack:
            u = stack.pop()
            for v in adj[u]:
                if group[v] == -1:
                    group[v] = 1 - group[u]
                    stack.append(v)
                elif group[v] == group[u]:
                    return False
    return True
```

**java**

```java
import java.util.*;

class Solution {
    public boolean possibleBipartition(int n, int[][] dislikes) {
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
        for (int[] d : dislikes) {
            adj.get(d[0]).add(d[1]);
            adj.get(d[1]).add(d[0]);
        }
        int[] group = new int[n + 1];
        Arrays.fill(group, -1);
        ArrayDeque<Integer> stack = new ArrayDeque<>();
        for (int start = 1; start <= n; start++) {
            if (group[start] != -1) continue;
            group[start] = 0;
            stack.push(start);
            while (!stack.isEmpty()) {
                int u = stack.pop();
                for (int v : adj.get(u)) {
                    if (group[v] == -1) {
                        group[v] = 1 - group[u];
                        stack.push(v);
                    } else if (group[v] == group[u]) {
                        return false;
                    }
                }
            }
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool possibleBipartition(int n, vector<vector<int>>& dislikes) {
        vector<vector<int>> adj(n + 1);
        for (auto& d : dislikes) {
            adj[d[0]].push_back(d[1]);
            adj[d[1]].push_back(d[0]);
        }
        vector<int> group(n + 1, -1);
        vector<int> stack;
        for (int start = 1; start <= n; start++) {
            if (group[start] != -1) continue;
            group[start] = 0;
            stack.push_back(start);
            while (!stack.empty()) {
                int u = stack.back();
                stack.pop_back();
                for (int v : adj[u]) {
                    if (group[v] == -1) {
                        group[v] = 1 - group[u];
                        stack.push_back(v);
                    } else if (group[v] == group[u]) {
                        return false;
                    }
                }
            }
        }
        return true;
    }
};
```

### Why This Works

In each connected part, the group of the first person decides every other group, and choosing the other group for the first person just swaps the two groups. So a conflict in the forced assignment means that no assignment of that part works. If the DFS ends with no conflict, every dislike pair was checked and its two people are in different groups. Different connected parts do not interact, so they are handled one after another.

> **Time and Space Complexity**
> 
> **Time:** O(n + m), every person is placed once and every dislike pair is checked from both ends.  
> **Space:** O(n + m) for the adjacency list, the groups and the stack.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Backtracking over every split | O(2^n * (n + m)) | O(n + m) | Exponential, only for tiny inputs. |
| BFS two colouring | O(n + m) | O(n + m) | Equally good. |
| Union find: join everyone a person dislikes, then check the person against that set | O((n + m) * alpha(n)) | O(n + m) | Good alternative. |
| Iterative DFS two colouring | O(n + m) | O(n + m) | Recommended. |

---

## 11. Key Takeaways

Whenever people, tasks or nodes must go into two groups with some pairs kept apart, model the pairs as edges and run a bipartite check by two colouring.

### Common Mistakes

- Sizing arrays as n when labels go from 1 to n.
- Adding each dislike edge in only one direction, so a conflict is never seen from the other end.
- Only starting from person 1 and missing people in other connected parts.
- Using recursive DFS in Python on a chain of 2000 people without raising the recursion limit.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No dislikes at all | true, everyone can go into one group. |
| A single person | true. |
| A triangle of dislikes | false. |
| An odd cycle of length 5 | false. |
| An even cycle | true, groups alternate around it. |

### Interview Tips

Say early that this is Is Graph Bipartite in disguise. Interviewers like to see that you reduce the story to a known graph property before you code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"split into k groups"**, think: for k = 2 it is this linear check, but for k >= 3 it becomes graph colouring, which is NP hard, so only backtracking or special structure helps.

### Interview Follow-up Questions

- How would you return the two groups themselves?
- Can you solve it with union find instead of a traversal?
- What if you must also keep the two groups as close in size as possible?

### Pattern Connections

- Is Graph Bipartite? (the same check on an adjacency list).
- Divide Nodes Into the Maximum Number of Groups (bipartite check plus BFS depth).
- Number of Provinces (traversing every connected component).

> **Complexity Summary**
> 
> Backtracking over splits is exponential; two colouring the dislike graph with DFS or BFS takes O(n + m) time and space.

---

## 12. Final Summary

- **Pattern:** bipartite check by two colouring.
- **Step 1:** build an undirected adjacency list of size n + 1.
- **Step 2:** colour every uncoloured person, neighbours get the opposite group, a clash means false.
- **Time:** O(n + m); **Space:** O(n + m).

---

# Practice in the code editor

## Problem

We want to split a group of n people (labeled from 1 to n) into two groups of any size. Each person may dislike some other people, and they should not go into the same group.

Given the integer n and the array dislikes where dislikes[i] = [ai, bi] indicates that the person labeled ai does not like the person labeled bi, return true if it is possible to split everyone into two groups in this way.

A group may also be empty, and a person with no dislikes can go into either group.

Input format: the first line has n and m, where m is the number of dislike pairs. Each of the next m lines has two integers ai and bi. When m is 0 there are no pair lines.

Output format: print true if everyone can be split into two groups with no dislike pair inside a group, otherwise false.

## Examples

**Example 1**

```
Input:  n = 4, dislikes = [[1,2],[1,3],[2,4]]
Output: true
```

The first group has [1,4], and the second group has [2,3].
**Example 2**

```
Input:  n = 3, dislikes = [[1,2],[1,3],[2,3]]
Output: false
```

We need at least 3 groups to divide them. We cannot put them in two groups.

## Constraints

- `1 <= n <= 2000`
- `0 <= dislikes.length <= 10^4`
- `dislikes[i].length == 2`
- `1 <= ai < bi <= n`
- `All the pairs of dislikes are unique.`

## Hints

<details><summary>Hint 1</summary>

Build a graph with one node per person and an undirected edge for each dislike pair.

</details>

<details><summary>Hint 2</summary>

Splitting into two groups with no edge inside a group means the graph must be bipartite.

</details>

<details><summary>Hint 3</summary>

Colour each uncoloured person with BFS or DFS, giving every neighbour the opposite group, and stop as soon as two people who dislike each other land in the same group.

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
4 3
1 2
1 3
2 4
```

Expected output:

```
true
```
**Test 2**

Input:

```
3 3
1 2
1 3
2 3
```

Expected output:

```
false
```

