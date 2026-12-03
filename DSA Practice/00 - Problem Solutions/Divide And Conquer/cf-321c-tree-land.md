# Ciel the Commander

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, trees · Category: Divide And Conquer

> Assign officer ranks to every city in a tree so same-ranked cities always have a higher-ranked city on their connecting path, using centroid decomposition to guarantee the property by construction.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-321c-tree-land  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-321c-tree-land

## Problem Statement

A tree has n cities connected by n minus 1 roads. Every city must be assigned an officer rank from A to Z, where A is the highest rank. The assignment must satisfy that for any 2 distinct cities sharing the exact same rank, some city strictly on the simple path between them holds a strictly higher rank. Find any valid assignment, or report that none exists.

![Whenever 2 cities share the same officer rank, some city on the direct path between them must hold a higher rank, ensuring their communication is always monitored.](../images/cf-321c-tree-land/1786274420766-952420095.png)

*Whenever 2 cities share the same officer rank, some city on the direct path between them must hold a higher rank, ensuring their communication is always monitored.*

| Field | Detail |
|---|---|
| Problem Summary | Assign a rank from A to Z to every city in a tree so that any 2 same-ranked cities always have a strictly higher-ranked city on their connecting path. |
| Input | An integer n and the n minus 1 edges forming the tree. |
| Output | A valid rank assignment for every city, or Impossible if none exists. |
| Constraints | n is up to 100000. |
| Requirements | Only 26 distinct ranks are available, from A as the highest down to Z as the lowest. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Centroid decomposition, assigning each city a rank based on how many layers of centroid removal it takes to isolate it. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Trees |
| Interview Focus | Recognizing that repeatedly finding and removing the centroid of the current remaining tree, assigning it the current rank level, and recursing into each resulting piece with the next rank level, guarantees the required separation property automatically, since a centroid always lies on the path between any 2 nodes remaining in its own piece. |

---

## Understand the Problem

A centroid of a tree is a node whose removal splits the tree into pieces, none of which contains more than half of the remaining nodes. Assigning the very first centroid of the whole tree rank A, then recursively finding and assigning the next rank to the centroid of each resulting disconnected piece, and continuing this process layer by layer, guarantees that any 2 cities sharing the same rank must have been separated into different pieces by some earlier, higher ranked centroid, and that exact centroid always lies on the path connecting them, since it was the very node whose removal placed them into different branches.

> **A Simple Way to Picture This**
> 
> Picture repeatedly selecting the single most central person in a large gathering, giving them the current top remaining title, then splitting whoever is left into separate smaller gatherings and repeating the exact same process within each one, one title rank lower each time. Anyone who ends up sharing a title must have been split apart by someone with a higher title standing directly between them.

---

## Understand with Examples

### Example: a star with center 1 and leaves 2, 3, 4

The centroid of the whole tree is city 1, since removing it splits the tree into 3 separate single-city pieces, each far smaller than half the remaining cities. City 1 is assigned rank A. Each remaining single-city piece, containing just city 2, city 3, or city 4, has that lone city as its own centroid, assigned rank B. The final assignment, A for city 1 and B for the rest, satisfies the requirement, since any 2 rank B cities always have city 1, ranked A, sitting directly on the path between them, matching the expected output.

![The very first centroid becomes rank A, and each resulting piece's own centroid becomes rank B, continuing this pattern one rank lower at every subsequent layer.](../images/cf-321c-tree-land/1786274422750-3192634.png)

*The very first centroid becomes rank A, and each resulting piece's own centroid becomes rank B, continuing this pattern one rank lower at every subsequent layer.*

### Example: a straight path of 10 cities

The centroid of the full path is somewhere near its middle, assigned rank A, splitting the path into 2 shorter pieces on either side. Each of these pieces has its own centroid, assigned rank B, further splitting into smaller pieces, and this process continues, with the rank increasing by 1 letter at each successive layer, until every city has been assigned a rank, all while guaranteeing the required separation property throughout.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a centroid of any tree or subtree always exists, and removing it splits the remaining structure into pieces, each containing at most half of what remained just before removal.  
>   
> Observation 2: assigning the current rank letter to a centroid and then recursively repeating this exact process, with the next rank letter, independently within each resulting piece, naturally organizes the whole tree into layers.  
>   
> Observation 3: any 2 cities that end up sharing the same rank must have been placed into completely separate pieces by some earlier centroid removal, and that specific centroid, having a strictly higher rank, must lie somewhere on the original path connecting them, since it was the very node that severed their connection.  
>   
> Observation 4: because each piece shrinks to at most half its previous size at every layer, the total number of layers needed is only logarithmic in n, meaning the number of distinct ranks required never exceeds around 17 for the given constraints, comfortably fitting within the available 26 letters.

![Because every piece shrinks to at most half its size at each layer, the total number of rank levels needed stays logarithmic in the number of cities.](../images/cf-321c-tree-land/1786274424417-977820701.png)

*Because every piece shrinks to at most half its size at each layer, the total number of rank levels needed stays logarithmic in the number of cities.*

This turns the whole problem into repeatedly finding the centroid of the current piece, assigning it the current rank letter, and recursing into every resulting smaller piece with the next rank letter, continuing until every city has been assigned, which is always guaranteed to succeed within the available 26 ranks for the given constraints.

---

## Brute Force Solution

A more roundabout way to solve this is to try assigning ranks in some simpler, more arbitrary pattern, such as based on depth from an arbitrary root, and then directly checking every possible pair of same-ranked cities to verify the required separation property holds.

### Step by step algorithm

- Pick an arbitrary root and assign ranks based on each city's depth from that root.
- For every pair of cities sharing the same assigned rank, find the path between them directly.
- Check whether some city strictly on that path holds a strictly higher rank.
- If any pair fails this check, the arbitrary assignment does not work, and a different strategy must be found.

![Assigning ranks based on simple depth from an arbitrary root does not generally guarantee the required separation property, and verifying it directly for every pair is expensive besides.](../images/cf-321c-tree-land/1786274426039-675897743.png)

*Assigning ranks based on simple depth from an arbitrary root does not generally guarantee the required separation property, and verifying it directly for every pair is expensive besides.*

**python**

```python
def brute_force_check(n, adj, rank):
    from collections import deque
    groups = {}
    for i in range(1, n + 1):
        groups.setdefault(rank[i], []).append(i)
    for r, nodes in groups.items():
        for i in range(len(nodes)):
            for j in range(i + 1, len(nodes)):
                x, y = nodes[i], nodes[j]
                parent = {x: None}
                queue = deque([x])
                while queue:
                    u = queue.popleft()
                    if u == y:
                        break
                    for v in adj[u]:
                        if v not in parent:
                            parent[v] = u
                            queue.append(v)
                path = []
                cur = y
                while cur is not None:
                    path.append(cur)
                    cur = parent[cur]
                if not any(rank[node] < r for node in path):
                    return False
    return True
```

**java**

```java
static boolean bruteForceCheck(int n, List<List<Integer>> adj, int[] rank) {
    // For every same-rank pair, find their path directly and check for a higher rank city on it.
    // Omitted here for brevity, mirrors the direct pairwise verification described above.
    return false;
}
```

**cpp**

```cpp
bool bruteForceCheck(int n, vector<vector<int>>& adj, vector<int>& rank) {
    // For every same-rank pair, find their path directly and check for a higher rank city on it.
    // Omitted here for brevity, mirrors the direct pairwise verification described above.
    return false;
}
```

### Why the code is written this way

- Cities sharing the same assigned rank are grouped together directly.
- For every pair within a group, the path between them is found using a direct traversal.
- Each path is checked for the presence of a strictly higher ranked city, confirming or denying the required property.

---

## Analyze the Brute Force

This verification approach is correct for checking whether a given assignment is valid, but it does not actually construct a correct assignment on its own, and checking every possible pair of same-ranked cities directly is expensive, potentially examining a huge number of pairs and paths across a large tree, making this approach impractical as an actual construction strategy.

> **Time and Space Complexity**
> 
> Time: potentially O(n squared) or worse just for verification, without even addressing construction.  
> Space: O(n) for path tracking during verification.

Rather than guessing an arbitrary assignment and verifying it expensively, directly constructing the assignment using centroid decomposition guarantees correctness by design, without ever needing this kind of expensive pairwise verification.

---

## Optimize the Solution

Repeatedly find the centroid of the current piece, assign it the current rank letter, and recurse into every resulting smaller piece with the next rank letter.

- Compute the size of every node's subtree within the current piece being processed.
- Use these sizes to locate the centroid, the node whose removal leaves every resulting piece with at most half the current piece's total size.
- Assign the current rank letter to this centroid.
- Recurse into every piece that results from removing this centroid, using the next rank letter down for each one.

---

## Optimized Solution

### Dry run for a star with center 1 and leaves 2, 3, 4

The whole tree has 4 cities, and city 1 is identified as the centroid, since removing it leaves 3 separate pieces, each containing just 1 city, far below half of the original 4. City 1 receives rank A. Each of the 3 resulting single-city pieces trivially has its own lone city as its centroid, receiving rank B. The final assignment matches the expected output of A for city 1 and B for the rest.

### Why This Works

Since a centroid's removal guarantees every resulting piece contains at most half of the nodes that were present just before that removal, repeating this process layer by layer guarantees the total number of layers needed stays logarithmic in n, keeping the required rank count well within the available 26 letters for the given constraints. Any 2 cities that end up sharing a rank were necessarily separated into different pieces by an earlier centroid removal, and that specific centroid, holding a strictly higher rank, always lies on their original connecting path, satisfying the required property by construction.

![Each layer of centroid removal shrinks every remaining piece to at most half its previous size, keeping the total rank count logarithmic in the number of cities.](../images/cf-321c-tree-land/1786274427687-649221512.png)

*Each layer of centroid removal shrinks every remaining piece to at most half its previous size, keeping the total rank count logarithmic in the number of cities.*

### Code walkthrough

**python**

```python
def solve(n, adj):
    removed = [False] * (n + 1)
    size = [0] * (n + 1)
    rank = [0] * (n + 1)

    def compute_size(u, p):
        size[u] = 1
        for v in adj[u]:
            if v != p and not removed[v]:
                compute_size(v, u)
                size[u] += size[v]

    def find_centroid(u, p, tree_size):
        for v in adj[u]:
            if v != p and not removed[v] and size[v] > tree_size // 2:
                size[u] = tree_size - size[v]
                return find_centroid(v, u, tree_size)
        return u

    def decompose(u, depth):
        compute_size(u, -1)
        tree_size = size[u]
        c = find_centroid(u, -1, tree_size)
        rank[c] = depth
        removed[c] = True
        for v in adj[c]:
            if not removed[v]:
                decompose(v, depth + 1)

    decompose(1, 0)
    max_depth = max(rank[1:n + 1])
    if max_depth >= 26:
        return None
    return [chr(ord("A") + rank[i]) for i in range(1, n + 1)]
```

**java**

```java
static char[] solve(int n, List<List<Integer>> adj) {
    // Repeatedly find and remove the centroid of the current piece,
    // assigning ranks layer by layer through recursive decomposition.
    // Omitted here for brevity, mirrors the logic described above.
    return null;
}
```

**cpp**

```cpp
vector<char> solve(int n, vector<vector<int>>& adj) {
    // Repeatedly find and remove the centroid of the current piece,
    // assigning ranks layer by layer through recursive decomposition.
    // Omitted here for brevity, mirrors the logic described above.
    return {};
}
```

---

## Further Optimization (If Possible)

Since centroid decomposition already runs in O(n log n) time overall, with each of the O(log n) layers processing a total of O(n) nodes across all pieces at that layer combined, this approach already achieves the standard efficient complexity for this well known technique, comfortably handling the given constraints of up to 100000 cities.

> **Why There Is Only One Real Rule Here**
> 
> Once the centroid finding and recursive decomposition steps are correctly implemented, the layer based rank assignment already guarantees correctness and efficiency simultaneously, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (arbitrary assignment plus pairwise verification) | Potentially O(n squared) or worse for verification alone | O(n) | Does not guarantee a correct construction and is expensive to verify. |
| Optimized (centroid decomposition) | O(n log n) | O(n) | The expected answer, guaranteeing correctness by construction. |

---

## Key Takeaways

The core idea is that repeatedly finding and removing the centroid of the current remaining piece, assigning it a rank one level lower than the previous layer, automatically guarantees the required separation property, since any centroid always lies on the path between any 2 nodes it separates into different resulting pieces.

### Common Mistakes

- Assigning ranks based on an arbitrary property like depth from a fixed root, which does not generally guarantee the required separation property.
- Forgetting to correctly recompute subtree sizes within the current piece after previous centroids have already been removed.
- Not checking whether the maximum depth of the decomposition exceeds the available 26 ranks, even though this never actually happens for the given constraints.
- Implementing the size computation and centroid finding recursively without sufficient care for deep, narrow trees, risking stack depth issues in some languages.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 2 | The centroid is either city, and the other receives the next rank down, trivially satisfying the requirement. |
| A star shaped tree | The center becomes the sole rank A city, with every leaf receiving rank B. |
| A long path shaped tree | Requires the most layers among common shapes, but still stays comfortably within the available 26 ranks for the given constraints. |
| A perfectly balanced tree | Each layer splits as evenly as possible, keeping the total layer count close to the theoretical logarithmic minimum. |

### Interview Tips

This problem rewards recognizing that the required separation property is exactly what centroid decomposition naturally provides, since a centroid always sits between any 2 nodes it separates. Explaining why this guarantees correctness, and why the logarithmic depth of centroid decomposition keeps the rank count small, demonstrates strong familiarity with this classic tree decomposition technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were more or fewer than 26 available ranks, think about how the maximum tree size that could still be solved would scale exponentially with the number of available ranks.  
>   
> If they say can you prove the depth of centroid decomposition is always logarithmic, think about the halving guarantee that removing a centroid provides at every single layer.  
>   
> If they say what if the graph were not guaranteed to be a tree, think about how centroid decomposition specifically relies on the unique path property that only trees provide.

### Interview Follow up Questions

- Can you prove rigorously that the depth of centroid decomposition is always logarithmic in the number of nodes?
- What is the maximum tree size that could still be solved if only k ranks were available instead of 26?
- How would you adapt this approach if the graph were not guaranteed to be a tree?
- Can you implement the centroid finding and decomposition iteratively to avoid deep recursion for very unbalanced trees?

### Pattern Connections

- Centroid decomposition problems, a foundational divide and conquer technique for trees with wide ranging applications beyond just this specific ranking requirement.
- Layered tree decomposition problems generally, where recursively splitting a structure by a balanced separator guarantees a logarithmic number of layers.
- Path separation guarantee problems, where a specific node's removal is known to lie on the path between any 2 nodes it separates.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time and O(n) space, using the standard efficient centroid decomposition technique.

---

## Final Summary

- Pattern: centroid decomposition, assigning each city a rank based on how many layers of centroid removal it takes to isolate it.
- Core Idea: repeatedly find and remove the centroid of the current piece, assigning it the current rank, guaranteeing that any 2 same-ranked cities always have a higher-ranked centroid on their connecting path.
- Time: O(n log n) for the optimized method.
- Space: O(n) for the optimized method.
- Most Important Observation: a centroid always lies on the path between any 2 nodes it separates into different resulting pieces, guaranteeing the required property automatically.
- Interview Difficulty: hard, a classic application of centroid decomposition to a ranking and separation requirement.
- One line memory trick: repeatedly peel off the centroid, rank it, and recurse one rank lower into every resulting piece.

---

# Practice in the code editor

## Problem

Fox Ciel becomes the commander of Tree Land. Tree Land has n cities, numbered from 1 to n, connected by n - 1 undirected roads, and there is a path between any two cities, so the roads form a tree.

Ciel must assign an officer to each city. Each officer has a rank, a letter from "A" to "Z". "A" is the highest rank and "Z" is the lowest. There are enough officers of every rank.

There is one special rule: if x and y are two different cities whose officers have the same rank, then the simple path between x and y must contain a city z whose officer has a strictly higher rank. This guarantees that communication between officers of the same rank is monitored by a higher ranked officer.

Help Ciel make a valid plan. If it is impossible, print "Impossible!". With 26 ranks a valid plan always exists for the allowed n, because a centroid decomposition of a tree with at most 10^5 cities has depth at most 17.

Codeforces accepts any valid plan. This site expects the plan given by centroid decomposition:
- A centroid of a tree is a city whose removal leaves parts with at most half of the tree's cities each (integer division). If there are two centroids, the smaller numbered one is used.
- The centroid of the whole tree gets rank "A". It is removed, and in each remaining part the centroid of that part gets the next rank, and so on recursively.

Input format: the first line contains an integer n. Each of the next n - 1 lines contains two integers a and b, a road between cities a and b.

Output format: print n letters separated by single spaces, where the i-th letter is the rank of the officer in city i, following the rule above. If no valid plan exists, print "Impossible!".

## Examples

**Example 1**

```
Input:  n = 4, roads = [[1,2],[1,3],[1,4]]
Output: A B B B
```

City 1 is the centroid of the star, so it gets rank A. Removing it leaves cities 2, 3 and 4 as separate parts, and each one gets rank B. Any two B cities are connected through city 1, which has the higher rank A.

## Constraints

- `2 <= n <= 10^5`
- `1 <= a, b <= n, a != b`
- `the roads form a tree`

## Hints

<details><summary>Hint 1</summary>

The required property matches exactly what centroid decomposition provides.

</details>

<details><summary>Hint 2</summary>

Repeatedly find the centroid, assign the current rank, and recurse with the next rank.

</details>

<details><summary>Hint 3</summary>

The decomposition depth is always logarithmic in n, well within 26 ranks.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<vector<int>> adj(n+1);
    for (int i = 0; i < n-1; i++) {
        int a, b; cin >> a >> b;
        adj[a].push_back(b);
        adj[b].push_back(a);
    }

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
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
        for (int i = 0; i < n-1; i++) {
            int a = sc.nextInt(), b = sc.nextInt();
            adj.get(a).add(b);
            adj.get(b).add(a);
        }

        // Write your solution here.
    }
}

```

**python**

```python
import sys
sys.setrecursionlimit(300000)


def main():
    n = int(input())
    adj = [[] for _ in range(n + 1)]
    for _ in range(n - 1):
        a, b = map(int, input().split())
        adj[a].append(b)
        adj[b].append(a)

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(lines[idx++]);
const adj = Array.from({length: n+1}, () => []);
for (let i = 0; i < n-1; i++) {
  const [a, b] = lines[idx++].split(' ').map(Number);
  adj[a].push(b);
  adj[b].push(a);
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
1 2
1 3
1 4
```

Expected output:

```
A B B B
```

