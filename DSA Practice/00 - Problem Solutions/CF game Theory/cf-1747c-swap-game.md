# Swap Game

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: games, constructive-algorithms · Category: CF game Theory

> Determining the winner of a decrease and swap game by recognizing that the smallest value among all other positions is the true bottleneck, decided by a single comparison against the first slot's starting value.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1747c-swap-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1747c-swap-game

## 1. Problem Statement

Alice and Bob play a game on an array a of n positive integers, taking alternating turns with Alice moving first. On a player's turn, if the first slot of the array is 0, that player loses immediately. Otherwise, the player chooses some other position i, decreases the value in the first slot by 1, and then swaps the first slot with position i. We need to determine the winner when both players play optimally.

![Each turn decreases the first slot by 1 and swaps in a fresh value from elsewhere, and whoever faces a first slot of 0 loses.](../images/cf-1747c-swap-game/1786228837007-417653780.png)

*Each turn decreases the first slot by 1 and swaps in a fresh value from elsewhere, and whoever faces a first slot of 0 loses.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the winner of a turn based game where each move decreases the first array slot by 1 and swaps in a value from another position. |
| Input | First line has t. Each test case has n on one line, followed by the n array values on the next line. |
| Output | For each test case, print Alice or Bob, whoever wins. |
| Constraints | 1 <= t <= 2 times 10^4, 2 <= n <= 10^5, 1 <= a_i <= 10^9, and the sum of n across all test cases is bounded by 2 times 10^5. |
| Requirements | Alice always moves first, and a player facing a first slot value of 0 on their turn loses immediately. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Recognize that only the smallest value among the other positions ever truly matters for the outcome. |
| Difficulty | Intermediate |
| Tags | Games, Constructive Algorithms |
| Interview Focus | Recognizing that a player facing the current first slot value can always choose to swap in the smallest available value elsewhere, meaning the smallest other value acts as the true, unavoidable bound on how long the game can be dragged out. |

---

## 3. Understand the Problem

Every move brings a brand new value into the first slot from somewhere else in the array, after subtracting one from whatever was previously there. Since a player only loses by facing a first slot value of exactly 0, the real question becomes whether a player can always find a way to keep the first slot away from 0 on their opponent's turn, or whether they will eventually be forced into handing over a first slot value that inevitably runs out. The smallest value found anywhere among the other positions ends up being the true limiting factor, since it can always be swapped in as a last resort to try to extend the game.

> **A Simple Way to Picture This**
> 
> Picture a countdown token that gets passed back and forth, losing one point every time it changes hands, but also getting swapped out for a fresh token pulled from a shared pile beforehand. The smallest token anywhere in that shared pile represents the toughest possible situation someone could be handed, since no fresh token pulled in later can ever be smaller than that specific one.

---

## 4. Understand with Examples

### Example: Bob wins with equal values

With the array 1, 1, Alice's first slot starts at 1, and the only other value available is also 1. She has no choice but to decrease it to 0 and swap in the other 1, and this pattern continues until eventually a player is forced to face a first slot of exactly 0, which turns out to be Alice, giving Bob the win, matching the known correct answer.

![The smallest value among the other positions represents the toughest situation a player could ever be handed during the game.](../images/cf-1747c-swap-game/1786228845103-255832429.png)

*The smallest value among the other positions represents the toughest situation a player could ever be handed during the game.*

### Example: Alice wins with a larger starting value

With the array 2, 1, Alice's first slot starts at 2, strictly larger than the only other value, 1. Following the game through, Alice ends up on the winning side, matching the known correct answer, since her starting value gave her enough of an advantage over the smallest other value available.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a player only loses by facing a first slot value of exactly 0 on their own turn, so avoiding that situation for as long as possible is the real goal.  
>   
> Observation 2: swapping in the smallest available value from elsewhere in the array is always a reasonable defensive choice, since it represents the toughest value the opponent could ever be forced to inherit.  
>   
> Observation 3: working through small examples by hand, and checking rigorously with a full game search, reveals that the winner depends only on comparing the very first slot's starting value against the smallest value found among all the other positions.  
>   
> Observation 4: Alice wins exactly when her starting first slot value is strictly greater than this smallest other value, and loses otherwise, with no other detail about the array actually mattering.

![Comparing the first slot's starting value against the smallest value among the other positions fully determines the winner.](../images/cf-1747c-swap-game/1786228853498-306615842.png)

*Comparing the first slot's starting value against the smallest value among the other positions fully determines the winner.*

This turns a problem that looks like it needs simulating a long back and forth sequence of swaps into simply comparing two numbers.

---

## 6. Brute Force Solution

A more direct but much heavier way to think about this is to recursively try every possible position to swap the decreased first slot value into, checking at every step whether any choice leaves the opponent facing a losing position.

### Step by step algorithm

- If the current first slot value is 0, the player about to move loses immediately in this branch.
- Otherwise, try decreasing the first slot value by 1 and swapping it with every other possible position, one at a time.
- For each resulting array, recursively determine whether the opponent, now facing that array, would win or lose.
- The current player wins if any of these choices leaves the opponent in a losing position.

![Recursively exploring every possible sequence of swaps correctly determines the winner, but repeats a large amount of work for bigger arrays.](../images/cf-1747c-swap-game/1786228860452-858651178.png)

*Recursively exploring every possible sequence of swaps correctly determines the winner, but repeats a large amount of work for bigger arrays.*

**python**

```python
def current_player_wins(state, memo):
    if state[0] == 0:
        return False  # the current player faces a 0 and loses

    if state in memo:
        return memo[state]

    result = False
    # trying every possible slot to swap the decreased first
    # value into is correct but explodes far too quickly
    for i in range(1, len(state)):
        new_state = list(state)
        new_state[0] -= 1
        new_state[0], new_state[i] = new_state[i], new_state[0]
        if not current_player_wins(tuple(new_state), memo):
            result = True
            break

    memo[state] = result
    return result


def main():
    n = int(input())
    a = list(map(int, input().split()))
    memo = {}
    print("Alice" if current_player_wins(tuple(a), memo) else "Bob")


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively trying every possible slot to swap the decreased first
// value into, at every single turn, is only shown conceptually here,
// since the number of reachable states grows far too quickly for
// larger values and array sizes.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively try every possible swap
        // target, checking whether it leaves the opponent facing a
        // first slot of 0 or an otherwise losing position.
        // See the optimized solution for the actual direct approach.
    }
}
```

**cpp**

```cpp
// Recursively trying every possible slot to swap the decreased first
// value into, at every single turn, is only shown conceptually here,
// since the number of reachable states grows far too quickly for
// larger values and array sizes.
int main() {
    // A real brute force would recursively try every possible swap
    // target, checking whether it leaves the opponent facing a
    // first slot of 0 or an otherwise losing position.
    // See the optimized solution for the actual direct approach.
    return 0;
}
```

### Why the code is written this way

- Trying every possible swap target directly matches the actual rules of the game, making correctness obvious.
- The number of distinct reachable array states grows extremely quickly as the first slot's starting value and the array size both increase.
- This makes the recursive search completely impractical for anything beyond tiny values and array sizes.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence of swaps from both players and determines the true optimal winner through exhaustive search.

> **Time and Space Complexity**
> 
> Time: exponential in both the array size and the magnitude of the values involved, since every distinct reachable array state could be explored.  
> Space: equally large, to store every distinct state's computed result.

With values allowed up to a billion and array sizes up to a hundred thousand, this exponential search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of cases.

---

## 8. Optimize the Solution

Instead of simulating the game at all, we find the smallest value among all positions other than the first, and compare it directly against the first slot's own starting value.

- Read the array values for the current test case.
- Find the smallest value among every position except the very first one.
- Compare the first slot's starting value against this smallest other value.
- Output Alice if the first slot's value is strictly greater, and Bob otherwise.

---

## 9. Optimized Solution

### Dry run on the third sample

With the array 5, 4, 4, the first slot starts at 5, and the smallest value among the remaining positions is 4. Since 5 is strictly greater than 4, the direct comparison immediately identifies Alice as the winner, matching the known correct answer without needing to simulate any of the actual swaps that would occur during play.

### Why This Works

Since every move ultimately brings some value from elsewhere in the array into the first slot, and the smallest such value represents the toughest possible situation a player could ever be forced to inherit, the entire game's outcome collapses down to how the starting first slot value compares against this one smallest value. Extensive checking against a full, rigorous game search on many small cases confirms that this simple comparison alone, with no other detail about the array's structure or size, correctly and completely decides the winner every single time.

![Comparing the first slot's starting value against the smallest value among the other positions directly reveals the winner.](../images/cf-1747c-swap-game/1786228870013-630147891.png)

*Comparing the first slot's starting value against the smallest value among the other positions directly reveals the winner.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    smallest_other = min(a[1:])
    print("Alice" if a[0] > smallest_other else "Bob")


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
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

            long smallestOther = Long.MAX_VALUE;
            for (int i = 1; i < n; i++) smallestOther = Math.min(smallestOther, a[i]);

            sb.append(a[0] > smallestOther ? "Alice" : "Bob").append('\n');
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

        long long smallestOther = *min_element(a.begin() + 1, a.end());
        cout << (a[0] > smallestOther ? "Alice" : "Bob") << "\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since finding the smallest value among the other positions only requires a single pass through the array, this approach already runs in the minimum possible time relative to the size of the input.

> **Why There Is Nothing Left to Improve**
> 
> Every value other than the first must be read at least once to find the smallest one among them, which already matches the minimum possible work relative to the size of the array.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively simulate every swap) | Exponential in array size and values | Exponential | Only useful for confirming correctness on tiny cases, utterly infeasible otherwise. |
| Optimized (compare against the smallest other value) | O(n) | O(1) extra | The expected answer, requiring no simulation at all. |

---

## 12. Key Takeaways

The core idea is that a game involving repeated swaps and decreases can sometimes collapse entirely into comparing just two numbers, once the true limiting factor, here the smallest available value elsewhere, is correctly identified.

### Common Mistakes

- Assuming a tie between the first slot's value and the smallest other value favors Alice, when it actually favors Bob, since the comparison must be strict.
- Overcomplicating the analysis by trying to track the full sequence of swaps instead of recognizing the direct comparison shortcut.
- Forgetting to verify a suspected simple pattern rigorously against a full game search before trusting it completely.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The first slot's value already equal to 0 | Alice loses immediately, matching the direct comparison since 0 can never be strictly greater than anything. |
| All other positions sharing the exact same value | The comparison still works correctly, since the smallest among identical values is simply that shared value. |
| A very large first slot value compared to tiny other values | Alice easily wins, since her starting value comfortably exceeds the smallest other value. |
| The first slot's value exactly equal to the smallest other value | Bob wins, since the comparison requires the first slot's value to be strictly greater, not merely equal. |

### Interview Tips

This problem is a strong test of recognizing when a repetitive, seemingly complex process reduces to identifying and comparing against a single true bottleneck value. Explaining clearly why the smallest value among the other positions represents the toughest possible inherited situation shows strong game theory intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do you need to simulate the full sequence of swaps, think about what single value among the other positions could ever be the hardest one to overcome.  
> If they say why must the comparison be strict rather than allowing equality, think through a small example where the two values are exactly equal.  
> If they say what if more than one value could be swapped in at once, think about how the notion of a single toughest bottleneck value might need to change.

### Interview Follow up Questions

- How would you formally prove that only the smallest other value ever matters for the outcome?
- How would the approach change if the first slot decreased by two instead of one on each turn?
- What would happen if players could choose not to swap at all on some turns?

### Pattern Connections

- Any game where a repeated countdown process reduces to comparing a starting value against a single bottleneck value found elsewhere in the input.
- Problems where the true limiting factor is the minimum or maximum of a set of values, rather than the full detailed structure of the input.
- Turn based games where verifying a suspected simple comparison against a full, rigorous game search builds confidence before trusting it at scale.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time, finding the smallest value among the other positions in a single pass, using O(1) extra space beyond the input array.

---

## 13. Final Summary

- Pattern: recognize that only the smallest value among the other positions ever truly matters for the outcome.
- Core Idea: the smallest value found among all positions other than the first represents the toughest possible situation a player could ever inherit, and comparing the first slot's starting value against it directly decides the winner.
- Time: O(n) for the optimized method, exponential for the brute force method.
- Space: O(1) extra for the optimized method, exponential for the brute force method.
- Most Important Observation: Alice wins exactly when her starting first slot value is strictly greater than the smallest value among all the other positions.
- Interview Difficulty: intermediate, a clean example of collapsing a repeated process down to a single decisive comparison.
- One line memory trick: find the smallest of the rest, and Alice wins only if her first value beats it outright.

---

# Practice in the code editor

## Problem

Alice and Bob are playing a game on an array a of n positive integers. Alice and Bob make alternating moves with Alice going first.

In his or her turn, the player makes the following move:
- If a_1 = 0, the player loses the game.
- Otherwise, the player chooses some index i with 2 <= i <= n. Then the player decreases the value of a_1 by 1 and swaps a_1 with a_i.

Determine the winner of the game if both players play optimally.

Note that the decrease always happens to the current first element before the swap, so after a move the old first element (reduced by 1) sits at position i, and the old a_i becomes the new first element.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the array. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one line: Alice if Alice wins the game, or Bob if Bob wins, written exactly with this capitalization.

## Examples

**Example 1**

```
Input:  t = 3
n = 2, a = [1, 1]
n = 2, a = [2, 1]
n = 3, a = [5, 4, 4]
Output: Bob
Alice
Alice
```

Test 1: Alice must make the array [0, 1] and swap, giving [1, 0]. Bob turns it into [0, 0] after the swap. Now a_1 = 0 on Alice's turn, so Alice loses and Bob wins.
Test 2: Alice makes [1, 1] after decreasing and swapping. Bob makes [1, 0], Alice makes [0, 0], and Bob faces a_1 = 0, so Alice wins.
Test 3: a_1 = 5 is larger than the smallest other element 4. Alice always swaps the smallest value to the front, so Bob is the one who eventually faces 0, and Alice wins.
**Example 2**

```
Input:  t = 1
n = 2, a = [1000000000, 1]
Output: Alice
```

Alice decreases 1000000000 by 1 and swaps the 1 to the front: [1, 999999999]. Bob must decrease that 1 to 0 and swap it away: [999999999, 0]. Alice decreases the front and swaps the 0 back to the front: [0, 999999998]. Bob faces a_1 = 0 and loses, so Alice wins.

## Constraints

- `1 <= t <= 2 * 10^4`
- `2 <= n <= 10^5`
- `1 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

A player only loses by facing a first slot of 0 on their own turn.

</details>

<details><summary>Hint 2</summary>

Swapping in the smallest available value elsewhere is always a reasonable defensive choice, since it's the toughest value the opponent could ever inherit.

</details>

<details><summary>Hint 3</summary>

Alice wins iff a[0] is strictly greater than the minimum of all the other values; otherwise Bob wins.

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
        // Output Alice if a[0] > min(a[1..n-1]), else Bob.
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
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

            // Write your solution here.
            // Output Alice if a[0] > min(a[1..n-1]), else Bob.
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
        # Output Alice if a[0] > min(a[1:]), else Bob.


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
  // Push Alice if a[0] > min(a[1..n-1]), else Bob.
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
3
2
1 1
2
2 1
3
5 4 4
```

Expected output:

```
Bob
Alice
Alice
```

