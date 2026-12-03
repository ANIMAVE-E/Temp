# A Trivial String Problem

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: strings, z-function · Category: Strings

> Answer range queries summing the maximum prefix-split count over every sub-length, using the Z-function and an expiring-interval maximum sweep.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1360e2-a-trivial-string-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1360e2-a-trivial-string-problem

## Problem Statement

Define f(t) as the maximum number of pieces a string t can be split into, where every piece is a non-empty prefix of t itself and the pieces concatenate back together to form t exactly. You are given a string s of length n and q queries. Each query gives two indices l and r, and asks for the sum of f applied to every prefix substring of the query range, that is the sum of f of s[l..j] for every j from l to r.

![Every piece in a valid split of t must itself be a prefix of t, and the pieces concatenate to rebuild t exactly.](../images/cf-1360e2-a-trivial-string-problem/1786229790388-338782141.png)

*Every piece in a valid split of t must itself be a prefix of t, and the pieces concatenate to rebuild t exactly.*

| Field | Detail |
|---|---|
| Problem Summary | For a range l, r, sum up f of the substring l to j, for every j from l to r, where f(t) is the maximum number of prefix-pieces t can be split into. |
| Input | Several test cases, each a string s and q queries, each query a pair l, r. |
| Output | For each query, the requested sum. |
| Constraints | n is up to 10 to the power 6, q is up to 100 per test case, the sum of n across all test cases is bounded by 10 to the power 6. |
| Requirements | Every piece in a split must be a genuine prefix of the string being split, and there must be at least 1 piece, matching the string itself trivially in the simplest case. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Z-function reachability combined with an expiring-interval maximum sweep. |
| Difficulty | Advanced |
| Tags | Strings, Z-Function |
| Interview Focus | Recognizing that a seemingly abstract splitting count reduces to a reachability recurrence driven entirely by the Z-function, then answering it efficiently by treating each position's reach as an expiring interval. |

---

## Understand the Problem

Every piece in a valid split must be a prefix of the whole string being split, which means every piece's very first character must equal the string's own first character. Working through small examples by hand shows that a piece of length L, starting at some position p, is valid exactly when the substring starting at p matches the string's own prefix of that same length L, character for character. This matching relationship is precisely what the Z-function measures for every starting position.

> **A Simple Way to Picture This**
> 
> Picture position 0 as a stamp. A piece starting at position p and having length L is valid only if pressing that same stamp down starting at position p produces an identical impression for L characters in a row. The Z-function tells us, for every position, exactly how many characters in a row that stamp still matches, which is exactly how far a piece starting there is allowed to reach.

---

## Understand with Examples

### Example: prefixes of aaaaa

For the string aaaaa, every single position matches the very first character, since every character is a. That means a piece can always be just 1 character long anywhere, so the greedy choice of splitting into single characters is always available. f of a is 1, f of aa is 2, f of aaa is 3, and so on, giving a sum of 1 plus 2 plus 3 plus 4 plus 5, which is 15, matching the known answer for this query.

![When every character matches the first one, splitting into single characters always gives the maximum count.](../images/cf-1360e2-a-trivial-string-problem/1786229792292-447341504.png)

*When every character matches the first one, splitting into single characters always gives the maximum count.*

### Example: prefixes of abaaba

For the string abaaba, position 0 holds a, position 1 holds b, which does not match a, so no piece can start exactly at position 1. Position 2 holds a again, matching, so a piece can start there. Working through this by hand, f of a is 1, f of ab is 1, since b cannot start a new piece the only option is treating the whole ab as one piece, and f of aba is 2, splitting as ab followed by a.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A piece of length L starting at position p is valid exactly when the Z-function value at p is at least L, since that is precisely what the Z-function measures, how far the match with the very start of the string extends.  
>   
> Observation 2: Define F of a length M, the maximum split count for the prefix of that length, using a recurrence, F of M equals 1 plus the best F of some earlier length cur, where cur is any position such that a piece from cur up to length M is valid, meaning the Z-function at cur reaches at least M minus cur.  
>   
> Observation 3: Every earlier position cur is a valid candidate for extending to length M only while cur plus its Z-function value stays at least M, so each position's usefulness naturally expires once M grows past that limit.  
>   
> Observation 4: Processing lengths M from 1 upward, and keeping track of the best available F value among all positions that have not yet expired, answers every F of M using a single sweep, since expired positions can simply be discarded and never reconsidered.

![Each earlier position stays useful only while its Z-function reach still covers the current length, exactly like an expiring interval.](../images/cf-1360e2-a-trivial-string-problem/1786229793881-317394911.png)

*Each earlier position stays useful only while its Z-function reach still covers the current length, exactly like an expiring interval.*

This means the whole problem reduces to one sweep per query, tracking the best still-valid earlier result using a structure that can report and expire maximum values efficiently.

---

## Brute Force Solution

A more roundabout way to solve this is to compute f for every individual prefix by trying every possible way to split it into pieces, checking each candidate piece against the actual definition directly.

### Step by step algorithm

- For each prefix length from l up to r, take the corresponding substring as its own standalone string t.
- For that string t, try every possible way to choose split points, checking at each candidate split point whether the piece up to that point is genuinely a prefix of t.
- Track the maximum number of pieces achieved across every valid way of splitting t.
- Add that maximum count to the running total for the query.

![Every prefix length is treated as its own string, and every possible way to split it is checked directly against the definition.](../images/cf-1360e2-a-trivial-string-problem/1786229795443-600443031.png)

*Every prefix length is treated as its own string, and every possible way to split it is checked directly against the definition.*

**python**

```python
def f_of(t):
    n = len(t)
    # dp[i] = max pieces to split t[0:i], dp[0] = 0
    NEG = float("-inf")
    dp = [NEG] * (n + 1)
    dp[0] = 0
    for i in range(1, n + 1):
        for start in range(i):
            length = i - start
            if t[start:i] == t[0:length] and dp[start] > NEG:
                dp[i] = max(dp[i], dp[start] + 1)
    return dp[n]


def query_sum(s, l, r):
    total = 0
    for j in range(l, r + 1):
        total += f_of(s[l - 1:j])
    return total
```

**java**

```java
// Conceptual only, checking every candidate split point against a direct
// substring comparison is far too slow to implement practically for large n.
```

### Why the code is written this way

- Every prefix length is handled as an entirely separate string, matching the problem's own definition of f exactly.
- Every possible split point is tried directly, comparing the candidate piece against the actual prefix it needs to match.
- The dynamic program tracks the best count reachable at each position, exactly following the definition of a maximal split.

---

## Analyze the Brute Force

This method is correct, since it directly checks every possible split point against the literal definition of a valid piece for every single prefix length.

> **Time and Space Complexity**
> 
> Time: O(n to the power 4) in the worst case across a full query range, since there are O(n) prefix lengths, each needing O(n) split points, each needing an O(n) substring comparison.  
> Space: O(n) for each individual dynamic program.

With n up to 10 to the power 6, this is unusably slow by many orders of magnitude. It is only useful here to confirm, on tiny hand-checked strings, that the Z-function based recurrence produces the exact same values.

---

## Optimize the Solution

Compute the Z-function of the query substring once. Then sweep through lengths M from 1 to the query length, maintaining a structure that always reports the best F value among positions whose reach still covers M, discarding positions the moment their reach falls behind.

- Compute the Z-function of the substring from l to r, treating it as its own standalone string.
- Maintain a max structure of candidate positions, each remembered together with its own F value and the length up to which it stays valid, position plus its Z-function reach.
- For each length M from 1 upward, discard any candidate whose valid reach has fallen below M, then read off the best remaining F value to compute F of M.
- Insert position M itself as a new candidate, valid up to M plus its own Z-function reach, and add F of M to the running total for the query.

---

## Optimized Solution

### Dry run for abaaba, query 1 to 6

The Z-function of abaaba gives reach values of 6 at position 0 by convention, 0 at position 1 since b does not match a, 3 at position 2 since aba matches the start of abaaba, 1 at position 3, 0 at position 4, and 1 at position 5. Sweeping through lengths 1 to 6 and always reading the best still-valid F value gives F values of 1, 1, 2, 3, 3, 4, summing to 14, matching the known answer for this query.

### Why This Works

Every valid piece starting at some position cur can only reach up to length cur plus its Z-function value, since that is the true extent of the match with the string's own start. Treating each position as a candidate that stays useful only within that reach, and always taking the best still-valid candidate when computing each new F of M, correctly captures every possible way of building up a maximal split, since no candidate is ever discarded before it stops being usable, and every discarded candidate could never have contributed to any later length anyway.

![A single sweep, discarding expired candidates and tracking the best remaining one, computes every F of M in the query range.](../images/cf-1360e2-a-trivial-string-problem/1786229796961-973449342.png)

*A single sweep, discarding expired candidates and tracking the best remaining one, computes every F of M in the query range.*

### Code walkthrough

**python**

```python
import heapq


def z_function(t):
    n = len(t)
    z = [0] * n
    if n == 0:
        return z
    z[0] = n
    l, r = 0, 0
    for i in range(1, n):
        if i < r:
            z[i] = min(r - i, z[i - l])
        while i + z[i] < n and t[z[i]] == t[i + z[i]]:
            z[i] += 1
        if i + z[i] > r:
            l, r = i, i + z[i]
    return z


def query_sum(s, l, r):
    t = s[l - 1:r]
    m = len(t)
    z = z_function(t)
    heap = [(0, m, 0)]  # (-Fvalue, expiry, position)
    total = 0
    for length in range(1, m + 1):
        while heap[0][1] < length:
            heapq.heappop(heap)
        neg_f, expiry, pos = heap[0]
        f_here = 1 + (-neg_f)
        total += f_here
        if length < m:
            heapq.heappush(heap, (-f_here, length + z[length], length))
    return total


def main():
    import sys
    data = sys.stdin.read().split("\n")
    idx = 0
    t_cases = int(data[idx]); idx += 1
    out = []
    for _ in range(t_cases):
        n, q = map(int, data[idx].split()); idx += 1
        s = data[idx]; idx += 1
        for _ in range(q):
            l, r = map(int, data[idx].split()); idx += 1
            out.append(str(query_sum(s, l, r)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// A direct translation of the Python approach: build the Z-function of the
// query substring, then sweep lengths while maintaining a max-heap of
// (Fvalue, expiry) pairs, discarding expired entries lazily.
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> zFunction(const string &t) {
    int n = t.size();
    vector<int> z(n, 0);
    if (n == 0) return z;
    z[0] = n;
    int l = 0, r = 0;
    for (int i = 1; i < n; i++) {
        if (i < r) z[i] = min(r - i, z[i - l]);
        while (i + z[i] < n && t[z[i]] == t[i + z[i]]) z[i]++;
        if (i + z[i] > r) { l = i; r = i + z[i]; }
    }
    return z;
}

long long querySum(const string &s, int l, int r) {
    string t = s.substr(l - 1, r - l + 1);
    int m = t.size();
    vector<int> z = zFunction(t);
    // max-heap of (Fvalue, expiry, position)
    priority_queue<pair<int, pair<int,int>>> heap;
    heap.push({0, {m, 0}});
    long long total = 0;
    for (int length = 1; length <= m; length++) {
        while (heap.top().second.first < length) heap.pop();
        int fHere = 1 + heap.top().first;
        total += fHere;
        if (length < m) heap.push({fHere, {length + z[length], length}});
    }
    return total;
}

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n, q;
        cin >> n >> q;
        string s;
        cin >> s;
        while (q--) {
            int l, r;
            cin >> l >> r;
            cout << querySum(s, l, r) << "\n";
        }
    }
    return 0;
}
```

---

## Further Optimization (If Possible)

Building the Z-function of the query substring already costs O(query length), and the sweep with a lazily expiring max structure processes each position a constant number of times overall, giving O(query length times log of query length) per query. Since q is capped at a small constant per test case and the sum of n is bounded, this comfortably fits within the time limit.

> **Why There Is Only One Real Rule Here**
> 
> Once the Z-function reachability recurrence is recognized, there is nothing left to simplify beyond efficiently answering the resulting expiring-maximum sweep, which is already close to the minimum work needed to process every length in the query range.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every split directly) | O(n to the power 4) per query range | O(n) | Correct, but far too slow beyond tiny strings. |
| Optimized (Z-function plus expiring max sweep) | O((query length) times log(query length)) per query | O(query length) | The expected answer, efficient enough given the small bound on the number of queries. |

---

## Key Takeaways

The core idea is recognizing that a piece's validity is entirely governed by the Z-function, which turns an abstract splitting count into a reachability recurrence, and that this recurrence can be answered efficiently by treating each earlier position as a candidate whose usefulness naturally expires.

### Common Mistakes

- Trying to recompute the Z-function or the whole dynamic program from scratch for every individual prefix length, instead of reusing one Z-function for the entire query range.
- Forgetting that a candidate position's usefulness expires once the current length exceeds its own reach, and continuing to consider expired candidates.
- Assuming a simple greedy, like always taking the shortest or longest valid piece, is optimal, when the true answer requires comparing against every currently valid candidate.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| l equals r | Only one term in the sum, f of that single character, which is always 1. |
| The whole query range is one repeated character | Every position matches the first character, so every length can split into all single characters, giving the maximum possible sum. |
| No character after the first ever matches it | Only the trivial single-piece split works for every length, giving a sum equal to the query length. |
| Very large query range | The Z-function and expiring max sweep still process the whole range in one pass, staying efficient. |

### Interview Tips

This problem rewards patiently deriving the exact condition for a valid piece, matching against the very definition of the Z-function, before attempting any optimization. Explaining clearly why each earlier position's usefulness has a natural expiry point, tied directly to its own Z-function value, shows a strong grasp of how string matching structures translate into algorithmic building blocks.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid recomputing the Z-function for every query, think about whether a single Z-function over the whole string, computed once, could be reused, being careful about how matches capped at a shorter query range differ from matches in the full string.  
>   
> If they say what if pieces did not need to start with the same first character restriction, think about how much of the reachability structure would break down without that anchor.  
>   
> If they say can queries also update characters in s, think about how much of the Z-function and the expiring max structure would need to be rebuilt after each update.

### Interview Follow up Questions

- How would you reuse a single Z-function computed on the whole string across multiple queries with different starting points l?
- Can you reconstruct the actual pieces of an optimal split, not just count them?
- How would the approach change if queries could also modify characters in s?
- What is the largest possible value of f of t for a string of length n, and what does that string look like?

### Pattern Connections

- Z-function based string matching, the same core technique used in a wide range of substring and prefix matching problems.
- Expiring interval maximum sweeps, the same pattern used in sliding window maximum and certain scheduling problems.
- Reachability style dynamic programs, where a position's usefulness is bounded by how far some underlying structure lets it reach forward.

> **Complexity Summary**
> 
> The optimized method runs in O((query length) times log(query length)) time and O(query length) space per query, using one Z-function computation and one expiring maximum sweep.

---

## Final Summary

- Pattern: Z-function reachability combined with an expiring-interval maximum sweep.
- Core Idea: a piece is valid exactly when the Z-function confirms a match with the string's own start, and each earlier position remains a useful candidate only while that match still reaches the current length.
- Time: O((query length) times log(query length)) for the optimized method. O(n to the power 4) for the brute force direct split search.
- Space: O(query length) for the optimized method, dominated by the Z-function array and the max structure.
- Most Important Observation: the whole splitting count problem reduces to a single reachability recurrence driven entirely by one Z-function.
- Interview Difficulty: hard, a strong test of connecting a classic string matching tool, the Z-function, to a non-obvious counting recurrence.
- One line memory trick: a position stays useful only while its Z-function reach still covers where you currently are.

---

# Practice in the code editor

## Problem

For a string t, let f(t) be the maximum number of parts t can be split into such that every part is a non-empty prefix of t. Formally, f(t) is the largest positive integer k such that there exist k prefixes p_1, p_2, ..., p_k of t (not necessarily distinct) with t = p_1 + p_2 + ... + p_k, where + means concatenation.

f(t) is always at least 1, because t itself is a prefix of t.

You are given a string s of length n consisting of lowercase English letters, and q queries. For the i-th query, given integers l_i and r_i, compute the sum of f(s[l_i..j]) over all j from l_i to r_i, where s[x..y] is the substring from position x to position y (1-indexed, inclusive).

Input format: the first line contains an integer t, the number of test cases. For each test case, the first line contains two integers n and q, the second line contains the string s, and each of the next q lines contains two integers l_i and r_i.

Output format: for each query print one line with the requested sum.

## Examples

**Example 1**

```
Input:  t = 1, s = "aaaaa", queries = [[1,5],[2,4]]
Output: 15
6
```

Every substring of a's of length L can be split into L copies of a, which is a prefix, so f equals the length. Query 1: 1 + 2 + 3 + 4 + 5 = 15. Query 2: the substrings from position 2 have lengths 1, 2, 3, so 1 + 2 + 3 = 6.
**Example 2**

```
Input:  t = 1, s = "abaaba", queries = [[1,6],[1,3],[2,6]]
Output: 14
4
7
```

Query 1: f(a) = 1, f(ab) = 1, f(aba) = 2 (ab + a), f(abaa) = 3 (ab + a + a), f(abaab) = 3 (ab + a + ab), f(abaaba) = 4 (ab + a + ab + a), total 14. Query 2: 1 + 1 + 2 = 4. Query 3: f(b) = f(ba) = f(baa) = 1, f(baab) = 2 (baa + b), f(baaba) = 2 (baa + ba), total 7.
**Example 3**

```
Input:  t = 1, s = "abcdef", queries = [[1,6],[3,5]]
Output: 6
3
```

All letters are distinct, so no substring can be split into more than one prefix and every f is 1: the sums are 6 and 3.

## Constraints

- `1 <= t <= 10^3`
- `1 <= n <= 10^6`
- `1 <= q <= 100`
- `1 <= l_i <= r_i <= n`
- `s consists of lowercase English letters`
- `The sum of n over all test cases does not exceed 10^6`

## Hints

<details><summary>Hint 1</summary>

A piece starting at some position is valid exactly when the Z-function at that position reaches far enough to match the string's own start.

</details>

<details><summary>Hint 2</summary>

Define F of a length M as the best split count for the prefix of that length. F of M depends only on earlier F values whose Z-function reach still covers M.

</details>

<details><summary>Hint 3</summary>

Sweep lengths from 1 upward, keeping a structure that reports the best still-valid earlier F value and discards positions once their reach falls behind.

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
        int n, q;
        cin >> n >> q;
        string s;
        cin >> s;
        while (q--) {
            int l, r;
            cin >> l >> r;

            // Write your solution here.
            // Build the Z-function of s[l-1..r-1], then sweep lengths with an expiring max structure.

        }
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
        int t = Integer.parseInt(sc.nextLine().trim());
        for (int tc = 0; tc < t; tc++) {
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int n = Integer.parseInt(st.nextToken());
            int q = Integer.parseInt(st.nextToken());
            String s = sc.nextLine();
            for (int i = 0; i < q; i++) {
                StringTokenizer qt = new StringTokenizer(sc.nextLine());
                int l = Integer.parseInt(qt.nextToken());
                int r = Integer.parseInt(qt.nextToken());

                // Write your solution here.
                // Build the Z-function of s[l-1..r-1], then sweep lengths with an expiring max structure.
            }
        }
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split("\n")
    idx = 0
    t_cases = int(data[idx]); idx += 1
    for _ in range(t_cases):
        n, q = map(int, data[idx].split()); idx += 1
        s = data[idx]; idx += 1
        for _ in range(q):
            l, r = map(int, data[idx].split()); idx += 1

            # Write your solution here.
            # Build the Z-function of s[l-1:r], then sweep lengths with an expiring max structure.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [n, q] = lines[idx++].split(' ').map(Number);
  const s = lines[idx++];
  for (let i = 0; i < q; i++) {
    const [l, r] = lines[idx++].split(' ').map(Number);

    // Write your solution here.
    // Build the Z-function of s.slice(l-1, r), then sweep lengths with an expiring max structure.
  }
}

```

## Sample test cases

**Test 1**

Input:

```
1
1 1
a
1 1
```

Expected output:

```
1
```
**Test 2**

Input:

```
1
5 2
aaaaa
1 5
2 4
```

Expected output:

```
15
6
```
**Test 3**

Input:

```
1
6 3
abaaba
1 6
1 3
2 6
```

Expected output:

```
14
4
7
```

