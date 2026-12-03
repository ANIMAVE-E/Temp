# Mysterious Code

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: strings, dynamic-programming · Category: Strings

> Fill in asterisks to maximize occurrences of a favorite string minus occurrences of another, using an Aho-Corasick automaton and dynamic programming over its states.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1337e-mysterious-code  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1337e-mysterious-code

## Problem Statement

You are given a code c made of lowercase letters and asterisks, where each asterisk represents an unreadable character that can be replaced with any lowercase letter. You are also given a favorite string s and a less favorite string t. Replace every asterisk in c with some letter so that the number of occurrences of s in the resulting string, minus the number of occurrences of t, is as large as possible. Print that largest possible value.

![Every asterisk can become any letter, and the goal is to maximize occurrences of s while minimizing occurrences of t.](../images/cf-1337e-mysterious-code/1786229906254-878945618.png)

*Every asterisk can become any letter, and the goal is to maximize occurrences of s while minimizing occurrences of t.*

| Field | Detail |
|---|---|
| Problem Summary | Fill in every asterisk of c with some lowercase letter to maximize the count of s minus the count of t in the resulting string. |
| Input | Three lines, the code c, the favorite string s, and the string t. |
| Output | A single integer, the largest achievable value of occurrences of s minus occurrences of t. |
| Constraints | c has length up to 1000, s and t each have length up to 50, and s is guaranteed different from t. |
| Requirements | Occurrences may overlap and are counted at every valid starting position. Every asterisk must be replaced by exactly one lowercase letter. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Aho-Corasick automaton combined with dynamic programming over automaton states. |
| Difficulty | Advanced |
| Tags | Strings, Dynamic Programming |
| Interview Focus | Recognizing that tracking matches against two patterns simultaneously, while choosing letters one position at a time, is exactly the kind of problem a multi-pattern automaton combined with a state-based dynamic program is built for. |

---

## Understand the Problem

Building the final string one character at a time, the only thing that ever matters for future matching is how much of a match against s or t is currently in progress, never the specific earlier letters themselves. This is exactly the situation a multi pattern automaton is designed for, it tracks, after seeing any prefix of text, exactly which state to be in so that continuing the text correctly continues checking against every pattern at once.

> **A Simple Way to Picture This**
> 
> Picture a machine with a fixed number of rooms, one room representing every meaningful amount of partial progress toward matching s or t. Reading one letter moves you from your current room to some other specific room, and entering certain rooms means you just completed a full occurrence of s, worth a point, or a full occurrence of t, worth a penalty. Building the string is then just choosing, at every step, which door to walk through, trying to end up with the highest total score.

---

## Understand with Examples

### Example: ***** with s = katie, t = shiro

Every position is unreadable, so any 5 letter word can be chosen. Choosing katie exactly gives 1 occurrence of s and 0 occurrences of t, a score of 1. No other choice of 5 letters can do better, since s only fits once in a string of its own length, and no occurrence of t can be forced to appear.

![With every character free to choose, spelling out the favorite string directly achieves the best possible score.](../images/cf-1337e-mysterious-code/1786229908102-722226201.png)

*With every character free to choose, spelling out the favorite string directly achieves the best possible score.*

### Example: caat with s = caat, t = a

There are no asterisks here, so the string is fixed as caat. It contains s once, the whole string itself, and it contains t twice, since the letter a appears twice. The score is 1 minus 2, which is negative 1, and there is no choice to make since nothing is unreadable.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Build one combined automaton that tracks progress toward matching both s and t at the same time, using the standard technique of chaining pattern tries together with fallback links, so that after any prefix of text there is a single well defined state.  
>   
> Observation 2: For every state in this automaton, precompute a score, how many completed occurrences of s minus how many completed occurrences of t are triggered by reaching that exact state, accounting for the fact that finishing t might also simultaneously finish a shorter occurrence of s or t buried within it.  
>   
> Observation 3: Process the code left to right, tracking, for every possible automaton state, the best total score achievable so far while ending in that state.  
>   
> Observation 4: At a fixed character, only one transition is possible, but at an asterisk, every one of the 26 letters is a separate option, each leading to its own next state and adding its own score.

![Every automaton state carries a precomputed score, and a dynamic program tracks the best total achievable while ending in each state.](../images/cf-1337e-mysterious-code/1786229909734-268130772.png)

*Every automaton state carries a precomputed score, and a dynamic program tracks the best total achievable while ending in each state.*

This means the whole problem reduces to building the automaton once, then running a straightforward dynamic program over its states as the code is processed one character at a time.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible way of filling in the asterisks, and for each complete candidate string, count how many times s and t actually appear directly.

### Step by step algorithm

- Find every position in c that holds an asterisk.
- Try every possible combination of letters for those positions, one full 26 to the power of however many asterisks combination at a time.
- For each completed candidate string, scan it directly to count occurrences of s and occurrences of t.
- Track the best value of the count of s minus the count of t across every candidate.

![Every possible way of filling in the asterisks is tried directly, counting occurrences of s and t for each completed candidate.](../images/cf-1337e-mysterious-code/1786229911530-206386969.png)

*Every possible way of filling in the asterisks is tried directly, counting occurrences of s and t for each completed candidate.*

**python**

```python
def count_occurrences(x, y):
    count = 0
    for i in range(len(x) - len(y) + 1):
        if x[i:i + len(y)] == y:
            count += 1
    return count


def brute_force(c, s, t):
    import itertools
    stars = [i for i, ch in enumerate(c) if ch == "*"]
    best = None
    alphabet = "abcdefghijklmnopqrstuvwxyz"
    for combo in itertools.product(alphabet, repeat=len(stars)):
        chars = list(c)
        for idx, ch in zip(stars, combo):
            chars[idx] = ch
        candidate = "".join(chars)
        score = count_occurrences(candidate, s) - count_occurrences(candidate, t)
        if best is None or score > best:
            best = score
    return best
```

**java**

```java
// Conceptual only, trying every combination of letters for the asterisks
// grows as 26 to the power of the asterisk count, far too slow in general.
```

### Why the code is written this way

- Every combination of replacement letters for the asterisks is generated directly, covering every possible completed string.
- Each candidate is scored using a direct scan for occurrences of both s and t, matching the problem's own definition exactly.
- The best score seen across every candidate is tracked and returned at the end.

---

## Analyze the Brute Force

This method is correct, since it genuinely tries every possible way of filling in the unreadable positions and scores each completed candidate directly.

> **Time and Space Complexity**
> 
> Time: O(26 to the power of the number of asterisks, times the length of c, times the length of s or t) in the worst case, since every combination needs a full occurrence scan.  
> Space: O(length of c) to hold a candidate string.

With c up to 1000 characters, potentially almost all of them asterisks, this exponential search is completely infeasible. It is only useful here for confirming correctness on tiny hand-checked examples.

---

## Optimize the Solution

Build a single automaton over both patterns s and t together, precompute a score for every state representing how many completed matches, weighted positively for s and negatively for t, are triggered by reaching that state, then run a dynamic program over automaton states as the code is processed one character at a time.

- Insert both s and t into a shared trie, then build fallback links using a breadth first search, exactly as in a standard multi pattern automaton.
- For every state, precompute a score equal to its own direct pattern endings plus the score already accumulated at its fallback state, correctly capturing every pattern that ends at this state through any suffix.
- Track a dynamic program array indexed by automaton state, storing the best score achievable after processing some prefix of c while ending in that state.
- For each character of c, either follow the single fixed transition if the character is known, or try all 26 possible transitions if it is an asterisk, updating the dynamic program array accordingly.

---

## Optimized Solution

### Dry run for *a*, s = bba, t = b

Building the automaton over bba and b, every state that represents having just matched a b gets a penalty from t, and the state representing a full match of bba gets a bonus from s, plus whatever penalty is inherited from any b matched along the way. Running the dynamic program through the 3 positions, trying every letter at each asterisk, finds that no matter which letters are chosen, the best achievable score is exactly 0, matching the known result.

### Why This Works

The automaton guarantees that after processing any prefix, the current state alone fully captures everything relevant about partial progress toward matching s or t, so the dynamic program never needs to remember the actual letters chosen earlier, only which state it currently sits in. Precomputing each state's score using its fallback state correctly accounts for shorter matches that complete simultaneously with longer ones, exactly the situation that arises when one pattern is a suffix of the path leading into another.

![The automaton reduces every prefix of the code to a single state, and the dynamic program finds the best path through those states.](../images/cf-1337e-mysterious-code/1786229913071-238131763.png)

*The automaton reduces every prefix of the code to a single state, and the dynamic program finds the best path through those states.*

### Code walkthrough

**python**

```python
from collections import deque


def build_automaton(s, t):
    trie = [dict()]
    fail = [0]
    val = [0]

    def insert(pattern, sign):
        node = 0
        for ch in pattern:
            if ch not in trie[node]:
                trie.append(dict())
                fail.append(0)
                val.append(0)
                trie[node][ch] = len(trie) - 1
            node = trie[node][ch]
        val[node] += sign

    insert(s, 1)
    insert(t, -1)

    alphabet = [chr(ord("a") + i) for i in range(26)]
    goto = [dict() for _ in trie]
    queue = deque()
    for ch, nxt in trie[0].items():
        goto[0][ch] = nxt
        queue.append(nxt)
    for ch in alphabet:
        goto[0].setdefault(ch, 0)

    while queue:
        u = queue.popleft()
        val[u] += val[fail[u]]
        for ch, v in trie[u].items():
            fail[v] = goto[fail[u]].get(ch, 0)
            goto[u][ch] = v
            queue.append(v)
        for ch in alphabet:
            if ch not in trie[u]:
                goto[u][ch] = goto[fail[u]].get(ch, 0)
    return goto, val, len(trie)


def solve(c, s, t):
    goto, val, n_states = build_automaton(s, t)
    NEG = float("-inf")
    dp = [NEG] * n_states
    dp[0] = 0
    alphabet = [chr(ord("a") + i) for i in range(26)]
    for ch in c:
        letters = [ch] if ch != "*" else alphabet
        new_dp = [NEG] * n_states
        for state in range(n_states):
            if dp[state] == NEG:
                continue
            for letter in letters:
                nxt = goto[state][letter]
                score = dp[state] + val[nxt]
                if score > new_dp[nxt]:
                    new_dp[nxt] = score
        dp = new_dp
    return max(dp)
```

**java**

```java
// A direct translation of the Python approach: build a shared trie for s
// and t with fallback links and precomputed scores, then run a dynamic
// program over automaton states as the code is processed one character at
// a time, trying every letter whenever an asterisk is encountered.
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string c, s, t;
    cin >> c >> s >> t;
    vector<array<int, 26>> trie(1);
    trie[0].fill(-1);
    vector<int> fail = {0};
    vector<int> val = {0};
    auto insertPattern = [&](const string &p, int sign) {
        int node = 0;
        for (char ch : p) {
            int idx = ch - 'a';
            if (trie[node][idx] == -1) {
                trie.push_back({});
                trie.back().fill(-1);
                fail.push_back(0);
                val.push_back(0);
                trie[node][idx] = trie.size() - 1;
            }
            node = trie[node][idx];
        }
        val[node] += sign;
    };
    insertPattern(s, 1);
    insertPattern(t, -1);
    int m = trie.size();
    vector<array<int, 26>> go(m);
    queue<int> bfs;
    for (int ch = 0; ch < 26; ch++) {
        if (trie[0][ch] != -1) { go[0][ch] = trie[0][ch]; bfs.push(trie[0][ch]); }
        else go[0][ch] = 0;
    }
    while (!bfs.empty()) {
        int u = bfs.front(); bfs.pop();
        val[u] += val[fail[u]];
        for (int ch = 0; ch < 26; ch++) {
            int v = trie[u][ch];
            if (v != -1) {
                fail[v] = go[fail[u]][ch];
                go[u][ch] = v;
                bfs.push(v);
            } else {
                go[u][ch] = go[fail[u]][ch];
            }
        }
    }
    vector<int> dp(m, INT_MIN);
    dp[0] = 0;
    for (char ch : c) {
        vector<int> ndp(m, INT_MIN);
        int lo = (ch == '*') ? 0 : ch - 'a';
        int hi = (ch == '*') ? 25 : ch - 'a';
        for (int state = 0; state < m; state++) {
            if (dp[state] == INT_MIN) continue;
            for (int letter = lo; letter <= hi; letter++) {
                int nxt = go[state][letter];
                int score = dp[state] + val[nxt];
                if (score > ndp[nxt]) ndp[nxt] = score;
            }
        }
        dp = ndp;
    }
    cout << *max_element(dp.begin(), dp.end()) << "\n";
    return 0;
}
```

---

## Further Optimization (If Possible)

Building the automaton costs O(length of s plus length of t) states, each processed once during the breadth first search. The dynamic program then processes every position of c against every state, trying up to 26 letters at asterisks, giving O(length of c times number of states times 26). With c up to 1000 and combined pattern length up to 100, this comfortably fits within the time limit.

> **Why There Is Only One Real Rule Here**
> 
> Once the automaton correctly captures every meaningful amount of partial progress in a single state, there is nothing left to track beyond that state and the running score, making the dynamic program the natural and complete next step.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every asterisk filling) | O(26 to the power of asterisk count) | O(length of c) | Correct, but exponential and infeasible beyond a handful of asterisks. |
| Optimized (automaton plus dynamic program) | O(length of c times number of states times 26) | O(number of states) | The expected answer, comfortably fast given the given size limits. |

---

## Key Takeaways

The core idea is recognizing that simultaneously tracking progress toward multiple patterns is exactly what a multi pattern automaton is built for, which then turns a letter by letter construction decision into a clean dynamic program over a fixed, small set of states.

### Common Mistakes

- Building separate trackers for s and t independently instead of one shared automaton, missing the interaction where finishing one pattern can simultaneously finish another buried inside it.
- Forgetting to add the fallback state's score when precomputing a state's own score, which misses shorter matches that complete alongside a longer one.
- Trying only a single arbitrary letter at each asterisk instead of exploring all 26 possibilities during the dynamic program.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| c has no asterisks at all | The dynamic program has only one path to follow, directly computing the fixed score. |
| c is entirely asterisks | Every one of the 26 letters is tried at every position, giving the dynamic program full freedom. |
| s is a suffix of t, or t is a suffix of s | The automaton's fallback based scoring correctly accounts for both patterns completing together where applicable. |
| s and t share no characters at all | The two patterns behave independently within the automaton, with no unexpected interaction. |

### Interview Tips

This problem rewards recognizing multi pattern matching as an automaton problem before reaching for anything else. Explaining clearly why a single combined automaton, rather than two separate ones, correctly captures interactions between overlapping or nested patterns is the key insight worth stating out loud.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were more than two target patterns, think about whether the same automaton and scoring idea generalizes directly to any number of patterns with their own individual weights.  
>   
> If they say can you also report one optimal recovered string, not just the best score, think about tracking parent pointers alongside the dynamic program to reconstruct the choices made.  
>   
> If they say what if occurrences were not allowed to overlap, think about how much of the automaton based scoring would need to change to account for that restriction.

### Interview Follow up Questions

- How would you extend this to more than two target patterns, each with its own positive or negative weight?
- Can you reconstruct one actual optimal recovered string, not just the best score value?
- How would the approach change if overlapping occurrences were not allowed to be counted together?
- What is the time complexity if the alphabet size were much larger than 26?

### Pattern Connections

- Aho-Corasick automaton construction, the standard technique for matching multiple patterns against a text simultaneously.
- Dynamic programming over automaton states, a pattern that appears whenever a problem asks to build or choose a string while tracking progress against several patterns at once.
- Weighted pattern scoring, where different patterns contribute positively or negatively to an objective being optimized.

> **Complexity Summary**
> 
> The optimized method runs in O(length of s plus length of t) to build the automaton, and O(length of c times number of states times 26) for the dynamic program, comfortably fast for the given limits.

---

## Final Summary

- Pattern: Aho-Corasick automaton combined with dynamic programming over automaton states.
- Core Idea: a shared multi pattern automaton reduces any prefix of text to a single state capturing all relevant partial progress, letting a dynamic program choose letters optimally one position at a time.
- Time: O(length of c times number of states times 26) for the optimized method. Exponential in the number of asterisks for the brute force search.
- Space: O(number of states) for the optimized method, proportional to the combined length of s and t.
- Most Important Observation: precomputing each state's score using its fallback state correctly captures shorter matches completing alongside longer ones.
- Interview Difficulty: hard, a strong test of recognizing when a construction problem is really a multi pattern automaton problem in disguise.
- One line memory trick: build one automaton for both patterns, score every state once, then let a dynamic program pick the best path through it.

---

# Practice in the code editor

## Problem

Katie has found a mysterious code, but some of its characters are unreadable. She has written it down as a string c consisting of lowercase English letters and asterisks (*), where each asterisk denotes an unreadable character.

Katie wants to recover the code by replacing each asterisk with an arbitrary lowercase English letter; different asterisks may be replaced with different letters.

Katie has a favorite string s and a not-so-favorite string t. She wants the recovered code to contain as many occurrences of s as possible and as few occurrences of t as possible. Formally, let f(x, y) be the number of occurrences of y in x as a substring, where occurrences may overlap (for example, f(aababa, ab) = 2 and f(aaa, aa) = 2). Katie wants to recover a code c' that matches c (it agrees with c at every position where c has a letter) such that f(c', s) - f(c', t) is as large as possible.

Print this largest possible value. It can be negative.

Input format: the first line contains the string c. The second line contains the string s. The third line contains the string t.

Output format: print a single integer, the largest possible value of f(c', s) - f(c', t).

## Examples

**Example 1**

```
Input:  c = "*****", s = "katie", t = "shiro"
Output: 1
```

Replacing the asterisks to get katie gives one occurrence of s and none of t, so the value is 1 - 0 = 1.
**Example 2**

```
Input:  c = "caat", s = "caat", t = "a"
Output: -1
```

There are no asterisks, so the code is caat. It contains s once and t twice, so the value is 1 - 2 = -1.
**Example 3**

```
Input:  c = "***", s = "cc", t = "z"
Output: 2
```

The code ccc contains cc twice (overlapping) and no z, so the value is 2.

## Constraints

- `1 <= |c| <= 1000`
- `1 <= |s|, |t| <= 50`
- `c consists of lowercase English letters and asterisks`
- `s and t consist of lowercase English letters`
- `s != t`

## Hints

<details><summary>Hint 1</summary>

Since only the current amount of partial progress toward matching s or t matters, this is a multi pattern matching problem, exactly what an Aho-Corasick automaton is built for.

</details>

<details><summary>Hint 2</summary>

Precompute a score for every automaton state, adding the score of its fallback state to correctly capture shorter matches completing alongside longer ones.

</details>

<details><summary>Hint 3</summary>

Run a dynamic program over automaton states as you process c left to right, trying every one of 26 letters whenever you encounter an asterisk.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string c, s, t;
    cin >> c >> s >> t;

    // Write your solution here.
    // Build a shared automaton for s and t, then run a DP over its states.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String c = sc.next();
        String s = sc.next();
        String t = sc.next();

        // Write your solution here.
        // Build a shared automaton for s and t, then run a DP over its states.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    c, s, t = data[0], data[1], data[2]

    # Write your solution here.
    # Build a shared automaton for s and t, then run a DP over its states.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const c = lines[0].trim();
const s = lines[1].trim();
const t = lines[2].trim();

// Write your solution here.
// Build a shared automaton for s and t, then run a DP over its states.

```

## Sample test cases

**Test 1**

Input:

```
*****
katie
shiro
```

Expected output:

```
1
```
**Test 2**

Input:

```
caat
caat
a
```

Expected output:

```
-1
```
**Test 3**

Input:

```
*a*
bba
b
```

Expected output:

```
0
```
**Test 4**

Input:

```
***
cc
z
```

Expected output:

```
2
```

