# Circle Game

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: game-theory, math, geometry · Category: CF implementation And Simulation

> Determining the winner of a symmetric two player token game bounded by a circle, using a diagonal boundary calculation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1451d-circle-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1451d-circle-game

## 1. Problem Statement

A token starts at position (0, 0) on a 2D plane. Two players take turns, Ashish first, and on each turn a player increases either the x coordinate or the y coordinate by exactly k. After every move, the token must stay within distance d of the origin, meaning its squared coordinates can add up to at most d squared. The game ends the moment a player has no legal move left, and that player loses. We need to determine the winner when both players play optimally.

![Both players alternately push the token outward, and whoever gets stuck first loses.](../images/cf-1451d-circle-game/1786229702077-2519546.png)

*Both players alternately push the token outward, and whoever gets stuck first loses.*

| Field | Detail |
|---|---|
| Problem Summary | Two players alternately add k to either coordinate of a token starting at the origin, staying within a circle of radius d, and the player who cannot move loses. |
| Input | An integer t for the number of test cases, then t lines each containing two integers d and k. |
| Output | For each test case, print Ashish if the first player wins, or Utkarsh if the second player wins. |
| Constraints | d is up to 100000, and k is between 1 and d. |
| Requirements | Both players always play optimally, and the token must stay within distance d of the origin after every move. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Symmetric combinatorial game analyzed through a diagonal boundary. |
| Difficulty | Advanced |
| Tags | Game Theory, Math, Geometry |
| Interview Focus | Using the symmetry between the two coordinates to collapse an apparently huge state space down to a single boundary calculation. |

---

## 3. Understand the Problem

Since increasing x or increasing y are completely interchangeable moves, the game is symmetric in the two coordinates. This symmetry means optimal play tends to keep the token near the diagonal, where x and y are equal or differ by exactly one step of k. The token can keep moving diagonally, one step at a time by each player in turn, until the diagonal point that far out no longer fits inside the circle. What happens right at that boundary, whether a player can sneak one more step along a single axis, decides who eventually gets stuck first.

> **A Simple Way to Picture This**
> 
> Picture the token walking outward along a staircase that hugs the diagonal of the circle, one step at a time, alternating between players. Eventually the staircase reaches a point where stepping further would leave the circle. Whoever is forced to be at that final blocked point loses.

---

## 4. Understand with Examples

### Example: d = 2, k = 1

Ashish moves to (0, 1). Utkarsh moves to (0, 2), which is exactly on the boundary since 2 squared is 4, matching d squared. Now Ashish cannot move at all, since both (1, 2) and (0, 3) would exceed the circle. Ashish is stuck, so Utkarsh wins.

![After two moves along the diagonal-adjacent path, Ashish has no legal move left, so Utkarsh wins.](../images/cf-1451d-circle-game/1786229704187-881878189.png)

*After two moves along the diagonal-adjacent path, Ashish has no legal move left, so Utkarsh wins.*

### Example: d = 5, k = 2

Here the largest fully symmetric diagonal point is (2, 2), since 2 times 2 squared is 8, which fits within 5 squared, which is 25, but going one step further to (4, 4) would not fit. From (2, 2), a player can still break symmetry by moving to (4, 2), since 4 squared plus 2 squared is 20, which fits within 25. That move leaves the opponent stuck, so whichever player reaches that break first wins, and in this case that player is Ashish.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The game is symmetric between x and y, so we can reason about play staying near the diagonal without losing any generality.  
>   
> Observation 2: Find the largest integer m such that the diagonal point at distance m times k on both axes still fits inside the circle, this is the furthest point reachable while keeping the coordinates equal.  
>   
> Observation 3: From that diagonal point, check whether either player can still break symmetry by moving one axis one more step, to the point (m plus 1 times k, m times k).  
>   
> Observation 4: If that break is possible, the player who makes it wins, since the resulting point turns out to always be a dead end for the opponent. If it is not possible, the player forced to be at the diagonal point itself loses instead.

![Symmetry lets us reduce the whole game down to a single diagonal boundary and one break-symmetry check.](../images/cf-1451d-circle-game/1786229705836-928449923.png)

*Symmetry lets us reduce the whole game down to a single diagonal boundary and one break-symmetry check.*

![The largest diagonal point that still fits inside the circle anchors the entire analysis.](../images/cf-1451d-circle-game/1786229707571-727798156.png)

*The largest diagonal point that still fits inside the circle anchors the entire analysis.*

This means the whole problem reduces to computing one integer m and checking a single inequality afterward.

---

## 6. Brute Force Solution

A much slower way to think about this is to explore every reachable state directly with recursion, determining for each one whether the player about to move there can force a win, using classic game theory backtracking.

### Step by step algorithm

- Starting from the current state, try every legal move, increasing x by k or increasing y by k, as long as the result still fits inside the circle.
- The current player wins if at least one resulting state is a loss for the opponent.
- If no legal move exists, the current player loses.
- Memoize results so repeated states are not recomputed.

![Recursively exploring every reachable state works correctly but does not scale to larger circles.](../images/cf-1451d-circle-game/1786229709255-735217538.png)

*Recursively exploring every reachable state works correctly but does not scale to larger circles.*

**python**

```python
import sys
sys.setrecursionlimit(10000)


def solve_small(d, k):
    d2 = d * d
    memo = {}

    def can_win(x, y):
        # returns True if the player about to move at (x, y) wins
        if (x, y) in memo:
            return memo[(x, y)]
        moves = []
        if (x + k) ** 2 + y ** 2 <= d2:
            moves.append((x + k, y))
        if x ** 2 + (y + k) ** 2 <= d2:
            moves.append((x, y + k))
        if not moves:
            result = False  # no moves left, current player loses
        else:
            result = any(not can_win(nx, ny) for nx, ny in moves)
        memo[(x, y)] = result
        return result

    return "Ashish" if can_win(0, 0) else "Utkarsh"


def main():
    t = int(input())
    out = []
    for _ in range(t):
        d, k = map(int, input().split())
        out.append(solve_small(d, k))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Exploring every reachable state with recursion only works for small
// d and k, since the number of reachable states grows quickly.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively explore every reachable
        // (x, y) state and determine win or loss for each one. See the
        // optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Exploring every reachable state with recursion only works for small
// d and k, since the number of reachable states grows quickly.
int main() {
    // A real brute force would recursively explore every reachable
    // (x, y) state and determine win or loss for each one. See the
    // optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Exploring every reachable state directly matches the rules of the game exactly, making correctness straightforward to verify.
- The number of reachable states grows roughly with the square of d divided by k, which becomes far too large once d reaches into the tens of thousands.
- This approach is only practical for small circles, used here purely to confirm the pattern that the optimized solution relies on.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every reachable state and determines win or loss through complete game tree analysis.

> **Time and Space Complexity**
> 
> Time and Space: O((d divided by k) squared), since the number of reachable states scales with the square of how many steps fit along each axis.

With d up to 100000 and k as small as 1, the number of reachable states can reach into the billions, making this approach completely impractical at scale.

---

## 8. Optimize the Solution

Using the symmetry of the game, we can skip exploring the full state space and instead directly compute the furthest diagonal point that fits inside the circle, then check a single condition about breaking symmetry from there.

- Compute m, the largest integer such that the diagonal point at m times k on both axes fits within distance d of the origin.
- Check whether the point one step further along a single axis, at (m plus 1 times k, m times k), still fits within distance d.
- If it fits, the player who reaches the diagonal point first can break symmetry and win, which turns out to always be Ashish.
- If it does not fit, neither player can escape the diagonal point, and the player forced to be there loses, which turns out to always be Ashish, making Utkarsh the winner.

---

## 9. Optimized Solution

### Dry run for d = 2, k = 1

The largest diagonal point fitting inside the circle is m equals 1, since 2 times 1 squared is 2, which fits within d squared of 4, but m equals 2 would need 2 times 4, which is 8, too large. Checking the break point at (2, 1), 2 squared plus 1 squared is 5, which exceeds 4, so breaking symmetry is not possible. This means Utkarsh wins, matching the expected output.

### Why This Works

Because the game is fully symmetric between the two coordinates, any optimal strategy can be assumed to stay as close to the diagonal as possible. The furthest reachable diagonal point is a fixed boundary determined entirely by d and k, and whether either player can break past it with one more single axis step decides the entire outcome, since that broken state always turns out to leave the opponent with no further moves.

![A single diagonal boundary calculation and one break check together decide the entire game's outcome.](../images/cf-1451d-circle-game/1786229711035-66481317.png)

*A single diagonal boundary calculation and one break check together decide the entire game's outcome.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    for _ in range(t):
        d = int(data[idx]); k = int(data[idx + 1]); idx += 2
        d2 = d * d

        # find the largest m such that the diagonal point (m*k, m*k) fits
        m = int((d / (k * (2 ** 0.5))))
        while 2 * ((m + 1) * k) ** 2 <= d2:
            m += 1
        while m > 0 and 2 * (m * k) ** 2 > d2:
            m -= 1

        # check if breaking symmetry to (m+1)*k, m*k is possible
        if ((m + 1) * k) ** 2 + (m * k) ** 2 <= d2:
            out.append("Ashish")
        else:
            out.append("Utkarsh")

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            long d = sc.nextLong();
            long k = sc.nextLong();
            long d2 = d * d;

            long m = (long) (d / (k * Math.sqrt(2)));
            while (2 * ((m + 1) * k) * ((m + 1) * k) <= d2) m++;
            while (m > 0 && 2 * (m * k) * (m * k) > d2) m--;

            long breakSymX = (m + 1) * k;
            long breakSymY = m * k;
            if (breakSymX * breakSymX + breakSymY * breakSymY <= d2) {
                sb.append("Ashish\n");
            } else {
                sb.append("Utkarsh\n");
            }
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        long long d, k;
        cin >> d >> k;
        long long d2 = d * d;

        long long m = (long long)(d / (k * sqrt(2.0)));
        while (2 * ((m + 1) * k) * ((m + 1) * k) <= d2) m++;
        while (m > 0 && 2 * (m * k) * (m * k) > d2) m--;

        long long bx = (m + 1) * k;
        long long by = m * k;
        if (bx * bx + by * by <= d2) {
            out += "Ashish\n";
        } else {
            out += "Utkarsh\n";
        }
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already answers each test case using only a small constant number of arithmetic operations and comparisons, so there is no meaningful algorithmic work left to remove. Computing the diagonal boundary directly, rather than growing it one step at a time, keeps every test case at constant time regardless of how large d and k are.

> **Why There Is Nothing Left to Improve**
> 
> Since the entire game outcome reduces to checking one boundary point and one break condition, there is no smaller unit of work possible while still answering the question correctly.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explore every state) | O((d divided by k) squared) | O((d divided by k) squared) | Only feasible for small circles, cannot handle d up to 100000. |
| Optimized (diagonal boundary and break check) | O(1) per test case | O(1) extra | The expected answer, using symmetry to collapse the game to one calculation. |

---

## 12. Key Takeaways

The core idea is recognizing that a fully symmetric two player game can be analyzed by tracking just one diagonal boundary, rather than the entire reachable state space.

### Common Mistakes

- Assuming the largest diagonal point m is always exactly floor of d over k, without accounting for the extra factor of the square root of two that the diagonal distance introduces.
- Forgetting to double check the computed m using integer arithmetic, since floating point square root calculations can be off by one due to rounding.
- Misreading which player wins when the break condition succeeds versus fails, since both outcomes are easy to swap by mistake.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equal to d | Only one or two steps are possible at all, and the outcome depends on whether even a single diagonal step fits. |
| k very small compared to d | The diagonal boundary m becomes large, but the same constant time calculation still applies directly. |
| d and k chosen so the diagonal point lands exactly on the boundary | The break check still correctly determines whether one more single axis step is possible. |
| Large values of d and k near the given limits | The formula remains O(1) per test case, with no performance concerns at the upper limits. |

### Interview Tips

This problem strongly rewards recognizing symmetry between two interchangeable choices before attempting any brute force search. Explaining why optimal play naturally stays near the diagonal, and how that collapses the entire analysis to one boundary point, shows strong game theory intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid exploring the whole state space, think about whether the two move choices are interchangeable, and whether that symmetry can be exploited.  
> If they say what if the two axes had different step sizes, think about how the diagonal reasoning would need to change, since the symmetry argument depends on both axes moving by the same amount.  
> If they say how would you verify this formula, think about writing a small brute force game tree search and comparing its output against the formula across many small cases.

### Interview Follow up Questions

- How would the solution change if the two axes used different step sizes instead of the same k?
- Can you prove that optimal play always stays near the diagonal in a fully symmetric game like this one?
- How would you adapt this reasoning if there were three coordinates instead of two?

### Pattern Connections

- Any two player game where the available moves are symmetric between multiple equivalent choices, allowing the state space to be collapsed along that symmetry.
- Boundary based game theory problems, where the entire outcome hinges on reaching or failing to reach a single critical frontier point.
- Geometry driven combinatorial games, where a distance constraint defines the playable region and its boundary decides the winner.

> **Complexity Summary**
> 
> The optimized method answers each test case in O(1) time using direct arithmetic, with O(1) extra space beyond a handful of variables.

---

## 13. Final Summary

- Pattern: symmetric combinatorial game reduced to a single diagonal boundary calculation.
- Core Idea: optimal play stays near the diagonal, so the entire game outcome depends on the furthest diagonal point that fits inside the circle and whether a break past it is possible.
- Time: O(1) per test case for the optimized method. O((d divided by k) squared) for the brute force method.
- Space: O(1) extra for the optimized method, O((d divided by k) squared) for the brute force method.
- Most Important Observation: symmetry between the two coordinates collapses a huge state space down to one boundary point and one comparison.
- Interview Difficulty: advanced, a strong example of using symmetry to avoid exploring an entire game tree.
- One line memory trick: walk the diagonal as far as it fits, then check if one more single step sneaks past the edge.

---

# Practice in the code editor

## Problem

Utkarsh is forced to play yet another one of Ashish's games. The game progresses turn by turn and, as usual, Ashish moves first.

Consider the 2D plane. A token is initially at (0, 0). In one move a player must increase either the x coordinate or the y coordinate of the token by exactly k. While doing so, the player must keep the token within Euclidean distance d of (0, 0). In other words, if after a move the token is at (p, q), then p^2 + q^2 <= d^2 must hold.

The game ends when the player whose turn it is cannot make a move; that player loses. It can be shown that the game always ends after a finite number of moves. If both players play optimally, determine who wins.

Notes:
- A move changes exactly one coordinate, by exactly k (never by less, never by more).
- Coordinates never decrease.
- A point exactly on the circle (p^2 + q^2 = d^2) is allowed.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains two integers d and k.

Output format: For each test case print Ashish if Ashish wins, otherwise print Utkarsh, each on its own line.

## Examples

**Example 1**

```
Input:  t = 5, cases (d, k) = (2, 1), (5, 2), (10, 3), (25, 4), (15441, 33)
Output: Utkarsh
Ashish
Utkarsh
Utkarsh
Ashish
```

In the first case d = 2 and k = 1. Whatever Ashish does first, to (1, 0) or (0, 1), Utkarsh moves to (1, 1), which is allowed since 1 + 1  4, so Ashish cannot move and Utkarsh wins. The other four cases are decided the same way with optimal play.
**Example 2**

```
Input:  t = 1, d = 1, k = 1
Output: Ashish
```

Ashish moves to (1, 0) or (0, 1). Any further move reaches a point with squared distance 2 or 4, both larger than 1, so Utkarsh cannot move and Ashish wins.
**Example 3**

```
Input:  t = 1, d = 100000, k = 1
Output: Ashish
```

Both players can keep the token near the diagonal for a long time. Optimal play ends with Utkarsh unable to move, so Ashish wins.

## Constraints

- `1 <= t <= 100`
- `1 <= d <= 10^5`
- `1 <= k <= d`

## Hints

<details><summary>Hint 1</summary>

The game is symmetric between x and y, so optimal play stays near the diagonal.

</details>

<details><summary>Hint 2</summary>

Find the largest m such that the diagonal point (m*k, m*k) fits within distance d of the origin.

</details>

<details><summary>Hint 3</summary>

Check whether the point ((m+1)*k, m*k) also fits. If it does, Ashish wins, otherwise Utkarsh wins.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // Find m, the largest diagonal step that fits, then check the break-symmetry point.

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

        // Write your solution here.
        // Find m, the largest diagonal step that fits, then check the break-symmetry point.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1

    # Write your solution here.
    # Find m, the largest diagonal step that fits, then check the break-symmetry point.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Find m, the largest diagonal step that fits, then check the break-symmetry point.

```

## Sample test cases

**Test 1**

Input:

```
5
2 1
5 2
10 3
25 4
15441 33
```

Expected output:

```
Utkarsh
Ashish
Utkarsh
Utkarsh
Ashish
```

