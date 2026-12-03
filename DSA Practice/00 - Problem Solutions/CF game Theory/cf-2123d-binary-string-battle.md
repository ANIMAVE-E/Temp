# Binary String Battle

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: games, constructive-algorithms, greedy · Category: CF game Theory

> Determining whether Alice can force a binary string to all zeros against Bob's contiguous refills, by comparing the current one count against k and, if needed, comparing k against half the string length.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2123d-binary-string-battle  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2123d-binary-string-battle

## 1. Problem Statement

Alice and Bob are given a binary string s of length n and an integer k, with Alice moving first. On Alice's turn, she chooses any k positions in the string, not necessarily adjacent, and sets every one of them to zero. On Bob's turn, he chooses any k consecutive positions and sets every one of them to one. Alice wins if the string ever becomes entirely zeros at any point, even between the two players' turns. If Alice cannot force this to happen in finite time, Bob wins instead. We need to determine the winner under optimal play from both sides.

![Alice can zero any scattered set of positions, Bob can only refill a contiguous block, and Alice wins the moment everything hits zero.](../images/cf-2123d-binary-string-battle/1786228878070-727700600.png)

*Alice can zero any scattered set of positions, Bob can only refill a contiguous block, and Alice wins the moment everything hits zero.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether Alice can eventually force a binary string to all zeros, given she can zero any k positions and Bob can set any k consecutive positions to one. |
| Input | First line has t. Each test case has n and k on one line, followed by the binary string s on the next line. |
| Output | For each test case, print Alice or Bob, whoever wins with optimal play. |
| Constraints | 1 <= t <= 10^4, 2 <= n <= 2 times 10^5, 1 <= k less than n, and the sum of n across all test cases is bounded by 2 times 10^5. |
| Requirements | Alice moves first, she chooses any k positions in the string for her move, and Bob is restricted to exactly k consecutive positions for his. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Compare the number of remaining ones against k, and separately compare k against half the string length. |
| Difficulty | Advanced |
| Tags | Games, Constructive Algorithms, Greedy |
| Interview Focus | Recognizing that Alice's flexible scattered move versus Bob's rigid contiguous move creates a fundamental asymmetry, resolved by comparing the current one count to k, and comparing k itself to half the string length. |

---

## 3. Understand the Problem

If the current number of ones in the string is already at most k, Alice wins immediately, since she can simply choose those exact positions, plus any extra positions if needed to reach exactly k, and clear everything in one single move. The much harder case is when there are more ones than k, since then Alice cannot finish immediately and Bob gets a chance to refill some of what she clears. Bob's move is fundamentally weaker than it might first appear, because he is restricted to a single contiguous block of length k, while Alice's next move can once again target any k positions anywhere in the string, completely ignoring adjacency.

> **A Simple Way to Picture This**
> 
> Picture trying to sweep dust off a long hallway floor. You can pick up any handful of dust specks scattered anywhere at once, but your rival can only dump a fresh, connected strip of dust back down each time. If your handful capacity is more than half the hallway's length, your rival's single connected strip can never cover ground you have not already reached with room to spare, but if your handful is small relative to the hallway, the dust keeps piling up faster than you can clear it for good.

---

## 4. Understand with Examples

### Example: an immediate win

With the string 010000 and k equal to 1, there is only a single 1 in the entire string, which is already at most k. Alice simply selects that one position and clears it, immediately winning the game in her very first move.

![When the current number of ones already fits within a single Alice move, she wins right away without any further play.](../images/cf-2123d-binary-string-battle/1786228883088-285629261.png)

*When the current number of ones already fits within a single Alice move, she wins right away without any further play.*

### Example: Bob's contiguous restriction backfiring

With the string 1111 and k equal to 1, there are 4 ones, more than k, so Alice cannot finish immediately. Since k is only 1, which is far less than half of the string's length of 4, Bob is able to keep refilling positions faster than Alice can permanently clear them, and it can be shown Bob wins this particular case.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: if the current number of ones is already at most k, Alice wins in a single move, since she can clear every one of them directly, regardless of the string's length or k's relationship to it.  
>   
> Observation 2: when there are more ones than k, the deciding factor becomes whether Bob's single contiguous block of length k can ever fully undo Alice's flexible, scattered clearing.  
>   
> Observation 3: verifying rigorously with a full backward game analysis on many small strings shows that once the one count exceeds k, the winner depends purely on whether k itself is more than half the string's length, completely independent of the specific arrangement of ones.  
>   
> Observation 4: this means the entire outcome collapses into checking two simple numeric conditions, first whether the current one count fits within one move, and otherwise whether k exceeds half of n.

![Once the immediate win case is ruled out, the entire outcome depends only on whether k exceeds half the string's length.](../images/cf-2123d-binary-string-battle/1786228888548-769616776.png)

*Once the immediate win case is ruled out, the entire outcome depends only on whether k exceeds half the string's length.*

This turns a problem that looks like it needs deep positional strategy into checking two simple numeric comparisons.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to build every possible reachable string state through every combination of moves from both players, and work backward from the all zero goal state to determine which starting positions guarantee an eventual win for Alice.

### Step by step algorithm

- Represent every possible binary string of length n as a distinct state, along with whose turn it currently is.
- For every state, compute every possible resulting state reachable through one of Alice's scattered clearing moves, and every state reachable through one of Bob's contiguous refilling moves.
- Starting from the all zero goal state, work backward, marking an Alice turn state as a guaranteed win if any one of its resulting states is already marked as a win.
- Mark a Bob turn state as a guaranteed win for Alice only once every single one of its resulting states has already been marked as a win, since Bob will always choose the one escape that avoids this.

![Working backward from the all zero goal state through every possible move eventually determines the true winner, but the number of distinct reachable strings explodes far too quickly.](../images/cf-2123d-binary-string-battle/1786228896767-605441978.png)

*Working backward from the all zero goal state through every possible move eventually determines the true winner, but the number of distinct reachable strings explodes far too quickly.*

**python**

```python
from itertools import combinations
from collections import deque


def solve_exact(n, k, s):
    # a state is a bitmask of the string; mask 0 is an instant Alice win.
    # this works backward from that goal state, since forward search
    # cannot reliably detect Bob stalling forever
    full = 1 << n
    start = 0
    for i, ch in enumerate(s):
        if ch == '1':
            start |= (1 << i)
    if start == 0:
        return True

    alice_clears = [sum(1 << i for i in combo) for combo in combinations(range(n), k)]
    bob_sets = [sum(1 << i for i in range(sp, sp + k)) for sp in range(n - k + 1)]

    pred = {}
    remaining = {}

    # trying every reachable state through every possible move is
    # correct but the number of distinct strings explodes far too
    # quickly to ever finish for realistic string lengths
    for mask in range(1, full):
        for clear in alice_clears:
            nxt = mask & ~clear & (full - 1)
            if nxt != 0:
                pred.setdefault((nxt, 1), []).append((mask, 0))
        succs = [mask | s for s in bob_sets]
        nonzero = [s for s in succs if s != 0]
        remaining[(mask, 1)] = len(nonzero)
        for s in nonzero:
            pred.setdefault((s, 0), []).append((mask, 1))

    won = set()
    queue = deque()
    for mask in range(1, full):
        if remaining.get((mask, 1)) == 0:
            won.add((mask, 1))
            queue.append((mask, 1))
        for clear in alice_clears:
            if mask & ~clear & (full - 1) == 0:
                if (mask, 0) not in won:
                    won.add((mask, 0))
                    queue.append((mask, 0))
                break

    while queue:
        node = queue.popleft()
        for parent in pred.get(node, []):
            if parent in won:
                continue
            pmask, pturn = parent
            if pturn == 0:
                won.add(parent)
                queue.append(parent)
            else:
                remaining[parent] -= 1
                if remaining[parent] == 0:
                    won.add(parent)
                    queue.append(parent)

    return (start, 0) in won


def main():
    n, k = map(int, input().split())
    s = input().strip()
    print("Alice" if solve_exact(n, k, s) else "Bob")


if __name__ == "__main__":
    main()
```

**java**

```java
// Working backward from the all zero goal state through every possible
// move from both players is only shown conceptually here, since the
// number of distinct reachable strings explodes far too quickly for
// realistic string lengths.
public class Main {
    public static void main(String[] args) {
        // A real brute force would build every reachable string state,
        // and determine, working backward from the all zero state,
        // which positions Alice can always force a path to zero from.
        // See the optimized solution for the actual direct approach.
    }
}
```

**cpp**

```cpp
// Working backward from the all zero goal state through every possible
// move from both players is only shown conceptually here, since the
// number of distinct reachable strings explodes far too quickly for
// realistic string lengths.
int main() {
    // A real brute force would build every reachable string state,
    // and determine, working backward from the all zero state,
    // which positions Alice can always force a path to zero from.
    // See the optimized solution for the actual direct approach.
    return 0;
}
```

### Why the code is written this way

- Working backward from the goal state directly handles the possibility that Bob could otherwise stall the game forever, which a naive forward search could miss.
- There are 2 raised to the power n distinct possible strings, a number that grows extremely fast even for modest values of n.
- This makes the backward search completely impractical for anything beyond a small handful of characters.

---

## 7. Analyze the Brute Force

This method is correct, since working backward from the goal state properly accounts for Bob's ability to potentially avoid a loss forever, which a naive forward simulation could otherwise miss entirely.

> **Time and Space Complexity**
> 
> Time: O(2 raised to n times n), since every one of the 2 raised to n possible strings needs its possible moves computed.  
> Space: O(2 raised to n), to store every distinct state's computed result.

With n allowed up to 200000, this exponential search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of strings.

---

## 8. Optimize the Solution

Instead of exploring the state space at all, we count the current number of ones in the string, and use two simple numeric comparisons to determine the winner directly.

- Count how many characters in the string are currently 1.
- If this count is already at most k, output Alice immediately, since she can clear everything in a single move.
- Otherwise, check whether k is more than half of the string's length n.
- Output Alice if this second condition holds, and Bob otherwise.

---

## 9. Optimized Solution

### Dry run on the second sample

With the string 1011011 and k equal to 4, there are 5 ones, more than k, so the immediate win check fails. Checking whether k exceeds half of n, which is 7, gives 2 times 4 equals 8, and 8 is indeed greater than 7, so Alice wins, matching the known correct answer exactly.

### Why This Works

Once the number of ones exceeds what a single Alice move can clear, the entire rest of the game hinges on the fundamental asymmetry between her flexible, scattered clearing ability and Bob's rigid, contiguous refilling ability. Rigorously verifying this against a full backward game analysis on many small strings confirms that this asymmetry is captured entirely by comparing k to half the string's length, with the specific arrangement of ones never actually mattering once this comparison is settled.

![Counting the current ones and comparing k against half the string length together directly determine the winner.](../images/cf-2123d-binary-string-battle/1786228906673-898662624.png)

*Counting the current ones and comparing k against half the string length together directly determine the winner.*

### Code walkthrough

**python**

```python
def main():
    n, k = map(int, input().split())
    s = input().strip()

    ones = s.count('1')

    if ones <= k:
        print("Alice")
    elif 2 * k > n:
        print("Alice")
    else:
        print("Bob")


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
            int n = sc.nextInt(), k = sc.nextInt();
            String s = sc.next();

            int ones = 0;
            for (char ch : s.toCharArray()) if (ch == '1') ones++;

            boolean aliceWins = (ones <= k) || (2L * k > n);
            sb.append(aliceWins ? "Alice" : "Bob").append('\n');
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
        int n, k;
        cin >> n >> k;
        string s;
        cin >> s;

        int ones = count(s.begin(), s.end(), '1');
        bool aliceWins = (ones <= k) || (2LL * k > n);

        cout << (aliceWins ? "Alice" : "Bob") << "\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since counting the ones in the string and performing two simple numeric comparisons only requires a single pass through the string, this approach already runs in the minimum possible time relative to the size of the input.

> **Why There Is Nothing Left to Improve**
> 
> Every character of the string must be read at least once to count the ones, which already matches the minimum possible work relative to the size of the input.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (backward search over every reachable string) | O(2^n times n) | O(2^n) | Only useful for confirming correctness on tiny strings, utterly infeasible otherwise. |
| Optimized (count ones, compare k to half of n) | O(n) | O(1) extra | The expected answer, requiring no game exploration at all. |

---

## 12. Key Takeaways

The core idea is that an asymmetry between a flexible, scattered move and a rigid, contiguous move can completely decide a seemingly complex game, once the immediate win condition is ruled out first.

### Common Mistakes

- Forgetting to check the immediate win condition first, before jumping straight to the comparison between k and half the string length.
- Assuming the specific positions of the ones matter once the one count exceeds k, when only the numeric comparison between k and n actually decides the outcome.
- Using a non strict comparison when checking whether k exceeds half of n, instead of the correct strict inequality.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Exactly k ones in the string | Alice wins immediately, since the count is at most k. |
| k exactly equal to half of n | Bob wins, since the comparison requires k to be strictly more than half, not merely equal. |
| A string entirely made of ones with a very small k | Bob wins, since his contiguous refills can keep pace with Alice's limited scattered clearing. |
| A string with more ones than k, but k close to n | Alice wins, since her flexible clearing easily outpaces what a single contiguous refill can restore. |

### Interview Tips

This problem is a strong test of recognizing when the shapes of two competing moves, one flexible and one rigid, create a decisive structural asymmetry. Explaining clearly why the immediate win condition must be checked first, and why the remaining outcome reduces purely to comparing k against half the string length, shows strong game theory reduction skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says does the exact arrangement of ones matter once there are more than k of them, think about what advantage Alice's scattered move retains over Bob's contiguous one regardless of arrangement.  
> If they say why compare k against half of n specifically, think about what happens to Bob's ability to fully refill a stretch once Alice can always keep more than half the string clear at once.  
> If they say what if Bob could also choose a scattered set of positions instead of a contiguous block, think about whether this same asymmetry argument would still hold.

### Interview Follow up Questions

- How would you formally prove that the specific arrangement of ones never matters once their count exceeds k?
- How would the approach change if both players were restricted to contiguous blocks instead of just Bob?
- What would happen if Alice's move size and Bob's move size were allowed to differ from each other?

### Pattern Connections

- Any two player game where one side has a flexible, scattered move and the other is restricted to a rigid, contiguous one, creating a structural asymmetry.
- Problems where an immediate win condition must be checked and ruled out before a deeper structural comparison becomes relevant.
- Games where verifying a suspected simple numeric rule against a full, rigorous backward game analysis on small cases builds confidence before trusting it at scale.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time, counting the ones in the string in a single pass and performing two constant time comparisons, using O(1) extra space.

---

## 13. Final Summary

- Pattern: compare the number of remaining ones against k, and separately compare k against half the string length.
- Core Idea: Alice wins immediately if the current one count is at most k, and otherwise wins exactly when k is strictly more than half the string's length, since her flexible scattered clearing then permanently outpaces Bob's rigid contiguous refilling.
- Time: O(n) for the optimized method, O(2^n times n) for the brute force method.
- Space: O(1) extra for the optimized method, O(2^n) for the brute force method.
- Most Important Observation: the structural asymmetry between a scattered move and a contiguous move, not the specific arrangement of ones, ultimately decides the game.
- Interview Difficulty: advanced, a strong example of a rigid versus flexible move asymmetry fully deciding a complex looking game.
- One line memory trick: if the ones fit in one move, Alice wins outright, otherwise she wins only when k beats half of n.

---

# Practice in the code editor

## Problem

Alice and Bob are given a binary string s of length n and an integer k with 1 <= k < n. They take turns, and Alice moves first.

- On her turn Alice chooses any subsequence of s of length k (any k positions, not necessarily consecutive) and sets all characters at those positions to 0.
- On his turn Bob chooses any substring of s of length k (k consecutive positions) and sets all characters in it to 1.

Alice wins if at any point during the game all characters of s are 0. This includes the moment right after one of Alice's moves, before Bob gets to respond. If this never happens, no matter how long the game lasts, Bob wins.

Both players play optimally. Determine the winner.

Input format: The first line contains an integer t, the number of test cases. The first line of each test case contains two integers n and k. The second line contains the binary string s of length n.

Output format: For each test case print one line containing Alice if Alice wins and Bob if Bob wins, written exactly like that.

## Examples

**Example 1**

```
Input:  t = 6
n = 5, k = 2, s = "11011"
n = 7, k = 4, s = "1011011"
n = 6, k = 1, s = "010000"
n = 4, k = 1, s = "1111"
n = 8, k = 3, s = "10110110"
n = 6, k = 4, s = "111111"
Output: Bob
Alice
Alice
Bob
Bob
Alice
```

Test 3: s = 010000 has a single 1 and k = 1, so Alice turns it into 0 on her first move and wins immediately.
Test 4: s = 1111 with k = 1. Alice can clear only one 1 per move while three 1s remain, and Bob can always set a 0 back to 1, so the string never becomes all zeros: Bob wins.
Test 6: s = 111111 with k = 4. Alice clears positions 1, 2, 5 and 6, leaving 1s only at positions 3 and 4. Every substring of length 4 in a string of length 6 contains positions 3 and 4, so after Bob moves there are exactly 4 ones, and Alice clears all of them on her next move: Alice wins.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5`
- `1 <= k < n`
- `s consists only of the characters 0 and 1`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

If the current number of 1s is already <= k, Alice wins in one move by clearing them all.

</details>

<details><summary>Hint 2</summary>

Otherwise, the outcome depends only on whether k exceeds half of n, regardless of the specific arrangement of ones.

</details>

<details><summary>Hint 3</summary>

Alice wins iff (count of 1s  n).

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
        int n, k;
        cin >> n >> k;
        string s;
        cin >> s;

        // Write your solution here.
        // Alice wins iff (count of '1's <= k) or (2*k > n).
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
            int n = sc.nextInt(), k = sc.nextInt();
            String s = sc.next();

            // Write your solution here.
            // Alice wins iff (count of '1's <= k) or (2*k > n).
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, k = map(int, input().split())
        s = input().strip()

        # Write your solution here.
        # Alice wins iff (count of '1's <= k) or (2*k > n).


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
  const [n, k] = lines[idx++].split(' ').map(Number);
  const s = lines[idx++];

  // Write your solution here.
  // Alice wins iff (count of '1's <= k) or (2*k > n).
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
6
5 2
11011
7 4
1011011
6 1
010000
4 1
1111
8 3
10110110
6 4
111111
```

Expected output:

```
Bob
Alice
Alice
Bob
Bob
Alice
```

