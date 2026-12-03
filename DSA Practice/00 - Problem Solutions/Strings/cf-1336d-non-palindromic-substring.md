# Non-Palindromic Substring

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: strings, hashing · Category: Strings

> Answer range queries summing every good window length, using run-length grouping, alternation breakpoints, and hashing to check the three structural cases.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1336d-non-palindromic-substring  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1336d-non-palindromic-substring

## Problem Statement

A string t is called k-good if it has at least one substring of length k that is not a palindrome. Define f(t) as the sum of every k for which t is k-good. Given a string s and several queries, each a pair of indices l and r, find f applied to the substring of s from l to r.

![A string is k-good whenever some window of length k inside it reads differently forward and backward.](../images/cf-1336d-non-palindromic-substring/1786229824334-751637589.png)

*A string is k-good whenever some window of length k inside it reads differently forward and backward.*

| Field | Detail |
|---|---|
| Problem Summary | For each query substring, sum every window length k for which some length-k window inside it is not a palindrome. |
| Input | Several test cases, each a string s and q queries, each query a pair of indices l and r. |
| Output | For each query, the value of f for that substring. |
| Constraints | n is up to 2 times 10 to the power 5, q is up to 2 times 10 to the power 5, the sums of n and q across all test cases are each bounded by 2 times 10 to the power 5. |
| Requirements | Length 1 windows are always palindromes, a single character always reads the same both ways, so k equal to 1 is never counted. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Case split driven by run-length structure, alternating structure, and a whole-range palindrome check. |
| Difficulty | Advanced |
| Tags | Strings, Hashing |
| Interview Focus | Discovering, through careful small examples, that almost every window length is automatically good, except in a small number of highly structured special cases. |

---

## Understand the Problem

If a substring is not made of highly repetitive structure, intuition suggests that almost any window length should have at least one non-palindromic window somewhere inside it. The real question is exactly which structures manage to make every single window of some particular length come out as a palindrome, since those are the only lengths that end up excluded from the sum.

> **A Simple Way to Picture This**
> 
> Think of sliding a window of a fixed length across the substring, one step at a time, checking each position for whether it reads the same forward and backward. Most of the time, at least one position along the way breaks symmetry. The rare exception is when the substring itself is built from a repeating pattern so simple that every single window position happens to stay perfectly symmetric no matter where you look.

---

## Understand with Examples

### Example: aaab

Length 2 windows are aa, aa, ab, and ab breaks symmetry, so length 2 is good. Length 3 windows are aaa and aab, and aab breaks symmetry, so length 3 is good. Length 4 is just the whole string aaab itself, which is not a palindrome, so length 4 is good too. Adding 2 plus 3 plus 4 gives 9.

![Most window lengths in a typical string are good, since some position along the slide breaks symmetry.](../images/cf-1336d-non-palindromic-substring/1786229826362-709074537.png)

*Most window lengths in a typical string are good, since some position along the slide breaks symmetry.*

### Example: pqp

This entire string is itself a palindrome, p q p reads the same both ways. Length 2 windows are pq and qp, and pq breaks symmetry, so length 2 is good. Length 3 has only one window, the whole string itself, which is a palindrome, so length 3 is not good. The total is just 2.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: If the whole substring is a single repeated character, every window of every length is trivially a palindrome, so nothing is ever good, and the total is 0.  
>   
> Observation 2: If the whole substring strictly alternates between exactly two different characters, every window of odd length is automatically a palindrome, since alternating patterns of odd length always read the same both ways, while every window of even length always breaks symmetry.  
>   
> Observation 3: In every other case, it turns out that every window length from 2 up to one less than the substring's own length is always good, and the only length that might fail is the very last one, the length of the whole substring itself, which fails exactly when the whole substring happens to be a palindrome.  
>   
> Observation 4: These three cases are exhaustive and mutually exclusive once checked in the right order, single repeated character first, then strict two character alternation, then the general case with only the whole-string check remaining.

![Three structural checks, single character, strict alternation, and a whole-range palindrome test, decide the entire sum.](../images/cf-1336d-non-palindromic-substring/1786229828146-672207217.png)

*Three structural checks, single character, strict alternation, and a whole-range palindrome test, decide the entire sum.*

This means the whole problem reduces to identifying which of these three structural cases a query substring falls into, each answerable quickly using precomputed structure.

---

## Brute Force Solution

A more roundabout way to solve this is to check every possible window length directly, sliding a window of that length across the substring and testing every single position for whether it forms a palindrome.

### Step by step algorithm

- For the query substring, try every window length k from 2 up to the substring's own length.
- For each k, slide a window of that length across the substring, checking every position for whether it reads the same forward and backward.
- If any position breaks symmetry, add k to the running total for this query.
- Continue through every possible k, then report the accumulated total.

![Every window length is checked directly, sliding across every possible starting position and testing for symmetry.](../images/cf-1336d-non-palindromic-substring/1786229829798-720283569.png)

*Every window length is checked directly, sliding across every possible starting position and testing for symmetry.*

**python**

```python
def is_palindrome(w):
    return w == w[::-1]


def f_of(t):
    n = len(t)
    total = 0
    for k in range(2, n + 1):
        good = False
        for i in range(n - k + 1):
            if not is_palindrome(t[i:i + k]):
                good = True
                break
        if good:
            total += k
    return total
```

**java**

```java
// Conceptual only, sliding a window and checking every position directly
// for every possible length is far too slow for the given constraints.
```

### Why the code is written this way

- Every window length is tried directly, matching the problem's own definition of k-good exactly.
- The scan for a given length stops the moment a non-palindromic window is found, since only existence matters.
- The total accumulates exactly the lengths confirmed to be good, nothing else.

---

## Analyze the Brute Force

This method is correct, since it directly tests every window of every possible length against the literal palindrome definition.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the worst case for a single query, since there are O(n) lengths, each needing O(n) window positions, each needing an O(n) comparison.  
> Space: O(1) extra beyond the substring itself.

With n and q both up to 2 times 10 to the power 5, this is unusably slow. It is only useful here to confirm the three-case structural rule on small hand-checked strings.

---

## Optimize the Solution

Precompute three pieces of structure over the whole string once: which positions belong to the same run of a single repeated character, which positions belong to the same maximal run of strict two character alternation, and a hashing structure that can check whether any given range is a palindrome in constant time. Each query then only needs a few quick lookups.

- Build a run identifier array where consecutive equal characters share the same identifier, letting a single-character range be detected by comparing identifiers at the two ends.
- Build a breakpoint array marking every position where the strict two-character-apart pattern fails, letting a genuine alternating range be detected by checking that no breakpoint falls inside it.
- Build forward and reverse polynomial hashes of the string, letting any range be checked for being a palindrome in constant time.
- For each query, check single character first, then alternation, then fall back to the general formula with the whole-range palindrome correction.

---

## Optimized Solution

### Dry run for pqpcc, query 1 to 5

The full range is not a single repeated character, and it does not strictly alternate between two characters throughout, since cc breaks that pattern. So the general formula applies: the sum of every k from 2 to 5 is 2 plus 3 plus 4 plus 5, which is 14. Checking whether the whole range pqpcc is itself a palindrome, it is not, so no correction is needed, and the answer stays 14, matching the known result.

### Why This Works

Every window shorter than the full substring, aside from the two special repetitive structures, always has enough room for some position to break symmetry, since true palindromic behavior at every single position within a range that is neither constant nor strictly alternating would force an extremely rigid structure that cannot actually occur. The only length left exposed to failure is the full length itself, since there is only one window of that size to check, and it fails exactly when that one window happens to be a palindrome.

![Checking the three structural cases in order, backed by run identifiers, breakpoints, and hashing, answers every query in constant time after linear preprocessing.](../images/cf-1336d-non-palindromic-substring/1786229831481-800610866.png)

*Checking the three structural cases in order, backed by run identifiers, breakpoints, and hashing, answers every query in constant time after linear preprocessing.*

### Code walkthrough

**python**

```python
MOD = (1 << 61) - 1
BASE = 131542391


def build(s):
    n = len(s)
    run_id = [0] * n
    for i in range(1, n):
        run_id[i] = run_id[i - 1] + (1 if s[i] != s[i - 1] else 0)
    next_break = [n] * (n + 2)
    for i in range(n - 1, 1, -1):
        next_break[i] = i if s[i] != s[i - 2] else next_break[i + 1]
    power = [1] * (n + 1)
    for i in range(1, n + 1):
        power[i] = power[i - 1] * BASE % MOD
    fwd = [0] * (n + 1)
    for i in range(n):
        fwd[i + 1] = (fwd[i] * BASE + ord(s[i]) + 1) % MOD
    rev_s = s[::-1]
    rev = [0] * (n + 1)
    for i in range(n):
        rev[i + 1] = (rev[i] * BASE + ord(rev_s[i]) + 1) % MOD
    return run_id, next_break, power, fwd, rev, n


def range_hash(h, power, l, r):
    return (h[r + 1] - h[l] * power[r - l + 1]) % MOD


def is_palindrome_range(power, fwd, rev, n, l, r):
    a, b = n - 1 - r, n - 1 - l
    return range_hash(fwd, power, l, r) == range_hash(rev, power, a, b)


def f_query(s, run_id, next_break, power, fwd, rev, n, l, r):
    length = r - l + 1
    if run_id[l] == run_id[r]:
        return 0
    alternating = s[l] != s[l + 1] and (l + 2 > n - 1 or next_break[l + 2] > r)
    if alternating:
        return sum(k for k in range(2, length + 1) if k % 2 == 0)
    total = length * (length + 1) // 2 - 1
    if is_palindrome_range(power, fwd, rev, n, l, r):
        total -= length
    return total
```

**java**

```java
// A direct translation of the Python approach: build run identifiers,
// breakpoints, and forward/reverse polynomial hashes once, then answer
// each query with the three-case check.
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
using u64 = unsigned long long;
const u64 MOD = (1ULL << 61) - 1;
const u64 BASE = 131542391;

u64 mulmod(u64 a, u64 b) {
    __uint128_t r = (__uint128_t)a * b;
    return (u64)(r % MOD);
}

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n, q;
        cin >> n >> q;
        string s;
        cin >> s;
        vector<int> runId(n, 0);
        for (int i = 1; i < n; i++) runId[i] = runId[i - 1] + (s[i] != s[i - 1]);
        vector<int> nextBreak(n + 2, n);
        for (int i = n - 1; i >= 2; i--) nextBreak[i] = (s[i] != s[i - 2]) ? i : nextBreak[i + 1];
        vector<u64> power(n + 1), fwd(n + 1, 0), rev(n + 1, 0);
        power[0] = 1;
        for (int i = 1; i <= n; i++) power[i] = mulmod(power[i - 1], BASE);
        for (int i = 0; i < n; i++) fwd[i + 1] = (mulmod(fwd[i], BASE) + s[i] + 1) % MOD;
        string rs(s.rbegin(), s.rend());
        for (int i = 0; i < n; i++) rev[i + 1] = (mulmod(rev[i], BASE) + rs[i] + 1) % MOD;
        auto rangeHash = [&](vector<u64> &h, int l, int r) {
            u64 sub = mulmod(h[l], power[r - l + 1]);
            return (h[r + 1] + MOD - sub) % MOD;
        };
        auto isPal = [&](int l, int r) {
            int a = n - 1 - r, b = n - 1 - l;
            return rangeHash(fwd, l, r) == rangeHash(rev, a, b);
        };
        while (q--) {
            int l, r;
            cin >> l >> r;
            l--; r--;
            long long length = r - l + 1;
            long long ans;
            if (runId[l] == runId[r]) {
                ans = 0;
            } else {
                bool alternating = (s[l] != s[l + 1]) && (l + 2 > n - 1 || nextBreak[l + 2] > r);
                if (alternating) {
                    ans = 0;
                    for (long long k = 2; k <= length; k += 2) ans += k;
                } else {
                    ans = length * (length + 1) / 2 - 1;
                    if (isPal(l, r)) ans -= length;
                }
            }
            cout << ans << "\n";
        }
    }
    return 0;
}
```

---

## Further Optimization (If Possible)

Building the run identifiers, breakpoints, and hash arrays each cost O(n) once per string. Every query is then answered using only a constant number of array lookups and hash comparisons, plus the alternating case sum which can also be computed with a direct formula instead of a loop. This gives O(n plus q) overall per test case, which comfortably fits within the given limits.

> **Why There Is Only One Real Rule Here**
> 
> The three structural cases are exhaustive and cover every possible query substring exactly once. There is nothing left to search for beyond identifying which case applies and, in the general case, checking a single whole-range palindrome condition.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every window length directly) | O(n cubed) per query | O(1) extra | Correct, but far too slow beyond tiny strings. |
| Optimized (structural cases plus hashing) | O(n) preprocessing, O(1) per query | O(n) | The expected answer, linear preprocessing with constant time queries. |

---

## Key Takeaways

The core idea is that only two forms of extreme repetition, a single repeated character or a strict two character alternation, can force an entire window length to fail everywhere, and outside of those two cases the only remaining risk is the full substring itself happening to be a palindrome.

### Common Mistakes

- Assuming the only special case is the whole substring being a palindrome, and missing the strict alternating case entirely, which excludes many more lengths at once, not just the largest one.
- Checking alternation using an adjacent-difference rule that accidentally depends on characters outside the query range, instead of a rule based purely on breakpoints that lie strictly inside the range.
- Forgetting that length 1 is never counted, since a single character is always a palindrome by definition.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Entire query range is one repeated character | Every length fails, answer is 0. |
| Entire query range strictly alternates between two characters | Every odd length fails, every even length succeeds. |
| Query range is a palindrome but not constant or alternating | Every length from 2 up to one less than the range length succeeds, only the full length fails. |
| Query range of length 2 with two different characters | Always succeeds, since a 2 character window with different characters can never be a palindrome. |

### Interview Tips

This problem rewards patiently testing small hand-picked examples, single character strings, alternating strings, and ordinary palindromes and non-palindromes, before committing to a general rule. Explaining clearly why alternating structure specifically breaks every odd length, not just the full length, shows a deeper structural understanding than only checking the whole-string palindrome condition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid hashing entirely, think about whether Manacher's algorithm could answer the whole-range palindrome check instead, trading one classic string technique for another.  
>   
> If they say what if the alphabet only had one letter available, think about how the single character case would then apply to every possible query.  
>   
> If they say can queries also modify characters in s, think about how much of the run identifiers, breakpoints, and hash structure would need to be rebuilt after each update.

### Interview Follow up Questions

- How would you verify the whole-range palindrome check using Manacher's algorithm instead of hashing?
- How would you support point updates to s alongside the range queries?
- Can you prove rigorously why a substring that is neither constant nor strictly alternating can never have every window of some fixed length come out as a palindrome?
- What would change if palindromes were instead defined ignoring character case or ignoring certain characters entirely?

### Pattern Connections

- Run-length style grouping, used here to detect single-character ranges in constant time.
- Polynomial string hashing, used to check palindrome equality across arbitrary ranges in constant time.
- Problems where an abstract combinatorial condition collapses into a small, exhaustive set of highly structured special cases.

> **Complexity Summary**
> 
> The optimized method runs in O(n) preprocessing time and O(1) time per query, using run identifiers, alternation breakpoints, and forward and reverse polynomial hashes.

---

## Final Summary

- Pattern: structural case split backed by run-length grouping and hashing.
- Core Idea: only a single repeated character or a strict two character alternation can fail an entire window length everywhere, and otherwise only the full substring's own palindrome status matters.
- Time: O(n) preprocessing and O(1) per query for the optimized method. O(n cubed) per query for the brute force window check.
- Space: O(n) for the run identifiers, breakpoints, and hash arrays.
- Most Important Observation: strict two-character alternation excludes every odd window length at once, not just the full length, which is easy to overlook.
- Interview Difficulty: hard, a strong test of exhaustively characterizing every special case before trusting a general formula.
- One line memory trick: constant means always 0, alternating means only even lengths count, everything else is the full triangular sum minus the full length if it happens to be a palindrome.

---

# Practice in the code editor

## Problem

A string t is said to be k-good if there exists at least one substring of length k of t which is not a palindrome. Let f(t) denote the sum of all values of k such that the string t is k-good, where k ranges over 1 to |t|.

A substring is a contiguous part of a string, and a palindrome is a string that reads the same forward and backward. If t has no k for which it is k-good, then f(t) = 0.

You are given a string s of length n. You have to answer q queries: given l and r (l < r), find the value of f(s_l s_(l+1) ... s_r).

Input format: the first line contains an integer t, the number of test cases. For each test case, the first line contains two integers n and q, the second line contains the string s of n lowercase English letters, and each of the next q lines contains two integers l and r.

Output format: for each query print one line with the value f(s_l ... s_r).

## Examples

**Example 1**

```
Input:  t = 1, s = "aaab", queries = [[1,4],[1,3],[3,4],[2,4]]
Output: 9
0
2
5
```

Query 1: for aaab, every substring of length 1 is a palindrome, but ab, aab and aaab are not palindromes, so aaab is 2-good, 3-good and 4-good and f = 2 + 3 + 4 = 9. Query 2: aaa has only palindromic substrings, so f = 0. Query 3: ab is 2-good, f = 2. Query 4: aab is 2-good (ab) and 3-good, f = 2 + 3 = 5.
**Example 2**

```
Input:  t = 1, s = "abc", queries = [[1,3],[1,2]]
Output: 5
2
```

abc is 2-good (ab) and 3-good (abc is not a palindrome), so f = 5. ab is 2-good, so f = 2.

## Constraints

- `1 <= t <= 2 * 10^4`
- `2 <= n <= 2 * 10^5`
- `1 <= q <= 2 * 10^5`
- `1 <= l < r <= n`
- `s consists of lowercase English letters`
- `The sum of n and the sum of q over all test cases do not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

A single repeated character never has any good length, since every window is trivially a palindrome.

</details>

<details><summary>Hint 2</summary>

A strict two-character alternating pattern makes every odd length fail and every even length succeed, since odd-length alternating windows always read the same both ways.

</details>

<details><summary>Hint 3</summary>

Outside of those two cases, every length except possibly the full range length succeeds. Check whether the full range itself is a palindrome using hashing.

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

        // Write your solution here.
        // Build run identifiers, alternation breakpoints, and forward/reverse hashes.

        while (q--) {
            int l, r;
            cin >> l >> r;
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

            // Write your solution here.
            // Build run identifiers, alternation breakpoints, and forward/reverse hashes.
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
    t = int(data[idx]); idx += 1
    for _ in range(t):
        n, q = map(int, data[idx].split()); idx += 1
        s = data[idx]; idx += 1

        # Write your solution here.
        # Build run identifiers, alternation breakpoints, and forward/reverse hashes.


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

  // Write your solution here.
  // Build run identifiers, alternation breakpoints, and forward/reverse hashes.
}

```

## Sample test cases

**Test 1**

Input:

```
1
4 4
aaab
1 4
1 3
3 4
2 4
```

Expected output:

```
9
0
2
5
```
**Test 2**

Input:

```
1
3 2
abc
1 3
1 2
```

Expected output:

```
5
2
```
**Test 3**

Input:

```
1
5 4
pqpcc
1 5
4 5
1 3
2 4
```

Expected output:

```
14
0
2
5
```
**Test 4**

Input:

```
1
2 1
aa
1 2
```

Expected output:

```
0
```
**Test 5**

Input:

```
1
12 1
steponnopets
1 12
```

Expected output:

```
65
```

