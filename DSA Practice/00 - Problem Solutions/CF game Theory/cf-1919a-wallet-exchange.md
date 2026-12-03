# Wallet Exchange

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: games, math · Category: CF game Theory

> Determining the winner of a wallet swap and coin removal game by recognizing that the combined coin total always decreases by exactly one each turn, making the outcome depend only on the parity of a plus b.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1919a-wallet-exchange  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1919a-wallet-exchange

## 1. Problem Statement

Alice has a coins and Bob has b coins, and they take turns playing a game, with Alice always moving first. On each turn, the current player first chooses whether to swap wallets with their opponent or keep their own, and then must remove exactly one coin from whichever wallet they currently hold, which requires that wallet to have at least one coin in it. Whoever cannot make a valid move on their turn loses the game. We need to determine the winner when both players play optimally.

![Each turn involves an optional wallet swap followed by removing exactly one coin, and the player who runs out of options loses.](../images/cf-1919a-wallet-exchange/1786229193521-426319126.png)

*Each turn involves an optional wallet swap followed by removing exactly one coin, and the player who runs out of options loses.*

| Field | Detail |
|---|---|
| Problem Summary | Given a and b coins for Alice and Bob, determine who wins a turn based swap and remove coin game when both play optimally. |
| Input | First line has t, the number of test cases. Each of the next t lines has two integers a and b. |
| Output | For each test case, print Alice or Bob, whoever wins. |
| Constraints | 1 <= t <= 1000, and 1 <= a, b <= 10^9. |
| Requirements | Alice always moves first, and the player unable to remove a coin from either wallet loses. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Notice an invariant that makes the total number of moves fixed regardless of any choices made. |
| Difficulty | Beginner |
| Tags | Games, Math |
| Interview Focus | Recognizing that swapping wallets never changes the combined coin total, so the total always decreases by exactly one every single turn no matter what either player decides. |

---

## 3. Understand the Problem

Swapping wallets only changes which specific wallet a player is currently holding, it never changes the combined total number of coins between the two wallets. Removing one coin from whichever wallet is currently held then always decreases this combined total by exactly one, regardless of whether a swap happened first. This means the combined total of a plus b decreases by exactly one on every single turn, no matter what choices either player makes, which turns this into a game whose total length is already fixed from the very start.

> **A Simple Way to Picture This**
> 
> Picture two buckets of water that players are allowed to swap positions with each other, but every turn someone must pour out exactly one cup from whichever bucket ends up in front of them. Swapping the buckets around never changes how much water is left between the two of them combined, so no matter how the swapping goes, the combined water level always drops by exactly one cup every single turn, all the way down to nothing.

---

## 4. Understand with Examples

### Example: a equals 1, b equals 1

With a combined total of 2 coins, the total reaches zero after exactly 2 turns. Alice takes the first turn, Bob takes the second, and by the third turn both wallets are empty, meaning Alice, whose turn it now is, cannot move and loses, making Bob the winner, exactly matching the known correct answer.

![Swapping never changes the combined total, and removing a coin always lowers it by exactly one, every single turn.](../images/cf-1919a-wallet-exchange/1786229196239-483145539.png)

*Swapping never changes the combined total, and removing a coin always lowers it by exactly one, every single turn.*

### Example: a equals 1, b equals 4

With a combined total of 5 coins, the total reaches zero after exactly 5 turns, alternating Alice, Bob, Alice, Bob, Alice. By the sixth turn, it would be Bob's turn again, and since both wallets are now empty, Bob cannot move and loses, making Alice the winner, exactly matching the known correct answer.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: swapping wallets never changes the combined coin total between the two players.  
>   
> Observation 2: removing one coin from whichever wallet is currently held always decreases this combined total by exactly one, regardless of any swap decision.  
>   
> Observation 3: as long as the combined total is positive, the current player can always find some valid move, since at least one of the two wallets must still have a coin in it.  
>   
> Observation 4: this means the game always lasts for exactly a plus b turns before the combined total reaches zero, and whichever player's turn comes immediately after that is the one who loses, which depends only on whether a plus b is even or odd.

![Since the total always drops by exactly one every turn, the game's total length is fixed from the very start, determining the winner by parity alone.](../images/cf-1919a-wallet-exchange/1786229198316-590015264.png)

*Since the total always drops by exactly one every turn, the game's total length is fixed from the very start, determining the winner by parity alone.*

This turns a problem that looks like it needs deep strategic analysis into simply checking whether a single sum is even or odd.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to recursively simulate every possible sequence of swap and no swap decisions, checking at each point whether the current player has some path to eventually winning.

### Step by step algorithm

- For the current wallet amounts and whose turn it is, check whether the current player has any valid move available at all.
- If no valid move exists, the current player loses immediately in this branch.
- Otherwise, recursively explore every combination of swap and no swap decisions, checking if any of them eventually leads to a win for the current player.
- Memoize previously computed states to avoid recomputing the same situation multiple times.

![Recursively exploring every combination of swap decisions eventually determines the winner, but the number of reachable states grows far too quickly.](../images/cf-1919a-wallet-exchange/1786229200210-939624112.png)

*Recursively exploring every combination of swap decisions eventually determines the winner, but the number of reachable states grows far too quickly.*

**python**

```python
import sys
sys.setrecursionlimit(10000)


def alice_wins(a, b, alice_turn, memo):
    # a state is only reachable for reasonably small coin counts,
    # since every branch explores both the swap and no swap choice
    if (a, b, alice_turn) in memo:
        return memo[(a, b, alice_turn)]

    if alice_turn:
        current, other = a, b
    else:
        current, other = b, a

    # trying both possible decisions, swap or keep, at every turn
    options = []
    if current > 0:
        options.append((a - 1, b) if alice_turn else (a, b - 1))
    if other > 0:
        options.append((a, b - 1) if alice_turn else (a - 1, b))

    if not options:
        result = not alice_turn  # current player cannot move, so they lose
    else:
        result = any(
            not alice_wins(na, nb, not alice_turn, memo) if alice_turn
            else alice_wins(na, nb, not alice_turn, memo)
            for na, nb in options
        )

    memo[(a, b, alice_turn)] = result
    return result


def main():
    t = int(input())
    for _ in range(t):
        a, b = map(int, input().split())
        memo = {}
        print("Alice" if alice_wins(a, b, True, memo) else "Bob")


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively exploring both the swap and no swap decision at every
// single turn is only shown conceptually here, since the number of
// reachable states grows far too quickly for realistic coin counts.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively simulate every possible
        // sequence of swap and no swap decisions, checking who is
        // eventually left unable to move.
        // See the optimized solution for the actual direct approach.
    }
}
```

**cpp**

```cpp
// Recursively exploring both the swap and no swap decision at every
// single turn is only shown conceptually here, since the number of
// reachable states grows far too quickly for realistic coin counts.
int main() {
    // A real brute force would recursively simulate every possible
    // sequence of swap and no swap decisions, checking who is
    // eventually left unable to move.
    // See the optimized solution for the actual direct approach.
    return 0;
}
```

### Why the code is written this way

- Recursively exploring every decision directly matches how the game is actually played, making correctness obvious.
- The number of distinct reachable wallet amount combinations grows directly with the size of a and b, which can be as large as a billion each.
- This makes the recursive search completely impractical for anything beyond tiny coin counts.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence of decisions and determines whether the current player has a winning strategy.

> **Time and Space Complexity**
> 
> Time: O(a times b) in the worst case, since every distinct combination of remaining coins could be visited.  
> Space: O(a times b), to store the memoized results for every visited state.

With a and b both allowed up to a billion, this approach is far too slow and memory intensive to ever complete within reasonable limits.

---

## 8. Optimize the Solution

Instead of simulating the game at all, we simply add a and b together and check whether the result is even or odd, since this single check alone determines the winner.

- Read the values of a and b for the current test case.
- Compute their sum, a plus b.
- Check whether this sum is odd or even.
- Output Alice if the sum is odd, and Bob if the sum is even.

---

## 9. Optimized Solution

### Dry run on a sample

With a equal to 5 and b equal to 3, their sum is 8, which is even, so the correct output is Bob, matching the known correct answer for this exact case. With a equal to 4 and b equal to 5, their sum is 9, which is odd, so the correct output is Alice, also matching the known correct answer.

### Why This Works

Since the combined coin total always decreases by exactly one on every single turn regardless of any swap decisions made, the game is guaranteed to last for exactly a plus b turns before the total reaches zero, at which point whoever's turn comes next simply cannot move. Since Alice always takes the odd numbered turns and Bob always takes the even numbered turns, whether the losing turn falls to Alice or Bob depends entirely on whether a plus b is even or odd, with no other factor mattering at all.

![Since the game's length is fixed by the total coin count, checking whether that total is even or odd directly determines the winner.](../images/cf-1919a-wallet-exchange/1786229201779-588161966.png)

*Since the game's length is fixed by the total coin count, checking whether that total is even or odd directly determines the winner.*

### Code walkthrough

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        a, b = map(int, input().split())
        print("Alice" if (a + b) % 2 == 1 else "Bob")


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
            long a = sc.nextLong(), b = sc.nextLong();
            sb.append((a + b) % 2 == 1 ? "Alice" : "Bob").append('\n');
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
        long long a, b;
        cin >> a >> b;
        cout << ((a + b) % 2 == 1 ? "Alice" : "Bob") << "\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since determining the winner for each test case now only requires computing one sum and checking its parity, this approach already runs in the minimum possible time relative to the number of test cases given.

> **Why There Is Nothing Left to Improve**
> 
> Every test case now only requires a single addition and a parity check, which already matches the minimum possible work relative to the number of test cases given.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively simulate every decision) | O(a times b) | O(a times b) | Only useful for confirming correctness on tiny coin counts, utterly infeasible otherwise. |
| Optimized (check parity of a plus b) | O(1) per test case | O(1) extra | The expected answer, requiring no simulation at all. |

---

## 12. Key Takeaways

The core idea is that recognizing an invariant, here that the combined coin total always drops by exactly one every turn regardless of any choice made, can completely remove the need to simulate a game at all.

### Common Mistakes

- Trying to simulate or reason about specific swap strategies, when the outcome does not actually depend on strategy at all.
- Mixing up which player takes the odd numbered turns versus the even numbered turns.
- Forgetting that the game always lasts exactly a plus b turns, and mistakenly trying to compute some other quantity instead.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| a and b both equal to 1 | Their sum is 2, even, so Bob wins. |
| A very large a and a very large b | The parity check still works instantly, regardless of how large the individual values are. |
| a and b with different parities individually | Only their combined sum's parity matters, not the parity of a and b separately. |
| The smallest possible values, a and b both equal to 1 | Handled correctly by the same simple parity check as any other case. |

### Interview Tips

This problem is an excellent test of recognizing when a game's outcome does not actually depend on strategy at all, because some quantity behaves identically regardless of every player's choices. Explaining clearly why swapping cannot change the combined total, and why this pins down the exact number of turns in advance, shows strong invariant based reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says does the swapping decision actually matter, think about what happens to the combined total of both wallets after any swap.  
> If they say why is the total number of turns fixed in advance, think about what happens to that combined total after every single turn, regardless of any choice made.  
> If they say what if three coins could be removed per turn instead of one, think about how the total would decrease and how the parity based reasoning would need to change.

### Interview Follow up Questions

- How would you formally prove that the swap decision never affects the eventual winner?
- How would the approach change if a fixed number of coins other than one had to be removed each turn?
- What would happen if players could choose to remove more than one coin, up to some maximum, on their turn?

### Pattern Connections

- Any game theory problem where a hidden invariant, unaffected by any player's choices, completely determines the outcome.
- Turn based games where the total number of moves is fixed in advance, reducing the winner determination to simple parity.
- Problems where recognizing that a specific choice does not actually matter dramatically simplifies the whole solution.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time per test case, computing one sum and checking its parity, using O(1) extra space per test case.

---

## 13. Final Summary

- Pattern: notice an invariant that makes the total number of moves fixed regardless of any choices made.
- Core Idea: swapping never changes the combined coin total, so the total always drops by exactly one every turn, fixing the game's length at a plus b turns and determining the winner by parity alone.
- Time: O(1) per test case for the optimized method, O(a times b) for the brute force method.
- Space: O(1) extra for the optimized method, O(a times b) for the brute force method.
- Most Important Observation: a hidden invariant unaffected by any player's choices can completely determine a game's outcome without any need for real strategy analysis.
- Interview Difficulty: beginner, a clean example of invariant based reasoning replacing game simulation entirely.
- One line memory trick: swapping never changes the total, so just check if a plus b is odd or even.

---

# Practice in the code editor

## Problem

Alice and Bob are bored, so they play a game with their wallets. Alice has a coins in her wallet and Bob has b coins in his wallet.

The players take turns, Alice moves first. On a turn the current player does the following two steps in order:
- First, they choose whether to exchange wallets with the opponent or to keep their current wallet.
- Then they must remove exactly 1 coin from the wallet they hold now. The wallet must contain at least 1 coin for this to be possible.

A player who cannot make a valid move on their turn loses. Both players play optimally. Determine the winner.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains two integers a and b, the number of coins in Alice's and Bob's wallets.

Output format: For each test case print one line containing Alice if Alice wins and Bob if Bob wins, written exactly like that.

## Examples

**Example 1**

```
Input:  t = 3
(a, b) = (1, 1)
(a, b) = (1, 4)
(a, b) = (5, 3)
Output: Bob
Alice
Bob
```

For (1, 1): whatever Alice does, after her move one wallet is empty and the other has 1 coin. Bob makes sure he holds the coin and removes it, and then both wallets are empty, so Alice cannot move and loses. The other two answers are Alice and Bob.
**Example 2**

```
Input:  t = 1
(a, b) = (1, 2)
Output: Alice
```

Alice keeps her wallet and removes her only coin, giving (0, 2). Bob removes one coin, giving (0, 1). Alice swaps wallets and removes the last coin, so both wallets are empty on Bob's turn and Bob loses.

## Constraints

- `1 <= t <= 1000`
- `1 <= a, b <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Swapping wallets never changes the combined total a+b; removing 1 coin always decreases that total by exactly 1, every turn.

</details>

<details><summary>Hint 2</summary>

As long as the total is positive, the current player always has a valid move (pick whichever wallet is nonzero).

</details>

<details><summary>Hint 3</summary>

The game lasts exactly a+b turns; Alice takes the odd turns, Bob the even ones, so Alice wins iff a+b is odd.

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
        long long a, b;
        cin >> a >> b;

        // Write your solution here.
        // Output Alice if a+b is odd, Bob if even.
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
            long a = sc.nextLong(), b = sc.nextLong();

            // Write your solution here.
            // Output Alice if a+b is odd, Bob if even.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        a, b = map(int, input().split())

        # Write your solution here.
        # Output Alice if a+b is odd, Bob if even.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
const output = [];
for (let i = 1; i <= t; i++) {
  const [a, b] = lines[i].split(' ').map(Number);

  // Write your solution here.
  // Push Alice if a+b is odd, Bob if even.
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
3
1 1
1 4
5 3
```

Expected output:

```
Bob
Alice
Bob
```

