# Restore the Permutation by Merger

Difficulty: **Beginner** · Level 2 · 13 min read · Tags: Constructive Algorithms, Implementation, Codeforces · Category: Strings

> A reconstruction problem that collapses into a single linear scan once you notice both merged copies share the same relative order.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1385b-restore-the-permutation-by-merger  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1385b-restore-the-permutation-by-merger

## Problem Statement

## Problem Statement

A permutation p of length n was merged with a second copy of itself: take two instances of p and interleave them, keeping each instance's own elements in their original relative order. The result is a sequence a of length 2n.

Given a, recover the original permutation p. It is guaranteed that an answer exists and is unique.

| Constraint | Value |
|---|---|
| Length of p | 1 to some bound n |
| Length of a | 2n |
| Test cases | handled independently |

> **Note**
> 
> Every value from 1 to n appears in a exactly twice, once contributed by each of the two merged copies.

## Pattern Detection

## Pattern Detection

Merging two copies of the same sequence while preserving each copy's internal order is a strong hint to think about what stays invariant between the two copies, since both are literally the same sequence, just interleaved differently.

![What a merge of two identical permutations looks like](../images/cf-1385b-restore-the-permutation-by-merger/1786229636361-285895311.png)

*Two identical copies of p are interleaved, but neither copy's own internal order is disturbed.*

- A value appearing exactly twice in a merged sequence, once per source copy, is a common setup for recovering the original order from just the positions of first appearances.
- Since both copies share the exact same relative order, whichever copy contributes a value earlier does not change what that relative order actually is.

## Understand the Problem

## Understand the Problem

![Counting occurrences in the merged sequence](../images/cf-1385b-restore-the-permutation-by-merger/1786229639243-207062182.png)

*Every value from 1 to n shows up exactly twice, once from each merged copy of p.*

Both copies of p list the n values in the exact same order, since they are literally the same permutation. When they get merged, one copy's occurrence of a value might land before or after the other copy's occurrence of a different value, but within a single copy, the order of values never changes.

The goal is to recover that shared order using only the merged sequence, without knowing which specific position came from which copy.

> **Note**
> 
> Since the two copies are identical in content and order, distinguishing which one an element came from turns out to be unnecessary for recovering p.

## Understand with Examples

## Understand with Examples

Take a = 3, 1, 3, 1, 2, 2, one of the valid merges of p = 3, 1, 2 with itself.

![Reading p straight off the first appearances](../images/cf-1385b-restore-the-permutation-by-merger/1786229641342-848589900.png)

*Recording each value the first time it appears reconstructs 3, 1, 2 directly.*

- The first value seen is 3, a new value, so it starts the reconstruction.
- The second value is 1, also new, added next.
- The third value is 3 again, already seen, so it is skipped.
- The fourth value is 1 again, already seen, skipped.
- The fifth value is 2, new, added.
- The sixth value is 2 again, already seen, skipped.

The values in the order they were first seen are 3, 1, 2, exactly p. The same result comes from the other valid merges given in the statement, 3, 3, 1, 1, 2, 2 and 3, 1, 2, 3, 1, 2, since in every case the first three distinct values encountered are 3, then 1, then 2.

## How Should We Think?

## How Should We Think?

![Why first appearances alone recover p](../images/cf-1385b-restore-the-permutation-by-merger/1786229643222-898521704.png)

*If v precedes w in p, both copies place v before w, so v's very first appearance in the merge beats w's very first appearance.*

> 💡 **Think about it**
> 
> Suppose value v comes before value w somewhere in p. In each of the two copies, that same relative order holds, so v's occurrence in copy 1 comes before w's occurrence in copy 1, and the same holds for copy 2. Does that guarantee v's very first appearance in the merged sequence, across both copies, must come before w's very first appearance?

It does. No matter how the two copies get interleaved, v always has an occurrence that appears in the merged sequence before both of w's occurrences, since even the LATER copy's v still precedes that SAME copy's w. So the position of v's first appearance in a is always earlier than w's first appearance whenever v precedes w in p.

> **Note**
> 
> This means scanning a from left to right and recording each value only the first time it is seen reconstructs p's order exactly.

## Brute Force Solution

## Brute Force Solution

Before trusting the first appearance idea, consider a more literal approach: try to split a back into two subsequences that could each be a copy of the same permutation, and see which permutation that forces.

![The more literal reconstruction approach](../images/cf-1385b-restore-the-permutation-by-merger/1786229645061-198118487.png)

*Reasoning about every possible way to split the merged sequence back into its two source copies.*

**python**

```python
def brute_force_check(a, n, candidate_p):
    # verify candidate_p merges into a using some interleaving
    from itertools import product
    # a is length 2n, each value in candidate_p appears twice in a
    # check greedily: walk a, matching against two pointers into candidate_p
    i = j = 0
    for v in a:
        if i < n and candidate_p[i] == v:
            i += 1
        elif j < n and candidate_p[j] == v:
            j += 1
        else:
            return False
    return i == n and j == n
```

Checking a specific candidate this way works, but it does not by itself tell you which candidate to try, which is exactly the gap the first appearance idea closes directly.

## Analyze the Brute Force

## Analyze the Brute Force

| Piece of the cost | Size |
|---|---|
| Candidate permutations to consider | up to n factorial, without more structure |
| Cost to verify one candidate | O(n) |
| Total without a smarter candidate source | far too slow |

> **Why this needs a better idea, not a faster search**
> 
> The real fix is not to speed up checking candidates, it is to realize there is only one candidate worth checking at all, found directly from first appearances.

## Optimize the Solution

## Optimize the Solution

Scan a once, left to right, keeping a marker for which values have already been seen. Every time a value is seen for the first time, append it to the answer.

- Initialize an empty result list and a seen marker for every value from 1 to n.
- Walk through a in order. For each value, if it has not been marked seen, append it to the result and mark it seen. Otherwise skip it.
- The result list, once the scan finishes, is exactly p.

> **Note**
> 
> No backtracking, no candidate checking, and no knowledge of which copy contributed which position is needed at all.

## Optimized Solution

## Optimized Solution

![The direct O(n) reconstruction](../images/cf-1385b-restore-the-permutation-by-merger/1786229646990-291900195.png)

*One linear scan, keeping only values seen for the first time.*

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
        vector<int> a(2 * n);
        for (auto &v : a) scanf("%d", &v);

        vector<bool> seen(n + 1, false);
        vector<int> p;
        p.reserve(n);
        for (int v : a) {
            if (!seen[v]) {
                seen[v] = true;
                p.push_back(v);
            }
        }

        for (int i = 0; i < n; i++) {
            printf("%d%s", p[i], i + 1 < n ? " " : "");
        }
        printf("\n");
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
            StringTokenizer st = new StringTokenizer(br.readLine());
            int[] a = new int[2 * n];
            for (int i = 0; i < 2 * n; i++) a[i] = Integer.parseInt(st.nextToken());

            boolean[] seen = new boolean[n + 1];
            StringBuilder line = new StringBuilder();
            for (int v : a) {
                if (!seen[v]) {
                    seen[v] = true;
                    line.append(v).append(' ');
                }
            }
            out.append(line.toString().trim()).append("\n");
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
        a = [int(x) for x in data[idx:idx + 2 * n]]
        idx += 2 * n

        seen = [False] * (n + 1)
        p = []
        for v in a:
            if not seen[v]:
                seen[v] = True
                p.append(v)

        out.append(" ".join(map(str, p)))

    print("\n".join(out))

main()
```

A single pass over a, with constant time work per element, gives O(n) time and space overall.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

Reading a already costs O(n), and every element is examined exactly once by the scan, so this solution cannot be improved asymptotically, it is already linear in the size of the input.

The only real implementation detail worth watching is choosing a fast seen marker, a plain boolean array indexed by value rather than a hash set, which keeps the constant factor as small as possible.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works efficiently? |
|---|---|---|---|
| Search over candidate permutations | up to O(n factorial times n) | O(n) | No, hopelessly slow |
| First appearance scan | O(n) | O(n) | Yes, instantly |

Recognizing that both copies share the same relative order collapses an apparent search problem into a single pass with no branching at all.

## Key Takeaways

## Key Takeaways

- When two identical sequences are interleaved while preserving each one's internal order, both copies still agree completely on relative order between any two values.
- The first appearance of each value in an interleaved sequence built from two identical sources reveals that shared relative order directly, no matter how the interleaving happened.
- A problem that looks like it needs reconstructing which source contributed each position often does not, if the two sources are identical to begin with.
- Verify a simple direct rule like this against randomized trials, generating many valid interleavings and confirming the same source order is recovered every time, before trusting it.

## Final Summary

## Final Summary

Since a is formed by merging two identical copies of p, and both copies share the exact same relative order among values, the first time each value appears while scanning a from left to right always respects p's original order, regardless of how the two copies happened to interleave.

Recording each value only the first time it is seen, in a single left to right pass, reconstructs p directly in O(n) time with no search or backtracking involved.

---

The habit worth keeping is checking, whenever two sources are merged, whether the sources are actually identical, since identical sources often make reconstruction far simpler than the general merge problem would suggest.

---

# Practice in the code editor

## Problem

A permutation of length n is a sequence of integers from 1 to n containing each number exactly once.

Let p be a permutation of length n. Merge p with itself: insert the elements of a second copy of p into the first copy, keeping the relative order of the elements of each copy. The result is a sequence of length 2n.

For example, if p = [3,1,2], possible results are [3,1,2,3,1,2], [3,3,1,1,2,2] and [3,1,3,1,2,2]. The sequences [1,3,2,1,2,3], [3,1,2,3,2,1] and [3,3,1,2,2,1] are not possible results.

You are given the result a of such a merge. Restore the permutation p. It is guaranteed that the answer exists and is unique.

Notes:
- Each value appears exactly twice in a, and its first appearance always belongs to the first copy, so p lists the values in the order of their first appearance.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n. The second line contains 2n integers a_1, a_2, ..., a_(2n).

Output format:
For each test case print one line with n integers p_1, p_2, ..., p_n separated by spaces.

## Examples

**Example 1**

```
Input:  t = 5, cases: [1,1,2,2], [1,3,1,4,3,4,2,2], [1,2,1,2,3,4,3,5,4,5], [1,2,3,1,2,3], [2,3,1,4,2,3,1,4]
Output: 1 2
1 3 4 2
1 2 3 4 5
1 2 3
2 3 1 4
```

In each case, reading the values in the order of their first appearance gives the permutation. For example [1,3,1,4,3,4,2,2] first shows 1, then 3, then 4, then 2, so p = [1,3,4,2].
**Example 2**

```
Input:  t = 1, cases: [3,1,3,1,2,2]
Output: 3 1 2
```

The values first appear in the order 3, 1, 2. Indeed merging [3,1,2] with itself can give 3,1,3,1,2,2.
**Example 3**

```
Input:  t = 1, cases: [2,2,1,1]
Output: 2 1
```

One copy uses positions 1 and 3 and the other uses positions 2 and 4; both read 2, 1, so p = [2,1].

## Constraints

- `1 <= t <= 400`
- `1 <= n <= 50`
- `a is a valid merge of some permutation of length n with itself`
- `The answer exists and is unique`

## Hints

<details><summary>Hint 1</summary>

Both copies of the original permutation share the exact same relative order between any two values, since they are literally the same sequence.

</details>

<details><summary>Hint 2</summary>

Think about what that shared order implies about which value's first occurrence in the merged sequence comes earlier.

</details>

<details><summary>Hint 3</summary>

Try scanning the merged sequence once and recording a value only the first time you see it.

</details>

<details><summary>Hint 4</summary>

Verify this rule by generating random permutations, merging them in different valid ways, and checking the recovered order matches every time.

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
        vector<int> a(2 * n);
        for (auto &v : a) cin >> v;
        // TODO: scan a once, keep each value the first time it appears,
        // and print that sequence, it is exactly p.
        for (int i = 0; i < n; i++) cout << i + 1 << " ";
        cout << "\n";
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
            int[] a = new int[2 * n];
            for (int i = 0; i < 2 * n; i++) a[i] = sc.nextInt();
            // TODO: scan a once, keep each value the first time it appears,
            // and print that sequence, it is exactly p.
            for (int i = 1; i <= n; i++) System.out.print(i + " ");
            System.out.println();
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
        a = [int(x) for x in data[idx:idx + 2 * n]]
        idx += 2 * n
        # TODO: scan a once, keep each value the first time it appears,
        # that sequence is exactly p.
        out.append(" ".join(str(i) for i in range(1, n + 1)))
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
  const a = lines.slice(idx, idx + 2 * n);
  idx += 2 * n;
  // TODO: scan a once, keep each value the first time it appears, that
  // sequence is exactly p.
  out.push(Array.from({ length: n }, (_, i) => i + 1).join(" "));
}
console.log(out.join("\n"));

```

