# Sum in Binary Tree

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: bitmasks · Category: Bit Manipulation Bitmasks

> Find the sum of vertex numbers from the root to a given vertex in a sequentially numbered binary tree, by walking upward through repeated integer division by two.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1843c-sum-in-binary-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1843c-sum-in-binary-tree

## Problem Statement

An infinite tree is built starting from a root numbered 1, where every vertex has exactly two children, and every vertex is numbered sequentially, layer by layer, in the order it is created. Given a vertex number n, find the sum of every vertex number along the path from the root, vertex 1, down to vertex n.

![Every vertex in this tree has exactly two children, numbered sequentially layer by layer from the root.](../images/cf-1843c-sum-in-binary-tree/1786261216490-768318918.png)

*Every vertex in this tree has exactly two children, numbered sequentially layer by layer from the root.*

| Field | Detail |
|---|---|
| Problem Summary | Find the sum of vertex numbers along the path from the root to a given vertex n in this sequentially numbered binary tree. |
| Input | Several test cases, each a single integer n. |
| Output | For each test case, the sum of vertex numbers along the root to n path. |
| Constraints | n is between 1 and 10000000000000000. |
| Requirements | None beyond correctly identifying every ancestor of n up to the root. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary heap parent traversal via integer division. |
| Difficulty | Beginner |
| Tags | Bitmasks |
| Interview Focus | Recognizing that this sequential numbering is exactly the classic binary heap indexing scheme, where a vertex's parent is always found by dividing its number by two. |

---

## Understand the Problem

Since every vertex has exactly two children and vertices are numbered layer by layer in order, this numbering scheme is exactly the same one used in binary heaps stored as arrays. In this scheme, the parent of any vertex numbered v is always found at position v divided by two, using integer division, and repeating this division from n all the way down eventually reaches the root, vertex 1.

> **A Simple Way to Picture This**
> 
> Picture a family tree where every child's number is either exactly double their parent's number, or one more than double. Working backward from any descendant, dividing by two and dropping any remainder always lands exactly on that descendant's parent, since this is precisely how the numbering was built in the first place.

---

## Understand with Examples

### Example: n = 10

Starting at vertex 10, dividing by two gives vertex 5. Dividing 5 by two, using integer division, gives vertex 2. Dividing 2 by two gives vertex 1, the root. The full path is 10, 5, 2, 1, and summing these gives 10 plus 5 plus 2 plus 1, which is 18, matching the expected output.

![Repeatedly dividing by two traces the path from any vertex directly back up to the root.](../images/cf-1843c-sum-in-binary-tree/1786261218441-578993473.png)

*Repeatedly dividing by two traces the path from any vertex directly back up to the root.*

### Example: n = 37

Starting at vertex 37, dividing by two repeatedly gives 18, then 9, then 4, then 2, then 1. The full path is 37, 18, 9, 4, 2, 1, and summing these values gives 71, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: this tree's numbering scheme is exactly the standard binary heap indexing pattern, where every vertex's two children are found at twice its number and twice its number plus one.  
>   
> Observation 2: reversing this relationship, the parent of any vertex v is always found at v divided by two, using integer division to drop any remainder.  
>   
> Observation 3: starting at n and repeatedly applying this parent relationship always reaches vertex 1 eventually, since the vertex number strictly decreases at every step until it can decrease no further.  
>   
> Observation 4: summing every vertex visited along this walk, from n all the way down to 1, directly gives the answer, since this walk traces out exactly the root to n path in reverse.

![Repeated integer division by two walks the exact same path as climbing from a vertex up to the root.](../images/cf-1843c-sum-in-binary-tree/1786261219998-188359045.png)

*Repeated integer division by two walks the exact same path as climbing from a vertex up to the root.*

This turns the whole problem into a simple loop, adding the current vertex number to a running total and halving it using integer division, until reaching 0.

---

## Brute Force Solution

Since this tree is only conceptual and never actually built as a data structure, the direct way to solve this is exactly the same walk described above, simulated with a simple loop, since there is no larger structure to search through in the first place.

### Step by step algorithm

- Start a running total at 0, and set the current vertex to n.
- Add the current vertex number to the running total.
- Replace the current vertex with its parent, found by dividing it by two using integer division.
- Repeat until the current vertex reaches 0, then report the running total.

![Walking upward from n to the root, summing every vertex visited, directly answers the question.](../images/cf-1843c-sum-in-binary-tree/1786261221766-45493747.png)

*Walking upward from n to the root, summing every vertex visited, directly answers the question.*

**python**

```python
def solve(n):
    total = 0
    v = n
    while v >= 1:
        total += v
        v //= 2
    return total
```

**java**

```java
static long solve(long n) {
    long total = 0;
    long v = n;
    while (v >= 1) {
        total += v;
        v /= 2;
    }
    return total;
}
```

**cpp**

```cpp
long long solve(long long n) {
    long long total = 0;
    long long v = n;
    while (v >= 1) {
        total += v;
        v /= 2;
    }
    return total;
}
```

### Why the code is written this way

- The current vertex is always exactly the next ancestor to add, mirroring the actual path from n to the root.
- Integer division by two correctly computes the parent at every step, matching the heap-style numbering scheme.
- The loop stops exactly when the root's parent position, 0, is reached, having already included the root itself.

---

## Analyze the Brute Force

This method is already both correct and optimal, since the path from any vertex to the root in this tree has a length proportional to the logarithm of the vertex number, meaning even the largest allowed n only requires around 54 steps to reach the root.

> **Time and Space Complexity**
> 
> Time: O(log n), since the vertex number roughly halves at every step.  
> Space: O(1) extra.

There is no meaningful way to make this approach faster, since every vertex on the path genuinely needs to be visited at least once to include it in the sum, and the number of such vertices is already minimal.

---

## Optimize the Solution

The brute force approach here is already the optimized solution, since simulating the parent walk directly is both the simplest and fastest way to solve this problem.

- Initialize the running total to 0 and the current vertex to n.
- While the current vertex is at least 1, add it to the running total and move to its parent.
- Report the final running total once the walk reaches past the root.

---

## Optimized Solution

### Dry run for n = 15

Starting at vertex 15, dividing by two repeatedly gives 7, then 3, then 1. The full path is 15, 7, 3, 1, and summing these values gives 15 plus 7 plus 3 plus 1, which is 26, matching the expected output.

### Why This Works

Since this numbering scheme exactly matches the standard binary heap array indexing, where a vertex at position v has its parent at position v divided by two, walking upward from n by repeated integer division always retraces the true path to the root, one ancestor at a time, in the correct order. Summing every vertex visited during this walk is therefore exactly the sum requested by the problem.

![The parent-walk sum, computed with a simple loop, is already the fastest possible way to answer this question.](../images/cf-1843c-sum-in-binary-tree/1786261223302-589242452.png)

*The parent-walk sum, computed with a simple loop, is already the fastest possible way to answer this question.*

### Code walkthrough

**python**

```python
def solve(n):
    total = 0
    v = n
    while v >= 1:
        total += v
        v //= 2
    return total
```

**java**

```java
static long solve(long n) {
    long total = 0;
    long v = n;
    while (v >= 1) {
        total += v;
        v /= 2;
    }
    return total;
}
```

**cpp**

```cpp
long long solve(long long n) {
    long long total = 0;
    long long v = n;
    while (v >= 1) {
        total += v;
        v /= 2;
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since the path length is already only around 54 steps even for the largest allowed n, and every one of those steps is required to correctly include every ancestor in the sum, this approach is already as fast as it can possibly be. There is nothing left to remove.

> **Why There Is Only One Real Rule Here**
> 
> The entire problem is a single walk from n to the root, and every vertex along that walk must be counted. There is no shortcut that skips any of them.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Direct parent walk | O(log n) | O(1) extra | Both the simplest and the fastest approach, no further optimization needed. |

---

## Key Takeaways

The core idea is recognizing that this tree's numbering is exactly the standard binary heap indexing scheme, where the parent of any vertex is found by dividing its number by two, turning the entire problem into a short, direct walk from n to the root.

### Common Mistakes

- Trying to actually build or store the tree, when the parent of any vertex can be computed directly without ever constructing the structure.
- Using floating point division instead of integer division, which would produce an incorrect, non-integer parent value.
- Forgetting to include n itself in the sum, only summing its ancestors.
- Using a data type too small to hold the sum, since n itself can reach ten quadrillion, and the sum can be nearly double that.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | The path is just the root itself, giving a sum equal to 1. |
| n equals 2 or 3 | The path has exactly two vertices, n and the root, 1. |
| Very large n, near the upper constraint | The walk still finishes in only about 54 steps, since values roughly halve each time. |
| n already very small | The walk finishes almost immediately, with very few steps needed. |

### Interview Tips

This problem rewards recognizing a classic, widely reused numbering scheme, the binary heap array indexing pattern, hiding inside an unfamiliar tree description. Explaining clearly why integer division by two always finds the correct parent, and why the resulting walk is guaranteed to be short, shows a strong grasp of how implicit tree structures avoid the need for any actual pointers or stored structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if each vertex had three children instead of two, think about how the parent relationship would need to change to integer division by three instead.  
>   
> If they say can you find the lowest common ancestor of two given vertices using this same idea, think about repeatedly halving the larger of the two numbers until they meet.  
>   
> If they say what if you needed the product of the path instead of the sum, think about how the same walk would apply, just accumulating with multiplication instead of addition.

### Interview Follow up Questions

- How would you find the lowest common ancestor of two given vertex numbers in this same tree?
- What changes if each vertex had three children instead of two?
- Can you determine which layer, or depth, a given vertex number belongs to?
- How would you compute the product of the path instead of the sum, and how would overflow need to be handled?

### Pattern Connections

- Binary heap array indexing problems, where parent and child relationships are computed directly from position numbers.
- Implicit tree traversal problems, where no actual tree structure needs to be built or stored in memory.
- Any problem where repeated halving replaces an explicit search or traversal structure.

> **Complexity Summary**
> 
> The solution runs in O(log n) time and O(1) extra space, walking directly from n to the root through repeated integer division.

---

## Final Summary

- Pattern: binary heap parent traversal via integer division.
- Core Idea: this tree's numbering matches the standard binary heap indexing scheme, so the parent of any vertex is found by dividing its number by two.
- Time: O(log n), walking from n to the root.
- Space: O(1) extra.
- Most Important Observation: no actual tree structure ever needs to be built, since every parent relationship is computed directly from the vertex number.
- Interview Difficulty: easy, a clean example of recognizing an implicit binary heap indexing scheme.
- One line memory trick: sum n, then keep halving and adding until you reach 1.

---

# Practice in the code editor

## Problem

Vanya really likes math. One day, while solving another math problem, he came up with an interesting tree. The tree is built as follows.

Initially, the tree has only one vertex with the number 1, the root of the tree. Then Vanya adds two children to it, assigning them consecutive numbers, 2 and 3. After that, he adds children to the vertices in increasing order of their numbers, starting from 2, always assigning the children the smallest unused numbers. As a result, Vanya gets an infinite tree rooted at vertex 1, where each vertex has exactly two children and the vertex numbers are arranged sequentially by layers: layer 0 is {1}, layer 1 is {2, 3}, layer 2 is {4, 5, 6, 7}, and so on.

In this numbering, the children of vertex v are 2v and 2v + 1, so the parent of every vertex v > 1 is floor(v / 2).

Vanya wonders what the sum of the vertex numbers on the path from vertex 1 to vertex n is, including both vertex 1 and vertex n. Help him find this sum.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one integer n, the number of the target vertex.

Output format: For each test case print one line with a single integer: the sum of the vertex numbers on the path from vertex 1 to vertex n. The answer can exceed 2^31, so use 64 bit integers.

## Examples

**Example 1**

```
Input:  t = 6, n values = [3, 10, 37, 1, 10000000000000000, 15]
Output: 4
18
71
1
19999999999999980
26
```

n = 3: the path is 1 -> 3, sum 4.
n = 10: the path is 1 -> 2 -> 5 -> 10, sum 18.
n = 37: the path is 1 -> 2 -> 4 -> 9 -> 18 -> 37, sum 71.
n = 1: the path is just the root, sum 1.
n = 10^16: repeatedly halving gives a sum of 19999999999999980.
n = 15: the path is 1 -> 3 -> 7 -> 15, sum 26.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 10^16`

## Hints

<details><summary>Hint 1</summary>

This numbering scheme matches the standard binary heap array indexing pattern.

</details>

<details><summary>Hint 2</summary>

The parent of vertex v is always found at v divided by 2, using integer division.

</details>

<details><summary>Hint 3</summary>

Sum n and every ancestor found by repeatedly dividing by 2 until reaching 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        long long n;
        cin >> n;

        // Write your solution here.
        // Sum n and every parent found by repeated integer division by 2.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            long n = sc.nextLong();

            // Write your solution here.
            // Sum n and every parent found by repeated integer division by 2.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())

        # Write your solution here.
        # Sum n and every parent found by repeated integer division by 2.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  let n = BigInt(lines[idx++]);

  // Write your solution here.
  // Sum n and every parent found by repeated integer division by 2.
}

```

## Sample test cases

**Test 1**

Input:

```
6
3
10
37
1
10000000000000000
15
```

Expected output:

```
4
18
71
1
19999999999999980
26
```

