# Football Kit

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, counting, hashing · Category: Greedy

> Determine how many games each team plays in home kit versus away kit, accounting for forced kit switches when an away team's kit color clashes with the host's home kit color, using a frequency table lookup.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-432b-football-kit  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-432b-football-kit

## Problem Statement

A number of football teams participate in a tournament, each with a distinct home kit color and away kit color. Every team plays exactly 1 home game and exactly 1 away game against every other team. The home team always wears its home kit. The away team wears its away kit, unless that away kit's color happens to match the home team's home kit color, in which case the away team switches to wearing its own home kit instead to remain distinguishable. Determine, for every team, how many total games it plays wearing its home kit and how many it plays wearing its away kit.

![Every away team greedily prefers wearing its own away kit, switching to its home kit only when a color conflict with the current home team forces the switch.](../images/cf-432b-football-kit/1786357328568-910714000.png)

*Every away team greedily prefers wearing its own away kit, switching to its home kit only when a color conflict with the current home team forces the switch.*

| Field | Detail |
|---|---|
| Problem Summary | Determine, for every team, how many games are played in home kit and how many in away kit, accounting for color conflicts that force an away team to switch kits. |
| Input | The home kit color and away kit color for every team. |
| Output | For every team, the number of games played in home kit followed by the number played in away kit. |
| Constraints | The number of teams can be as large as 100000, with kit colors bounded within a similarly sized range. |
| Requirements | Every team plays exactly 1 home game and exactly 1 away game against every other team, and an away team must switch to its home kit whenever its away kit color matches the current home team's home kit color. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy substitution combined with frequency counting, recognizing that every away team defaults to its away kit unless a color conflict forces a substitution, and that the total number of such conflicts can be counted directly using a frequency table of home kit colors. |
| Difficulty | Beginner |
| Tags | Greedy, Counting, Hashing |
| Interview Focus | Recognizing that the number of times a given team must switch to its home kit while playing away equals the total number of other teams whose home kit color exactly matches that team's away kit color, directly countable using a single frequency table pass. |

---

## Understand the Problem

Every team plays a fixed number of home games, always wearing its home kit for every single one of them, regardless of any opponent. The more interesting behavior happens during away games, where a team's default choice is its own away kit, but this default is overridden into a forced home kit substitution whenever the specific opponent being visited happens to have a home kit color exactly matching this team's away kit color. Counting how many opponents share that specific color directly determines how many away games get converted into home kit games for a given team.

> **A Simple Way to Picture This**
> 
> Picture every team defaulting to its away kit for every away game, then greedily switching back to its own home kit only in the specific games where the current host's home kit color happens to clash with its own away kit color.

---

## Understand with Examples

### Example: 3 teams with kits (1,2), (2,1), and (1,3)

The 1st team has home kit 1 and away kit 2. Among the other 2 teams, exactly 1 of them, the 2nd team, has a home kit color of 2, matching the 1st team's away kit color. This means the 1st team must switch to its home kit for exactly 1 of its 2 away games. Combined with its 2 home games, always in home kit, the 1st team plays 3 games in home kit and 1 game in away kit.

![Counting how many other teams share a home kit color equal to a given team's away kit color directly determines how many away games get converted into home kit games.](../images/cf-432b-football-kit/1786357334926-472198187.png)

*Counting how many other teams share a home kit color equal to a given team's away kit color directly determines how many away games get converted into home kit games.*

### Example: the 2nd team among the same 3 teams

The 2nd team has home kit 2 and away kit 1. Among the other 2 teams, both of them, the 1st and 3rd teams, have a home kit color of 1, matching the 2nd team's away kit color. This means the 2nd team must switch to its home kit for both of its 2 away games, resulting in all 4 of its total games, 2 home and 2 converted away games, being played in home kit, and 0 games in away kit.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every team always wears its home kit for every 1 of its home games, contributing a fixed baseline count directly determined by the total number of other teams.  
>   
> Observation 2: for away games, a team defaults to its away kit unless the specific host team's home kit color exactly matches its own away kit color.  
>   
> Observation 3: the total number of away games converted into home kit games for a given team equals the count of other teams whose home kit color matches that specific team's away kit color.  
>   
> Observation 4: building a frequency table counting how many teams have each possible home kit color allows this count to be looked up directly for every team's away kit color.  
>   
> Observation 5: combining the fixed home game baseline with the counted number of forced conversions, and subtracting that same count from the remaining away games, produces the final answer for every team.

![Building a frequency table of home kit colors allows every team's number of forced kit conversions to be looked up directly in constant time.](../images/cf-432b-football-kit/1786357336534-895682006.png)

*Building a frequency table of home kit colors allows every team's number of forced kit conversions to be looked up directly in constant time.*

This turns the problem into building a single frequency table of home kit colors, then directly computing each team's answer using a simple lookup and arithmetic.

---

## Brute Force Solution

A brute force approach might directly simulate every single game in the tournament, checking for a color conflict individually in each one and updating running totals for both participating teams, but this involves examining every ordered pair of teams explicitly.

### Step by step algorithm

- For every ordered pair of distinct teams, treat the 1st as the home team and the 2nd as the away team.
- The home team's running home kit count is incremented for every such game.
- Check whether the away team's away kit color matches the home team's home kit color.
- If it matches, increment the away team's home kit count instead of its away kit count, otherwise increment its away kit count.

![Explicitly simulating every ordered pair of teams directly works but examines far more pairs than necessary given the underlying counting structure.](../images/cf-432b-football-kit/1786357338156-400275649.png)

*Explicitly simulating every ordered pair of teams directly works but examines far more pairs than necessary given the underlying counting structure.*

**python**

```python
def brute_force(teams):
    n = len(teams)
    home_count = [0] * n
    away_count = [0] * n

    for h in range(n):
        for a in range(n):
            if h == a:
                continue
            xh, yh = teams[h]
            xa, ya = teams[a]
            home_count[h] += 1
            if ya == xh:
                home_count[a] += 1
            else:
                away_count[a] += 1

    return list(zip(home_count, away_count))
```

**java**

```java
static int[][] bruteForce(int[][] teams) {
    // Explicitly simulate every ordered pair of teams, checking
    // for a color conflict individually in each one.
    // Omitted here for brevity, examines every pair directly.
    return new int[0][0];
}
```

**cpp**

```cpp
vector<pair<int,int>> bruteForce(vector<pair<int,int>>& teams) {
    // Explicitly simulate every ordered pair of teams, checking
    // for a color conflict individually in each one.
    // Omitted here for brevity, examines every pair directly.
    return {};
}
```

### Why the code is written this way

- Every ordered pair of distinct teams is examined directly, guaranteeing every single game in the tournament is accounted for correctly.
- The home team's count is always incremented, while the away team's count depends on the specific color comparison for that pair.
- This approach works correctly but examines every pair explicitly, growing quadratically with the number of teams.

---

## Analyze the Brute Force

Examining every ordered pair of teams directly requires time proportional to the square of the total number of teams, which becomes far too slow given the actual problem's guaranteed scale of up to 100000 teams.

> **Time and Space Complexity**
> 
> Time: O(team count squared), from examining every ordered pair of teams directly.  
> Space: O(team count) for the running home and away kit counts.

This motivates replacing the explicit pairwise simulation with a frequency table lookup, since the only information that actually matters for each pair is whether 1 team's home kit color matches another's away kit color.

---

## Optimize the Solution

Build a frequency table counting how many teams have each possible home kit color, then for every team, look up how many other teams have a home kit color matching that team's away kit color, using this count to directly compute both its home kit and away kit game totals.

- Build a frequency table counting the number of teams with each specific home kit color.
- For each team, look up the frequency table entry corresponding to that team's away kit color.
- Add this looked up count to the fixed baseline of home games, giving the total home kit game count for that team.
- Subtract this looked up count from the fixed baseline of away games, giving the total away kit game count for that team.
- Repeat this lookup and computation independently for every team.

---

## Optimized Solution

### Dry run for 3 teams with kits (1,2), (2,1), and (1,3)

The frequency table of home kit colors counts 2 teams with home kit color 1 and 1 team with home kit color 2. For the 1st team, with away kit color 2, the lookup finds 1 matching team, giving a home kit count of 2 plus 1 equals 3, and an away kit count of 2 minus 1 equals 1. For the 2nd team, with away kit color 1, the lookup finds 2 matching teams, giving a home kit count of 2 plus 2 equals 4, and an away kit count of 2 minus 2 equals 0. For the 3rd team, with away kit color 3, the lookup finds 0 matching teams, giving a home kit count of 2 plus 0 equals 2, and an away kit count of 2 minus 0 equals 2, exactly matching the expected results for all 3 teams.

### Why This Works

Since every away game's outcome depends only on whether the specific host's home kit color matches the visiting team's away kit color, and this comparison is entirely independent of everything else about the specific opponent, counting how many teams share a given color directly captures the exact total number of forced conversions across every one of that team's away games. Building this frequency table once and reusing it for every team's lookup avoids repeating the same comparison work across every single pair.

![A single frequency table of home kit colors captures exactly the information needed to compute every team's forced kit conversion count directly.](../images/cf-432b-football-kit/1786357339752-411216685.png)

*A single frequency table of home kit colors captures exactly the information needed to compute every team's forced kit conversion count directly.*

### Code walkthrough

**python**

```python
from collections import Counter

def solve(teams):
    n = len(teams)
    home_color_count = Counter(x for x, y in teams)
    results = []

    for x, y in teams:
        conflicts = home_color_count[y]
        home_games = (n - 1) + conflicts
        away_games = (n - 1) - conflicts
        results.append((home_games, away_games))

    return results
```

**java**

```java
static int[][] solve(int[][] teams) {
    int n = teams.length;
    Map<Integer, Integer> homeColorCount = new HashMap<>();
    for (int[] team : teams) {
        homeColorCount.merge(team[0], 1, Integer::sum);
    }

    int[][] results = new int[n][2];
    for (int i = 0; i < n; i++) {
        int conflicts = homeColorCount.getOrDefault(teams[i][1], 0);
        results[i][0] = (n - 1) + conflicts;
        results[i][1] = (n - 1) - conflicts;
    }

    return results;
}
```

**cpp**

```cpp
vector<pair<int,int>> solve(vector<pair<int,int>>& teams) {
    int n = teams.size();
    unordered_map<int,int> homeColorCount;
    for (auto& [x, y] : teams) homeColorCount[x]++;

    vector<pair<int,int>> results;
    for (auto& [x, y] : teams) {
        int conflicts = homeColorCount.count(y) ? homeColorCount[y] : 0;
        results.push_back({(n - 1) + conflicts, (n - 1) - conflicts});
    }

    return results;
}
```

---

## Further Optimization (If Possible)

Since building the frequency table and performing every lookup each take time directly proportional to the total number of teams, and no repeated work is done across different teams, this approach is already close to the best possible given that every team's answer must be individually reported.

> **Why There Is Only One Real Rule Here**
> 
> Since the frequency table is built once and every subsequent lookup runs in constant time, this approach is already close to optimal given the problem's requirement to report an answer for every team.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every pair of teams) | O(team count squared) | O(team count) | Correct but far too slow at the actual problem's guaranteed scale of up to 100000 teams. |
| Frequency table lookup | O(team count) | O(team count) | The expected and correct approach, directly exploiting that only color equality matters for each comparison. |

---

## Key Takeaways

The core idea is that every away game's outcome depends only on a simple color equality check against the specific host team, letting a single frequency table of home kit colors replace an otherwise quadratic pairwise simulation with a fast, direct lookup for every team.

### Common Mistakes

- Forgetting that every team always wears its home kit for all of its home games, regardless of any opponent's colors.
- Looking up the frequency table using the wrong color, confusing a team's own home kit color with its away kit color.
- Forgetting to subtract the same conflict count from the away game total after adding it to the home game total.
- Attempting to explicitly simulate every pair of teams instead of using a frequency table, leading to unnecessary time complexity at scale.

### Edge Cases

| Case | Detail |
|---|---|
| No other team shares a home kit color with a given team's away kit color | Correctly results in 0 forced conversions, with all away games remaining in away kit. |
| Every other team shares a home kit color with a given team's away kit color | Correctly results in every away game being converted into a home kit game. |
| The smallest possible number of teams | Still correctly and efficiently handled using the same frequency table approach. |
| The largest possible number of teams | Still efficiently handled, since both building and querying the frequency table run in time directly proportional to the team count. |

### Interview Tips

This problem rewards recognizing that a seemingly quadratic pairwise simulation can often be decomposed into simple, independent color equality checks, letting a frequency table replace explicit pairwise comparisons entirely. Clearly explaining why only the count of matching colors matters, rather than which specific teams have them, demonstrates strong problem decomposition skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were more than 2 kit colors per team instead of exactly 2, think about how the same frequency table approach would need to account for every additional kit color independently.  
>   
> If they say what if the conflict rule also depended on some additional factor beyond just color equality, think about how the frequency table would need to be extended into a more detailed grouping structure.  
>   
> If they say can you solve this without extra space for the frequency table, think about whether sorting the home kit colors first could allow binary search based counting instead of direct hashing.

### Interview Follow up Questions

- How would this approach need to change if teams had more than 2 kit colors instead of exactly 2?
- How would you solve this problem using sorting and binary search instead of a hash based frequency table?
- Why does only the count of matching home kit colors matter, rather than which specific teams share that color?
- How would the approach change if the conflict rule involved more than a simple color equality check?

### Pattern Connections

- Greedy substitution combined with frequency counting, a common pattern whenever a default choice is overridden by a simple, independently checkable condition.
- Replacing an explicit pairwise simulation with a frequency table lookup, a broadly useful technique whenever pairwise comparisons reduce to simple equality checks.
- Precomputing a lookup structure once and reusing it across every query, a foundational technique for converting quadratic approaches into linear ones.

> **Complexity Summary**
> 
> The frequency table based approach runs in O(team count) time, from building the frequency table once and performing a constant time lookup per team, using O(team count) additional space.

---

## Final Summary

- Pattern: greedy substitution combined with frequency counting.
- Core Idea: every away game defaults to the away kit unless a home kit color match with the host forces a substitution, countable directly via a frequency table.
- Time: O(team count) for building the frequency table and performing every lookup.
- Space: O(team count) for storing the frequency table.
- Most Important Observation: the number of forced kit conversions for a team equals the count of other teams whose home kit color matches that team's away kit color.
- Interview Difficulty: beginner, a clean introduction to replacing pairwise simulation with frequency table lookups.
- One line memory trick: count home kit colors once, then look up each team's away kit color to find its forced conversion count.

---

# Practice in the code editor

## Problem

In a football tournament n teams take part. Each team has two kits: one for home games and one for away games. The home kit of the i-th team has color x_i and its away kit has color y_i, with x_i != y_i.

Each team plays exactly one home game and exactly one away game against every other team, so there are n(n - 1) games in total and each team plays n - 1 home games and n - 1 away games.

The team playing at home always wears its home kit. The team playing away wears its away kit. However, if the away kit has the same color as the home team's home kit, the two teams could not be told apart, so in that case the away team plays in its home kit instead.

For each team, count how many games it plays in its home kit and how many games it plays in its away kit.

Hint: team i wears its home kit in its n - 1 home games plus in every away game at a host whose home color equals y_i.

Input format: the first line contains an integer n. Each of the next n lines contains two integers x_i and y_i, the home and away kit colors of the i-th team.

Output format: print n lines. The i-th line contains two integers separated by a space: the number of games the i-th team plays in its home kit and the number of games it plays in its away kit. Teams are listed in input order.

## Examples

**Example 1**

```
Input:  n = 3, kits = [[1,2],[2,1],[1,3]]
Output: 3 1
4 0
2 2
```

Each team plays 2 home and 2 away games. Team 1's away color 2 equals team 2's home color, so one away game is played in its home kit: 3 and 1. Team 2's away color 1 equals the home color of teams 1 and 3: 4 and 0. Team 3's away color 3 clashes with nobody: 2 and 2.
**Example 2**

```
Input:  n = 2, kits = [[1,2],[2,1]]
Output: 2 0
2 0
```

Each team's away color equals the other team's home color, so both teams wear their home kit in all 2 of their games.

## Constraints

- `2 <= n <= 10^5`
- `1 <= x_i, y_i <= 10^5`
- `x_i != y_i`

## Hints

<details><summary>Hint 1</summary>

Every team always wears its home kit for all n-1 of its home games.

</details>

<details><summary>Hint 2</summary>

Build a frequency table of home kit colors across all teams.

</details>

<details><summary>Hint 3</summary>

A team's forced conversions equal the frequency table count for its own away kit color.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> x(n), y(n);
    for (int i = 0; i < n; i++) cin >> x[i] >> y[i];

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
        int[] x = new int[n];
        int[] y = new int[n];
        for (int i = 0; i < n; i++) {
            x[i] = sc.nextInt();
            y[i] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    teams = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const teams = [];
for (let i = 1; i <= n; i++) {
  teams.push(lines[i].split(' ').map(Number));
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2
1 2
2 1
```

Expected output:

```
2 0
2 0
```
**Test 2**

Input:

```
3
1 2
2 1
1 3
```

Expected output:

```
3 1
4 0
2 2
```

