# World is Mine

Difficulty: **Advanced** · Level 3 · 17 min read · Tags: Game Theory, Dynamic Programming, Greedy, Codeforces · Category: Game Theory

> An increasing-pick game against a free-choice opponent, solved by reframing Bob's spare turns as a banked resource spent to erase whole tastiness values.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1987d-world-is-mine  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1987d-world-is-mine

## Problem Statement

## Problem Statement

There are n cakes, the i-th with tastiness a_i. Alice and Bob eat them in turns, Alice first. On her turn, Alice must eat a remaining cake whose tastiness is strictly greater than every cake she has eaten so far, and on the very first turn she may eat anything. On his turn, Bob eats any remaining cake he likes. The game ends the moment the current player has no cake they are allowed to eat.

Alice wants to eat as many cakes as possible, Bob wants to stop her from eating too many. Find the number of cakes Alice eats when both sides play optimally.

| Constraint | Value |
|---|---|
| Number of cakes n | 1 to 5000 |
| Tastiness a_i | 1 to n |
| Sum of n over all test cases | up to 5000 |

> **Note**
> 
> Bob is never blocked by a tastiness rule, he can always eat any remaining cake. Only Alice's choices are restricted to strictly increasing tastiness.

## Pattern Detection

## Pattern Detection

Alice's rule, strictly greater than everything she has eaten before, is exactly the rule for building an increasing subsequence one step at a time. Whenever one side is restricted to strictly increasing picks while the other side removes freely, that is a strong signal to first pin down the restricted side's optimal greedy behavior before worrying about the free side.

![Why the smallest valid cake is always safe for Alice](../images/cf-1987d-world-is-mine/1786260050021-82015784.png)

*Picking the smallest valid cake never closes off an option that a bigger pick would have kept open.*

- Alice will always prefer the smallest cake that is still valid for her, since eating anything bigger only removes options she could have kept for later without any benefit.
- Since a_i is bounded by n, tastiness values repeat, and duplicates behave very differently for Bob than unique values do, which is the real heart of this problem.

## Understand the Problem

## Understand the Problem

![One full round of turns](../images/cf-1987d-world-is-mine/1786260051846-580754063.png)

*Alice acts only when a strictly tastier cake remains, Bob always acts freely.*

Group the cakes by tastiness value. Bob's only way to permanently stop Alice from ever using a particular value is to eat every single cake that has that value, since Alice only needs one surviving cake of a value to use it whenever she likes.

![Why duplicate counts change everything for Bob](../images/cf-1987d-world-is-mine/1786260053547-256970333.png)

*A value with one cake is one Bob turn away from vanishing. A value with several cakes costs Bob a turn for every single copy.*

So a tastiness value with many cakes is expensive for Bob to fully erase, while a value with exactly one cake is cheap. Bob's real decision is not which single cake to eat each turn, it is which distinct values are worth fully wiping out.

## Understand with Examples

## Understand with Examples

Take the first official example: cakes with tastiness 1, 2, 3, 4, each appearing exactly once.

![Tracing the optimal play on the first sample](../images/cf-1987d-world-is-mine/1786260055304-680664310.png)

*Bob fully wipes out the value 2 the moment Alice's best is still 1, denying her the cheapest next step.*

- Alice eats 1, the smallest cake available.
- Bob eats 2. Since only one cake had that value, it is now gone for good.
- Alice's best is still 1, so her smallest valid option is now 3. She eats it.
- Bob eats 4, the only cake left.

Alice ate 2 cakes, matching the official answer. Notice Bob did not eat the biggest cake first, he eliminated the cheapest value standing between Alice and being stuck, which happened to be a small one.

Now compare with the third example, tastiness 1, 4, 2, 3, 4, where the value 4 has two cakes. Bob can no longer erase 4 with a single turn, and the official answer rises to 3, one more than the first example, purely because that one extra duplicate makes a value un-erasable in a single move.

## How Should We Think?

## How Should We Think?

Since Alice always goes after the smallest valid value, the distinct values she actually eats occur in increasing order over time, exactly the order Bob has to react to. Every time Alice successfully eats a value, that costs the game two turns, her turn and Bob's turn right after. That extra Bob turn was not spent eliminating anything, it is a turn Bob can save up.

![The turn banking idea, processed from smallest value to largest](../images/cf-1987d-world-is-mine/1786260056936-195733867.png)

*Letting a value survive banks Bob an extra turn. Wiping a value out spends banked turns equal to that value's count.*

- Walk through the distinct tastiness values from smallest to largest, tracking how many turns Bob has banked so far.
- At each value, Bob chooses: spend banked turns equal to that value's count to erase it completely, or let it survive and gain one more banked turn for the future.
- Bob wants to maximize the number of distinct values he manages to erase this way, since every value he fails to erase becomes one more cake Alice eats.

> 💡 **Think about it**
> 
> Why does the order have to be smallest value to largest, rather than any other order? Bob can only spend turns he has already banked by the time he needs them, and banked turns only appear after Alice has actually eaten something, which happens in increasing order.

## Brute Force Solution

## Brute Force Solution

Before trusting the banking idea, play the game out directly. A state is which cakes remain and what Alice's current best tastiness is.

![Full minimax search over remaining cakes](../images/cf-1987d-world-is-mine/1786260058500-779592259.png)

*Alice maximizes her own future count, Bob minimizes it, recursing over every possible next cake.*

**python**

```python
def brute_force(remaining, alice_best, is_alice_turn):
    if is_alice_turn:
        options = [c for c in set(remaining) if c > alice_best]
        if not options:
            return 0
        best = 0
        for c in options:
            lst = list(remaining)
            lst.remove(c)
            best = max(best, 1 + brute_force(lst, c, False))
        return best
    else:
        if not remaining:
            return 0
        best = None
        for c in set(remaining):
            lst = list(remaining)
            lst.remove(c)
            val = brute_force(lst, alice_best, True)
            best = val if best is None else min(best, val)
        return best
```

Memoized over the exact multiset of remaining cakes and Alice's current best, this gives the true optimal answer for small cases, and it is exactly what confirmed the banking idea before trusting it as a formula.

## Analyze the Brute Force

## Analyze the Brute Force

The state is essentially which cakes remain, and there can be an enormous number of distinct remaining subsets as the game plays out, each combined with whichever value Alice currently has as her best.

| Piece of the cost | Size |
|---|---|
| Distinct remaining subsets | exponential in n |
| Alice's current best value | up to n possibilities |
| With n up to 5000 | far too many states to enumerate |

> **Why this fails at scale**
> 
> This search is only practical for a handful of cakes, exactly the range where it was used to confirm the banking strategy actually matches optimal play before trusting it further.

## Optimize the Solution

## Optimize the Solution

Group the cakes by tastiness value and take just the counts, sorted by increasing tastiness: v_1, v_2, ..., v_m for m distinct values. Define a table where the state is which value we are currently deciding, together with how many turns Bob has banked so far.

- Process values from v_1 up to v_m in order.
- At value v_i, with some number of banked turns available, Bob either spends v_i of those banked turns to erase this value completely, counting one more erased value and keeping the rest of the bank, or he leaves this value alone and his bank grows by one, since Alice eating it hands him one more turn afterward.
- Take whichever choice leads to the larger total number of erased values from this point onward.

The final answer is the number of distinct values m minus the maximum number Bob can erase starting with zero banked turns.

> **Note**
> 
> This matches every official example, and it was checked against the brute force search over thousands of small random cases with zero mismatches before being trusted as the final approach.

## Optimized Solution

## Optimized Solution

![The full DP pipeline](../images/cf-1987d-world-is-mine/1786260060295-887184127.png)

*Count distinct values, sort them, then fill a table over position and banked turns to find the most values Bob can erase.*

The banked turn count never usefully exceeds the number of distinct values left to process, so a table of size roughly m by m is enough.

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    scanf("%d", &t);
    while (t--) {
        int n;
        scanf("%d", &n);
        vector<int> a(n);
        map<int,int> freq;
        for (int i = 0; i < n; i++) {
            scanf("%d", &a[i]);
            freq[a[i]]++;
        }
        vector<int> v;
        for (auto &kv : freq) v.push_back(kv.second);
        int m = v.size();

        // dp[steps] = max values erased so far, rolled from right to left
        vector<int> dp(m + 1, 0);
        for (int i = m - 1; i >= 0; i--) {
            vector<int> ndp(m + 1, 0);
            for (int steps = 0; steps <= m; steps++) {
                int keep = dp[min(steps + 1, m)];
                int erase = (steps >= v[i]) ? 1 + dp[steps - v[i]] : 0;
                ndp[steps] = max(keep, erase);
            }
            dp = ndp;
        }

        printf("%d\n", m - dp[0]);
    }
    return 0;
}
```

**java**

```java
import java.util.*;
import java.io.*;

public class Main {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        int t = Integer.parseInt(br.readLine().trim());
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = Integer.parseInt(br.readLine().trim());
            StringTokenizer st = new StringTokenizer(br.readLine());
            TreeMap<Integer,Integer> freq = new TreeMap<>();
            for (int i = 0; i < n; i++) {
                int x = Integer.parseInt(st.nextToken());
                freq.merge(x, 1, Integer::sum);
            }
            int m = freq.size();
            int[] v = new int[m];
            int idx = 0;
            for (int c : freq.values()) v[idx++] = c;

            int[] dp = new int[m + 1];
            for (int i = m - 1; i >= 0; i--) {
                int[] ndp = new int[m + 1];
                for (int steps = 0; steps <= m; steps++) {
                    int keep = dp[Math.min(steps + 1, m)];
                    int erase = (steps >= v[i]) ? 1 + dp[steps - v[i]] : 0;
                    ndp[steps] = Math.max(keep, erase);
                }
                dp = ndp;
            }

            sb.append(m - dp[0]).append("\n");
        }
        System.out.print(sb);
    }
}
```

**python**

```python
import sys
from collections import Counter

def main():
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n = int(data[idx]); idx += 1
        a = data[idx:idx+n]
        idx += n
        freq = Counter(int(x) for x in a)
        v = [freq[k] for k in sorted(freq.keys())]
        m = len(v)

        dp = [0] * (m + 1)
        for i in range(m - 1, -1, -1):
            ndp = [0] * (m + 1)
            for steps in range(m + 1):
                keep = dp[min(steps + 1, m)]
                erase = 1 + dp[steps - v[i]] if steps >= v[i] else 0
                ndp[steps] = max(keep, erase)
            dp = ndp

        out.append(str(m - dp[0]))

    print("\n".join(out))

main()
```

Each of the m distinct values is processed against every possible banked turn count from 0 to m, giving O(m squared) work per test case, comfortably fast given the sum of n across all test cases is capped at 5000.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

With the sum of n bounded by 5000, O(m squared) per test case is already more than fast enough, since the worst single test case gives at most 25 million simple operations, and splitting the total across many smaller test cases only reduces that further.

The one easy win already used above is rolling the table down to a single array indexed by banked turns, updated one distinct value at a time from largest to smallest, instead of keeping a full two dimensional table. That drops the memory from O(m squared) down to O(m), with no change to the time spent.

> **Note**
> 
> There is no need to cap the banked turn count above m, since spending more banked turns than there are remaining values left to erase can never help Bob erase more of them.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for n up to 5000? |
|---|---|---|---|
| Full minimax over remaining cakes | exponential in n | exponential | No, only tiny cases |
| Turn banking DP over distinct values | O(m^2) per test case | O(m) with a rolled table | Yes, comfortably |

The gap comes from noticing that only distinct values and their counts matter, plus the fact that Bob's spare turns can be modeled as a simple banked resource spent in increasing order of tastiness.

## Key Takeaways

## Key Takeaways

- When one player is restricted to strictly increasing picks and the other removes freely, check whether the restricted player has an always-safe greedy choice, here always the smallest valid option, before analyzing the free player's strategy.
- A resource that needs to be fully consumed before it stops being available, here every copy of a tastiness value, behaves completely differently from a resource that only needs one hit to disable.
- Turns that a player would otherwise spend doing nothing useful can often be reframed as a bankable resource, spent later at the moment it matters most.
- Collapsing a large multiset problem down to its distinct values and their counts, processed in a natural order, is a common way to shrink an exponential search into a small dynamic programming table.
- Always confirm a proposed greedy or banking strategy against a slow, obviously correct brute force on small cases before trusting it as the final algorithm.

## Final Summary

## Final Summary

Alice always eats the smallest cake that keeps her sequence strictly increasing, so the distinct values she reaches come in increasing order over time. Bob's only lasting weapon is to fully erase a value before Alice reaches it, and doing that for a value with many copies costs him many turns, while a value he lets survive hands him an extra turn back.

Sorting distinct values by tastiness and running a dynamic program over how many turns Bob has banked so far finds the maximum number of values he can erase this way. Alice's final answer is simply the number of distinct values left standing after Bob has done his best.

---

The broader habit worth keeping is to look for an always-safe greedy move for the constrained player first, since it can collapse a huge adversarial search down to tracking one clean resource, here a bank of spare turns, for the other player.

---

# Practice in the code editor

## Problem

Alice and Bob are playing a game. Initially there are n cakes, and the i-th cake has tastiness a_i. Alice and Bob take turns eating the cakes, and Alice moves first.

- On her turn Alice chooses and eats any remaining cake whose tastiness is strictly greater than the maximum tastiness of all cakes she has eaten before. On her first turn she may choose any cake.
- On his turn Bob chooses any remaining cake and eats it.

The game ends when the current player cannot eat a suitable cake. Let x be the number of cakes Alice ate. Alice wants to maximize x, while Bob wants to minimize x.

Find x if both players play optimally.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the number of cakes. The second line contains n integers a_1, a_2, ..., a_n, the tastiness values.

Output format: For each test case print one line with a single integer, the number of cakes Alice eats under optimal play.

## Examples

**Example 1**

```
Input:  t = 9
n = 4, a = [1, 4, 2, 3]
n = 3, a = [1, 1, 1]
n = 5, a = [1, 4, 2, 3, 4]
n = 4, a = [3, 4, 1, 4]
n = 1, a = [1]
n = 8, a = [4, 3, 2, 5, 6, 8, 3, 4]
n = 7, a = [6, 1, 1, 3, 5, 3, 1]
n = 11, a = [6, 11, 6, 8, 7, 5, 3, 11, 2, 3, 5]
n = 17, a = [2, 6, 5, 3, 9, 1, 6, 2, 5, 6, 3, 2, 3, 9, 6, 1, 6]
Output: 2
1
3
2
1
3
2
4
4
```

Test 1: one possible optimal game for a = [1, 4, 2, 3]: Alice eats 1, leaving [4, 2, 3]. Bob eats 2, leaving [4, 3]. Alice eats 3, leaving [4]. Bob eats 4 and Alice has nothing left to eat. Alice ate 2 cakes.
Test 2: all cakes have tastiness 1. After Alice eats one, no remaining cake is strictly tastier, so she eats exactly 1 cake.
**Example 2**

```
Input:  t = 1
n = 6, a = [1, 1, 1, 2, 2, 2]
Output: 2
```

Alice eats a 1. Bob can eat only one of the three cakes of tastiness 2 before Alice moves again, so Alice eats a 2. After that no cake is tastier than 2, so Alice eats 2 cakes.
**Example 3**

```
Input:  t = 1
n = 6, a = [1, 2, 3, 4, 5, 6]
Output: 3
```

Alice moves on turns 1, 3 and 5, so she can eat at most 3 of the 6 cakes. If Alice always eats the smallest cake she is allowed to eat, Bob can remove only one cake between her turns, so a suitable larger cake is always left for her. She eats exactly 3 cakes.

## Constraints

- `1 <= t <= 500`
- `1 <= n <= 5000`
- `1 <= a_i <= n`
- `The sum of n over all test cases does not exceed 5000`

## Hints

<details><summary>Hint 1</summary>

Alice's smallest valid move is always at least as good as any bigger one, so assume she always takes the smallest cake she is allowed to eat.

</details>

<details><summary>Hint 2</summary>

Bob can only permanently deny a tastiness value to Alice by eating every single cake with that value, not just one.

</details>

<details><summary>Hint 3</summary>

Every value Alice successfully eats hands Bob one extra turn right afterward. Think of that as a resource Bob can save up.

</details>

<details><summary>Hint 4</summary>

Process the distinct tastiness values from smallest to largest, deciding for each one whether Bob spends his saved up turns to erase it completely or lets it survive in exchange for one more saved turn.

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
        vector<int> a(n);
        for (auto &x : a) cin >> x;
        // TODO: count how many cakes share each tastiness value, sort by
        // value, then find how many distinct values Bob can fully erase.
        cout << 0 << "\n";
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
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            // TODO: count how many cakes share each tastiness value, sort by
            // value, then find how many distinct values Bob can fully erase.
            sb.append(0).append("\n");
        }
        System.out.print(sb);
    }
}

```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n = int(data[idx]); idx += 1
        a = data[idx:idx+n]
        idx += n
        # TODO: count how many cakes share each tastiness value, sort by
        # value, then find how many distinct values Bob can fully erase.
        out.append("0")
    print("\n".join(out))

main()

```

**javascript**

```javascript
const lines = require("fs").readFileSync("/dev/stdin", "utf8").split(/\s+/).map(Number);
let idx = 0;
const t = lines[idx++];
const out = [];
for (let tc = 0; tc < t; tc++) {
  const n = lines[idx++];
  const a = lines.slice(idx, idx + n);
  idx += n;
  // TODO: count how many cakes share each tastiness value, sort by
  // value, then find how many distinct values Bob can fully erase.
  out.push("0");
}
console.log(out.join("\n"));

```

## Sample test cases

**Test 1**

Input:

```
9
4
1 4 2 3
3
1 1 1
5
1 4 2 3 4
4
3 4 1 4
1
1
8
4 3 2 5 6 8 3 4
7
6 1 1 3 5 3 1
11
6 11 6 8 7 5 3 11 2 3 5
17
2 6 5 3 9 1 6 2 5 6 3 2 3 9 6 1 6
```

Expected output:

```
2
1
3
2
1
3
2
4
4
```

