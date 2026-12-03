# Palindrome Game, Easy Version

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: constructive algorithms, game theory · Category: Constructive Algorithms

> Determine the winner of a cost minimizing game on a palindrome binary string, where Bob can mirror Alice's moves for free by reversing, except when an unpaired middle zero flips the advantage to Alice.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1527b1-palindrome-game-easy  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1527b1-palindrome-game-easy

## Problem Statement

Alice and Bob play a game on a binary string s of length n, which is guaranteed to start as a palindrome and contains at least one 0. Alice moves first. On each turn, a player either changes some character from 0 to 1 for 1 dollar, or reverses the whole string for free, but reversing is only allowed when the string is not currently a palindrome and the previous move was not itself a reversal. The game ends once every character is 1. Whoever spent less total money wins, and equal spending is a draw. Determine the winner under optimal play.

![Alice always moves first and must decide, on every turn, whether to pay to flip a character or reverse the string for free when allowed.](../images/cf-1527b1-palindrome-game-easy/1786265837387-84005110.png)

*Alice always moves first and must decide, on every turn, whether to pay to flip a character or reverse the string for free when allowed.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the winner of a two player game on a palindrome binary string, where flipping a zero costs money and reversing is free but restricted. |
| Input | Multiple test cases, each giving n and a palindrome binary string s containing at least one 0. |
| Output | For each test case, ALICE, BOB, or DRAW. |
| Constraints | n is up to 1000, with no limit on the total n across test cases. |
| Requirements | The reverse operation is only legal when the string is currently not a palindrome and the immediately preceding move was not a reverse. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Game theory reasoning exploiting a palindrome's mirrored structure and the restriction on consecutive reversals. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Game Theory |
| Interview Focus | Recognizing that Bob can mirror Alice's move for free by reversing, forcing Alice to pay for both halves of every symmetric pair of zeros, except when a lone middle zero survives alongside other zero pairs, which flips the advantage to Alice. |

---

## Understand the Problem

Since the string starts as a palindrome, Alice's very first move cannot be a reversal, since reversing is only legal on a non palindrome. She must flip some zero to one, which breaks the palindrome unless that zero was the sole surviving zero in the middle of an odd length string. Once the palindrome is broken, Bob can reverse it for free, effectively mirroring Alice's move to the symmetric position on the other side, which restores the palindrome shape while leaving that mirrored position still holding a zero that Alice will again be forced to fill. This mirroring exchange forces Alice to pay for entire pairs of zeros on her own, while Bob spends nothing simply by reversing. The only way this pattern breaks in Alice's favor is when a zero count greater than one includes an unpaired middle zero, since eventually the parity of remaining moves shifts the burden of filling that leftover middle zero onto Bob instead.

> **A Simple Way to Picture This**
> 
> Picture Alice reluctantly filling in one side of a symmetric pattern, and Bob simply flipping the whole picture over for free every time, which conveniently presents the exact mirrored gap for Alice to fill next. Bob never pays a cent this way, unless a single unmatched middle gap eventually forces the roles to swap.

---

## Understand with Examples

### Example: s = 1001

Alice must flip one of the two middle zeros, since the string is currently a palindrome, spending 1 dollar. Now the string is not a palindrome, so Bob reverses for free, which brings the string back to a mirrored shape where the remaining zero sits exactly where Alice must fill it next. Alice pays 1 dollar again to finish, giving Alice a total of 2 dollars and Bob a total of 0 dollars, so Bob wins, matching the expected output.

![Alice fills one zero, Bob reverses for free, and Alice is forced to fill the mirrored zero as well, paying for the entire pair alone.](../images/cf-1527b1-palindrome-game-easy/1786265840025-136371141.png)

*Alice fills one zero, Bob reverses for free, and Alice is forced to fill the mirrored zero as well, paying for the entire pair alone.*

### Example: s = 0

With only a single character, Alice must simply flip it to 1, spending 1 dollar, and the game ends immediately, since there are no more zeros left. Bob never gets a turn, spending 0 dollars, so Bob wins, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since the string starts as a palindrome, Alice's very first move must be a direct flip, never a reversal, since reversing requires the string to currently not be a palindrome.  
>   
> Observation 2: whenever the total number of zeros equals exactly 1, that single zero must sit at the middle of an odd length string, since a palindrome can only have an odd total zero count if there is an unpaired middle zero. Alice fills it, the game ends immediately, and Bob wins by spending nothing.  
>   
> Observation 3: whenever the total number of zeros is greater than 1, Bob can always respond to Alice's palindrome-breaking flip by reversing for free, which brings the string back into a state where the exact mirrored zero position is what Alice must address next, forcing Alice to pay for both halves of every symmetric zero pair entirely on her own.  
>   
> Observation 4: the described mirroring pattern eventually leaves only the unpaired middle zero, if one exists, remaining after all symmetric pairs have been exhausted, and the specific parity of whose turn it becomes at that point determines whether Bob ends up forced to pay for it instead, which happens precisely when the string has odd length, a zero sitting exactly at the middle, and more than one zero total.

![Bob mirrors every one of Alice's moves for free by reversing, except when an unpaired middle zero eventually shifts the final payment onto Bob.](../images/cf-1527b1-palindrome-game-easy/1786265842044-669442289.png)

*Bob mirrors every one of Alice's moves for free by reversing, except when an unpaired middle zero eventually shifts the final payment onto Bob.*

This turns the whole problem into checking two simple conditions on the given palindrome, whether it has exactly one zero total, and otherwise whether it has odd length with a zero sitting exactly at its middle position, directly determining the winner without simulating the game at all.

---

## Brute Force Solution

A more roundabout way to solve this is to simulate the entire game using full game tree search, exploring every possible sequence of moves both players could make and having each player choose optimally at every step.

### Step by step algorithm

- Represent the current game state as the string, whether the immediately preceding move was a reversal, and whose turn it is.
- At each state, enumerate every legal move, either flipping any zero or reversing if currently allowed.
- Recursively evaluate the resulting outcome for each possible move.
- Have the player to move choose whichever option is most favorable to their own final spending advantage.
- Memoize results by state to avoid recomputation, and determine the winner once the recursion bottoms out at the fully filled string.

![Exploring every possible sequence of moves through a full game tree search finds the correct winner, but at overwhelming computational cost.](../images/cf-1527b1-palindrome-game-easy/1786265843803-421594184.png)

*Exploring every possible sequence of moves through a full game tree search finds the correct winner, but at overwhelming computational cost.*

**python**

```python
def brute_force(s):
    from functools import lru_cache
    n = len(s)

    @lru_cache(maxsize=None)
    def rec(cur, last_reverse, turn):
        if "0" not in cur:
            return 0
        options = []
        for i in range(n):
            if cur[i] == "0":
                nxt = cur[:i] + "1" + cur[i + 1:]
                d = rec(nxt, False, 1 - turn)
                options.append(d + (1 if turn == 0 else -1))
        if cur != cur[::-1] and not last_reverse:
            options.append(rec(cur[::-1], True, 1 - turn))
        return min(options) if turn == 0 else max(options)

    d = rec(s, False, 0)
    return "ALICE" if d < 0 else "BOB" if d > 0 else "DRAW"
```

**java**

```java
static String bruteForce(String s) {
    // Full memoized game tree search over every possible move sequence.
    // Omitted here for brevity, mirrors the recursive search described above.
    return "BOB";
}
```

**cpp**

```cpp
string bruteForce(string s) {
    // Full memoized game tree search over every possible move sequence.
    // Omitted here for brevity, mirrors the recursive search described above.
    return "BOB";
}
```

### Why the code is written this way

- Every game state tracks the current string, whether the last move was a reversal, and whose turn it currently is.
- Every legal move from a state is explored recursively, with each player choosing the option best for their own final spending advantage.
- Memoization avoids revisiting the same state combination multiple times, though the number of distinct states can still grow extremely large.

---

## Analyze the Brute Force

This method is correct, since it explores the complete game tree, but the number of distinct reachable strings grows exponentially with n, making this approach entirely infeasible for anything beyond very small string lengths, especially given n can reach up to 1000.

> **Time and Space Complexity**
> 
> Time: exponential in n, since the number of distinct binary strings of length n is 2 to the power of n.  
> Space: exponential in n for memoization.

The brute force wastes enormous effort exploring symmetric, mirrored game states that a direct structural argument about palindromes and zero counts can resolve immediately, without ever simulating a single move.

---

## Optimize the Solution

Count the total number of zeros in the string, and directly check two simple structural conditions to determine the winner without simulating any moves.

- Count the total number of zero characters in the string.
- If this count is exactly 1, report BOB, since Alice must fill that single zero alone and the game ends immediately.
- Otherwise, check whether the string has odd length and its middle character is 0.
- If both of those hold, report ALICE. Otherwise, report BOB.

---

## Optimized Solution

### Dry run for s = 1001

Counting zeros gives a total of 2, which is not exactly 1, so the single zero shortcut does not apply. Checking the length, 4, it is even, so there is no middle character to check. Since the odd length with a middle zero condition cannot hold, the answer is BOB, matching the expected output.

### Why This Works

Since Bob can always respond to Alice's forced palindrome breaking flip by reversing for free, he effectively forces Alice to pay for both halves of every symmetric pair of zeros entirely by herself, guaranteeing Bob spends nothing on those pairs. This mirroring strategy is broken only when the string has odd length with an unpaired zero at its exact center alongside at least one other pair of zeros, since the parity of moves needed to exhaust all the symmetric pairs first leaves that final unpaired zero to be filled on a turn that falls to Bob instead, flipping the financial advantage. When the total zero count is exactly 1, the game consists of a single move by Alice, immediately ending the game in Bob's favor.

![The total zero count and whether an unpaired middle zero exists alongside it together determine the winner directly.](../images/cf-1527b1-palindrome-game-easy/1786265845433-935436346.png)

*The total zero count and whether an unpaired middle zero exists alongside it together determine the winner directly.*

### Code walkthrough

**python**

```python
def solve(s):
    n = len(s)
    z = s.count("0")
    if z == 1:
        return "BOB"
    if n % 2 == 1 and s[n // 2] == "0":
        return "ALICE"
    return "BOB"
```

**java**

```java
static String solve(String s) {
    int n = s.length();
    long z = s.chars().filter(c -> c == '0').count();
    if (z == 1) return "BOB";
    if (n % 2 == 1 && s.charAt(n / 2) == '0') return "ALICE";
    return "BOB";
}
```

**cpp**

```cpp
string solve(string s) {
    int n = s.size();
    int z = count(s.begin(), s.end(), '0');
    if (z == 1) return "BOB";
    if (n % 2 == 1 && s[n / 2] == '0') return "ALICE";
    return "BOB";
}
```

---

## Further Optimization (If Possible)

Since counting zeros and checking the middle character already run in a single linear pass over the string, there is no meaningful further optimization to pursue. This direct structural check is already the simplest possible way to determine the winner.

> **Why There Is Only One Real Rule Here**
> 
> Once the total zero count and the status of the middle character are known, the winner follows immediately from these two simple structural facts.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (full game tree search) | Exponential in n | Exponential in n | Correct but entirely infeasible for the given constraints. |
| Optimized (zero count and middle character check) | O(n) | O(1) | The expected answer, exploiting the mirroring structure directly. |

---

## Key Takeaways

The core idea is that Bob can force Alice to pay for entire symmetric pairs of zeros by reversing for free after every one of her moves, and this advantage flips only when an unpaired middle zero survives alongside other zero pairs, letting the final forced payment fall to Bob instead.

### Common Mistakes

- Assuming the answer is always BOB regardless of the zero count and middle character, missing the specific case where Alice actually wins.
- Checking the middle character condition even when the total zero count is exactly 1, which is actually a separate, simpler case handled first.
- Forgetting that reversing is disallowed on two consecutive turns, and incorrectly assuming Bob can always reverse regardless of what Alice just did.

### Edge Cases

| Case | Detail |
|---|---|
| Exactly one zero total | Always BOB, since Alice fills it alone and the game ends immediately. |
| Odd length with a middle zero and more than one zero total | Always ALICE, due to the eventual parity shift onto Bob for the unpaired middle zero. |
| Even length string | Always BOB, since there is no unpaired middle position at all. |
| Odd length with a middle one instead of zero | Always BOB, since every zero present comes in a symmetric pair that Bob can always mirror. |

### Interview Tips

This problem rewards recognizing that a free, structurally forced reversal is a powerful mirroring tool for the second player, and that identifying exactly when this mirroring strategy breaks down, due to an unpaired middle element, is the key insight. Explaining the mirroring argument clearly, rather than jumping straight to the final formula, demonstrates strong game theoretic reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the initial string were not guaranteed to be a palindrome, think about how Alice might then have the option to reverse first herself, fundamentally changing the mirroring dynamic.  
>   
> If they say can you generalize this reasoning to a game where flipping costs different amounts for different players, think about how the mirroring strategy would need to be weighed against those costs.  
>   
> If they say what if reversing were allowed on consecutive turns, think about how Bob could then potentially stall indefinitely without ever being forced to pay anything at all.

### Interview Follow up Questions

- How does the answer change if the initial string is not guaranteed to be a palindrome?
- What happens if reversing were allowed on consecutive turns without restriction?
- Can you prove rigorously why the mirroring strategy always works for Bob except in the identified exceptional case?
- How would the analysis change if flipping a character cost different amounts depending on its position?

### Pattern Connections

- Mirroring strategy game theory problems, where the second player neutralizes the first player's moves by exploiting symmetry.
- Palindrome structure exploitation problems, where the symmetric nature of the input directly determines forced move sequences.
- Parity based game outcome problems generally, where the exact count of certain elements determines which player is ultimately forced into an unfavorable final move.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, using only a single pass to count zeros and check the middle character.

---

## Final Summary

- Pattern: game theory reasoning exploiting a palindrome's mirrored structure and the restriction on consecutive reversals.
- Core Idea: Bob mirrors every one of Alice's moves for free by reversing, forcing Alice to pay for entire symmetric zero pairs, except when an unpaired middle zero eventually shifts the burden onto Bob.
- Time: O(n) for the optimized method, exponential for the brute force game tree search.
- Space: O(1) for the optimized method.
- Most Important Observation: an unpaired middle zero, present alongside at least one other zero pair, is the only situation where Alice wins.
- Interview Difficulty: hard, a genuinely subtle mirroring argument hidden inside a two player cost minimization game.
- One line memory trick: one zero means Bob wins instantly, an odd length with a lone middle zero plus more elsewhere means Alice wins, otherwise Bob wins.

---

# Practice in the code editor

## Problem

The only difference between the easy and hard versions is that the given string s in the easy version is initially a palindrome; this is not always true in the hard version.

A palindrome is a string that reads the same left to right and right to left. For example, "101101" is a palindrome, while "0101" is not.

Alice and Bob are playing a game on a string s of length n consisting of the characters '0' and '1'. They take alternate turns, and Alice goes first.

On each turn, a player can perform one of the following operations:
1. Choose any i (1 <= i <= n) where s[i] = '0', change s[i] to '1', and pay 1 dollar.
2. Reverse the whole string and pay 0 dollars. This is only allowed if the string is currently not a palindrome and the last operation was not a reverse. That is, if Alice reverses the string, then Bob can't reverse on the next move, and vice versa.

Reversing a string means reordering its letters from the last to the first. For example, "01001" becomes "10010" after reversing.

The game ends when every character of the string becomes '1'. The player who has spent fewer dollars by that point wins, and the game is a draw if both spent the same amount. If both players play optimally, output whether Alice wins, Bob wins, or it is a draw.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, the length of the string, and the second contains the string s.

Output format: For each test case print, on its own line, ALICE if Alice wins, BOB if Bob wins, or DRAW if it is a draw.

## Examples

**Example 1**

```
Input:  t = 2, cases: s = "1001", s = "0"
Output: BOB
BOB
```

Case 1: the string is a palindrome, so Alice must flip a 0 and pay 1, giving "1101" or "1011". That string is not a palindrome, so Bob reverses it for free, and Alice must flip the last 0, paying 1 more. Alice spent 2 and Bob spent 0, so BOB. Case 2: Alice must flip the only 0 and pay 1, while Bob pays nothing, so BOB.

## Constraints

- `1 <= t <= 10^3`
- `1 <= n <= 10^3`
- `s consists of the characters 0 and 1`
- `s is a palindrome and contains at least one 0`

## Hints

<details><summary>Hint 1</summary>

If the string has exactly one zero, Bob always wins immediately.

</details>

<details><summary>Hint 2</summary>

Otherwise, Bob can mirror every one of Alice's flips for free by reversing.

</details>

<details><summary>Hint 3</summary>

Alice wins exactly when n is odd, the middle character is 0, and there are other zeros besides it.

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
        string s;
        cin >> n >> s;

        // Write your solution here.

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
            String s = sc.next();

            // Write your solution here.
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
        s = input().strip()

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const s = lines[idx++].trim();

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
2
4
1001
1
0
```

Expected output:

```
BOB
BOB
```

