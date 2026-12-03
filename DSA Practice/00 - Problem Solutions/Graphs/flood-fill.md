# Flood Fill

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: graph, dfs, bfs, matrix · Category: Graphs

> Brute force to optimized: repeated full-grid scans until no changes versus a single DFS/BFS spread.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/flood-fill  
Code editor: https://algorithmxlr8.io/solve-dsa/flood-fill

## 1. Problem Statement

**Problem Summary:** Given an image grid, a starting pixel (sr, sc), and a new color, perform a flood fill: recolor the starting pixel and every pixel connected to it (4-directionally) that shares the STARTING pixel's original color.

![](../images/flood-fill/1785434282792-634580242.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | image grid, sr, sc, color |
| Output | The image with the connected region of the original color recolored |
| Goal | DFS or BFS from the starting pixel, spreading to same-colored neighbors |
| Constraints | Up to 50 by 50 grid |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Recolor a connected region starting from a pixel, like a paint bucket tool" | A classic flood-fill DFS/BFS: spread outward from the starting cell to every 4-directionally adjacent cell sharing the same original value |

---

## 3. Understand the Problem

Starting from (sr, sc), a DFS (or BFS) spreads to every 4-directionally adjacent pixel that still has the STARTING pixel's ORIGINAL color, recoloring each one visited. The search naturally stops at pixels of a different color, since they are not part of the connected region to be recolored.

> **Analogy: Using a Paint Bucket Tool in an Image Editor**
> 
> Picture clicking a paint bucket tool on a pixel in an image editor: the tool spreads outward, recoloring every directly touching pixel that shared the original color, stopping wherever a different color is encountered.

![](../images/flood-fill/1785434285101-844878862.png)

*DFS/BFS from the start pixel, spreading to same-colored 4-directional neighbors*

---

## 4. Understand with Examples

### Example: image = [[1,1,1],[1,1,0],[1,0,1]], sr=1, sc=1, color=2

Result: [[2,2,2],[2,2,0],[2,0,1]].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Record the STARTING pixel's original color BEFORE any recoloring begins, since it will be needed as the reference throughout the search.  
>   
> Observation 2: If the new color equals the original color, no work is needed at all (recoloring to the same color would otherwise cause infinite recursion).  
>   
> Observation 3: A DFS (or BFS) from the starting pixel, recoloring each visited pixel and spreading only to 4-directionally adjacent pixels STILL matching the original color, correctly reaches the entire connected region exactly once.

This leads to a straightforward DFS (or BFS) from the starting pixel, recoloring and spreading to same-original-colored neighbors.

---

## 6. Brute Force Solution

Repeatedly scan the entire image, recoloring any pixel adjacent to an already-recolored pixel that still matches the original color, looping until a full scan makes no further changes.

**python**

```python
def flood_fill_brute(image, sr, sc, color):
    old_color = image[sr][sc]
    if old_color == color:
        return image
    image[sr][sc] = color
    changed = True
    while changed:
        changed = False
        for r in range(len(image)):
            for c in range(len(image[0])):
                if image[r][c] == color:
                    for dr, dc in [(1,0),(-1,0),(0,1),(0,-1)]:
                        nr, nc = r+dr, c+dc
                        if 0<=nr<len(image) and 0<=nc<len(image[0]) and image[nr][nc]==old_color:
                            image[nr][nc] = color                    # repeated full scans
                            changed = True
    return image
```

**java**

```java
// Conceptually: repeatedly scan the ENTIRE grid, recoloring any pixel
// adjacent to an already-recolored pixel that still matches the original
// color, looping until a full scan makes no changes. Correct, but far
// slower than a direct single DFS/BFS spread from the starting pixel.
```

### Why the code is written this way

- Repeatedly scanning until no changes occur eventually recolors the correct region.
- This costs many redundant full-grid scans; a single DFS/BFS spread directly from the starting pixel visits exactly the connected region once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O((rows times cols) squared) worst case, due to repeated full scans.  
> **Space:** O(1) extra beyond the image itself.

**Limitation:** a single DFS or BFS starting from the given pixel visits exactly the connected region once, without any repeated scanning.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Record the original color at (sr, sc). If it already equals the new color, return immediately (avoiding infinite recursion). Otherwise, run a DFS (or BFS) from (sr, sc): recolor the current pixel, then recurse into each of its four neighbors, but only if that neighbor is within bounds AND still matches the original color.

Use a single DFS (or BFS) from the starting pixel, recoloring and spreading to same-original-colored neighbors exactly once.

---

## 9. Optimized Solution

### Dry run for image=[[1,1,1],[1,1,0],[1,0,1]], sr=1, sc=1, color=2

| Step | Action |
|---|---|
| Start at (1,1), original color 1 | Recolor to 2, spread to neighbors |
| (0,1), (1,0), (2,1) etc. | Recolored if still color 1, spread continues |
| (1,2) is color 0 | Not recolored, search stops there |

**python**

```python
def flood_fill(image, sr, sc, color):
    old_color = image[sr][sc]
    if old_color == color:
        return image                                        # avoid infinite recursion
    rows, cols = len(image), len(image[0])
    def dfs(r, c):
        if r < 0 or r >= rows or c < 0 or c >= cols or image[r][c] != old_color:
            return                                              # out of bounds or wrong color
        image[r][c] = color
        dfs(r + 1, c); dfs(r - 1, c); dfs(r, c + 1); dfs(r, c - 1)  # spread to 4 neighbors
    dfs(sr, sc)
    return image
```

**java**

```java
public class Main {
    static int[][] floodFill(int[][] image, int sr, int sc, int color) {
        int oldColor = image[sr][sc];
        if (oldColor == color) return image;                       // avoid infinite recursion
        dfs(image, sr, sc, oldColor, color);
        return image;
    }

    static void dfs(int[][] image, int r, int c, int oldColor, int color) {
        if (r < 0 || r >= image.length || c < 0 || c >= image[0].length || image[r][c] != oldColor) return;
        image[r][c] = color;
        dfs(image, r + 1, c, oldColor, color);                        // spread to 4 neighbors
        dfs(image, r - 1, c, oldColor, color);
        dfs(image, r, c + 1, oldColor, color);
        dfs(image, r, c - 1, oldColor, color);
    }
}
```

**cpp**

```cpp
void dfs(vector<vector<int>>& image, int r, int c, int oldColor, int color) {
    if (r < 0 || r >= (int)image.size() || c < 0 || c >= (int)image[0].size() || image[r][c] != oldColor) return;
    image[r][c] = color;
    dfs(image, r + 1, c, oldColor, color);                            // spread to 4 neighbors
    dfs(image, r - 1, c, oldColor, color);
    dfs(image, r, c + 1, oldColor, color);
    dfs(image, r, c - 1, oldColor, color);
}

vector<vector<int>> floodFill(vector<vector<int>>& image, int sr, int sc, int color) {
    int oldColor = image[sr][sc];
    if (oldColor == color) return image;                              // avoid infinite recursion
    dfs(image, sr, sc, oldColor, color);
    return image;
}
```

### Why This Works

Recording the original color once before any recoloring begins, and checking against it (not the new color) at every step, correctly identifies exactly the connected region of the starting pixel's ORIGINAL color; the DFS naturally visits each pixel in that region exactly once, since once recolored, a pixel no longer matches the original color and further recursive calls into it stop immediately.

> **Time and Space Complexity**
> 
> **Time:** O(rows times cols), each pixel visited at most once.  
> **Space:** O(rows times cols) recursion depth worst case.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Repeated full-grid scans until no changes | O((rows times cols)^2) worst case | O(1) extra | Correct, but far slower. |
| Single DFS/BFS spread | O(rows times cols) | O(rows times cols) recursion depth | The expected, efficient solution. |

---

## 11. Key Takeaways

Flood Fill is the foundational grid connectivity problem, directly modeling a paint bucket tool via DFS or BFS.

### Common Mistakes

- Forgetting to check if the new color equals the original color first, causing infinite recursion when they match.
- Comparing against the NEW color instead of the ORIGINAL color when deciding whether to spread further.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The new color equals the starting pixel's original color | No changes are made, avoiding infinite recursion. |
| The entire grid is one connected region of the same color | The entire grid gets recolored. |

### Interview Tips

Explicitly stating "check the new color against the original color first, to avoid infinite recursion" heads off the most common bug in this problem immediately.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"recolor a connected region like a paint bucket tool"**, think: DFS or BFS spreading from the starting cell to same-colored neighbors.

### Interview Follow-up Questions

- How would you implement this iteratively using an explicit stack or queue instead of recursion, to avoid potential stack overflow on very large grids?

### Pattern Connections

- Number of Islands and Rotting Oranges, other classic grid-traversal DFS/BFS problems.

> **Complexity Summary**
> 
> The repeated-scanning brute force costs O((rows times cols) squared) worst case; the single DFS/BFS spread costs O(rows times cols), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** DFS or BFS grid flood fill, spreading from a starting cell.
- **Core Idea:** recolor the starting pixel and every 4-directionally connected pixel sharing its ORIGINAL color.
- **Time:** O((rows times cols)^2) worst case for the brute force, O(rows times cols) for the DFS/BFS approach.
- **Space:** O(1) extra for the brute force, O(rows times cols) recursion depth for the DFS/BFS approach.
- **Most Important Observation:** checking the new color against the original color first avoids infinite recursion.
- **Interview Difficulty:** a foundational, easy grid DFS/BFS problem.
- **One line memory trick:** spread to same-colored neighbors, recolor as you go.

---

# Practice in the code editor

## Problem

You are given an image represented by an m x n grid of integers image, where image[i][j] represents the pixel value of the image. You are also given three integers sr, sc, and color. Your task is to perform a flood fill on the image starting from the pixel image[sr][sc].

To perform a flood fill:
- Begin with the starting pixel and change its color to color.
- Perform the same process for each pixel that is directly adjacent (pixels that share a side with the original pixel, either horizontally or vertically) and shares the same color as the starting pixel.
- Keep repeating this process by checking neighboring pixels of the updated pixels and modifying their color if it matches the original color of the starting pixel.
- The process stops when there are no other adjacent pixels of the original color to update.

Return the modified image after performing the flood fill.

Diagonal pixels are not adjacent. If the starting pixel already has the value color, no changes are made and the image is returned as it is (take care not to loop forever in that case).

Input format: the first line contains two integers m and n (rows and columns). Each of the next m lines contains n integers separated by spaces, one row of the image. The last line contains three integers sr, sc and color separated by spaces (sr and sc are 0-based).

Output format: print the modified image as m lines, each with n integers separated by single spaces.

## Examples

**Example 1**

```
Input:  image = [[1,1,1],[1,1,0],[1,0,1]], sr = 1, sc = 1, color = 2
Output: [[2,2,2],[2,2,0],[2,0,1]]
```

From the center of the image with position (sr, sc) = (1, 1), all pixels connected by a path of the same color as the starting pixel (value 1) are colored with the new color 2. The bottom right pixel is also 1, but it only touches that region diagonally, so it is not colored.

## Constraints

- `m == image.length`
- `n == image[i].length`
- `1 <= m, n <= 50`
- `0 <= image[i][j], color < 2^16`
- `0 <= sr < m`
- `0 <= sc < n`

## Hints

<details><summary>Hint 1</summary>

Record the original color before recoloring.

</details>

<details><summary>Hint 2</summary>

If the new color equals the original, return immediately to avoid infinite recursion.

</details>

<details><summary>Hint 3</summary>

DFS/BFS to 4-directional neighbors still matching the original color.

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
3 3
1 1 1
1 1 0
1 0 1
1 1 2
```

Expected output:

```
2 2 2
2 2 0
2 0 1
```

