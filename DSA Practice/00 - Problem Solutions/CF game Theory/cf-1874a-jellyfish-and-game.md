# Jellyfish and Game

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: games, greedy · Category: CF game Theory

> Finding Jellyfish's final apple total after k rounds of alternating optimal swaps, by recognizing that only round 1 and round 2 ever need to be simulated before the pattern repeats.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1874a-jellyfish-and-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1874a-jellyfish-and-game

## 1. Problem Statement

Jellyfish has n apples with given values, and Gellyfish has m apples with given values. They play a game of k rounds. On odd numbered rounds, Jellyfish may swap one of her apples with one of Gellyfish's apples, or do nothing. On even numbered rounds, Gellyfish gets the same choice instead. Both players always act to maximize the total value of their own apples. We need to find the total value of Jellyfish's apples after all k rounds have been played, given both play optimally.

![Each round the current player may swap one apple with the other side, always trying to maximize their own total.](../images/cf-1874a-jellyfish-and-game/1786228956069-150340527.png)

*Each round the current player may swap one apple with the other side, always trying to maximize their own total.*

| Field | Detail |
|---|---|
| Problem Summary | Find Jellyfish's total apple value after k rounds of alternating single swaps, where each player always acts to maximize their own total. |
| Input | First line has t. Each test case has n, m, and k on one line, then Jellyfish's n apple values, then Gellyfish's m apple values. |
| Output | For each test case, Jellyfish's final total apple value. |
| Constraints | 1 <= t <= 2000, 1 <= n, m <= 50, 1 <= k <= 10^9, and 1 <= a_i, b_i <= 10^9. |
| Requirements | Jellyfish moves on odd rounds, Gellyfish moves on even rounds, and each move is either exactly one swap or doing nothing. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Recognize that only the very first two rounds ever need to be actually played out. |
| Difficulty | Intermediate |
| Tags | Games, Greedy |
| Interview Focus | Recognizing that each player's single best move each turn is always to swap their own smallest apple for the opponent's largest one if that helps, and that this quickly settles into a pattern repeating every two rounds. |

---

## 3. Understand the Problem

On any given turn, the player moving is only ever allowed a single swap, so their best possible choice is always to trade away their own smallest apple for the opponent's largest apple, but only if doing so actually increases their own total, since giving up a larger apple for a smaller one would only ever hurt them. Since both players repeatedly apply this exact same reasoning turn after turn, the two piles of apples quickly settle into a stable back and forth pattern, where the outcome right after an odd round always looks the same, and the outcome right after an even round always looks the same too.

> **A Simple Way to Picture This**
> 
> Picture two neighbors repeatedly trading their least valuable item for the other's most valuable item, whenever that trade actually benefits them personally. After the very first trade or two, both neighbors settle into a steady rhythm, where the situation right after neighbor one's turn always looks identical, and the situation right after neighbor two's turn always looks identical too, repeating that same two step rhythm forever afterward.

---

## 4. Understand with Examples

### Example: a single beneficial swap

With Jellyfish holding 1 and 2, and Gellyfish holding 3 and 4, and only 1 round to play, Jellyfish compares her smallest apple, 1, against Gellyfish's largest apple, 4. Since 1 is less than 4, swapping clearly benefits her, so she trades her 1 for his 4, bringing her total from 3 up to 6, matching the known correct answer.

![Swapping your own smallest apple for the opponent's largest apple is always the single best trade available, whenever it actually helps.](../images/cf-1874a-jellyfish-and-game/1786228960285-77008984.png)

*Swapping your own smallest apple for the opponent's largest apple is always the single best trade available, whenever it actually helps.*

### Example: a repeating back and forth

With Jellyfish holding a single apple worth 1 and Gellyfish holding a single apple worth 2, played over 10000 rounds, the two apples simply swap back and forth every single round, since each player always benefits from having the larger value. After an even number of total rounds, the apples end up exactly back where they started, giving Jellyfish her original value of 1, matching the known correct answer.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: on any turn, a player's single best possible move is always to swap their own smallest apple for the opponent's largest apple, but only when that swap actually increases their own total.  
>   
> Observation 2: since both players apply this exact same greedy reasoning every single turn, the situation right after any odd numbered round always matches the situation right after any other odd numbered round, and the same holds for even numbered rounds.  
>   
> Observation 3: this means only the outcome right after round 1 and the outcome right after round 2 ever actually need to be computed, since every later round simply repeats one of these two outcomes.  
>   
> Observation 4: to find the answer for any value of k, simply check whether k is odd or even, and report the corresponding one of these two precomputed outcomes.

![The outcome after round 1 repeats for every later odd round, and the outcome after round 2 repeats for every later even round.](../images/cf-1874a-jellyfish-and-game/1786228963631-170021754.png)

*The outcome after round 1 repeats for every later odd round, and the outcome after round 2 repeats for every later even round.*

This turns a problem that looks like it needs simulating up to a billion individual rounds into simulating just the first two rounds and then checking a single parity.

---

## 6. Brute Force Solution

A more direct but far too slow way to think about this is to actually play out every single one of the k rounds one at a time, updating both piles of apples after each individual swap decision.

### Step by step algorithm

- For each round from 1 to k, determine whose turn it is based on whether the round number is odd or even.
- On the current player's turn, compare their smallest apple against the opponent's largest apple.
- If swapping would increase the current player's total, perform the swap, exchanging those two specific apples between the two piles.
- After all k rounds have been played this way, report the total value of Jellyfish's apples.

![Actually playing out every single round one at a time eventually reaches the correct final answer, but k can be far too large for this to finish in time.](../images/cf-1874a-jellyfish-and-game/1786228967893-664498903.png)

*Actually playing out every single round one at a time eventually reaches the correct final answer, but k can be far too large for this to finish in time.*

**python**

```python
def play_round(mover, other, mover_turn_is_jellyfish):
    # the mover swaps their smallest apple for the opponent's largest,
    # but only if that actually increases the mover's own total
    mn = min(mover)
    mx = max(other)
    if mn < mx:
        mover.remove(mn)
        mover.append(mx)
        other.remove(mx)
        other.append(mn)


def main():
    n, m, k = map(int, input().split())
    a = list(map(int, input().split()))
    b = list(map(int, input().split()))

    # actually playing out every single one of the k rounds is correct,
    # but k can be as large as a billion, so this never finishes in time
    for i in range(1, k + 1):
        if i % 2 == 1:
            play_round(a, b, True)
        else:
            play_round(b, a, False)

    print(sum(a))


if __name__ == "__main__":
    main()
```

**java**

```java
// Actually playing out every single one of the k rounds one at a time
// is only shown conceptually here, since k can be as large as a
// billion, making a full round by round simulation far too slow.
public class Main {
    public static void main(String[] args) {
        // A real brute force would replay every round exactly as
        // described, swapping the mover's smallest apple for the
        // opponent's largest whenever that helps the mover.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Actually playing out every single one of the k rounds one at a time
// is only shown conceptually here, since k can be as large as a
// billion, making a full round by round simulation far too slow.
int main() {
    // A real brute force would replay every round exactly as
    // described, swapping the mover's smallest apple for the
    // opponent's largest whenever that helps the mover.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Playing out every round exactly as described directly matches the problem's own rules, making correctness obvious.
- Since k can be as large as a billion, looping through every single round individually takes far too long to ever finish.
- This approach wastes enormous effort repeating the same two outcomes over and over once the pattern has already settled.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely replays every single round exactly according to the rules and each player's optimal single swap decision.

> **Time and Space Complexity**
> 
> Time: O(k times (n plus m)), since every one of the k rounds requires scanning both piles to find the relevant minimum and maximum.  
> Space: O(n plus m), to store both piles of apples.

With k allowed up to a billion, this approach is far too slow to ever complete within a reasonable time limit.

---

## 8. Optimize the Solution

Instead of playing out every round individually, we simulate only round 1 and round 2 explicitly, and then use the parity of k to decide which of these two outcomes is the actual final answer.

- Simulate round 1, letting Jellyfish swap her smallest apple for Gellyfish's largest apple if that benefits her, and record her total afterward.
- Simulate round 2 next, letting Gellyfish do the same for himself using the updated piles, and record Jellyfish's total afterward.
- Check whether k is odd or even.
- If k is odd, output the total recorded right after round 1. If k is even, output the total recorded right after round 2.

---

## 9. Optimized Solution

### Dry run on the second sample

With Jellyfish holding 1 and Gellyfish holding 2, round 1 has Jellyfish swap her 1 for his 2, bringing her total to 2. Round 2 then has Gellyfish swap his new 1 back for Jellyfish's 2, bringing her total back down to 1. Since k equals 10000, which is even, the answer is the total recorded after round 2, which is 1, exactly matching the known correct answer.

### Why This Works

Since each player's single best move is always fully determined by their current smallest apple and the opponent's current largest apple, and both players apply this exact same reasoning every turn, the entire sequence of rounds settles into a fixed two step rhythm starting from the very first round. This means every later odd round produces the exact same outcome as round 1, and every later even round produces the exact same outcome as round 2, making it completely unnecessary to ever simulate beyond these first two rounds, regardless of how large k actually is.

![Simulating only round 1 and round 2, then checking whether k is odd or even, directly gives the true final answer.](../images/cf-1874a-jellyfish-and-game/1786228974994-980852581.png)

*Simulating only round 1 and round 2, then checking whether k is odd or even, directly gives the true final answer.*

### Code walkthrough

**python**

```python
def play_round(mover, other):
    mn = min(mover)
    mx = max(other)
    if mn < mx:
        mover.remove(mn)
        mover.append(mx)
        other.remove(mx)
        other.append(mn)


def main():
    n, m, k = map(int, input().split())
    a = list(map(int, input().split()))
    b = list(map(int, input().split()))

    # only round 1 and round 2 ever need to be played out; everything
    # after that just repeats one of these two outcomes forever
    play_round(a, b)
    sum_after_round1 = sum(a)

    play_round(b, a)
    sum_after_round2 = sum(a)

    if k % 2 == 1:
        print(sum_after_round1)
    else:
        print(sum_after_round2)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static void playRound(List<Long> mover, List<Long> other) {
        long mn = Collections.min(mover);
        long mx = Collections.max(other);
        if (mn < mx) {
            mover.remove(mn);
            mover.add(mx);
            other.remove(mx);
            other.add(mn);
        }
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt(), m = sc.nextInt();
            long k = sc.nextLong();
            List<Long> a = new ArrayList<>(), b = new ArrayList<>();
            for (int i = 0; i < n; i++) a.add(sc.nextLong());
            for (int i = 0; i < m; i++) b.add(sc.nextLong());

            playRound(a, b);
            long sumAfterRound1 = a.stream().mapToLong(Long::longValue).sum();

            playRound(b, a);
            long sumAfterRound2 = a.stream().mapToLong(Long::longValue).sum();

            sb.append(k % 2 == 1 ? sumAfterRound1 : sumAfterRound2).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void playRound(vector<long long>& mover, vector<long long>& other) {
    auto moverMinIt = min_element(mover.begin(), mover.end());
    auto otherMaxIt = max_element(other.begin(), other.end());
    long long mn = *moverMinIt, mx = *otherMaxIt;
    if (mn < mx) {
        *moverMinIt = mx;
        *otherMaxIt = mn;
    }
}

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n, m;
        long long k;
        cin >> n >> m >> k;
        vector<long long> a(n), b(m);
        for (auto& x : a) cin >> x;
        for (auto& x : b) cin >> x;

        playRound(a, b);
        long long sumAfterRound1 = accumulate(a.begin(), a.end(), 0LL);

        playRound(b, a);
        long long sumAfterRound2 = accumulate(a.begin(), a.end(), 0LL);

        cout << (k % 2 == 1 ? sumAfterRound1 : sumAfterRound2) << "\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since finding the minimum and maximum apple in each pile only takes time proportional to the number of apples, and only two rounds are ever simulated regardless of k, this approach already runs in the minimum possible time relative to the size of the two apple piles.

> **Why There Is Nothing Left to Improve**
> 
> Every apple in both piles must be read at least once to find the relevant minimum and maximum values, and simulating only two rounds regardless of k already matches the minimum possible work needed.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (play out every one of the k rounds) | O(k times (n plus m)) | O(n + m) | Correct but far too slow once k grows large. |
| Optimized (simulate only round 1 and round 2) | O(n + m) | O(n + m) | The expected answer, needing only two rounds regardless of k. |

---

## 12. Key Takeaways

The core idea is that a repeated greedy single swap decision, made identically by both players every turn, quickly locks the entire process into a fixed two step rhythm, making it unnecessary to ever simulate beyond the very first two rounds.

### Common Mistakes

- Forgetting to check whether the swap actually benefits the current player before performing it, and swapping unconditionally instead.
- Mixing up which player moves on odd rounds versus even rounds.
- Attempting to simulate a large number of rounds directly instead of recognizing that only the first two outcomes ever matter.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equal to 1 | Only round 1 is ever played, so the answer is simply the total recorded right after that single round. |
| Neither player ever benefits from swapping | Both piles stay completely unchanged for every single round, regardless of how large k is. |
| A very large k with apples that keep swapping back and forth | The parity of k alone correctly determines which of the two settled outcomes is the final answer. |
| Very large apple values close to the given upper bound | Using a sufficiently large integer type avoids any overflow when summing the totals. |

### Interview Tips

This problem is a strong test of recognizing when a repeated identical greedy decision locks a process into a short, predictable cycle, removing any need to simulate far into the future. Explaining clearly why only round 1 and round 2 ever need to be played out, and why every later round simply repeats one of these two outcomes, shows strong pattern recognition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do you need to simulate every one of the k rounds, think about what happens to the situation once both players have each had exactly one turn.  
> If they say why does the pattern repeat so quickly, think about what information a player's optimal single swap decision actually depends on, and whether that information keeps changing indefinitely.  
> If they say what if players were allowed more than one swap per turn, think about how many rounds might then be needed before the pattern settles.

### Interview Follow up Questions

- How would you formally prove that the pattern always settles by round 2 at the latest?
- How would the approach change if a player could perform two swaps on their turn instead of just one?
- What would happen if the players' goals were reversed, with each trying to minimize their own total instead?

### Pattern Connections

- Any repeated turn based process where each player's optimal decision depends only on the current state, quickly locking the process into a short repeating cycle.
- Problems involving a huge number of steps that can be answered by simulating only a small constant number of them and then extrapolating using parity.
- Greedy exchange problems where trading your worst for the opponent's best is always the single best available move.

> **Complexity Summary**
> 
> The optimized method runs in O(n plus m) time, simulating exactly two rounds regardless of k, using O(n plus m) space for the two apple piles.

---

## 13. Final Summary

- Pattern: recognize that only the very first two rounds ever need to be actually played out.
- Core Idea: each player's optimal single swap decision, repeated identically every turn, locks the whole process into a fixed two step rhythm starting from round 1, so only the outcomes after round 1 and round 2 ever matter.
- Time: O(n + m) for the optimized method, O(k times (n + m)) for the brute force method.
- Space: O(n + m) for both methods.
- Most Important Observation: the entire k round game reduces to checking whether k is odd or even, since every later round simply repeats one of only two possible outcomes.
- Interview Difficulty: intermediate, a clean example of a repeated greedy decision collapsing an enormous number of steps into a short predictable cycle.
- One line memory trick: only rounds 1 and 2 matter, then just check if k is odd or even.

---

# Practice in the code editor

## Problem

Jellyfish has n green apples with values a_1, a_2, ..., a_n and Gellyfish has m green apples with values b_1, b_2, ..., b_m.

They will play a game with k rounds. For i = 1, 2, ..., k in order, they will perform the following actions:
- if i is odd, Jellyfish can choose to swap one of her apples with one of Gellyfish's apples or do nothing;
- if i is even, Gellyfish can choose to swap one of his apples with one of Jellyfish's apples or do nothing.

Both players want to maximize the sum of the values of their apples at the end of the game. Since you are one of the smartest people in the world, Jellyfish wants you to tell her the final sum of the values of her apples after all k rounds of the game. Assume that both Jellyfish and Gellyfish play optimally to maximize the sum of values of their own apples.

A swap exchanges one apple of the current player with one apple of the other player, so both players always keep the same number of apples (n and m respectively).

Input format: The first line contains an integer t, the number of test cases. Each test case consists of three lines. The first line contains three integers n, m and k. The second line contains n integers a_1, a_2, ..., a_n, the values of Jellyfish's apples. The third line contains m integers b_1, b_2, ..., b_m, the values of Gellyfish's apples.

Output format: For each test case print one line with a single integer: the final sum of the values of Jellyfish's apples. The answer can exceed 2^31, so use 64 bit integers.

## Examples

**Example 1**

```
Input:  t = 4
n = 2, m = 2, k = 1, a = [1, 2], b = [3, 4]
n = 1, m = 1, k = 10000, a = [1], b = [2]
n = 4, m = 5, k = 11037, a = [1, 1, 4, 5], b = [1, 9, 1, 9, 8]
n = 1, m = 1, k = 1, a = [2], b = [1]
Output: 6
1
19
2
```

Test 1: there is only one round. Jellyfish swaps her apple of value 1 with Gellyfish's apple of value 4, ending with apples 4 and 2, so the sum is 6.
Test 2: the two players keep taking the larger apple from each other. After an even number of rounds Gellyfish made the last swap, so Jellyfish ends with the apple of value 1.
Test 3: after the last round, made by Jellyfish, her sum is 19.
Test 4: swapping would give Jellyfish the smaller apple, so she does nothing and keeps the apple of value 2.

## Constraints

- `1 <= t <= 2000`
- `1 <= n, m <= 50`
- `1 <= k <= 10^9`
- `1 <= a_i, b_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Each player's optimal single move is always: swap your smallest apple for the opponent's largest, but only if that increases your own total.

</details>

<details><summary>Hint 2</summary>

Since both players repeat this identical greedy reasoning every turn, the outcome after round 1 repeats for every later odd round, and the outcome after round 2 repeats for every later even round.

</details>

<details><summary>Hint 3</summary>

Simulate just round 1 and round 2, then output the round-1 result if k is odd, or the round-2 result if k is even.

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
        int n, m;
        long long k;
        cin >> n >> m >> k;
        vector<long long> a(n), b(m);
        for (auto& x : a) cin >> x;
        for (auto& x : b) cin >> x;

        // Write your solution here.
        // Simulate round 1 then round 2; output based on k's parity.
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
            int n = sc.nextInt(), m = sc.nextInt();
            long k = sc.nextLong();
            long[] a = new long[n], b = new long[m];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();
            for (int i = 0; i < m; i++) b[i] = sc.nextLong();

            // Write your solution here.
            // Simulate round 1 then round 2; output based on k's parity.
        }
    }
}

```

**python**

```python
def main():
    n, m, k = map(int, input().split())
    a = list(map(int, input().split()))
    b = list(map(int, input().split()))

    # Write your solution here.
    # Simulate round 1 then round 2; output based on k's parity.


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
  const [n, m, k] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);
  const b = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Simulate round 1 then round 2; output based on k's parity.
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
4
2 2 1
1 2
3 4
1 1 10000
1
2
4 5 11037
1 1 4 5
1 9 1 9 8
1 1 1
2
1
```

Expected output:

```
6
1
19
2
```

