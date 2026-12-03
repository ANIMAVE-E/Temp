# Edgy Trees

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: union-find, trees, modular-arithmetic · Category: CF implementation And Simulation

> Counting vertex sequences whose connecting walk crosses at least one black edge, using complement counting over red-only connected pieces.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1139c-edgy-trees  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1139c-edgy-trees

## 1. Problem Statement

We are given a tree with n vertices, and every edge is colored either black or red. We are also given an integer k. A sequence of k vertices is called good if, when we walk the shortest path from the first vertex to the second, then the second to the third, and so on, the walk crosses at least one black edge somewhere along the way. There are n to the power k total sequences of vertices, and we need to count how many of them are good, printed modulo one billion and seven.

![A sequence is good if walking between its consecutive vertices ever crosses a black edge.](../images/cf-1139c-edgy-trees/1786228629372-93442382.png)

*A sequence is good if walking between its consecutive vertices ever crosses a black edge.*

| Field | Detail |
|---|---|
| Problem Summary | Count sequences of k vertices whose connecting walk crosses at least one black edge, out of all n to the power k possible sequences. |
| Input | Two integers n and k, then n minus 1 lines each describing an edge with its two endpoints and its color. |
| Output | The number of good sequences, modulo one billion and seven. |
| Constraints | n is up to 100000, and k is up to 100. |
| Requirements | A sequence can repeat vertices, and the walk only needs to cross a black edge somewhere across its entire journey, not on every single step. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Complement counting using connected components after removing certain edges. |
| Difficulty | Intermediate |
| Tags | Union Find, Trees, Modular Arithmetic |
| Interview Focus | Recognizing that counting the bad sequences directly is far easier than counting good ones, and that bad sequences correspond exactly to staying within a single red-only connected piece. |

---

## 3. Understand the Problem

Instead of directly counting sequences that do cross a black edge, it is much easier to count the sequences that never cross one, and subtract that from the total. If we imagine removing every black edge from the tree, what remains breaks apart into several separate pieces, each internally connected using only red edges. A walk between two vertices avoids every black edge exactly when both vertices sit inside the same piece, since any path between two different pieces is forced to cross at least one black edge, black edges being the only connections between pieces in the original tree. So a sequence is bad precisely when every single vertex in it belongs to the same piece.

> **A Simple Way to Picture This**
> 
> Picture snipping every black edge in the tree, letting it fall apart into separate clusters connected only by red edges. A sequence of vertices is bad only if the whole sequence stays trapped inside one single cluster the entire time, never needing to cross a snipped black connection to reach the next vertex.

---

## 4. Understand with Examples

### Example: a straight line of 4 vertices, all edges black, k = 4

Removing every black edge leaves each of the 4 vertices completely isolated, forming 4 separate pieces of size 1 each. A sequence is bad only if all 4 positions repeat the exact same single vertex, since that is the only way to stay inside a size 1 piece the whole time. There are exactly 4 such bad sequences, one for each vertex, out of 4 to the power 4 total sequences, giving 252 good sequences.

![Removing the black edges splits the tree into isolated pieces, and only staying inside one piece the whole way counts as bad.](../images/cf-1139c-edgy-trees/1786228632178-931513054.png)

*Removing the black edges splits the tree into isolated pieces, and only staying inside one piece the whole way counts as bad.*

### Example: a star shape, all edges red, k = 6

Since every edge is red, removing black edges changes nothing, and the whole tree remains one single connected piece of size n. Every possible sequence stays inside this one piece, so every sequence is bad, and the answer is 0 good sequences.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Counting good sequences directly is awkward, since a walk only needs to cross a black edge once anywhere along its entire path, but counting the complement, bad sequences, is much cleaner.  
>   
> Observation 2: A bad sequence never crosses a black edge, which happens exactly when every vertex in the sequence belongs to the same connected piece once black edges are removed.  
>   
> Observation 3: For a piece of size s, the number of length k sequences using only vertices from that piece is s to the power k, since each of the k positions can independently be any of the s vertices.  
>   
> Observation 4: Summing s to the power k over every piece gives the total bad count, and subtracting that from n to the power k gives the good count directly.

![Total sequences minus the sum of each red-only piece's size raised to the power k gives the number of good sequences.](../images/cf-1139c-edgy-trees/1786228636262-797071382.png)

*Total sequences minus the sum of each red-only piece's size raised to the power k gives the number of good sequences.*

This means the whole problem reduces to finding connected pieces using only red edges, then a small amount of modular arithmetic.

---

## 6. Brute Force Solution

A much slower way to think about this is to literally generate every one of the n to the power k possible sequences, simulate the walk between each consecutive pair of vertices, and check directly whether a black edge was ever crossed.

### Step by step algorithm

- Generate every possible sequence of k vertices, using all n choices at each of the k positions.
- For each sequence, simulate the shortest path walk between every consecutive pair of vertices.
- Check whether any edge crossed during the entire walk is black.
- Count how many sequences crossed at least one black edge somewhere.

![Generating every possible sequence and simulating its walk is far too slow once n and k grow even moderately large.](../images/cf-1139c-edgy-trees/1786228639365-548983056.png)

*Generating every possible sequence and simulating its walk is far too slow once n and k grow even moderately large.*

**python**

```python
def path_uses_black(tree_edges_color, u, v, n):
    # find the path between u and v with a simple BFS, only feasible for
    # small trees, and check if any edge on it is black
    from collections import deque
    adj = [[] for _ in range(n + 1)]
    for (a, b), color in tree_edges_color.items():
        adj[a].append((b, color))
        adj[b].append((a, color))

    parent = [None] * (n + 1)
    parent_color = [None] * (n + 1)
    visited = [False] * (n + 1)
    visited[u] = True
    q = deque([u])
    while q:
        cur = q.popleft()
        if cur == v:
            break
        for nxt, color in adj[cur]:
            if not visited[nxt]:
                visited[nxt] = True
                parent[nxt] = cur
                parent_color[nxt] = color
                q.append(nxt)

    cur = v
    while cur != u:
        if parent_color[cur] == 1:
            return True
        cur = parent[cur]
    return False


def solve_small(n, k, edges):
    tree_edges_color = {}
    for u, v, x in edges:
        tree_edges_color[(u, v)] = x
        tree_edges_color[(v, u)] = x

    import itertools
    good = 0
    for seq in itertools.product(range(1, n + 1), repeat=k):
        used_black = False
        for i in range(k - 1):
            if path_uses_black(tree_edges_color, seq[i], seq[i + 1], n):
                used_black = True
                break
        if used_black:
            good += 1
    return good % (10**9 + 7)


def main():
    n, k = map(int, input().split())
    edges = []
    for _ in range(n - 1):
        u, v, x = map(int, input().split())
        edges.append((u, v, x))
    print(solve_small(n, k, edges))


if __name__ == "__main__":
    main()
```

**java**

```java
// Enumerating every one of the n to the power k sequences and simulating
// each walk is only shown conceptually here, since it cannot handle the
// actual constraints of this problem.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every sequence of k vertices,
        // simulate the shortest path walk between consecutive ones, and
        // check for a black edge. See the optimized solution for the
        // actual working approach.
    }
}
```

**cpp**

```cpp
// Enumerating every one of the n to the power k sequences and simulating
// each walk is only shown conceptually here, since it cannot handle the
// actual constraints of this problem.
int main() {
    // A real brute force would try every sequence of k vertices,
    // simulate the shortest path walk between consecutive ones, and
    // check for a black edge. See the optimized solution for the
    // actual working approach.
    return 0;
}
```

### Why the code is written this way

- Generating every sequence directly matches the problem's definition, making correctness straightforward to verify.
- Simulating a path search for every consecutive pair in every sequence repeats an enormous amount of work.
- With n to the power k possible sequences, this becomes completely infeasible once n and k are even moderately sized.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible sequence and simulates its exact walk through the tree.

> **Time and Space Complexity**
> 
> Time: O(n to the power k times k times n), since every sequence requires simulating up to k path searches, each potentially visiting many vertices.  
> Space: O(n), for the tree structure used during each path search.

With n up to 100000 and k up to 100, the number of sequences alone is astronomically large, making this approach entirely impractical.

---

## 8. Optimize the Solution

Instead of examining every sequence, we find the connected pieces formed by only the red edges, then use the sizes of these pieces to directly compute the count of bad sequences with modular exponentiation, and subtract that from the total.

- Use a union find structure, merging the two endpoints of every red edge together, ignoring black edges entirely.
- After processing every edge, measure the size of each resulting connected piece.
- Compute n raised to the power k, modulo one billion and seven, for the total number of sequences.
- Subtract the sum of every piece's size raised to the power k, modulo one billion and seven, to get the number of good sequences.

---

## 9. Optimized Solution

### Dry run for the straight line example, all edges black, k = 4

Since every edge is black, no union operations happen at all, leaving every vertex as its own separate piece of size 1. The total sequences is 4 to the power 4, which is 256. The bad count is 4 pieces each contributing 1 to the power 4, summing to 4. Subtracting gives 256 minus 4, which is 252, matching the expected output exactly.

### Why This Works

Since a walk between two vertices only avoids black edges when both vertices sit in the same red-only connected piece, and a sequence is bad only if every vertex is mutually reachable this way, summing the size of each piece raised to the power k exactly counts every bad sequence without double counting, since each piece is entirely separate from every other piece once black edges are removed.

![Union find quickly identifies the red-only pieces, and modular exponentiation handles the large sequence counts efficiently.](../images/cf-1139c-edgy-trees/1786228642254-892268094.png)

*Union find quickly identifies the red-only pieces, and modular exponentiation handles the large sequence counts efficiently.*

### Code walkthrough

**python**

```python
MOD = 10**9 + 7


def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    n = int(data[idx]); k = int(data[idx + 1]); idx += 2

    parent = list(range(n + 1))

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    for _ in range(n - 1):
        u = int(data[idx]); v = int(data[idx + 1]); x = int(data[idx + 2]); idx += 3
        if x == 0:  # red edge, merges the two sides into one piece
            union(u, v)

    sizes = {}
    for i in range(1, n + 1):
        root = find(i)
        sizes[root] = sizes.get(root, 0) + 1

    total = pow(n, k, MOD)
    bad = 0
    for size in sizes.values():
        bad = (bad + pow(size, k, MOD)) % MOD

    print((total - bad) % MOD)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static int[] parent;

    static int find(int x) {
        while (parent[x] != x) {
            parent[x] = parent[parent[x]];
            x = parent[x];
        }
        return x;
    }

    static void union(int a, int b) {
        int ra = find(a), rb = find(b);
        if (ra != rb) parent[ra] = rb;
    }

    static long power(long base, long exp, long mod) {
        long result = 1;
        base %= mod;
        while (exp > 0) {
            if ((exp & 1) == 1) result = result * base % mod;
            base = base * base % mod;
            exp >>= 1;
        }
        return result;
    }

    public static void main(String[] args) {
        final long MOD = 1_000_000_007L;
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int k = sc.nextInt();
        parent = new int[n + 1];
        for (int i = 0; i <= n; i++) parent[i] = i;

        for (int i = 0; i < n - 1; i++) {
            int u = sc.nextInt(), v = sc.nextInt(), x = sc.nextInt();
            if (x == 0) union(u, v);
        }

        Map<Integer, Long> sizes = new HashMap<>();
        for (int i = 1; i <= n; i++) {
            int root = find(i);
            sizes.merge(root, 1L, Long::sum);
        }

        long total = power(n, k, MOD);
        long bad = 0;
        for (long size : sizes.values()) {
            bad = (bad + power(size, k, MOD)) % MOD;
        }

        System.out.println(((total - bad) % MOD + MOD) % MOD);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 1000000007LL;

vector<int> parent_;

int find(int x) {
    while (parent_[x] != x) {
        parent_[x] = parent_[parent_[x]];
        x = parent_[x];
    }
    return x;
}

void unite(int a, int b) {
    int ra = find(a), rb = find(b);
    if (ra != rb) parent_[ra] = rb;
}

long long power(long long base, long long exp, long long mod) {
    long long result = 1;
    base %= mod;
    while (exp > 0) {
        if (exp & 1) result = result * base % mod;
        base = base * base % mod;
        exp >>= 1;
    }
    return result;
}

int main() {
    int n, k;
    cin >> n >> k;
    parent_.resize(n + 1);
    for (int i = 0; i <= n; i++) parent_[i] = i;

    for (int i = 0; i < n - 1; i++) {
        int u, v, x;
        cin >> u >> v >> x;
        if (x == 0) unite(u, v);
    }

    unordered_map<int, long long> sizes;
    for (int i = 1; i <= n; i++) sizes[find(i)]++;

    long long total = power(n, k, MOD);
    long long bad = 0;
    for (auto& [root, size] : sizes) {
        bad = (bad + power(size, k, MOD)) % MOD;
    }

    cout << ((total - bad) % MOD + MOD) % MOD << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already processes every edge once with a nearly constant time union find operation, and computes each needed power in logarithmic time, so there is no meaningful algorithmic work left to remove. The total work is dominated by processing the n minus 1 edges and computing a handful of modular powers, which is already close to the minimum necessary.

> **Why There Is Nothing Left to Improve**
> 
> Every edge must be examined at least once to determine the connected pieces, and modular exponentiation is already the standard, efficient way to compute large powers under a modulus, leaving no smaller unit of necessary work.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every sequence and walk) | O(n to the power k times k times n) | O(n) | Completely infeasible, the number of sequences alone is astronomically large. |
| Optimized (union find plus modular exponentiation) | O(n times the union find factor plus the number of pieces times log k) | O(n) | The expected answer, using complement counting and connected pieces. |

---

## 12. Key Takeaways

The core idea is realizing that counting bad sequences, those confined to a single red-only piece, is dramatically easier than counting good sequences directly, and that union find naturally identifies those pieces.

### Common Mistakes

- Trying to count good sequences directly instead of using the much simpler complement counting approach.
- Forgetting to take the modulo after subtracting, which can produce a negative result in languages where the modulo operator does not automatically wrap negative numbers.
- Accidentally merging vertices across black edges instead of only red edges, which would completely invalidate the piece sizes.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Every edge is black | Every vertex becomes its own isolated piece, and almost every sequence is good, except those repeating a single vertex. |
| Every edge is red | The whole tree remains one single piece, so every sequence is bad, and the answer is 0. |
| A mix of black and red edges | Several pieces of varying sizes form, and the bad count sums each piece's contribution separately. |
| k equals 2 | A sequence is good exactly when the two chosen vertices sit in different red-only pieces. |

### Interview Tips

This problem rewards recognizing when counting a complement is far easier than counting the target directly. Explaining clearly why staying within one connected piece is exactly equivalent to never crossing a black edge shows a strong grasp of how tree connectivity interacts with edge coloring.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid simulating every walk, think about which sequences are the easiest to characterize directly, the bad ones or the good ones.  
> If they say what if there were more than two edge colors, think about how the bad sequences would need to stay within a single piece formed by removing every edge of the color you care about avoiding.  
> If they say how would you handle very large k efficiently, think about why modular exponentiation, not repeated multiplication, is essential here.

### Interview Follow up Questions

- How would the solution change if there were three or more edge colors instead of just two?
- How would you count sequences that cross at least two black edges, not just at least one?
- Can you adapt this approach to answer queries about good sequences restricted to a specific subtree?

### Pattern Connections

- Any counting problem where the complement, what you do not want, is far easier to count than the target itself.
- Union find problems in general, where grouping elements by a specific connectivity rule reveals the underlying structure quickly.
- Tree problems where removing a subset of edges by some property, like color, naturally partitions the tree into meaningful pieces.

> **Complexity Summary**
> 
> The optimized method runs in close to O(n) time using union find, plus a small number of modular exponentiations, using O(n) space.

---

## 13. Final Summary

- Pattern: complement counting using connected pieces formed by a subset of edges.
- Core Idea: bad sequences stay entirely within one red-only connected piece, so summing each piece's size raised to the power k and subtracting from the total gives the good count.
- Time: close to O(n) for the optimized method. O(n to the power k times k times n) for the brute force method.
- Space: O(n) for both methods.
- Most Important Observation: a walk avoids every black edge exactly when it never leaves a single red-only connected piece.
- Interview Difficulty: intermediate, a clean example of complement counting paired with union find.
- One line memory trick: snip the black edges, size up the leftover pieces, and subtract their power sums from the total.

---

# Practice in the code editor

## Problem

You are given a tree (a connected undirected graph without cycles) with n vertices numbered 1 to n. Each of its n - 1 edges is colored either black or red. You are also given an integer k.

Consider sequences of k vertices [a_1, a_2, ..., a_k]. For such a sequence, walk along the tree as follows: start at a_1, go to a_2 along the shortest path between a_1 and a_2, then go from a_2 to a_3 along the shortest path between them, and so on, until you finish the shortest path from a_{k-1} to a_k. The walk may visit the same vertex or the same edge several times. The sequence is called good if at least one black edge is walked over during this whole process.

Vertices may repeat in the sequence (for example [5, 5, 3] is a valid sequence), and a sequence in which consecutive vertices are equal simply walks over no edges in that step. There are n^k sequences in total. Count how many of them are good. Since the number can be very large, return it modulo 10^9 + 7.

Input format: The first line contains two integers n and k, the number of vertices and the length of the sequence. Each of the next n - 1 lines contains three integers u, v and x describing an edge between vertices u and v; x = 1 means the edge is black and x = 0 means the edge is red.

Output format: Print a single integer, the number of good sequences modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  n = 4, k = 4, edges = [[1,2,1],[2,3,1],[3,4,1]]
Output: 252
```

All edges are black, so a sequence is bad only if the walk never moves, which happens exactly when all k vertices are equal. There are 4 such sequences ([1,1,1,1], [2,2,2,2], [3,3,3,3], [4,4,4,4]), so the answer is 4^4 - 4 = 256 - 4 = 252.
**Example 2**

```
Input:  n = 3, k = 5, edges = [[1,2,1],[2,3,0]]
Output: 210
```

A sequence is bad exactly when all of its vertices lie in the same component formed by red edges only. The red components are {1} and {2,3}, giving 1^5 + 2^5 = 33 bad sequences. The answer is 3^5 - 33 = 243 - 33 = 210.
**Example 3**

```
Input:  n = 4, k = 6, edges = [[1,2,0],[1,3,0],[1,4,0]]
Output: 0
```

There is no black edge at all, so no sequence can ever walk over a black edge and the answer is 0.

## Constraints

- `2 <= n <= 10^5`
- `2 <= k <= 100`
- `1 <= u, v <= n`
- `x is 0 or 1`
- `The given edges form a tree`

## Hints

<details><summary>Hint 1</summary>

Count the bad sequences instead: they never touch a black edge.

</details>

<details><summary>Hint 2</summary>

Remove all black edges. A bad sequence stays inside one red component.

</details>

<details><summary>Hint 3</summary>

If a red component has s vertices it gives s^k bad sequences. The answer is n^k minus the sum of s^k, modulo 10^9 + 7.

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
4 4
1 2 1
2 3 1
3 4 1
```

Expected output:

```
252
```
**Test 2**

Input:

```
4 6
1 2 0
1 3 0
1 4 0
```

Expected output:

```
0
```

