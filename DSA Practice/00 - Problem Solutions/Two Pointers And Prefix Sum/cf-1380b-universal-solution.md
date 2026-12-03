# Universal Solution

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: two-pointers, greedy, prefix-sum · Category: Two Pointers And Prefix Sum

> Choose a fixed rock-paper-scissors sequence maximizing the average win count against a cyclic robot with an unknown starting position, by repeating a single best move everywhere.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1380b-universal-solution  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1380b-universal-solution

## Problem Statement

A rock paper scissors robot follows a fixed sequence of n moves, repeating in a cycle, but starts from an unknown position within that cycle. Choose your own fixed sequence of n moves so that, averaged over every possible starting position the robot could begin from, the number of rounds you win is as large as possible.

![Choosing a fixed sequence of moves to maximize the average number of wins across every possible starting point the robot could begin from is the goal here.](../images/cf-1380b-universal-solution/1786442435224-9671852.png)

*Choosing a fixed sequence of moves to maximize the average number of wins across every possible starting point the robot could begin from is the goal here.*

| Field | Detail |
|---|---|
| Problem Summary | Choose a fixed sequence of n moves maximizing the average win count against a cyclic robot starting from an unknown position. |
| Input | The robot's fixed cyclic sequence of moves. |
| Output | A sequence of moves achieving the maximum possible average win count. |
| Constraints | The sequence can be long enough that simulating every possible starting point for every possible answer directly is far too slow. |
| Requirements | The robot's own sequence repeats cyclically, and every possible starting position is considered equally when computing the average. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Frequency based greedy repetition, recognizing that every single position in your own answer ends up facing every 1 of the robot's moves exactly once across all possible starting points, making every position's best choice identical. |
| Difficulty | Beginner |
| Tags | Two Pointers, Greedy, Prefix Sum |
| Interview Focus | Recognizing that averaging over every possible cyclic shift often collapses what looks like a positional decision into a single, uniform choice, since every position ends up facing the exact same distribution of opponents overall. |

---

## Understand the Problem

Since the robot's sequence repeats cyclically and every possible starting position is considered when computing the average, fixing attention on just 1 position in your own answer reveals that, as the robot's starting point varies across every possibility, that 1 position ends up matched against every single move in the robot's sequence exactly once. This means the total number of wins contributed by any 1 position, summed across every possible starting point, only ever depends on how many of the robot's moves that position's chosen move happens to beat, and this is identical no matter which position is being considered.

> **A Simple Way to Picture This**
> 
> Picture spinning a wheel with the robot's moves written around its edge, no matter where it stops, your own single chosen move at any 1 position eventually lines up against every move on that wheel exactly once as the wheel completes a full spin.

---

## Understand with Examples

### Example: robot sequence rock, rock, rock, rock

Since every single move in the robot's sequence is rock, choosing paper at every position in your own answer beats every 1 of the robot's moves regardless of starting position, achieving the maximum possible win count at every single round, no matter where the robot happens to begin.

![Counting how often each move appears in the robot's sequence and repeating whichever move beats the most common one, at every single position, maximizes the average win count.](../images/cf-1380b-universal-solution/1786442438565-770617167.png)

*Counting how often each move appears in the robot's sequence and repeating whichever move beats the most common one, at every single position, maximizes the average win count.*

### Example: an evenly split robot sequence

With the robot's sequence containing rock, scissors, and paper in exactly equal amounts, every possible single move you could repeat beats exactly 1 of these 3 moves and loses to another, making every repeated choice equally good on average, so any 1 of them is a valid optimal answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: as the robot's starting position varies across every possibility, any 1 fixed position in your own answer ends up matched against every single move in the robot's sequence exactly once.  
>   
> Observation 2: this means the total win contribution from any 1 position, summed across every starting point, depends only on how many of the robot's moves your chosen move at that position beats.  
>   
> Observation 3: since this count is identical for every position, the very same single move choice is always the best 1 to use at every position.  
>   
> Observation 4: counting how often each of the 3 possible moves appears in the robot's sequence directly reveals which single move beats the most of them.  
>   
> Observation 5: repeating this single best move at every position in your own answer achieves the maximum possible average win count.

![Since every position faces the exact same overall distribution of the robot's moves, the very same single move choice is always optimal everywhere.](../images/cf-1380b-universal-solution/1786442440761-990466286.png)

*Since every position faces the exact same overall distribution of the robot's moves, the very same single move choice is always optimal everywhere.*

This turns the problem into 1 pass counting move frequencies, followed by repeating a single chosen move throughout.

---

## Brute Force Solution

A brute force approach might try every possible sequence you could choose, simulating every possible starting position for each one and computing the resulting average win count directly.

### Step by step algorithm

- Consider every possible sequence of n moves you could choose as your answer.
- For each candidate sequence, simulate every possible starting position the robot could begin from.
- For each starting position, count how many rounds your candidate sequence wins against the robot's resulting move order.
- Average these win counts across every possible starting position for this candidate.
- Track the candidate achieving the largest average, and report it as the final answer.

![Testing every possible candidate sequence against every possible starting position repeats work that a single frequency count would avoid entirely.](../images/cf-1380b-universal-solution/1786442442551-879873766.png)

*Testing every possible candidate sequence against every possible starting position repeats work that a single frequency count would avoid entirely.*

**python**

```python
def brute_force(n, s):
    from itertools import product

    def beats(move):
        return {'R': 'S', 'S': 'P', 'P': 'R'}[move]

    def total_wins(answer):
        total = 0
        for start in range(n):
            for i in range(n):
                opponent_move = s[(start + i) % n]
                if beats(answer[i]) == opponent_move:
                    total += 1
        return total

    best_answer = None
    best_total = -1
    for candidate in product('RSP', repeat=n):
        candidate = ''.join(candidate)
        total = total_wins(candidate)
        if total > best_total:
            best_total = total
            best_answer = candidate

    return best_answer
```

**java**

```java
static String bruteForce(int n, String s) {
    // Try every possible candidate sequence directly,
    // far too slow once the sequence length grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "";
}
```

**cpp**

```cpp
string bruteForce(int n, string s) {
    // Try every possible candidate sequence directly,
    // far too slow once the sequence length grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "";
}
```

### Why the code is written this way

- Every possible candidate sequence is tried directly, guaranteeing correctness by exhaustive search.
- Simulating every starting position for each candidate matches the problem's own averaging requirement exactly.
- This approach works correctly on tiny sequences, but the number of possible candidates grows explosively as the sequence length grows.

---

## Analyze the Brute Force

Trying every possible candidate sequence means the total number of candidates grows exponentially with the sequence length, which becomes utterly impractical well before the given limits are reached, especially since every position turns out to face an identical overall distribution of the robot's moves, making a single frequency count sufficient to determine the best choice everywhere at once.

> **Time and Space Complexity**
> 
> Time: exponential in the sequence length, from trying every candidate.  
> Space: O(sequence length), for a candidate answer.

This motivates counting move frequencies once and repeating the single best move throughout instead.

---

## Optimize the Solution

Count how many times each of the 3 possible moves appears in the robot's sequence. Determine which single move beats the most frequently occurring 1, and repeat that same move at every position in your own answer.

![Counting move frequencies once and repeating the single best move everywhere replaces testing every possible candidate sequence.](../images/cf-1380b-universal-solution/1786442444558-106757068.png)

*Counting move frequencies once and repeating the single best move everywhere replaces testing every possible candidate sequence.*

- Scan through the robot's sequence once, tallying how many times each of the 3 possible moves occurs.
- Determine which move occurs most frequently, breaking ties arbitrarily among equally frequent moves.
- Determine which single move beats this most frequent move.
- Build your final answer by repeating this single winning move at every position, for the full length of the sequence.
- Report this repeated sequence as the final answer.

---

## Optimized Solution

### Dry run for robot sequence rock, rock, rock, rock

Counting move frequencies shows rock occurring 4 times, far more than the others, so paper, which beats rock, is chosen as the single move to repeat, giving the final answer of paper repeated 4 times, matching the earlier walkthrough exactly.

### Why This Works

Since any 1 fixed position in your own answer ends up facing every single move in the robot's sequence exactly once as the starting position varies across every possibility, the total number of wins that position contributes depends only on how many of the robot's moves your chosen move at that position beats, a quantity that is identical regardless of which position is being considered, so choosing whichever single move beats the most frequently occurring move in the robot's sequence, and repeating it everywhere, correctly maximizes the total win count across every position simultaneously, and therefore the average as well.

### Code walkthrough

**python**

```python
def solve(n, s):
    counts = {'R': 0, 'S': 0, 'P': 0}
    for move in s:
        counts[move] += 1

    beats_map = {'R': 'P', 'S': 'R', 'P': 'S'}
    most_common = max(counts, key=lambda move: counts[move])
    winning_move = beats_map[most_common]

    return winning_move * n
```

**java**

```java
static String solve(int n, String s) {
    Map<Character, Integer> counts = new HashMap<>();
    counts.put('R', 0);
    counts.put('S', 0);
    counts.put('P', 0);
    for (char move : s.toCharArray()) {
        counts.put(move, counts.get(move) + 1);
    }

    Map<Character, Character> beatsMap = Map.of('R', 'P', 'S', 'R', 'P', 'S');
    char mostCommon = 'R';
    for (char move : counts.keySet()) {
        if (counts.get(move) > counts.get(mostCommon)) mostCommon = move;
    }
    char winningMove = beatsMap.get(mostCommon);

    StringBuilder sb = new StringBuilder();
    for (int i = 0; i < n; i++) sb.append(winningMove);
    return sb.toString();
}
```

**cpp**

```cpp
string solve(int n, string s) {
    unordered_map<char, int> counts = {{'R', 0}, {'S', 0}, {'P', 0}};
    for (char move : s) counts[move]++;

    unordered_map<char, char> beatsMap = {{'R', 'P'}, {'S', 'R'}, {'P', 'S'}};
    char mostCommon = 'R';
    for (auto& [move, count] : counts) {
        if (count > counts[mostCommon]) mostCommon = move;
    }
    char winningMove = beatsMap[mostCommon];

    return string(n, winningMove);
}
```

---

## Further Optimization (If Possible)

Since the robot's sequence only ever needs to be scanned once to count move frequencies, and building the final answer takes time proportional only to its length, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every move in the robot's sequence must be examined at least once to determine the frequency counts, so no approach can skip fewer than 1 full pass over the sequence.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every candidate sequence) | Exponential in the sequence length | O(sequence length) | Correct only on tiny sequences, utterly infeasible otherwise. |
| Frequency count, then repeat the best move | O(sequence length) | O(1) additional space beyond the answer | The expected and correct approach, exploiting the identical contribution of every position. |

---

## Key Takeaways

The core idea is that averaging over every possible cyclic starting position often collapses an apparently positional decision into a single, uniform choice, since every position ends up facing the exact same overall distribution of opponents.

### Common Mistakes

- Attempting to vary the answer's moves by position, when every position genuinely benefits from the exact same single choice.
- Miscounting which move beats which, mixing up the rock paper scissors relationships.
- Breaking ties among equally frequent moves incorrectly, though any tied choice is equally valid here.
- Simulating every starting position directly instead of recognizing the uniform contribution shortcut.

### Edge Cases

| Case | Detail |
|---|---|
| A robot sequence using only 1 move throughout | Correctly results in repeating the single move that beats it, winning every round regardless of starting position. |
| A robot sequence with all 3 moves equally frequent | Correctly results in any single repeated move being equally optimal, since all 3 choices tie. |
| A robot sequence of length 1 | Correctly reduces to simply choosing the move that beats the robot's single move. |
| 2 moves tied for most frequent, with the third less common | Correctly handled, since either of the 2 tied moves leads to an equally optimal repeated answer. |

### Interview Tips

This problem rewards recognizing that averaging over every cyclic shift of a repeating sequence often means every position faces an identical distribution of outcomes, collapsing what looks like a complex positional optimization into a single frequency count. Clearly explaining why any 1 position sees every opponent move exactly once across all starting points demonstrates a solid grasp of this averaging insight.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the robot's starting position were not uniformly random but weighted differently, think about how the uniform contribution property would break down, requiring a weighted frequency count instead.  
>   
> If they say what if you needed to guarantee a win in the worst case rather than maximize the average, think about how this would become an entirely different, adversarial style problem.  
>   
> If they say can you also compute the exact maximum average value, not just an optimal sequence, think about how the frequency counts already determine that value directly.

### Interview Follow up Questions

- How would you compute the exact maximum average win value, not just a sequence achieving it?
- How would this approach change if the robot's starting position were weighted rather than uniformly random?
- What would change if you needed to guarantee a win in the worst possible starting position instead of maximizing the average?
- How would you adapt this approach to a variant of the game with more than 3 possible moves?

### Pattern Connections

- Uniform cyclic averaging, a recurring technique whenever every position in a repeating structure ends up facing an identical overall distribution.
- Frequency counting followed by a single greedy choice, a widely applicable pattern whenever a decision can be reduced to picking the best response against a known distribution.
- Reducing positional complexity through symmetry, a broader strategy whenever cyclic or repeated structure eliminates the need to treat positions differently.

> **Complexity Summary**
> 
> The frequency count, then repeat the best move approach runs in O(sequence length) time, using O(1) additional space beyond the final answer.

---

## Final Summary

- Pattern: frequency based greedy repetition exploiting uniform cyclic averaging.
- Core Idea: every position in the answer faces an identical overall distribution of the robot's moves, so the very same single choice is optimal everywhere.
- Time: O(sequence length), from 1 pass counting frequencies.
- Space: O(1) additional space beyond the final answer.
- Most Important Observation: as the starting position varies across every possibility, any 1 fixed position faces every 1 of the robot's moves exactly once.
- Interview Difficulty: beginner, a clean introduction to exploiting uniform averaging over cyclic shifts.
- One line memory trick: count the robot's most frequent move, then repeat whichever move beats it everywhere.

---

# Practice in the code editor

## Problem

You found a bot that plays Rock Paper Scissors. The bot uses a string s = s_1 s_2 ... s_n of length n, where each character is R (rock), S (scissors) or P (paper).

Before the game the bot chooses a starting index pos (1 <= pos <= n). In the first round it plays s_pos, in the second round s_(pos+1), and so on; after s_n it goes back to s_1. Rock beats scissors, scissors beat paper and paper beats rock.

You will play n rounds and know the string s, but you do not know pos. You choose your moves c_1 c_2 ... c_n in advance. If the bot starts from index pos, let win(pos) be the number of rounds you win. Choose c_1 c_2 ... c_n so that the average (win(1) + win(2) + ... + win(n)) / n is as large as possible.

Every position of your string meets every character of s exactly once over all starting positions, so the best choice is to repeat, n times, the move that beats the bot's most frequent character. Codeforces accepts any optimal string; the tests here expect exactly that constant string, where a tie in frequency is broken in the order R, then S, then P.

Note: the original Codeforces problem has several test cases; this version reads a single string.

Input format:
A single line containing the string s.

Output format:
Print a string of n characters, each R, S or P: the move that beats the bot's most frequent character (ties broken in the order R, S, P), repeated n times.

## Examples

**Example 1**

```
Input:  s = "RRRR"
Output: PPPP
```

The bot always plays rock, so paper wins every round for every starting position.
**Example 2**

```
Input:  s = "RSP"
Output: PPP
```

R, S and P each appear once, so the tie goes to R and the answer repeats paper, the move that beats rock. Any constant string wins 1 round per start, which is optimal.
**Example 3**

```
Input:  s = "SSSS"
Output: RRRR
```

The bot always plays scissors, so rock wins every round.

## Constraints

- `1 <= n <= 2 * 10^5`
- `s consists only of the characters R, S and P`

## Hints

<details><summary>Hint 1</summary>

As the starting position varies, any 1 fixed position in your answer faces every robot move exactly once.

</details>

<details><summary>Hint 2</summary>

This means every position benefits from the exact same single best choice.

</details>

<details><summary>Hint 3</summary>

Count the robot's most frequent move, then repeat whichever move beats it.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;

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
        String s = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
RRRR
```

Expected output:

```
PPPP
```

