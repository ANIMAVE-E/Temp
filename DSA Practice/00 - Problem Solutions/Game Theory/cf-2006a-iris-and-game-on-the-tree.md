# Iris and Game on the Tree

Difficulty: **Intermediate** · Level 3 · 16 min read · Tags: Trees, Game Theory, Combinatorics, Codeforces · Category: Game Theory

> A tree filling game that telescopes down to a five number counting problem once you see what the scoring rule truly depends on.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2006a-iris-and-game-on-the-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2006a-iris-and-game-on-the-tree

## Problem Statement

## Problem Statement

Iris has a tree rooted at vertex 1. Every vertex holds a value of 0, 1, or a question mark for values not decided yet. For a leaf, form the string of values on the path from the root down to that leaf. The weight of the leaf is the number of times the substring 10 appears in that string minus the number of times 01 appears.

The score of the tree is the count of leaves whose weight is not zero. Iris and Dora fill in the question marks one at a time, Iris first, each turn choosing any remaining unknown vertex and setting it to 0 or 1. Iris wants the final score as large as possible, Dora wants it as small as possible. Find the score under optimal play from both sides.

| Constraint | Value |
|---|---|
| Number of vertices n | 2 to 10^5 |
| Sum of n over all test cases | up to 2 times 10^5 |
| Vertex values | 0, 1, or ? |

> **Note**
> 
> Vertex 1 is the root and is never treated as a leaf, even if it only has one child.

## Pattern Detection

## Pattern Detection

A game where two players alternately fill in blanks on a tree, one maximizing and one minimizing some final score, is a combinatorial game with optimal alternating play. The first move is to understand what the scoring rule actually depends on before thinking about any strategy.

The weight formula, count of 10 minus count of 01 along a path string, looks like it depends on the entire path. Counting adjacent pairs directly would need work proportional to the path length for every leaf, which is wasteful and also hides the real structure.

![Telescoping the 10 and 01 counts along a path](../images/cf-2006a-iris-and-game-on-the-tree/1786260062418-177983317.png)

*Every interior transition in the path string cancels against its neighbor, leaving only the first and last values.*

- Counting adjacent pair patterns along a path is a strong hint to look for a telescoping identity instead of a direct scan.
- A game about filling blanks on a tree, where the payoff turns out to depend on very few vertices, becomes a much smaller combinatorial game once you find which vertices actually matter.

## Understand the Problem

## Understand the Problem

![A small tree with a computed leaf weight](../images/cf-2006a-iris-and-game-on-the-tree/1786260064212-437307764.png)

*The weight of a leaf is computed from the full path string down to it.*

Write the path from root to a leaf as a sequence of 0s and 1s, one value per vertex on that path. Each adjacent pair in that sequence is either 10, 01, or a repeated digit. The weight is how many more 10 pairs than 01 pairs appear.

Look at the sum of pair contributions as you walk down the path. Going from a value of 1 to a value of 0 is a 10 pair and drops the running value by 1. Going from 0 to 1 is a 01 pair and raises the running value by 1. A repeated digit changes nothing. Every step you take either raises or lowers a running total by exactly the amount the pattern contributes, so summing all the steps telescopes down to just the difference between where you started and where you ended.

> **The key identity**
> 
> Weight of a leaf equals its root value minus its own value, so it is always 1, 0, or negative 1. It is non zero exactly when the leaf's value differs from the root's value.

## Understand with Examples

## Understand with Examples

### Confirming the identity

Take the string 10110 from the problem statement. It has two 10 pairs and one 01 pair, giving weight 1. The first character is 1 and the last is 0, and 1 minus 0 is also 1. Take 101, weight is 1 minus 1 equals 0 by direct counting, and the first and last characters are both 1, giving 1 minus 1 equals 0 as well. The identity checks out both times.

### Only the root and the leaves matter

![Root and leaves are the only vertices that matter](../images/cf-2006a-iris-and-game-on-the-tree/1786260065847-145010512.png)

*Every vertex that is neither the root nor a leaf can be ignored when scoring the tree.*

Since a leaf's contribution depends only on the root's value and that leaf's own value, no vertex in between the root and a leaf changes anything. A player forced to fill in one of those interior vertices is making a completely neutral move.

### Walking through a full game

Take a star shaped tree with root 1 connected to vertices 2, 3, and 4, where vertex 2 also connects onward, and the starting string is question marks everywhere except leaf 4 is fixed to 0. Iris sets leaf 3 to 1 right away, since that immediately locks in one guaranteed mismatch once the root ends up different from it. Dora responds by fixing the root to 0, matching leaf 4 and neutralizing it, while leaf 3 stays a mismatch since it is 1. The last question mark is an interior vertex, a throwaway move for whoever takes it.

![A full play through of a small game](../images/cf-2006a-iris-and-game-on-the-tree/1786260067498-775081004.png)

*Iris locks in a mismatch on a leaf, Dora locks the root to cancel the other leaf, the filler vertex changes nothing.*

Final score is 1, matching the official answer for this case.

## How Should We Think?

## How Should We Think?

Once weight only depends on root value versus leaf value, classify every leaf into one of three buckets: already fixed to 0, already fixed to 1, or still unknown. Also count how many non-leaf, non-root vertices are still unknown, since those are pure filler moves that never change the score no matter who sets them or what value they get.

- If the root's value is already fixed, the game is a straightforward tug of war over the unknown leaves. Iris wants to set each one to the value that differs from the root, Dora wants to set it to match. Both sides always prefer to spend a turn on a leaf rather than a filler vertex, since a leaf changes the score and a filler vertex never does.
- If the root's value is still unknown, whoever sets it gets to choose which existing fixed value becomes the winning side. This turns the very first meaningful decision of the game into a fight over the root itself, not just the leaves.

> 💡 **Think about it**
> 
> If Iris grabs the root before anyone touches a leaf, she can lock in a baseline score equal to however many fixed leaves already hold the less common value, since she'll set the root to that minority value and immediately turn every majority leaf into a mismatch. What does that cost her though, in terms of who moves first among the remaining unknown leaves?

Grabbing the root first is a real move, it uses up a turn. So the player who does not grab it gets to move first in whatever fight remains over the unknown leaves. Work out how that shifts the usual first mover advantage before writing any formula.

## Brute Force Solution

## Brute Force Solution

Before trusting any shortcut, solve the actual game directly. A state is the current tree with some vertices fixed and some still question marks, together with whose turn it is.

![Minimax search over the tree filling game](../images/cf-2006a-iris-and-game-on-the-tree/1786260069240-419491951.png)

*Iris maximizes over her choices, Dora minimizes over hers, recursing down to a fully filled tree.*

**python**

```python
def brute_force(values, adj, root, is_iris_turn):
    remaining = [v for v in values if values[v] == '?']
    if not remaining:
        return score_of(values, adj, root)
    results = []
    for v in remaining:
        for choice in ('0', '1'):
            new_values = dict(values)
            new_values[v] = choice
            results.append(brute_force(new_values, adj, root, not is_iris_turn))
    return max(results) if is_iris_turn else min(results)
```

score_of walks every leaf, rebuilds the path to the root, computes the weight directly from the 10 and 01 counts, and counts how many leaves end up non-zero. This is slow, but it is exactly correct, and it is the reference we check every shortcut against.

## Analyze the Brute Force

## Analyze the Brute Force

Every unknown vertex can be set to 0 or 1, so the branching factor at each move is twice the number of remaining question marks. With k unknown vertices, the number of leaves in this search tree grows like k factorial times a power of 2, since each move both removes a vertex from the pool and offers two choices.

| Piece of the cost | Size |
|---|---|
| Unknown vertices k | up to n |
| Branching per move | 2 times remaining unknown count |
| Total search tree size | grows super exponentially in k |

> **Why this fails at scale**
> 
> This is only usable for trees with a handful of vertices, exactly what it was used for here, to validate the closed form rule before trusting it on the real constraints of n up to 10^5.

## Optimize the Solution

## Optimize the Solution

Reduce the whole game to five numbers: c0 and c1, the leaves already fixed to 0 and to 1, q, the leaves still unknown, m, the non-leaf non-root vertices still unknown, and the root's own value, which is 0, 1, or unknown.

### Case 1: the root is already fixed

Say the root is 0. Every fixed leaf valued 1 already counts. Every unknown leaf is a straight tug of war, Iris wants it to become 1, Dora wants it to become 0, and both always prefer a leaf move over a filler move. With Iris going first among q identical valuable leaves, she claims the ceiling of q over 2 of them.

| Root value | Formula |
|---|---|
| Root is 0 | score = c1 + ceil(q / 2) |
| Root is 1 | score = c0 + ceil(q / 2) |

### Case 2: the root is still unknown

If c0 and c1 are not equal, Iris's best opening move is to grab the root herself and set it to the minority fixed value, locking in max(c0, c1) mismatches immediately from the already fixed leaves.

![Iris trades her first move for the root](../images/cf-2006a-iris-and-game-on-the-tree/1786260070826-116196631.png)

*Claiming the root locks the baseline but hands the first move among the unknown leaves to the other player.*

That move cost her the first pick among the unknown leaves, so Dora effectively goes first in that remaining fight, and Iris ends up with only the floor of q over 2 of them instead of the ceiling.

If c0 and c1 are exactly tied, grabbing the root locks in no advantage by itself, since either value gives the same baseline. Here the fight shifts to who gets stuck making that throwaway root move. A spare filler vertex lets a player shift the parity of who is forced to take it, which only matters when both the unknown leaf count and the filler count are odd, giving one extra point on top of the tied baseline plus floor of q over 2.

| Root state | Formula |
|---|---|
| Unknown, c0 not equal to c1 | score = max(c0, c1) + floor(q / 2) |
| Unknown, c0 equals c1 | score = c0 + floor(q / 2), plus 1 more only when q is odd and m is odd |

## Optimized Solution

## Optimized Solution

![The full decision flow for the optimized formula](../images/cf-2006a-iris-and-game-on-the-tree/1786260072524-219227175.png)

*Classify the leaves, check whether the root is fixed, then check whether the fixed leaf counts tie.*

One pass over the vertices is enough to get c0, c1, q, m, and the root's state. Then a handful of comparisons picks the right formula.

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    scanf("%d", &t);
    while (t--) {
        int n;
        scanf("%d", &n);
        vector<int> deg(n + 1, 0);
        for (int i = 0; i < n - 1; i++) {
            int u, v;
            scanf("%d %d", &u, &v);
            deg[u]++;
            deg[v]++;
        }
        char buf[100005];
        scanf("%s", buf);

        long long c0 = 0, c1 = 0, q = 0, m = 0;
        char root = buf[0];
        for (int v = 2; v <= n; v++) {
            char val = buf[v - 1];
            bool isLeaf = (deg[v] == 1);
            if (isLeaf) {
                if (val == '0') c0++;
                else if (val == '1') c1++;
                else q++;
            } else if (val == '?') {
                m++;
            }
        }

        long long score;
        if (root == '0') {
            score = c1 + (q + 1) / 2;
        } else if (root == '1') {
            score = c0 + (q + 1) / 2;
        } else if (c0 != c1) {
            score = max(c0, c1) + q / 2;
        } else {
            score = c0 + q / 2;
            if (q % 2 == 1 && m % 2 == 1) score += 1;
        }
        printf("%lld\n", score);
    }
    return 0;
}
```

**java**

```java
import java.util.*;
import java.io.*;

public class Main {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        int t = Integer.parseInt(br.readLine().trim());
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = Integer.parseInt(br.readLine().trim());
            int[] deg = new int[n + 1];
            for (int i = 0; i < n - 1; i++) {
                StringTokenizer st = new StringTokenizer(br.readLine());
                int u = Integer.parseInt(st.nextToken());
                int v = Integer.parseInt(st.nextToken());
                deg[u]++;
                deg[v]++;
            }
            String s = br.readLine().trim();

            long c0 = 0, c1 = 0, q = 0, m = 0;
            char root = s.charAt(0);
            for (int v = 2; v <= n; v++) {
                char val = s.charAt(v - 1);
                boolean isLeaf = deg[v] == 1;
                if (isLeaf) {
                    if (val == '0') c0++;
                    else if (val == '1') c1++;
                    else q++;
                } else if (val == '?') {
                    m++;
                }
            }

            long score;
            if (root == '0') {
                score = c1 + (q + 1) / 2;
            } else if (root == '1') {
                score = c0 + (q + 1) / 2;
            } else if (c0 != c1) {
                score = Math.max(c0, c1) + q / 2;
            } else {
                score = c0 + q / 2;
                if (q % 2 == 1 && m % 2 == 1) score += 1;
            }
            sb.append(score).append("\n");
        }
        System.out.print(sb);
    }
}
```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n = int(data[idx]); idx += 1
        deg = [0] * (n + 1)
        for _ in range(n - 1):
            u, v = int(data[idx]), int(data[idx + 1])
            idx += 2
            deg[u] += 1
            deg[v] += 1
        s = data[idx]; idx += 1

        c0 = c1 = q = m = 0
        root = s[0]
        for v in range(2, n + 1):
            val = s[v - 1]
            is_leaf = deg[v] == 1
            if is_leaf:
                if val == '0':
                    c0 += 1
                elif val == '1':
                    c1 += 1
                else:
                    q += 1
            elif val == '?':
                m += 1

        if root == '0':
            score = c1 + (q + 1) // 2
        elif root == '1':
            score = c0 + (q + 1) // 2
        elif c0 != c1:
            score = max(c0, c1) + q // 2
        else:
            score = c0 + q // 2
            if q % 2 == 1 and m % 2 == 1:
                score += 1
        out.append(str(score))

    print("\n".join(out))

main()
```

Reading the edges only to compute degrees, then one scan of the value string, gives every count needed. No recursion, no tree walk, no rooting step at all.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

The optimized solution is already linear in the number of vertices, reading each edge once and each character of the value string once, so it cannot get faster in an asymptotic sense.

The genuinely useful simplification already happened earlier though: a vertex is a leaf exactly when its degree is 1 and it is not the root, and that is a fact you get directly from counting edges, with no need to build adjacency lists, root the tree, or run any breadth first or depth first traversal at all. Many game or scoring problems on trees look like they need a traversal, but if the payoff only depends on degree information, skip the traversal machinery entirely.

> **Note**
> 
> Watch specifically for vertex 1 itself. It is excluded from being a leaf by the problem statement even if its degree happens to be 1, so it must be handled separately from the general degree check.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for n up to 10^5? |
|---|---|---|---|
| Brute force minimax over all fillings | super exponential in the number of blanks | exponential | No, only tiny trees |
| Degree counting plus closed form | O(n) per test case | O(n) per test case | Yes, comfortably |

The gap comes from realizing the payoff collapses onto five integers, turning a search over an enormous space of tree fillings into a single pass and a handful of comparisons.

## Key Takeaways

## Key Takeaways

- A pattern counting the occurrences of adjacent pair types along a path is a strong signal to look for a telescoping sum instead of scanning every pair.
- In a game with a scoring rule, always ask which vertices the payoff actually depends on before thinking about strategy. Vertices that never affect the outcome are just filler moves.
- When one side's first move can lock in a large fixed advantage, check whether spending that move changes who effectively goes first in whatever fight remains.
- Exact ties in a combinatorial game are often decided by parity tricks involving spare, otherwise irrelevant moves, rather than by the main quantities being fought over.
- A problem that looks like it needs recursion or a full tree traversal sometimes only needs simple counts like vertex degrees, once you know exactly what the answer depends on.

## Final Summary

## Final Summary

The weight of a leaf telescopes down to just its root value minus its own value, so the whole score depends only on the root and the leaves, never on interior vertices. That turns a tree filling game into a small counting game over five numbers, how many leaves are fixed to each value, how many leaves are unknown, how many filler vertices are unknown, and whether the root itself is fixed.

When the root is fixed, it is a plain alternating grab for the unknown leaves. When the root is unknown, the first meaningful fight is over who sets it, and that trade of the first move changes who leads the fight over the remaining leaves, with a further parity twist exactly when the fixed leaf counts are tied.

---

The lesson worth keeping is to always chase the payoff back to the smallest set of quantities it truly depends on. Once that reduction is done, most of these alternating games turn into direct formulas rather than searches.

---

# Practice in the code editor

## Problem

Iris has a tree rooted at vertex 1. Each vertex has a value of 0 or 1.

Consider a leaf of the tree (vertex 1 is never considered a leaf, even if it has degree 1) and define its weight. Write down the values of the vertices on the path from the root to this leaf as a string. The weight of the leaf is the number of occurrences of the substring 10 in this string minus the number of occurrences of the substring 01. For example, if the path gives the string 10110, then 10 occurs twice and 01 once, so the weight is 2 - 1 = 1. The string 101 gives weight 1 - 1 = 0.

The score of the tree is the number of leaves with non-zero weight.

The values of some vertices are not decided yet and are given as ?. Iris and Dora play a game: on each turn the current player chooses any remaining vertex with value ? and changes its value to 0 or 1. Iris moves first, and the game continues until no vertex has value ?. Iris wants to maximize the score of the tree and Dora wants to minimize it.

Assuming both play optimally, determine the final score of the tree.

Input format: The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n, the number of vertices. Each of the next n - 1 lines contains two integers u and v describing an edge of the tree. The last line contains a string s of length n consisting of the characters 0, 1 and ?, where the i-th character is the value of vertex i.

Output format: For each test case print one line with a single integer, the final score of the tree.

## Examples

**Example 1**

```
Input:  t = 1
n = 4, edges = [[1, 2], [1, 3], [1, 4]], s = "0??1"
Output: 2
```

The root has value 0 and the leaves are 2, 3 and 4. Leaf 4 has path string 01 with weight -1, so it already counts. Iris sets vertex 2 to 1, making its weight -1 as well. Dora then sets vertex 3 to 0, giving the path string 00 with weight 0. The final score is 2.
**Example 2**

```
Input:  t = 6
n = 4, edges = [[1, 2], [1, 3], [4, 1]], s = "0101"
n = 4, edges = [[1, 2], [3, 2], [2, 4]], s = "???0"
n = 5, edges = [[1, 2], [1, 3], [2, 4], [2, 5]], s = "?1?01"
n = 6, edges = [[1, 2], [2, 3], [3, 4], [5, 3], [3, 6]], s = "?0????"
n = 5, edges = [[1, 2], [1, 3], [1, 4], [1, 5]], s = "11?1?"
n = 2, edges = [[2, 1]], s = "??"
Output: 2
1
1
2
1
0
```

Test 1: there is no ?. The leaves 2, 3 and 4 have path strings 01, 00 and 01 with weights -1, 0 and -1, so the score is 2. Test 6: both vertices are ?. Whichever vertex Iris fills, Dora gives the other vertex the same value, the path string is 00 or 11 with weight 0, and the score is 0. The other tests give 1, 1, 2 and 1.

## Constraints

- `1 <= t <= 5 * 10^4`
- `2 <= n <= 10^5`
- `1 <= u, v <= n, and the edges form a tree`
- `s consists only of the characters 0, 1 and ?`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Work out what the weight of a leaf reduces to as a function of just the root's value and that leaf's own value.

</details>

<details><summary>Hint 2</summary>

Once you know that, figure out which vertices in the tree can never affect the final score at all.

</details>

<details><summary>Hint 3</summary>

Separate the leaves into three groups, fixed to 0, fixed to 1, and unknown, and separately count the unknown vertices that are neither the root nor a leaf.

</details>

<details><summary>Hint 4</summary>

Handle the case where the root's value is already fixed first, it is the simpler of the two, then work out what changes when the root itself is still unknown.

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
        int n;
        cin >> n;
        vector<int> deg(n + 1, 0);
        for (int i = 0; i < n - 1; i++) {
            int u, v;
            cin >> u >> v;
            deg[u]++;
            deg[v]++;
        }
        string s;
        cin >> s;
        // TODO: classify leaves as fixed 0, fixed 1, or unknown, count
        // unknown filler vertices, and decide the final score.
        cout << 0 << "\n";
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
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] deg = new int[n + 1];
            for (int i = 0; i < n - 1; i++) {
                int u = sc.nextInt(), v = sc.nextInt();
                deg[u]++;
                deg[v]++;
            }
            String s = sc.next();
            // TODO: classify leaves as fixed 0, fixed 1, or unknown, count
            // unknown filler vertices, and decide the final score.
            sb.append(0).append("\n");
        }
        System.out.print(sb);
    }
}

```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n = int(data[idx]); idx += 1
        deg = [0] * (n + 1)
        for _ in range(n - 1):
            u, v = int(data[idx]), int(data[idx + 1])
            idx += 2
            deg[u] += 1
            deg[v] += 1
        s = data[idx]; idx += 1
        # TODO: classify leaves as fixed 0, fixed 1, or unknown, count
        # unknown filler vertices, and decide the final score.
        out.append("0")
    print("\n".join(out))

main()

```

**javascript**

```javascript
const lines = require("fs").readFileSync("/dev/stdin", "utf8").split(/\s+/);
let idx = 0;
const t = Number(lines[idx++]);
const out = [];
for (let tc = 0; tc < t; tc++) {
  const n = Number(lines[idx++]);
  const deg = new Array(n + 1).fill(0);
  for (let i = 0; i < n - 1; i++) {
    const u = Number(lines[idx++]), v = Number(lines[idx++]);
    deg[u]++;
    deg[v]++;
  }
  const s = lines[idx++];
  // TODO: classify leaves as fixed 0, fixed 1, or unknown, count
  // unknown filler vertices, and decide the final score.
  out.push("0");
}
console.log(out.join("\n"));

```

## Sample test cases

**Test 1**

Input:

```
6
4
1 2
1 3
4 1
0101
4
1 2
3 2
2 4
???0
5
1 2
1 3
2 4
2 5
?1?01
6
1 2
2 3
3 4
5 3
3 6
?0????
5
1 2
1 3
1 4
1 5
11?1?
2
2 1
??
```

Expected output:

```
2
1
1
2
1
0
```

