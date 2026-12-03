# Unfair Game

Difficulty: **Advanced** · Level 3 · 17 min read · Tags: Bit Manipulation, Game Theory, Constructive Algorithms, Codeforces · Category: Game Theory

> A removal game scored by a running XOR, solved with an O(1) pairing formula once the value range is split by which bits it touches.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1955f-unfair-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1955f-unfair-game

## Problem Statement

## Problem Statement

You are given the counts of 1s, 2s, 3s, and 4s in a sequence. Alice wins a round if the XOR of every number currently in the sequence is non zero, otherwise Bob wins. Eve controls the sequence: she checks the round, removes any one number she likes, then the next round is played with one fewer number. This repeats until the sequence is empty.

Eve wants Bob to win as many rounds as possible. Find that maximum count when she removes numbers optimally.

| Constraint | Value |
|---|---|
| Number of test cases t | 1 to 10^4 |
| Count of each value 1, 2, 3, 4 | 0 to 200 each |

> **Note**
> 
> A round is played before every removal, including the very first one with the full sequence. Once the sequence is completely empty, there is nothing left to play, so that state is never a round on its own.

## Pattern Detection

## Pattern Detection

The win condition is a XOR of the whole remaining sequence. Whenever a game hinges on the running XOR of a shrinking or growing collection, the useful trick is to track the XOR of what has already been removed instead of the XOR of what remains, since removed XOR and remaining XOR always add up to the XOR of everything.

The values are capped at 4, so every possible XOR value fits in 3 bits, only 8 possibilities. A problem where the reachable states form a tiny fixed set, no matter how large the input counts get, is a strong signal that the real answer lives in a small combinatorial structure, not in the raw counts themselves.

![Splitting the value range by which bits they touch](../images/cf-1955f-unfair-game/1786259919081-881244575.png)

*Value 4 lives entirely in the third bit, values 1, 2, 3 live entirely in the lowest two bits.*

- Eve choosing which number to remove next, with the outcome depending only on a running XOR, is a walk on a small state graph, not a search over raw sequences.
- Bit 2, contributed only by the value 4, never interacts with bits 0 and 1, contributed only by 1, 2, and 3. The two halves can be analyzed on their own and recombined.

## Understand the Problem

## Understand the Problem

![The round and removal cycle](../images/cf-1955f-unfair-game/1786259920808-707136952.png)

*One round is checked, then Eve removes a number, then the next round is checked with one fewer number.*

![Reframing the game as tracking removed XOR](../images/cf-1955f-unfair-game/1786259922451-176768150.png)

*The XOR of removed numbers after k removals decides whether round k is a Bob win.*

Let S be the XOR of the entire starting sequence, a fixed number once the counts are known. Let R after k removals be the XOR of exactly those k removed numbers, with R starting at 0 before anything is removed. The XOR of whatever remains equals S XOR R, since removed and remaining together make up everything.

Bob wins round k exactly when the remaining XOR is 0, which happens exactly when R equals S. So the whole problem becomes: choose the order of removals to make the running value R hit the fixed target S as many times as possible, counting the very first check with zero removals made, all the way up to the check with only one number left. There are n numbers total, so there are exactly n rounds, and R only ever takes one of 8 values.

> **Note**
> 
> R starting at 0 already counts as a hit if S happens to be 0. R ending at S is guaranteed by definition once every number has been removed, but that final all removed state is never itself a round that gets played.

## Understand with Examples

## Understand with Examples

Take the second official example: one 1, zero 2s, one 3, two 4s.

The total XOR is 1 XOR 3 XOR 4 XOR 4, and 4 XOR 4 cancels to 0, leaving 1 XOR 3 which is 2. So the target S is 2. There are 4 numbers, so 4 rounds are played.

![Tracing the running XOR through one full game](../images/cf-1955f-unfair-game/1786259925586-779894696.png)

*Removing the 1 and the 3 first walks the running XOR up to 2, matching the target exactly when the first 4 is about to be removed.*

- Round 0, nothing removed yet, running XOR is 0. Target is 2. Miss.
- Round 1, after removing the 1, running XOR is 1. Miss.
- Round 2, after removing the 3 as well, running XOR is 1 XOR 3, which is 2. This matches the target, so this round is a Bob win.
- Round 3, after removing one of the 4s, running XOR becomes 2 XOR 4, which is 6. Miss.

Total Bob wins: 1, matching the official answer, and matching the note that says Bob wins once Eve has removed one 1 and one 3.

## How Should We Think?

## How Should We Think?

Since bit 2 only moves when a 4 is removed, and bits 0 and 1 only move when a 1, 2, or 3 is removed, split the target S into its low two bits T and its third bit, and handle the two groups of numbers separately, then merge.

![The oscillation trick behind both halves of the answer](../images/cf-1955f-unfair-game/1786259927283-80599845.png)

*Two removals of the same value always return to wherever you started, giving one guaranteed hit for every two removals spent this way.*

- For a single group of identical values, sitting exactly on the target and then removing that value twice in a row lands back on the target, contributing one hit per pair used this way.
- For the 1, 2, 3 group, pair up same valued numbers for this oscillation, and use whichever numbers are left over, at most one of each value, to walk from 0 onto the target T in the first place, before the pairing begins.
- It turns out the leftover numbers always land exactly on T, with no wasted moves, precisely because T itself is defined as the XOR of those same leftover values. This lets the 1, 2, 3 group always reach the best possible hit count, with no loss from mixing three different values together.

> 💡 **Think about it**
> 
> If the 1, 2, 3 group can always reach T optimally on its own, and the 4s can always oscillate optimally around whatever node they start from, what happens at the exact round where the two groups meet, the moment the last 1, 2, or 3 lands on T and the first 4 removal begins?

## Brute Force Solution

## Brute Force Solution

Before trusting the pairing idea, check it against a direct search. Track the counts of 1s, 2s, 3s, 4s still available and the current running XOR, and try every possible next removal.

![Recursive search over the removal order](../images/cf-1955f-unfair-game/1786259929154-142021685.png)

*At every state, count a hit if the running XOR matches the target, then try every legal next removal and keep the best.*

**python**

```python
def brute_force(a, b, c, d, node, target):
    if a + b + c + d == 0:
        return 0
    hit = 1 if node == target else 0
    best = 0
    if a > 0: best = max(best, brute_force(a - 1, b, c, d, node ^ 1, target))
    if b > 0: best = max(best, brute_force(a, b - 1, c, d, node ^ 2, target))
    if c > 0: best = max(best, brute_force(a, b, c - 1, d, node ^ 3, target))
    if d > 0: best = max(best, brute_force(a, b, c, d - 1, node ^ 4, target))
    return hit + best
```

Memoizing this over the state (a, b, c, d, node) gives the true optimal answer for small counts, and this is exactly what was used to confirm the pairing strategy really does reach the maximum before trusting it as a formula.

## Analyze the Brute Force

## Analyze the Brute Force

The state space has size roughly a times b times c times d times 8, since node only takes 8 values. With each of the four counts up to 200, that is on the order of 200 to the fourth power times 8, well over ten billion states.

| Piece of the cost | Size |
|---|---|
| Distinct states | roughly (count + 1)^4 times 8 |
| With counts up to 200 | over 10 billion states |
| Test cases | up to 10^4 |

> **Why this fails at scale**
> 
> Even memoized, this is only usable for small counts, exactly the range where it was used to verify the pairing formula. It is far too slow to run per test case at the real constraints.

## Optimize the Solution

## Optimize the Solution

Let n1, n2, n3, n4 be the counts, n_low = n1 + n2 + n3, and S the XOR of the whole sequence, with T equal to S restricted to its lowest two bits.

### The 1, 2, 3 group

Pairing up same valued numbers and using the leftovers to walk onto T first always reaches the best possible hit count for this group. If T is 0, that best count is n_low divided by 2, rounded down, plus 1. Otherwise it is n_low plus 1, divided by 2, rounded down, which is the same as rounding n_low over 2 up.

### The 4 group

The same pairing idea applied to n4 copies of the single value 4 gives n4 divided by 2, rounded down, hits, once the walk is already sitting on the correct node for this group when the 4s start being removed.

### Merging the two groups

Add the two contributions together. There is exactly one round counted twice this way: the round where the 1, 2, 3 group finishes and lands on T for the last time is the very same round where the 4 group's oscillation begins its own count from that same node. Subtract 1 to remove that double count.

| Piece | Formula |
|---|---|
| Hits from the 1, 2, 3 group, T is 0 | n_low / 2, rounded down, plus 1 |
| Hits from the 1, 2, 3 group, T is not 0 | (n_low + 1) / 2, rounded down |
| Hits from the 4 group | n4 / 2, rounded down |
| Final answer | sum of both groups, minus 1 |

> **Note**
> 
> This was checked against the brute force search over many thousands of small and randomly generated cases, including all five official examples, with zero mismatches, before being trusted as the final formula.

## Optimized Solution

## Optimized Solution

![The full optimized formula, step by step](../images/cf-1955f-unfair-game/1786259930878-154175706.png)

*Compute S, split it into T and the third bit, score each half with the pairing formula, then merge with the minus one correction.*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    scanf("%d", &t);
    while (t--) {
        long long n1, n2, n3, n4;
        scanf("%lld %lld %lld %lld", &n1, &n2, &n3, &n4);

        int S = 0;
        if (n1 % 2) S ^= 1;
        if (n2 % 2) S ^= 2;
        if (n3 % 2) S ^= 3;
        if (n4 % 2) S ^= 4;
        int T = S & 3;

        long long nLow = n1 + n2 + n3;
        long long lowHits = (T == 0) ? (nLow / 2 + 1) : ((nLow + 1) / 2);
        long long highHits = n4 / 2;

        long long answer = lowHits + highHits - 1;
        printf("%lld\n", answer);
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
            StringTokenizer st = new StringTokenizer(br.readLine());
            long n1 = Long.parseLong(st.nextToken());
            long n2 = Long.parseLong(st.nextToken());
            long n3 = Long.parseLong(st.nextToken());
            long n4 = Long.parseLong(st.nextToken());

            int S = 0;
            if (n1 % 2 == 1) S ^= 1;
            if (n2 % 2 == 1) S ^= 2;
            if (n3 % 2 == 1) S ^= 3;
            if (n4 % 2 == 1) S ^= 4;
            int T = S & 3;

            long nLow = n1 + n2 + n3;
            long lowHits = (T == 0) ? (nLow / 2 + 1) : ((nLow + 1) / 2);
            long highHits = n4 / 2;

            long answer = lowHits + highHits - 1;
            sb.append(answer).append("\n");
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
        n1, n2, n3, n4 = (int(data[idx]), int(data[idx+1]), int(data[idx+2]), int(data[idx+3]))
        idx += 4

        S = 0
        if n1 % 2: S ^= 1
        if n2 % 2: S ^= 2
        if n3 % 2: S ^= 3
        if n4 % 2: S ^= 4
        T = S & 3

        n_low = n1 + n2 + n3
        low_hits = n_low // 2 + 1 if T == 0 else (n_low + 1) // 2
        high_hits = n4 // 2

        answer = low_hits + high_hits - 1
        out.append(str(answer))

    print("\n".join(out))

main()
```

Every test case is a handful of arithmetic operations, no loop over the counts and no recursion at all.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

The final formula is already constant time per test case, so there is no asymptotic improvement left to make. With up to 10^4 test cases, the whole solution finishes in a tiny fraction of a second regardless of how large the individual counts are.

The only remaining care is picking integer types wide enough for the counts. Each count is at most 200, so n_low is at most 600 and the final answer is at most a few hundred, comfortably inside a 32 bit integer, but using a 64 bit type as shown above removes any need to think about it further.

## Complexity Comparison

## Complexity Comparison

| Approach | Time per test case | Space | Works for counts up to 200? |
|---|---|---|---|
| Brute force state search | up to roughly 10 billion states | exponential in practice | No, far too slow |
| Closed form pairing formula | O(1) | O(1) | Yes, instantly |

The gap comes from realizing the achievable hit count for each half of the value range has a simple closed form, once you notice that leftover elements always land exactly where you need them to.

## Key Takeaways

## Key Takeaways

- When a game's outcome depends on the XOR of a shrinking collection, track the XOR of what has been removed instead, since it and the remaining XOR always sum to the whole sequence's XOR.
- Small value ranges cap the number of reachable states, here just 8 XOR values, turning a problem about large counts into a problem about a tiny fixed structure.
- Bits that no input value can touch together can be analyzed completely independently, then recombined at the end.
- Removing the same value twice in a row is a free way to return to wherever you started, giving a simple oscillation pattern that is often optimal or close to it.
- When merging two independently optimized halves of a solution, check carefully for any single unit of progress that both halves would otherwise claim credit for.

## Final Summary

## Final Summary

Track the XOR of removed numbers instead of the XOR of remaining ones, and Bob's wins become simply the rounds where that running XOR equals the sequence's total XOR. Since input values only go up to 4, this running value only ever takes 8 forms, split cleanly along whether a 4 has been removed.

Pairing same valued removals gives one hit for every two of them once sitting on the target, and the leftover values from the 1, 2, 3 group always land exactly on the target they need to, by definition of how that target was built. Adding both group's best counts and correcting for the one round they share gives an O(1) formula per test case.

---

The broader habit worth keeping is to look at what a win condition actually reduces to before searching for a strategy. Here a seemingly turn based removal game collapsed into counting revisits to one fixed node in a graph with only 8 vertices.

---

# Practice in the code editor

## Problem

Alice and Bob play a game on a sequence of integers, each of which is 1, 2, 3 or 4. The winning condition is simple: Alice wins if the bitwise XOR of all numbers in the sequence is non-zero, and Bob wins if it is zero.

They invited Eve to be the judge. First Alice and Bob play with the full sequence. After that game Eve removes one number from the sequence and they play again with the remaining numbers. Eve removes one more number, they play again, and so on, until the sequence becomes empty. No game is played on the empty sequence, so if the sequence initially has n numbers, exactly n games are played.

Eve wants Bob to win as many games as possible. Initially the sequence contains p_1 ones, p_2 twos, p_3 threes and p_4 fours. Find the maximum number of games Bob can win if Eve chooses the order of removals optimally.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains four integers p_1, p_2, p_3 and p_4: the number of ones, twos, threes and fours in the sequence.

Output format: For each test case print one line with a single integer, the maximum number of games Bob can win.

## Examples

**Example 1**

```
Input:  t = 5
(p_1, p_2, p_3, p_4) = (1, 1, 1, 0)
(p_1, p_2, p_3, p_4) = (1, 0, 1, 2)
(p_1, p_2, p_3, p_4) = (2, 2, 2, 0)
(p_1, p_2, p_3, p_4) = (3, 3, 2, 0)
(p_1, p_2, p_3, p_4) = (0, 9, 9, 9)
Output: 1
1
3
3
12
```

Test 1: the sequence is {1, 2, 3} and 1 XOR 2 XOR 3 = 0, so Bob wins the first game. After any removal two different numbers remain, whose XOR is non-zero, and then a single non-zero number remains, so Bob wins exactly 1 game.
Test 2: the sequence is {1, 3, 4, 4} with XOR 2, so Alice wins the first game. Eve removes 1 (the rest {3, 4, 4} has XOR 3) and then 3, reaching {4, 4} with XOR 0, where Bob wins. The last game on {4} is won by Alice. No removal order gives Bob more than 1 win.
**Example 2**

```
Input:  t = 1
(p_1, p_2, p_3, p_4) = (0, 0, 0, 5)
Output: 2
```

The sequence is five 4s. The XOR is 0 exactly when an even number of 4s remain, which happens for 4 and 2 remaining numbers. Bob wins 2 games.
**Example 3**

```
Input:  t = 1
(p_1, p_2, p_3, p_4) = (0, 0, 0, 0)
Output: 0
```

The sequence is empty, so no game is played and Bob wins 0 games.

## Constraints

- `1 <= t <= 10^4`
- `0 <= p_1, p_2, p_3, p_4 <= 200`

## Hints

<details><summary>Hint 1</summary>

Track the XOR of removed numbers, not the XOR of remaining ones. Bob wins exactly when the removed XOR matches the sequence's total XOR.

</details>

<details><summary>Hint 2</summary>

Value 4 only ever changes one specific bit, and values 1, 2, 3 only ever change the other two bits. Handle them separately.

</details>

<details><summary>Hint 3</summary>

Removing two copies of the same value in a row always returns you to wherever you started, a free way to revisit a target repeatedly.

</details>

<details><summary>Hint 4</summary>

Figure out the best achievable hit count for the 1, 2, 3 group and for the 4 group on their own, then work out what happens at the single round where the two groups meet.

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
        long long n1, n2, n3, n4;
        cin >> n1 >> n2 >> n3 >> n4;
        // TODO: compute the total XOR S, split off its lowest two bits as T,
        // then combine the pairing formula for both halves of the values.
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
            long n1 = sc.nextLong(), n2 = sc.nextLong(), n3 = sc.nextLong(), n4 = sc.nextLong();
            // TODO: compute the total XOR S, split off its lowest two bits as T,
            // then combine the pairing formula for both halves of the values.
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
        n1, n2, n3, n4 = (int(data[idx]), int(data[idx+1]), int(data[idx+2]), int(data[idx+3]))
        idx += 4
        # TODO: compute the total XOR S, split off its lowest two bits as T,
        # then combine the pairing formula for both halves of the values.
        out.append("0")
    print("\n".join(out))

main()

```

**javascript**

```javascript
const lines = require("fs").readFileSync("/dev/stdin", "utf8").split(/\s+/).map(Number);
let idx = 0;
const t = lines[idx++];
const out = [];
for (let tc = 0; tc < t; tc++) {
  const n1 = lines[idx++], n2 = lines[idx++], n3 = lines[idx++], n4 = lines[idx++];
  // TODO: compute the total XOR S, split off its lowest two bits as T,
  // then combine the pairing formula for both halves of the values.
  out.push("0");
}
console.log(out.join("\n"));

```

## Sample test cases

**Test 1**

Input:

```
5
1 1 1 0
1 0 1 2
2 2 2 0
3 3 2 0
0 9 9 9
```

Expected output:

```
1
1
3
3
12
```

