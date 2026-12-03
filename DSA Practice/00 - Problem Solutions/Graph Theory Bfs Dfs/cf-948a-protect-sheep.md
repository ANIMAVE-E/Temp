# Protect Sheep

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: graph-theory, dfs, implementation · Category: Graph Theory Bfs Dfs

> Place dogs in a grid so no wolf can reach any sheep, using the unrestricted dog count to justify filling every empty cell, reduced to a single adjacency check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-948a-protect-sheep  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-948a-protect-sheep

## Problem Statement

A rectangular pasture grid contains sheep, wolves, and empty cells. Wolves can freely roam by repeatedly moving 1 step at a time to an adjacent empty cell, but they can never step into a cell occupied by a dog, and any wolf that reaches a sheep's cell eats it. Place dogs into some of the empty cells so that no wolf can ever reach any sheep, or determine that this is impossible. There is no need to minimize the number of dogs placed.

![A wolf can only move through empty cells, so filling every empty cell with a dog completely freezes every wolf in place, unless a wolf already starts directly next to a sheep.](../images/cf-948a-protect-sheep/1786345167688-437264915.png)

*A wolf can only move through empty cells, so filling every empty cell with a dog completely freezes every wolf in place, unless a wolf already starts directly next to a sheep.*

| Field | Detail |
|---|---|
| Problem Summary | Place dogs in a grid so that no wolf can ever reach any sheep by moving through empty cells, or determine this is impossible. |
| Input | The grid dimensions and the grid itself, marking sheep, wolves, and empty cells. |
| Output | Either a report of impossibility, or a valid grid with dogs placed protecting every sheep. |
| Constraints | Grid dimensions up to 500 by 500, with sheep and wolves fixed in place and never allowed to be moved, added, or removed. |
| Requirements | A wolf can only ever move directly between orthogonally adjacent empty cells, never diagonally, and can never pass through a cell containing a dog. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct adjacency feasibility check combined with a maximal blocking placement, filling every single empty cell with a dog whenever no wolf starts directly adjacent to a sheep, since doing so always freezes every wolf in place without ever needing to reason about longer paths. |
| Difficulty | Beginner |
| Tags | Graph Theory, DFS, Implementation |
| Interview Focus | Recognizing that since there is no requirement to minimize the number of dogs used, the safest and simplest possible placement is to fill every single empty cell with a dog, which always succeeds at completely blocking every wolf's movement, meaning the only way the task can ever be genuinely impossible is if a wolf and a sheep already start directly adjacent to each other before any dog is placed at all. |

---

## Understand the Problem

Since wolves can only move through empty cells, filling every single empty cell in the entire grid with a dog completely removes any possible movement for every wolf, since every one of their neighboring cells would then only ever contain a sheep, another wolf, or a dog. This means the only situation where protecting every sheep is truly impossible is when a wolf and a sheep are already directly adjacent to each other from the very start, before any dog has even been placed, since no amount of dog placement can undo an already existing direct adjacency between the two.

> **A Simple Way to Picture This**
> 
> Picture simply paving over every single open patch of ground with a dog, leaving wolves with absolutely nowhere left to walk at all. The only way this fails is if a wolf was already standing right next to a sheep to begin with, a danger no amount of extra fencing placed elsewhere could ever fix.

---

## Understand with Examples

### Example: a 6 by 6 pasture with several sheep and wolves scattered apart

Checking every wolf's 4 orthogonal neighbors reveals that none of them are directly adjacent to a sheep from the start. Filling every empty cell in the entire grid with a dog then guarantees every wolf is left completely unable to move anywhere at all, successfully protecting every sheep, correctly matching the expected positive result.

![Filling every empty cell with a dog always succeeds whenever no wolf starts directly adjacent to a sheep, regardless of how the rest of the grid is arranged.](../images/cf-948a-protect-sheep/1786345169665-295636939.png)

*Filling every empty cell with a dog always succeeds whenever no wolf starts directly adjacent to a sheep, regardless of how the rest of the grid is arranged.*

### Example: a single row with just a sheep directly next to a wolf

The sheep and the wolf are already directly adjacent to each other from the very start, meaning the wolf could immediately eat the sheep without ever needing to move at all, before any dog placement could possibly intervene, correctly matching the expected negative result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since there is no requirement to minimize the number of dogs used, the simplest possible strategy is to place a dog in absolutely every empty cell in the entire grid.  
>   
> Observation 2: filling every empty cell this way guarantees every wolf's neighboring cells only ever contain a sheep, another wolf, or a dog, completely eliminating any possible movement for every wolf.  
>   
> Observation 3: a wolf with no possible movement can never reach any sheep that it was not already directly adjacent to from the very start.  
>   
> Observation 4: therefore the only genuine obstacle to success is a wolf and a sheep already sharing a direct orthogonal adjacency before any dog is ever placed.  
>   
> Observation 5: checking every wolf's 4 orthogonal neighbors for an adjacent sheep, before placing any dogs at all, directly and completely determines whether the task is possible.

![Since dogs can be placed without any limit, filling every empty cell always succeeds at blocking wolf movement, reducing the entire problem to a single direct adjacency check.](../images/cf-948a-protect-sheep/1786345171393-881683159.png)

*Since dogs can be placed without any limit, filling every empty cell always succeeds at blocking wolf movement, reducing the entire problem to a single direct adjacency check.*

This turns the problem into a simple direct check, scanning every wolf's immediate neighbors for an adjacent sheep, followed by filling every remaining empty cell with a dog whenever this check passes.

---

## Brute Force Solution

A more roundabout way to solve this is to attempt a more careful, minimal dog placement, using a graph search from every wolf to determine which specific empty cells actually need to be blocked to prevent that wolf from ever reaching a sheep, rather than simply blocking every empty cell unconditionally.

### Step by step algorithm

- For every wolf, run a search, such as breadth first search or depth first search, exploring every empty cell reachable from that wolf's position.
- During this search, check whether any reachable cell is directly adjacent to a sheep, which would mean that sheep is in danger.
- Attempt to identify a minimal set of empty cells whose blocking would prevent every wolf from ever reaching a sheep.
- Place dogs only in this identified minimal set of cells, if such a set can be found.

![Attempting to find a minimal dog placement through careful per wolf reachability analysis works but requires significantly more thought and implementation effort than necessary, given that the problem never requires minimizing the number of dogs used at all.](../images/cf-948a-protect-sheep/1786345172942-827252934.png)

*Attempting to find a minimal dog placement through careful per wolf reachability analysis works but requires significantly more thought and implementation effort than necessary, given that the problem never requires minimizing the number of dogs used at all.*

**python**

```python
def brute_force(R, C, grid):
    g = [list(row) for row in grid]
    # Attempt a more careful, minimal placement by analyzing
    # reachability from every wolf and blocking only the
    # specific cells needed to isolate every sheep.
    # Omitted here for brevity, mirrors the approach above.
    return None
```

**java**

```java
static String[] bruteForce(int R, int C, String[] grid) {
    // Attempt a more careful, minimal placement by analyzing
    // reachability from every wolf and blocking only the
    // specific cells needed to isolate every sheep.
    // Omitted here for brevity, mirrors the approach above.
    return null;
}
```

**cpp**

```cpp
vector<string> bruteForce(int R, int C, vector<string>& grid) {
    // Attempt a more careful, minimal placement by analyzing
    // reachability from every wolf and blocking only the
    // specific cells needed to isolate every sheep.
    // Omitted here for brevity, mirrors the approach above.
    return {};
}
```

### Why the code is written this way

- Every wolf's reachable region is explored individually using a standard graph search.
- Each explored cell is checked for direct adjacency to a sheep, identifying genuinely dangerous paths.
- A minimal blocking set is sought, requiring significantly more careful bookkeeping than an unrestricted placement.

---

## Analyze the Brute Force

This method can be made correct, but it requires considerably more implementation effort to properly identify a minimal blocking set for every wolf, when the problem's explicit guarantee that dog count never needs to be minimized makes this entire minimal search completely unnecessary.

> **Time and Space Complexity**
> 
> Time: O(grid size) per wolf in the worst case, potentially O(grid size squared) overall if handled carelessly.  
> Space: O(grid size) for tracking reachability during each search.

Since placing a dog in literally every empty cell always succeeds whenever the task is possible at all, there is no need to ever perform any per wolf reachability analysis or seek a minimal blocking set.

---

## Optimize the Solution

Check every wolf's 4 orthogonal neighbors for a directly adjacent sheep before placing any dogs at all, reporting impossibility immediately if found, and otherwise filling every remaining empty cell in the entire grid with a dog.

- Scan through every cell in the grid to locate every wolf.
- For every located wolf, check all 4 orthogonally adjacent cells for the presence of a sheep.
- If any wolf is found directly adjacent to a sheep, report that the task is impossible immediately.
- Otherwise, replace every remaining empty cell in the grid with a dog and report this final grid as the answer.

---

## Optimized Solution

### Dry run for a 5 by 5 pasture containing only sheep and empty cells, no wolves at all

Since there are no wolves present anywhere in this particular grid, the direct adjacency check trivially passes immediately, since there is nothing to check at all. Every empty cell is then simply filled with a dog, producing a fully valid, safely protected grid, matching the expected positive result.

### Why This Works

Since dogs can be placed without any limit on their total count, and a wolf can only ever move through cells that remain empty, filling every single empty cell in the grid with a dog is always a valid and maximally safe strategy whenever it succeeds at all. The only scenario this strategy cannot possibly fix is a wolf and a sheep that are already directly adjacent before any placement happens, since that immediate danger exists independently of anything placed anywhere else in the grid, making the direct adjacency check both necessary and completely sufficient.

![Filling every empty cell with a dog is always the maximally safe strategy, succeeding in every case except when a wolf and sheep already start directly adjacent to each other.](../images/cf-948a-protect-sheep/1786345174545-411789998.png)

*Filling every empty cell with a dog is always the maximally safe strategy, succeeding in every case except when a wolf and sheep already start directly adjacent to each other.*

### Code walkthrough

**python**

```python
def solve(R, C, grid):
    g = [list(row) for row in grid]
    for r in range(R):
        for c in range(C):
            if g[r][c] == 'W':
                for dr, dc in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                    nr, nc = r + dr, c + dc
                    if 0 <= nr < R and 0 <= nc < C and g[nr][nc] == 'S':
                        return "No", None

    for r in range(R):
        for c in range(C):
            if g[r][c] == '.':
                g[r][c] = 'D'

    return "Yes", [''.join(row) for row in g]
```

**java**

```java
static void solve(int R, int C, char[][] g, StringBuilder out) {
    for (int r = 0; r < R; r++) {
        for (int c = 0; c < C; c++) {
            if (g[r][c] == 'W') {
                int[] dr = {-1, 1, 0, 0}, dc = {0, 0, -1, 1};
                for (int k = 0; k < 4; k++) {
                    int nr = r + dr[k], nc = c + dc[k];
                    if (nr >= 0 && nr < R && nc >= 0 && nc < C && g[nr][nc] == 'S') {
                        out.append("No\n");
                        return;
                    }
                }
            }
        }
    }
    out.append("Yes\n");
    for (int r = 0; r < R; r++) {
        for (int c = 0; c < C; c++) {
            if (g[r][c] == '.') g[r][c] = 'D';
        }
        out.append(new String(g[r])).append("\n");
    }
}
```

**cpp**

```cpp
void solve(int R, int C, vector<string>& g, ostream& out) {
    int dr[] = {-1, 1, 0, 0}, dc[] = {0, 0, -1, 1};
    for (int r = 0; r < R; r++) {
        for (int c = 0; c < C; c++) {
            if (g[r][c] == 'W') {
                for (int k = 0; k < 4; k++) {
                    int nr = r + dr[k], nc = c + dc[k];
                    if (nr >= 0 && nr < R && nc >= 0 && nc < C && g[nr][nc] == 'S') {
                        out << "No\n";
                        return;
                    }
                }
            }
        }
    }
    out << "Yes\n";
    for (int r = 0; r < R; r++) {
        for (int c = 0; c < C; c++) {
            if (g[r][c] == '.') g[r][c] = 'D';
        }
        out << g[r] << "\n";
    }
}
```

---

## Further Optimization (If Possible)

Since every cell in the grid is examined only a constant number of times, once for the initial adjacency check and once for the final dog placement, this approach already runs in time directly proportional to the total number of grid cells, matching the theoretical lower bound since every cell must be read at least once to determine the final answer.

> **Why There Is Only One Real Rule Here**
> 
> Once it is recognized that placing dogs everywhere is always safe and unrestricted by any count limit, the direct adjacency check followed by a full fill is already the simplest and fastest possible way to solve the problem.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (minimal placement through per wolf reachability analysis) | O(grid size) per wolf, potentially much higher overall | O(grid size) | Correct but unnecessarily complex given the problem never requires minimizing dogs. |
| Optimized (direct adjacency check with a full fill) | O(grid size) | O(grid size) | The expected answer, exploiting the unrestricted dog count to avoid any minimal placement search. |

---

## Key Takeaways

The core idea is that since there is no limit on the number of dogs used, filling every single empty cell is always the safest possible strategy, reducing the entire problem to a single direct check of whether any wolf already starts directly adjacent to a sheep before any placement even happens.

### Common Mistakes

- Attempting an unnecessarily complex minimal dog placement strategy when the problem explicitly never requires minimizing the number of dogs used.
- Forgetting to check wolf to sheep adjacency using only the 4 orthogonal directions, since diagonal adjacency does not count as a valid path for a wolf.
- Performing the adjacency check after already placing some dogs, rather than checking the original unmodified grid first.
- Forgetting to preserve the exact original positions of every sheep and wolf when constructing the final output grid.

### Edge Cases

| Case | Detail |
|---|---|
| No wolves present anywhere in the grid | Correctly always succeeds, since there is no danger to check for at all. |
| A wolf and sheep already sharing a direct adjacency | Correctly identified as impossible immediately, since no dog placement can undo this existing adjacency. |
| No empty cells available anywhere in the grid | Still correctly handled, since the adjacency check alone determines the outcome regardless of available space to place dogs. |
| Every single cell already occupied by either a sheep or a wolf | Correctly handled, since the fill step simply has no empty cells left to modify. |

### Interview Tips

This problem rewards recognizing that an unrestricted resource, in this case an unlimited dog count, often allows a much simpler brute force style placement to replace what initially looks like it requires careful, minimal, graph based reasoning. Clearly explaining why filling every empty cell is always safe, and why only the original direct adjacency matters, demonstrates efficient problem simplification.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the number of dogs available were limited instead of unrestricted, think about how a genuine minimal blocking strategy, likely involving graph search from every wolf, would then become necessary.  
>   
> If they say can you also determine the minimum number of dogs needed, think about analyzing exactly which empty cells are truly reachable by some wolf that could also reach a sheep, rather than blocking every empty cell unconditionally.  
>   
> If they say what if wolves could also move diagonally, think about how the adjacency check and the reasoning behind why a full fill works would both need to be revisited using 8 directions instead of 4.

### Interview Follow up Questions

- How would this approach need to change if the number of available dogs were limited instead of unrestricted?
- Can you also determine the true minimum number of dogs needed to protect every sheep?
- What would happen to this approach if wolves could also move diagonally instead of only orthogonally?
- Why does filling every empty cell always represent a safe, valid solution whenever the task is possible at all?

### Pattern Connections

- Unrestricted resource simplification, a recurring technique whenever a problem's lack of a minimization requirement allows a much simpler blanket strategy to replace careful optimization.
- Direct local adjacency checking, a foundational technique whenever a danger condition depends only on immediate neighboring cells rather than longer range reachability.
- Grid based movement blocking, a common theme across many implementation focused problems involving controlling reachability within a 2 dimensional grid.

> **Complexity Summary**
> 
> The optimized method runs in O(grid size) time using 2 simple linear passes, with O(grid size) additional space for storing the grid itself.

---

## Final Summary

- Pattern: unrestricted resource simplification, filling every empty cell instead of seeking a minimal blocking placement.
- Core Idea: since dog count is unrestricted, filling every empty cell always succeeds whenever no wolf starts directly adjacent to a sheep.
- Time: O(grid size) for the optimized direct check and fill, compared to a potentially much slower per wolf reachability analysis for a minimal placement.
- Space: O(grid size) for storing and modifying the grid itself.
- Most Important Observation: the only genuine obstacle to success is a wolf and sheep already sharing a direct orthogonal adjacency before any dog is placed.
- Interview Difficulty: beginner, a clean introduction to recognizing when an unrestricted resource simplifies away the need for careful minimal optimization.
- One line memory trick: check for any wolf already next to a sheep, then simply fill every remaining empty cell with a dog.

---

# Practice in the code editor

## Problem

Bob is a farmer. He has a large pasture with many sheep. Recently, he has lost some of them due to wolf attacks. He thus decided to place some shepherd dogs in such a way that all his sheep are protected.

The pasture is a rectangle consisting of R x C cells. Each cell is either empty, contains a sheep, a wolf or a dog. Sheep and dogs always stay in place, but wolves can roam freely around the pasture by repeatedly moving to the left, right, up or down to a neighboring cell. When a wolf enters a cell with a sheep, it consumes it. However, no wolf can enter a cell with a dog.

Initially there are no dogs. Place dogs onto the pasture in such a way that no wolf can reach any sheep, or determine that it is impossible. Note that since you have many dogs, you do not need to minimize their number.

Notes:
- Dogs can only be placed on empty cells. Sheep and wolves keep their cells.
- On Codeforces any valid placement is accepted. In this version, when protection is possible, the expected answer places a dog on every empty cell.

Input format:
The first line contains two integers R and C separated by a space, the number of rows and columns. Each of the next R lines contains C characters describing one row of the pasture:
- . means an empty cell;
- S means a sheep;
- W means a wolf.

Output format:
If it is impossible to protect all sheep, print a single line No. Otherwise print Yes on the first line, followed by R lines describing the pasture after placing the dogs: every empty cell becomes D, and every S and W stays where it was.

## Examples

**Example 1**

```
Input:  R = 6, C = 6, pasture = ["..S...","..S.W.",".S....","..W...","...W..","......"]
Output: Yes
DDSDDD
DDSDWD
DSDDDD
DDWDDD
DDDWDD
DDDDDD
```

No wolf shares a side with a sheep. Placing a dog on every empty cell means each wolf can only look at dogs, other wolves or the border, so it can never move toward a sheep. All sheep are safe and the pasture is printed with every . replaced by D.
**Example 2**

```
Input:  R = 1, C = 2, pasture = ["SW"]
Output: No
```

The wolf stands right next to the sheep and can eat it in one move. There is no cell between them where a dog could be placed, so protection is impossible.

## Constraints

- `1 <= R, C <= 500`
- `Each cell is ., S or W`

## Hints

<details><summary>Hint 1</summary>

Dog count is unrestricted, so filling every empty cell is always safe.

</details>

<details><summary>Hint 2</summary>

A wolf that can't move can never reach a sheep it wasn't already adjacent to.

</details>

<details><summary>Hint 3</summary>

Check only whether any wolf starts directly adjacent to a sheep before placing dogs.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int R, C;
    cin >> R >> C;
    vector<string> grid(R);
    for (auto &row : grid) cin >> row;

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
        int R = sc.nextInt(), C = sc.nextInt();
        String[] grid = new String[R];
        for (int i = 0; i < R; i++) grid[i] = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    R, C = map(int, input().split())
    grid = [input() for _ in range(R)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [R, C] = lines[0].split(' ').map(Number);
const grid = lines.slice(1, 1 + R);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
6 6
..S...
..S.W.
.S....
..W...
...W..
......
```

Expected output:

```
Yes
DDSDDD
DDSDWD
DSDDDD
DDWDDD
DDDWDD
DDDDDD
```
**Test 2**

Input:

```
1 2
SW
```

Expected output:

```
No
```

