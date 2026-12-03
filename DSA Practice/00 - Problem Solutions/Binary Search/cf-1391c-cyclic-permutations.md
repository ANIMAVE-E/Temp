# Cyclic Permutations

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: combinatorics, graphs, dp, math · Category: Binary Search

> Count permutations whose nearest-taller-neighbor graph contains a cycle, using complementary counting against a leftmost-or-rightmost placement bijection.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1391c-cyclic-permutations  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1391c-cyclic-permutations

## Problem Statement

A permutation of length n is an array of the numbers 1 through n in some order. For a permutation p, build a graph on n nodes as follows. For every position i, connect i to the nearest position j before it whose value is greater than p at i, if such a position exists. Also connect i to the nearest position j after it whose value is greater than p at i, if such a position exists. A permutation is called cyclic if the resulting graph contains at least one simple cycle, a closed loop of 3 or more distinct nodes connected in sequence. Given n, count how many permutations of length n are cyclic, modulo 1000000007.

![Every position connects to its nearest taller neighbor on the left and on the right, forming a graph.](../images/cf-1391c-cyclic-permutations/1786228901007-661114264.png)

*Every position connects to its nearest taller neighbor on the left and on the right, forming a graph.*

| Field | Detail |
|---|---|
| Problem Summary | Count how many permutations of length n produce a graph, built from nearest-greater neighbors, that contains at least one cycle. |
| Input | A single integer n. |
| Output | The count of cyclic permutations of length n, modulo 1000000007. |
| Constraints | n is between 3 and 1000000. |
| Requirements | A simple cycle needs at least 3 distinct nodes connected in a closed loop. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Complementary counting using a constructive bijection. |
| Difficulty | Advanced |
| Tags | Combinatorics, Graphs, DP, Math |
| Interview Focus | Recognizing that it is far easier to count the permutations that never form a cycle, then subtract that count from the total. |

---

## Understand the Problem

Every position connects to at most two neighbors, its nearest taller neighbor on the left and its nearest taller neighbor on the right. This graph turns out to always be connected, and it always has either exactly n minus 1 edges, forming a tree with no cycle, or exactly n edges, forming a tree plus one extra edge that creates exactly one cycle. So instead of searching for cycles directly, the real question becomes counting how many permutations produce a tree, since every other permutation is automatically cyclic.

> **A Simple Way to Picture This**
> 
> Picture the permutation as a skyline of towers of different heights. Every tower reaches out to shake hands with the nearest taller tower on its left and on its right. Most of the time this handshake network forms a tree, spreading out with no loops. Occasionally, an extra handshake sneaks in and closes a loop, and that is exactly when the permutation counts as cyclic.

---

## Understand with Examples

### Example: p = 3 1 4 2

Position 1 holds 3, position 2 holds 1, position 3 holds 4, position 4 holds 2. Position 1's nearest taller neighbor to the right is position 3, holding 4. Position 2's nearest taller neighbor to the left is position 1, and to the right is position 3. Position 3, holding the largest value, has no taller neighbor on either side. Position 4's nearest taller neighbor to the left is position 3. This produces edges between 1 and 3, between 2 and 1, between 2 and 3, and between 4 and 3, exactly 4 edges among 4 nodes, one more than a tree would have, so this permutation is cyclic.

![With 4 nodes and 4 edges, one edge more than a tree needs, this permutation's graph contains a cycle.](../images/cf-1391c-cyclic-permutations/1786228909651-686667935.png)

*With 4 nodes and 4 edges, one edge more than a tree needs, this permutation's graph contains a cycle.*

### Why n = 4 gives exactly 16 cyclic permutations

Out of all 24 permutations of length 4, exactly 8 of them produce a tree graph with no cycle, and the remaining 16 produce a graph with exactly one cycle. This matches the given answer of 16 cyclic permutations for n equal to 4.

![Out of 24 total permutations for n equal to 4, 8 form trees and the remaining 16 are cyclic.](../images/cf-1391c-cyclic-permutations/1786228918008-144553206.png)

*Out of 24 total permutations for n equal to 4, 8 form trees and the remaining 16 are cyclic.*

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the graph built this way is always connected, and it always has either n minus 1 edges, a tree, or n edges, a tree plus one cycle-forming edge, never fewer and never more.  
>   
> Observation 2: this means counting cyclic permutations is the same as counting total permutations minus the permutations whose graph happens to be a tree.  
>   
> Observation 3: a permutation produces a tree exactly when it can be built by a very specific process, placing the values n, n minus 1, down to 1 one at a time, each time choosing to place the current value at either the leftmost or the rightmost still-empty position in the final array.  
>   
> Observation 4: placing the very first value, n, has only one possible position since the array is entirely empty, but each of the remaining n minus 1 values has exactly two choices, leftmost empty slot or rightmost empty slot, giving exactly 2 raised to the power n minus 1 tree-forming permutations in total.

![Placing values from largest to smallest, always at either end of the remaining empty slots, produces exactly every tree permutation.](../images/cf-1391c-cyclic-permutations/1786228925716-576970150.png)

*Placing values from largest to smallest, always at either end of the remaining empty slots, produces exactly every tree permutation.*

This means the final answer is simply the total number of permutations, n factorial, minus 2 raised to the power n minus 1, all taken modulo 1000000007.

---

## Brute Force Solution

The most direct way to solve this is to generate every permutation of length n, build its graph exactly as described, check whether that graph contains a cycle, and count how many permutations pass that check.

### Step by step algorithm

- Generate every possible permutation of the numbers 1 through n.
- For each permutation, build the graph by finding, for every position, its nearest taller neighbor to the left and to the right.
- Check whether the resulting graph contains a simple cycle, for example by comparing the edge count to n minus 1, or by running a cycle detection search.
- Count how many permutations produce a graph containing at least one cycle.

![Building and checking the graph for every single permutation eventually finds the correct count, but at enormous cost.](../images/cf-1391c-cyclic-permutations/1786228931005-471534173.png)

*Building and checking the graph for every single permutation eventually finds the correct count, but at enormous cost.*

**python**

```python
from itertools import permutations


def has_cycle(n, edges):
    adj = {i: [] for i in range(n)}
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)
    visited = [False] * n

    def dfs(u, parent):
        visited[u] = True
        for v in adj[u]:
            if v == parent:
                continue
            if visited[v] or dfs(v, u):
                return True
        return False

    return any(not visited[i] and dfs(i, -1) for i in range(n))


def brute_force(n):
    count = 0
    for p in permutations(range(1, n + 1)):
        edges = set()
        for i in range(n):
            for j in range(i - 1, -1, -1):
                if p[j] > p[i]:
                    edges.add((min(i, j), max(i, j)))
                    break
            for j in range(i + 1, n):
                if p[j] > p[i]:
                    edges.add((min(i, j), max(i, j)))
                    break
        if has_cycle(n, edges):
            count += 1
    return count
```

**java**

```java
static boolean hasCycle(int n, Set<int[]> edges) { /* build adjacency, run DFS with parent tracking */ return false; }

static int bruteForce(int n) {
    // Generate every permutation of 1..n, build the graph, and check for a cycle.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return 0;
}
```

**cpp**

```cpp
bool hasCycle(int n, vector<pair<int,int>>& edges) { /* build adjacency, run DFS with parent tracking */ return false; }

int bruteForce(int n) {
    // Generate every permutation of 1..n, build the graph, and check for a cycle.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return 0;
}
```

### Why the code is written this way

- Every permutation is generated exactly once, guaranteeing the count is exact.
- The graph is rebuilt from scratch for each permutation, using a direct nearest-taller-neighbor scan.
- A standard depth first search with parent tracking detects any cycle in the resulting graph.

---

## Analyze the Brute Force

This method is correct, since it examines every permutation directly. But the number of permutations of length n is n factorial, which grows explosively, and n can reach a million, making this approach entirely impossible beyond the smallest inputs.

> **Time and Space Complexity**
> 
> Time: O(n factorial times n), completely infeasible for anything beyond roughly n equal to 10.  
> Space: O(n) per permutation examined.

The brute force wastes all of its effort rebuilding and checking graphs one permutation at a time. Recognizing the fixed structure of these graphs, always a tree or a tree plus one edge, removes the need to build any graph at all.

---

## Optimize the Solution

Since every permutation's graph is either a tree or a tree plus one cycle-forming edge, count the tree-forming permutations directly using the leftmost-or-rightmost placement process, then subtract that count from the total number of permutations.

- Compute n factorial modulo 1000000007, the total number of permutations of length n.
- Compute 2 raised to the power n minus 1, modulo 1000000007, the number of tree-forming, non-cyclic permutations.
- Subtract the second value from the first, taking care to stay within the modulus.
- Report the result as the count of cyclic permutations.

---

## Optimized Solution

### Dry run for n = 4

The total number of permutations of length 4 is 4 factorial, which is 24. The number of tree-forming permutations is 2 raised to the power 3, which is 8. Subtracting gives 24 minus 8, which is 16, matching the given answer exactly.

### Why This Works

Every permutation's graph falls into exactly one of two cases, a tree with n minus 1 edges or a tree plus one extra edge forming exactly one cycle, so every permutation that is not tree-forming must be cyclic. The leftmost-or-rightmost placement process visits every tree-forming permutation exactly once, since placing the largest remaining value at either end and continuing downward always produces a valid tree structure, and every tree structure can be uniquely undone by this same process in reverse. This gives an exact count of 2 raised to the power n minus 1 tree-forming permutations, leaving n factorial minus that amount as the exact count of cyclic permutations.

![Subtracting the tree-forming count from the total permutation count directly gives the cyclic permutation count.](../images/cf-1391c-cyclic-permutations/1786228936912-908274216.png)

*Subtracting the tree-forming count from the total permutation count directly gives the cyclic permutation count.*

### Code walkthrough

**python**

```python
MOD = 1_000_000_007


def solve(n):
    fact = 1
    for i in range(1, n + 1):
        fact = fact * i % MOD
    trees = pow(2, n - 1, MOD)
    return (fact - trees) % MOD
```

**java**

```java
static final long MOD = 1_000_000_007L;

static long solve(int n) {
    long fact = 1;
    for (int i = 1; i <= n; i++) fact = fact * i % MOD;
    long trees = modPow(2, n - 1, MOD);
    return ((fact - trees) % MOD + MOD) % MOD;
}

static long modPow(long base, long exp, long mod) {
    long result = 1;
    base %= mod;
    while (exp > 0) {
        if ((exp & 1) == 1) result = result * base % mod;
        base = base * base % mod;
        exp >>= 1;
    }
    return result;
}
```

**cpp**

```cpp
const long long MOD = 1000000007;

long long modPow(long long base, long long exp, long long mod) {
    long long result = 1;
    base %= mod;
    while (exp > 0) {
        if (exp & 1) result = result * base % mod;
        base = base * base % mod;
        exp >>= 1;
    }
    return result;
}

long long solve(int n) {
    long long fact = 1;
    for (int i = 1; i <= n; i++) fact = fact * i % MOD;
    long long trees = modPow(2, n - 1, MOD);
    return ((fact - trees) % MOD + MOD) % MOD;
}
```

---

## Further Optimization (If Possible)

Computing n factorial already takes only a single pass, and computing the power of 2 with fast exponentiation takes only a logarithmic number of steps. Since reading n itself already takes constant time, this is already the fastest possible approach for a single query.

> **Why There Is Only One Real Rule Here**
> 
> Once the tree-forming count is known through the placement bijection, the entire answer collapses into one subtraction. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every permutation) | O(n factorial times n) | O(n) | Correct only for tiny n, hopelessly slow otherwise. |
| Optimized (complementary counting) | O(n) | O(1) extra | The expected answer, a direct formula once the tree-forming bijection is understood. |

---

## Key Takeaways

The core idea is that every permutation's graph is either a tree or a tree with exactly one extra edge, so counting the tree-forming permutations directly through a placement bijection turns an intractable search into a simple subtraction.

### Common Mistakes

- Trying to detect cycles directly for each permutation instead of using the fixed tree-or-tree-plus-one structure.
- Forgetting to apply the modulus after subtraction, which can produce a negative result in some programming languages.
- Miscounting the exponent in 2 raised to the power n minus 1, using n instead of n minus 1.
- Assuming small special cases like n equal to 1 or 2 behave the same as larger n, when they always give zero cyclic permutations.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 3 | Always gives some cyclic permutations, computed directly by the formula. |
| Very large n, close to 1000000 | The formula still applies directly, computed using fast modular exponentiation. |
| Negative intermediate subtraction result | Add the modulus back before taking the final modulus to keep the result non-negative. |
| n equals 1 or 2 (outside the stated constraints) | The formula would give zero, matching the fact that no cycle needing 3 nodes can ever form. |

### Interview Tips

This problem rewards recognizing when complementary counting turns an intractable direct count into an easy one. Explaining the placement bijection clearly, that tree-forming permutations correspond exactly to sequences of leftmost-or-rightmost choices, shows a deep understanding of why the final formula is exactly correct rather than just an observed pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you prove the graph always has n minus 1 or n edges, think about how each node contributes at most one edge looking left and one edge looking right, with the maximum element contributing none.  
>   
> If they say what if the graph needed exactly two cycles instead of at least one, think about how the complementary count would need to change to a more detailed case analysis.  
>   
> If they say can you handle many queries of different n efficiently, think about precomputing factorials and powers of 2 up front instead of recomputing them for every query.

### Interview Follow up Questions

- How would you answer many queries for different values of n efficiently, without recomputing the factorial every time?
- Can you prove why the leftmost-or-rightmost placement process visits every tree-forming permutation exactly once?
- What changes if the graph were built using nearest smaller neighbors instead of nearest taller neighbors?
- How would you count permutations whose graph contains at least two independent cycles instead of at least one?

### Pattern Connections

- Complementary counting problems, where counting the complement is dramatically easier than counting the target directly.
- Constructive bijection problems, where a counting question is answered by finding an exact one to one correspondence with simple sequences of choices.
- Cartesian tree and nearest-greater-element structures, which appear throughout problems involving skyline or monotonic stack style graphs.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time to compute the factorial, plus O(log n) time for fast exponentiation, using O(1) extra space.

---

## Final Summary

- Pattern: complementary counting using a constructive bijection.
- Core Idea: every permutation's graph is a tree or a tree plus one edge, so cyclic permutations equal the total permutations minus the tree-forming ones, counted by a leftmost-or-rightmost placement process.
- Time: O(n) for the optimized method. O(n factorial times n) for the brute force.
- Space: O(1) extra for the optimized method. O(n) for the brute force.
- Most Important Observation: tree-forming permutations correspond exactly to placing values from largest to smallest at either end of the remaining empty slots, giving 2 raised to the power n minus 1 of them.
- Interview Difficulty: hard, a strong example of turning a structural graph observation into a clean closed form count.
- One line memory trick: total permutations minus 2 to the power n minus 1 gives the cyclic count.

---

# Practice in the code editor

## Problem

A permutation of length n is an array of n distinct integers from 1 to n in any order.

For a permutation p of length n, build an undirected graph with n nodes (one node per index) as follows:
- for every 1  p_i, and add an edge between nodes i and j;
- for every 1  p_i, and add an edge between nodes i and j.

If no such j exists, no edge is added. Edges connect indices, not values. For example, for n = 4 and p = [3,1,4,2] the edges are (1,3), (2,1), (2,3) and (4,3).

A permutation p is cyclic if its graph contains at least one simple cycle. A simple cycle is a sequence of k >= 3 distinct nodes v_1, v_2, ..., v_k such that v_i and v_(i+1) share an edge for every 1 <= i < k, and v_1 and v_k also share an edge.

Given n, find the number of cyclic permutations of length n. Since the number may be very large, print it modulo 10^9 + 7.

Input format:
A single line containing the integer n.

Output format:
Print a single integer, the number of cyclic permutations of length n modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  n = 4
Output: 16
```

There are 4! = 24 permutations. Exactly 2^(n-1) = 8 of them give a graph without a cycle (those that increase up to the value n and then decrease), so 24 - 8 = 16 are cyclic.
**Example 2**

```
Input:  n = 3
Output: 2
```

The cyclic permutations are [2,1,3] and [3,1,2]. For [3,1,2] the edges are (2,1), (2,3) and (3,1), which form a triangle.
**Example 3**

```
Input:  n = 5
Output: 104
```

5! - 2^4 = 120 - 16 = 104.

## Constraints

- `3 <= n <= 10^6`

## Hints

<details><summary>Hint 1</summary>

The graph built this way is always connected, with either n - 1 edges, a tree, or n edges, a tree plus one cycle-forming edge.

</details>

<details><summary>Hint 2</summary>

A permutation forms a tree exactly when it can be built by placing values n down to 1, each at either end of the remaining empty slots.

</details>

<details><summary>Hint 3</summary>

This gives exactly 2 to the power n - 1 tree-forming permutations, so the cyclic count is n factorial minus that amount, modulo 1000000007.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 1000000007;

long long modPow(long long base, long long exp, long long mod) {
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
    int n;
    cin >> n;

    // Write your solution here.
    // Compute n! mod MOD, subtract 2^(n-1) mod MOD, keep the result non-negative.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static final long MOD = 1_000_000_007L;

    static long modPow(long base, long exp, long mod) {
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
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();

        // Write your solution here.
        // Compute n! mod MOD, subtract 2^(n-1) mod MOD, keep the result non-negative.
    }
}

```

**python**

```python
MOD = 1_000_000_007


def main():
    n = int(input())

    # Write your solution here.
    # Compute n! mod MOD, subtract pow(2, n - 1, MOD), keep the result non-negative.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const MOD = 1000000007n;

// Write your solution here.
// Compute n! mod MOD, subtract 2^(n-1) mod MOD, keep the result non-negative.

```

## Sample test cases

**Test 1**

Input:

```
4
```

Expected output:

```
16
```
**Test 2**

Input:

```
3
```

Expected output:

```
2
```

