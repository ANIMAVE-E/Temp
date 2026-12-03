# Rumor

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: graph-theory, dfs, bfs · Category: Graph Theory Bfs Dfs

> Find the minimum total gold to bribe characters so a rumor spreads to everyone, using connected component detection and a minimum-cost-per-component sum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-893c-rumor  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-893c-rumor

## Problem Statement

A settlement has a given number of characters, some of whom are friends with each other, sharing any information they hear for free with their friends. Bribing a specific character to start spreading a rumor costs a given amount of gold, after which the rumor spreads freely to every friend, then their friends, and so on. Find the minimum total gold needed to ensure every single character eventually hears the rumor.

![Bribing just 1 character within a tightly connected friend group is enough for the rumor to spread freely to every other character in that same group.](../images/cf-893c-rumor/1786341403890-343115299.png)

*Bribing just 1 character within a tightly connected friend group is enough for the rumor to spread freely to every other character in that same group.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total gold needed to bribe characters so that a rumor eventually reaches every character through free friendship connections. |
| Input | The number of characters, the number of friendship pairs, the bribe cost for every character, and the friendship pairs themselves. |
| Output | A single integer, the minimum total gold required. |
| Constraints | Up to 1e5 characters and up to 1e5 friendship pairs, with bribe costs as non negative integers. |
| Requirements | Once any character within a connected friend group is bribed, the rumor reaches every other character in that same group for free. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Connected component detection through depth first search or breadth first search, summing the minimum bribe cost found independently within each separate component. |
| Difficulty | Beginner |
| Tags | Graph Theory, DFS, BFS |
| Interview Focus | Recognizing that bribing any single character within a connected friend group is sufficient for the rumor to reach every other character in that same group for free, meaning the optimal strategy always bribes exactly the cheapest character within each independent connected component. |

---

## Understand the Problem

Since friends share the rumor with each other for free once any 1 of them hears it, every character within the same connected friendship group will eventually learn the rumor as soon as a single bribe is paid anywhere within that same group. This means there is never any benefit to bribing more than 1 character within a single connected group, and the optimal choice is always to bribe whichever character within that group demands the least gold. Applying this reasoning independently to every separate connected group and summing their individual minimum bribe costs gives the overall minimum total gold required.

> **A Simple Way to Picture This**
> 
> Picture every tightly connected friend circle only ever needing 1 single bribed member to eventually inform the entire circle for free. The cheapest total strategy is simply to find the least expensive member within every separate circle and pay only that amount for each one.

---

## Understand with Examples

### Example: 5 characters with costs 2, 5, 3, 4, 8 and friendships 1 to 4 and 4 to 5

Characters 1, 4, and 5 form 1 connected friend group, within which the cheapest bribe cost is 2, belonging to character 1. Characters 2 and 3 each form their own isolated groups, requiring their own individual bribe costs of 5 and 3 respectively, since no free connection links them to anyone else. Summing the cheapest cost from each of these 3 separate groups gives 2 plus 5 plus 3, which equals 10, matching the expected answer.

![Summing the minimum bribe cost found independently within every separate connected friend group gives the total minimum gold required.](../images/cf-893c-rumor/1786341406509-26899781.png)

*Summing the minimum bribe cost found independently within every separate connected friend group gives the total minimum gold required.*

### Example: 10 characters with no friendships at all

Since no character is connected to any other, every single character forms its own isolated group, requiring every individual character to be bribed separately, giving a total equal to the sum of every individual bribe cost.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: once any character within a connected friend group is bribed, the rumor spreads for free to every other character within that exact same group.  
>   
> Observation 2: there is never any benefit to bribing more than 1 character within the same connected group, since additional bribes within an already informed group provide no further value.  
>   
> Observation 3: the optimal single bribe within a given group is always its cheapest member, since paying any more than necessary within that group only wastes gold.  
>   
> Observation 4: since different connected groups never share information with each other for free, each group must be handled completely independently, requiring its own separate minimum bribe.  
>   
> Observation 5: finding every connected group and its cheapest member efficiently is a standard task solvable directly through depth first search or breadth first search.

![Finding every connected friend group and summing each group's cheapest bribe cost directly gives the minimum total gold required.](../images/cf-893c-rumor/1786341408473-670818796.png)

*Finding every connected friend group and summing each group's cheapest bribe cost directly gives the minimum total gold required.*

This turns the problem into finding every connected component of the friendship graph, identifying the minimum cost character within each one, and summing these minimum costs across every component.

---

## Brute Force Solution

A more roundabout way to solve this is to consider every possible subset of characters to bribe, simulating how the rumor spreads from that subset, and checking whether every character ends up informed, tracking the cheapest such subset found.

### Step by step algorithm

- Generate every possible subset of characters as a candidate set to bribe.
- For each candidate subset, simulate the free spreading of the rumor starting from every bribed character in that subset.
- Check whether every single character ends up informed after this simulated spreading.
- Track the cheapest total bribe cost among every subset that successfully informs everyone.

![Checking every possible subset of characters to bribe works correctly but grows exponentially with the total character count, becoming completely impractical for anything beyond a small number of characters.](../images/cf-893c-rumor/1786341410396-380452496.png)

*Checking every possible subset of characters to bribe works correctly but grows exponentially with the total character count, becoming completely impractical for anything beyond a small number of characters.*

**python**

```python
def brute_force(n, costs, edges):
    from itertools import combinations

    adj = [[] for _ in range(n + 1)]
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)

    def spreads_to_everyone(bribed):
        informed = set(bribed)
        stack = list(bribed)
        while stack:
            u = stack.pop()
            for v in adj[u]:
                if v not in informed:
                    informed.add(v)
                    stack.append(v)
        return len(informed) == n

    best = float('inf')
    people = list(range(1, n + 1))
    for size in range(1, n + 1):
        for subset in combinations(people, size):
            if spreads_to_everyone(subset):
                cost = sum(costs[p] for p in subset)
                best = min(best, cost)
    return best
```

**java**

```java
static long bruteForce(int n, long[] costs, int[][] edges) {
    // Try every possible subset of characters to bribe,
    // simulate the spreading, and track the cheapest
    // subset that informs everyone.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, vector<long long>& costs, vector<pair<int,int>>& edges) {
    // Try every possible subset of characters to bribe,
    // simulate the spreading, and track the cheapest
    // subset that informs everyone.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible subset of characters is generated as a candidate bribe set.
- A simulation spreads the rumor from every bribed character to check whether the entire population becomes informed.
- The cheapest successful subset found across every possibility is tracked as the final answer.

---

## Analyze the Brute Force

This method is correct, but examining every possible subset of characters leads to a running time that grows exponentially with the total character count, which becomes completely impractical given this problem's limit of up to 1e5 characters.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of character count), from examining every possible subset directly.  
> Space: O(character count plus friendship count) for the adjacency structure.

Since bribing more than 1 character within the same connected group never provides any benefit, there is no need to ever consider subsets containing multiple characters from the same group.

---

## Optimize the Solution

Find every connected component of the friendship graph using depth first search or breadth first search, and sum the minimum bribe cost found independently within each separate component.

- Build an adjacency structure representing every given friendship connection.
- Traverse the graph using depth first search or breadth first search, identifying every connected component.
- For every component, determine the minimum bribe cost among its members.
- Sum these minimum costs across every component to get the final answer.

---

## Optimized Solution

### Dry run for 10 characters with costs 1,6,2,7,3,8,4,9,5,10 and friendships forming 5 separate pairs

Each of the 5 given friendship pairs forms its own separate connected component of exactly 2 members. Taking the cheaper member's cost within each pair gives 1, 2, 3, 4, and 5 respectively. Summing these 5 minimum costs together gives 1 plus 2 plus 3 plus 4 plus 5, which equals 15, exactly matching the expected answer.

### Why This Works

Since friendship connections spread the rumor for free within a connected group once any 1 member is bribed, there is never any reason to bribe more than 1 member per group, and choosing the cheapest available member within each group always minimizes that group's individual contribution to the total cost. Because separate connected components never share information for free with each other, every component's minimum cost decision is fully independent of every other component's decision, making a simple sum of independently computed minimums the exact global optimum.

![Since separate connected components never share information for free, each component's minimum cost decision is fully independent, making a simple summed minimum the exact global optimum.](../images/cf-893c-rumor/1786341412615-787143653.png)

*Since separate connected components never share information for free, each component's minimum cost decision is fully independent, making a simple summed minimum the exact global optimum.*

### Code walkthrough

**python**

```python
def solve(n, costs, edges):
    adj = [[] for _ in range(n + 1)]
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)

    visited = [False] * (n + 1)
    total = 0

    for start in range(1, n + 1):
        if visited[start]:
            continue
        stack = [start]
        visited[start] = True
        min_cost = costs[start]
        while stack:
            u = stack.pop()
            min_cost = min(min_cost, costs[u])
            for v in adj[u]:
                if not visited[v]:
                    visited[v] = True
                    stack.append(v)
        total += min_cost

    return total
```

**java**

```java
static long solve(int n, long[] costs, int[][] edges) {
    List<List<Integer>> adj = new ArrayList<>();
    for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
    for (int[] e : edges) {
        adj.get(e[0]).add(e[1]);
        adj.get(e[1]).add(e[0]);
    }

    boolean[] visited = new boolean[n + 1];
    long total = 0;
    for (int start = 1; start <= n; start++) {
        if (visited[start]) continue;
        Deque<Integer> stack = new ArrayDeque<>();
        stack.push(start);
        visited[start] = true;
        long minCost = costs[start];
        while (!stack.isEmpty()) {
            int u = stack.pop();
            minCost = Math.min(minCost, costs[u]);
            for (int v : adj.get(u)) {
                if (!visited[v]) {
                    visited[v] = true;
                    stack.push(v);
                }
            }
        }
        total += minCost;
    }
    return total;
}
```

**cpp**

```cpp
long long solve(int n, vector<long long>& costs, vector<pair<int,int>>& edges) {
    vector<vector<int>> adj(n + 1);
    for (auto& [a, b] : edges) {
        adj[a].push_back(b);
        adj[b].push_back(a);
    }

    vector<bool> visited(n + 1, false);
    long long total = 0;
    for (int start = 1; start <= n; start++) {
        if (visited[start]) continue;
        vector<int> stack = {start};
        visited[start] = true;
        long long minCost = costs[start];
        while (!stack.empty()) {
            int u = stack.back(); stack.pop_back();
            minCost = min(minCost, costs[u]);
            for (int v : adj[u]) {
                if (!visited[v]) {
                    visited[v] = true;
                    stack.push_back(v);
                }
            }
        }
        total += minCost;
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since every character and every friendship connection is examined only a constant number of times during the traversal, this approach already runs in time directly proportional to the total character count plus the friendship count, matching the theoretical lower bound since every character and every friendship must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every connected component and its cheapest member is correctly identified, summing these minimum costs is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every possible bribe subset) | O(2 to the power of character count) | O(character count plus friendship count) | Correct but completely impractical given the problem's constraints. |
| Optimized (minimum cost per connected component) | O(character count plus friendship count) | O(character count plus friendship count) | The expected answer, exploiting free information spreading within each connected group. |

---

## Key Takeaways

The core idea is that bribing more than 1 character within the same connected friend group never provides any benefit, since 1 bribe already informs the entire group for free, making the optimal total simply the sum of the cheapest member's cost found independently within every separate connected component.

### Common Mistakes

- Attempting to bribe multiple characters within the same connected group, unnecessarily increasing the total cost.
- Forgetting to treat every connected component completely independently, since information never spreads for free between separate groups.
- Using an inefficient traversal that revisits already visited characters, risking a much slower running time on larger inputs.
- Forgetting to handle isolated characters correctly, which each require their own individual bribe cost as their own separate group of size 1.

### Edge Cases

| Case | Detail |
|---|---|
| No friendships given at all | Correctly requires bribing every single character individually, since each forms its own isolated group. |
| Every character connected into 1 single giant friend group | Correctly requires bribing only the single cheapest character across the entire population. |
| A character with a bribe cost of 0 | Correctly handled, since a free bribe is simply the minimum possible cost for its entire connected group. |
| Only a single character with no friends | Correctly requires bribing exactly that 1 character, matching its own individual cost. |

### Interview Tips

This problem rewards recognizing that free information spreading within a connected group completely decouples the decision making across different groups, turning a seemingly complex optimization into a simple sum of independently computed minimums. Clearly explaining why bribing more than 1 character per group is always wasteful demonstrates a clean, well justified greedy argument.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if bribing a character also gave a discount to their direct friends, think about how the clean independence between components would break down, requiring a more general optimization approach.  
>   
> If they say can you solve this using a union find structure instead of depth first search, think about tracking each component's minimum cost directly within the union find structure as components are merged.  
>   
> If they say what if some characters refused to spread the rumor even after hearing it, think about how those specific characters would need to be excluded from the free spreading step entirely, requiring a modified traversal.

### Interview Follow up Questions

- Can you solve this using a union find structure instead of depth first search, tracking minimum costs as components merge?
- What would change if bribing a character also gave a discount to their direct friends?
- How would this approach need to change if some characters refused to spread the rumor even after hearing it?
- Why is it never beneficial to bribe more than 1 character within the same connected friend group?

### Pattern Connections

- Connected component analysis, a foundational technique across countless graph theory problems involving grouping and reachability.
- Minimum cost representative selection within independent groups, a recurring greedy pattern whenever free spreading within a group decouples decisions across groups.
- Depth first search and breadth first search based traversal, essential foundational techniques for exploring and grouping elements in any graph structure.

> **Complexity Summary**
> 
> The optimized method runs in O(character count plus friendship count) time using a single traversal, with O(character count plus friendship count) additional space for the adjacency structure.

---

## Final Summary

- Pattern: connected component detection with a minimum cost sum computed independently per component.
- Core Idea: bribing the cheapest character within each connected friend group is always optimal, since 1 bribe informs the entire group for free.
- Time: O(character count plus friendship count) for the optimized traversal, compared to O(2 to the power of character count) for the brute force subset search.
- Space: O(character count plus friendship count) for the adjacency structure and visited tracking.
- Most Important Observation: separate connected components never share information for free, making their minimum cost decisions fully independent of each other.
- Interview Difficulty: beginner, a clean introduction to connected component based greedy optimization.
- One line memory trick: find every connected component and sum the cheapest member's cost from each one.

---

# Practice in the code editor

## Problem

Vova promised himself that he would never play computer games... But recently Firestorm, a well known game developing company, published their newest game, World of Farcraft, and it became really popular. Of course, Vova started playing it.

Now he tries to solve a quest. The task is to come to a settlement named Overcity and spread a rumor in it.

Vova knows that there are n characters in Overcity. Some characters are friends to each other, and they share information they got. Also Vova knows that he can bribe each character so he or she starts spreading the rumor: the i-th character wants c_i gold in exchange for spreading the rumor. When a character hears the rumor, he tells it to all his friends, and they start spreading the rumor to their friends (for free), and so on.

The quest is finished when all n characters know the rumor. What is the minimum amount of gold Vova needs to spend in order to finish the quest?

Notes:
- Friendship is mutual, and the rumor spreads along any chain of friendships.
- A character with cost 0 can be bribed for free.
- The total can exceed the range of a 32 bit integer.

Input format:
The first line contains two integers n and m separated by a space: the number of characters and the number of pairs of friends. The second line contains n integers c_1, c_2, ..., c_n, the amount of gold each character wants. Each of the next m lines contains two integers x and y, meaning that characters x and y are friends. Each pair is listed at most once.

Output format:
Print a single integer, the minimum amount of gold Vova has to spend so that all n characters know the rumor.

## Examples

**Example 1**

```
Input:  n = 5, m = 2, c = [2,5,3,4,8], friends = [[1,4],[4,5]]
Output: 10
```

Characters 1, 4 and 5 are connected, so bribing character 1 for 2 gold reaches all of them. Characters 2 and 3 have no friends, so both must be bribed for 5 and 3 gold. The total is 2 + 5 + 3 = 10.
**Example 2**

```
Input:  n = 10, m = 0, c = [1,2,3,4,5,6,7,8,9,10]
Output: 55
```

Nobody has friends, so every character must be bribed: 1 + 2 + ... + 10 = 55.
**Example 3**

```
Input:  n = 10, m = 5, c = [1,6,2,7,3,8,4,9,5,10], friends = [[1,2],[3,4],[5,6],[7,8],[9,10]]
Output: 15
```

There are five pairs of friends. In each pair Vova bribes the cheaper character: 1, 2, 3, 4 and 5 gold, for a total of 15.

## Constraints

- `1 <= n <= 10^5`
- `0 <= m <= 10^5`
- `0 <= c_i <= 10^9`
- `1 <= x, y <= n and x != y`
- `Each pair of friends is listed at most once`

## Hints

<details><summary>Hint 1</summary>

Bribing one character in a connected group informs the whole group for free.

</details>

<details><summary>Hint 2</summary>

Find every connected component using DFS or BFS.

</details>

<details><summary>Hint 3</summary>

Sum the minimum cost found independently within each component.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<long long> costs(n + 1);
    for (int i = 1; i <= n; i++) cin >> costs[i];
    vector<pair<int,int>> edges(m);
    for (auto &e : edges) cin >> e.first >> e.second;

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
        int n = sc.nextInt(), m = sc.nextInt();
        long[] costs = new long[n + 1];
        for (int i = 1; i <= n; i++) costs[i] = sc.nextLong();
        int[][] edges = new int[m][2];
        for (int i = 0; i < m; i++) {
            edges[i][0] = sc.nextInt();
            edges[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    costs = [0] + list(map(int, input().split()))
    edges = [tuple(map(int, input().split())) for _ in range(m)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m] = lines[idx++].split(' ').map(Number);
const costs = [0, ...lines[idx++].split(' ').map(Number)];
const edges = [];
for (let i = 0; i < m; i++) edges.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 2
2 5 3 4 8
1 4
4 5
```

Expected output:

```
10
```
**Test 2**

Input:

```
10 0
1 2 3 4 5 6 7 8 9 10
```

Expected output:

```
55
```
**Test 3**

Input:

```
10 5
1 6 2 7 3 8 4 9 5 10
1 2
3 4
5 6
7 8
9 10
```

Expected output:

```
15
```

