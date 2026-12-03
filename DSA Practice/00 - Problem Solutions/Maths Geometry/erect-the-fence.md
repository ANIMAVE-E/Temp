# Erect the Fence

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: math, geometry, convex hull, sorting, stack · Category: Maths Geometry

> Brute force to optimized: testing every pair of trees as a supporting line versus Andrew's monotone chain convex hull that keeps collinear points.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/erect-the-fence  
Code editor: https://algorithmxlr8.io/solve-dsa/erect-the-fence

## 1. Problem Statement

**Problem Summary:** Given tree positions, wrap the shortest possible rope around all of them and return every tree that touches the rope, including trees lying in the middle of a straight stretch.

| Aspect | Detail |
|---|---|
| Input | Up to 3000 distinct points with coordinates in [0, 100] |
| Output | All points on the boundary of the convex hull |
| Key Insight | The shortest enclosing rope is the convex hull; keep collinear boundary points by popping only on strict right turns |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimum length of rope enclosing all points" | Convex hull |
| "Trees exactly on the fence", including straight stretches | Keep collinear boundary points |
| n up to 3000 | O(n log n) hull, O(n^3) is too slow |
| Orientation of three points | Cross product sign |

---

## 3. Understand the Problem

Stretch a rubber band around all trees and let it snap tight: its shape is the convex hull. The answer is every tree touching that band. Corner trees are easy, but this problem also wants trees that sit on a straight part of the band between two corners, and the degenerate case where all trees lie on one line. The cross product of (a - o) and (b - o) tells whether going o -> a -> b turns left (positive), right (negative) or goes straight (zero), and that is the only geometric tool we need.

> **Analogy: A Rubber Band Around Nails**
> 
> Hammer nails into a board at the tree positions and let a rubber band snap around them. The band touches the outer nails, including nails that are exactly in line with two outer nails. Nails inside the band are never touched.

---

## 4. Understand with Examples

### Example: trees = [[1,1],[2,2],[2,0],[2,4],[3,3],[4,2]]

The band is the quadrilateral (1,1), (2,0), (4,2), (2,4). Tree (3,3) lies on the edge from (4,2) to (2,4), so it is on the fence. Tree (2,2) is strictly inside. Answer: five trees.

### Example: trees = [[1,2],[2,2],[4,2]]

All three trees are on the line y = 2, so the fence is a flat segment and every tree is on it.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A point is on the hull boundary exactly when some line through it has all points on one side (a supporting line).  
>   
> Observation 2: Every hull edge lies on a line through two input points with all other points on one side or on the line.  
>   
> Observation 3: After sorting by x, the hull splits into a lower chain (left to right) and an upper chain (right to left).  
>   
> Observation 4: While building a chain, a right turn (cross < 0) means the middle point is inside and must be removed; a zero cross means the point is on a straight edge and must stay.

Sort once, sweep left to right for the lower chain and right to left for the upper chain, popping only on strict right turns, then take the union.

---

## 6. Brute Force Solution

Try every pair of trees (i, j) as a candidate fence edge. The line through them is a supporting line when no tree is strictly on its left while another is strictly on its right. For every supporting line, every tree lying exactly on that line is on the fence. A single tree is its own fence.

**python**

```python
def outer_trees(trees):
    n = len(trees)
    if n == 1:
        return trees

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    on_fence = [False] * n
    for i in range(n):
        for j in range(i + 1, n):
            left = right = False
            for t in trees:
                c = cross(trees[i], trees[j], t)
                if c > 0:
                    left = True
                elif c < 0:
                    right = True
            if left and right:
                continue
            for t in range(n):
                if cross(trees[i], trees[j], trees[t]) == 0:
                    on_fence[t] = True
    return [trees[t] for t in range(n) if on_fence[t]]
```

**java**

```java
import java.util.*;

class Solution {
    private int cross(int[] o, int[] a, int[] b) {
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
    }

    public int[][] outerTrees(int[][] trees) {
        int n = trees.length;
        if (n == 1) return trees;
        boolean[] onFence = new boolean[n];
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                boolean left = false, right = false;
                for (int[] t : trees) {
                    int c = cross(trees[i], trees[j], t);
                    if (c > 0) left = true;
                    else if (c < 0) right = true;
                }
                if (left && right) continue;
                for (int t = 0; t < n; t++)
                    if (cross(trees[i], trees[j], trees[t]) == 0) onFence[t] = true;
            }
        }
        List<int[]> res = new ArrayList<>();
        for (int t = 0; t < n; t++) if (onFence[t]) res.add(trees[t]);
        return res.toArray(new int[0][]);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int cross(const vector<int>& o, const vector<int>& a, const vector<int>& b) {
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
    }
public:
    vector<vector<int>> outerTrees(vector<vector<int>>& trees) {
        int n = trees.size();
        if (n == 1) return trees;
        vector<bool> onFence(n, false);
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                bool left = false, right = false;
                for (auto& t : trees) {
                    int c = cross(trees[i], trees[j], t);
                    if (c > 0) left = true;
                    else if (c < 0) right = true;
                }
                if (left && right) continue;
                for (int t = 0; t < n; t++)
                    if (cross(trees[i], trees[j], trees[t]) == 0) onFence[t] = true;
            }
        }
        vector<vector<int>> res;
        for (int t = 0; t < n; t++) if (onFence[t]) res.push_back(trees[t]);
        return res;
    }
};
```

### Why the code is written this way

- Every edge of the hull lies on a line through two input trees with no tree strictly on one of its sides.
- A tree lying on such a supporting line is on the boundary, whether it is a corner or in the middle of an edge.
- If all trees are collinear, every pair gives a supporting line, so every tree is reported, which is the required answer.
- A boolean array prevents a tree from being reported twice.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^3): O(n^2) pairs and an O(n) scan for each. For n = 3000 that is about 1.35 * 10^10 cross products.  
> **Space:** O(n) for the flags.

**Limitation:** it checks every pair against every tree. With 3000 trees it is far beyond any time limit.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Instead of testing lines blindly, build the hull directly. Sort the trees by x, then y. Sweep left to right keeping a stack for the lower chain: before pushing a point p, look at the last two stack points a and b. If a -> b -> p is a clockwise (right) turn, b cannot be on the lower boundary, so pop it and check again. Then repeat the sweep from right to left for the upper chain. The standard algorithm pops on cross <= 0 and loses points on straight edges; popping only on cross < 0 keeps them. Points can then appear in both chains (the two end points always do, and every point does when all trees are collinear), so take the union.

Andrew's monotone chain with a strict pop condition builds the hull, including collinear boundary trees, in O(n log n).

---

## 9. Optimized Solution

### Dry run for trees = [[1,1],[2,2],[2,0],[2,4],[3,3],[4,2]]

| Chain | Point | Action | Stack after |
|---|---|---|---|
| Lower | (1,1) | push | (1,1) |
| Lower | (2,0) | push | (1,1) (2,0) |
| Lower | (2,2) | left turn, push | (1,1) (2,0) (2,2) |
| Lower | (2,4) | straight (cross 0), push | (1,1) (2,0) (2,2) (2,4) |
| Lower | (3,3) | right turns: pop (2,4), pop (2,2), push | (1,1) (2,0) (3,3) |
| Lower | (4,2) | right turn: pop (3,3), push | (1,1) (2,0) (4,2) |
| Upper | (4,2) then (3,3) | push both | (4,2) (3,3) |
| Upper | (2,4) | straight (cross 0), push | (4,2) (3,3) (2,4) |
| Upper | (2,2) | left turn, push | (4,2) (3,3) (2,4) (2,2) |
| Upper | (2,0) | straight (cross 0), push | (4,2) (3,3) (2,4) (2,2) (2,0) |
| Upper | (1,1) | right turns: pop (2,0), pop (2,2), push | (4,2) (3,3) (2,4) (1,1) |
| Union |  | remove duplicates | (1,1) (2,0) (2,4) (3,3) (4,2) |

**python**

```python
def outer_trees(trees):
    pts = sorted(map(tuple, trees))
    if len(pts) <= 1:
        return [list(p) for p in pts]

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    lower, upper = [], []
    for p in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], p) < 0:
            lower.pop()
        lower.append(p)
    for p in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], p) < 0:
            upper.pop()
        upper.append(p)
    return [list(p) for p in set(lower + upper)]
```

**java**

```java
import java.util.*;

class Solution {
    private int cross(int[] o, int[] a, int[] b) {
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
    }

    private List<Integer> chain(int[][] t, int start, int end, int step) {
        List<Integer> h = new ArrayList<>();
        for (int i = start; i != end; i += step) {
            while (h.size() >= 2 && cross(t[h.get(h.size() - 2)], t[h.get(h.size() - 1)], t[i]) < 0) h.remove(h.size() - 1);
            h.add(i);
        }
        return h;
    }

    public int[][] outerTrees(int[][] trees) {
        int n = trees.length;
        if (n <= 1) return trees;
        Arrays.sort(trees, (p, q) -> p[0] != q[0] ? Integer.compare(p[0], q[0]) : Integer.compare(p[1], q[1]));
        boolean[] onFence = new boolean[n];
        for (int i : chain(trees, 0, n, 1)) onFence[i] = true;
        for (int i : chain(trees, n - 1, -1, -1)) onFence[i] = true;
        List<int[]> res = new ArrayList<>();
        for (int i = 0; i < n; i++) if (onFence[i]) res.add(trees[i]);
        return res.toArray(new int[0][]);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int cross(const vector<int>& o, const vector<int>& a, const vector<int>& b) {
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
    }

    vector<int> chain(vector<vector<int>>& t, int start, int end, int step) {
        vector<int> h;
        for (int i = start; i != end; i += step) {
            while (h.size() >= 2 && cross(t[h[h.size() - 2]], t[h.back()], t[i]) < 0) h.pop_back();
            h.push_back(i);
        }
        return h;
    }
public:
    vector<vector<int>> outerTrees(vector<vector<int>>& trees) {
        int n = trees.size();
        if (n <= 1) return trees;
        sort(trees.begin(), trees.end());
        vector<bool> onFence(n, false);
        for (int i : chain(trees, 0, n, 1)) onFence[i] = true;
        for (int i : chain(trees, n - 1, -1, -1)) onFence[i] = true;
        vector<vector<int>> res;
        for (int i = 0; i < n; i++) if (onFence[i]) res.push_back(trees[i]);
        return res;
    }
};
```

### Why This Works

After sorting, the leftmost and rightmost points are on the hull and split it into a lower and an upper chain, each monotone in x. During the sweep the stack always holds the hull of the points seen so far for that chain. A point b is removed only when a -> b -> p turns clockwise, which proves b lies strictly above the segment a p (for the lower chain) and is therefore strictly inside the hull. Points that make a zero cross product lie on the boundary segment and are kept. The union of both chains covers the whole boundary, and the set or boolean array removes the shared end points and, in the all collinear case, the duplicates.

> **Time and Space Complexity**
> 
> **Time:** O(n log n) for sorting; each point is pushed and popped at most once per chain.  
> **Space:** O(n) for the two stacks.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Every pair as a supporting line | O(n^3) | O(n) | Easy to reason about, too slow for n = 3000. |
| Jarvis march (gift wrapping) | O(n * h) | O(n) | Fine, but collinear handling is fiddly. |
| Andrew's monotone chain, strict pop | O(n log n) | O(n) | Recommended. |

---

## 11. Key Takeaways

Convex hull problems reduce to the sign of a cross product. Andrew's monotone chain is the easiest hull to code correctly, and switching the pop condition between cross <= 0 and cross < 0 decides whether boundary points on straight edges are dropped or kept.

### Common Mistakes

- Popping on cross <= 0, which drops trees lying on a straight edge of the fence.
- Returning lower + upper without removing duplicates, which repeats the end points and all points in the collinear case.
- Forgetting the single tree case.
- Sorting by x only, which breaks ties between trees with the same x in an arbitrary order.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| One tree | That tree is the whole fence. |
| Two trees | Both trees are on the fence. |
| All trees collinear | Every tree is on the fence. |
| Trees on the edges of a square plus one in the centre | All edge trees, but not the centre. |

### Interview Tips

Write the cross product helper first and state what its sign means. Then explain why the pop uses a strict < 0 in this problem, because that is exactly what interviewers check.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"only return the corner trees"**, think: change the pop condition to cross <= 0 so collinear points are removed from the chains.

### Interview Follow-up Questions

- How would you compute the length of the rope?
- How would you find the farthest pair of trees using the hull (rotating calipers)?
- How would you maintain the hull while trees are added one by one?

### Pattern Connections

- Valid Boomerang (orientation with a cross product).
- Largest Triangle Area (corners lie on the convex hull).
- Max Points on a Line (collinearity tests).

> **Complexity Summary**
> 
> Testing every pair is O(n^3); the monotone chain hull is O(n log n) and dominated by sorting.

---

## 12. Final Summary

- **Pattern:** convex hull with Andrew's monotone chain.
- **Orientation:** cross product sign.
- **Keep collinear:** pop only when cross < 0, then union both chains.
- **Time:** O(n log n); **Space:** O(n).

---

# Practice in the code editor

## Problem

You are given an array trees where trees[i] = [xi, yi] represents the location of a tree in the garden.

Fence the entire garden using the minimum length of rope, as it is expensive. The garden is well-fenced only if all the trees are enclosed.

Return the coordinates of trees that are exactly located on the fence perimeter. You may return the answer in any order.

A tree is on the fence when it lies anywhere on the rope, including trees in the middle of a straight stretch of rope between two corner trees. If all the trees lie on one straight line, the fence is that line segment and every tree is on it.

On LeetCode the answer may be returned in any order. On this website, print the trees on the fence sorted by x ascending and then by y ascending, so that the output is unique.

Input format: the first line is n. Each of the next n lines has two integers x and y, the position of one tree.

Output format: one line per tree on the fence, written as x y, sorted by x ascending and then by y ascending.

## Examples

**Example 1**

```
Input:  trees = [[1,1],[2,2],[2,0],[2,4],[3,3],[4,2]]
Output: [[1,1],[2,0],[2,4],[3,3],[4,2]]
```

All the trees will be on the perimeter of the fence except the tree at [2, 2], which will be inside the fence. The output lists the fence trees sorted by x and then by y.
**Example 2**

```
Input:  trees = [[1,2],[2,2],[4,2]]
Output: [[1,2],[2,2],[4,2]]
```

The fence forms a line that passes through all the trees.

## Constraints

- `1 <= trees.length <= 3000`
- `trees[i].length == 2`
- `0 <= xi, yi <= 100`
- `All the given positions are unique.`

## Hints

<details><summary>Hint 1</summary>

The shortest rope around all trees is the convex hull of the points.

</details>

<details><summary>Hint 2</summary>

Sort the points by x then y and build the lower hull and the upper hull with a stack, using the cross product to detect turns.

</details>

<details><summary>Hint 3</summary>

Pop only on a strict clockwise turn (cross < 0) so that trees lying on a straight edge of the hull are kept. Combine both halves and remove duplicates.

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
6
1 1
2 2
2 0
2 4
3 3
4 2
```

Expected output:

```
1 1
2 0
2 4
3 3
4 2
```
**Test 2**

Input:

```
3
1 2
2 2
4 2
```

Expected output:

```
1 2
2 2
4 2
```

