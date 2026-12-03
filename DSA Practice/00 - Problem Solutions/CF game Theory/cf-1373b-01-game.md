# 01 Game

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: Game Theory, Math, Greedy · Category: CF game Theory

> Decide if Alice wins a game of repeatedly deleting an adjacent unequal pair from a binary string.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1373b-01-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1373b-01-game

## 1. Problem Statement

Alice and Bob play with a binary string s made of 0s and 1s. Alice moves first. On a turn, a player must pick two different adjacent characters, one 0 and one 1 next to each other, and delete both of them. A player who cannot find such a pair loses. We need to decide whether Alice can win.

![Players repeatedly remove an adjacent 0 and 1 pair from the string](../images/cf-1373b-01-game/1786229164065-401356791.png)

*Players repeatedly remove an adjacent 0 and 1 pair from the string*

| Field | Detail |
|---|---|
| Problem Summary | Decide if Alice wins a game of repeatedly deleting an adjacent unequal pair from a binary string. |
| Input | An integer t for the number of test cases, then t binary strings. |
| Output | For each string, print DA if Alice wins or NET if Bob wins. |
| Constraints | The string length is at most 100 and there are at most 1000 test cases, so even a simulation would be fast, but a direct formula is simpler. |
| Requirements | Both players must play optimally. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Game theory with a counting invariant |
| Difficulty | Beginner |
| Tags | Game Theory, Math, Greedy |
| Interview Focus | Realizing the total number of possible moves does not depend on the order of play |

---

## 3. Understand the Problem

Every move removes exactly one 0 and exactly one 1 from the string, since the two deleted characters must be different. So the total number of moves that can ever be made in the whole game is bounded by the smaller of the count of 0s and the count of 1s.

It turns out that no matter what order the players pick pairs in, the game always allows exactly that many moves in total, so the game length is fixed in advance and only its parity decides the winner.

> **A Simple Way to Picture This**
> 
> Imagine you have a bag of red and blue marbles lined up in a row, and each turn you must remove one adjacent red and blue pair. No matter which pair you choose first, you will always end up removing exactly as many pairs as the smaller color count allows, since you run out of the rarer color eventually.

![The smaller of the two character counts caps the total number of moves](../images/cf-1373b-01-game/1786229166103-600403768.png)

*The smaller of the two character counts caps the total number of moves*

---

## 4. Understand with Examples

### Example 1: s = 01

There is exactly one pair to remove. Alice removes it, the string becomes empty, and Bob has nothing left to delete. Alice wins, so the answer is DA.

![A single move clears the string and Bob is stuck](../images/cf-1373b-01-game/1786229168148-82204614.png)

*A single move clears the string and Bob is stuck*

### Example 2: s = 0011

There are two zeros and two ones, so at most two moves are possible. Alice deletes the middle 01 pair, leaving 01. Bob deletes that pair, leaving an empty string. Now it is Alice's turn and she has nothing to delete, so Bob wins and the answer is NET.

![Two total moves are available, so Bob makes the last one](../images/cf-1373b-01-game/1786229170153-22239719.png)

*Two total moves are available, so Bob makes the last one*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Every move removes exactly one 0 and one 1, so the total number of moves across the whole game is at most the smaller of the count of 0s and count of 1s.  
>   
> Observation 2: That upper bound is always achievable, since as long as both a 0 and a 1 remain in the string, some adjacent 0 and 1 pair must exist somewhere in it.  
>   
> Observation 3: This means the game always lasts exactly min(count of 0s, count of 1s) moves, regardless of the order the players choose.  
>   
> Observation 4: Since Alice moves first, she makes the last move exactly when that total is odd, and loses when it is even.

![Counting zeros and ones and checking whether the smaller count is odd](../images/cf-1373b-01-game/1786229171992-836163704.png)

*Counting zeros and ones and checking whether the smaller count is odd*

This means the whole problem reduces to counting characters and checking one parity, no simulation of the string is needed.

---

## 6. Brute Force Solution

Before trusting the shortcut, we can simulate the game directly on the string, trying every legal adjacent deletion at each step.

### Step by step algorithm

- Write a recursive function taking the current string and whose turn it is.
- Scan the string for every position where two adjacent characters differ.
- If no such position exists, the current player loses.
- Otherwise try deleting each such pair, forming a shorter string, and recurse with the other player to move.
- The current player wins if any of those recursive results is a win for them.
- Call the function with the starting string and Alice to move, then report DA or NET.

![Trying every possible adjacent deletion at each step](../images/cf-1373b-01-game/1786229174197-503663170.png)

*Trying every possible adjacent deletion at each step*

**python**

```python
import sys
from functools import lru_cache

def solve(s):
    @lru_cache(maxsize=None)
    def alice_wins(cur):
        moves = [i for i in range(len(cur) - 1) if cur[i] != cur[i + 1]]
        if not moves:
            return False
        for i in moves:
            nxt = cur[:i] + cur[i + 2:]
            if not alice_wins(nxt):
                return True
        return False
    return "DA" if alice_wins(s) else "NET"

def main():
    data = sys.stdin.read().split()
    t = int(data[0])
    out = [solve(data[i + 1]) for i in range(t)]
    print("\n".join(out))

if __name__ == "__main__":
    main()

```

**java**

```java
import java.util.*;

public class Main {
    static HashMap<String, Boolean> memo = new HashMap<>();

    static boolean aliceWins(String cur) {
        if (memo.containsKey(cur)) return memo.get(cur);
        boolean result = false;
        for (int i = 0; i + 1 < cur.length(); i++) {
            if (cur.charAt(i) != cur.charAt(i + 1)) {
                String nxt = cur.substring(0, i) + cur.substring(i + 2);
                if (!aliceWins(nxt)) { result = true; break; }
            }
        }
        memo.put(cur, result);
        return result;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            String s = sc.next();
            memo.clear();
            sb.append(aliceWins(s) ? "DA" : "NET").append("\n");
        }
        System.out.print(sb);
    }
}

```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

map<string, bool> memo;

bool aliceWins(const string& cur) {
    auto it = memo.find(cur);
    if (it != memo.end()) return it->second;
    bool result = false;
    for (int i = 0; i + 1 < (int)cur.size(); i++) {
        if (cur[i] != cur[i + 1]) {
            string nxt = cur.substr(0, i) + cur.substr(i + 2);
            if (!aliceWins(nxt)) { result = true; break; }
        }
    }
    memo[cur] = result;
    return result;
}

int main() {
    int t;
    cin >> t;
    while (t--) {
        string s;
        cin >> s;
        memo.clear();
        cout << (aliceWins(s) ? "DA" : "NET") << "\n";
    }
}

```

### Why the code is written this way

- The recursion tries every legal deletion, matching the rules exactly.
- Memoizing on the current string avoids repeated work when the same shorter string is reached through different move orders.
- This works for the given limits since the string length is at most 100, but it explores far more states than necessary.

---

## 7. Analyze the Brute Force

The number of distinct strings reachable during the search can be large, since deletions can happen at many different positions in many different orders.

> **Time and Space Complexity**
> 
> Time is roughly O(n^2) distinct substrings in the worst case with memoization, each needing O(n) work to scan for pairs, so it is noticeably slower than necessary for a 100 character string repeated up to 1000 times.

It is correct and fast enough for these limits, but it hides the real structure of the problem, which turns out to be much simpler.

---

## 8. Optimize the Solution

The key insight is that the order of deletions never changes how many total moves are possible. Every move consumes exactly one 0 and one 1, so the game always lasts exactly min(count of 0s, count of 1s) moves in total, and that number alone decides who runs out of moves first.

- Count the number of 0s and the number of 1s in the string.
- Take the smaller of the two counts, call it m.
- If m is odd, Alice makes the last move, so print DA.
- If m is even, Bob makes the last move, so print NET.

---

## 9. Optimized Solution

### Dry run for the optimized approach

For s = 0011, there are two 0s and two 1s, so m = 2, which is even, and we print NET, matching the earlier simulation. For s = 01, m = 1, which is odd, so we print DA.

### Why This Works

The brute force search always agrees with this rule because no matter which pair is removed first, the game can always continue until exactly m pairs are gone, since a 0 and a 1 remaining in the string always guarantees some adjacent unequal pair exists. The order of moves was never actually relevant to the final outcome.

![Counting characters and checking one parity](../images/cf-1373b-01-game/1786229176273-42813014.png)

*Counting characters and checking one parity*

### Code walkthrough

**python**

```python
import sys

def solve(s):
    zeros = s.count("0")
    ones = len(s) - zeros
    m = min(zeros, ones)
    return "DA" if m % 2 == 1 else "NET"

def main():
    data = sys.stdin.read().split()
    t = int(data[0])
    out = [solve(data[i + 1]) for i in range(t)]
    print("\n".join(out))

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
            String s = sc.next();
            int zeros = 0;
            for (char c : s.toCharArray()) if (c == '0') zeros++;
            int ones = s.length() - zeros;
            int m = Math.min(zeros, ones);
            sb.append(m % 2 == 1 ? "DA" : "NET").append("\n");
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
        string s;
        cin >> s;
        int zeros = count(s.begin(), s.end(), '0');
        int ones = (int)s.size() - zeros;
        int m = min(zeros, ones);
        cout << (m % 2 == 1 ? "DA" : "NET") << "\n";
    }
}

```

---

## 10. Further Optimization (If Possible)

There is nothing left to optimize. Counting characters once and checking a single parity is already the simplest possible solution.

> **Nothing Left to Optimize**
> 
> A linear scan to count characters followed by one comparison cannot be beaten for this problem, this is already the final form.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force move simulation | O(n^2) or worse with memoization over substrings | O(n^2) for storing visited strings | Good for building intuition, not for submission |
| Optimized counting rule | O(n) per test case | O(1) | This is the answer to give in an interview |

---

## 12. Key Takeaways

This problem shows a common game theory pattern: instead of tracking exact positions, count how many total moves are guaranteed to be possible, and let parity decide the winner.

### Common Mistakes

- Assuming the order of deletions matters, when in fact the total number of moves is fixed no matter what order is chosen.
- Forgetting that each move always removes exactly one 0 and one 1, never two of the same character.
- Simulating the whole string when a simple count would do.

### Edge Cases

| Edge Case | What Happens |
|---|---|
| String is all 0s or all 1s | min count is 0, which is even, so Bob wins by default |
| String has length 1 | No adjacent pair exists, Alice cannot move, Bob wins |
| Equal counts of 0s and 1s with an odd total pair count | Alice wins since she makes the last move |

### Interview Tips

Lead with the observation that every move removes one of each character. That single fact is the entire solution once stated clearly.

> **If The Interviewer Says This, Think This**
> 
> If they ask you to prove the game always reaches exactly min(zeros, ones) moves, think about why a 0 and a 1 both present in a string must always have some adjacent unequal pair somewhere between them.

### Interview Follow up Questions

- How would you prove that an adjacent 0 and 1 pair always exists whenever both characters are present in the string?
- What changes if three different characters were allowed instead of just two?
- How would the answer change if players could delete any two characters, not just adjacent unequal ones?

### Pattern Connections

- Nim-style games where a single invariant, here the smaller character count, decides the winner.
- Parity arguments used across many turn based games.
- Greedy counting arguments that avoid simulating the whole process.

> **Complexity Summary**
> 
> Brute force simulation over substrings is correct but noticeably slower and more complex. The optimized counting rule runs in linear time just to read the string and constant extra space.

---

## 13. Final Summary

- Pattern: game theory decided by a move count invariant
- Core Idea: the game always lasts exactly min(count of 0s, count of 1s) moves regardless of order
- Time: O(n) per test case
- Space: O(1)
- Most Important Observation: every move consumes exactly one 0 and one 1, so total moves cannot depend on the order chosen
- Interview Difficulty: Easy
- Memory trick: odd minimum count means Alice, DA, wins

---

# Practice in the code editor

## Problem

Alice and Bob are playing a game. Initially they have a binary string s consisting only of the characters 0 and 1.

Alice and Bob move alternately: Alice makes the first move, Bob makes the second, Alice the third, and so on. During each move the current player must choose two different adjacent characters of s (one 0 and one 1 standing next to each other) and delete both of them. The remaining parts of the string are glued together.

For example, if s = 1011001 then the possible moves are: delete s_1 and s_2 giving 11001, delete s_2 and s_3 giving 11001, delete s_4 and s_5 giving 10101, or delete s_6 and s_7 giving 10110.

If a player cannot make any move, that player loses. Both players play optimally. Determine whether Alice can win.

Notes:
- Every move removes exactly one 0 and one 1, and a move is possible as long as both characters are still present, so the total number of moves is fixed.

Input format:
The first line contains an integer t, the number of test cases. Each of the next t lines contains a binary string s.

Output format:
For each test case print DA (yes in Russian) if Alice wins and NET (no in Russian) otherwise, each on its own line.

## Examples

**Example 1**

```
Input:  s = ["01", "1111", "0011"]
Output: DA
NET
NET
```

Case 1: Alice deletes 01 and Bob has no move, so DA. Case 2: there are no adjacent different characters, Alice cannot move, so NET. Case 3: Alice must delete the middle 01, leaving 01, and Bob deletes it, so Alice loses: NET.
**Example 2**

```
Input:  s = ["0001"]
Output: DA
```

There is one 1, so exactly one move is made in total. Alice makes it and Bob is left without a move, so DA.
**Example 3**

```
Input:  s = ["000111"]
Output: DA
```

There are three 0s and three 1s, so exactly three moves are made. Alice makes the first and the third move and wins: DA.

## Constraints

- `1 <= t <= 1000`
- `1 <= |s| <= 100`
- `s consists only of the characters 0 and 1`

## Hints

<details><summary>Hint 1</summary>

Every move removes exactly one 0 and exactly one 1 from the string.

</details>

<details><summary>Hint 2</summary>

The total number of moves possible in the whole game is always the smaller of the count of 0s and the count of 1s.

</details>

<details><summary>Hint 3</summary>

Whoever makes the last move wins, so check whether that total count is odd or even.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // For each string s, print "DA" if Alice wins or "NET" if Bob wins.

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

        // Write your solution here.
        // For each string s, print "DA" if Alice wins or "NET" if Bob wins.
    }
}

```

**python**

```python
def main():
    t = int(input())

    # Write your solution here.
    # For each string s, print "DA" if Alice wins or "NET" if Bob wins.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(data[0]);

// Write your solution here.
// For each string s, print "DA" if Alice wins or "NET" if Bob wins.

```

## Sample test cases

**Test 1**

Input:

```
3
01
1111
0011
```

Expected output:

```
DA
NET
NET
```

