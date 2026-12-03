# Even-Odd Game

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: games, greedy, sortings · Category: CF game Theory

> Determining the winner of an alternating removal game where Alice scores from even values and Bob scores from odd values, by recognizing that always taking the overall largest remaining value is optimal for both players.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1472d-even-odd-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1472d-even-odd-game

## 1. Problem Statement

Alice and Bob play a game with an array of n integers, taking turns with Alice moving first. On each turn, a player chooses any remaining value and removes it from the array. If Alice chooses an even value, she adds it to her score, and odd values give her nothing. If Bob chooses an odd value, he adds it to his score, and even values give him nothing. Once the array is empty, whoever has the higher score wins, or the game is declared a tie if the scores are equal. We need to determine the outcome when both players play optimally.

![Alice only scores from even values and Bob only scores from odd values, and every chosen value is removed regardless of whether it scored.](../images/cf-1472d-even-odd-game/1786229273053-913300806.png)

*Alice only scores from even values and Bob only scores from odd values, and every chosen value is removed regardless of whether it scored.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the winner of a turn based removal game where Alice scores from even values and Bob scores from odd values, both playing optimally. |
| Input | First line has t. Each test case has n on one line, followed by the n array values on the next line. |
| Output | For each test case, print Alice, Bob, or Tie. |
| Constraints | 1 <= t <= 10^4, 1 <= n <= 2 times 10^5, 1 <= a_i <= 10^9, and the sum of n across all test cases is bounded by 2 times 10^5. |
| Requirements | Alice always moves first, and every value gets removed from the array by the end of the game, whether or not it contributed to anyone's score. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Recognize that the single largest remaining value is always the best move, whether taking it scores points or denies the opponent. |
| Difficulty | Intermediate |
| Tags | Games, Greedy, Sortings |
| Interview Focus | Recognizing that grabbing the overall largest remaining value is always correct, since it either directly benefits the player taking it or removes the largest possible benefit from the opponent. |

---

## 3. Understand the Problem

At any point in the game, the single largest remaining value in the array carries the most weight of anything left. If it happens to be the type of value the current player benefits from, taking it maximizes their own gain. If it happens to be the type the opponent benefits from instead, taking it denies the opponent their largest possible future gain. Either way, the largest remaining value is always at least as good a choice as any other, which means both players should simply take turns removing whatever the current largest remaining value happens to be.

> **A Simple Way to Picture This**
> 
> Picture a shared pile of treasure where some coins are gold, which only you can spend, and some are silver, which only your rival can spend. Whenever it is your turn, grabbing the single most valuable coin left is always smart, since it either fills your own pocket directly, or, if it happens to be a silver coin, it keeps your rival from ever getting their hands on the most valuable coin available.

---

## 4. Understand with Examples

### Example: alternating scoring

With the array 5, 2, 7, 3, sorting from largest to smallest gives 7, 5, 3, 2. Alice takes 7 first, which is odd and gives her nothing. Bob takes 5 next, which is odd and adds 5 to his score. Alice takes 3, odd again, nothing gained. Bob takes 2, which is even and gives him nothing either. The final scores are Alice 0 and Bob 5, so Bob wins, matching the known correct answer.

![Always taking the current largest remaining value, whether it scores or denies, leads to the correct optimal outcome.](../images/cf-1472d-even-odd-game/1786229276396-18930854.png)

*Always taking the current largest remaining value, whether it scores or denies, leads to the correct optimal outcome.*

### Example: an easy win

With the array 7, 8, sorting from largest to smallest gives 8, 7. Alice takes 8 first, which is even and adds 8 to her score. Bob takes 7 next, which is odd and adds 7 to his score. The final scores are Alice 8 and Bob 7, so Alice wins by a single point, matching the known correct answer.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: at every point in the game, the single largest remaining value is either the best possible gain for the current player, or the biggest possible denial against the opponent.  
>   
> Observation 2: since taking any other value would leave this largest value available for the opponent to potentially benefit from later, taking it immediately is never worse than any alternative.  
>   
> Observation 3: this means the entire optimal game can be simulated by simply sorting all the values from largest to smallest and having the players alternate taking them in that fixed order.  
>   
> Observation 4: whether a taken value actually contributes to a score depends only on its own parity and whose turn it currently is, which can be checked directly while walking through the sorted order.

![Always taking the current overall largest remaining value is simultaneously the best offensive and defensive choice for both players.](../images/cf-1472d-even-odd-game/1786229279866-242650438.png)

*Always taking the current overall largest remaining value is simultaneously the best offensive and defensive choice for both players.*

This turns a problem that looks like it needs deep strategic reasoning into simply sorting the array once and simulating turns in that fixed order.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to recursively try every possible remaining value on each player's turn, tracking both players' running scores through every possible sequence of choices.

### Step by step algorithm

- On the current player's turn, try removing every possible remaining value from the array.
- For each choice, update the appropriate player's score if the value matches what they can benefit from.
- Recursively determine the best achievable outcome from the resulting position for the player who just moved.
- Keep whichever choice leads to the best possible advantage for the current player, and combine this across the whole recursive search.

![Recursively exploring every possible sequence of choices eventually finds the true optimal outcome, but the number of reachable states explodes very quickly.](../images/cf-1472d-even-odd-game/1786229282117-968940208.png)

*Recursively exploring every possible sequence of choices eventually finds the true optimal outcome, but the number of reachable states explodes very quickly.*

**python**

```python
def exact_result(a):
    n = len(a)
    a = tuple(sorted(a))
    memo = {}

    def rec(state, alice_turn):
        if not state:
            return (0, 0)
        key = (state, alice_turn)
        if key in memo:
            return memo[key]

        best = None
        # trying every possible remaining value for the current
        # player's turn is correct but explodes far too quickly
        for i in range(len(state)):
            v = state[i]
            rest = state[:i] + state[i + 1:]
            sa, sb = rec(rest, not alice_turn)
            if alice_turn and v % 2 == 0:
                sa += v
            if not alice_turn and v % 2 == 1:
                sb += v
            if best is None:
                best = (sa, sb)
            elif alice_turn and (sa - sb) > (best[0] - best[1]):
                best = (sa, sb)
            elif not alice_turn and (sb - sa) > (best[1] - best[0]):
                best = (sa, sb)

        memo[key] = best
        return best

    sa, sb = rec(a, True)
    if sa > sb:
        return "Alice"
    if sb > sa:
        return "Bob"
    return "Tie"


def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))
        print(exact_result(a))


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively trying every possible remaining value for the current
// player's turn, tracking both running scores through every branch,
// is only shown conceptually here, since the number of reachable
// states grows factorially with the array size.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively explore every possible
        // order of picks, with each player choosing to maximize their
        // own eventual advantage at every step.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Recursively trying every possible remaining value for the current
// player's turn, tracking both running scores through every branch,
// is only shown conceptually here, since the number of reachable
// states grows factorially with the array size.
int main() {
    // A real brute force would recursively explore every possible
    // order of picks, with each player choosing to maximize their
    // own eventual advantage at every step.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every possible remaining value at every turn directly matches the actual rules of the game, making correctness obvious.
- The number of distinct reachable states grows factorially with the size of the array.
- This makes the recursive search completely impractical for anything beyond a small handful of values.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence of choices from both players and determines the true optimal outcome through exhaustive search.

> **Time and Space Complexity**
> 
> Time: O(n factorial) in the worst case, since every possible ordering of removals could be explored.  
> Space: O(n factorial), to store every distinct state's computed result.

With n allowed up to 200000, this factorial search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of arrays.

---

## 8. Optimize the Solution

Instead of simulating the game at all, we sort the array from largest to smallest once, and simulate the turns directly in that fixed order, adding each value to whichever player's score it qualifies for.

- Sort the entire array from largest value to smallest value.
- Walk through the sorted array, alternating turns starting with Alice.
- On Alice's turn, add the current value to her score only if it is even. On Bob's turn, add the current value to his score only if it is odd.
- After processing every value, compare the two final scores to determine Alice, Bob, or a tie.

---

## 9. Optimized Solution

### Dry run on the first sample

With the array 5, 2, 7, 3, sorting from largest to smallest gives 7, 5, 3, 2. Alice's turn on 7, odd, no score. Bob's turn on 5, odd, Bob scores 5. Alice's turn on 3, odd, no score. Bob's turn on 2, even, no score for Bob either. Final scores are Alice 0, Bob 5, giving Bob the win, exactly matching the known correct answer.

### Why This Works

Since the single largest remaining value at any point is always at least as good a choice as any other, whether it directly scores for the current player or denies the opponent their best remaining option, always taking it is a fully optimal strategy for both sides simultaneously. This means the entire game plays out in the exact fixed order of the sorted array, letting the final scores be computed directly with a single pass instead of any real decision making during simulation.

![Sorting the array once and simulating turns in that fixed order directly produces the optimal final scores for both players.](../images/cf-1472d-even-odd-game/1786229283762-341400968.png)

*Sorting the array once and simulating turns in that fixed order directly produces the optimal final scores for both players.*

### Code walkthrough

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))
        a.sort(reverse=True)

        alice = bob = 0
        for i, v in enumerate(a):
            if i % 2 == 0:  # Alice's turn
                if v % 2 == 0:
                    alice += v
            else:  # Bob's turn
                if v % 2 == 1:
                    bob += v

        if alice > bob:
            print("Alice")
        elif bob > alice:
            print("Bob")
        else:
            print("Tie")


if __name__ == "__main__":
    main()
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
            Integer[] a = new Integer[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            Arrays.sort(a, Collections.reverseOrder());

            long alice = 0, bob = 0;
            for (int i = 0; i < n; i++) {
                int v = a[i];
                if (i % 2 == 0) {
                    if (v % 2 == 0) alice += v;
                } else {
                    if (v % 2 == 1) bob += v;
                }
            }

            if (alice > bob) sb.append("Alice\n");
            else if (bob > alice) sb.append("Bob\n");
            else sb.append("Tie\n");
        }
        System.out.print(sb);
    }
}
```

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
        vector<long long> a(n);
        for (auto& x : a) cin >> x;
        sort(a.rbegin(), a.rend());

        long long alice = 0, bob = 0;
        for (int i = 0; i < n; i++) {
            if (i % 2 == 0) {
                if (a[i] % 2 == 0) alice += a[i];
            } else {
                if (a[i] % 2 == 1) bob += a[i];
            }
        }

        if (alice > bob) cout << "Alice\n";
        else if (bob > alice) cout << "Bob\n";
        else cout << "Tie\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since the array must be sorted at least once, and computing the final scores afterward only requires a single linear pass, this approach already runs in the minimum possible time relative to sorting the input.

> **Why There Is Nothing Left to Improve**
> 
> Sorting the array already takes the dominant share of the work, and the single linear pass afterward to compute both scores cannot be avoided, since every value must be read at least once.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively simulate every sequence of picks) | O(n factorial) | O(n factorial) | Only useful for confirming correctness on tiny arrays, utterly infeasible otherwise. |
| Optimized (sort once, simulate in fixed order) | O(n log n) | O(n) | The expected answer, dominated entirely by the initial sort. |

---

## 12. Key Takeaways

The core idea is that when a single move can be simultaneously the best possible offense and the best possible defense, the entire optimal game collapses into one fixed, predictable order that both players simply follow.

### Common Mistakes

- Trying to separately prioritize taking your own beneficial values before considering denial moves, instead of recognizing that the single largest remaining value already captures both considerations at once.
- Forgetting that a taken value still gets removed from the array even when it does not contribute to anyone's score.
- Mixing up whose turn corresponds to which position in the sorted order, especially when checking even and odd conditions.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All values in the array are even | Only Alice can ever score, since Bob never has an odd value available to take advantage of. |
| All values in the array are odd | Only Bob can ever score, since Alice never has an even value available to take advantage of. |
| A single element array | Alice takes it alone, scoring only if that single value happens to be even. |
| Many duplicate values | The sorted order still processes them correctly one at a time, regardless of how many duplicates exist. |

### Interview Tips

This problem is a strong test of recognizing when a single greedy choice serves as both the best offensive and defensive move simultaneously, collapsing an entire adversarial game into one fixed, easily simulated order. Explaining clearly why the overall largest remaining value is always the correct choice for both players shows strong greedy reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says should a player always take their own most beneficial value first, think about what happens if the opponent's most valuable option is even larger and left unclaimed.  
> If they say why does taking the overall largest value work for both offense and defense at once, think about what the alternative of leaving it behind would actually cost the current player.  
> If they say what if there were three players with three different value types, think about whether the same single largest value greedy idea would still fully capture every player's interests.

### Interview Follow up Questions

- How would you formally prove that taking the overall largest remaining value is always optimal for both players simultaneously?
- How would the approach change if scores needed to be doubled for values above some threshold?
- What would happen if a third player were introduced who scored from values divisible by three?

### Pattern Connections

- Any two player alternating game where a single quantity, like overall value, simultaneously represents both the best gain and the best denial.
- Greedy games where sorting once upfront replaces the need for any real decision making during simulation.
- Problems where verifying a suspected greedy strategy against a full adversarial game search on small cases builds confidence before trusting it at scale.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting the array once, followed by an O(n) pass to compute both final scores, using O(n) space for the sorted array.

---

## 13. Final Summary

- Pattern: recognize that the single largest remaining value is always the best move, whether taking it scores points or denies the opponent.
- Core Idea: since the overall largest remaining value is simultaneously the best possible gain and the best possible denial, sorting the array once and simulating turns in that fixed order gives the true optimal result for both players.
- Time: O(n log n) for the optimized method, O(n factorial) for the brute force method.
- Space: O(n) for the optimized method, O(n factorial) for the brute force method.
- Most Important Observation: a single greedy move can sometimes serve as both the best offensive and defensive choice at once, fully deciding an entire adversarial game's optimal play.
- Interview Difficulty: intermediate, a clean example of a dual purpose greedy strategy replacing full game simulation.
- One line memory trick: sort everything from biggest to smallest, and let each player simply take their turn down that list.

---

# Practice in the code editor

## Problem

During their New Year holidays, Alice and Bob play the following game using an array a of n integers:
- Players take turns, and Alice moves first.
- On each turn a player chooses any remaining element and removes it from the array.
- If Alice chooses an even value, she adds it to her score. If she chooses an odd value, her score does not change.
- If Bob chooses an odd value, he adds it to his score. If he chooses an even value, his score does not change.

When the array becomes empty the game ends. The player with the higher score wins. If the scores are equal, the game is a tie.

For example, if n = 4 and a = [5, 2, 7, 3], the game could go as follows (there are other options):
- Alice chooses 2 and gets two points, so her score is 2 and a = [5, 7, 3].
- Bob chooses 5 and gets five points, so his score is 5 and a = [7, 3].
- Alice chooses 7 and gets no points, so her score stays 2 and a = [3].
- Bob chooses 3 and gets three points, so his score is 8 and the array is empty.
- Bob has more points, so he wins.

Find out who wins if both players play optimally. The array may contain duplicate values. Scores can exceed 2^31, so use 64-bit integers.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, and the second contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print, on its own line, Alice if Alice wins, Bob if Bob wins, or Tie if the game is a tie.

## Examples

**Example 1**

```
Input:  t = 4, cases: a = [5,2,7,3], a = [3,2,1], a = [2,2,2,2], a = [7,8]
Output: Bob
Tie
Alice
Alice
```

Case 1: Bob wins as shown in the statement. Case 2: if Alice takes 2 first, Bob takes 3 and wins 3 to 2. So Alice takes 3 to deny Bob. Now with [2,1] left, if Bob takes 1, Alice takes 2 and wins 2 to 1, so Bob takes 2 and the game ends 0 to 0, a Tie. Case 3: Alice takes two of the 2s for 4 points and Bob gets 0, so Alice wins. Case 4: Alice takes 8 and Bob takes 7, so 8 beats 7 and Alice wins.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

The single largest remaining value is always the best move: it's the biggest possible gain if it's your type, or the biggest possible denial if it's the opponent's.

</details>

<details><summary>Hint 2</summary>

This means both players optimally just take turns removing the overall largest remaining value, in a fixed sorted order.

</details>

<details><summary>Hint 3</summary>

Sort descending, simulate turns (Alice on even indices, Bob on odd), and sum scores by checking each value's parity against whose turn it is.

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
        vector<long long> a(n);
        for (auto& x : a) cin >> x;

        // Write your solution here.
        // Sort descending, simulate alternating turns, sum each player's qualifying values.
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
            Integer[] a = new Integer[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
            // Sort descending, simulate alternating turns, sum each player's qualifying values.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))

        # Write your solution here.
        # Sort descending, simulate alternating turns, sum each player's qualifying values.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
const output = [];
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Sort descending, simulate alternating turns, sum each player's qualifying values.
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
4
4
5 2 7 3
3
3 2 1
4
2 2 2 2
2
7 8
```

Expected output:

```
Bob
Tie
Alice
Alice
```

