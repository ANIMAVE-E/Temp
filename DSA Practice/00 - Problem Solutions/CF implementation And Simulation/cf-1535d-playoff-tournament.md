# Playoff Tournament

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: segment-tree, tree, simulation · Category: CF implementation And Simulation

> Maintaining the count of possible tournament champions under point updates, using local recomputation along a bracket's ancestor path.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1535d-playoff-tournament  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1535d-playoff-tournament

## 1. Problem Statement

There are 2 to the power k teams playing a single elimination tournament, matching a standard bracket, team 1 against team 2, team 3 against team 4, and so on, with winners advancing round by round until one champion remains. A string s of length 2 to the power k minus 1 lists every game's result in the order the games are played, where a 0 means the lower indexed team wins, a 1 means the higher indexed team wins, and a question mark means the result is not yet decided. A team is a possible winner if there is some way to fill in every question mark so that team becomes champion. We are given q queries, each changing one character of s, and after every query we must report how many teams are currently possible winners.

![Every game in the bracket is marked 0, 1, or unknown, and we count how many teams could still end up as champion.](../images/cf-1535d-playoff-tournament/1786228541077-643825652.png)

*Every game in the bracket is marked 0, 1, or unknown, and we count how many teams could still end up as champion.*

| Field | Detail |
|---|---|
| Problem Summary | Maintain a string describing tournament results under point updates, and after each update report how many teams could still become champion. |
| Input | An integer k, then a string s of length 2 to the power k minus 1, then an integer q, then q queries each giving a position and a new character. |
| Output | For each query, print the number of possible champions after applying that update. |
| Constraints | k is between 1 and 18, and q is up to 200000. |
| Requirements | Each query permanently changes the character at the given position before the next query is processed. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Segment tree style aggregation over a complete binary tournament tree. |
| Difficulty | Advanced |
| Tags | Segment Tree, Tree Data Structure, Simulation |
| Interview Focus | Recognizing that possible winner counts combine cleanly across a single game, and that a point update only affects the ancestors of the changed game. |

---

## 3. Understand the Problem

Every game in the bracket combines the possible winners of its two feeding subtrees into the possible winners of its own subtree. If a game is forced to 0, only teams that could win the left subtree can now win this game, since the left side is guaranteed to advance. If a game is forced to 1, only right subtree winners can advance. If a game is a question mark, absolutely every possible winner from either subtree can still advance, since we are free to choose the result of this specific game to favor whichever side that team came from. This recursive combination means the total number of possible champions can be computed with a simple bottom up pass over the bracket, and a single point update only changes the games directly above the modified one.

> **A Simple Way to Picture This**
> 
> Picture the bracket as a tree of paper folders, each folder holding a stack of team names that could still reach that point in the tournament. A folder marked 0 only keeps the left folder's stack, a folder marked 1 only keeps the right folder's stack, and a folder marked unknown keeps both stacks merged together.

---

## 4. Understand with Examples

### Example: k = 3, s = 0110?11, then update position 5 to 1

Position 5 sits in the second round, combining the first round games at positions 1 and 2. After setting it to 1, only the possible winners of the second first round game matter for this branch. Recomputing upward through the final game gives exactly 1 possible champion, matching the expected output for this query.

![Changing one game's result only changes the possible winner counts along the path up to the final.](../images/cf-1535d-playoff-tournament/1786228543627-93377292.png)

*Changing one game's result only changes the possible winner counts along the path up to the final.*

### Example: continuing with more updates

Later queries in the same test change positions 6, 7, 1, 5, and 1 again, each time only touching a small path of games up to the final, and each time the reported count of possible champions changes to reflect exactly that update, producing the sequence 1, 2, 3, 3, 5, 4 across the six queries.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The possible winner count of a game depends only on its own character and the possible winner counts of its two feeding games, never on anything outside that small neighborhood.  
>   
> Observation 2: A game marked 0 or 1 simply passes through one side's count unchanged, while a question mark adds both sides together.  
>   
> Observation 3: Because of this, updating one game's character can only ever change the counts of that game and every game directly above it, all the way up to the final, nothing else in the bracket is affected.  
>   
> Observation 4: The bracket has exactly k levels, so the path from any single game up to the final has length at most k, meaning each update only touches a small number of games.

![Each game's count is a direct, simple combination of its own result and its two feeding games' counts.](../images/cf-1535d-playoff-tournament/1786228545503-492452056.png)

*Each game's count is a direct, simple combination of its own result and its two feeding games' counts.*

This means the whole problem reduces to maintaining these counts bottom up, only recomputing the small path affected by each update.

---

## 6. Brute Force Solution

A much slower way to think about this is to fully recompute every single game's possible winner count from scratch after every query, working from the first round all the way up to the final each time.

### Step by step algorithm

- After applying a query's change to the string, start from the very first round of games.
- Compute each first round game's count directly from its own character.
- Move up round by round, recomputing every later game's count from its two feeding games.
- Report the final game's count once the entire bracket has been recomputed.

![Recomputing the entire bracket from scratch after every single query repeats a huge amount of unnecessary work.](../images/cf-1535d-playoff-tournament/1786228547696-912977335.png)

*Recomputing the entire bracket from scratch after every single query repeats a huge amount of unnecessary work.*

**python**

```python
def full_recompute(s, k):
    # recompute every game's possible-winner count from scratch,
    # working from the first round up to the final
    n = len(s)
    offset = [2**k - 2**(k - level) for level in range(k)]
    count = [0] * n

    # first round games, each side is a single team, so its own count is 1
    for j in range(2 ** (k - 1)):
        idx = offset[0] + j
        c = s[idx]
        count[idx] = 1 if c in "01" else 2

    # every later round combines two already known counts
    for level in range(1, k):
        for j in range(2 ** (k - 1 - level)):
            idx = offset[level] + j
            left_idx = offset[level - 1] + 2 * j
            right_idx = offset[level - 1] + 2 * j + 1
            c = s[idx]
            if c == "0":
                count[idx] = count[left_idx]
            elif c == "1":
                count[idx] = count[right_idx]
            else:
                count[idx] = count[left_idx] + count[right_idx]

    return count[offset[k - 1]]


def main():
    k = int(input())
    s = list(input())
    q = int(input())
    out = []
    for _ in range(q):
        pos_str, c = input().split()
        pos = int(pos_str) - 1
        s[pos] = c
        out.append(str(full_recompute(s, k)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Recomputing every game from scratch after each query is only shown
// conceptually here, since it repeats far too much work for q up to 200000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would rebuild every game's count bottom up
        // after every single query. See the optimized solution for the
        // actual working approach.
    }
}
```

**cpp**

```cpp
// Recomputing every game from scratch after each query is only shown
// conceptually here, since it repeats far too much work for q up to 200000.
int main() {
    // A real brute force would rebuild every game's count bottom up
    // after every single query. See the optimized solution for the
    // actual working approach.
    return 0;
}
```

### Why the code is written this way

- Recomputing the whole bracket after every query directly matches the definition of the possible winner count, making correctness easy to verify.
- Almost the entire bracket does not actually change between consecutive queries, since only a small path of games is ever affected.
- With q up to 200000 queries and a bracket that can itself have close to 200000 games, this becomes far too slow overall.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely recomputes every game's possible winner count using the same combination rule described above.

> **Time and Space Complexity**
> 
> Time: O(q times the number of games), since every query rebuilds the entire bracket from scratch.  
> Space: O(the number of games), to store every game's count.

With both the bracket size and the number of queries able to reach into the hundreds of thousands, this approach is far too slow for the given constraints.

---

## 8. Optimize the Solution

Since a change to one game's character can only affect that game and the games directly above it up to the final, we only need to recompute along that single short path after each query, leaving every other game's count untouched.

- Build the bracket's counts once at the start, working bottom up from the first round to the final.
- For each query, update the changed game's own character and recompute its count directly.
- Walk upward from that game, recomputing each ancestor's count in turn, using its two feeding games' already known counts.
- Once the walk reaches the final game, its count is the answer to report for this query.

---

## 9. Optimized Solution

### Dry run for k = 3, s = 0110?11, updating position 5 to 1

Position 5 is a second round game. Setting it to 1 makes its count equal to whichever first round game feeds its right side. Walking one more step up to the final game, its count is recomputed using this updated second round count together with the other, unchanged second round count. Only these two games needed recomputation, giving a final answer of 1 possible champion.

### Why This Works

Since a game's count only depends on its own character and its two feeding games, and nothing about a game's own subtree changes unless something inside that subtree changes, updating only the ancestors of the modified game is guaranteed to correctly refresh every count that could possibly have changed, while leaving every unaffected game exactly as it was.

![Only the path from the changed game up to the final needs recomputing after each query.](../images/cf-1535d-playoff-tournament/1786228549477-745226381.png)

*Only the path from the changed game up to the final needs recomputing after each query.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split("\n")
    idx = 0
    k = int(data[idx]); idx += 1
    s = list(data[idx]); idx += 1
    q = int(data[idx]); idx += 1

    n = len(s)
    offset = [2 ** k - 2 ** (k - level) for level in range(k)]
    count = [0] * n

    def level_of(game_idx):
        # find which level a game index belongs to
        for level in range(k):
            size = 2 ** (k - 1 - level)
            if offset[level] <= game_idx < offset[level] + size:
                return level
        return k - 1

    def recompute(game_idx, level):
        if level == 0:
            c = s[game_idx]
            count[game_idx] = 1 if c in "01" else 2
            return
        j = game_idx - offset[level]
        left_idx = offset[level - 1] + 2 * j
        right_idx = offset[level - 1] + 2 * j + 1
        c = s[game_idx]
        if c == "0":
            count[game_idx] = count[left_idx]
        elif c == "1":
            count[game_idx] = count[right_idx]
        else:
            count[game_idx] = count[left_idx] + count[right_idx]

    # build the initial counts once, bottom up
    for j in range(2 ** (k - 1)):
        recompute(offset[0] + j, 0)
    for level in range(1, k):
        for j in range(2 ** (k - 1 - level)):
            recompute(offset[level] + j, level)

    out = []
    for _ in range(q):
        line = data[idx].split(); idx += 1
        pos = int(line[0]) - 1
        c = line[1]
        s[pos] = c

        level = level_of(pos)
        recompute(pos, level)
        # walk upward, recomputing only the ancestors on this single path
        game_idx = pos
        for lvl in range(level, k - 1):
            j = game_idx - offset[lvl]
            parent_idx = offset[lvl + 1] + (j // 2)
            recompute(parent_idx, lvl + 1)
            game_idx = parent_idx

        out.append(str(count[offset[k - 1]]))

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static int k, n;
    static int[] offset_;
    static int[] count_;
    static char[] s;

    static int levelOf(int gameIdx) {
        for (int level = 0; level < k; level++) {
            int size = 1 << (k - 1 - level);
            if (offset_[level] <= gameIdx && gameIdx < offset_[level] + size) return level;
        }
        return k - 1;
    }

    static void recompute(int gameIdx, int level) {
        if (level == 0) {
            char c = s[gameIdx];
            count_[gameIdx] = (c == '0' || c == '1') ? 1 : 2;
            return;
        }
        int j = gameIdx - offset_[level];
        int leftIdx = offset_[level - 1] + 2 * j;
        int rightIdx = offset_[level - 1] + 2 * j + 1;
        char c = s[gameIdx];
        if (c == '0') count_[gameIdx] = count_[leftIdx];
        else if (c == '1') count_[gameIdx] = count_[rightIdx];
        else count_[gameIdx] = count_[leftIdx] + count_[rightIdx];
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        k = Integer.parseInt(sc.nextLine().trim());
        s = sc.nextLine().toCharArray();
        int q = Integer.parseInt(sc.nextLine().trim());

        n = s.length;
        offset_ = new int[k];
        for (int level = 0; level < k; level++) offset_[level] = (1 << k) - (1 << (k - level));
        count_ = new int[n];

        for (int j = 0; j < (1 << (k - 1)); j++) recompute(offset_[0] + j, 0);
        for (int level = 1; level < k; level++) {
            for (int j = 0; j < (1 << (k - 1 - level)); j++) recompute(offset_[level] + j, level);
        }

        StringBuilder sb = new StringBuilder();
        for (int query = 0; query < q; query++) {
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int pos = Integer.parseInt(st.nextToken()) - 1;
            char c = st.nextToken().charAt(0);
            s[pos] = c;

            int level = levelOf(pos);
            recompute(pos, level);
            int gameIdx = pos;
            for (int lvl = level; lvl < k - 1; lvl++) {
                int j = gameIdx - offset_[lvl];
                int parentIdx = offset_[lvl + 1] + (j / 2);
                recompute(parentIdx, lvl + 1);
                gameIdx = parentIdx;
            }

            sb.append(count_[offset_[k - 1]]).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int k, n;
vector<int> offset_, count_;
string s;

int levelOf(int gameIdx) {
    for (int level = 0; level < k; level++) {
        int size = 1 << (k - 1 - level);
        if (offset_[level] <= gameIdx && gameIdx < offset_[level] + size) return level;
    }
    return k - 1;
}

void recompute(int gameIdx, int level) {
    if (level == 0) {
        char c = s[gameIdx];
        count_[gameIdx] = (c == '0' || c == '1') ? 1 : 2;
        return;
    }
    int j = gameIdx - offset_[level];
    int leftIdx = offset_[level - 1] + 2 * j;
    int rightIdx = offset_[level - 1] + 2 * j + 1;
    char c = s[gameIdx];
    if (c == '0') count_[gameIdx] = count_[leftIdx];
    else if (c == '1') count_[gameIdx] = count_[rightIdx];
    else count_[gameIdx] = count_[leftIdx] + count_[rightIdx];
}

int main() {
    cin >> k >> s;
    int q;
    cin >> q;

    n = s.size();
    offset_.resize(k);
    for (int level = 0; level < k; level++) offset_[level] = (1 << k) - (1 << (k - level));
    count_.assign(n, 0);

    for (int j = 0; j < (1 << (k - 1)); j++) recompute(offset_[0] + j, 0);
    for (int level = 1; level < k; level++) {
        for (int j = 0; j < (1 << (k - 1 - level)); j++) recompute(offset_[level] + j, level);
    }

    string out;
    while (q--) {
        int pos;
        char c;
        cin >> pos >> c;
        pos--;
        s[pos] = c;

        int level = levelOf(pos);
        recompute(pos, level);
        int gameIdx = pos;
        for (int lvl = level; lvl < k - 1; lvl++) {
            int j = gameIdx - offset_[lvl];
            int parentIdx = offset_[lvl + 1] + (j / 2);
            recompute(parentIdx, lvl + 1);
            gameIdx = parentIdx;
        }

        out += to_string(count_[offset_[k - 1]]) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already limits each query to touching only the games on a single path from the changed game to the final, which has length at most k, so the total work across all queries is already close to the minimum possible. Since k is at most 18, this path is always short, keeping every query fast regardless of how large the bracket is.

> **Why There Is Nothing Left to Improve**
> 
> Every query must, at minimum, update the changed game itself and check whether that changes the final answer, and updating just the ancestor path is already exactly that minimum amount of necessary work.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recompute entire bracket every query) | O(q times the number of games) | O(the number of games) | Too slow once both the bracket and the number of queries grow large. |
| Optimized (recompute only the ancestor path) | O(q times k) | O(the number of games) | The expected answer, updating only the small path affected by each query. |

---

## 12. Key Takeaways

The core idea is recognizing that possible winner counts combine cleanly and locally across a single game, which means a point update only ever needs to touch a short path of ancestor games.

### Common Mistakes

- Recomputing the entire bracket after every query instead of limiting the recomputation to the affected path, causing a significant slowdown.
- Mixing up which side, 0 for the lower indexed team or 1 for the higher indexed team, corresponds to which child subtree.
- Miscomputing the mapping between a game's chronological position in the string and its actual location in the bracket structure.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals 1 | Only a single game exists, and its count directly gives the number of possible champions among the two teams. |
| Every game is a question mark | All 2 to the power k teams are possible champions. |
| Every game is fully decided, no question marks | Exactly one possible champion, determined entirely by following the fixed results. |
| A query changes a game back to a value it already had | The counts remain unchanged, and the reported answer stays the same as before. |

### Interview Tips

This problem rewards recognizing the tree structure hiding inside a flat string description, and realizing that updates are inherently local to a path rather than global. Explaining the three way combination rule for 0, 1, and question mark clearly, before discussing any update strategy, shows a solid grasp of the underlying structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid recomputing everything after each update, think about which games could possibly be affected by a single changed game.  
> If they say how would you also report an actual possible champion, not just the count, think about tracking a representative team alongside each count during the combination.  
> If they say what if the tournament were not a perfect bracket, think about how the same tree combination idea would still apply to any binary tournament tree shape.

### Interview Follow up Questions

- How would you also report one specific team that could still become champion, not just the total count?
- How would the solution change if the tournament bracket were not a perfect power of two in size?
- Can you adapt this approach to answer queries about possible winners of just a sub-bracket, not only the entire tournament?

### Pattern Connections

- Any problem involving a complete binary tree structure where a value at each node is a simple combination of its two children.
- Segment tree style point update problems, where only the ancestors of a changed leaf or node ever need recomputation.
- Tournament and bracket simulation problems, where results propagate upward through a fixed hierarchical structure.

> **Complexity Summary**
> 
> The optimized method processes each query in O(k) time, using O(the number of games) space to store every game's possible winner count.

---

## 13. Final Summary

- Pattern: segment tree style aggregation over a complete binary tournament tree with point updates.
- Core Idea: a game's possible winner count combines its two feeding games according to its own result, and a single update only affects the ancestor path up to the final.
- Time: O(q times k) for the optimized method. O(q times the number of games) for the brute force method.
- Space: O(the number of games) for both methods.
- Most Important Observation: possible winner counts are local, a change only propagates upward along one short path, never sideways across the bracket.
- Interview Difficulty: advanced, a strong example of recognizing hidden tree structure and limiting updates to the truly affected region.
- One line memory trick: 0 keeps the left folder, 1 keeps the right folder, unknown merges both, and only the path upward ever needs a second look.

---

# Practice in the code editor

## Problem

2^k teams participate in a playoff tournament. The tournament consists of 2^k - 1 games, held as follows. First, the teams are split into pairs: team 1 plays against team 2, team 3 plays against team 4 (exactly in this order), and so on, so 2^(k-1) games are played in that phase. When a team loses a game it is eliminated, and every game eliminates one team (there are no ties). After that, 2^(k-1) teams remain. If only one team remains, it is the champion; otherwise 2^(k-2) games are played: in the first of them, the winner of "1 vs 2" plays the winner of "3 vs 4", then the winner of "5 vs 6" plays the winner of "7 vs 8", and so on. This repeats until only one team remains.

So the games are numbered in chronological order: first all games of the first round from left to right, then all games of the second round from left to right, and so on, with the final last. For k = 3 the order is 1 vs 2, 3 vs 4, 5 vs 6, 7 vs 8, then the two semifinals, then the final.

The string s of 2^k - 1 characters describes the results of the games in chronological order:
- if s_i is 0, the team with the lower index wins the i-th game;
- if s_i is 1, the team with the greater index wins the i-th game;
- if s_i is ?, the result of the i-th game is unknown (either team could win).

Let f(s) be the number of possible winners of the tournament. A team i is a possible winner if every ? can be replaced with 0 or 1 so that team i becomes the champion.

You are given the initial string s and q queries. Each query is "p c": replace s_p with the character c, and print f(s). Changes are permanent and affect later queries.

Input format: The first line contains k. The second line contains the string s. The third line contains q. Each of the next q lines contains an integer p (1-based) and a character c (0, 1 or ?).

Output format: Print q lines; the i-th line is f(s) after the i-th query.

## Examples

**Example 1**

```
Input:  k = 3, s = "0110?11", queries = [(5,"1"), (6,"?"), (7,"?"), (1,"?"), (5,"?"), (1,"1")]
Output: 1
2
3
3
5
4
```

After the first query s = "0110111". Round one winners: 1, 4, 6, 7. Game 5 (1 vs 4) goes to 4, game 6 (6 vs 7) goes to 7, and the final (4 vs 7) goes to 7. Only one team can win, so 1. Each later query opens or closes more games, giving 2, 3, 3, 5 and 4.
**Example 2**

```
Input:  k = 1, s = "?", queries = [(1,"0")]
Output: 1
```

There are two teams and one game. After the query s = "0", so team 1 (the lower index) wins and there is exactly 1 possible winner.
**Example 3**

```
Input:  k = 1, s = "0", queries = [(1,"?"), (1,"1")]
Output: 2
1
```

After the first query the only game is unknown, so both teams can win: 2. After the second query team 2 wins for sure: 1.

## Constraints

- `1 <= k <= 18`
- `s has length 2^k - 1 and consists of 0, 1 and ?`
- `1 <= q <= 2 * 10^5`
- `1 <= p <= 2^k - 1`
- `c is 0, 1 or ?`

## Hints

<details><summary>Hint 1</summary>

Build a complete binary tree of games matching the bracket structure, with 2^k - 1 internal nodes.

</details>

<details><summary>Hint 2</summary>

A game's possible winner count is the left child's count if the result is 0, the right child's count if 1, or the sum of both if unknown.

</details>

<details><summary>Hint 3</summary>

A point update only affects the changed game and its ancestors up to the final, so only recompute that short path each query.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int k;
    cin >> k;

    // Write your solution here.
    // Build the bracket's counts bottom up, then update only the ancestor path per query.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int k = Integer.parseInt(sc.nextLine().trim());

        // Write your solution here.
        // Build the bracket's counts bottom up, then update only the ancestor path per query.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split("\n")
    idx = 0
    k = int(data[idx]); idx += 1

    # Write your solution here.
    # Build the bracket's counts bottom up, then update only the ancestor path per query.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const k = parseInt(lines[0], 10);

// Write your solution here.
// Build the bracket's counts bottom up, then update only the ancestor path per query.

```

## Sample test cases

**Test 1**

Input:

```
3
0110?11
6
5 1
6 ?
7 ?
1 ?
5 ?
1 1
```

Expected output:

```
1
2
3
3
5
4
```

