# Antenna Coverage (DP)

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: dynamic-programming, greedy, array · Category: Dynamic Programming

> Find the minimum cost to extend antenna scopes so every position from 1 to m is covered, using a suffix dynamic programming table that unifies free coverage and paid leftward extensions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1253e-antenna-coverage  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1253e-antenna-coverage

## Problem Statement

There are n antennas on a street, where antenna i sits at position x_i and initially covers every integer position in the interval from x_i minus s_i to x_i plus s_i. The scope s_i of any antenna can be increased by 1, at a cost of 1 coin per increase, and this expands its covered interval symmetrically on both sides. Find the minimum total number of coins needed so that every integer position from 1 to m is covered by at least 1 antenna.

![Every antenna covers a symmetric interval around its position, and increasing its scope by 1 coin expands that interval by 1 position on both sides simultaneously.](../images/cf-1253e-antenna-coverage/1786450657770-685865892.png)

*Every antenna covers a symmetric interval around its position, and increasing its scope by 1 coin expands that interval by 1 position on both sides simultaneously.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total cost of scope increases so every position from 1 to m is covered by at least 1 antenna. |
| Input | The number of antennas n and the target length m, followed by each antenna's position and initial scope. |
| Output | The minimum total number of coins needed. |
| Constraints | 1 <= n <= 80, n <= m <= 10^5, 1 <= x_i <= m, 0 <= s_i <= m, all antenna positions are distinct. |
| Requirements | Every integer position from 1 to m must end up covered by at least 1 antenna's, possibly extended, interval. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Suffix dynamic programming over coverage positions, recognizing that the minimum cost to cover everything from some position onward can be built from the minimum cost of covering everything from a later position onward. |
| Difficulty | Intermediate |
| Tags | Dynamic Programming, Greedy, Array |
| Interview Focus | Defining a suffix based dp state that naturally captures both free coverage and paid extensions in a single backward pass over the target range. |

---

## Understand the Problem

Define dp of x as the minimum total cost needed to guarantee every position from x plus 1 through m is covered, so the final answer is simply dp of 0. Since dp of m is trivially 0, nothing left to cover, the table can be filled by working backward from m down to 0, and at each position, either position x plus 1 is already covered for free by some antenna's untouched natural range, or the nearest useful antenna must be extended just far enough to reach it.

> **A Simple Way to Picture This**
> 
> Picture standing at position x plus 1 and asking 2 questions in order, does some antenna already reach me for free, and if not, what is the cheapest way to stretch some antenna's reach exactly to where I am standing.

---

## Understand with Examples

### Example: n = 1, m = 1, antenna at position 1 with scope 1

The single antenna already covers positions 0 through 2, comfortably including position 1, so dp of 0 simply inherits from the free coverage case with no extra cost, giving a final answer of 0.

![Working backward from position m, each position either falls inside an antenna's already free range, or needs 1 antenna extended to reach it exactly.](../images/cf-1253e-antenna-coverage/1786450659766-209074182.png)

*Working backward from position m, each position either falls inside an antenna's already free range, or needs 1 antenna extended to reach it exactly.*

### Example: n = 2, m = 50, antennas at position 20 with scope 0 and position 3 with scope 1

Neither antenna naturally reaches anywhere near position 50, so working backward from x = 49 down through the positions past antenna 20's natural range, the dp table keeps falling back on the small per position default cost until it reaches a point where extending antenna 20 leftward by the right amount becomes the cheapest option, ultimately landing on a total cost of 30 once the extension is large enough to reach position 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: dp of x, the cost to cover positions x plus 1 through m, can always fall back on dp of x plus 1 with 1 extra coin as a safe default, since covering 1 more position can never cost more than covering 1 fewer position plus 1.  
>   
> Observation 2: if position x plus 1 already lies within some antenna's untouched natural interval, dp of x can simply equal dp of x plus 1 with 0 extra cost, since that antenna already reaches all the way to the end of its natural interval for free.  
>   
> Observation 3: if position x plus 1 lies before some antenna's natural left edge, extending that antenna just enough for its left edge to reach exactly x plus 1 also pushes its right edge further out for free, letting the recursion jump straight to dp of that new, further right edge.  
>   
> Observation 4: checking every antenna against every position and taking the minimum across all these options, backward from m to 0, correctly fills in the entire dp table in a single pass.

![Each dp state considers every antenna once, either as a free pass through its natural range or as a specific leftward extension reaching exactly the current position.](../images/cf-1253e-antenna-coverage/1786450661381-518315697.png)

*Each dp state considers every antenna once, either as a free pass through its natural range or as a specific leftward extension reaching exactly the current position.*

This turns the problem into a single backward pass filling a 1-dimensional dp table indexed by position, using every antenna's natural and extended reach.

---

## Brute Force Solution

A brute force approach might try every possible combination of scope increases across all n antennas directly, checking each complete combination for whether it results in every position from 1 to m being covered.

### Step by step algorithm

- For each antenna, consider every possible amount its scope could be increased by.
- Combine 1 chosen extension amount per antenna into a complete candidate solution.
- For each candidate combination, check whether every position from 1 to m ends up covered.
- Track the minimum total cost across every valid candidate combination found.
- Return the overall minimum total cost found.

![Trying every possible combination of extension amounts across all antennas creates a search space that grows exponentially with the number of antennas.](../images/cf-1253e-antenna-coverage/1786450663069-763641245.png)

*Trying every possible combination of extension amounts across all antennas creates a search space that grows exponentially with the number of antennas.*

**python**

```python
def brute_force(n, m, ants):
    # Try every possible combination of scope extensions
    # across all antennas, checking each for full coverage.
    # Omitted here for brevity, since the number of possible
    # combinations grows exponentially with the antenna count.
    pass
```

**java**

```java
static int bruteForce(int n, int m, int[][] ants) {
    // Try every possible combination of scope extensions
    // across all antennas, checking each for full coverage.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(int n, int m, vector<pair<int,int>>& ants) {
    // Try every possible combination of scope extensions
    // across all antennas, checking each for full coverage.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return -1;
}
```

### Why the code is written this way

- Every possible extension amount per antenna is considered, matching the problem's exact allowed actions.
- Each complete combination is validated directly against the full coverage requirement.
- This approach could work in principle on tiny inputs, but the exponential number of possible combinations makes it completely infeasible once the antenna count grows.

---

## Analyze the Brute Force

Since each of the n antennas could be extended by any amount up to roughly m, the number of possible combinations grows exponentially with n, becoming completely infeasible almost immediately, especially since a suffix based dp table built backward from position m captures every meaningful choice in a single linear pass.

> **Time and Space Complexity**
> 
> Time: exponential in the number of antennas, infeasible beyond very small inputs.  
> Space: proportional to the number of antennas, for storing each candidate combination.

This motivates defining a suffix dp state directly over target positions, filled backward using every antenna's natural and extended reach.

---

## Optimize the Solution

Define dp of x as the minimum cost to cover positions x plus 1 through m, with dp of m equal to 0. Working from x equal to m minus 1 down to 0, default dp of x to dp of x plus 1 plus 1, then for every antenna, check whether position x plus 1 already lies in its natural range, giving a free transition, or whether it lies before the antenna's natural left edge, giving an extension transition that jumps to the antenna's correspondingly extended right edge.

![A single backward pass through positions m down to 0, checking every antenna's free and extension transitions, fills the entire dp table.](../images/cf-1253e-antenna-coverage/1786450664668-324232357.png)

*A single backward pass through positions m down to 0, checking every antenna's free and extension transitions, fills the entire dp table.*

- Read the antenna positions and initial scopes, and the target length m.
- Compute each antenna's natural left and right edge from its position and scope.
- Initialize dp of m to 0.
- For x from m minus 1 down to 0, default dp of x to dp of x plus 1 plus 1.
- For each antenna, if x plus 1 already lies in its natural range, set dp of x to dp of x plus 1 and stop checking further antennas for this position.
- Otherwise, if x is before the antenna's natural left edge, compute the extension needed to reach x plus 1 exactly, and update dp of x using the antenna's correspondingly extended right edge.
- Output dp of 0 as the final answer.

---

## Optimized Solution

### Dry run for n = 2, m = 50, antennas at position 20 scope 0, position 3 scope 1

Antenna 1 has natural range exactly the single point 20, and antenna 2 has natural range 2 through 4. Working backward from x = 49, neither antenna's natural range reaches this far, so the default cost accumulates 1 coin per position until eventually, extending antenna 1 leftward by 30 makes its natural left edge reach position 1 exactly, jumping straight to dp of 50, which is 0, giving a total cost of exactly 30 for dp of 0, matching the expected answer.

### Why This Works

Since dp of x represents the true minimum cost to cover positions x plus 1 through m, and every possible way to cover position x plus 1 is either through some antenna's untouched natural range or through extending some antenna's left edge to reach exactly that position, checking every antenna against these 2 possibilities at every position guarantees the recursion considers every meaningful choice. Extending an antenna's left edge to exactly x plus 1 automatically pushes its right edge outward by the same amount for free, so jumping to dp of that new right edge correctly credits this bonus coverage without any extra cost, and taking the minimum across every antenna at every position guarantees the dp table converges to the true optimum.

### Code walkthrough

**python**

```python
def solve(n, m, ants):
    l = [0] * (n + 1)
    r = [0] * (n + 1)
    for idx, (x, s) in enumerate(ants, start=1):
        l[idx] = x - s
        r[idx] = x + s

    dp = [0] * (m + 1)
    dp[m] = 0
    for x in range(m - 1, -1, -1):
        dp[x] = m - x
        for i in range(n + 1):
            if x < l[i]:
                d = l[i] - (x + 1)
                candidate = d + dp[min(m, r[i] + d)]
                if candidate < dp[x]:
                    dp[x] = candidate
            elif l[i] <= x + 1 <= r[i]:
                dp[x] = dp[x + 1]
                break

    return dp[0]
```

**java**

```java
static int solve(int n, int m, int[][] ants) {
    int[] l = new int[n + 1];
    int[] r = new int[n + 1];
    for (int idx = 1; idx <= n; idx++) {
        l[idx] = ants[idx - 1][0] - ants[idx - 1][1];
        r[idx] = ants[idx - 1][0] + ants[idx - 1][1];
    }

    int[] dp = new int[m + 1];
    dp[m] = 0;
    for (int x = m - 1; x >= 0; x--) {
        dp[x] = m - x;
        for (int i = 0; i <= n; i++) {
            if (x < l[i]) {
                int d = l[i] - (x + 1);
                int candidate = d + dp[Math.min(m, r[i] + d)];
                if (candidate < dp[x]) dp[x] = candidate;
            } else if (l[i] <= x + 1 && x + 1 <= r[i]) {
                dp[x] = dp[x + 1];
                break;
            }
        }
    }
    return dp[0];
}
```

**cpp**

```cpp
int solve(int n, int m, vector<pair<int,int>>& ants) {
    vector<int> l(n + 1, 0), r(n + 1, 0);
    for (int idx = 1; idx <= n; idx++) {
        l[idx] = ants[idx - 1].first - ants[idx - 1].second;
        r[idx] = ants[idx - 1].first + ants[idx - 1].second;
    }

    vector<int> dp(m + 1);
    dp[m] = 0;
    for (int x = m - 1; x >= 0; x--) {
        dp[x] = m - x;
        for (int i = 0; i <= n; i++) {
            if (x < l[i]) {
                int d = l[i] - (x + 1);
                int candidate = d + dp[min(m, r[i] + d)];
                dp[x] = min(dp[x], candidate);
            } else if (l[i] <= x + 1 && x + 1 <= r[i]) {
                dp[x] = dp[x + 1];
                break;
            }
        }
    }
    return dp[0];
}
```

---

## Further Optimization (If Possible)

Since the dp table has exactly m plus 1 states, each checked against all n antennas in constant time per antenna, this approach already runs in O of n times m time, which comfortably fits the given constraints, leaving no meaningful further optimization necessary.

> **Why There Is Only One Real Rule Here**
> 
> Every position from 0 to m must be considered at least once to guarantee the true minimum is found, so the table size itself sets the lower bound on work needed.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every combination of extensions) | Exponential in the number of antennas | Proportional to the antenna count | Completely infeasible beyond tiny inputs. |
| Suffix dp over coverage positions | O(n * m) | O(m), for the dp table | The expected and correct approach, capturing every free and extension transition directly. |

---

## Key Takeaways

The core idea is that defining a suffix based dp state, the cost to cover everything from some position onward, lets both free coverage and paid extensions be captured naturally through 2 simple transition types checked once per antenna per position.

### Common Mistakes

- Forgetting the safe default transition, dp of x plus 1 plus 1, which guarantees the table always has some valid fallback value.
- Checking whether x itself, rather than x plus 1, falls within an antenna's natural range, causing an off by 1 error in the free transition.
- Forgetting to break out of the antenna loop once a free transition is found, though this is only a performance concern, not a correctness one.
- Miscomputing the extension amount, using l[i] minus x instead of l[i] minus x plus 1, which misaligns the antenna's new left edge.

### Edge Cases

| Case | Detail |
|---|---|
| A single antenna already covering the entire range | Correctly handled, since the free transition immediately propagates dp of 0 down to 0 extra cost. |
| Antennas whose natural ranges do not overlap or reach each other at all | Correctly handled, since the extension transitions correctly bridge the gaps between them. |
| An antenna positioned exactly at position 1 or position m | Correctly handled, since the natural range boundaries are computed directly from its given position and scope. |
| Every antenna starting with scope 0 | Correctly handled, since each antenna's natural range then collapses to a single point, still processed correctly by both transition types. |

### Interview Tips

This problem rewards recognizing that a suffix based dp state can elegantly unify 2 seemingly different situations, free coverage and paid extension, into the same backward recurrence. Clearly explaining why extending an antenna's left edge to a specific position also yields free bonus coverage on its right side demonstrates strong dynamic programming intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if antennas could also have their scope decreased, think about how that would change which natural ranges are even valid starting points.  
>   
> If they say what if each antenna had a different cost per unit of extension, think about how the extension transition's added cost would simply need to scale by that antenna's own rate.  
>   
> If they say can you solve this with a different DP direction, think about defining a prefix based dp state instead, covering positions 1 through x, and see whether the transitions become more or less natural.

### Interview Follow up Questions

- How would this dp change if antennas could have their scope decreased as well as increased?
- How would you adapt this approach if each antenna had its own distinct cost per unit of scope increase?
- What would change if you needed to report which specific antennas were extended, not just the total cost?
- How would a prefix based dp state, covering positions 1 through x instead of x plus 1 through m, compare to this suffix based formulation?

### Pattern Connections

- Suffix dynamic programming over positions, a recurring technique whenever a problem naturally decomposes into what must still be covered from some point onward.
- Combining free and paid transitions in 1 recurrence, a widely useful idea whenever some choices cost nothing while others require a computed extra cost.
- Bonus coverage from symmetric extension, a common theme whenever stretching a resource in 1 direction to meet a requirement also extends it usefully in the opposite direction for free.

> **Complexity Summary**
> 
> The suffix dp over coverage positions approach runs in O(n * m) time, using O(m) space for the dp table.

---

## Final Summary

- Pattern: suffix dynamic programming over coverage positions, combining free and extension transitions.
- Core Idea: dp of x, the cost to cover x plus 1 through m, is built from either a free pass through some antenna's natural range, or a specific leftward extension of the nearest useful antenna.
- Time: O(n * m), from checking every antenna against every position in the backward pass.
- Space: O(m), for the 1-dimensional dp table over positions.
- Most Important Observation: extending an antenna's left edge to exactly the needed position always yields symmetric bonus coverage on its right side for free.
- Interview Difficulty: intermediate, a clean example of unifying free and paid transitions within a single suffix dp recurrence.
- One line memory trick: dp of x falls back on dp of x plus 1 plus 1, unless some antenna offers it for free or via a precise leftward stretch.

---

# Practice in the code editor

## Problem

The mayor of the Central Town wants to modernize Central Street, represented in this problem by the Ox axis.

On this street there are n antennas, numbered from 1 to n. The i-th antenna lies at position x_i and has an initial scope s_i: it covers all integer positions inside the interval [x_i - s_i, x_i + s_i].

It is possible to increment the scope of any antenna by 1, and this operation costs 1 coin. You can apply this operation as many times as you want, including several times to the same antenna.

To modernize the street, every integer position from 1 to m inclusive must be covered by at least one antenna. It is allowed to cover positions outside [1, m] as well, even though that is not required.

What is the minimum number of coins needed to achieve this?

Input format: the first line contains two integers n and m, the number of antennas and the length of the street that must be covered. Each of the next n lines contains two integers x_i and s_i, the position and the initial scope of the i-th antenna. All positions x_i are distinct.

Output format: print a single integer, the minimum number of coins needed to cover every integer position from 1 to m.

## Examples

**Example 1**

```
Input:  m = 595, antennas = [[43,2],[300,4],[554,10]]
Output: 281
```

Increase the first scope by 40 to 42, so it covers [1, 85]. Increase the second scope by 210 to 214, so it covers [86, 514]. Increase the third scope by 31 to 41, so it covers [513, 595]. Every position from 1 to 595 is now covered and the cost is 40 + 210 + 31 = 281, which is the minimum.
**Example 2**

```
Input:  m = 50, antennas = [[20,0],[3,1]]
Output: 30
```

Increasing the scope of the antenna at position 20 by 30 makes it cover [-10, 50], which contains all of [1, 50]. Any plan that also extends the antenna at position 3 still needs the antenna at 20 to reach position 50, so it costs more.
**Example 3**

```
Input:  m = 1, antennas = [[1,1]]
Output: 0
```

The antenna already covers [0, 2], which contains position 1, so nothing has to be paid.

## Constraints

- `1 <= n <= 80`
- `n <= m <= 100000`
- `1 <= x_i <= m`
- `0 <= s_i <= m`
- `All x_i are distinct`

## Hints

<details><summary>Hint 1</summary>

Define dp[x] as the minimum cost to cover positions x+1 through m, with dp[m] = 0.

</details>

<details><summary>Hint 2</summary>

Fill the table backward from x = m-1 down to 0.

</details>

<details><summary>Hint 3</summary>

At each x, check every antenna for a free pass (x+1 already in its natural range) or a leftward extension reaching exactly x+1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<pair<int,int>> ants(n);
    for (auto &[x, s] : ants) cin >> x >> s;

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
        int n = sc.nextInt();
        int m = sc.nextInt();
        int[][] ants = new int[n][2];
        for (int i = 0; i < n; i++) {
            ants[i][0] = sc.nextInt();
            ants[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    ants = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const ants = [];
for (let i = 0; i < n; i++) {
  ants.push(lines[1 + i].split(' ').map(Number));
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 595
43 2
300 4
554 10
```

Expected output:

```
281
```
**Test 2**

Input:

```
1 1
1 1
```

Expected output:

```
0
```
**Test 3**

Input:

```
2 50
20 0
3 1
```

Expected output:

```
30
```
**Test 4**

Input:

```
5 240
13 0
50 25
60 5
155 70
165 70
```

Expected output:

```
26
```

