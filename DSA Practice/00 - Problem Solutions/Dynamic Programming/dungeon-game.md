# Dungeon Game

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: dynamic programming · Category: Dynamic Programming

> Brute force to optimized: forward path search combined with a health search versus a backward-filled 2D DP grid.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/dungeon-game  
Code editor: https://algorithmxlr8.io/solve-dsa/dungeon-game

## 1. Problem Statement

**Problem Summary:** A knight starts at the top-left of a dungeon grid (each cell either damages or heals) and must reach the bottom-right (moving only right or down) to rescue a princess. The knight's health must never drop to 0 or below at any point along the path. Return the minimum initial health needed to guarantee survival.

![](../images/dungeon-game/1785434136055-61773651.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | dungeon grid of integers (negative for damage, positive for healing) |
| Output | Minimum starting health to survive the path to the bottom-right |
| Key Insight | Working BACKWARD from the destination, the health needed entering a room depends on the health needed entering whichever NEXT room is chosen |
| Constraints | Up to 200 by 200 grid |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimum resource needed to survive a path, where the requirement depends on FUTURE steps" | A backward DP: since the required health at any point depends on what comes AFTER it (not before), fill the DP grid starting from the destination and working back to the start |

---

## 3. Understand the Problem

Filling this DP grid FORWARD (from the start) does not work cleanly, since the minimum health needed at the START depends on the ENTIRE path chosen, which is not yet known. Instead, define dp[i][j] as the MINIMUM health needed just BEFORE entering room (i, j) in order to survive from there all the way to the destination. This is computed BACKWARD, starting from the destination (where dp is trivially 1, needing at least 1 health point remaining after that room's effect) and working back toward the start.

> **Analogy: Figuring Out How Much Fuel You Needed at the START, by Reasoning Backward From the Destination**
> 
> Picture figuring out the minimum fuel needed at the START of a road trip with segments that consume or refill fuel, where the tank must never run empty. This is naturally figured out by reasoning BACKWARD from the destination: how much fuel is needed just before the LAST segment, then just before the segment before that, and so on back to the very beginning.

![](../images/dungeon-game/1785434139979-500507307.png)

*Working backward from the destination, health needed entering a room depends on health needed entering the next room*

---

## 4. Understand with Examples

### Example dungeon: [[-2,-3,3],[-5,-10,1],[10,30,-5]]

Minimum initial health = 7 (the path right, right, down, down needs exactly this much to never drop to 0 or below).

### Example dungeon: [[0]]

Minimum initial health = 1 (a single room with no effect still requires at least 1 health point).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Define dp[i][j] as the minimum health needed just BEFORE stepping into room (i, j), so that health remains at least 1 after this room's effect and for the entire rest of the journey.  
>   
> Observation 2: At the destination (bottom-right room), the knight needs at least 1 health point AFTER that room's effect, so the health needed BEFORE entering it is max(1, 1 - dungeon[destination]).  
>   
> Observation 3: For any other room, the knight will move to WHICHEVER of the room below or the room to the right requires LESS health beforehand (the cheaper of the two options), so dp[i][j] = max(1, min(dp[i+1][j], dp[i][j+1]) - dungeon[i][j]).  
>   
> Observation 4: Padding the DP grid with a virtual extra row and column set to infinity (except exactly one artificial entry set to 1) cleanly handles the destination's base case using the SAME general formula, without needing special-cased boundary logic.

This leads to a 2D DP grid filled BACKWARD from the destination, where each cell's required health depends on the cheaper of its two possible next rooms.

---

## 6. Brute Force Solution

Conceptually, try every possible path FORWARD from the start, tracking current health along the way, but this cannot easily determine the OPTIMAL starting health without first knowing which path will ultimately be chosen.

**python**

```python
# Conceptually: try every path from top-left to bottom-right directly,
# simulating health changes forward and checking if a given starting
# health survives that specific path, then binary search or trial over
# possible starting health values across ALL paths. Correct in principle,
# but extremely inefficient, needing to explore an exponential number of
# paths combined with a search over starting health values.
```

**java**

```java
// Conceptually: try every path forward, simulating health changes, and
// separately search over possible starting health values across all
// paths. Correct in principle, but extremely inefficient combining an
// exponential path search with a health-value search.
```

### Why the code is written this way

- Trying every path forward directly mirrors how the knight actually experiences the journey.
- This cannot cleanly determine the OPTIMAL starting health without effectively searching over both all paths AND all possible starting health values, prohibitively expensive; working backward from the destination avoids this entirely.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential, combining an exhaustive path search with a starting-health search.  
> **Space:** O(m+n) per path.

**Limitation:** a backward-filled 2D DP grid directly computes the minimum required health at every position in a single O(m times n) pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a (m+1) by (n+1) DP grid, initialized to infinity, with dp[m][n-1] = 1 and dp[m-1][n] = 1 (virtual entries representing "just past the destination", both needing at least 1 health point remaining). Fill the grid from the BOTTOM-RIGHT corner backward to the TOP-LEFT: for each cell (i, j), compute dp[i][j] = max(1, min(dp[i+1][j], dp[i][j+1]) - dungeon[i][j]). The final answer is dp[0][0].

Fill a 2D DP grid backward from the destination, each cell depending on the cheaper of the room below or the room to the right.

---

## 9. Optimized Solution

### Dry run for dungeon = [[-2,-3,3],[-5,-10,1],[10,30,-5]]

| Cell (bottom-right first) | dp value |
|---|---|
| (2,2) value -5 | max(1, 1-(-5)) = 6 |
| (2,1) value 30 | max(1, 6-30) = 1 |
| (2,0) value 10 | max(1, 1-10) = 1 |
| (1,2) value 1 | max(1, 6-1) = 5 |
| (0,0) value -2 (final) | dp[0][0] = 7 |

**python**

```python
def calculate_minimum_hp(dungeon):
    m, n = len(dungeon), len(dungeon[0])
    dp = [[float('inf')] * (n + 1) for _ in range(m + 1)]
    dp[m][n - 1] = 1                                       # virtual: just past the destination
    dp[m - 1][n] = 1
    for i in range(m - 1, -1, -1):                          # fill BACKWARD from the destination
        for j in range(n - 1, -1, -1):
            need = min(dp[i + 1][j], dp[i][j + 1]) - dungeon[i][j]
            dp[i][j] = max(1, need)                            # health can never drop below 1
    return dp[0][0]
```

**java**

```java
public class Main {
    static int calculateMinimumHP(int[][] dungeon) {
        int m = dungeon.length, n = dungeon[0].length;
        int[][] dp = new int[m + 1][n + 1];
        for (int[] row : dp) Arrays.fill(row, Integer.MAX_VALUE);
        dp[m][n - 1] = 1;                                          // virtual: just past the destination
        dp[m - 1][n] = 1;
        for (int i = m - 1; i >= 0; i--) {                          // fill BACKWARD from the destination
            for (int j = n - 1; j >= 0; j--) {
                int need = Math.min(dp[i + 1][j], dp[i][j + 1]) - dungeon[i][j];
                dp[i][j] = Math.max(1, need);                          // health can never drop below 1
            }
        }
        return dp[0][0];
    }
}
```

**cpp**

```cpp
int calculateMinimumHP(vector<vector<int>>& dungeon) {
    int m = dungeon.size(), n = dungeon[0].size();
    vector<vector<int>> dp(m + 1, vector<int>(n + 1, INT_MAX));
    dp[m][n - 1] = 1;                                             // virtual: just past the destination
    dp[m - 1][n] = 1;
    for (int i = m - 1; i >= 0; i--) {                             // fill BACKWARD from the destination
        for (int j = n - 1; j >= 0; j--) {
            int need = min(dp[i + 1][j], dp[i][j + 1]) - dungeon[i][j];
            dp[i][j] = max(1, need);                                  // health can never drop below 1
        }
    }
    return dp[0][0];
}
```

### Why This Works

Filling the grid BACKWARD from the destination correctly reflects that the required health at any position genuinely depends on what happens AFTER it, not before; choosing the CHEAPER of the two possible next rooms at each step correctly models the knight taking whichever path minimizes the required starting health, and clamping every value to at least 1 correctly enforces that health can never drop to 0 or below at any point along the journey.

> **Time and Space Complexity**
> 
> **Time:** O(m times n).  
> **Space:** O(m times n), reducible to O(n) using a rolling row.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Forward path search combined with a starting-health search | Exponential | O(m+n) per path | Correct in principle, but prohibitively expensive. |
| Backward-filled 2D DP grid | O(m times n) | O(m times n), reducible to O(n) | The expected, elegant solution. |

---

## 11. Key Takeaways

Dungeon Game is the standout example of "when forward DP does not work because the requirement depends on the future, fill the DP grid backward from the destination instead".

### Common Mistakes

- Attempting to fill the DP grid forward from the start, which cannot correctly determine minimum health without first knowing the entire future path.
- Forgetting to clamp every dp value to at least 1, incorrectly allowing a computed "required health" of 0 or negative, which would violate the survive-at-all-times constraint.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single room with a very large healing value | The minimum starting health is still at least 1, regardless of how much healing is available. |
| A path where every room only deals damage | The minimum starting health equals 1 plus the total damage along the best (least damaging) path. |

### Interview Tips

Explicitly stating "fill the DP grid backward, since the required health depends on the future, not the past" is the single most important insight to communicate for this problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimum resource needed to survive a path, where the requirement depends on future steps"**, think: fill the DP grid backward from the destination.

### Interview Follow-up Questions

- How would you also reconstruct the actual optimal path achieving this minimum starting health?

### Pattern Connections

- Minimum Path Sum and Unique Paths, both closely related grid DP problems, though solvable forward since they lack this future-dependent twist.

> **Complexity Summary**
> 
> The forward-search-combined-with-health-search approach is prohibitively expensive; the backward-filled 2D DP grid costs O(m times n), the standard efficient and elegant solution.

---

## 12. Final Summary

- **Pattern:** backward-filled 2D dynamic programming, starting from the destination.
- **Core Idea:** dp[i][j] = max(1, min(dp[i+1][j], dp[i][j+1]) - dungeon[i][j]), since required health depends on the future path.
- **Time:** exponential for the forward-search approach, O(m times n) for the backward DP.
- **Space:** O(m+n) per path for the forward approach, O(m times n) (reducible to O(n)) for the backward DP.
- **Most Important Observation:** when a requirement depends on the future, fill the DP grid backward from the destination instead of forward from the start.
- **Interview Difficulty:** a hard, conceptually tricky grid DP problem.
- **One line memory trick:** work backward; health never drops below 1.

---

# Practice in the code editor

## Problem

The demons had captured the princess and imprisoned her in the bottom-right corner of a dungeon. The dungeon consists of m x n rooms laid out in a 2D grid. Our valiant knight was initially positioned in the top-left room and must fight his way through dungeon to rescue the princess.

The knight has an initial health point represented by a positive integer. If at any point his health point drops to 0 or below, he dies immediately.

Some of the rooms are guarded by demons (represented by negative integers), so the knight loses health upon entering these rooms; other rooms are either empty (represented as 0) or contain magic orbs that increase the knight's health (represented by positive integers).

To reach the princess as quickly as possible, the knight decides to move only rightward or downward in each step.

Return the knight's minimum initial health so that he can rescue the princess. Note that any room can contain threats or power-ups, even the first room the knight enters and the bottom-right room where the princess is imprisoned.

Input format: the first line has two integers m and n. Each of the next m lines has n integers, one row of the dungeon.

Output format: print a single integer, the minimum initial health.

## Examples

**Example 1**

```
Input:  dungeon = [[-2,-3,3],[-5,-10,1],[10,30,-5]]
Output: 7
```

The best path is right, right, down, down. Starting with 7 health, the knight has 5 after the first room, 2 after -3, 5 after +3, 6 after +1 and 1 after the final -5. With 6 health he would reach 0 at the end and die.
**Example 2**

```
Input:  dungeon = [[0]]
Output: 1
```

The only room is empty, but health must always stay positive, so the knight needs at least 1.

## Constraints

- `m == dungeon.length`
- `n == dungeon[i].length`
- `1 <= m, n <= 200`
- `-1000 <= dungeon[i][j] <= 1000`

## Hints

<details><summary>Hint 1</summary>

Define dp[i][j] as the minimum health needed just before entering room (i,j).

</details>

<details><summary>Hint 2</summary>

Fill the grid BACKWARD, starting from the destination.

</details>

<details><summary>Hint 3</summary>

dp[i][j] = max(1, min(dp[i+1][j], dp[i][j+1]) - dungeon[i][j]).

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
-2 -3 3
-5 -10 1
10 30 -5
```

Expected output:

```
7
```

