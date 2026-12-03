# Making A Large Island

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: graphs, dfs, flood fill, matrix, union find · Category: Graphs

> Brute force to optimized: flipping every 0 and flood filling again versus labelling every island once and adding up the distinct islands around each 0.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/making-a-large-island  
Code editor: https://algorithmxlr8.io/solve-dsa/making-a-large-island

## 1. Problem Statement

**Problem Summary:** In an n x n grid of 0s and 1s you may turn at most one 0 into a 1. Return the size of the largest 4-directionally connected group of 1s that can exist afterwards.

| Aspect | Detail |
|---|---|
| Input | An n x n binary matrix grid |
| Output | The size of the largest island after changing at most one 0 to 1 |
| Key Insight | Label every island with an id and a size; a flipped 0 joins the distinct islands around it, so its new size is 1 plus their sizes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Island" and "4-directionally connected" | Flood fill with DFS or BFS, or union find |
| "Change at most one cell" | Precompute facts about the unchanged grid, then try every candidate cell cheaply |
| n up to 500, so 250000 cells | Each candidate must cost O(1) after a linear precomputation |

---

## 3. Understand the Problem

Turning a 0 into a 1 can only glue together the islands that touch that cell from above, below, left and right, plus the cell itself. So if we already know which island every 1 belongs to and how big every island is, the new size for a candidate 0 is 1 plus the sizes of the different islands next to it. The word different matters: one island often touches a 0 from two or more sides and must be counted once. If the grid has no 0 at all, nothing can be flipped and the whole grid is one island of size n * n.

> **Analogy: Pouring Sand Into One Square**
> 
> Picture islands in a lake and permission to fill exactly one square of water with sand. The new land joins every island that borders that square. You do not need to resurvey the islands for every square you consider; a map with each island's name and area is enough, and you add the areas of the different islands around the square.

---

## 4. Understand with Examples

### Example: grid = [[1,0],[0,1]]

There are two islands of size 1. The 0 at (0,1) touches both of them, so flipping it gives 1 + 1 + 1 = 3.

### Example: grid = [[1,1],[1,0]]

There is one island of size 3. The 0 at (1,1) touches it from above and from the left, but it is the same island, so flipping gives 1 + 3 = 4, not 1 + 3 + 3 = 7.

### Example: grid = [[1,1],[1,1]]

There is no 0 to flip, so the answer is the whole grid, 4.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A flipped cell can only join the islands that touch it in the four directions.  
>   
> Observation 2: Island sizes do not change while we evaluate different candidate cells, so they can be computed once.  
>   
> Observation 3: The same island can appear on several sides of a 0, so the neighbour ids must be deduplicated.  
>   
> Observation 4: When the grid is all 1s there is no 0 to flip, and the answer is n * n.

So one labelling pass plus one pass over the 0 cells gives the answer in O(n^2).

---

## 6. Brute Force Solution

Try every 0 cell. Temporarily set it to 1, run a flood fill from it to count the size of the island it now belongs to, and set it back to 0. The best count over all 0 cells is the answer. If there is no 0, return n * n.

**python**

```python
def largest_island(grid):
    n = len(grid)

    def area(r, c):
        seen = [[False] * n for _ in range(n)]
        seen[r][c] = True
        stack = [(r, c)]
        count = 0
        while stack:
            i, j = stack.pop()
            count += 1
            for a, b in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
                if 0 <= a < n and 0 <= b < n and grid[a][b] == 1 and not seen[a][b]:
                    seen[a][b] = True
                    stack.append((a, b))
        return count

    best = 0
    has_zero = False
    for i in range(n):
        for j in range(n):
            if grid[i][j] == 0:
                has_zero = True
                grid[i][j] = 1
                best = max(best, area(i, j))
                grid[i][j] = 0
    return best if has_zero else n * n
```

**java**

```java
import java.util.*;

class Solution {
    private int area(int[][] grid, int r, int c) {
        int n = grid.length;
        boolean[][] seen = new boolean[n][n];
        int[] dr = {1, -1, 0, 0};
        int[] dc = {0, 0, 1, -1};
        ArrayDeque<int[]> stack = new ArrayDeque<>();
        stack.push(new int[]{r, c});
        seen[r][c] = true;
        int count = 0;
        while (!stack.isEmpty()) {
            int[] cur = stack.pop();
            count++;
            for (int d = 0; d < 4; d++) {
                int a = cur[0] + dr[d], b = cur[1] + dc[d];
                if (a >= 0 && a < n && b >= 0 && b < n && grid[a][b] == 1 && !seen[a][b]) {
                    seen[a][b] = true;
                    stack.push(new int[]{a, b});
                }
            }
        }
        return count;
    }

    public int largestIsland(int[][] grid) {
        int n = grid.length, best = 0;
        boolean hasZero = false;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                if (grid[i][j] == 0) {
                    hasZero = true;
                    grid[i][j] = 1;
                    best = Math.max(best, area(grid, i, j));
                    grid[i][j] = 0;
                }
            }
        }
        return hasZero ? best : n * n;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int area(vector<vector<int>>& grid, int r, int c) {
        int n = grid.size();
        vector<vector<bool>> seen(n, vector<bool>(n, false));
        int dr[4] = {1, -1, 0, 0};
        int dc[4] = {0, 0, 1, -1};
        vector<pair<int, int>> stack = {{r, c}};
        seen[r][c] = true;
        int count = 0;
        while (!stack.empty()) {
            auto [i, j] = stack.back();
            stack.pop_back();
            count++;
            for (int d = 0; d < 4; d++) {
                int a = i + dr[d], b = j + dc[d];
                if (a >= 0 && a < n && b >= 0 && b < n && grid[a][b] == 1 && !seen[a][b]) {
                    seen[a][b] = true;
                    stack.push_back({a, b});
                }
            }
        }
        return count;
    }

public:
    int largestIsland(vector<vector<int>>& grid) {
        int n = grid.size(), best = 0;
        bool hasZero = false;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                if (grid[i][j] == 0) {
                    hasZero = true;
                    grid[i][j] = 1;
                    best = max(best, area(grid, i, j));
                    grid[i][j] = 0;
                }
            }
        }
        return hasZero ? best : n * n;
    }
};
```

### Why the code is written this way

- When a 0 exists, the best result always flips some 0: every island borders at least one 0, and flipping that 0 makes the island strictly larger.
- The flood fill from the flipped cell counts exactly the island that contains it after the change.
- When there is no 0, the grid is one island covering all n * n cells.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^4), up to n^2 zero cells and a flood fill over up to n^2 cells for each.  
> **Space:** O(n^2) for the visited array and the stack.

**Limitation:** with n = 500 there can be about 250000 zeros and each flood fill can touch 250000 cells, which is around 6 * 10^10 steps. The same islands are measured over and over.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Measure each island only once. Scan the grid and, for each 1 that has no label yet, flood fill its island while writing a new id (2, 3, 4, ...) into its cells, and store the island size in a list indexed by that id. Ids start at 2 so they never clash with the original values 0 and 1. The largest island size is the answer when nothing is flipped. Then scan the grid again: for every 0, read the ids of its four neighbours, keep the ids greater than 1 in a small set so that each island is counted once, and compute 1 plus the sum of their sizes. The maximum of all these values is the answer.

Labelling the islands once turns every 0 into an O(1) check, so the whole solution is O(n^2).

---

## 9. Optimized Solution

### Dry run for grid = [[1,1,0],[1,0,1],[0,1,1]]

| Phase | Cell | Neighbour ids | Distinct ids | Candidate size | Best |
|---|---|---|---|---|---|
| label | (0,0) | - | - | island 2 = {(0,0), (0,1), (1,0)}, size 3 | 3 |
| label | (1,2) | - | - | island 3 = {(1,2), (2,1), (2,2)}, size 3 | 3 |
| zero | (0,2) | 3 (below), 2 (left) | {2, 3} | 1 + 3 + 3 = 7 | 7 |
| zero | (1,1) | 3, 2, 3, 2 | {2, 3} | 1 + 3 + 3 = 7 | 7 |
| zero | (2,0) | 2 (above), 3 (right) | {2, 3} | 1 + 3 + 3 = 7 | 7 |
| end | - | - | - | - | answer 7 |

**python**

```python
def largest_island(grid):
    n = len(grid)
    sizes = [0, 0]
    for r in range(n):
        for c in range(n):
            if grid[r][c] != 1:
                continue
            label = len(sizes)
            grid[r][c] = label
            stack = [(r, c)]
            count = 0
            while stack:
                i, j = stack.pop()
                count += 1
                for a, b in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
                    if 0 <= a < n and 0 <= b < n and grid[a][b] == 1:
                        grid[a][b] = label
                        stack.append((a, b))
            sizes.append(count)
    best = max(sizes)
    for r in range(n):
        for c in range(n):
            if grid[r][c] != 0:
                continue
            seen = set()
            for a, b in ((r + 1, c), (r - 1, c), (r, c + 1), (r, c - 1)):
                if 0 <= a < n and 0 <= b < n and grid[a][b] > 1:
                    seen.add(grid[a][b])
            best = max(best, 1 + sum(sizes[x] for x in seen))
    return best
```

**java**

```java
import java.util.*;

class Solution {
    public int largestIsland(int[][] grid) {
        int n = grid.length;
        int[] dr = {1, -1, 0, 0};
        int[] dc = {0, 0, 1, -1};
        List<Integer> sizes = new ArrayList<>(List.of(0, 0));
        for (int r = 0; r < n; r++) {
            for (int c = 0; c < n; c++) {
                if (grid[r][c] != 1) continue;
                int label = sizes.size();
                grid[r][c] = label;
                ArrayDeque<int[]> stack = new ArrayDeque<>();
                stack.push(new int[]{r, c});
                int count = 0;
                while (!stack.isEmpty()) {
                    int[] cur = stack.pop();
                    count++;
                    for (int d = 0; d < 4; d++) {
                        int a = cur[0] + dr[d], b = cur[1] + dc[d];
                        if (a >= 0 && a < n && b >= 0 && b < n && grid[a][b] == 1) {
                            grid[a][b] = label;
                            stack.push(new int[]{a, b});
                        }
                    }
                }
                sizes.add(count);
            }
        }
        int best = 0;
        for (int s : sizes) best = Math.max(best, s);
        for (int r = 0; r < n; r++) {
            for (int c = 0; c < n; c++) {
                if (grid[r][c] != 0) continue;
                Set<Integer> seen = new HashSet<>();
                int total = 1;
                for (int d = 0; d < 4; d++) {
                    int a = r + dr[d], b = c + dc[d];
                    if (a >= 0 && a < n && b >= 0 && b < n && grid[a][b] > 1 && seen.add(grid[a][b])) {
                        total += sizes.get(grid[a][b]);
                    }
                }
                best = Math.max(best, total);
            }
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int largestIsland(vector<vector<int>>& grid) {
        int n = grid.size();
        int dr[4] = {1, -1, 0, 0};
        int dc[4] = {0, 0, 1, -1};
        vector<int> sizes = {0, 0};
        for (int r = 0; r < n; r++) {
            for (int c = 0; c < n; c++) {
                if (grid[r][c] != 1) continue;
                int label = sizes.size();
                grid[r][c] = label;
                vector<pair<int, int>> stack = {{r, c}};
                int count = 0;
                while (!stack.empty()) {
                    auto [i, j] = stack.back();
                    stack.pop_back();
                    count++;
                    for (int d = 0; d < 4; d++) {
                        int a = i + dr[d], b = j + dc[d];
                        if (a >= 0 && a < n && b >= 0 && b < n && grid[a][b] == 1) {
                            grid[a][b] = label;
                            stack.push_back({a, b});
                        }
                    }
                }
                sizes.push_back(count);
            }
        }
        int best = *max_element(sizes.begin(), sizes.end());
        for (int r = 0; r < n; r++) {
            for (int c = 0; c < n; c++) {
                if (grid[r][c] != 0) continue;
                int seen[4];
                int k = 0, total = 1;
                for (int d = 0; d < 4; d++) {
                    int a = r + dr[d], b = c + dc[d];
                    if (a < 0 || a >= n || b < 0 || b >= n || grid[a][b] <= 1) continue;
                    int id = grid[a][b];
                    if (find(seen, seen + k, id) != seen + k) continue;
                    seen[k++] = id;
                    total += sizes[id];
                }
                best = max(best, total);
            }
        }
        return best;
    }
};
```

### Why This Works

After the labelling pass, each 1 cell holds the id of its island and sizes[id] is that island's exact size, because each flood fill visits precisely one connected group of 1s. Flipping a 0 creates an island made of the cell itself and every island that touches it, since those are the only groups the new 1 can connect; islands that do not touch it stay separate. The set removes repeated ids, so each touching island is counted once. Starting best at the largest existing island covers the grid that has no 0.

> **Time and Space Complexity**
> 
> **Time:** O(n^2), every cell is labelled once and every 0 checks four neighbours.  
> **Space:** O(n^2) in the worst case for the sizes list and the flood fill stack. The ids are written into the grid itself.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Flip every 0 and flood fill again | O(n^4) | O(n^2) | Only for tiny grids. |
| Union find over all 1s, then check each 0 | O(n^2 * alpha(n^2)) | O(n^2) | Good alternative. |
| Label islands with ids and sizes, then check each 0 | O(n^2) | O(n^2) | Recommended. |

---

## 11. Key Takeaways

When a problem allows one change to a grid, precompute the structure of the unchanged grid (component ids and sizes) and evaluate each possible change in constant time from its neighbours only.

### Common Mistakes

- Adding the same island twice when it touches a 0 from two sides.
- Returning the largest island instead of n * n, or 0, for a grid that is all 1s.
- Using 1 as the first island id, so labels clash with the original cell values.
- Using recursive DFS in Python on a 500 x 500 grid and hitting the recursion limit.
- Forgetting the + 1 for the flipped cell itself.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All cells are 1 | n * n, nothing can be flipped. |
| All cells are 0 | 1, any flip gives a single cell island. |
| n = 1 | 1, whether the cell is 0 or 1. |
| One island surrounds a single 0 | n * n, the island is counted once and the hole is filled. |
| A 0 between four different islands | 1 plus the sizes of all four. |

### Interview Tips

Say the deduplication point out loud before you code: "the same island can sit on two sides of this 0, so I keep a set of ids". It is the bug interviewers look for most in this problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now you may flip k cells"**, think: flips start to interact, so the one-flip trick no longer works directly. For small k you search over combinations of cells, and the precomputed labels still help to evaluate each choice quickly.

### Interview Follow-up Questions

- How would you solve it with union find instead of flood fill?
- How would you return the position of the best cell to flip?
- What changes if diagonal neighbours also count as connected?

### Pattern Connections

- Max Area of Island (the flood fill used for the labelling).
- Number of Islands (counting connected components in a grid).
- Count Sub Islands (comparing island labels between two grids).

> **Complexity Summary**
> 
> Flipping each 0 and flood filling again costs O(n^4). Labelling the islands once and summing the distinct neighbour sizes for each 0 costs O(n^2) time and O(n^2) space.

---

## 12. Final Summary

- **Pattern:** flood fill with component labels and sizes.
- **Step 1:** give every island an id starting at 2 and record its size.
- **Step 2:** for each 0, take 1 plus the sizes of the distinct neighbouring ids; also keep the largest existing island.
- **Time:** O(n^2); **Space:** O(n^2).

---

# Practice in the code editor

## Problem

You are given an n x n binary matrix grid. You are allowed to change at most one 0 to be 1.

Return the size of the largest island in grid after applying this operation.

An island is a 4-directionally connected group of 1s.

In other words, two cells that contain 1 belong to the same island when you can walk from one to the other moving only up, down, left or right through cells that contain 1. The size of an island is the number of cells in it. You may turn one 0 cell into a 1, or change nothing at all, and you want the biggest island that can exist afterwards.

Input format: the first line has n and n, the number of rows and columns (the grid is square). Each of the next n lines holds one row of grid as n values (0 or 1) separated by spaces.

Output format: a single integer, the size of the largest island after changing at most one 0 to 1.

## Examples

**Example 1**

```
Input:  grid = [[1,0],[0,1]]
Output: 3
```

Change one 0 to 1 and connect two 1s, then we get an island with area = 3.
**Example 2**

```
Input:  grid = [[1,1],[1,0]]
Output: 4
```

Change the 0 to 1 and make the island bigger, only one island with area = 4.
**Example 3**

```
Input:  grid = [[1,1],[1,1]]
Output: 4
```

Can't change any 0 to 1, only one island with area = 4.

## Constraints

- `n == grid.length`
- `n == grid[i].length`
- `1 <= n <= 500`
- `grid[i][j] is either 0 or 1.`

## Hints

<details><summary>Hint 1</summary>

Flipping each 0 and running a fresh flood fill works, but it measures the same islands again and again. What could you compute once about the unchanged grid?

</details>

<details><summary>Hint 2</summary>

Give every island an id and record its size in one pass over the grid.

</details>

<details><summary>Hint 3</summary>

For each 0, collect the distinct island ids among its four neighbours; the new island has size 1 plus the sum of their sizes. Do not forget the grid that has no 0 at all.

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
2 2
1 0
0 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
2 2
1 1
1 0
```

Expected output:

```
4
```
**Test 3**

Input:

```
2 2
1 1
1 1
```

Expected output:

```
4
```

