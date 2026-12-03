# Construct Quad Tree

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: divide and conquer, recursion, matrix, tree · Category: Divide And Conquer

> Brute force to optimized: scanning every sub-grid to check whether it is uniform versus building the four children first and merging them.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/construct-quad-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/construct-quad-tree

## 1. Problem Statement

**Problem Summary:** Turn an n x n grid of 0's and 1's, where n is a power of two, into a quad tree: a uniform square becomes a leaf, and a mixed square is split into four equal quarters that become its four children.

| Aspect | Detail |
|---|---|
| Input | An n x n grid of 0's and 1's with n = 2^x and 0 <= x <= 6 |
| Output | The root of the quad tree that represents the grid |
| Key Insight | A square is uniform exactly when its four quarters are leaves with the same value, so the children can decide for their parent |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Split a square into four equal quarters | Divide and conquer recursion on (row, col, size) |
| "If the current grid has the same value" | A uniformity test, which the children can answer instead of a rescan |
| n is a power of two | Every split is exact all the way down to single cells |

---

## 3. Understand the Problem

The quad tree is a recursive description of the grid. A square that contains only 0's or only 1's is described by a single leaf holding that value. Any other square is cut into four equal smaller squares, top left, top right, bottom left and bottom right, and is described by an internal node whose four children describe those squares. A single cell is always uniform, so the splitting always stops.

> **Analogy: Describing a Map Over the Phone**
> 
> To describe a black and white map you say "this whole area is white" whenever you can. When an area mixes colours you say "I will split it into four" and describe each quarter the same way. A smart describer first looks at the four quarters and, if all four turned out to be the same single colour, simply says that colour for the whole area.

---

## 4. Understand with Examples

### Example: grid = [[0,1],[1,0]]

The grid mixes 0 and 1, so the root is internal. Each quarter is one cell, so the children are the leaves 0, 1, 1 and 0. Serialized: [[0,1],[1,0],[1,1],[1,1],[1,0]].

### Example: grid = the 8 x 8 grid of Example 2

The top left, bottom left and bottom right 4 x 4 quarters are uniform (1, 1 and 0) and become leaves. The top right quarter has two rows of 0 above two rows of 1, so it is split again into the leaves 0, 0, 1 and 1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Checking whether a square of side size is uniform costs size * size if we scan it, and the same cell gets scanned again at every level of the recursion.  
>   
> Observation 2: A square is uniform exactly when all four of its quarters are uniform with the same value.  
>   
> Observation 3: Single cells are always leaves, so the recursion can start from the cells and combine the answers upwards.

So we never need to scan a square: build the four children first, and if they are four leaves with the same value, replace them with one leaf.

---

## 6. Brute Force Solution

Follow the definition top down. For the square that starts at (r, c) with side size, scan all of its cells. If they all equal the first cell, return a leaf with that value. Otherwise return an internal node whose four children are built recursively for the four quarters of side size / 2.

**python**

```python
def construct(grid):
    def build(r, c, size):
        first = grid[r][c]
        same = all(grid[i][j] == first for i in range(r, r + size) for j in range(c, c + size))
        if same:
            return Node(first == 1, True, None, None, None, None)
        h = size // 2
        return Node(True, False, build(r, c, h), build(r, c + h, h), build(r + h, c, h), build(r + h, c + h, h))

    return build(0, 0, len(grid))
```

**java**

```java
class Solution {
    public Node construct(int[][] grid) {
        return build(grid, 0, 0, grid.length);
    }

    private Node build(int[][] grid, int r, int c, int size) {
        int first = grid[r][c];
        boolean same = true;
        for (int i = r; i < r + size && same; i++) {
            for (int j = c; j < c + size; j++) {
                if (grid[i][j] != first) {
                    same = false;
                    break;
                }
            }
        }
        if (same) return new Node(first == 1, true);
        int h = size / 2;
        return new Node(true, false, build(grid, r, c, h), build(grid, r, c + h, h), build(grid, r + h, c, h), build(grid, r + h, c + h, h));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    Node* construct(vector<vector<int>>& grid) {
        return build(grid, 0, 0, (int)grid.size());
    }

private:
    Node* build(vector<vector<int>>& grid, int r, int c, int size) {
        int first = grid[r][c];
        bool same = true;
        for (int i = r; i < r + size && same; i++) {
            for (int j = c; j < c + size; j++) {
                if (grid[i][j] != first) {
                    same = false;
                    break;
                }
            }
        }
        if (same) return new Node(first == 1, true);
        int h = size / 2;
        return new Node(true, false, build(grid, r, c, h), build(grid, r, c + h, h), build(grid, r + h, c, h), build(grid, r + h, c + h, h));
    }
};
```

### Why the code is written this way

- Scanning the square is the direct test of the rule "if the current grid has the same value".
- The quarters start at (r, c), (r, c + h), (r + h, c) and (r + h, c + h) with h = size / 2, in the order topLeft, topRight, bottomLeft, bottomRight.
- Because n is a power of two, h is always a whole number and the recursion ends at single cells, which are always uniform.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2 log n): the squares on one level of the recursion cover the grid at most once, and there are log n + 1 levels.  
> **Space:** O(log n) for the recursion, plus the nodes of the tree.

**Limitation:** a mixed square is scanned, then each of its quarters is scanned again, then their quarters, and so on. A cell can be read log n + 1 times, although the answer for a square follows directly from the answers for its quarters.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Turn the recursion around. Instead of asking a square whether it is uniform before splitting it, always split first and let the children answer. A single cell is a leaf. For a bigger square, build the four quarter nodes recursively. If all four are leaves and hold the same value, the whole square is uniform, so return one leaf with that value and drop the four children. Otherwise return an internal node with the four children. Each call does constant work besides its four calls, and there are about 4n^2 / 3 calls, so the total time is O(n^2), which is optimal because every cell has to be read. Another O(n^2) option keeps the top down recursion and adds a 2D prefix sum: a square is uniform exactly when its sum is 0 or size * size, which is an O(1) test.

Build the children first and merge four equal leaves into one: every cell is read once and the tree is built in O(n^2) time.

---

## 9. Optimized Solution

### Dry run for grid = [[1,1,0,0],[1,1,0,0],[0,0,0,1],[0,0,1,1]]

| Call (row, col), size | Children returned | Four leaves with one value? | Result |
|---|---|---|---|
| (0, 0), 2 | leaves 1, 1, 1, 1 | yes | leaf 1 |
| (0, 2), 2 | leaves 0, 0, 0, 0 | yes | leaf 0 |
| (2, 0), 2 | leaves 0, 0, 0, 0 | yes | leaf 0 |
| (2, 2), 2 | leaves 0, 1, 1, 1 | no | internal node with those four leaves |
| (0, 0), 4 | leaf 1, leaf 0, leaf 0, internal | no | internal root |

**python**

```python
def construct(grid):
    def build(r, c, size):
        if size == 1:
            return Node(grid[r][c] == 1, True, None, None, None, None)
        h = size // 2
        tl = build(r, c, h)
        tr = build(r, c + h, h)
        bl = build(r + h, c, h)
        br = build(r + h, c + h, h)
        if tl.isLeaf and tr.isLeaf and bl.isLeaf and br.isLeaf and tl.val == tr.val == bl.val == br.val:
            return Node(tl.val, True, None, None, None, None)
        return Node(True, False, tl, tr, bl, br)

    return build(0, 0, len(grid))
```

**java**

```java
class Solution {
    public Node construct(int[][] grid) {
        return build(grid, 0, 0, grid.length);
    }

    private Node build(int[][] grid, int r, int c, int size) {
        if (size == 1) return new Node(grid[r][c] == 1, true);
        int h = size / 2;
        Node tl = build(grid, r, c, h);
        Node tr = build(grid, r, c + h, h);
        Node bl = build(grid, r + h, c, h);
        Node br = build(grid, r + h, c + h, h);
        if (tl.isLeaf && tr.isLeaf && bl.isLeaf && br.isLeaf && tl.val == tr.val && tr.val == bl.val && bl.val == br.val) {
            return new Node(tl.val, true);
        }
        return new Node(true, false, tl, tr, bl, br);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    Node* construct(vector<vector<int>>& grid) {
        return build(grid, 0, 0, (int)grid.size());
    }

private:
    Node* build(vector<vector<int>>& grid, int r, int c, int size) {
        if (size == 1) return new Node(grid[r][c] == 1, true);
        int h = size / 2;
        Node* tl = build(grid, r, c, h);
        Node* tr = build(grid, r, c + h, h);
        Node* bl = build(grid, r + h, c, h);
        Node* br = build(grid, r + h, c + h, h);
        if (tl->isLeaf && tr->isLeaf && bl->isLeaf && br->isLeaf && tl->val == tr->val && tr->val == bl->val && bl->val == br->val) {
            bool v = tl->val;
            delete tl;
            delete tr;
            delete bl;
            delete br;
            return new Node(v, true);
        }
        return new Node(true, false, tl, tr, bl, br);
    }
};
```

### Why This Works

A single cell is uniform, so it is a correct leaf. For a bigger square, assume the four children are correct quad trees for its quarters. The square is uniform exactly when every quarter is uniform with the same value, and a quarter is uniform exactly when its quad tree is a single leaf. So the merge test is precisely the uniformity test of the definition, and when it fails the square is split into the same four quarters the definition uses. By induction the whole tree is correct. Internal nodes get val = true, which LeetCode accepts and which matches its examples.

> **Time and Space Complexity**
> 
> **Time:** O(n^2): there are about 4n^2 / 3 recursive calls and each does constant work besides its own calls.  
> **Space:** O(log n) for the recursion depth, plus the nodes of the tree.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Top down with a full scan | O(n^2 log n) | O(log n) | Direct translation of the definition. |
| Top down with a 2D prefix sum | O(n^2) | O(n^2) | O(1) uniformity test, needs an extra table. |
| Bottom up merge of the children | O(n^2) | O(log n) | Recommended, no extra table. |

---

## 11. Key Takeaways

In divide and conquer on a grid, ask whether the parent's question can be answered from the children's answers. Here "is this square uniform?" becomes "are my four children equal leaves?", which removes all rescanning.

### Common Mistakes

- Mixing up the quarter order; it must be topLeft, topRight, bottomLeft, bottomRight, that is (r, c), (r, c + h), (r + h, c), (r + h, c + h).
- Comparing only the four children's values without checking that all four are leaves; an internal child with val true is not a square of 1's.
- Using size instead of size / 2 for the offsets, which reads cells outside the square.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | The single cell is a leaf. |
| The whole grid is uniform | The root itself is a leaf and there are no other nodes. |
| Checkerboard | No square larger than one cell is uniform, so the tree goes down to every single cell. |
| One different cell | Only the squares that contain that cell are split, one per level. |

### Interview Tips

State the recursion parameters (row, col, size) before coding and write down the four offsets. Most bugs in this problem are swapped quarters or wrong offsets, not the idea itself.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you test uniformity in O(1)?"**, think: a 2D prefix sum. A square of side size is all 0's when its sum is 0 and all 1's when its sum is size * size.

### Interview Follow-up Questions

- How would you build the quad tree with a 2D prefix sum instead?
- How would you compute the logical OR of two quad trees without expanding them into grids?
- How would you rebuild the grid from a quad tree?

### Pattern Connections

- Logical OR of Two Binary Grids Represented as Quad-Trees (working directly on quad trees).
- Range Sum Query 2D - Immutable (the prefix sum uniformity test).
- Sort an Array with merge sort (split first, then combine the answers of the parts).

> **Complexity Summary**
> 
> Scanning each square top down costs O(n^2 log n); merging the four children bottom up, or testing squares with a 2D prefix sum, builds the tree in O(n^2) time.

---

## 12. Final Summary

- **Pattern:** divide and conquer on (row, col, size).
- **Merge rule:** four leaves with the same value become one leaf.
- **Order:** topLeft, topRight, bottomLeft, bottomRight.
- **Time:** O(n^2); **Space:** O(log n) besides the tree.

---

# Practice in the code editor

## Problem

Given a n * n matrix grid of 0's and 1's only. We want to represent grid with a Quad-Tree.

Return the root of the Quad-Tree representing grid.

A Quad-Tree is a tree data structure in which each internal node has exactly four children. Besides, each node has two attributes:
- val: True if the node represents a grid of 1's or False if the node represents a grid of 0's. Notice that you can assign the val to True or False when isLeaf is False, and both are accepted in the answer.
- isLeaf: True if the node is a leaf node on the tree or False if the node has four children.

class Node { public boolean val; public boolean isLeaf; public Node topLeft; public Node topRight; public Node bottomLeft; public Node bottomRight; }

We can construct a Quad-Tree from a two-dimensional area using the following steps:
- If the current grid has the same value (i.e all 1's or all 0's) set isLeaf True and set val to the value of the grid and set the four children to Null and stop.
- If the current grid has different values, set isLeaf to False and set val to any value and divide the current grid into four sub-grids: the top left, top right, bottom left and bottom right quarters.
- Recurse for each of the children with the proper sub-grid.

Quad-Tree format: the output represents the serialized format of a Quad-Tree using level order traversal, where null signifies a path terminator where no node exists below. It is very similar to the serialization of the binary tree. The only difference is that the node is represented as a list [isLeaf, val]. If the value of isLeaf or val is True we represent it as 1 in the list [isLeaf, val] and if the value of isLeaf or val is False we represent it as 0.

On this website the output must be unique, so every internal node (isLeaf False) uses val = True and prints as [0,1], exactly as in LeetCode's examples.

Input format: the first line is n. Each of the next n lines holds one row of the grid as n values (0 or 1) separated by spaces.

Output format: the level order serialization of the quad tree, one entry per line. Go through the nodes with a queue that starts with the root. A node prints as [isLeaf,val] with 1 for True and 0 for False and no spaces, and then adds its four children to the queue in the order topLeft, topRight, bottomLeft, bottomRight (a leaf adds four nulls). A null taken from the queue prints the word null and adds nothing. Trailing null lines are left out.

## Examples

**Example 1**

```
Input:  grid = [[0,1],[1,0]]
Output: [[0,1],[1,0],[1,1],[1,1],[1,0]]
```

The grid holds different values, so the root is an internal node [0,1]. Each quarter is a single cell: topLeft is 0, topRight is 1, bottomLeft is 1 and bottomRight is 0, giving the leaves [1,0], [1,1], [1,1] and [1,0]. Notice that 0 represents False and 1 represents True.
**Example 2**

```
Input:  grid = [[1,1,1,1,0,0,0,0],[1,1,1,1,0,0,0,0],[1,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1],[1,1,1,1,0,0,0,0],[1,1,1,1,0,0,0,0],[1,1,1,1,0,0,0,0],[1,1,1,1,0,0,0,0]]
Output: [[0,1],[1,1],[0,1],[1,1],[1,0],null,null,null,null,[1,0],[1,0],[1,1],[1,1]]
```

All values in the grid are not the same. We divide the grid into four sub-grids. The topLeft, bottomLeft and bottomRight each has the same value. The topRight has different values, so we divide it into 4 sub-grids where each has the same value.

## Constraints

- `n == grid.length == grid[i].length`
- `n == 2^x where 0 <= x <= 6`

## Hints

<details><summary>Hint 1</summary>

Write a recursive function for the square that starts at (row, col) with side size. A uniform square becomes a leaf; otherwise it is split into four squares of side size / 2.

</details>

<details><summary>Hint 2</summary>

Scanning every square to test whether it is uniform reads each cell many times. Can the four children tell you whether their parent square is uniform?

</details>

<details><summary>Hint 3</summary>

Build the four children first. If all four are leaves with the same value, return one leaf with that value instead; otherwise return an internal node with the four children.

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
2
0 1
1 0
```

Expected output:

```
[0,1]
[1,0]
[1,1]
[1,1]
[1,0]
```
**Test 2**

Input:

```
8
1 1 1 1 0 0 0 0
1 1 1 1 0 0 0 0
1 1 1 1 1 1 1 1
1 1 1 1 1 1 1 1
1 1 1 1 0 0 0 0
1 1 1 1 0 0 0 0
1 1 1 1 0 0 0 0
1 1 1 1 0 0 0 0
```

Expected output:

```
[0,1]
[1,1]
[0,1]
[1,1]
[1,0]
null
null
null
null
[1,0]
[1,0]
[1,1]
[1,1]
```

