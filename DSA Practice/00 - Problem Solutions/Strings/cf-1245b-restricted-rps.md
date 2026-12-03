# Restricted RPS

Difficulty: **Beginner** · Level 1 · 12 min read · Tags: Greedy, Strings, Constructive Algorithms, Codeforces · Category: Strings

> A constructive greedy problem: matching fixed counts of rock, paper, scissors moves against a known opponent sequence to guarantee the most wins.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1245b-restricted-rps  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1245b-restricted-rps

## Problem Statement

## Problem Statement

Alice and Bob play rock paper scissors n times. Alice already knows Bob's entire sequence of moves in advance, given as a string of R, P, and S characters. Alice must play rock exactly a times, paper exactly b times, and scissors exactly c times, where a plus b plus c equals n, but she may choose which hand she plays on which turn.

Alice wins the match if she beats Bob in at least half of the n hands, rounded up. Determine whether Alice can arrange her moves to win, and if she can, produce one winning arrangement.

| Constraint | Value |
|---|---|
| Number of hands n | 1 to 100 |
| Counts a, b, c | nonnegative, summing to n |
| Test cases per input | up to 100 |

> **Note**
> 
> Rock beats scissors, paper beats rock, and scissors beat paper. A tie, where both play the same hand, never counts as a win for Alice.

## Pattern Detection

## Pattern Detection

Alice has complete knowledge of Bob's sequence ahead of time, and each individual hand is judged completely independently of every other hand. Whenever one side has full information and each round is scored on its own, the natural approach is to figure out the single best response for each situation and then just count how many times you can afford to use it.

![Reducing the problem to counts instead of sequences](../images/cf-1245b-restricted-rps/1786229348461-308649191.png)

*Only the counts of each of Bob's moves and each of Alice's available moves matter, not their order.*

- Beating a specific hand always takes exactly one specific counter hand, so this is really a matching problem between Bob's move counts and Alice's move counts.
- The order the hands are played in never changes how many wins are possible, only which specific slot each move lands in.

## Understand the Problem

## Understand the Problem

![The three winning matchups](../images/cf-1245b-restricted-rps/1786229350666-195955133.png)

*Each of Bob's moves has exactly one move that beats it.*

Count how many times Bob plays rock, paper, and scissors, call these countR, countP, and countS. To beat a rock, Alice needs paper. To beat a paper, Alice needs scissors. To beat a scissors, Alice needs rock.

Alice can win against at most min(b, countR) of Bob's rocks, since she is limited by whichever is smaller, how many papers she has or how many rocks Bob played. The same logic applies to the other two matchups.

> **Note**
> 
> The maximum number of hands Alice can possibly win is the sum of these three minimums. If that sum already falls short of the needed threshold, no arrangement of her moves can save her.

## Understand with Examples

## Understand with Examples

Take the first official example: n = 3, a = 1, b = 1, c = 1, and Bob plays R P S.

![Matching Alice's moves against Bob's](../images/cf-1245b-restricted-rps/1786229352787-885320397.png)

*One rock, one paper, one scissors on each side lines up into three clean wins.*

- Bob's rock is beaten by paper, and Alice has exactly one paper available.
- Bob's paper is beaten by scissors, and Alice has exactly one scissors available.
- Bob's scissors is beaten by rock, and Alice has exactly one rock available.

All three hands can be wins, comfortably above the 2 needed out of 3. One valid answer is PSR: paper against Bob's rock, scissors against Bob's paper, rock against Bob's scissors.

In the second example, n = 3, a = 3, b = 0, c = 0, Bob still plays R P S, but Alice only has rocks to work with. Rock only beats scissors, and Bob plays scissors just once, so Alice can win at most 1 hand out of the 2 needed. The answer is NO.

## How Should We Think?

## How Should We Think?

Compute the maximum possible wins directly: min(b, countR) plus min(c, countP) plus min(a, countS). Compare that total against the needed threshold, n plus 1, divided by 2, using integer division to get the ceiling.

> 💡 **Think about it**
> 
> If the maximum win count clears the threshold, you still need to actually build a valid move string using exactly a rocks, b papers, and c scissors. After spending the winning moves, what should happen to whatever is left over of a, b, and c?

- For every position where Bob plays rock, use a paper if any remain to win that hand.
- For every position where Bob plays paper, use a scissors if any remain.
- For every position where Bob plays scissors, use a rock if any remain.
- Once no more winning moves are available for a position, whatever moves remain in a, b, or c can go anywhere left over, since they no longer affect whether Alice already has enough wins.

## Brute Force Solution

## Brute Force Solution

Try every distinct arrangement of a rocks, b papers, and c scissors across the n positions, and count how many beat Bob for each arrangement.

![Searching over every possible arrangement](../images/cf-1245b-restricted-rps/1786229354852-594514968.png)

*Every distinct arrangement of Alice's fixed move counts is checked until one clears the win threshold.*

**python**

```python
from itertools import permutations

def brute_force(n, a, b, c, bob):
    moves = ['R'] * a + ['P'] * b + ['S'] * c
    beats = {'P': 'R', 'S': 'P', 'R': 'S'}
    threshold = (n + 1) // 2
    for perm in set(permutations(moves)):
        wins = sum(1 for i in range(n) if beats[perm[i]] == bob[i])
        if wins >= threshold:
            return "".join(perm)
    return None
```

This checks every distinct way to place Alice's fixed set of moves, which is correct but grows enormous even for modest n.

## Analyze the Brute Force

## Analyze the Brute Force

| Piece of the cost | Size |
|---|---|
| Distinct arrangements of a, b, c moves | up to n! divided by (a! b! c!) |
| Work per arrangement | O(n) |
| With n up to 100 | astronomically large |

> **Why this fails at scale**
> 
> Even a modest n like 20 already produces billions of distinct arrangements, and the problem allows n up to 100. This only ever works as a tiny sanity check, exactly what it was used for here.

## Optimize the Solution

## Optimize the Solution

Skip searching over arrangements entirely. Count Bob's moves, compute the maximum possible wins directly from the three minimums, and compare against the threshold. If it clears the bar, build one winning arrangement greedily in a single pass.

![Deciding feasibility before building anything](../images/cf-1245b-restricted-rps/1786229357020-35585027.png)

*Compute the guaranteed win count directly from counts, then only build an arrangement if it is enough.*

- Count countR, countP, countS from Bob's string.
- Compute possible wins as min(b, countR) plus min(c, countP) plus min(a, countS).
- If possible wins is less than the ceiling of n over 2, print NO immediately, no need to build anything.
- Otherwise, scan Bob's string once. At each position, use the matching counter move if any of that type remain, decrementing its count. Once a counter move type runs out, positions of that kind fall back to any remaining letter, in any order.

## Optimized Solution

## Optimized Solution

Two linear passes over the string: one to count, one to build the answer.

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
        int a, b, c;
        cin >> a >> b >> c;
        string s;
        cin >> s;

        int countR = 0, countP = 0, countS = 0;
        for (char ch : s) {
            if (ch == 'R') countR++;
            else if (ch == 'P') countP++;
            else countS++;
        }

        int wins = min(b, countR) + min(c, countP) + min(a, countS);
        int need = (n + 1) / 2;

        if (wins < need) {
            cout << "NO\n";
            continue;
        }

        int remA = a, remB = b, remC = c;
        string answer(n, ' ');
        for (int i = 0; i < n; i++) {
            if (s[i] == 'R' && remB > 0) { answer[i] = 'P'; remB--; }
            else if (s[i] == 'P' && remC > 0) { answer[i] = 'S'; remC--; }
            else if (s[i] == 'S' && remA > 0) { answer[i] = 'R'; remA--; }
        }
        for (int i = 0; i < n; i++) {
            if (answer[i] == ' ') {
                if (remA > 0) { answer[i] = 'R'; remA--; }
                else if (remB > 0) { answer[i] = 'P'; remB--; }
                else { answer[i] = 'S'; remC--; }
            }
        }

        cout << "YES\n" << answer << "\n";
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
        StringBuilder out = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            int a = sc.nextInt(), b = sc.nextInt(), c = sc.nextInt();
            String s = sc.next();

            int countR = 0, countP = 0, countS = 0;
            for (char ch : s.toCharArray()) {
                if (ch == 'R') countR++;
                else if (ch == 'P') countP++;
                else countS++;
            }

            int wins = Math.min(b, countR) + Math.min(c, countP) + Math.min(a, countS);
            int need = (n + 1) / 2;

            if (wins < need) {
                out.append("NO\n");
                continue;
            }

            int remA = a, remB = b, remC = c;
            char[] answer = new char[n];
            for (int i = 0; i < n; i++) {
                if (s.charAt(i) == 'R' && remB > 0) { answer[i] = 'P'; remB--; }
                else if (s.charAt(i) == 'P' && remC > 0) { answer[i] = 'S'; remC--; }
                else if (s.charAt(i) == 'S' && remA > 0) { answer[i] = 'R'; remA--; }
            }
            for (int i = 0; i < n; i++) {
                if (answer[i] == '\0') {
                    if (remA > 0) { answer[i] = 'R'; remA--; }
                    else if (remB > 0) { answer[i] = 'P'; remB--; }
                    else { answer[i] = 'S'; remC--; }
                }
            }

            out.append("YES\n").append(new String(answer)).append("\n");
        }
        System.out.print(out);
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
        a, b, c = int(data[idx]), int(data[idx+1]), int(data[idx+2])
        idx += 3
        s = data[idx]; idx += 1

        count_r = s.count('R')
        count_p = s.count('P')
        count_s = s.count('S')

        wins = min(b, count_r) + min(c, count_p) + min(a, count_s)
        need = (n + 1) // 2

        if wins < need:
            out.append("NO")
            continue

        rem_a, rem_b, rem_c = a, b, c
        answer = [''] * n
        for i in range(n):
            if s[i] == 'R' and rem_b > 0:
                answer[i] = 'P'; rem_b -= 1
            elif s[i] == 'P' and rem_c > 0:
                answer[i] = 'S'; rem_c -= 1
            elif s[i] == 'S' and rem_a > 0:
                answer[i] = 'R'; rem_a -= 1

        for i in range(n):
            if answer[i] == '':
                if rem_a > 0:
                    answer[i] = 'R'; rem_a -= 1
                elif rem_b > 0:
                    answer[i] = 'P'; rem_b -= 1
                else:
                    answer[i] = 'S'; rem_c -= 1

        out.append("YES")
        out.append("".join(answer))

    print("\n".join(out))

main()
```

The first pass counts Bob's moves and checks feasibility, the second pass places winning moves where possible and fills the rest with whatever is left.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

Two linear passes over a string of length at most 100 is already about as fast as this problem can get, and with only up to 100 test cases the whole solution finishes essentially instantly.

One small simplification is possible: the feasibility check and the construction can be merged into a single pass by first counting Bob's moves, then immediately building the answer and only checking the win threshold once construction finishes, since counting wins as they are placed costs nothing extra. This does not change the overall complexity, just trims the code slightly.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for n up to 100? |
|---|---|---|---|
| Brute force over arrangements | up to n! divided by (a! b! c!) | O(n) | No, explodes even for small n |
| Greedy count and place | O(n) | O(n) | Yes, instantly |

Once the problem is seen as matching counts of moves rather than searching over sequences, the solution collapses from a combinatorial search down to two simple scans.

## Key Takeaways

## Key Takeaways

- When one side has full advance knowledge of the other side's moves and each round scores independently, compute the best possible outcome per matchup and sum it, rather than searching over orderings.
- A win threshold that only depends on totals, not on which specific rounds are won, means order never matters for feasibility, only for actually constructing a valid answer afterward.
- Separate feasibility from construction: check whether success is even possible using simple counts first, then only build the full answer if it is worth building.
- Leftover resources that no longer affect the outcome can be placed anywhere, which is often the simplest way to finish a constructive greedy solution.

## Final Summary

## Final Summary

Since Alice knows Bob's whole sequence ahead of time and each hand is scored on its own, the maximum number of hands she can win only depends on counts: how many of Bob's rocks, papers, and scissors she can afford to counter given her own supply of a, b, and c.

Comparing that maximum against the required threshold decides YES or NO in O(n) time, and a second linear pass constructs one valid winning sequence by placing counter moves first and filling whatever remains afterward.

---

The habit worth keeping is recognizing when full information plus independent scoring per round reduces a sequencing problem down to simple counting, well before reaching for anything resembling a search over orderings.

---

# Practice in the code editor

## Problem

Let n be a positive integer, and let a, b, c be non-negative integers with a + b + c = n.

Alice and Bob are going to play rock-paper-scissors n times. Alice knows the sequence of hands that Bob will play. However, Alice has to play rock exactly a times, paper exactly b times and scissors exactly c times.

Alice wins if she beats Bob in at least ceil(n / 2) hands (n / 2 rounded up); otherwise Alice loses. In rock-paper-scissors, rock beats scissors, paper beats rock, and scissors beat paper. Given Bob's sequence and the numbers a, b, c, determine whether Alice can win, and if so, find a sequence of hands she can use.

Codeforces accepts any winning sequence, but this judge compares your output with one fixed answer, so build exactly this one. Go through Bob's hands from left to right; whenever Alice still has the hand that beats Bob's current hand (paper against R, scissors against P, rock against S), she plays it there. If the number of these wins is less than ceil(n / 2), the answer is NO. Otherwise fill every remaining round, from left to right, with Alice's remaining hands, using up the rocks first, then the papers, then the scissors.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of three lines: the first contains n, the second contains a, b and c, and the third contains a string s of length n made of the characters R, P and S, where the i-th character is Bob's i-th hand.

Output format: For each test case print NO if Alice cannot win. Otherwise print YES and, on the next line, a string of n characters R, P and S with exactly a R's, b P's and c S's, Alice's hands.

## Examples

**Example 1**

```
Input:  t = 2: (n = 3, a = 1, b = 1, c = 1, s = "RPS"), (n = 3, a = 3, b = 0, c = 0, s = "RPS")
Output: YES
PSR
NO
```

In the first test Alice answers R with paper, P with scissors and S with rock, winning all 3 >= 2 hands, so she plays PSR. In the second test she only has rocks, which beat only Bob's single S, so she wins 1 < 2 hands and the answer is NO.
**Example 2**

```
Input:  t = 1: n = 4, a = 2, b = 1, c = 1, s = "RRPS"
Output: YES
PRSR
```

Round 1: Bob plays R and Alice uses her only paper (win). Round 2: Bob plays R but no paper is left, so the round stays empty for now. Round 3: scissors against P (win). Round 4: rock against S (win). She has 3 >= 2 wins, and the empty round 2 gets the remaining rock, giving PRSR.
**Example 3**

```
Input:  t = 1: n = 1, a = 0, b = 0, c = 1, s = "R"
Output: NO
```

Alice must play scissors, which loses to rock, so she wins 0 < 1 hands.

## Constraints

- `1 <= t <= 100`
- `1 <= n <= 100`
- `0 <= a, b, c <= n`
- `a + b + c = n`
- `s has length n and consists only of R, P and S`

## Hints

<details><summary>Hint 1</summary>

Each of Bob's moves has exactly one move that beats it, so figure out how many of each of Bob's moves Alice can actually counter given her limited supply.

</details>

<details><summary>Hint 2</summary>

The maximum possible wins is a sum of three minimums, one per matchup, and does not depend on the order of the hands at all.

</details>

<details><summary>Hint 3</summary>

Compare that maximum against the ceiling of n over 2 before trying to build anything.

</details>

<details><summary>Hint 4</summary>

To build a winning sequence, place counter moves wherever possible first, then fill any leftover positions with whatever moves remain.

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
        int a, b, c;
        cin >> a >> b >> c;
        string s;
        cin >> s;
        // TODO: count Bob's R, P, S. Compute the maximum possible wins,
        // compare against ceil(n / 2), and construct an arrangement if
        // it is achievable.
        cout << "NO" << "\n";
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
            int a = sc.nextInt(), b = sc.nextInt(), c = sc.nextInt();
            String s = sc.next();
            // TODO: count Bob's R, P, S. Compute the maximum possible wins,
            // compare against ceil(n / 2), and construct an arrangement if
            // it is achievable.
            System.out.println("NO");
        }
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
        a, b, c = int(data[idx]), int(data[idx+1]), int(data[idx+2])
        idx += 3
        s = data[idx]; idx += 1
        # TODO: count Bob's R, P, S. Compute the maximum possible wins,
        # compare against ceil(n / 2), and construct an arrangement if
        # it is achievable.
        out.append("NO")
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
  const a = Number(lines[idx++]), b = Number(lines[idx++]), c = Number(lines[idx++]);
  const s = lines[idx++];
  // TODO: count Bob's R, P, S. Compute the maximum possible wins,
  // compare against ceil(n / 2), and construct an arrangement if
  // it is achievable.
  out.push("NO");
}
console.log(out.join("\n"));

```

## Sample test cases

**Test 1**

Input:

```
2
3
1 1 1
RPS
3
3 0 0
RPS
```

Expected output:

```
YES
PSR
NO
```

