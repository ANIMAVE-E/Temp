# Xenia and Bit Operations

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: trees, segment-tree, bit-manipulation · Category: Trees

> Maintain the result of an alternating OR then XOR pairwise reduction over a sequence under point updates, using a segment tree with a level dependent operation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-339d-xenia-and-bit-operations  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-339d-xenia-and-bit-operations

## Problem Statement

Given a sequence of 2 to the power n non-negative integers, repeatedly combine adjacent pairs, first using bitwise OR, then bitwise XOR, then OR again, alternating with every round, until only a single value remains. Process a series of updates, each setting some position in the original sequence to a new value, and after every update, report the resulting single final value.

![Alternating rounds of bitwise OR and XOR combine adjacent pairs down to a single final value, and each update must efficiently recompute this value.](../images/cf-339d-xenia-and-bit-operations/1786436006816-377395578.png)

*Alternating rounds of bitwise OR and XOR combine adjacent pairs down to a single final value, and each update must efficiently recompute this value.*

| Field | Detail |
|---|---|
| Problem Summary | Maintain a sequence under point updates, reporting the result of repeatedly OR-then-XOR combining adjacent pairs down to 1 value after each update. |
| Input | The sequence's size as a power of 2, the sequence itself, and a series of position and value update pairs. |
| Output | The final combined value after each update. |
| Constraints | The number of updates can be large enough that rebuilding the entire reduction from scratch after every update is far too slow. |
| Requirements | The very first round of combining always uses bitwise OR, alternating to XOR, then OR again, and so on, with every subsequent round. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Segment tree with a level dependent operation, recognizing that the alternating pairwise reduction is exactly what a complete binary tree over the sequence represents, letting a single update only touch its direct ancestors. |
| Difficulty | Advanced |
| Tags | Trees, Segment Tree, Bit Manipulation |
| Interview Focus | Recognizing that a repeated pairwise combining process maps directly onto a tree structure, where each level corresponds to 1 round, letting updates be handled by only touching a small path instead of the whole structure. |

---

## Understand the Problem

Since combining adjacent pairs 1 round at a time is exactly how a complete binary tree built over the original sequence works, with the sequence itself sitting at the leaves and every internal node holding the combined result of its 2 children, the operation used at any given internal node depends only on how many rounds of combining separate it from the leaves, alternating OR and XOR level by level. Because this structure is fixed once built, changing a single leaf's value only ever needs to update the small number of ancestors directly above it, never the rest of the tree.

> **A Simple Way to Picture This**
> 
> Picture a tournament bracket where every round alternates between 2 different scoring rules, changing 1 player's starting score only ever needs to recompute the handful of matches directly above them, not the entire bracket.

---

## Understand with Examples

### Example: sequence 1, 2, 3, 4

Combining adjacent pairs with OR first gives 1 OR 2 equals 3, and 3 OR 4 equals 7, leaving the sequence 3, 7. Combining this remaining pair with XOR gives 3 XOR 7 equals 4, the final value. Updating the first position back to its own original value of 1 leaves the final value unchanged at 4.

![Storing every level of the alternating OR and XOR reduction in a tree structure lets an update recompute only the small path of ancestors above the changed position.](../images/cf-339d-xenia-and-bit-operations/1786436009002-197434825.png)

*Storing every level of the alternating OR and XOR reduction in a tree structure lets an update recompute only the small path of ancestors above the changed position.*

### Example: why only ancestors matter

Changing the very first value in the sequence only ever affects the pair it was originally combined with, and then whatever that combined result was itself combined with at the next round, and so on up to the final value, while every other branch of the reduction, untouched by this change, keeps its already computed result exactly as it was.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the alternating pairwise reduction described in the problem is exactly what a complete binary tree built over the sequence computes, level by level.  
>   
> Observation 2: the operation used at any internal node of this tree depends only on its distance from the leaves, alternating OR and XOR consistently at every level.  
>   
> Observation 3: changing a single leaf's value only ever changes the values stored at its direct ancestors, since every other part of the tree is entirely unaffected.  
>   
> Observation 4: recomputing just this small path of ancestors after an update, rather than rebuilding the entire tree, is enough to correctly maintain the final value.  
>   
> Observation 5: the number of ancestors any single leaf has is exactly the number of rounds needed to reduce the whole sequence down to 1 value, a small quantity even for a large sequence.

![Recomputing only the small path of ancestors directly above a changed leaf, rather than the entire tree, is enough to keep the final value correct after every update.](../images/cf-339d-xenia-and-bit-operations/1786436010605-313755170.png)

*Recomputing only the small path of ancestors directly above a changed leaf, rather than the entire tree, is enough to keep the final value correct after every update.*

This turns the problem into building the tree once, followed by a short path recomputation after every update.

---

## Brute Force Solution

A brute force approach might, after every single update, rebuild the entire alternating reduction from scratch, recombining every adjacent pair at every round until the final value is reached again.

### Step by step algorithm

- Apply the given update directly to the original sequence.
- Starting from this updated sequence, combine every adjacent pair using bitwise OR to form the next round's sequence.
- Continue combining adjacent pairs, alternating between XOR and OR with every subsequent round.
- Repeat this process until only a single value remains.
- Report this final value, then repeat the entire process again for the next update.

![Rebuilding the entire alternating reduction from scratch after every single update repeats work that recomputing just a small ancestor path would avoid entirely.](../images/cf-339d-xenia-and-bit-operations/1786436012289-678610450.png)

*Rebuilding the entire alternating reduction from scratch after every single update repeats work that recomputing just a small ancestor path would avoid entirely.*

**python**

```python
def brute_force(a, n, updates):
    results = []
    for p, b in updates:
        a[p] = b
        level = a[:]
        use_or = True
        while len(level) > 1:
            next_level = []
            for i in range(0, len(level), 2):
                if use_or:
                    next_level.append(level[i] | level[i + 1])
                else:
                    next_level.append(level[i] ^ level[i + 1])
            level = next_level
            use_or = not use_or
        results.append(level[0])
    return results
```

**java**

```java
static long[] bruteForce(long[] a, int n, long[][] updates) {
    // Rebuild the entire reduction from scratch after every
    // update, far too slow once there are many updates.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new long[updates.length];
}
```

**cpp**

```cpp
vector<long long> bruteForce(vector<long long>& a, int n, vector<pair<int,long long>>& updates) {
    // Rebuild the entire reduction from scratch after every
    // update, far too slow once there are many updates.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every round of combining is performed directly, guaranteeing correctness by exactly following the problem's own reduction rule.
- Alternating between OR and XOR with every round matches the problem's requirement exactly.
- This approach works correctly, but rebuilding the entire reduction after every single update becomes far too slow once there are many updates on a large sequence.

---

## Analyze the Brute Force

Rebuilding the entire reduction after every update means the total work grows with the sequence's size multiplied by the number of updates, which becomes impractical once there are many updates, especially since a single update only ever actually changes a small path of ancestor values, leaving the vast majority of the reduction completely unaffected.

> **Time and Space Complexity**
> 
> Time: O(sequence size times number of updates), from rebuilding after every update.  
> Space: O(sequence size), for the working sequence.

This motivates storing the reduction as a tree once and recomputing only the ancestors of each changed position.

---

## Optimize the Solution

Build a complete binary tree once, with the original sequence at the leaves and every internal node storing the combined result of its 2 children, using OR or XOR depending on that node's distance from the leaves. For each update, change the corresponding leaf, then walk upward recomputing each ancestor's value in turn until the root is reached.

![Building the reduction as a tree once, then recomputing only the changed leaf's ancestors after each update, replaces rebuilding the entire reduction from scratch.](../images/cf-339d-xenia-and-bit-operations/1786436014038-522663447.png)

*Building the reduction as a tree once, then recomputing only the changed leaf's ancestors after each update, replaces rebuilding the entire reduction from scratch.*

- Place the original sequence's values at the tree's leaf positions.
- For every internal node, compute its value as the OR or XOR of its 2 children, alternating consistently based on how far that node sits from the leaves.
- For each update, change the value stored at the corresponding leaf.
- Walk upward from this leaf, recomputing every ancestor's value in turn, using the correct alternating operation at each level.
- Once this walk reaches the root, report the root's value as the answer for this update.

---

## Optimized Solution

### Dry run for sequence 1, 2, 3, 4

Building the tree once gives leaves 1, 2, 3, 4, an OR level combining them into 3 and 7, and an XOR level combining those into a root value of 4. Updating the first leaf back to 1 changes nothing, since it already held that value, so recomputing its ancestors upward still gives 3, then 7, then a root value of 4, matching the earlier walkthrough exactly.

### Why This Works

Since the tree exactly mirrors the problem's own alternating reduction, with every level corresponding to 1 round of combining and the operation used at each level fixed by its distance from the leaves, changing a single leaf's value can only ever affect the values stored along the direct path from that leaf up to the root, since every other branch of the tree depends on entirely different leaves, so recomputing just this short path correctly and completely restores the true final value after every update.

### Code walkthrough

**python**

```python
def build_and_query(a, n, updates):
    size = 1 << n
    tree = [0] * (2 * size)
    for i in range(size):
        tree[size + i] = a[i]

    def height(i):
        h = 0
        while i < size:
            i <<= 1
            h += 1
        return h

    def recompute(i):
        left, right = tree[2 * i], tree[2 * i + 1]
        tree[i] = (left | right) if height(i) % 2 == 1 else (left ^ right)

    for i in range(size - 1, 0, -1):
        recompute(i)

    results = []
    for p, b in updates:
        i = size + (p - 1)
        tree[i] = b
        i //= 2
        while i >= 1:
            recompute(i)
            i //= 2
        results.append(tree[1])
    return results
```

**java**

```java
static long[] tree;
static int size;

static int height(int i) {
    int h = 0;
    while (i < size) { i <<= 1; h++; }
    return h;
}

static void recompute(int i) {
    long left = tree[2 * i], right = tree[2 * i + 1];
    tree[i] = (height(i) % 2 == 1) ? (left | right) : (left ^ right);
}

static long[] solve(long[] a, int n, int[][] updates) {
    size = 1 << n;
    tree = new long[2 * size];
    for (int i = 0; i < size; i++) tree[size + i] = a[i];
    for (int i = size - 1; i >= 1; i--) recompute(i);

    long[] results = new long[updates.length];
    for (int q = 0; q < updates.length; q++) {
        int p = updates[q][0], b = updates[q][1];
        int i = size + (p - 1);
        tree[i] = b;
        i /= 2;
        while (i >= 1) {
            recompute(i);
            i /= 2;
        }
        results[q] = tree[1];
    }
    return results;
}
```

**cpp**

```cpp
vector<long long> tree;
int treeSize;

int heightOf(int i) {
    int h = 0;
    while (i < treeSize) { i <<= 1; h++; }
    return h;
}

void recompute(int i) {
    long long left = tree[2 * i], right = tree[2 * i + 1];
    tree[i] = (heightOf(i) % 2 == 1) ? (left | right) : (left ^ right);
}

vector<long long> solve(vector<long long>& a, int n, vector<pair<int,long long>>& updates) {
    treeSize = 1 << n;
    tree.assign(2 * treeSize, 0);
    for (int i = 0; i < treeSize; i++) tree[treeSize + i] = a[i];
    for (int i = treeSize - 1; i >= 1; i--) recompute(i);

    vector<long long> results;
    for (auto& [p, b] : updates) {
        int i = treeSize + (p - 1);
        tree[i] = b;
        i /= 2;
        while (i >= 1) {
            recompute(i);
            i /= 2;
        }
        results.push_back(tree[1]);
    }
    return results;
}
```

---

## Further Optimization (If Possible)

Since the tree has a height proportional to n, the number of doublings in the sequence's size, and each update only ever recomputes this many ancestors, this approach already runs in time proportional to n per update, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every ancestor of a changed leaf must be recomputed at least once to correctly reflect the change, so no approach can skip fewer than this many recomputations per update.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rebuild after every update) | O(sequence size times number of updates) | O(sequence size) | Correct but far too slow once there are many updates. |
| Segment tree with level dependent operation | O((sequence size plus number of updates) times n) | O(sequence size), for the tree | The expected and correct approach, updating only the small ancestor path each time. |

---

## Key Takeaways

The core idea is that a repeated pairwise combining process maps directly onto a complete binary tree, where each level corresponds to 1 round, letting a single update efficiently recompute only its direct ancestors instead of the entire structure.

### Common Mistakes

- Applying the wrong operation at a given tree level, mixing up which levels should use OR versus XOR.
- Forgetting to recompute every single ancestor up to the root after an update, stopping partway through the path.
- Rebuilding the entire tree from scratch on every update instead of only walking the changed leaf's ancestor path.
- Miscounting a node's height from the leaves, causing it to alternate the operation incorrectly.

### Edge Cases

| Case | Detail |
|---|---|
| The smallest possible sequence with just 2 elements | Correctly reduces in a single OR combining step, since only 1 round is ever needed. |
| An update that sets a position back to its own original value | Correctly leaves the final value unchanged, since nothing actually differs after recomputation. |
| A sequence where n itself is large | Correctly handled, since the tree's height, and therefore the per update cost, only grows proportionally to n. |
| Every value in the sequence being 0 | Correctly results in a final value of 0, since combining zeroes with either OR or XOR always yields 0. |

### Interview Tips

This problem rewards recognizing that a described step by step reduction process, here alternating OR and XOR rounds, is often secretly describing a tree structure, and that this recognition immediately suggests an efficient point update strategy. Clearly explaining why an update only ever affects a small ancestor path, never the rest of the tree, demonstrates a strong grasp of how segment tree style structures localize the effect of changes.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if 3 or more different operations needed to alternate instead of just 2, think about how the height based operation selection would simply need to cycle through more choices.  
>   
> If they say what if you needed to query the combined value of an arbitrary contiguous range, not the whole sequence, think about how a more general segment tree query would need to be layered on top of this same structure.  
>   
> If they say can you support updates to a range of positions at once instead of just 1, think about how lazy propagation techniques might need to be introduced.

### Interview Follow up Questions

- How would this approach change if 3 or more operations needed to alternate across levels instead of just 2?
- How would you extend this structure to answer queries about the combined value of an arbitrary contiguous range?
- What would change if updates needed to apply to an entire range of positions at once?
- How would you adapt this approach if the alternation pattern itself could change between test cases?

### Pattern Connections

- Segment trees, a foundational data structure whenever a sequence needs efficient point updates alongside some aggregated query.
- Level dependent tree operations, a recurring idea whenever a computation's rule depends on depth or distance from the leaves.
- Localized update propagation, a widely applicable principle whenever a tree structure ensures a single change only affects a bounded path.

> **Complexity Summary**
> 
> The segment tree with level dependent operation approach runs in O((sequence size plus number of updates) times n) time, using O(sequence size) space for the tree.

---

## Final Summary

- Pattern: segment tree with a level dependent alternating operation.
- Core Idea: the alternating pairwise reduction is exactly a complete binary tree, letting updates recompute only a leaf's direct ancestors.
- Time: O((sequence size plus number of updates) times n), from building once and updating a short path per query.
- Space: O(sequence size), for storing the tree.
- Most Important Observation: a single leaf's value only ever affects the values stored at its own ancestors, never any other branch.
- Interview Difficulty: advanced, a rewarding exercise in mapping a described reduction process onto a segment tree.
- One line memory trick: build the tree once, alternate OR and XOR by level, then recompute only the changed path per update.

---

# Practice in the code editor

## Problem

Xenia has a sequence a of 2^n non negative integers a_1, a_2, ..., a_(2^n). She calculates a value v for this sequence in several iterations:
- At the first iteration she writes a new sequence a_1 OR a_2, a_3 OR a_4, ..., a_(2^n - 1) OR a_(2^n), which has 2^(n-1) elements. That is the bitwise OR of each adjacent pair.
- At the second iteration she writes the bitwise XOR of each adjacent pair of the sequence from the first iteration.
- At the third iteration she uses OR again, at the fourth XOR, and so on: OR and XOR alternate, always starting with OR.
- In the end one element remains, and that element is v.

For example, for a = (1, 2, 3, 4): (1, 2, 3, 4) becomes (1 OR 2 = 3, 3 OR 4 = 7), which becomes (3 XOR 7 = 4), so v = 4.

You are also given m queries. Each query is a pair p, b and means the assignment a_p = b. The assignments are permanent, so each query works on the sequence left by the previous ones. After every query, print the new value v.

Input format: the first line contains two integers n and m. The second line contains 2^n integers a_1, a_2, ..., a_(2^n). Each of the next m lines contains two integers p and b describing one query.

Output format: print m lines. The i-th line contains the value v after the i-th query.

## Examples

**Example 1**

```
Input:  n = 2, m = 2, a = [1,2,3,4], queries = [[2,4],[4,2]]
Output: 2
6
```

After a_2 = 4 the sequence is (1,4,3,4): OR gives (5,7) and XOR gives 2. After a_4 = 2 the sequence is (1,4,3,2): OR gives (5,3) and XOR gives 6.
**Example 2**

```
Input:  n = 2, m = 1, a = [1,2,3,4], queries = [[1,1]]
Output: 4
```

Setting a_1 = 1 does not change the sequence (1,2,3,4). OR gives (3,7) and XOR gives 3 XOR 7 = 4.
**Example 3**

```
Input:  n = 1, m = 1, a = [5,3], queries = [[1,0]]
Output: 3
```

After the query the sequence is (0,3). With n = 1 there is only one iteration, an OR, so v = 0 OR 3 = 3.

## Constraints

- `1 <= n <= 17`
- `1 <= m <= 10^5`
- `0 <= a_i < 2^30`
- `1 <= p <= 2^n`
- `0 <= b < 2^30`

## Hints

<details><summary>Hint 1</summary>

The alternating reduction is exactly a complete binary tree built over the sequence.

</details>

<details><summary>Hint 2</summary>

Each tree level uses OR or XOR depending on its distance from the leaves.

</details>

<details><summary>Hint 3</summary>

An update only needs to recompute the changed leaf's ancestors, not the whole tree.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    int size = 1 << n;
    vector<long long> a(size);
    for (auto &v : a) cin >> v;
    vector<pair<int,long long>> updates(m);
    for (auto &[p, b] : updates) cin >> p >> b;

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
        int size = 1 << n;
        long[] a = new long[size];
        for (int i = 0; i < size; i++) a[i] = sc.nextLong();
        int[][] updates = new int[m][2];
        for (int i = 0; i < m; i++) {
            updates[i][0] = sc.nextInt();
            updates[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    a = list(map(int, input().split()))
    updates = [tuple(map(int, input().split())) for _ in range(m)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);
const updates = [];
for (let i = 0; i < m; i++) updates.push(lines[2 + i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 1
1 2 3 4
1 1
```

Expected output:

```
4
```

