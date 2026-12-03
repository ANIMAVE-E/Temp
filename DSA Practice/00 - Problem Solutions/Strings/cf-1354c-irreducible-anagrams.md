# Irreducible Anagrams

Difficulty: **Advanced** · Level 1 · 9 min read · Tags: strings, prefix-sums · Category: Strings

> Answer range queries about whether a substring has an irreducible anagram, using prefix letter counts and a small exhaustive rule.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1354c-irreducible-anagrams  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1354c-irreducible-anagrams

## Problem Statement

Two strings s and t are anagrams of each other if rearranging s's letters can produce t. Given that s and t are anagrams, t is called a reducible anagram of s if s and t can each be split into the same number of pieces, at least 2 pieces, so that piece i of s and piece i of t are themselves anagrams of each other, for every piece. If no such split exists, t is an irreducible anagram of s. You are given a string s and several queries, each asking about the substring from index l to index r. For each query, decide whether that substring has at least one irreducible anagram.

![Splitting both strings into matching, piece by piece anagram blocks makes an anagram reducible.](../images/cf-1354c-irreducible-anagrams/1786229755995-182499929.png)

*Splitting both strings into matching, piece by piece anagram blocks makes an anagram reducible.*

| Field | Detail |
|---|---|
| Problem Summary | For each query substring, decide whether it has at least one anagram that cannot be split into 2 or more pieces where each piece matches an equivalent anagram piece. |
| Input | A string s, then q queries, each a pair of indices l and r describing a substring. |
| Output | For each query, Yes if the substring has an irreducible anagram, No otherwise. |
| Constraints | The length of s is up to 2 times 10 to the power 5, q is up to 10 to the power 5. |
| Requirements | A split needs at least 2 non-empty pieces on each side, matched piece by piece as anagrams of each other. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prefix character counting with a small fixed decision rule. |
| Difficulty | Advanced |
| Tags | Strings, Prefix Sums |
| Interview Focus | Proving, through small hand-worked examples, that a seemingly abstract splitting condition collapses into checking just the substring's endpoints and how many distinct letters it uses. |

---

## Understand the Problem

Any string is always trivially a reducible anagram of itself when it has length 2 or more, since it can always be split into individual single characters, and each single character piece is obviously an anagram of itself. So the real question is never about the string equalling itself, it is about whether some other rearrangement of the same letters manages to avoid every possible matching split.

> **A Simple Way to Picture This**
> 
> Think of the substring as a train of letter-cars. A split cuts the train into consecutive sections. Two trains, s and t, are matched section by section, and a split works if every pair of matching sections carries exactly the same letters, just possibly shuffled within that section. We want to know if there is some way to shuffle the whole train so that no matter where you try to cut both trains into two or more matching sections, at least one pair of sections always disagrees.

---

## Understand with Examples

### Example: aaa

Every letter here is a. Any anagram of aaa is just aaa itself, since there is nothing to rearrange. That single anagram is always reducible, split it into a, a, a, three pieces that trivially match. Since the only possible anagram is always reducible, aaa has no irreducible anagram at all, the answer is No.

![A string made of a single repeated letter only ever has itself as an anagram, and that is always reducible.](../images/cf-1354c-irreducible-anagrams/1786229757921-217846923.png)

*A string made of a single repeated letter only ever has itself as an anagram, and that is always reducible.*

### Example: abca

This substring uses three distinct letters, a, b, and c, even though it starts and ends with the same letter, a. It turns out that whenever three or more distinct letters are present, some rearrangement always manages to avoid every possible matching split, so abca does have an irreducible anagram, and the answer is Yes.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A substring of length 1 always counts as having an irreducible anagram, since a split needs at least 2 non-empty pieces, which is impossible for a single character.  
>   
> Observation 2: If the first and last letters of the substring are different, we can always build an irreducible anagram, informally by keeping the two ends mismatched under any possible split so that at least one side's letters can never line up correctly.  
>   
> Observation 3: If the first and last letters are the same, but the substring uses three or more distinct letters overall, there is still enough variety in the middle to construct an irreducible anagram.  
>   
> Observation 4: The only remaining case, first and last letters equal, and at most two distinct letters used anywhere in the whole substring, is exactly when every possible anagram turns out to always be reducible, since there simply is not enough variety to ever break every possible split.

![Three simple checks, matching endpoints, distinct letter count, and length, together decide the whole answer.](../images/cf-1354c-irreducible-anagrams/1786229759552-648818348.png)

*Three simple checks, matching endpoints, distinct letter count, and length, together decide the whole answer.*

This means the whole problem reduces to counting distinct letters in a range and comparing two specific characters, both of which can be answered quickly using precomputed prefix counts.

---

## Brute Force Solution

A more roundabout way to solve this is to generate every distinct anagram of the query substring, and for each one, check every possible way to split both the original substring and that anagram into matching pieces, to see if any anagram survives every split attempt without ever matching up.

### Step by step algorithm

- For the query substring, generate every distinct rearrangement of its letters.
- For each rearrangement, try every possible way to cut both the original substring and the rearrangement into two or more matching, non-empty sections.
- If some rearrangement has no split that makes every section pair anagrams of each other, that rearrangement is an irreducible anagram, so the answer is Yes.
- If every rearrangement has at least one working split, the answer is No.

![Every rearrangement is checked against every possible split, searching for one that never lines up correctly.](../images/cf-1354c-irreducible-anagrams/1786229761287-10277015.png)

*Every rearrangement is checked against every possible split, searching for one that never lines up correctly.*

**python**

```python
from itertools import permutations, combinations
from collections import Counter


def is_reducible(s, t):
    n = len(s)
    if n < 2:
        return False
    positions = list(range(1, n))
    for r in range(1, n):
        for cuts in combinations(positions, r):
            bounds = (0,) + cuts + (n,)
            ok = True
            for i in range(len(bounds) - 1):
                sp = s[bounds[i]:bounds[i + 1]]
                tp = t[bounds[i]:bounds[i + 1]]
                if Counter(sp) != Counter(tp):
                    ok = False
                    break
            if ok:
                return True
    return False


def has_irreducible_anagram(s):
    if len(s) == 1:
        return True
    for perm in set(permutations(s)):
        t = "".join(perm)
        if not is_reducible(s, t):
            return True
    return False
```

**java**

```java
// Conceptual only, generating every permutation and every possible split
// is far too slow to implement practically beyond a handful of characters.
```

### Why the code is written this way

- Every distinct rearrangement of the substring's letters is considered as a candidate irreducible anagram.
- Every possible way to cut both strings into matching sections is tried directly, using the exact definition from the problem statement.
- A candidate is confirmed irreducible only once every possible split has been ruled out.

---

## Analyze the Brute Force

This method is correct, since it directly checks the exact definitions of anagram, split, and reducibility given in the problem statement.

> **Time and Space Complexity**
> 
> Time: factorial in the substring length just to enumerate anagrams, multiplied by exponentially many possible splits for each one.  
> Space: also factorial, to store the distinct rearrangements being checked.

With substring lengths up to 2 times 10 to the power 5, and up to 10 to the power 5 queries, this approach is unusable beyond strings of a handful of characters. It is only useful here for confirming, on tiny hand checked cases, the small set of rules the optimized solution relies on.

---

## Optimize the Solution

Instead of generating anagrams and splits, use the three rules discovered by hand: a length 1 substring is always Yes, a substring whose first and last letters differ is always Yes, a substring using three or more distinct letters is always Yes, and everything else, meaning the first and last letters match and at most two distinct letters are used, is always No. Distinct letter counts inside any range can be answered quickly using 26 prefix count arrays, one per letter of the alphabet.

- Precompute, for each of the 26 letters, a running prefix count of how many times that letter has appeared up to every position in s.
- For a query l, r, if l equals r, answer Yes immediately.
- Otherwise, use the prefix counts to find how many distinct letters appear between l and r. If that count is 3 or more, answer Yes.
- Otherwise, compare the letters at position l and position r directly. Answer Yes if they differ, No if they match.

---

## Optimized Solution

### Dry run for aabbbbbbc, query 2 to 4

The substring from position 2 to position 4 is abb. The length is more than 1. Checking distinct letters in this range using the prefix counts finds exactly 2 distinct letters, a and b, so the 3 or more rule does not apply. Comparing the endpoints, position 2 holds a and position 4 holds b, which differ. So the answer is Yes, matching the expected result.

### Why This Works

The three rules cover every possible situation completely and without overlap. A length 1 substring can never be split at all, so it is automatically Yes. Once length is at least 2, either the substring has 3 or more distinct letters, in which case there is always enough variety to build an irreducible anagram, or it has at most 2 distinct letters, in which case the only thing that can save it from being fully reducible is having different letters at its two ends. Checking distinct letter counts through prefix sums, and comparing exactly two characters directly, answers every query in constant time after linear preprocessing.

![Prefix counts for all 26 letters, checked once per query, replace generating any anagrams or splits at all.](../images/cf-1354c-irreducible-anagrams/1786229762846-543923314.png)

*Prefix counts for all 26 letters, checked once per query, replace generating any anagrams or splits at all.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split("\n")
    idx = 0
    s = data[idx]; idx += 1
    n = len(s)
    prefix = [[0] * 26 for _ in range(n + 1)]
    for i, ch in enumerate(s):
        for c in range(26):
            prefix[i + 1][c] = prefix[i][c]
        prefix[i + 1][ord(ch) - 97] += 1
    q = int(data[idx]); idx += 1
    out = []
    for _ in range(q):
        l, r = map(int, data[idx].split()); idx += 1
        if l == r:
            out.append("Yes")
            continue
        distinct = 0
        for c in range(26):
            if prefix[r][c] - prefix[l - 1][c] > 0:
                distinct += 1
        if distinct >= 3:
            out.append("Yes")
        else:
            out.append("Yes" if s[l - 1] != s[r - 1] else "No")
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
        String s = sc.nextLine();
        int n = s.length();
        int[][] prefix = new int[n + 1][26];
        for (int i = 0; i < n; i++) {
            for (int c = 0; c < 26; c++) prefix[i + 1][c] = prefix[i][c];
            prefix[i + 1][s.charAt(i) - 'a']++;
        }
        int q = Integer.parseInt(sc.nextLine().trim());
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < q; i++) {
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int l = Integer.parseInt(st.nextToken());
            int r = Integer.parseInt(st.nextToken());
            if (l == r) { sb.append("Yes\n"); continue; }
            int distinct = 0;
            for (int c = 0; c < 26; c++) if (prefix[r][c] - prefix[l - 1][c] > 0) distinct++;
            if (distinct >= 3) sb.append("Yes\n");
            else sb.append(s.charAt(l - 1) != s.charAt(r - 1) ? "Yes\n" : "No\n");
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
    string s;
    cin >> s;
    int n = s.size();
    vector<array<int, 26>> prefix(n + 1);
    prefix[0].fill(0);
    for (int i = 0; i < n; i++) {
        prefix[i + 1] = prefix[i];
        prefix[i + 1][s[i] - 'a']++;
    }
    int q;
    cin >> q;
    while (q--) {
        int l, r;
        cin >> l >> r;
        if (l == r) { cout << "Yes\n"; continue; }
        int distinct = 0;
        for (int c = 0; c < 26; c++) if (prefix[r][c] - prefix[l - 1][c] > 0) distinct++;
        if (distinct >= 3) cout << "Yes\n";
        else cout << (s[l - 1] != s[r - 1] ? "Yes\n" : "No\n");
    }
    return 0;
}
```

---

## Further Optimization (If Possible)

Building the prefix counts already costs O(n times 26), and each query is answered in O(26) time by scanning the fixed alphabet size. With n and q both up to roughly 2 times 10 to the power 5, this comfortably fits within the time limit, since 26 is a small constant.

> **Why There Is Only One Real Rule Here**
> 
> The three cases, length 1, differing endpoints, and 3 or more distinct letters, are exhaustive and mutually exclusive once ordered correctly. There is nothing left to combine or simplify beyond checking them in sequence.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (generate anagrams and splits) | Factorial in substring length | Factorial in substring length | Correct, but completely infeasible beyond a handful of characters. |
| Optimized (prefix counts plus endpoint check) | O(n times 26 + q times 26) | O(n times 26) | The expected answer, linear preprocessing with constant time queries. |

---

## Key Takeaways

The core idea is that a question phrased in terms of an abstract splitting property collapses, after enough hand-worked small examples, into checking just three simple facts about a substring, its length, its two endpoints, and how many distinct letters it contains.

### Common Mistakes

- Assuming that differing endpoints alone determine the answer, without realizing that having 3 or more distinct letters also guarantees Yes even when the endpoints match, as seen in the abca example.
- Forgetting the length 1 special case, where no split is even possible.
- Recomputing distinct letter counts for every query from scratch, instead of reusing precomputed prefix counts.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| l equals r | Always Yes, since a split needs at least 2 pieces. |
| Substring is one repeated letter, length 2 or more | Always No, endpoints match and only 1 distinct letter is present. |
| Endpoints match, but a third distinct letter appears in the middle | Yes, since 3 or more distinct letters guarantees an irreducible anagram. |
| Endpoints differ | Always Yes, regardless of how many distinct letters are used. |

### Interview Tips

This problem rewards patiently working through tiny hand examples, like aaa, ab, and aba, before attempting to generalize. Explaining clearly why 3 or more distinct letters always guarantees an irreducible anagram, even when the endpoints happen to match, shows a deeper understanding than only checking the endpoints.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you construct an explicit irreducible anagram, not just decide Yes or No, think about swapping the first character with the first later position that differs from it.  
>   
> If they say what if queries could also update characters in s, think about whether the prefix count arrays could be replaced with a data structure supporting fast updates, like a Fenwick tree per letter.  
>   
> If they say can you handle an alphabet larger than 26 letters, think about how the distinct count check would need to scale with alphabet size.

### Interview Follow up Questions

- How would you construct one explicit irreducible anagram, rather than only answering Yes or No?
- How would you support point updates to s alongside the range queries?
- What would change if the alphabet had more than 26 distinct letters?
- Can you prove rigorously why exactly 2 distinct letters with matching endpoints is the only losing case?

### Pattern Connections

- Prefix sum and prefix count techniques, used here across 26 parallel arrays, one per letter.
- Problems where an abstract combinatorial property is shown, through careful casework, to reduce to a small fixed set of checkable conditions.
- Range query problems that answer each query in constant time after linear preprocessing.

> **Complexity Summary**
> 
> The optimized method runs in O(n times 26) preprocessing time and O(26) time per query, both effectively linear given the small fixed alphabet size.

---

## Final Summary

- Pattern: prefix character counting combined with a small, exhaustive decision rule.
- Core Idea: a substring has an irreducible anagram unless its length is more than 1, its first and last letters match, and it uses at most 2 distinct letters overall.
- Time: O(n times 26 plus q times 26) for the optimized method. Factorial for the brute force anagram and split search.
- Space: O(n times 26) for the prefix count tables.
- Most Important Observation: having 3 or more distinct letters always guarantees an irreducible anagram, even when the substring's endpoints happen to match.
- Interview Difficulty: hard, a strong test of reducing an abstract combinatorial definition to a small number of checkable facts through careful small-case reasoning.
- One line memory trick: length 1, or mismatched ends, or 3 or more distinct letters, all mean Yes, everything else means No.

---

# Practice in the code editor

## Problem

Two strings s and t are anagrams of each other if it is possible to rearrange the symbols of s to get t.

Consider two strings s and t which are anagrams of each other. We say that t is a reducible anagram of s if there exist an integer k >= 2 and 2k non-empty strings s_1, t_1, s_2, t_2, ..., s_k, t_k such that:
- writing s_1, s_2, ..., s_k in order gives s;
- writing t_1, t_2, ..., t_k in order gives t;
- for every i from 1 to k, s_i and t_i are anagrams of each other.

If such strings do not exist, t is an irreducible anagram of s. These notions are only defined when s and t are anagrams. Note that a string can be an anagram of itself.

For example, for s = "gamegame", the string t = "megamage" is a reducible anagram (take s_1 = game, s_2 = gam, s_3 = e and t_1 = mega, t_2 = mag, t_3 = e), while t = "memegaga" is an irreducible anagram of s.

You are given a string s and q queries, each given by two integers 1 <= l <= r <= |s|. For each query, determine whether the substring of s from the l-th to the r-th character has at least one irreducible anagram.

Input format: the first line contains the string s. The second line contains an integer q. Each of the next q lines contains two integers l and r.

Output format: for each query print one line containing Yes if the substring has at least one irreducible anagram, and No otherwise.

## Examples

**Example 1**

```
Input:  s = "aaaaa", queries = [[1,1],[2,4],[5,5]]
Output: Yes
No
Yes
```

Query 1: the substring a has length 1, so it cannot be split into k >= 2 non-empty parts and a is an irreducible anagram of itself: Yes. Query 2: aaa has only one anagram, aaa, and it is reducible with s_1 = t_1 = a and s_2 = t_2 = aa: No. Query 3 is like query 1: Yes.
**Example 2**

```
Input:  s = "aabbbbbbc", queries = [[1,2],[2,4],[2,2],[1,9],[5,7],[3,5]]
Output: No
Yes
Yes
Yes
No
No
```

Query 1: aa has only the reducible anagram aa: No. Query 2: abb has the irreducible anagram bba: Yes. Query 3: a has length 1: Yes. Query 4: the whole string has 3 distinct letters, so an irreducible anagram exists: Yes. Queries 5 and 6: bbb only has itself as an anagram, which is reducible: No.

## Constraints

- `1 <= |s| <= 2 * 10^5`
- `s consists of lowercase English letters`
- `1 <= q <= 10^5`
- `1 <= l <= r <= |s|`

## Hints

<details><summary>Hint 1</summary>

A substring of length 1 always counts as having an irreducible anagram, since a split needs at least 2 pieces.

</details>

<details><summary>Hint 2</summary>

Work out tiny examples by hand: aaa, ab, aba, abca. Notice which ones have an irreducible anagram and which do not.

</details>

<details><summary>Hint 3</summary>

The answer is No only when the substring's first and last letters match and it uses at most 2 distinct letters overall. Everything else is Yes.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;
    int n = s.size();

    // Write your solution here.
    // Precompute prefix counts per letter, then answer each query with the 3-rule check.

    int q;
    cin >> q;
    while (q--) {
        int l, r;
        cin >> l >> r;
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
        String s = sc.nextLine();

        // Write your solution here.
        // Precompute prefix counts per letter, then answer each query with the 3-rule check.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split("\n")
    idx = 0
    s = data[idx]; idx += 1

    # Write your solution here.
    # Precompute prefix counts per letter, then answer each query with the 3-rule check.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
let idx = 0;
const s = lines[idx++];

// Write your solution here.
// Precompute prefix counts per letter, then answer each query with the 3-rule check.

```

## Sample test cases

**Test 1**

Input:

```
aaaaa
3
1 1
2 4
5 5
```

Expected output:

```
Yes
No
Yes
```
**Test 2**

Input:

```
aabbbbbbc
6
1 2
2 4
2 2
1 9
5 7
3 5
```

Expected output:

```
No
Yes
Yes
Yes
No
No
```

