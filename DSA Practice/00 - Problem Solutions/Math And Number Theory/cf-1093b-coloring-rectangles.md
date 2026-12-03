# Coloring Rectangles

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: math, number-theory, constructive · Category: Math And Number Theory

> Find the minimum total painted cells achievable by cutting an n by m rectangle into pieces, no piece being 1 by 1, and checkerboard coloring each piece, using the closed form 3 cell tiling formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1093b-coloring-rectangles  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1093b-coloring-rectangles

## Problem Statement

Given a rectangle of n rows and m columns, it may be cut along grid lines into any number of smaller rectangular pieces, with pieces of size 1 by 1 forbidden. Every resulting piece must then be colored so that no 2 cells sharing a side within that same piece share the same color, using the standard 2 color checkerboard pattern. Find the minimum possible total number of cells that end up painted across every piece, choosing both how to cut and which of the 2 checkerboard colors to paint in each piece.

![Cutting a rectangle into pieces and checkerboard coloring each one, while avoiding any 1 by 1 piece, can be done in many different ways with different total painted cell counts.](../images/cf-1093b-coloring-rectangles/1786376817550-816423435.png)

*Cutting a rectangle into pieces and checkerboard coloring each one, while avoiding any 1 by 1 piece, can be done in many different ways with different total painted cell counts.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total painted cells achievable by cutting an n by m rectangle into pieces, no piece being 1 by 1, and checkerboard coloring each piece. |
| Input | The 2 side lengths, n and m. |
| Output | The minimum total number of painted cells. |
| Constraints | The side lengths stay large enough that trying every possible way of cutting directly is far too slow. |
| Requirements | Every resulting piece must have area at least 2, and each piece is colored independently with its own optimal checkerboard choice. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Cost minimization through fragmentation, recognizing that a single rectangular piece with an odd number of cells is proportionally cheaper to checkerboard color than an even one, making many small odd sized pieces better than 1 large piece. |
| Difficulty | Intermediate |
| Tags | Math, Number Theory, Constructive |
| Interview Focus | Recognizing that checkerboard coloring a single piece of area A always costs exactly the floor of A divided by 2, and that this cost function rewards splitting into small odd sized pieces rather than keeping 1 large piece. |

---

## Understand the Problem

Checkerboard coloring any single rectangular piece always requires painting exactly the floor of its area divided by 2 cells, since the 2 color classes of a checkerboard differ in size by at most 1, and the smaller class is the one painted. An even area piece splits perfectly in half, wasting nothing, while an odd area piece always has 1 cell belonging to the larger, unpainted class, effectively getting that 1 cell free. Since area 1 pieces are forbidden, the cheapest odd sized piece available has area 3, costing only 1 painted cell out of 3, a far better ratio than the roughly 1 out of 2 that a single large piece would cost.

> **A Simple Way to Picture This**
> 
> Picture slicing the whole rectangle into as many strips of exactly 3 cells as will fit, each strip needing only 1 painted cell, with just a small leftover piece at the very end handling whatever does not divide evenly.

---

## Understand with Examples

### Example: 3 by 3 square

The square has 9 cells total. Cutting it into 3 separate strips of 1 by 3 each, every strip has exactly 3 cells, and checkerboard coloring a 3 cell strip requires only 1 painted cell. With 3 such strips, the total comes to 3 painted cells, considerably better than the 4 cells that checkerboard coloring the whole 3 by 3 square directly would require.

![Cutting a 3 by 3 square into three 1 by 3 strips brings the total painted cells down from 4 to 3.](../images/cf-1093b-coloring-rectangles/1786376819658-238260977.png)

*Cutting a 3 by 3 square into three 1 by 3 strips brings the total painted cells down from 4 to 3.*

### Example: 2 by 2 square

The square has 4 cells total. Since no cut can produce anything besides two 1 by 2 pieces here, and each 1 by 2 piece needs exactly 1 painted cell, the total is 2 painted cells either way, matching what checkerboard coloring the whole square directly would also give.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: checkerboard coloring any single piece of area A always costs exactly the floor of A divided by 2.  
>   
> Observation 2: an odd area piece costs half a cell less than its area would naively suggest, while an even area piece wastes nothing but also gains nothing extra.  
>   
> Observation 3: since area 1 is forbidden, the cheapest way to capture that odd sized saving is with a piece of area exactly 3, costing 1 painted cell for 3 total cells.  
>   
> Observation 4: tiling as much of the rectangle as possible with 3 cell strips, and handling any small leftover separately, pushes the overall ratio of painted cells toward 1 out of every 3, rather than 1 out of every 2.  
>   
> Observation 5: working out this tiling carefully across every possible remainder leads to a single closed form expression for the minimum total.

![A 3 cell strip costs only 1 painted cell, a better ratio than any larger or smaller legal piece can achieve.](../images/cf-1093b-coloring-rectangles/1786376821421-273515088.png)

*A 3 cell strip costs only 1 painted cell, a better ratio than any larger or smaller legal piece can achieve.*

This turns a problem that looks like it needs trying every possible way of cutting into a single direct arithmetic computation.

---

## Brute Force Solution

A brute force approach might recursively try every possible horizontal or vertical cut line on the current piece, solving both resulting halves the same way, and comparing that against simply not cutting the current piece at all, taking whichever option paints fewer total cells.

### Step by step algorithm

- For the current piece, compute the cost of not cutting it at all, the floor of its area divided by 2.
- Try every possible horizontal cut line, recursively solving both resulting pieces and summing their costs.
- Try every possible vertical cut line, recursively solving both resulting pieces and summing their costs.
- Take the minimum cost found across not cutting and every possible cut line tried.
- Cache results for identical piece dimensions already solved, to avoid repeating the same recursive work.

![Trying every possible cut line and recursing on both resulting pieces explores far more possibilities than the actual optimal structure needs.](../images/cf-1093b-coloring-rectangles/1786376823524-239609614.png)

*Trying every possible cut line and recursing on both resulting pieces explores far more possibilities than the actual optimal structure needs.*

**python**

```python
def brute_force(n, m, memo=None):
    if memo is None:
        memo = {}
    key = (min(n, m), max(n, m))
    if key in memo:
        return memo[key]
    if n * m == 1:
        return None

    best = (n * m) // 2
    for k in range(1, n):
        a = brute_force(k, m, memo)
        b = brute_force(n - k, m, memo)
        if a is not None and b is not None:
            best = min(best, a + b)
    for k in range(1, m):
        a = brute_force(n, k, memo)
        b = brute_force(n, m - k, memo)
        if a is not None and b is not None:
            best = min(best, a + b)

    memo[key] = best
    return best
```

**java**

```java
static int bruteForce(int n, int m) {
    // Recursively try every horizontal and vertical cut line, caching
    // results for repeated piece dimensions.
    // Omitted here for brevity, mirrors the direct recursion shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int m) {
    // Recursively try every horizontal and vertical cut line, caching
    // results for repeated piece dimensions.
    // Omitted here for brevity, mirrors the direct recursion shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible cut line is tried directly, guaranteeing the correct minimum by exhaustive exploration.
- Caching by dimensions avoids repeating identical subproblems that appear from different cut sequences.
- This approach works correctly on small dimensions, but the number of cut lines and recursive subproblems grows far too large at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Trying every possible cut line along both dimensions, and recursing into both resulting pieces, produces a number of subproblems and comparisons that grows rapidly with the side lengths, becoming far too slow once those side lengths approach the actual problem's guaranteed scale of up to 30000 in either direction.

> **Time and Space Complexity**
> 
> Time: grows rapidly with both side lengths, from trying every cut line at every recursion level.  
> Space: grows with the number of distinct piece dimensions cached during the recursion.

This motivates finding the actual optimal tiling structure directly, replacing the recursive exploration with a single arithmetic formula.

---

## Optimize the Solution

Since a 3 cell piece offers the best possible ratio of painted cells to total cells among all legal piece sizes, the optimal strategy tiles as much of the rectangle as possible using 3 cell strips, handling whatever small remainder is left over with 1 additional piece, and working through the arithmetic of this tiling directly yields a single formula for the total.

![Tiling with 3 cell strips wherever possible, and handling the small remainder separately, is the construction behind the final formula.](../images/cf-1093b-coloring-rectangles/1786376825381-728076831.png)

*Tiling with 3 cell strips wherever possible, and handling the small remainder separately, is the construction behind the final formula.*

- Recognize that checkerboard coloring any piece of area A costs the floor of A divided by 2, favoring odd sized pieces.
- Recognize that the cheapest legal odd sized piece has area 3, since area 1 is forbidden.
- Work out that tiling the rectangle with as many 3 cell strips as possible, plus 1 small leftover piece if needed, gives the best achievable total.
- Express that total directly as a single formula in terms of the total cell count, n times m.
- Compute that formula directly instead of performing any actual cutting or recursion.

---

## Optimized Solution

### Dry run for a 2 by 5 rectangle

The total cell count is 10. Applying the formula, add 2 to get 12, then divide by 3 and drop the remainder, giving 4. This matches a valid construction: splitting the rectangle so that most of its cells form 3 cell strips, with the remaining cells forming 1 or 2 additional small pieces, together requiring exactly 4 painted cells overall.

### Why This Works

Since checkerboard coloring any piece costs the floor of its area divided by 2, and area 3 pieces achieve the best possible ratio among all legal piece sizes, packing the rectangle with as many area 3 pieces as the geometry allows, and handling the small remainder separately, produces the minimum achievable total. Working through every possible remainder case for how the leftover cells combine with the 3 cell tiling leads directly to the closed form expression of adding 2 to the total cell count and dividing by 3, dropping the remainder.

![The full tiling construction, worked out across every remainder case, collapses into 1 direct arithmetic formula.](../images/cf-1093b-coloring-rectangles/1786376827312-250138766.png)

*The full tiling construction, worked out across every remainder case, collapses into 1 direct arithmetic formula.*

### Code walkthrough

**python**

```python
def solve(n, m):
    return (n * m + 2) // 3
```

**java**

```java
static long solve(long n, long m) {
    return (n * m + 2) / 3;
}
```

**cpp**

```cpp
long long solve(long long n, long long m) {
    return (n * m + 2) / 3;
}
```

---

## Further Optimization (If Possible)

Since the answer is computed with a fixed, constant number of arithmetic operations regardless of how large the side lengths are, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> The formula depends only on the product of the 2 side lengths, computed in constant time, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursive cut exploration) | Grows rapidly with both side lengths | Grows with cached subproblems | Correct on small dimensions only, completely impractical at the actual problem's scale. |
| Closed form 3 cell tiling formula | O(1) | O(1) | The expected and correct approach, built directly from the optimal tiling construction. |

---

## Key Takeaways

The core idea is that checkerboard coloring an odd sized piece is proportionally cheaper than an even sized one, and since the cheapest legal odd piece has area 3, tiling the rectangle with as many 3 cell strips as possible, plus a small leftover piece, gives the true minimum, expressible directly as a single formula.

### Common Mistakes

- Assuming the whole rectangle should always be checkerboard colored directly without ever cutting it.
- Forgetting that a 1 by 1 piece is forbidden, and mistakenly allowing it during reasoning about the tiling.
- Using floating point division instead of integer division, producing an incorrect result for large side lengths.
- Overflowing a 32 bit integer type when multiplying the 2 side lengths together at the problem's largest scale.

### Edge Cases

| Case | Detail |
|---|---|
| A 1 by 2 rectangle, the smallest possible input | Correctly requires exactly 1 painted cell, with no cutting needed. |
| A rectangle whose total cell count is already a multiple of 3 | Correctly tiles perfectly with 3 cell strips and no leftover piece. |
| A very long, thin rectangle, such as 1 by 30000 | Correctly handled by the same single formula, no different reasoning needed. |
| A perfect square rectangle | Correctly handled the same way, since the formula depends only on the total cell count. |

### Interview Tips

This problem rewards noticing that the cost function for a single piece, the floor of its area divided by 2, is not linear in the way it first appears, and that this small asymmetry between odd and even sized pieces is exactly what makes fragmenting into small pieces beneficial. Clearly explaining why area 3 pieces are the best building block demonstrates strong constructive reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if 1 by 1 pieces were allowed after all, think about how that would let every cell become its own free piece, trivially reducing the total to 0.  
>   
> If they say what if the coloring used 3 colors instead of 2, think about how the cost per piece would change and whether area 3 pieces would still be the best building block.  
>   
> If they say can you describe the exact cutting pattern that achieves this minimum, think about tiling with 3 cell strips first and handling the remainder as shown in the worked example.

### Interview Follow up Questions

- How would this approach change if pieces smaller than area 3 were allowed to be odd sized as well?
- Can you describe an explicit cutting pattern that achieves the formula's value for any given n and m?
- What would change if the cost of painting a cell depended on its position rather than being uniform everywhere?
- How would you adapt this reasoning if 3 colors were required instead of a 2 color checkerboard?

### Pattern Connections

- Cost minimization through fragmentation, a pattern that appears whenever a nonlinear per unit cost rewards splitting into smaller pieces.
- Identifying the single best building block size, a valuable general technique for constructive tiling problems.
- Deriving a closed form formula from a verified small case tiling construction, rather than relying on simulation at scale.

> **Complexity Summary**
> 
> The closed form 3 cell tiling formula runs in O(1) time and O(1) additional space, computing the answer directly from the total cell count.

---

## Final Summary

- Pattern: cost minimization through fragmentation into small odd sized pieces.
- Core Idea: a 3 cell piece is the cheapest legal building block, so tiling with as many of them as possible minimizes the total painted cells.
- Time: O(1), a single arithmetic formula.
- Space: O(1), no additional data structures needed.
- Most Important Observation: checkerboard cost per piece is the floor of its area divided by 2, favoring odd sized pieces, with area 3 the cheapest legal odd size.
- Interview Difficulty: intermediate, since finding the optimal building block size takes real insight even though the final computation is simple.
- One line memory trick: 3 cell strips are the cheapest building block, so the answer is roughly 1 painted cell for every 3 total cells.

---

# Practice in the code editor

## Problem

David was given a red checkered rectangle of size n x m. He does not like it, so he cuts the original rectangle, or any piece obtained during the cutting, into two new pieces along the grid lines. He can do this as many times as he wants, also zero times. As a result he gets a set of rectangular pieces. Pieces of size 1 x 1 are forbidden.

David also knows how to paint cells blue. He wants every resulting piece to be colored so that any two cells of the same piece that share a side have different colors (one red and one blue). Cells of different pieces do not affect each other.

What is the minimum number of cells David has to paint blue, if he chooses the cuts in the best way?

The original problem contains several test cases; this version contains a single rectangle.

Input format: A single line containing two integers n and m, the size of the rectangle.

Output format: Print a single integer, the minimum number of cells David has to paint.

## Examples

**Example 1**

```
Input:  n = 3, m = 3
Output: 3
```

Cut the square into three 1 x 3 strips. In each strip it is enough to paint the middle cell, so 3 cells are painted.
**Example 2**

```
Input:  n = 2, m = 2
Output: 2
```

Any allowed split has at most two pieces of at least 2 cells each, and every such piece needs at least one blue cell, so 2 cells are needed, for example by cutting into two 1 x 2 pieces.
**Example 3**

```
Input:  n = 3, m = 5
Output: 5
```

Cut the rectangle into five 3 x 1 strips and paint the middle cell of each, 5 cells in total.

## Constraints

- `1 <= n, m <= 3 * 10^4`
- `n * m >= 2`

## Hints

<details><summary>Hint 1</summary>

Work out the cost of checkerboard coloring a single piece of area A.

</details>

<details><summary>Hint 2</summary>

Compare the cost ratio of an odd sized piece against an even sized piece.

</details>

<details><summary>Hint 3</summary>

The cheapest legal odd sized piece has area 3, since area 1 is forbidden.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, m;
    cin >> n >> m;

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
        long n = sc.nextLong();
        long m = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [n, m] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 3
```

Expected output:

```
3
```

