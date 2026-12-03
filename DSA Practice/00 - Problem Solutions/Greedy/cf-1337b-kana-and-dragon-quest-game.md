# Kana and Dragon Quest game

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, math, simulation · Category: Greedy

> Determine whether a dragon's hit point can be reduced to zero or below using a limited number of halving and flat subtraction spells, using a greedy ordering that prioritizes halving while genuinely beneficial.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1337b-kana-and-dragon-quest-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1337b-kana-and-dragon-quest-game

## Problem Statement

A dragon starts with a given hit point value. 2 kinds of spells can be cast to reduce it. The 1st spell, cast at most a given number of times, replaces the current hit point with half of it, rounded down, plus 10. The 2nd spell, cast at most a separate given number of times, simply reduces the current hit point by exactly 10. Spells can be cast in any order and not every allowed cast needs to be used. Determine whether the dragon's hit point can be brought down to 0 or below.

![Choosing how many times to cast each of the 2 available spells, and in what order, to bring the dragon's hit point down to 0 or below.](../images/cf-1337b-kana-and-dragon-quest-game/1786358801193-442358468.png)

*Choosing how many times to cast each of the 2 available spells, and in what order, to bring the dragon's hit point down to 0 or below.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a dragon's hit point can be reduced to 0 or below using a limited number of 2 different types of spells. |
| Input | The dragon's initial hit point and the maximum number of times each of the 2 spells can be cast. |
| Output | Whether it is possible to defeat the dragon, for every test case. |
| Constraints | The initial hit point and the spell usage limits stay small enough for a direct greedy simulation. |
| Requirements | Spells can be cast in any order, and not every allowed cast must actually be used. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy ordering, always casting the halving spell first while it remains genuinely beneficial, since it only helps reduce a large hit point and becomes counterproductive once the hit point drops low enough. |
| Difficulty | Beginner |
| Tags | Greedy, Math, Simulation |
| Interview Focus | Recognizing that the halving spell should always be prioritized first, but only while the current hit point remains large enough for it to actually help, since applying it once the hit point becomes too low can actually increase or fail to meaningfully reduce it further. |

---

## Understand the Problem

The halving spell is most effective when the current hit point is large, since cutting a large value roughly in half provides a substantial reduction. Once the hit point drops to 20 or below, applying the halving spell no longer helps, since half of 20 plus 10 equals exactly 20, and any value below 20 would actually increase or stay the same under this spell. This means the halving spell should always be used first, for as long as it remains genuinely beneficial, before switching entirely to the flat subtraction spell for the remaining reduction.

> **A Simple Way to Picture This**
> 
> Picture using the halving spell as long as it keeps meaningfully shrinking a large hit point, then switching over entirely to simple flat subtraction once halving stops being worth it.

---

## Understand with Examples

### Example: initial hit point 100, with 3 halving casts and 4 flat subtraction casts available

Applying the halving spell repeatedly while it remains beneficial: 100 becomes 60, then 60 becomes 40, then 40 becomes 30, using all 3 available halving casts. Applying all 4 remaining flat subtraction casts, each reducing by 10, brings 30 down to negative 10, which is at or below 0, confirming the dragon can be defeated.

![Applying the halving spell first while beneficial, then applying every remaining flat subtraction cast, correctly determines whether the dragon can be defeated.](../images/cf-1337b-kana-and-dragon-quest-game/1786358804693-572448566.png)

*Applying the halving spell first while beneficial, then applying every remaining flat subtraction cast, correctly determines whether the dragon can be defeated.*

### Example: initial hit point 30, with 27 halving casts and 7 flat subtraction casts available

Applying the halving spell repeatedly: 30 becomes 25, then 25 becomes 22, then 22 becomes 21, then 21 becomes 20. At this point, the hit point of 20 is no longer above the threshold where halving helps, so the process stops early despite having many more halving casts still available. Applying all 7 flat subtraction casts brings 20 down to negative 50, confirming the dragon can be defeated.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the halving spell reduces a hit point of h down to half of h, rounded down, plus 10, which only represents genuine progress when h is large enough.  
>   
> Observation 2: once the hit point reaches 20 or below, the halving spell no longer provides any further benefit, since it would produce a result no smaller than the current value.  
>   
> Observation 3: since the halving spell is most effective on large values, it should always be applied first, for as long as it remains genuinely beneficial, before switching to flat subtraction.  
>   
> Observation 4: once halving stops being beneficial, whether due to running out of available casts or the hit point becoming too low, every remaining flat subtraction cast should simply be applied in full.  
>   
> Observation 5: checking whether the final hit point, after this greedy sequence, drops to 0 or below directly answers whether the dragon can be defeated.

![Always applying the halving spell first while genuinely beneficial, then applying every remaining flat subtraction cast, correctly determines defeat feasibility.](../images/cf-1337b-kana-and-dragon-quest-game/1786358807553-297145680.png)

*Always applying the halving spell first while genuinely beneficial, then applying every remaining flat subtraction cast, correctly determines defeat feasibility.*

This turns the problem into a direct greedy simulation, applying the halving spell only while beneficial, then applying every remaining flat subtraction cast.

---

## Brute Force Solution

A brute force approach might try every possible sequence and combination of casting the 2 spells, exploring every possible order and count of each spell used, checking whether any such sequence brings the hit point down to 0 or below.

### Step by step algorithm

- Starting from the initial hit point, recursively try casting the halving spell if any casts remain, moving to the resulting new hit point.
- Also recursively try casting the flat subtraction spell if any casts remain, moving to that resulting new hit point.
- At each step, check whether the current hit point has already dropped to 0 or below, reporting success immediately if so.
- If every possible sequence of remaining casts is exhausted without reaching 0 or below, report failure.

![Trying every possible order and combination of spell casts works but explores far more possibilities than necessary given the underlying greedy structure.](../images/cf-1337b-kana-and-dragon-quest-game/1786358810115-939259241.png)

*Trying every possible order and combination of spell casts works but explores far more possibilities than necessary given the underlying greedy structure.*

**python**

```python
def brute_force(x, n, m):
    from functools import lru_cache

    @lru_cache(maxsize=None)
    def can_win(h, remaining_n, remaining_m):
        if h <= 0:
            return True
        if remaining_n == 0 and remaining_m == 0:
            return False
        result = False
        if remaining_n > 0:
            result = result or can_win(h // 2 + 10, remaining_n - 1, remaining_m)
        if remaining_m > 0:
            result = result or can_win(h - 10, remaining_n, remaining_m - 1)
        return result

    return can_win(x, n, m)
```

**java**

```java
static boolean bruteForce(int x, int n, int m) {
    // Recursively try every possible order of casting the 2
    // spells, checking whether any sequence reaches 0 or below.
    // Omitted here for brevity, explores far more than necessary.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(int x, int n, int m) {
    // Recursively try every possible order of casting the 2
    // spells, checking whether any sequence reaches 0 or below.
    // Omitted here for brevity, explores far more than necessary.
    return false;
}
```

### Why the code is written this way

- Every possible order of casting the 2 spells is explored directly, guaranteeing the correct answer is eventually found.
- Memoizing already explored states avoids redundant repeated exploration of the same hit point and remaining cast counts.
- This approach works correctly but explores far more combinations than the underlying greedy structure actually requires.

---

## Analyze the Brute Force

Exploring every possible order and combination of spell casts, even with memoization, still requires considering a state space proportional to the number of distinct hit point values combined with both remaining cast counts, which is far more work than necessary given how predictable the optimal strategy turns out to be.

> **Time and Space Complexity**
> 
> Time: proportional to the number of distinct reachable states, from exploring both spell choices at every step.  
> Space: proportional to the same number of distinct reachable states, for memoization.

This motivates the greedy simulation, which directly determines the optimal spell ordering without needing to explore any alternative combinations.

---

## Optimize the Solution

Apply the halving spell repeatedly, but only while the current hit point remains above the threshold where it stops being beneficial, and only while casts remain available, then apply every remaining flat subtraction cast in full, and check whether the final hit point drops to 0 or below.

- Start with the given initial hit point.
- Repeatedly apply the halving spell, up to the maximum allowed number of times, but stop early as soon as the current hit point is no longer large enough for halving to help.
- Apply every remaining flat subtraction cast, reducing the current hit point by 10 for each one.
- Check whether the final resulting hit point is 0 or below, reporting success or failure accordingly.

---

## Optimized Solution

### Dry run for initial hit point 63, with 2 halving casts and 3 flat subtraction casts available

Applying the halving spell: 63 becomes 41, then 41 becomes 30, using both available halving casts. Applying all 3 flat subtraction casts, each reducing by 10, brings 30 down to exactly 0, which meets the condition of being at or below 0, confirming the dragon can be defeated, exactly matching the expected result.

### Why This Works

Since the halving spell provides its greatest benefit on large hit point values, and provides no benefit at all once the hit point drops to 20 or below, always applying it first, for as long as it remains genuinely beneficial, extracts the maximum possible reduction from the limited number of halving casts available. Once halving stops helping, every unit of remaining reduction must come from the flat subtraction spell, which always reduces by exactly 10 regardless of the current hit point, so applying every remaining flat subtraction cast in full is always correct.

![Prioritizing the halving spell while genuinely beneficial, then applying every remaining flat subtraction cast, correctly and optimally reduces the hit point.](../images/cf-1337b-kana-and-dragon-quest-game/1786358812169-787214752.png)

*Prioritizing the halving spell while genuinely beneficial, then applying every remaining flat subtraction cast, correctly and optimally reduces the hit point.*

### Code walkthrough

**python**

```python
def solve(x, n, m):
    h = x

    for _ in range(n):
        if h > 20:
            h = h // 2 + 10
        else:
            break

    h -= m * 10

    return h <= 0
```

**java**

```java
static boolean solve(int x, int n, int m) {
    long h = x;

    for (int i = 0; i < n; i++) {
        if (h > 20) {
            h = h / 2 + 10;
        } else {
            break;
        }
    }

    h -= (long) m * 10;

    return h <= 0;
}
```

**cpp**

```cpp
bool solve(int x, int n, int m) {
    long long h = x;

    for (int i = 0; i < n; i++) {
        if (h > 20) {
            h = h / 2 + 10;
        } else {
            break;
        }
    }

    h -= (long long)m * 10;

    return h <= 0;
}
```

---

## Further Optimization (If Possible)

Since the number of halving casts is already guaranteed small, and the loop naturally stops early once halving stops being beneficial, this approach already runs in a small constant number of steps per test case, with no further meaningful optimization possible.

> **Why There Is Only One Real Rule Here**
> 
> Since the halving spell's benefit strictly diminishes and eventually vanishes as the hit point shrinks, always prioritizing it first while genuinely beneficial is already the optimal and simplest possible strategy.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explore every spell order with memoization) | Proportional to the number of distinct reachable states | Proportional to the same number of distinct states | Correct but unnecessarily complex given the predictable optimal ordering. |
| Greedy halving first simulation | O(halving cast limit) per test case | O(1) additional space | The expected and correct approach, directly exploiting the diminishing benefit of the halving spell. |

---

## Key Takeaways

The core idea is that the halving spell should always be prioritized first, but only while it remains genuinely beneficial, since it provides diminishing and eventually zero benefit as the hit point shrinks, after which every remaining reduction should come from the flat subtraction spell.

### Common Mistakes

- Forgetting to stop applying the halving spell once the current hit point drops to 20 or below, where it stops being beneficial.
- Applying the flat subtraction spell before exhausting the beneficial use of the halving spell, missing out on its larger reduction on bigger values.
- Forgetting that not every allowed cast needs to be used, incorrectly forcing the full halving cast limit even when it stops helping.
- Using the wrong comparison threshold for when halving stops being beneficial, rather than correctly identifying the value 20.

### Edge Cases

| Case | Detail |
|---|---|
| An initial hit point already at or below 0 | Correctly results in success immediately without needing any spell casts. |
| No halving casts available at all | Correctly relies entirely on the flat subtraction spell to determine the outcome. |
| No flat subtraction casts available at all | Correctly relies entirely on however far the halving spell alone can reduce the hit point. |
| An initial hit point already at or below the halving benefit threshold | Correctly skips the halving spell entirely, relying only on flat subtraction. |

### Interview Tips

This problem rewards recognizing that not every available resource should necessarily be fully used, since 1 of the 2 spells here has a diminishing and eventually vanishing benefit. Clearly explaining why the halving spell should be prioritized first, but stopped once it stops helping, demonstrates careful greedy reasoning about spell ordering.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were a 3rd type of spell with its own distinct effect, think about how you would need to compare the relative benefit of all 3 spells at each step rather than assuming a fixed priority order.  
>   
> If they say what if the flat subtraction amount could vary between casts, think about how the greedy ordering argument might need to be revisited depending on how that variation is structured.  
>   
> If they say can you prove why halving should always be prioritized while beneficial, think through comparing the reduction achieved by halving first versus flat subtraction first on the same starting value, whenever halving is still beneficial.

### Interview Follow up Questions

- How would this approach need to change if a 3rd type of spell were introduced with its own distinct effect?
- How would the approach change if the flat subtraction amount could vary between individual casts?
- Can you prove why prioritizing the halving spell while it remains beneficial is always at least as good as any other ordering?
- Why does the halving spell stop being beneficial specifically once the hit point reaches 20 or below?

### Pattern Connections

- Greedy ordering based on diminishing benefit, a common technique whenever 1 available operation becomes progressively less useful as the problem state changes.
- Simulation with an early stopping condition, a broadly useful technique whenever continuing an operation past a certain point provides no further benefit.
- Comparing relative benefit to establish a priority order, a foundational skill for correctly sequencing operations in many greedy problems.

> **Complexity Summary**
> 
> The greedy halving first simulation runs in O(halving cast limit) time per test case, since the loop naturally stops once halving stops being beneficial, using O(1) additional space.

---

## Final Summary

- Pattern: greedy ordering, prioritizing the halving spell while it remains genuinely beneficial.
- Core Idea: the halving spell should always be applied first, but only while the current hit point remains above the threshold where halving still helps.
- Time: O(halving cast limit) per test case, bounded by the small guaranteed limit.
- Space: O(1) additional space beyond the running hit point value.
- Most Important Observation: the halving spell provides no benefit once the hit point drops to 20 or below.
- Interview Difficulty: beginner, a clean introduction to greedy ordering based on diminishing benefit.
- One line memory trick: halve while it still helps, then subtract 10 for every remaining cast, and check if you reached 0 or below.

---

# Practice in the code editor

## Problem

Kana is playing a game called Dragon Quest. In this game her quest is to beat a dragon.

The dragon has x hit points initially. When its hit points drop to 0 or below, it is defeated. To defeat the dragon, Kana can cast the following two types of spells:
- Void Absorption: if the dragon's current hit points are h, after this spell they become floor(h / 2) + 10, where floor(h / 2) means h divided by two, rounded down.
- Lightning Strike: this spell decreases the dragon's hit points by 10, so h becomes h - 10.

Kana can cast no more than n Void Absorptions and no more than m Lightning Strikes. She can cast the spells in any order and does not have to cast all of them.

Determine whether it is possible to defeat the dragon.

Input format: the first line contains an integer t, the number of test cases. Each of the next t lines contains three integers x, n and m: the initial hit points, the maximum number of Void Absorptions and the maximum number of Lightning Strikes.

Output format: for each test case print one line containing YES if Kana can defeat the dragon, and NO otherwise.

## Examples

**Example 1**

```
Input:  t = 7, (x, n, m) = [(100,3,4), (189,3,4), (64,2,3), (63,2,3), (30,27,7), (10,9,1), (69117,21,2)]
Output: YES
NO
NO
YES
YES
YES
YES
```

Test 1: 100 -> 60 -> 40 -> 30 with three Void Absorptions, then three Lightning Strikes give 20, 10, 0. YES. Test 2: 189 -> 104 -> 62 -> 41, and four strikes only reach 1, so NO. Test 3: 64 -> 42 -> 31, and three strikes leave 1, NO. Test 4: 63 -> 41 -> 30, and three strikes reach 0, YES. Tests 5, 6 and 7 can also be won by halving while it helps and then striking.

## Constraints

- `1 <= t <= 1000`
- `1 <= x <= 10^5`
- `0 <= n, m <= 30`

## Hints

<details><summary>Hint 1</summary>

Void Absorption only helps while h > 20; beyond that it stops reducing meaningfully.

</details>

<details><summary>Hint 2</summary>

Always apply Void Absorption first while it remains beneficial and casts remain.

</details>

<details><summary>Hint 3</summary>

Then apply all remaining Lightning Strikes and check if the result is <= 0.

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
        long long x, n, m;
        cin >> x >> n >> m;

        // Write your solution here.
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
            long x = sc.nextLong();
            long n = sc.nextLong();
            long m = sc.nextLong();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        x, n, m = map(int, input().split())

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
for (let i = 1; i <= t; i++) {
  const [x, n, m] = lines[i].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
7
100 3 4
189 3 4
64 2 3
63 2 3
30 27 7
10 9 1
69117 21 2
```

Expected output:

```
YES
NO
NO
YES
YES
YES
YES
```

