# Palindrome Basis

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: math, number-theory, dynamic-programming · Category: Math And Number Theory

> Count the distinct groupings of positive palindromic integers summing exactly to n, modulo 1 billion 7, using the classic unbounded coin change counting technique with palindromic numbers as denominations.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1180c-palindrome-basis  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1180c-palindrome-basis

## Problem Statement

Given a positive integer n, count the number of distinct ways to write n as a sum of positive palindromic integers, where a palindromic integer reads the same forwards and backwards and has no leading zero. 2 ways are considered the same if they use the exact same palindromic parts the same number of times each, regardless of the order those parts are listed in. Report the count modulo 1 billion 7.

![Breaking n into a collection of palindromic parts, where only which parts and how many of each matters, not their order.](../images/cf-1180c-palindrome-basis/1786378618110-352254210.png)

*Breaking n into a collection of palindromic parts, where only which parts and how many of each matters, not their order.*

| Field | Detail |
|---|---|
| Problem Summary | Count the distinct groupings of positive palindromic integers summing exactly to n, modulo 1 billion 7. |
| Input | The target value n. |
| Output | The count of distinct groupings, modulo 1 billion 7. |
| Constraints | Many queries share the same upper bound on n, favoring a solution that precomputes answers once. |
| Requirements | Every part used must itself be a palindromic number with no leading zero, and the order of parts within a grouping never creates a new distinct answer. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Unbounded coin change counting, recognizing that palindromic numbers act exactly like an available set of coin denominations, and counting groupings summing to n is the classic count the ways to make change problem. |
| Difficulty | Intermediate |
| Tags | Math, Number Theory, Dynamic Programming |
| Interview Focus | Recognizing this as a standard unbounded knapsack style counting problem once the available palindromic parts are identified, and processing parts 1 at a time to avoid counting the same grouping in a different order more than once. |

---

## Understand the Problem

Since order never matters, this is exactly the classic problem of counting the ways to make change for n using a fixed set of available denominations, except here the available denominations are every palindromic number instead of a given coin list. Any positive integer can be used any number of times, since nothing in the problem limits how many copies of a given palindromic part may appear.

> **A Simple Way to Picture This**
> 
> Picture a coin change problem where the coin values are exactly the palindromic numbers, and the goal is to count the distinct ways to make exact change for n, never caring which order the coins were picked in.

---

## Understand with Examples

### Example: n equals 5

Since every number from 1 through 9 is itself a single digit palindrome, every part from 1 up to 5 is available. The distinct groupings are 5 alone, 4 plus 1, 3 plus 2, 3 plus 1 plus 1, 2 plus 2 plus 1, 2 plus 1 plus 1 plus 1, and 1 plus 1 plus 1 plus 1 plus 1, giving 7 distinct groupings in total.

![Every distinct way to group palindromic parts summing to 5, with order ignored, totals 7 groupings.](../images/cf-1180c-palindrome-basis/1786378620183-281143686.png)

*Every distinct way to group palindromic parts summing to 5, with order ignored, totals 7 groupings.*

### Example: n equals 11

11 itself is a palindrome, since it reads the same forwards and backwards, so it becomes a new available part alongside every single digit number, adding exactly 1 new grouping beyond what was possible using only parts up to 10, namely using 11 by itself.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: this is the classic problem of counting the ways to make change for a target amount, with palindromic numbers playing the role of coin denominations.  
>   
> Observation 2: since order never matters, processing 1 denomination at a time and updating every reachable sum, rather than considering all denominations at every step, avoids counting the same grouping more than once.  
>   
> Observation 3: the number of palindromic numbers up to any reasonable n is small compared to n itself, since palindromes are sparse among all integers.  
>   
> Observation 4: since many queries share the same upper limit, computing the answer for every possible n once, in a single pass, is far more efficient than solving each query independently.  
>   
> Observation 5: this reduces the whole problem to a 1 time preprocessing step followed by instant lookups.

![Counting groupings while ignoring order is exactly the same challenge as counting the ways to make change with a set of coin denominations.](../images/cf-1180c-palindrome-basis/1786378621942-351185230.png)

*Counting groupings while ignoring order is exactly the same challenge as counting the ways to make change with a set of coin denominations.*

This turns the problem into a classic dynamic programming table, built once using every palindromic number as an available part.

---

## Brute Force Solution

A brute force approach might try every possible combination of palindromic parts directly, recursively deciding how many times to use each part in increasing order, and counting every combination that sums exactly to n.

### Step by step algorithm

- List every palindromic number up to n.
- Recursively try, for each palindromic part in order, every possible count of how many times to use it.
- Track the running sum as parts are chosen, stopping a branch once the sum reaches or exceeds n.
- Count every complete combination whose running sum equals n exactly.
- Repeat this entire process independently for every query value of n.

![Recursively trying every combination of palindromic parts for every single query repeats an enormous amount of shared computation.](../images/cf-1180c-palindrome-basis/1786378623791-137442948.png)

*Recursively trying every combination of palindromic parts for every single query repeats an enormous amount of shared computation.*

**python**

```python
def is_palindrome(x):
    s = str(x)
    return s == s[::-1]

def brute_force(n):
    palindromes = [i for i in range(1, n + 1) if is_palindrome(i)]

    def rec(idx, remaining):
        if remaining == 0:
            return 1
        if idx >= len(palindromes):
            return 0
        total = 0
        p = palindromes[idx]
        count = 0
        while count * p <= remaining:
            total += rec(idx + 1, remaining - count * p)
            count += 1
        return total

    return rec(0, n)
```

**java**

```java
static long bruteForce(int n) {
    // Recursively try every combination of palindromic parts directly,
    // counting every combination that sums exactly to n.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n) {
    // Recursively try every combination of palindromic parts directly,
    // counting every combination that sums exactly to n.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every combination of palindromic parts is explored directly, guaranteeing correctness by exhaustive search.
- Processing parts in a fixed order and trying every count for each avoids counting reordered duplicates.
- This approach works correctly on small values, but repeating the whole search independently for every query, without sharing any work, grows far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Recomputing the entire combination search from scratch for every query, without reusing any shared structure between queries, means the total work across many queries grows far beyond what is necessary, especially since the underlying set of available palindromic parts and their combinations never actually changes between queries.

> **Time and Space Complexity**
> 
> Time: grows exponentially in the worst case for a single query, and multiplies further across many repeated queries.  
> Space: proportional to the recursion depth for a single query.

This motivates building a single shared dynamic programming table once, covering every possible value of n up to the largest needed, answering every query afterward instantly.

---

## Optimize the Solution

List every palindromic number up to the largest possible n across all queries, then build a table where each entry counts the number of groupings for that specific sum, processing 1 palindromic part at a time and updating every reachable sum in increasing order, exactly like the classic coin change counting technique.

![Building 1 shared table by processing each palindromic part once, updating every affected sum, replaces solving each query independently.](../images/cf-1180c-palindrome-basis/1786378625560-802607216.png)

*Building 1 shared table by processing each palindromic part once, updating every affected sum, replaces solving each query independently.*

- Create a table indexed by every possible sum from 0 up to the largest needed n, initializing the entry for sum 0 to 1 and every other entry to 0.
- List every palindromic number up to that largest needed n.
- For each palindromic part, in turn, sweep through every sum from that part's value up to the largest needed n, in increasing order.
- At each sum during that sweep, add the table entry for the sum reduced by this part's value into the current entry.
- After every palindromic part has been processed this way, answer each query by directly reading the table entry for that query's value of n.

---

## Optimized Solution

### Dry run for n equals 4, using only the palindromic parts 1, 2, and 3 for illustration

Starting with the table entry for sum 0 equal to 1 and every other entry equal to 0, processing part 1 first spreads that initial 1 across every sum, since 1 copy of part 1 can always be added to any smaller reachable sum. Processing part 2 next adds further groupings wherever 2 fits, and processing part 3 does the same. After processing every part up to 3, alongside part 4 itself once it is also included, the table entry for sum 4 correctly accumulates every distinct grouping summing to 4.

### Why This Works

Processing each palindromic part completely, sweeping every affected sum in increasing order before moving to the next part, ensures that every grouping is built using its parts in a single fixed relative order, so the exact same grouping using the same parts in a different order is never counted twice. Since the table entry for a sum only ever grows by considering 1 more copy of the current part being processed, every distinct multiset of palindromic parts summing to that value is accounted for exactly once by the time every part has been processed.

![Each part is fully processed once, in a fixed order, so every distinct multiset is counted exactly once by the time the table is complete.](../images/cf-1180c-palindrome-basis/1786378627326-10998041.png)

*Each part is fully processed once, in a fixed order, so every distinct multiset is counted exactly once by the time the table is complete.*

### Code walkthrough

**python**

```python
MOD = 10 ** 9 + 7

def is_palindrome(x):
    s = str(x)
    return s == s[::-1]

def build_table(max_n):
    palindromes = [i for i in range(1, max_n + 1) if is_palindrome(i)]
    dp = [0] * (max_n + 1)
    dp[0] = 1

    for p in palindromes:
        for s in range(p, max_n + 1):
            dp[s] = (dp[s] + dp[s - p]) % MOD

    return dp

def solve(n, dp):
    return dp[n]
```

**java**

```java
static final int MOD = 1_000_000_007;

static boolean isPalindrome(int x) {
    String s = Integer.toString(x);
    return s.equals(new StringBuilder(s).reverse().toString());
}

static long[] buildTable(int maxN) {
    long[] dp = new long[maxN + 1];
    dp[0] = 1;

    for (int p = 1; p <= maxN; p++) {
        if (!isPalindrome(p)) continue;
        for (int s = p; s <= maxN; s++) {
            dp[s] = (dp[s] + dp[s - p]) % MOD;
        }
    }
    return dp;
}
```

**cpp**

```cpp
const int MOD = 1e9 + 7;

bool isPalindrome(int x) {
    string s = to_string(x);
    string r = s;
    reverse(r.begin(), r.end());
    return s == r;
}

vector<long long> buildTable(int maxN) {
    vector<long long> dp(maxN + 1, 0);
    dp[0] = 1;

    for (int p = 1; p <= maxN; p++) {
        if (!isPalindrome(p)) continue;
        for (int s = p; s <= maxN; s++) {
            dp[s] = (dp[s] + dp[s - p]) % MOD;
        }
    }
    return dp;
}
```

---

## Further Optimization (If Possible)

Since the table is built exactly once, covering the largest needed value of n, and every query afterward is answered with a single direct lookup, this approach already avoids all repeated work across queries, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Every reachable sum must be considered at least once for every palindromic part below it, which the single shared table already achieves in 1 pass, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recompute per query) | Exponential per query, multiplied across every query | Proportional to recursion depth | Correct on tiny values only, completely impractical across many queries. |
| Shared coin change style table | O(number of palindromic parts times the largest n) | O(the largest n) | The expected and correct approach, sharing all work across every query. |

---

## Key Takeaways

The core idea is that this problem is the classic coin change counting problem in disguise, with palindromic numbers as the available denominations, solvable by building a single shared table once and answering every query with an instant lookup.

### Common Mistakes

- Sweeping sums in the wrong order relative to processing parts, causing the same part to be counted multiple times within a single grouping incorrectly, or undercounting valid groupings.
- Recomputing the entire table independently for every query instead of building it once and reusing it.
- Forgetting to apply the modulus consistently during every addition, allowing values to grow unexpectedly large.
- Miscounting which numbers are truly palindromic, especially forgetting that leading zeroes are not allowed.

### Edge Cases

| Case | Detail |
|---|---|
| n equal to 1, the smallest allowed value | Correctly results in exactly 1 grouping, using the single palindromic part 1. |
| A value of n that is itself palindromic | Correctly includes the single part grouping consisting of n alone, in addition to every other valid grouping. |
| Many queries sharing the same small values of n | Correctly answered instantly from the same precomputed table, without recomputation. |
| The largest allowed value of n | Correctly handled by ensuring the table is built up to at least that largest value before any queries are answered. |

### Interview Tips

This problem rewards recognizing a disguised classical counting problem underneath an unfamiliar set of denominations, specifically noticing that palindromic numbers behave exactly like an arbitrary coin list once identified. Clearly explaining why processing parts 1 at a time, rather than considering all parts at every step, avoids overcounting demonstrates solid dynamic programming fundamentals.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if each palindromic part could only be used once instead of any number of times, think about how the sweep direction over sums during each part's processing would need to reverse.  
>   
> If they say what if you needed to also list one such grouping explicitly rather than just count them, think about how tracking a parent choice alongside each table entry would recover an actual grouping.  
>   
> If they say can you explain why sweeping sums upward for a fixed part never double counts, think about how each part is only ever considered once as a whole pass before moving to the next part.

### Interview Follow up Questions

- How would this approach change if each palindromic part could only be used a limited number of times instead of unlimited?
- Can you explain why processing sums in increasing order for a fixed part avoids counting the same grouping more than once?
- How would you modify this approach to also reconstruct 1 explicit grouping achieving the count for a given n?
- What would change if the parts allowed had to be palindromic in a different number base instead of base 10?

### Pattern Connections

- Unbounded coin change counting, a foundational dynamic programming pattern for counting groupings from a fixed set of building blocks.
- Precomputing shared answers once, a valuable general technique whenever many queries share the same underlying structure.
- Recognizing a disguised classical problem underneath an unusual set of allowed building blocks, a broadly useful problem solving skill.

> **Complexity Summary**
> 
> The shared coin change style table runs in O(the number of palindromic parts times the largest needed n) time to build once, using O(the largest needed n) space, with every individual query afterward answered in O(1) time.

---

## Final Summary

- Pattern: unbounded coin change counting using palindromic numbers as denominations.
- Core Idea: this is the classic count the ways to make change problem, solved once for every possible sum and reused across every query.
- Time: O(number of palindromic parts times the largest needed n) to build the table, O(1) per query afterward.
- Space: O(the largest needed n), for the shared table.
- Most Important Observation: processing 1 palindromic part completely before moving to the next avoids counting the same grouping in different orders more than once.
- Interview Difficulty: intermediate, since recognizing the coin change structure and correctly ordering the sweep takes real insight.
- One line memory trick: this is coin change with palindromes as coins, so build the table once and look up every answer instantly.

---

# Practice in the code editor

## Problem

You are given a positive integer n. A positive integer a without leading zeros is called palindromic if it stays the same after reversing the order of its digits. For example 7, 22 and 131 are palindromic, while 10 and 123 are not.

Find the number of distinct ways to express n as a sum of positive palindromic integers. Two ways are considered different if the frequency of at least one palindromic integer is different in them. For example, 5 = 4 + 1 and 5 = 3 + 1 + 1 are different, but 5 = 3 + 1 + 1 and 5 = 1 + 3 + 1 are the same.

Formally, count the number of distinct multisets of positive palindromic integers whose sum equals n. Since the answer can be very large, print it modulo 10^9 + 7.

The original Codeforces problem has several test cases per input; here the input contains a single value of n.

Input format: A single line containing one integer n.

Output format: Print a single integer, the number of ways modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  n = 5
Output: 7
```

All of 1, 2, 3, 4 and 5 are palindromic, so every partition of 5 counts: 5, 4+1, 3+2, 3+1+1, 2+2+1, 2+1+1+1 and 1+1+1+1+1. That is 7 ways.
**Example 2**

```
Input:  n = 10
Output: 41
```

The numbers 1 to 9 are palindromic but 10 is not. The number 10 has 42 partitions in total, and the only one that uses a non-palindromic part is 10 itself, so the answer is 41.
**Example 3**

```
Input:  n = 4
Output: 5
```

The ways are 4, 3+1, 2+2, 2+1+1 and 1+1+1+1.

## Constraints

- `1 <= n <= 4 * 10^4`

## Hints

<details><summary>Hint 1</summary>

This is the classic coin change counting problem, with palindromic numbers as the coin denominations.

</details>

<details><summary>Hint 2</summary>

Process 1 palindromic part at a time, sweeping sums in increasing order, to avoid counting reordered duplicates.

</details>

<details><summary>Hint 3</summary>

Build the table once, and answer any query with a direct lookup.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const n = Number(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
```

Expected output:

```
7
```

