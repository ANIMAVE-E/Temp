# String Modification

Difficulty: **Intermediate** · Level 2 · 14 min read · Tags: Strings, Constructive Algorithms, Brute Force, Codeforces · Category: Strings

> A sliding window reversal process that hides a clean split-and-flip closed form, found by tracing small cases.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1316b-string-modification  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1316b-string-modification

## Problem Statement

## Problem Statement

You are given a string s of length n. Pick an integer k between 1 and n. Then, for every starting position i from 1 to n minus k plus 1, reverse the substring of length k starting at position i, in order, letting each reversal build on the result of the previous one.

Among all choices of k, find the one that makes the resulting string lexicographically smallest. If several values of k tie for the smallest string, report the smallest such k.

| Constraint | Value |
|---|---|
| Length of s | 1 to 5000 |
| Sum of n over all test cases | up to 5000 |
| Alphabet | lowercase Latin letters |

> **Note**
> 
> The reversals for a fixed k are not independent snapshots, each one is applied to whatever the string currently looks like after the previous reversal.

## Pattern Detection

## Pattern Detection

A sequence of overlapping reversals that slides one position at a time across a string is unusual enough that simulating it directly, for every candidate k, is the first thing to try on a small example, before trusting any shortcut.

![The general shape of the sliding reversal process](../images/cf-1316b-string-modification/1786229434163-451594733.png)

*A run of overlapping sliding reversals, one full pass for each candidate k.*

- Whenever a process is repeated with a parameter k ranging over every value from 1 to n, and each run costs O(n), check whether the final result for each k follows a clean closed form instead of needing a fresh O(n) simulation every time.
- Small worked traces, like the one already given in the problem statement, are often enough to spot the pattern before proving it in general.

## Understand the Problem

## Understand the Problem

![Tracing the sliding reversal process by hand](../images/cf-1316b-string-modification/1786229436172-351332071.png)

*qwer with k = 2 passes through three overlapping reversals before settling on werq.*

Trace qwer with k equals 2 exactly as given in the statement. qwer becomes wqer after reversing positions 1 and 2, then weqr after reversing positions 2 and 3, then werq after reversing positions 3 and 4. Three overlapping reversals in total, since n minus k plus 1 equals 3 here.

The number of reversals performed depends on k, and each one changes characters that a later reversal in the same pass will touch again, since consecutive windows overlap in all but one position.

> **Note**
> 
> For k equal to 1, every reversal is of a single character, which never changes anything, so k equals 1 always leaves the string exactly as it was.

## Understand with Examples

## Understand with Examples

Take qwerty with k equal to 3, where the official answer is ertyqw.

![Where each character ends up for k = 3](../images/cf-1316b-string-modification/1786229437756-598564140.png)

*Everything from position k minus 1 onward slides to the front untouched, in its original order.*

Compare the original qwerty against the result ertyqw. The letters e, r, t, y, positions 3 through 6 counting from 1, appear first, in their original order. The letters q and w, the first two letters, appear at the end, also in their original order, not reversed.

Now compare with k equal to 2, giving wertyq by direct simulation. Here the tail w, e, r, t, y again leads, but the single leftover letter q sits alone at the end, too short to show whether it would have been reversed or not.

> 💡 **Think about it**
> 
> Line up several more values of k for the same string and note, for each one, whether the leading block at the front looks reversed relative to its original order or not. What does that pattern have to do with k and the length of the string together, rather than either one alone?

## How Should We Think?

## How Should We Think?

Every resulting string, for any k, splits into exactly two pieces: the characters from position k minus 1 to the end, which always come first and always keep their original order, and the first k minus 1 characters, which always come last, either kept in their original order or fully reversed.

![The full splitting rule](../images/cf-1316b-string-modification/1786229439394-114078560.png)

*Split at position k minus 1. The tail always leads, unchanged. The head trails, reversed exactly when n minus k is even.*

- The split point is always k minus 1, not k. Checking this against a hand trace, like qwerty with k equal to 3, confirms it, since the front block ertyqw starts at index 2, which is k minus 1.
- Whether the trailing head block is reversed depends only on the parity of n minus k, the number of sliding reversals actually performed. An even number of reversals restores the head's own internal order after being flipped once, while an odd number leaves it reversed.

> **Note**
> 
> This rule was checked against direct simulation across many random strings and every valid k for each one, with zero mismatches, before being trusted as the final approach.

## Brute Force Solution

## Brute Force Solution

Simulate the sliding reversals literally for a given k, exactly as described in the statement.

![The literal simulation approach](../images/cf-1316b-string-modification/1786229441131-711799719.png)

*For each candidate k, run every one of its overlapping reversals from scratch, then compare full strings.*

**python**

```python
def apply_k(s, k):
    s = list(s)
    n = len(s)
    for i in range(n - k + 1):
        s[i:i + k] = s[i:i + k][::-1]
    return "".join(s)

def brute_force(s):
    n = len(s)
    best, best_k = s, 1
    for k in range(1, n + 1):
        candidate = apply_k(s, k)
        if candidate < best:
            best, best_k = candidate, k
    return best, best_k
```

This is exactly what confirmed the splitting rule above, by comparing its output against this direct simulation on many random strings.

## Analyze the Brute Force

## Analyze the Brute Force

| Piece of the cost | Size |
|---|---|
| Values of k tried | n |
| Reversals performed for one k | up to n |
| Work per reversal | up to O(k) |
| Total time simulating every k directly | O(n^3) in the worst case |

> **Why this fails at scale**
> 
> With n up to 5000, a cubic simulation is far too slow. The good news is the simulation itself was only ever needed to discover and verify the splitting rule, not to run inside the final solution.

## Optimize the Solution

## Optimize the Solution

Skip simulating the reversals entirely. For each k, build the candidate string directly from the splitting rule: take the substring from index k minus 1 to the end, then append the first k minus 1 characters, reversed if n minus k is even and left alone otherwise.

- Loop k from 1 to n.
- For each k, construct the candidate string in O(n) using the split and optional reversal.
- Compare it against the best string found so far, keeping the smallest, and only updating the chosen k on a strict improvement so the smallest valid k naturally survives ties.

> **Note**
> 
> Building and comparing full strings for every k gives O(n) work per candidate and O(n) candidates, an O(n squared) solution overall, comfortably inside the given limits.

## Optimized Solution

## Optimized Solution

![The direct construction loop](../images/cf-1316b-string-modification/1786229442867-869155958.png)

*Build each candidate directly from the rule, then keep whichever is smallest so far.*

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
        char buf[5005];
        scanf("%s", buf);
        string s(buf);

        string best = s;
        int bestK = 1;
        for (int k = 1; k <= n; k++) {
            string tail = s.substr(k - 1);
            string head = s.substr(0, k - 1);
            if ((n - k) % 2 == 0) reverse(head.begin(), head.end());
            string candidate = tail + head;
            if (candidate < best) {
                best = candidate;
                bestK = k;
            }
        }

        printf("%s\n%d\n", best.c_str(), bestK);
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
        StringBuilder out = new StringBuilder();
        while (t-- > 0) {
            int n = Integer.parseInt(br.readLine().trim());
            String s = br.readLine().trim();

            String best = s;
            int bestK = 1;
            for (int k = 1; k <= n; k++) {
                String tail = s.substring(k - 1);
                StringBuilder head = new StringBuilder(s.substring(0, k - 1));
                if ((n - k) % 2 == 0) head.reverse();
                String candidate = tail + head;
                if (candidate.compareTo(best) < 0) {
                    best = candidate;
                    bestK = k;
                }
            }

            out.append(best).append("\n").append(bestK).append("\n");
        }
        System.out.print(out);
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
        s = data[idx]; idx += 1

        best, best_k = s, 1
        for k in range(1, n + 1):
            head = s[:k - 1]
            tail = s[k - 1:]
            if (n - k) % 2 == 0:
                head = head[::-1]
            candidate = tail + head
            if candidate < best:
                best, best_k = candidate, k

        out.append(best)
        out.append(str(best_k))

    print("\n".join(out))

main()
```

No simulation of the sliding reversals appears anywhere in this solution, only the closed form rule discovered by tracing small cases and confirmed against direct simulation.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

With the sum of n bounded by 5000, an O(n squared) solution is already comfortably fast, at most around 25 million simple character operations in the worst single test case.

A further speedup is possible by comparing candidates incrementally, using the fact that consecutive values of k only shift the split point by one character, but given the constraints here that added complexity buys nothing beyond what the direct O(n squared) construction already provides.

> **Note**
> 
> Building each candidate as an actual new string, string concatenation included, is simplest to reason about and to verify against the brute force, which is exactly why it was kept over a more intricate incremental scheme.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for n up to 5000? |
|---|---|---|---|
| Literal simulation for every k | O(n^3) worst case | O(n) | No, too slow |
| Direct construction from the splitting rule | O(n^2) | O(n) | Yes, comfortably |

The gap comes entirely from replacing a repeated simulation with a single algebraic fact about where each character ends up, discovered by tracing a handful of small examples.

## Key Takeaways

## Key Takeaways

- A process repeated once per value of a parameter, each run costing O(n), is worth checking for a closed form before accepting an O(n) cost per run as final.
- Overlapping sliding operations often reduce to a simple split point plus a parity dependent flip, once traced carefully on small examples.
- Always verify a discovered pattern against literal simulation across many random cases before trusting it as the final solution, especially when the pattern was found by eyeballing a handful of traces.
- When multiple answers tie for best, only update the stored answer on a strict improvement, which naturally keeps the first, and therefore smallest, index that achieves it.

## Final Summary

## Final Summary

The sliding window reversal process for a fixed k always produces the same two piece shape: the substring from index k minus 1 onward leads, kept in its original order, followed by the first k minus 1 characters, reversed exactly when n minus k is even.

Building this candidate directly for every k from 1 to n, and keeping the lexicographically smallest one with the smallest k on ties, solves the problem in O(n squared) time with no simulation of the actual sliding reversals required.

---

The broader habit worth keeping is to trust small hand traces to reveal a hidden closed form behind a repeated process, then confirm that form rigorously against brute force before relying on it.

---

# Practice in the code editor

## Problem

Vasya has a string s of length n. He decides to modify it as follows:

- Pick an integer k with 1 <= k <= n.
- For i from 1 to n - k + 1, reverse the substring s[i .. i + k - 1] of the current string.

For example, if s = "qwer" and k = 2, the string goes through these transformations: qwer (original), wqer (after reversing the first substring of length 2), weqr (after reversing the second one) and werq (after reversing the last one). So the result for k = 2 is "werq".

Vasya wants to choose k so that the resulting string is lexicographically smallest among all choices of k. Among all such k, he wants the smallest one. Print the resulting string and this k.

A string a is lexicographically smaller than a string b of the same length if at the first position where they differ, a has the letter that comes earlier in the alphabet.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each test case takes two lines: the first contains an integer n, and the second contains the string s of n lowercase Latin letters.

Output format: for each test case print two lines: the lexicographically smallest string that can be obtained, and on the next line the smallest k that produces it.

## Examples

**Example 1**

```
Input:  t = 6, s = ["abab","qwerty","aaaaa","alaska","lfpbavjsm","p"]
Output: [["abab",1],["ertyqw",3],["aaaaa",1],["aksala",6],["avjsmbpfl",5],["p",1]]
```

For "abab": k = 1 and k = 3 give abab, and k = 2 and k = 4 give baba, so the answer is abab with the smallest k = 1. For "qwerty": k = 3 gives ertyqw, the smallest of the six results. For "aaaaa" every k gives aaaaa, so k = 1. For "p" only k = 1 exists.
**Example 2**

```
Input:  t = 1, n = 8, s = "dcbaefgh"
Output: ["aefghbcd",4]
```

With k = 4 the string becomes aefgh followed by the first three letters dcb in reversed order (bcd), giving aefghbcd, which is the smallest result.
**Example 3**

```
Input:  t = 1, n = 2, s = "ba"
Output: ["ab",2]
```

k = 1 leaves ba, while k = 2 reverses the whole string into ab.

## Constraints

- `1 <= t <= 5000`
- `1 <= n <= 5000`
- `s consists of lowercase Latin letters`
- `The sum of n over all test cases does not exceed 5000`

## Hints

<details><summary>Hint 1</summary>

Trace a small example, like the one in the statement, for several values of k, and write down the resulting string for each.

</details>

<details><summary>Hint 2</summary>

For every k, notice the result always splits into two clean pieces, one leading and one trailing.

</details>

<details><summary>Hint 3</summary>

Figure out exactly which index the split happens at, and whether it depends on k alone or something else too.

</details>

<details><summary>Hint 4</summary>

Check whether the trailing piece appears reversed or not, and see what that depends on, then verify your rule against a full simulation before trusting it.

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
        string s;
        cin >> s;
        // TODO: for each k from 1 to n, build the candidate string as
        // s[k-1:] followed by s[0:k-1], reversed when (n - k) is even,
        // and keep the lexicographically smallest one.
        cout << s << "\n" << 1 << "\n";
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
            // TODO: for each k from 1 to n, build the candidate string as
            // s[k-1:] followed by s[0:k-1], reversed when (n - k) is even,
            // and keep the lexicographically smallest one.
            System.out.println(s);
            System.out.println(1);
        }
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
        s = data[idx]; idx += 1
        # TODO: for each k from 1 to n, build the candidate string as
        # s[k-1:] followed by s[0:k-1], reversed when (n - k) is even,
        # and keep the lexicographically smallest one.
        out.append(s)
        out.append("1")
    print("\n".join(out))

main()

```

**javascript**

```javascript
const lines = require("fs").readFileSync("/dev/stdin", "utf8").split(/\s+/);
let idx = 0;
const t = Number(lines[idx++]);
const out = [];
for (let tc = 0; tc < t; tc++) {
  const n = Number(lines[idx++]);
  const s = lines[idx++];
  // TODO: for each k from 1 to n, build the candidate string as
  // s.slice(k-1) followed by s.slice(0, k-1), reversed when (n - k) is even,
  // and keep the lexicographically smallest one.
  out.push(s);
  out.push("1");
}
console.log(out.join("\n"));

```

## Sample test cases

**Test 1**

Input:

```
6
4
abab
6
qwerty
5
aaaaa
6
alaska
9
lfpbavjsm
1
p
```

Expected output:

```
abab
1
ertyqw
3
aaaaa
1
aksala
6
avjsmbpfl
5
p
1
```

