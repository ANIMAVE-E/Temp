# Bag of mice

Difficulty: **Intermediate** · Level 3 · 15 min read · Tags: Probability, Dynamic Programming, Game Theory, Codeforces · Category: Game Theory

> A pure probability recurrence dressed up as a turn based game, solved with a two dimensional dynamic programming table.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-148d-bag-of-mice  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-148d-bag-of-mice

## Problem Statement

## Problem Statement

A bag holds w white mice and b black mice. The princess and the dragon take turns drawing one mouse at a time, princess first. Whoever draws a white mouse first wins on the spot.

After every mouse the dragon draws, and only after the dragon's draw, one more mouse panics and jumps out of the bag on its own, chosen uniformly at random from whatever remains. A mouse that jumps out this way does not win or lose the game for anyone, it is simply gone. If the bag ever becomes empty with no white mouse drawn, the dragon is declared the winner.

Compute the probability that the princess wins.

| Constraint | Value |
|---|---|
| White mice w | 0 to 1000 |
| Black mice b | 0 to 1000 |
| Required precision | absolute or relative error at most 10^-9 |

> **Note**
> 
> Nobody makes a real decision in this game. Every draw and every jump is uniformly random among whatever mice remain, so the whole problem is a probability computation, not a strategy puzzle.

## Pattern Detection

## Pattern Detection

The state of the game at the start of any princess turn is fully described by just two numbers, how many white mice and how many black mice remain. Everything about the past, who drew what and which mouse jumped out earlier, is irrelevant once you know that pair.

![The pair (w, b) shrinks by a fixed pattern each round](../images/cf-148d-bag-of-mice/1786230398176-938270133.png)

*One full unresolved round always removes exactly three mice: one drawn by the princess, one drawn by the dragon, one that jumps out.*

- A small state made of two bounded counters, where the future only depends on the current counters, is a strong signal for a two dimensional dynamic programming table.
- Every transition is governed by a fixed probability, with no player choosing anything, so this is a probability recurrence rather than a minimax game.
- w and b are both capped at 1000, so a table of size roughly w times b is small enough to fill directly.

## Understand the Problem

## Understand the Problem

![The full sequence of events in one round](../images/cf-148d-bag-of-mice/1786230399753-830263998.png)

*One round: princess draws, then if she missed, the dragon draws, then if he also missed, a random mouse jumps out.*

Define a function for the princess's winning probability starting from a bag with w white and b black mice, with the princess about to draw. Break one round into its possible outcomes.

- The princess draws a white mouse. She wins immediately. This happens with probability w divided by the total mice in the bag.
- The princess draws a black mouse. Play passes to the dragon, now with one fewer black mouse in the bag.
- Given the princess drew black, the dragon draws a white mouse. The dragon wins, contributing nothing to the princess's winning probability.
- Given the princess drew black, the dragon also draws black. Now one more mouse jumps out at random, either white or black, and the game returns to a princess turn with a smaller bag.

> **Note**
> 
> If at any point the bag being drawn from is empty, that draw simply cannot happen and the branch stops there, which is exactly the case the problem calls a dragon win when the last mouse leaves without ever being white.

## Understand with Examples

## Understand with Examples

Take the first sample, one white mouse and three black mice.

![Walking through w=1, b=3](../images/cf-148d-bag-of-mice/1786230401454-610431110.png)

*Two separate ways the princess can win, drawn out with their probabilities.*

- The princess draws the white mouse immediately with probability 1 out of 4, and wins right there.
- Otherwise, with probability 3 out of 4, she drew black. The dragon then needs to also miss the white mouse, which happens with probability 2 out of 3, since 2 of the remaining 3 mice are black.
- At this point one white and one black mouse remain, and one of them jumps out at random. Either way exactly one mouse is left, and it is the princess's turn. She wins if that leftover mouse is white, which happens with probability 1 out of 2, since the jump is uniformly random between the two remaining mice.

Adding the two disjoint ways to win: 1/4 plus 3/4 times 2/3 times 1/2, which is 1/4 plus 1/4, giving 1/2. That matches the official answer of 0.5 exactly.

The second sample, five white and five black mice, needs the same recurrence applied many times over, which is exactly why a table is worth building instead of expanding every case by hand.

## How Should We Think?

## How Should We Think?

Let dp of w, b be the probability the princess wins when it is her turn to draw, with w white and b black mice still in the bag. The example above is really just one unrolled call of this function starting from dp of 1, 3.

- If w is 0, dp is 0, there is no white mouse left for anyone to ever draw.
- Otherwise, add the direct win probability w divided by w plus b, to the probability of surviving both draws and landing back in a smaller state, weighted by how likely that path is.
- The smaller state is either w minus 1, b minus 2, if a white mouse happened to jump out, or w, b minus 3, if a black mouse jumped out instead.

> 💡 **Think about it**
> 
> Every branch of the recursion strictly decreases w plus b. That is the guarantee that this recurrence actually terminates and can be filled as a table indexed by w and b, smallest values first.

## Brute Force Solution

## Brute Force Solution

Write the recurrence directly as a recursive function with no memoization, and let it recompute every state from scratch every time it is reached.

![Unmemoized recursion tree](../images/cf-148d-bag-of-mice/1786230403083-94550720.png)

*Without caching, the same (w, b) states get recomputed over and over from different call paths.*

**python**

```python
def princess_wins(w, b):
    if w == 0:
        return 0.0
    total = w + b
    prob = w / total
    if b >= 1:
        prob_princess_black = b / total
        rem_after_princess = w + b - 1
        if b - 1 >= 1 and rem_after_princess > 0:
            prob_dragon_black = (b - 1) / rem_after_princess
            rem_after_dragon = w + b - 2
            if rem_after_dragon > 0:
                p_white_jumps = w / rem_after_dragon
                p_black_jumps = (b - 2) / rem_after_dragon
                sub = 0.0
                if w - 1 >= 0:
                    sub += p_white_jumps * princess_wins(w - 1, b - 2)
                if b - 3 >= 0:
                    sub += p_black_jumps * princess_wins(w, b - 3)
                prob += prob_princess_black * prob_dragon_black * sub
    return prob
```

This is correct, and it is exactly what we used to check the sample answers by hand above, but the same (w, b) pair gets recomputed from scratch along every path that reaches it.

## Analyze the Brute Force

## Analyze the Brute Force

Each call spawns up to two further calls, one for a white jump and one for a black jump, and w plus b only drops by at most 3 each time. Without caching, the number of calls made from a starting state grows roughly like a Fibonacci style sequence in w plus b, since the two recursive branches overlap heavily on the same smaller states.

| Piece of the cost | Size |
|---|---|
| Distinct reachable states | at most roughly w times b |
| Calls made without caching | exponential in w plus b |
| Work with w, b up to 1000 | far too slow to finish |

> **Why this fails at scale**
> 
> The states themselves are few, only about w times b of them. The waste is entirely from recomputing the same ones repeatedly, which is the textbook signal to memoize.

## Optimize the Solution

## Optimize the Solution

Fill a table dp indexed by white count and black count, in order of increasing w plus b, so that every value a cell needs has already been computed by the time it is reached.

![The DP transition for one cell](../images/cf-148d-bag-of-mice/1786230404776-188557075.png)

*Each table cell combines an immediate win with two weighted recursive continuations into strictly smaller states.*

- Base row: dp of 0, anything is 0, since there is no white mouse to ever draw.
- Base column: dp of w, 0 for w at least 1 is 1, the princess draws the only mice available and one of them must be white.
- General cell: dp of w, b equals w over w plus b, plus the probability of both the princess and the dragon drawing black, times the probability weighted mix of dp of w minus 1, b minus 2 and dp of w, b minus 3.

> **Note**
> 
> Fill the table row by row with w increasing, and within a row fill b increasing, since dp of w, b minus 3 lives earlier in the same row and dp of w minus 1, b minus 2 lives in the row just above.

## Optimized Solution

## Optimized Solution

A single table filled once, then one lookup for the answer. Every cell is O(1) work given the cells it depends on, so the whole table is O(w times b).

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int W, B;
    scanf("%d %d", &W, &B);

    vector<vector<double>> dp(W + 1, vector<double>(B + 1, 0.0));
    for (int w = 1; w <= W; w++) {
        dp[w][0] = 1.0;
    }
    for (int w = 1; w <= W; w++) {
        for (int b = 1; b <= B; b++) {
            double total = w + b;
            double prob = w / total;
            if (b >= 1) {
                double remAfterPrincess = w + b - 1;
                if (b - 1 >= 1 && remAfterPrincess > 0) {
                    double probDragonBlack = (b - 1) / remAfterPrincess;
                    double remAfterDragon = w + b - 2;
                    if (remAfterDragon > 0) {
                        double pWhiteJump = w / remAfterDragon;
                        double pBlackJump = (b - 2) / remAfterDragon;
                        double sub = 0.0;
                        if (w - 1 >= 0) sub += pWhiteJump * dp[w - 1][b - 2];
                        if (b - 3 >= 0) sub += pBlackJump * dp[w][b - 3];
                        prob += (b / total) * probDragonBlack * sub;
                    }
                }
            }
            dp[w][b] = prob;
        }
    }

    printf("%.9f\n", W == 0 ? 0.0 : dp[W][B]);
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int W = sc.nextInt(), B = sc.nextInt();

        double[][] dp = new double[W + 1][B + 1];
        for (int w = 1; w <= W; w++) dp[w][0] = 1.0;

        for (int w = 1; w <= W; w++) {
            for (int b = 1; b <= B; b++) {
                double total = w + b;
                double prob = w / total;
                double remAfterPrincess = w + b - 1;
                if (b - 1 >= 1 && remAfterPrincess > 0) {
                    double probDragonBlack = (b - 1) / remAfterPrincess;
                    double remAfterDragon = w + b - 2;
                    if (remAfterDragon > 0) {
                        double pWhiteJump = w / remAfterDragon;
                        double pBlackJump = (b - 2) / remAfterDragon;
                        double sub = 0.0;
                        if (w - 1 >= 0) sub += pWhiteJump * dp[w - 1][b - 2];
                        if (b - 3 >= 0) sub += pBlackJump * dp[w][b - 3];
                        prob += (b / total) * probDragonBlack * sub;
                    }
                }
                dp[w][b] = prob;
            }
        }

        System.out.printf("%.9f%n", W == 0 ? 0.0 : dp[W][B]);
    }
}
```

**python**

```python
import sys

def main():
    W, B = map(int, sys.stdin.read().split())

    dp = [[0.0] * (B + 1) for _ in range(W + 1)]
    for w in range(1, W + 1):
        dp[w][0] = 1.0

    for w in range(1, W + 1):
        for b in range(1, B + 1):
            total = w + b
            prob = w / total
            rem_after_princess = w + b - 1
            if b - 1 >= 1 and rem_after_princess > 0:
                prob_dragon_black = (b - 1) / rem_after_princess
                rem_after_dragon = w + b - 2
                if rem_after_dragon > 0:
                    p_white_jump = w / rem_after_dragon
                    p_black_jump = (b - 2) / rem_after_dragon
                    sub = 0.0
                    if w - 1 >= 0:
                        sub += p_white_jump * dp[w - 1][b - 2]
                    if b - 3 >= 0:
                        sub += p_black_jump * dp[w][b - 3]
                    prob += (b / total) * prob_dragon_black * sub
            dp[w][b] = prob

    answer = 0.0 if W == 0 else dp[W][B]
    print(f"{answer:.9f}")

main()
```

dp[w][b-3] is safe to read because b was processed in increasing order within the current row, and dp[w-1][b-2] is safe because the whole previous row was already finished before this row starts.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

The time spent, proportional to w times b, cannot be avoided, since the answer genuinely depends on that many underlying states in the worst case, and w, b up to 1000 already makes this instant regardless.

The memory can shrink though. Row w only ever reads from row w minus 1 and from earlier cells in its own row, never from row w minus 2 or earlier. That means the full two dimensional table is not required at all.

![Rolling array reduces memory from w times b down to b](../images/cf-148d-bag-of-mice/1786230406384-919798598.png)

*Keeping just the previous row and the row being built is enough to reproduce the full table's answer.*

- Keep two one dimensional arrays, previous row and current row, each of length b plus 1.
- Fill the current row left to right using values already placed earlier in it, plus values read from the previous row.
- Once a row is finished, it becomes the previous row for the next w, and memory use never grows past a small constant multiple of b.

> **Note**
> 
> With w and b capped at 1000, this rolling array trick saves memory more than time, but it is a useful habit for any DP that only looks back one row, since it becomes essential once the bounds get larger.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for w, b up to 1000? |
|---|---|---|---|
| Unmemoized recursion | exponential in w plus b | proportional to recursion depth | No, far too slow |
| Full DP table | O(w times b) | O(w times b) | Yes, comfortably |
| Rolling array DP | O(w times b) | O(b) | Yes, and with less memory |

Memoizing the same recurrence that the brute force already computes correctly is the entire difference between failing and finishing instantly.

## Key Takeaways

## Key Takeaways

- Not every alternating turn based problem is an adversarial game. When every draw and every event is purely random, it is a probability recurrence to be solved with dynamic programming, not minimax.
- Reduce a process with a lot of history to the smallest state that determines the future, here just two counters, before designing the recurrence.
- A recursive formula proven correct by hand on a small example is usually the fastest way to arrive at the right dynamic programming transition.
- Recognize when a recursive definition only ever looks back a bounded number of rows, since that is a direct invitation to a rolling array.
- Always double check base cases carefully in probability recurrences, since an empty bag or a missing color changes which branches are even legal to take.

## Final Summary

## Final Summary

The princess's winning probability from a bag of w white and b black mice depends only on that pair. Either she draws white immediately, or she and the dragon both draw black and a random jump shrinks the bag into one of two smaller states, each reached with its own probability.

Filling a table over increasing w and b turns an exponential unmemoized recursion into an O(w times b) computation, comfortably fast for the given bounds, and a rolling array trims the memory down to O(b) if needed.

---

The broader lesson is to separate randomness from strategy early. A game framed with turns and winners is not automatically a minimax problem, and recognizing pure chance dynamics points straight at probability dynamic programming instead.

---

# Practice in the code editor

## Problem

The dragon and the princess are arguing about what to do on New Year's Eve. The dragon suggests flying to the mountains to watch fairies dancing in the moonlight, while the princess thinks they should just go to bed early. They decide to leave this up to chance.

They take turns drawing a mouse from a bag which initially contains w white and b black mice. The one who first draws a white mouse wins. After each mouse drawn by the dragon, the rest of the mice in the bag panic and one of them jumps out of the bag by itself (the princess draws her mice carefully and doesn't scare the others). The princess draws first. What is the probability that the princess wins?

Rules:
- If the bag becomes empty and nobody has drawn a white mouse, the dragon wins.
- Mice that jump out by themselves are not considered drawn, so they do not decide the winner.
- A mouse that has left the bag never returns.
- Every mouse is drawn with the same probability as every other mouse in the bag, and every mouse jumps out with the same probability as every other mouse in the bag.

Note: on Codeforces the input is a single pair w b. In this version the input may contain several scenarios, one pair per line, and each one must be answered.

Input format: One or more lines, each containing two integers w and b, the numbers of white and black mice. Read pairs until the end of input.

Output format: For each input line print the probability that the princess wins, with exactly 9 digits after the decimal point, each on its own line.

## Examples

**Example 1**

```
Input:  scenarios: (w = 1, b = 3), (w = 5, b = 5)
Output: 0.500000000
0.658730159
```

For (1, 3): the princess draws the white mouse at once with probability 1/4. Otherwise (3/4) the dragon must draw a black mouse (2/3), and then the mouse that jumps out must be black (1/2), leaving only the white mouse for the princess. So the probability is 1/4 + 3/4 * 2/3 * 1/2 = 1/2 = 0.500000000. The same reasoning with more states gives 0.658730159 for (5, 5).
**Example 2**

```
Input:  w = 0, b = 5
Output: 0.000000000
```

There is no white mouse at all, so nobody ever draws one and the dragon wins. The probability is 0.000000000.
**Example 3**

```
Input:  w = 4, b = 0
Output: 1.000000000
```

Every mouse is white, so the princess wins with her first draw. The probability is 1.000000000.

## Constraints

- `0 <= w, b <= 1000`
- `On Codeforces an answer within absolute or relative error 10^-9 is accepted; here print exactly 9 digits after the decimal point`

## Hints

<details><summary>Hint 1</summary>

The only thing that matters about the game's history is how many white and how many black mice remain right now.

</details>

<details><summary>Hint 2</summary>

Write the probability of winning from state (w, b) as the chance of an immediate white draw, plus the chance of surviving both the princess and dragon missing.

</details>

<details><summary>Hint 3</summary>

After both miss, a random mouse jumps out, landing you in state (w-1, b-2) or (w, b-3) depending on its color.

</details>

<details><summary>Hint 4</summary>

Fill a table over increasing w and b instead of recomputing the recursion from scratch each time.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int w, b;
    cin >> w >> b;
    // TODO: build a dp table indexed by white and black counts remaining,
    // and print the probability that the princess draws white first.
    cout << 0.0 << "\n";
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int w = sc.nextInt(), b = sc.nextInt();
        // TODO: build a dp table indexed by white and black counts remaining,
        // and print the probability that the princess draws white first.
        System.out.println(0.0);
    }
}

```

**python**

```python
import sys

def main():
    w, b = map(int, sys.stdin.read().split())
    # TODO: build a dp table indexed by white and black counts remaining,
    # and print the probability that the princess draws white first.
    print(0.0)

main()

```

**javascript**

```javascript
const [w, b] = require("fs").readFileSync("/dev/stdin", "utf8").trim().split(/\s+/).map(Number);
// TODO: build a dp table indexed by white and black counts remaining,
// and print the probability that the princess draws white first.
console.log((0.0).toFixed(9));

```

## Sample test cases

**Test 1**

Input:

```
1 3
5 5
```

Expected output:

```
0.500000000
0.658730159
```

