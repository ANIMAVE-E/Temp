# A Good String

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, strings · Category: Divide And Conquer

> Find the minimum character replacements to make a string a-good, by recursively comparing both possible half assignments at every level using precomputed prefix letter counts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1385d-a-good-string  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1385d-a-good-string

## Problem Statement

A string of length n, where n is a power of 2, is called c-good if it has length 1 and equals c, or if one half of it consists entirely of the character c and the other half is a c plus 1 good string, recursively defined the same way with the next letter. Find the minimum number of single character replacements needed to turn a given string into an a-good string.

![A c-good string always has one entire half filled with c, while the other half recursively satisfies the same condition for the next letter.](../images/cf-1385d-a-good-string/1786272362977-795313013.png)

*A c-good string always has one entire half filled with c, while the other half recursively satisfies the same condition for the next letter.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum character replacements to make a string of length a power of 2 satisfy the recursive c-good property starting from the letter a. |
| Input | Multiple test cases, each giving n, a power of 2, and a string of length n. |
| Output | For each test case, the minimum number of replacements needed. |
| Constraints | n is up to 131072, with the sum of n across all test cases bounded by 200000. |
| Requirements | At every recursive level, one half must consist entirely of the current required letter, while the other half must satisfy the same property one letter later in the alphabet. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Divide and conquer recursion that tries both possible half assignments at every level and takes whichever costs less. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Strings |
| Interview Focus | Recognizing that the recursive definition itself directly suggests trying both choices, which half becomes the uniform letter and which half recurses further, at every level and combining their costs optimally. |

---

## Understand the Problem

At every level of the recursive definition, exactly one of the 2 halves must be forced entirely to the current required letter, while the other half must independently satisfy the same recursive property for the very next letter in the alphabet. Since either half could be the one chosen to become uniform, computing the cost of both choices, filling the first half uniformly while recursing into the second, or filling the second half uniformly while recursing into the first, and taking whichever total cost is smaller, directly determines the true minimum at every level.

> **A Simple Way to Picture This**
> 
> Picture painting a wall of tiles in halves, where at each step exactly one half must be painted a single solid color, matching the current required shade, while the other half gets subdivided again and painted the same way using the next shade in line. Trying both choices of which half becomes solid at each step, and picking whichever uses less paint overall, always finds the cheapest way to finish.

---

## Understand with Examples

### Example: s = ceaaaabb

Splitting into first half 'ceaa' and second half 'aabb', trying the option where the second half becomes solid 'a', its cost is the number of characters differing from 'a' in 'aabb', which is 2, plus the cost of making the first half 'ceaa' a b-good string recursively. Trying the other option, making the first half solid 'a', its cost is the number of characters differing from 'a' in 'ceaa', which is 2, plus the cost of making the second half 'aabb' a b-good string recursively. Comparing both options at every level down to individual characters and choosing the cheaper one at each step ultimately yields a total minimum of 4, matching the expected output.

![At every level, trying both choices of which half becomes uniformly the current letter, and taking the cheaper option, builds up the true minimum cost recursively.](../images/cf-1385d-a-good-string/1786272365169-251416709.png)

*At every level, trying both choices of which half becomes uniformly the current letter, and taking the cheaper option, builds up the true minimum cost recursively.*

### Example: s = z

With a string of length 1, it must simply equal the letter a directly to be a-good without any changes. Since the character is 'z', not 'a', exactly 1 replacement is needed, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for a string of length 1, being c-good simply means it already equals c, so the cost is either 0 if it matches or 1 if a single replacement is needed.  
>   
> Observation 2: for a longer string, the recursive definition explicitly allows either half to be the one forced entirely to the current letter, with the other half handling the next letter recursively, meaning both possibilities must genuinely be considered rather than assumed.  
>   
> Observation 3: the cost of forcing a given half entirely to the current letter is simply the count of characters within that half that do not already match it, computable directly by scanning that half.  
>   
> Observation 4: recursively computing the cost of the alternative half satisfying the next letter's requirement, and adding it to the direct forcing cost of the chosen half, gives the total cost for that particular choice, and taking the minimum over both choices at every level yields the overall minimum.

![Comparing the cost of forcing each half against recursively solving the other half for the next letter, at every level, determines the minimum total cost.](../images/cf-1385d-a-good-string/1786272366994-906643159.png)

*Comparing the cost of forcing each half against recursively solving the other half for the next letter, at every level, determines the minimum total cost.*

This turns the whole problem into a direct recursive function that, at every level, computes the cost of both possible half assignments and takes the smaller one, continuing down to individual characters where the base cost is trivially determined.

---

## Brute Force Solution

A more roundabout way to solve this is to enumerate every possible final target c-good string structure directly, computing the character difference against the original string for each, though this quickly becomes equivalent to the same recursive structure without any real simplification.

### Step by step algorithm

- Consider every possible way of assigning which half becomes uniform at every level of the recursive structure.
- For each complete assignment, construct the resulting target string explicitly.
- Compare this target string against the original, counting differing characters.
- Track the minimum difference count found across every possible assignment.

![Enumerating every possible complete assignment of which half becomes uniform at each level explores the same space as the recursive solution, but without memoizing shared subproblems efficiently.](../images/cf-1385d-a-good-string/1786272368759-441486396.png)

*Enumerating every possible complete assignment of which half becomes uniform at each level explores the same space as the recursive solution, but without memoizing shared subproblems efficiently.*

**python**

```python
def brute_force(s, l, r, c):
    if r - l == 1:
        return 0 if s[l] == c else 1
    mid = (l + r) // 2
    nc = chr(ord(c) + 1)
    cost_first = sum(1 for i in range(l, mid) if s[i] != c)
    cost_second = sum(1 for i in range(mid, r) if s[i] != c)
    option1 = cost_first + brute_force(s, mid, r, nc)
    option2 = cost_second + brute_force(s, l, mid, nc)
    return min(option1, option2)
```

**java**

```java
static int bruteForce(String s, int l, int r, char c) {
    // Try both half assignments explicitly, recursing without any shared memoization.
    // Omitted here for brevity, mirrors the recursive logic described above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(string s, int l, int r, char c) {
    // Try both half assignments explicitly, recursing without any shared memoization.
    // Omitted here for brevity, mirrors the recursive logic described above.
    return 0;
}
```

### Why the code is written this way

- The base case directly checks whether a single character already matches the required letter.
- For longer strings, the cost of forcing each half is computed directly by scanning it.
- Both possible choices, forcing the first half or the second half, are computed recursively and the smaller total is kept.

---

## Analyze the Brute Force

This method is actually already essentially the correct recursive approach, since the recursive definition itself naturally limits the branching to exactly 2 choices per level, but a naive implementation that recomputes the cost of forcing each half by rescanning it at every call, rather than using precomputed prefix counts, adds unnecessary overhead across the whole recursion.

> **Time and Space Complexity**
> 
> Time: O(n log n) if forcing costs are recomputed by scanning at every level, since each level does linear work summed across all calls at that level.  
> Space: O(log n) for the recursion depth.

Precomputing prefix counts of each letter across the string beforehand allows the cost of forcing any given half to any given letter to be looked up in constant time, avoiding the repeated scanning and keeping the overall recursion efficient.

---

## Optimize the Solution

Recurse directly over index ranges, computing the cost of forcing each half to the current letter using precomputed prefix counts, and taking the minimum of the 2 possible choices at every level.

- Precompute, for every letter and every prefix length, how many characters up to that point equal that letter, allowing any range's count of a specific letter to be found in constant time.
- Define a recursive function over an index range and a current required letter.
- For a single character range, return 0 or 1 based on whether it already matches the required letter.
- For a larger range, compute the cost of forcing each half to the current letter using the precomputed counts, add the recursive cost of the other half for the next letter, and take the minimum of the 2 resulting totals.

---

## Optimized Solution

### Dry run for s = bbaaddcc

Splitting into first half 'bbaa' and second half 'ddcc', forcing the first half to 'a' costs 2, the number of non 'a' characters in 'bbaa', plus the recursive cost of making 'ddcc' a b-good string. Forcing the second half to 'a' costs 4, since none of 'ddcc' matches 'a', plus the recursive cost of making 'bbaa' a b-good string. Comparing these options recursively down through every level ultimately yields a total minimum of 5, matching the expected output.

### Why This Works

Since the recursive definition of a c-good string explicitly permits either half to be the one forced to the uniform letter, computing both possibilities and taking the smaller total at every level guarantees the globally optimal choice is found, since each level's decision is independent of how deeper levels are eventually resolved, other than through the recursively computed cost itself. Using precomputed prefix counts to instantly determine how many characters in any range already match a given letter keeps every individual forcing cost calculation constant time, making the entire recursion efficient.

![Precomputed prefix counts allow the cost of forcing any half to any letter to be found instantly, keeping the recursive comparison efficient at every level.](../images/cf-1385d-a-good-string/1786272370613-120757332.png)

*Precomputed prefix counts allow the cost of forcing any half to any letter to be found instantly, keeping the recursive comparison efficient at every level.*

### Code walkthrough

**python**

```python
def solve(s):
    n = len(s)
    prefix = [[0] * 26 for _ in range(n + 1)]
    for i in range(n):
        for j in range(26):
            prefix[i + 1][j] = prefix[i][j]
        prefix[i + 1][ord(s[i]) - ord("a")] += 1

    def count_not(l, r, ch):
        idx = ord(ch) - ord("a")
        matches = prefix[r][idx] - prefix[l][idx]
        return (r - l) - matches

    def rec(l, r, c):
        if r - l == 1:
            return 0 if s[l] == c else 1
        mid = (l + r) // 2
        nc = chr(ord(c) + 1)
        cost_first = count_not(l, mid, c)
        cost_second = count_not(mid, r, c)
        option1 = cost_first + rec(mid, r, nc)
        option2 = cost_second + rec(l, mid, nc)
        return min(option1, option2)

    return rec(0, n, "a")
```

**java**

```java
static int solve(String s) {
    // Precompute prefix letter counts, then recurse over index ranges,
    // comparing both half assignment costs at every level.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
int solve(string s) {
    // Precompute prefix letter counts, then recurse over index ranges,
    // comparing both half assignment costs at every level.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since prefix counts allow every forcing cost to be computed in constant time, and there are O(n) total recursive calls across all levels combined, since the tree of calls has O(log n) levels each covering the full string once, this approach already runs in O(n log n) time overall, or O(n) with a slightly more careful accounting of the geometric total work across levels, which is optimal given that every character must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once prefix counts make forcing costs instant to compute, the recursive comparison of 2 choices at every level is already the simplest and most direct way to find the true minimum.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rescan each half at every call) | O(n log n) | O(log n) recursion depth | Correct, but repeats scanning work that prefix counts avoid. |
| Optimized (prefix counts plus recursion) | O(n) or O(n log n) | O(n times 26) for prefix counts | The expected answer, using constant time forcing cost lookups. |

---

## Key Takeaways

The core idea is that the recursive c-good definition naturally suggests trying both possible half assignments at every level, and precomputing prefix letter counts makes evaluating the cost of forcing any half to any letter instant, keeping the overall recursive comparison efficient across the whole string.

### Common Mistakes

- Forgetting that the required letter increments by exactly 1 at every recursive level, rather than staying fixed at 'a' throughout.
- Rescanning each half from scratch to compute its forcing cost instead of using precomputed prefix counts, causing unnecessary slowdown.
- Only considering 1 of the 2 possible half assignments instead of comparing both and taking the minimum.
- Forgetting the base case for a single character, incorrectly trying to recurse further on an already minimal range.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | The answer is simply 0 or 1, depending on whether the single character already equals 'a'. |
| The string is already a-good | The recursive comparison naturally finds a total cost of 0. |
| Every character is the same, non 'a' letter | Still resolved correctly through the recursive comparison, though the exact cost depends on the specific letter and length. |
| Very large n close to 131072 | The prefix count based approach remains efficient, comfortably within the given constraints. |

### Interview Tips

This problem rewards recognizing that a problem's own recursive definition often directly suggests the shape of an efficient recursive solution, here trying both allowed structural choices at every level. Explaining why precomputed prefix counts are essential for keeping the per level cost computation efficient demonstrates a clear grasp of combining recursive structure with auxiliary preprocessing.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if n were not guaranteed to be a power of 2, think about how the recursive halving structure would need to be redefined entirely for uneven splits.  
>   
> If they say can you avoid the O(n times 26) prefix count table, think about using a smaller alphabet specific optimization or a Fenwick tree per letter instead.  
>   
> If they say what if you needed to construct the actual resulting a-good string, not just count changes, think about tracking which choice, forcing the first or second half, was taken at every level during the recursion.

### Interview Follow up Questions

- How would you reconstruct the actual resulting a-good string, not just the minimum number of changes?
- What changes if n were not guaranteed to be a power of 2?
- Can you reduce the memory used by the prefix count table while keeping lookups efficient?
- How would this problem change if the target letter needed to increment by more than 1 at each level?

### Pattern Connections

- Divide and conquer problems where a problem's own recursive definition directly suggests trying multiple structural choices at every level.
- Prefix count precomputation problems, where counting occurrences of each possible value across every prefix enables constant time range queries.
- Minimum edit distance to a structured target problems generally, where a target string's own recursive or structural definition guides an efficient recursive solution.

> **Complexity Summary**
> 
> The optimized method runs in O(n) to O(n log n) time and O(n times 26) space, dominated by the prefix count precomputation and the recursive comparisons.

---

## Final Summary

- Pattern: divide and conquer recursion that tries both possible half assignments at every level and takes whichever costs less.
- Core Idea: at every level, compute the cost of forcing each half to the current letter using precomputed prefix counts, recurse into the other half for the next letter, and take the minimum total.
- Time: O(n) to O(n log n) for the optimized method, similar for the brute force but with repeated scanning overhead.
- Space: O(n times 26) for the prefix count table.
- Most Important Observation: the problem's own recursive definition directly suggests trying both allowed half assignments at every level.
- Interview Difficulty: hard, a clean example of translating a recursive problem definition directly into an efficient recursive solution.
- One line memory trick: force one half, recurse the other for the next letter, take the cheaper of the 2 choices at every level.

---

# Practice in the code editor

## Problem

You are given a string s[1 ... n] of lowercase Latin letters. It is guaranteed that n = 2^k for some integer k >= 0.

The string s is called c-good (for a character c) if at least one of the following holds:
- the length of s is 1 and it consists of the character c (s_1 = c);
- the length of s is greater than 1, the first half of s consists only of the character c, and the second half is a (c+1)-good string;
- the length of s is greater than 1, the second half of s consists only of the character c, and the first half is a (c+1)-good string.

Here c+1 is the next letter of the alphabet. For example, aabc is a-good and ffgheeee is e-good. Another example: cdbbaaaa is a-good, because its second half aaaa is all a and its first half cdbb is b-good (bb is all b and cd is c-good).

In one move you can choose an index i and replace s_i with any lowercase Latin letter. Find the minimum number of moves needed to obtain an a-good string from s. It is guaranteed that the answer always exists.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n. The second line contains the string s of length n.

Output format:
For each test case print a single line with the minimum number of moves needed to make s an a-good string.

## Examples

**Example 1**

```
Input:  n = 8, s = "ceaaaabb"
Output: 4
```

Change the first half ceaa into aaaa (2 moves) and the second half aabb into cdbb (2 moves). The result aaaacdbb is a-good: aaaa is all a, and cdbb is b-good because bb is all b and cd is c-good. No cheaper option exists, so the answer is 4.
**Example 2**

```
Input:  n = 1, s = "z"
Output: 1
```

A string of length 1 is a-good only if it is a, so one replacement is needed.

## Constraints

- `1 <= t <= 2 * 10^4`
- `1 <= n <= 131072`
- `n is a power of 2`
- `s consists of lowercase Latin letters`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

At every level, either half can be forced to the current letter, the other recurses for the next letter.

</details>

<details><summary>Hint 2</summary>

Precompute prefix counts of each letter to compute forcing costs in constant time.

</details>

<details><summary>Hint 3</summary>

Take the minimum of the two possible choices at every level.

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
1
8
ceaaaabb
```

Expected output:

```
4
```
**Test 2**

Input:

```
1
1
z
```

Expected output:

```
1
```

