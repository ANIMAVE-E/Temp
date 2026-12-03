# Deleting Divisors

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: games, math, number-theory · Category: CF game Theory

> Determining the winner of a divisor subtraction game using a parity argument: odd numbers always lose, even numbers with an odd factor always win, and pure powers of 2 depend on their exponent's parity.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1537d-deleting-divisors  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1537d-deleting-divisors

## 1. Problem Statement

Alice and Bob start with a positive integer n and take alternating turns, with Alice moving first. On a turn, the current player must subtract from n one of its divisors that is neither 1 nor n itself, replacing n with this smaller value. Whoever cannot find such a divisor on their turn loses the game. We need to determine the winner when both players play optimally.

![Each turn subtracts a divisor of the current number, excluding 1 and the number itself, and whoever gets stuck loses.](../images/cf-1537d-deleting-divisors/1786228981294-901386956.png)

*Each turn subtracts a divisor of the current number, excluding 1 and the number itself, and whoever gets stuck loses.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the winner of a game where players alternately subtract a nontrivial divisor from a number, starting with Alice. |
| Input | First line has t. Each of the next t lines has one integer n. |
| Output | For each test case, print Alice or Bob, whoever wins with optimal play. |
| Constraints | 1 <= t <= 10^4, and 1 <= n <= 10^9. |
| Requirements | A valid move requires subtracting a divisor d of the current number with 1 less than d less than the current number. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Use a parity argument on divisors to collapse the game down to a simple check on n's structure. |
| Difficulty | Intermediate |
| Tags | Games, Math, Number Theory |
| Interview Focus | Recognizing that every divisor of an odd number is itself odd, which means an odd number always hands the opponent an even result, and that an even number with any odd factor can always be turned into an odd number in a single move. |

---

## 3. Understand the Problem

Every divisor of an odd number must itself be odd, since an even divisor could never evenly divide an odd number. This means that whenever the current number is odd, subtracting any valid divisor always produces an even result for the opponent to face next. On the other hand, if the current number is even and has some odd factor larger than 1, that odd factor is itself a valid divisor to subtract, and subtracting an odd number from an even number always produces an odd result, handing the opponent a number that is odd instead.

> **A Simple Way to Picture This**
> 
> Picture a light switch that starts in some position, where every subtraction move is secretly tagged as either an odd sized step or an even sized step, and only odd sized steps are ever available from an odd starting position. Handing your opponent an odd number is like handing them a puzzle piece missing its full toolkit, since every move they make from there is forced to be an odd step, sending the puzzle right back to an even shape for you.

---

## 4. Understand with Examples

### Example: an odd number loses outright

With n equal to 69, which factors as 3 times 23, every one of its divisors, 3 and 23, is odd. No matter which one Alice subtracts, the result is always even, handing Bob a number he can work with, and it can be shown that Bob wins this particular case, matching the known correct answer.

![An odd number's divisors are always odd, so subtracting one always produces an even number for the opponent.](../images/cf-1537d-deleting-divisors/1786228988510-154060895.png)

*An odd number's divisors are always odd, so subtracting one always produces an even number for the opponent.*

### Example: forcing an odd number onto the opponent

With n equal to 12, which has the odd factor 3, Alice can subtract exactly 3, leaving 9, an odd number, for Bob to face. Since Bob is now stuck with an odd number, whatever he subtracts will again be odd, handing an even number back to Alice, and this back and forth pattern ultimately favors Alice, matching the known correct answer.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every divisor of an odd number is itself odd, so a player facing an odd number is always forced to hand the opponent an even number next.  
>   
> Observation 2: if an even number has any odd factor other than 1, that factor is a valid move, and subtracting it always produces an odd number, which is a proven losing situation for whoever receives it.  
>   
> Observation 3: this means any even number that is not a pure power of 2 always has a winning move available, since it can always be turned directly into an odd number for the opponent.  
>   
> Observation 4: pure powers of 2 are the only remaining special case, since all of their divisors are themselves even, keeping every reachable number even forever, requiring a separate check based on how many times 2 divides the starting number.

![Odd numbers always lose, even numbers with an odd factor always win by handing over an odd number, leaving pure powers of 2 as the only special case.](../images/cf-1537d-deleting-divisors/1786228993184-876242146.png)

*Odd numbers always lose, even numbers with an odd factor always win by handing over an odd number, leaving pure powers of 2 as the only special case.*

This turns a problem that looks like it needs deep recursive analysis into a simple structural check on the starting number itself.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to recursively try subtracting every valid divisor at each step, checking whether any resulting number leaves the opponent in a losing position.

### Step by step algorithm

- For the current number, find every divisor other than 1 and the number itself.
- If no such divisor exists, the player about to move loses immediately.
- Otherwise, try subtracting each valid divisor, and recursively determine whether the resulting number is a losing position for the opponent.
- The current player wins if any of these choices leaves the opponent in a losing position.

![Recursively trying every valid divisor at each step correctly determines the winner, but the number of reachable values explodes for large starting numbers.](../images/cf-1537d-deleting-divisors/1786228996176-46728581.png)

*Recursively trying every valid divisor at each step correctly determines the winner, but the number of reachable values explodes for large starting numbers.*

**python**

```python
def divisors_excluding_ends(n):
    return [d for d in range(2, n) if n % d == 0]


def current_player_wins(n, memo):
    if n in memo:
        return memo[n]

    divs = divisors_excluding_ends(n)
    if not divs:
        memo[n] = False
        return False

    # trying every valid divisor to subtract is correct but explodes
    # far too quickly for large starting numbers
    result = False
    for d in divs:
        if not current_player_wins(n - d, memo):
            result = True
            break

    memo[n] = result
    return result


def main():
    n = int(input())
    memo = {}
    print("Alice" if current_player_wins(n, memo) else "Bob")


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively trying every valid divisor to subtract, at every single
// step, is only shown conceptually here, since the number of distinct
// reachable values explodes far too quickly for large starting numbers.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively try subtracting every
        // divisor other than 1 and n itself, checking whether any
        // choice leaves the opponent in a losing position.
        // See the optimized solution for the actual direct approach.
    }
}
```

**cpp**

```cpp
// Recursively trying every valid divisor to subtract, at every single
// step, is only shown conceptually here, since the number of distinct
// reachable values explodes far too quickly for large starting numbers.
int main() {
    // A real brute force would recursively try subtracting every
    // divisor other than 1 and n itself, checking whether any
    // choice leaves the opponent in a losing position.
    // See the optimized solution for the actual direct approach.
    return 0;
}
```

### Why the code is written this way

- Trying every valid divisor at each step directly matches the actual rules of the game, making correctness obvious.
- Finding all divisors of a number, and recursively exploring every one of them, becomes extremely expensive for large starting values.
- This makes the recursive search completely impractical for numbers anywhere close to the given upper bound.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence of valid moves and determines the true winner through exhaustive recursive search.

> **Time and Space Complexity**
> 
> Time: extremely large, since finding divisors and recursing through every reachable value compounds quickly for bigger starting numbers.  
> Space: proportional to the number of distinct reachable values, which can also grow very large.

With n allowed up to a billion, this recursive search is far too slow to ever complete within a reasonable time limit.

---

## 8. Optimize the Solution

Instead of simulating the game at all, we use the parity argument directly: check whether n is odd, then whether it is a pure power of 2, and finally check the parity of that power's exponent.

- If n is odd, Bob wins immediately, since Alice is forced to hand him an even number no matter what she subtracts.
- If n is even, check whether it is a pure power of 2 by testing if it has exactly one bit set in its binary representation.
- If n is even but not a pure power of 2, Alice wins, since she can always subtract an odd factor to hand Bob a losing odd number directly.
- If n is a pure power of 2, determine its exponent and check whether that exponent is even or odd to decide the winner.

---

## 9. Optimized Solution

### Dry run on the third sample

With n equal to 12, which is even but not a pure power of 2, since it factors as 4 times 3, Alice wins immediately by the structural rule, without needing any further calculation, matching the known correct answer for this case.

### Why This Works

Since every divisor of an odd number is odd, an odd number always forces the next number to be even, and since any even number with an odd factor can always be turned directly into an odd number in a single move, such even numbers always have a winning move available for whoever faces them. Pure powers of 2 are the only numbers that can never produce an odd result this way, since all of their divisors are themselves even, so their winner must be determined separately, and checking their exponent's parity captures exactly this special sub-game correctly.

![Checking whether n is odd, then whether it is a pure power of 2, and finally the parity of its exponent, directly determines the winner.](../images/cf-1537d-deleting-divisors/1786229002085-715201436.png)

*Checking whether n is odd, then whether it is a pure power of 2, and finally the parity of its exponent, directly determines the winner.*

### Code walkthrough

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())

        if n % 2 == 1:
            print("Bob")
            continue

        if n & (n - 1) == 0:
            # n is a pure power of 2; the winner depends on
            # whether its exponent is even or odd
            exponent = n.bit_length() - 1
            print("Alice" if exponent % 2 == 0 else "Bob")
        else:
            print("Alice")


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.Scanner sc = new java.util.Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            long n = sc.nextLong();

            if (n % 2 == 1) {
                sb.append("Bob\n");
                continue;
            }

            if ((n & (n - 1)) == 0) {
                int exponent = 63 - Long.numberOfLeadingZeros(n);
                sb.append(exponent % 2 == 0 ? "Alice" : "Bob").append('\n');
            } else {
                sb.append("Alice\n");
            }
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
        long long n;
        cin >> n;

        if (n % 2 == 1) {
            cout << "Bob\n";
            continue;
        }

        if ((n & (n - 1)) == 0) {
            int exponent = __builtin_ctzll(n);
            cout << (exponent % 2 == 0 ? "Alice" : "Bob") << "\n";
        } else {
            cout << "Alice\n";
        }
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since checking whether a number is odd, whether it is a pure power of 2, and finding its exponent are all constant time operations using basic bitwise checks, this approach already runs in the minimum possible time relative to a single test case.

> **Why There Is Nothing Left to Improve**
> 
> Every check involved, testing parity, testing for a pure power of 2, and finding the exponent, can be done in constant time using simple bitwise operations, which already matches the minimum possible work needed.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively try every divisor) | Extremely large for bigger n | Extremely large for bigger n | Only useful for confirming correctness on tiny starting numbers, infeasible otherwise. |
| Optimized (parity and power of 2 check) | O(1) per test case | O(1) extra | The expected answer, requiring only a few constant time checks. |

---

## 12. Key Takeaways

The core idea is that a simple parity argument about divisors can completely determine a seemingly complex recursive game, reducing it down to checking a number's basic structural properties instead.

### Common Mistakes

- Forgetting that pure powers of 2 form a genuinely separate special case, since they can never be turned into an odd number by any single move.
- Mixing up which exponent parity favors Alice versus Bob for the pure power of 2 case.
- Assuming all even numbers behave the same way, without checking whether they actually have an odd factor available to exploit.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equal to 1 | No valid divisor exists at all, so Alice cannot move and loses immediately. |
| n equal to a prime number | Since a prime has no divisor strictly between 1 and itself, Alice cannot move and loses immediately. |
| n equal to a pure power of 2 with an even exponent | Alice wins, following the special sub-game rule for pure powers of 2. |
| n equal to a pure power of 2 with an odd exponent | Bob wins, following the same special sub-game rule. |

### Interview Tips

This problem is an excellent test of using a simple number theory observation, here that odd numbers only ever have odd divisors, to collapse an entire recursive game into a constant time structural check. Explaining clearly why handing over an odd number is always a strong strategic choice, and why pure powers of 2 need their own separate reasoning, shows strong number theory intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says why does an odd number always lose for whoever faces it, think about what parity every one of its divisors must always have.  
> If they say why can pure powers of 2 never reach an odd number, think about what parity every divisor of a power of 2 must always have as well.  
> If they say what if the game instead added a divisor rather than subtracting one, think about whether the same parity argument would still apply cleanly.

### Interview Follow up Questions

- How would you formally prove that an odd number is always a losing position for whoever faces it?
- How would the approach change if players could subtract any divisor, including 1 and n themselves?
- What would happen if the game were played with three players taking turns in a fixed rotation instead of two?

### Pattern Connections

- Any game where a simple parity or structural property of the current state directly determines the winner without needing full simulation.
- Number theory driven game analysis where the divisor structure of a number, rather than its magnitude, decides the outcome.
- Problems where a general rule covers most cases, but a specific structural exception, like a pure power of 2 here, needs its own separate reasoning.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time per test case, using simple parity and bitwise checks, with O(1) extra space.

---

## 13. Final Summary

- Pattern: use a parity argument on divisors to collapse the game down to a simple check on n's structure.
- Core Idea: odd numbers always lose since all their divisors are odd, even numbers with an odd factor always win by handing over an odd number, and pure powers of 2 are decided separately by their exponent's parity.
- Time: O(1) per test case for the optimized method, extremely large for the brute force method.
- Space: O(1) extra for the optimized method, extremely large for the brute force method.
- Most Important Observation: a number's divisor parity structure, not its magnitude, is what actually determines the winner of this game.
- Interview Difficulty: intermediate, a clean example of a number theory parity argument replacing full game simulation.
- One line memory trick: odd loses, even with an odd factor wins, and pure powers of 2 depend on their exponent's parity.

---

# Practice in the code editor

## Problem

Alice and Bob are playing a game.

They start with a positive integer n and take alternating turns doing operations on it. On each turn a player can subtract from n one of its divisors that isn't 1 or n. The player who cannot make a move on his or her turn loses. Alice always moves first.

Note that the divisor is taken from the current value of n on each turn, and after the subtraction the new value becomes the current n.

For example, a prime number has no divisor other than 1 and itself, so the player facing a prime (or facing 1) cannot move and loses.

Find out who will win the game if both players play optimally.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one integer n.

Output format: For each test case print, on its own line, Alice if Alice wins, or Bob if Bob wins.

## Examples

**Example 1**

```
Input:  t = 4, n = 1, 4, 12, 69
Output: Bob
Alice
Alice
Bob
```

n = 1: Alice cannot move, so Bob wins. n = 4: Alice subtracts 2, leaving 2, a prime, so Bob cannot move and Alice wins. n = 12: Alice subtracts 3 to get 9, Bob must subtract 3 to get 6, Alice subtracts 3 to get 3, and Bob cannot move, so Alice wins. n = 69: Bob wins with optimal play.
**Example 2**

```
Input:  t = 1, n = 8
Output: Bob
```

Alice can subtract 2 (leaving 6) or 4 (leaving 4). From 6 Bob subtracts 3 and leaves the prime 3; from 4 Bob subtracts 2 and leaves the prime 2. Either way Alice cannot move, so Bob wins.
**Example 3**

```
Input:  t = 1, n = 16
Output: Alice
```

Alice subtracts 8, leaving 8. As the previous example shows, the player who faces 8 loses with optimal play, so Bob loses and Alice wins.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Every divisor of an odd number is odd, so an odd number always hands the opponent an even number -- odd numbers always lose for whoever faces them.

</details>

<details><summary>Hint 2</summary>

An even number with any odd factor > 1 can subtract that factor to hand the opponent an odd (losing) number directly -- such numbers always win.

</details>

<details><summary>Hint 3</summary>

Pure powers of 2 are the only even numbers that can never reach an odd result; for n=2^k, Alice wins iff k is even.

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
        long long n;
        cin >> n;

        // Write your solution here.
        // Odd -> Bob. Even, not a power of 2 -> Alice. Power of 2 (n=2^k) -> Alice iff k even.
    }
    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.Scanner sc = new java.util.Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            long n = sc.nextLong();

            // Write your solution here.
            // Odd -> Bob. Even, not a power of 2 -> Alice. Power of 2 (n=2^k) -> Alice iff k even.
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

        # Write your solution here.
        # Odd -> Bob. Even, not a power of 2 -> Alice. Power of 2 (n=2^k) -> Alice iff k even.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
const output = [];
for (let i = 1; i <= t; i++) {
  const n = parseInt(lines[i]);

  // Write your solution here.
  // Odd -> Bob. Even, not a power of 2 -> Alice. Power of 2 (n=2^k) -> Alice iff k even.
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
4
1
4
12
69
```

Expected output:

```
Bob
Alice
Alice
Bob
```

