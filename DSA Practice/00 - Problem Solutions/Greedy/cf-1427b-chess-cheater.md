# Chess Cheater

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: greedy, sorting, implementation · Category: Greedy

> Flip at most k losses into wins to maximize the total streak-bonus score, using greedy gap merging that closes the smallest internal loss gaps between win streaks first.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1427b-chess-cheater  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1427b-chess-cheater

## Problem Statement

A sequence of game outcomes, wins and losses, determines a score, where every win contributes 1 point, plus an extra bonus point if the immediately previous game was also a win. Up to a given number of outcomes can be flipped, from loss to win, to maximize the total score. Determine the maximum achievable score after optimally flipping at most that many outcomes.

![Flipping at most a limited number of losses into wins, choosing carefully to maximize the resulting total score from win streak bonuses.](../images/cf-1427b-chess-cheater/1786362404989-507706813.png)

*Flipping at most a limited number of losses into wins, choosing carefully to maximize the resulting total score from win streak bonuses.*

| Field | Detail |
|---|---|
| Problem Summary | Flip at most a given number of losses into wins in a sequence of game outcomes to maximize the resulting total score, where consecutive wins earn bonus points. |
| Input | The sequence length, the maximum number of allowed flips, and the sequence of wins and losses itself. |
| Output | The maximum achievable score after optimally flipping at most the allowed number of outcomes. |
| Constraints | The sequence length stays large enough to require an efficient sorting based approach. |
| Requirements | Every flip changes a single loss into a win, and at most the given number of flips may be used in total. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy gap merging, recognizing that closing the smallest gaps of losses between existing win streaks first gives the best possible bonus return per flip spent, since fully closing a gap merges 2 streaks into 1 for a fixed extra bonus regardless of the gap's size. |
| Difficulty | Intermediate |
| Tags | Greedy, Sorting, Implementation |
| Interview Focus | Recognizing that the total score decomposes into twice the total number of wins minus the number of separate win streaks, and that closing the smallest internal gaps of losses first maximizes the number of streak merges achievable within a limited flip budget. |

---

## Understand the Problem

Every maximal streak of consecutive wins of length L contributes exactly 2 times L minus 1 to the total score, since the first win in the streak earns 1 point and every subsequent win in that same streak earns 2 points. Summing this across every streak shows the total score equals twice the total number of wins minus the total number of separate win streaks. Flipping a loss to a win always increases the total win count by 1, contributing 2 points directly, but if that specific loss happened to sit between 2 existing win streaks and gets fully surrounded by wins after enough flips, it also merges those 2 streaks into 1, removing 1 from the streak count and granting an additional bonus point.

> **A Simple Way to Picture This**
> 
> Picture every gap of consecutive losses sitting between 2 win streaks. Fully closing a small gap costs few flips but still grants the same 1 point merge bonus as closing a large gap, making the smallest gaps the most efficient ones to close first.

---

## Understand with Examples

### Example: the sequence win loss win loss loss, with 2 allowed flips

This sequence has 2 separate win streaks, each of length 1, with a single loss gap of length 1 directly between them. Closing this gap costs exactly 1 flip and merges the 2 streaks into 1, earning the merge bonus. With 1 flip remaining after closing the gap, it can be used anywhere among the remaining losses, always contributing a flat 2 points. This produces a total score of 7, matching the expected result.

![Closing the smallest internal gap first, then spending any remaining flips freely for a flat bonus, maximizes the total achievable score.](../images/cf-1427b-chess-cheater/1786362406867-112641854.png)

*Closing the smallest internal gap first, then spending any remaining flips freely for a flat bonus, maximizes the total achievable score.*

### Example: a sequence with no wins at all, and 1 allowed flip

With no existing win streaks, there are no internal gaps to close at all. The single allowed flip simply turns 1 loss into a win, creating a brand new streak of length 1, contributing exactly 1 point to the total score, matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the total score equals twice the total number of wins minus the total number of separate win streaks, a direct consequence of how streak bonuses accumulate.  
>   
> Observation 2: every flip of a loss to a win always increases the win count by 1, contributing a guaranteed 2 points to the score.  
>   
> Observation 3: a flip additionally reduces the streak count by 1, granting an extra bonus point, only when it is part of fully closing an internal gap of losses that sits directly between 2 existing win streaks.  
>   
> Observation 4: since every fully closed gap grants the same fixed 1 point merge bonus regardless of its length, closing the smallest gaps first uses the fewest flips to earn each bonus point, maximizing the total number of merges achievable within the flip budget.  
>   
> Observation 5: after closing as many of the smallest gaps as the budget allows, any remaining flips can be spent anywhere among the remaining losses, since they always contribute a flat 2 points each regardless of location.

![Closing internal gaps from smallest to largest first, then spending any leftover flips freely, correctly maximizes the total achievable score.](../images/cf-1427b-chess-cheater/1786362408501-721204959.png)

*Closing internal gaps from smallest to largest first, then spending any leftover flips freely, correctly maximizes the total achievable score.*

This turns the problem into identifying every internal gap of losses between win streaks, sorting them by length, and greedily closing the smallest ones first within the flip budget.

---

## Brute Force Solution

A brute force approach might try every possible combination of losses to flip into wins, up to the allowed number of flips, computing the resulting score for each combination and keeping track of the best one found.

### Step by step algorithm

- Identify every position in the sequence currently holding a loss.
- Try every possible combination of these loss positions, up to the allowed number of flips, to convert into wins.
- For each generated combination, compute the resulting total score directly by scanning the modified sequence.
- Keep track of the best score found across every combination tried.

![Trying every possible combination of loss positions to flip becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-1427b-chess-cheater/1786362410068-952705107.png)

*Trying every possible combination of loss positions to flip becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
from itertools import combinations

def brute_force(n, k, s):
    def score_of(seq):
        total = 0
        streak = 0
        for c in seq:
            if c == "W":
                streak += 1
                total += 2 if streak > 1 else 1
            else:
                streak = 0
        return total

    loss_positions = [i for i in range(n) if s[i] == "L"]
    best = score_of(s)

    for num_flip in range(min(k, len(loss_positions)) + 1):
        for combo in combinations(loss_positions, num_flip):
            new_s = list(s)
            for pos in combo:
                new_s[pos] = "W"
            best = max(best, score_of("".join(new_s)))

    return best
```

**java**

```java
static int bruteForce(int n, int k, String s) {
    // Try every possible combination of loss positions to flip,
    // computing the resulting score for each combination directly.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int k, string& s) {
    // Try every possible combination of loss positions to flip,
    // computing the resulting score for each combination directly.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

### Why the code is written this way

- Every possible combination of loss positions to flip is tried directly, guaranteeing the correct answer is eventually checked.
- The score is computed directly from the modified sequence for each combination, following the exact bonus rule described.
- This approach only works correctly on very small inputs, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

The number of possible combinations of loss positions to flip grows combinatorially with both the sequence length and the number of allowed flips, making this brute force approach completely impractical at the actual problem's guaranteed scale of up to 100000 games per test case.

> **Time and Space Complexity**
> 
> Time: grows combinatorially, proportional to the number of ways to choose up to the allowed flips from the available losses.  
> Space: proportional to the sequence length for each candidate combination evaluated.

This motivates the greedy gap merging approach, which directly identifies the optimal set of flips using a single sort and sweep rather than exploring every possible combination.

---

## Optimize the Solution

Identify every maximal win streak and the internal gaps of losses directly between consecutive streaks. Sort these internal gaps by length, and greedily close them from smallest to largest while the flip budget allows, tracking the number of successful merges. Use any remaining flip budget as flat additions to the total win count.

- Scan the sequence to identify every maximal win streak and compute the total number of wins and streaks.
- Compute the length of every internal gap of losses that sits directly between 2 consecutive win streaks.
- Sort these internal gap lengths in ascending order.
- Greedily close gaps from smallest to largest, spending flips equal to each gap's length and counting a merge, as long as the remaining flip budget allows.
- Use any remaining flip budget as additional flat flips, each simply increasing the total win count by 1.
- Compute the final score as twice the final total win count minus the final streak count, handling the special case where no streaks existed originally but at least 1 flip was used.

---

## Optimized Solution

### Dry run for the sequence loss loss loss win win loss, with 5 allowed flips

This sequence has a single win streak of length 2, with no internal gaps at all, since there is only 1 streak and nothing to merge it with. Since there are only 4 losses available to flip, only 4 of the 5 allowed flips can actually be used, all spent as flat additions. Starting from 2 total wins and 1 streak, using all 4 available flips gives a final total of 6 wins, still just 1 streak overall. The final score is twice 6 minus 1, equal to 11, exactly matching the expected result.

### Why This Works

Since every fully closed internal gap grants exactly the same 1 point merge bonus regardless of its length, and smaller gaps cost fewer flips to fully close, always closing the smallest available gap first maximizes the total number of merge bonuses earned for any given flip budget. Once every affordable gap has been closed, every remaining flip still guarantees a flat 2 point contribution regardless of where it is placed, since it always converts a loss into a win, so spending the remaining budget freely is always optimal at that point.

![Closing the smallest gaps first maximizes merge bonuses, and any leftover flips still guarantee a flat 2 point contribution each.](../images/cf-1427b-chess-cheater/1786362411615-271180585.png)

*Closing the smallest gaps first maximizes merge bonuses, and any leftover flips still guarantee a flat 2 point contribution each.*

### Code walkthrough

**python**

```python
def solve(n, k, s):
    total_w = s.count("W")

    runs = []
    i = 0
    while i < n:
        if s[i] == "W":
            j = i
            while j < n and s[j] == "W":
                j += 1
            runs.append((i, j))
            i = j
        else:
            i += 1

    run_count = len(runs)
    internal_gaps = []
    for idx in range(1, len(runs)):
        gap_len = runs[idx][0] - runs[idx - 1][1]
        internal_gaps.append(gap_len)
    internal_gaps.sort()

    budget = k
    merges = 0
    flips_used = 0
    for g in internal_gaps:
        if budget >= g:
            budget -= g
            flips_used += g
            merges += 1
        else:
            break

    total_l = n - total_w
    flat_flips = min(budget, total_l - flips_used)
    flips_used += flat_flips

    total_w_final = total_w + flips_used
    run_count_final = run_count - merges
    if run_count == 0 and flips_used > 0:
        run_count_final = 1

    return 2 * total_w_final - run_count_final
```

**java**

```java
static long solve(int n, int k, String s) {
    long totalW = s.chars().filter(c -> c == 'W').count();
    List<int[]> runs = new ArrayList<>();
    int i = 0;
    while (i < n) {
        if (s.charAt(i) == 'W') {
            int j = i;
            while (j < n && s.charAt(j) == 'W') j++;
            runs.add(new int[]{i, j});
            i = j;
        } else i++;
    }

    int runCount = runs.size();
    List<Long> gaps = new ArrayList<>();
    for (int idx = 1; idx < runs.size(); idx++) {
        gaps.add((long)(runs.get(idx)[0] - runs.get(idx-1)[1]));
    }
    Collections.sort(gaps);

    long budget = k, merges = 0, flipsUsed = 0;
    for (long g : gaps) {
        if (budget >= g) { budget -= g; flipsUsed += g; merges++; }
        else break;
    }

    long totalL = n - totalW;
    long flatFlips = Math.min(budget, totalL - flipsUsed);
    flipsUsed += flatFlips;

    long totalWFinal = totalW + flipsUsed;
    long runCountFinal = runCount - merges;
    if (runCount == 0 && flipsUsed > 0) runCountFinal = 1;

    return 2 * totalWFinal - runCountFinal;
}
```

**cpp**

```cpp
long long solve(int n, int k, string& s) {
    long long totalW = count(s.begin(), s.end(), 'W');
    vector<pair<int,int>> runs;
    int i = 0;
    while (i < n) {
        if (s[i] == 'W') {
            int j = i;
            while (j < n && s[j] == 'W') j++;
            runs.push_back({i, j});
            i = j;
        } else i++;
    }

    int runCount = runs.size();
    vector<long long> gaps;
    for (size_t idx = 1; idx < runs.size(); idx++) {
        gaps.push_back(runs[idx].first - runs[idx-1].second);
    }
    sort(gaps.begin(), gaps.end());

    long long budget = k, merges = 0, flipsUsed = 0;
    for (long long g : gaps) {
        if (budget >= g) { budget -= g; flipsUsed += g; merges++; }
        else break;
    }

    long long totalL = n - totalW;
    long long flatFlips = min(budget, totalL - flipsUsed);
    flipsUsed += flatFlips;

    long long totalWFinal = totalW + flipsUsed;
    long long runCountFinal = runCount - merges;
    if (runCount == 0 && flipsUsed > 0) runCountFinal = 1;

    return 2 * totalWFinal - runCountFinal;
}
```

---

## Further Optimization (If Possible)

Since identifying win streaks and gaps requires only a single linear scan, and sorting the internal gaps takes time proportional to the number of streaks, which is always at most the sequence length, this approach already runs efficiently given the problem's constraints.

> **Why There Is Only One Real Rule Here**
> 
> Since sorting the internal gaps is already required to correctly prioritize the cheapest merge bonuses first, and no additional passes are needed afterward, this approach is already close to optimal.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every combination of flips) | Grows combinatorially with sequence length and flip budget | Proportional to sequence length per combination | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy gap merging with sorted internal gaps | O(sequence length plus streak count log of streak count) | O(streak count) for storing gap lengths | The expected and correct approach, directly exploiting that smaller gaps offer the best merge bonus efficiency. |

---

## Key Takeaways

The core idea is that the total score decomposes into twice the total win count minus the streak count, and since every fully closed internal gap grants the same fixed merge bonus, closing the smallest gaps first maximizes the number of bonuses earned within a limited flip budget.

### Common Mistakes

- Forgetting to distinguish internal gaps, which sit between 2 existing win streaks, from boundary gaps, which sit before the first or after the last win streak and never grant a merge bonus.
- Sorting gaps in descending order instead of ascending order, wasting flips on expensive merges before cheaper ones.
- Forgetting the special case where no win streaks exist originally, requiring the streak count to become exactly 1 after any flips are used, not remain at 0.
- Forgetting to cap remaining flat flips at the actual number of available loss positions left to flip.

### Edge Cases

| Case | Detail |
|---|---|
| A sequence entirely made of losses | Correctly results in a single new streak forming once at least 1 flip is used. |
| No allowed flips at all | Correctly results in the original score being reported directly, with no changes made. |
| Enough flips to close every internal gap | Correctly merges every existing streak into 1 single continuous streak. |
| More flips available than there are losses in the sequence | Correctly caps the number of actual flips used at the available loss count. |

### Interview Tips

This problem rewards recognizing that a streak based bonus scoring system decomposes cleanly into a simple formula involving total count and streak count, transforming the problem into a straightforward greedy gap closing exercise. Clearly explaining why the smallest gaps offer the best bonus efficiency demonstrates precise greedy reasoning about cost per benefit.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the bonus for consecutive wins scaled differently, such as increasing further with longer streaks, think about how the score decomposition formula would need to be rederived to match that new bonus structure.  
>   
> If they say what if you could also flip wins into losses, think about how this would introduce an entirely different, potentially harmful, category of operation to consider.  
>   
> If they say can you also output which specific games should be flipped, think about how the same greedy gap closing process already identifies the exact positions chosen along the way.

### Interview Follow up Questions

- How would this approach need to change if the bonus for consecutive wins scaled differently instead of a flat 2 points?
- What would change if you were also allowed to flip wins into losses in addition to losses into wins?
- How would you adapt this approach to also output which specific games should be flipped?
- Why does closing the smallest internal gap always offer the best possible bonus return for the flips spent?

### Pattern Connections

- Greedy gap merging, a useful technique whenever a fixed bonus can be earned by fully closing a gap, making the smallest gaps the most cost efficient to close first.
- Decomposing a bonus based scoring formula into a simple count based expression, a broadly useful technique for simplifying seemingly complex scoring rules.
- Sort and greedily consume a limited budget, a foundational pattern across many greedy optimization problems.

> **Complexity Summary**
> 
> The greedy gap merging approach runs in O(sequence length plus streak count log of streak count) time, using O(streak count) additional space for storing gap lengths.

---

## Final Summary

- Pattern: greedy gap merging, closing the smallest internal gaps of losses first.
- Core Idea: the total score equals twice the win count minus the streak count, and closing smaller gaps earns the same merge bonus for fewer flips.
- Time: O(sequence length plus streak count log of streak count), dominated by identifying streaks and sorting gaps.
- Space: O(streak count) for storing internal gap lengths.
- Most Important Observation: every fully closed internal gap grants exactly the same fixed merge bonus regardless of its length, making smaller gaps strictly more efficient to close.
- Interview Difficulty: intermediate, combining a scoring formula decomposition with a clean greedy prioritization insight.
- One line memory trick: close the smallest loss gaps between win streaks first, then spend any leftover flips freely.

---

# Practice in the code editor

## Problem

You played n chess games in a tournament. Each game is either won or lost (there are no draws). A lost game gives 0 points. A won game gives 1 or 2 points: if you also won the previous game you get 2 points, otherwise you get 1 point. If you win the very first game of the tournament you get 1 point, since there is no previous game.

The outcomes are given as a string s of length n: the i-th character is W if you won the i-th game and L if you lost it.

After the tournament you notice a bug on the website that lets you change the outcome of at most k of your games (each change turns an L into a W or a W into an L). Compute the maximum score you can get by using the bug optimally.

Notes:
- Turning a W into an L never helps, so only L to W changes matter.
- Filling the shortest gaps of L between existing wins first joins winning streaks and gives the most points.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains two integers n and k. The second line contains the string s of length n made of W and L.

Output format:
For each test case print a single line with the maximum score you can get.

## Examples

**Example 1**

```
Input:  t = 8, cases: (k = 2, WLWLL), (k = 5, LLLWWL), (k = 1, LWLWLWL), (k = 5, WWWLLLWWWLLLWWW), (k = 7, LLWLWLWWWLWLLWLWWWLWLLWLLWLLLLWLLWWWLWWL), (k = 0, L), (k = 1, L), (k = 1, WLLWLW)
Output: 7
11
6
26
46
0
1
6
```

Case 1: change the 2nd and 4th games to get WWWWL, scoring 1 + 2 + 2 + 2 = 7. Case 2: change every L to get WWWWWW, scoring 1 + 2 * 5 = 11. Case 3: change the 3rd game to get LWWWLWL, scoring 1 + 2 + 2 + 1 = 6. Case 6: no change is allowed, so the score is 0. Case 7: change the only game to W for 1 point.

## Constraints

- `1 <= t <= 2 * 10^4`
- `1 <= n <= 10^5`
- `0 <= k <= n`
- `s consists only of the characters W and L`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Total score = 2*(total wins) - (number of win streaks).

</details>

<details><summary>Hint 2</summary>

Closing an internal gap of losses between two win streaks merges them, granting a fixed +1 bonus regardless of gap length.

</details>

<details><summary>Hint 3</summary>

Sort internal gaps ascending and close the cheapest ones first; spend leftover budget as flat flips.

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
        int n, k;
        cin >> n >> k;
        string s;
        cin >> s;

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
            int n = sc.nextInt();
            int k = sc.nextInt();
            String s = sc.next();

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
        n, k = map(int, input().split())
        s = input().strip()

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
let idx = 1;
for (let i = 0; i < t; i++) {
  const [n, k] = lines[idx++].split(' ').map(Number);
  const s = lines[idx++].trim();

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
8
5 2
WLWLL
6 5
LLLWWL
7 1
LWLWLWL
15 5
WWWLLLWWWLLLWWW
40 7
LLWLWLWWWLWLLWLWWWLWLLWLLWLLLLWLLWWWLWWL
1 0
L
1 1
L
6 1
WLLWLW
```

Expected output:

```
7
11
6
26
46
0
1
6
```

