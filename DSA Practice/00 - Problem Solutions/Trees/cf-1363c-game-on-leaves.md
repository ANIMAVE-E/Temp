# Game On Leaves

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: game-theory, trees, combinatorics · Category: Trees

> Determine the winner of an alternating leaf-removal game on a tree where capturing a special vertex wins, using a starting connection count and parity check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1363c-game-on-leaves  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1363c-game-on-leaves

## Problem Statement

2 players take turns on a tree with n vertices, 1 of which is marked as special. On each turn, a player removes any current leaf, a vertex with at most 1 remaining connection, along with its edge. Whichever player removes the special vertex wins the game. The first player always moves first, and both players play optimally. Determine the winner.

![Players alternately strip away leaves from the tree, and whoever manages to remove the specially marked vertex wins the game.](../images/cf-1363c-game-on-leaves/1786435804114-160119325.png)

*Players alternately strip away leaves from the tree, and whoever manages to remove the specially marked vertex wins the game.*

| Field | Detail |
|---|---|
| Problem Summary | Determine which of 2 players, alternately removing leaves from a tree, wins by being the one to remove a specially marked vertex. |
| Input | The number of vertices, the marked vertex, and the tree's edges. |
| Output | The name of the winning player. |
| Constraints | The tree stays small enough that a direct game simulation could technically run, but a closed form rule answers it instantly. |
| Requirements | Both players always play optimally, and the game always ends with someone removing the special vertex. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Game theory parity argument, recognizing that a tree with more than 1 vertex always offers a leaf other than the special one, letting the total move count and the special vertex's own starting connections fully determine the winner. |
| Difficulty | Beginner |
| Tags | Game Theory, Trees, Combinatorics |
| Interview Focus | Recognizing that many alternating removal games on trees reduce to a simple parity and structural check, once a key invariant about the number of leaves available at every step is identified. |

---

## Understand the Problem

Since any tree with more than 1 vertex is guaranteed to have at least 2 leaves, and the special vertex can only ever be 1 of them, there is always some other leaf available to remove as long as more than 1 vertex remains, meaning neither player is ever stuck without a move until the very end. This structural guarantee is what makes the winner determined entirely by 2 simple factors, how many connections the special vertex starts with, and whether the total number of vertices is even or odd.

> **A Simple Way to Picture This**
> 
> Picture peeling leaves off a tree 1 at a time, since there are always at least 2 loose ends to pick from until almost nothing remains, the special vertex only becomes forced into being the sole remaining option very late in the game.

---

## Understand with Examples

### Example: 3 vertices, special vertex with 2 connections

With the special vertex sitting at the center of a star connecting to both other vertices, the first player is forced to remove 1 of those 2 outer vertices, since the special vertex itself is not yet a leaf. This leaves a simple 2 vertex chain where the special vertex has now become a leaf, letting the second player remove it and win.

![Whether the special vertex starts with 1 connection or several, combined with whether the total vertex count is even or odd, fully determines the winner.](../images/cf-1363c-game-on-leaves/1786435806202-506365572.png)

*Whether the special vertex starts with 1 connection or several, combined with whether the total vertex count is even or odd, fully determines the winner.*

### Example: 3 vertices, special vertex with only 1 connection

With the special vertex already touching only 1 other vertex from the very start, it is already a leaf, letting the first player remove it immediately on the very first move and win right away.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a tree with more than 1 vertex always has at least 2 leaves, so a leaf other than the special vertex is always available until very few vertices remain.  
>   
> Observation 2: if the special vertex already starts with at most 1 connection, it is already a leaf, and the first player can simply remove it immediately to win right away.  
>   
> Observation 3: if the special vertex starts with 2 or more connections, it cannot be removed immediately, and the game must first strip away enough of its neighbors before it ever becomes a leaf.  
>   
> Observation 4: once the total vertex count's parity is factored in alongside this starting connection count, the exact turn on which the special vertex first becomes removable, and therefore who takes it, becomes fully determined.  
>   
> Observation 5: this reduces the entire problem to checking just 2 simple facts about the input, without ever needing to simulate the game itself.

![A tree always keeps at least 1 non special leaf available until nearly the end, which is exactly what pins down the winner using only 2 simple checks.](../images/cf-1363c-game-on-leaves/1786435807919-257927753.png)

*A tree always keeps at least 1 non special leaf available until nearly the end, which is exactly what pins down the winner using only 2 simple checks.*

This turns the problem into checking the special vertex's starting connection count and the total vertex count's parity.

---

## Brute Force Solution

A brute force approach might simulate the entire game directly, exploring every possible sequence of leaf removals both players could make, and determining through this exhaustive search which player can always force a win.

### Step by step algorithm

- From the current tree state, find every vertex that is currently a leaf.
- If the special vertex is currently a leaf, the player about to move can win immediately by taking it.
- Otherwise, try removing each available leaf 1 at a time, and recursively determine whether the resulting position is a loss for the opponent.
- The current player wins if at least 1 such choice leads to a losing position for the opponent.
- Repeat this reasoning recursively until the winner of the entire game is determined.

![Exploring every possible sequence of leaf removals directly repeats work that a simple structural and parity check would avoid entirely.](../images/cf-1363c-game-on-leaves/1786435809670-760084207.png)

*Exploring every possible sequence of leaf removals directly repeats work that a simple structural and parity check would avoid entirely.*

**python**

```python
def brute_force(n, x, adj):
    from functools import lru_cache

    def leaves_of(vertices, degree):
        return [v for v in vertices if degree[v] <= 1]

    def win(vertices, degree):
        current_leaves = leaves_of(vertices, degree)
        if x in current_leaves:
            return True
        for leaf in current_leaves:
            new_vertices = vertices - {leaf}
            new_degree = dict(degree)
            del new_degree[leaf]
            for neighbor in adj[leaf]:
                if neighbor in new_degree:
                    new_degree[neighbor] -= 1
            if not win(new_vertices, new_degree):
                return True
        return False

    vertices = set(range(1, n + 1))
    degree = {v: len(adj[v]) for v in vertices}
    return "Ayush" if win(vertices, degree) else "Ashish"
```

**java**

```java
static String bruteForce(int n, int x, List<List<Integer>> adj) {
    // Explore every possible sequence of leaf removals directly,
    // far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "Ayush";
}
```

**cpp**

```cpp
string bruteForce(int n, int x, vector<vector<int>>& adj) {
    // Explore every possible sequence of leaf removals directly,
    // far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "Ayush";
}
```

### Why the code is written this way

- Every possible sequence of moves is explored directly, guaranteeing correctness by exhaustive game search.
- Checking whether the special vertex is currently a leaf before recursing matches the problem's own win condition exactly.
- This approach works correctly on tiny trees, but the number of possible game states grows explosively as the tree grows.

---

## Analyze the Brute Force

Exploring every possible sequence of leaf removals means the total number of game states grows explosively with the tree's size, which becomes impractical well before any meaningfully sized tree, especially since the structural guarantee that a non special leaf is always available until very late in the game already pins down the winner through a simple direct check.

> **Time and Space Complexity**
> 
> Time: exponential in the number of vertices, from exploring every possible game state.  
> Space: exponential, for tracking visited states.

This motivates checking the special vertex's starting connection count and the total vertex count's parity directly instead.

---

## Optimize the Solution

Count how many edges directly touch the special vertex. If this count is at most 1, the first player wins directly. Otherwise, check whether the total number of vertices is odd or even, since this parity, combined with the special vertex needing at least 2 of its neighbors removed first, determines which player ends up forced to take it.

![Checking the special vertex's starting connection count alongside the total vertex count's parity replaces simulating the entire game.](../images/cf-1363c-game-on-leaves/1786435811355-737399798.png)

*Checking the special vertex's starting connection count alongside the total vertex count's parity replaces simulating the entire game.*

- Count how many edges are directly connected to the special vertex.
- If this count is at most 1, report the first player as the winner immediately.
- Otherwise, check whether the total number of vertices is odd.
- If it is odd, report the second player as the winner.
- If it is even, report the first player as the winner.

---

## Optimized Solution

### Dry run for 3 vertices, special vertex with 2 connections

The special vertex starts with 2 connections, more than 1, so the count check alone does not decide it. The total vertex count, 3, is odd, so the second player is reported as the winner, matching the earlier walkthrough exactly.

### Why This Works

Since a tree with more than 1 vertex always has at least 1 leaf other than the special vertex, and the special vertex only ever becomes removable once enough of its own neighbors have been stripped away, a special vertex already starting with at most 1 connection can always be grabbed immediately by the first player, while a special vertex starting with more connections forces the game to progress through a predictable number of forced removals first, and the parity of the total vertex count then exactly determines whose turn lands on the moment it finally becomes a leaf.

### Code walkthrough

**python**

```python
def solve(n, x, edges):
    degree_x = sum(1 for a, b in edges if a == x or b == x)

    if degree_x <= 1:
        return "Ayush"
    return "Ashish" if n % 2 == 1 else "Ayush"
```

**java**

```java
static String solve(int n, int x, int[][] edges) {
    int degreeX = 0;
    for (int[] e : edges) {
        if (e[0] == x || e[1] == x) degreeX++;
    }

    if (degreeX <= 1) return "Ayush";
    return (n % 2 == 1) ? "Ashish" : "Ayush";
}
```

**cpp**

```cpp
string solve(int n, int x, vector<pair<int,int>>& edges) {
    int degreeX = 0;
    for (auto& [a, b] : edges) {
        if (a == x || b == x) degreeX++;
    }

    if (degreeX <= 1) return "Ayush";
    return (n % 2 == 1) ? "Ashish" : "Ayush";
}
```

---

## Further Optimization (If Possible)

Since counting the special vertex's connections and checking the total vertex count's parity both take only a small, direct amount of work, this approach already runs about as fast as possible, dominated only by the unavoidable cost of reading the input edges once.

> **Why There Is Only One Real Rule Here**
> 
> Every edge touching the special vertex must be examined at least once to determine its starting connection count, so no approach can skip this direct count.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every possible game sequence) | Exponential in the number of vertices | Exponential, for tracking visited states | Correct only on tiny trees, utterly infeasible otherwise. |
| Connection count and parity check | O(number of vertices) | O(1) additional space | The expected and correct approach, exploiting the guaranteed availability of non special leaves. |

---

## Key Takeaways

The core idea is that a structural guarantee, here that trees always have at least 2 leaves until nearly consumed, can reduce an entire alternating game to a simple parity and starting connection check, without ever needing to simulate any moves.

### Common Mistakes

- Assuming the winner always depends only on the total vertex count's parity, forgetting that the special vertex's own starting connections matter first.
- Miscounting the special vertex's starting connections by scanning the wrong side of an edge pair.
- Assuming the second player automatically wins whenever the special vertex has many connections, forgetting that vertex count parity still matters.
- Attempting to actually simulate the game instead of recognizing the direct closed form check.

### Edge Cases

| Case | Detail |
|---|---|
| Only 1 vertex in the entire tree | Correctly results in the first player winning immediately, since that single vertex is trivially already a leaf. |
| The special vertex already a leaf from the start | Correctly results in the first player winning immediately, regardless of the total vertex count. |
| The special vertex with many starting connections on an even sized tree | Correctly results in the first player winning. |
| The special vertex with many starting connections on an odd sized tree | Correctly results in the second player winning. |

### Interview Tips

This problem rewards recognizing a structural guarantee, here that a tree always offers an alternative leaf until very late, which collapses an apparently complex alternating game into a simple direct check. Clearly explaining why the special vertex's own starting connection count matters before parity even comes into play demonstrates careful, layered reasoning about game theory problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if more than 1 special vertex needed to be captured to win, think about how the guaranteed leaf availability argument would need to be extended to track multiple targets at once.  
>   
> If they say what if players could remove any vertex, not just leaves, think about how this structural guarantee would completely break down and a different approach would be needed.  
>   
> If they say can you determine the exact move number on which the special vertex gets removed, think about how the starting connection count and parity together already pin that down precisely.

### Interview Follow up Questions

- How would this approach change if there were multiple special vertices, and capturing any 1 of them counted as a win?
- How would you determine the exact move number on which the special vertex ends up removed?
- What would change if players were allowed to remove any vertex, not just current leaves?
- How would you adapt this approach if the game were played on a general graph rather than a tree?

### Pattern Connections

- Game theory parity arguments, a foundational technique whenever an alternating game's outcome depends on counting forced moves.
- Structural guarantees in trees, such as always having at least 2 leaves, a recurring tool for simplifying tree based combinatorial games.
- Reducing simulation to a closed form check, a widely applicable strategy whenever a game's length and outcome can be predicted without playing it out.

> **Complexity Summary**
> 
> The connection count and parity check approach runs in O(number of vertices) time, using O(1) additional space.

---

## Final Summary

- Pattern: game theory parity argument built on a tree's guaranteed leaf availability.
- Core Idea: the special vertex's starting connection count, combined with the total vertex count's parity, fully determines the winner.
- Time: O(number of vertices), from counting the special vertex's connections.
- Space: O(1) additional space.
- Most Important Observation: a tree with more than 1 vertex always has a leaf other than the special vertex available, until very late in the game.
- Interview Difficulty: beginner, a clean introduction to structural parity arguments in tree based games.
- One line memory trick: at most 1 connection means the first player wins instantly, otherwise odd vertex count favors the second player.

---

# Practice in the code editor

## Problem

Ayush and Ashish play a game on an unrooted tree with n nodes numbered from 1 to n. A tree is a connected undirected graph without cycles.

The players move in turns, and Ayush moves first. In one move the current player selects any leaf node of the tree and removes it together with every edge that has it as an endpoint. A leaf node is a node whose degree is less than or equal to 1, so a single remaining node with no edges also counts as a leaf.

There is a special node numbered x. The player who removes node x wins the game immediately.

Assuming both players play optimally, determine who wins.

Notes:
- If x is already a leaf at the start (degree 0 or 1), Ayush removes it on his first move.
- Otherwise the game always ends when x becomes a leaf, and the winner depends only on n.

Input format:
The first line contains an integer t, the number of test cases. Each test case starts with a line containing two integers n and x. Each of the next n - 1 lines contains two integers u and v, meaning there is an edge between nodes u and v. The given edges always form a tree.

Output format:
For each test case print a single line containing Ayush if Ayush wins, or Ashish if Ashish wins.

## Examples

**Example 1**

```
Input:  n = 3, x = 1, edges = [[2,1],[3,1]]
Output: Ashish
```

Node 1 is connected to both other nodes, so it is not a leaf. Ayush must remove node 2 or node 3. After that node 1 has degree 1, so it is a leaf and Ashish removes it and wins.
**Example 2**

```
Input:  n = 3, x = 2, edges = [[1,2],[1,3]]
Output: Ayush
```

Node 2 has degree 1, so it is already a leaf. Ayush removes it on the first move and wins.
**Example 3**

```
Input:  n = 1, x = 1, edges = []
Output: Ayush
```

The only node has degree 0, so it is a leaf. Ayush removes it at once and wins.

## Constraints

- `1 <= t <= 10`
- `1 <= n <= 1000`
- `1 <= x <= n`
- `1 <= u, v <= n and u != v`
- `The edges form a tree`

## Hints

<details><summary>Hint 1</summary>

A tree with more than 1 vertex always has a leaf other than the special vertex available.

</details>

<details><summary>Hint 2</summary>

If the special vertex already starts with at most 1 connection, the first player wins immediately.

</details>

<details><summary>Hint 3</summary>

Otherwise, the second player wins exactly when the total vertex count is odd.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, x;
    cin >> n >> x;
    vector<pair<int,int>> edges(n - 1);
    for (auto &[a, b] : edges) cin >> a >> b;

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
        int n = sc.nextInt(), x = sc.nextInt();
        int[][] edges = new int[n - 1][2];
        for (int i = 0; i < n - 1; i++) {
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
    n, x = map(int, input().split())
    edges = [tuple(map(int, input().split())) for _ in range(n - 1)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, x] = lines[0].split(' ').map(Number);
const edges = [];
for (let i = 1; i <= n - 1; i++) edges.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1
3 1
2 1
3 1
```

Expected output:

```
Ashish
```

