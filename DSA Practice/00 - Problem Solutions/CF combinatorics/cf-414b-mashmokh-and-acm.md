# Mashmokh and ACM

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: combinatorics, dynamic-programming, number-theory · Category: CF combinatorics

> Counting divisibility chains of a given length using values up to n, with a divisor sweep dynamic program over sequence length.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-414b-mashmokh-and-acm  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-414b-mashmokh-and-acm

## 1. Problem Statement

A sequence of l integers, each between 1 and n, non-decreasing from left to right, is called good if every number in it divides the very next number exactly. Given n and k, we need to count how many good sequences of length k exist, printed modulo one billion and seven.

![A good sequence is non-decreasing, and every value divides the value right after it.](../images/cf-414b-mashmokh-and-acm/1786228561604-532122077.png)

*A good sequence is non-decreasing, and every value divides the value right after it.*

| Field | Detail |
|---|---|
| Problem Summary | Count sequences of length k, with values from 1 to n, where every value divides the next one exactly. |
| Input | Two integers n and k on a single line. |
| Output | The number of good sequences of length k, modulo one billion and seven. |
| Constraints | Both n and k are between 1 and 2000. |
| Requirements | Every value must be between 1 and n, and the sequence must be non-decreasing, which follows automatically from the divisibility requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Divisor based dynamic programming over sequence length. |
| Difficulty | Intermediate |
| Tags | Combinatorics, Dynamic Programming, Number Theory |
| Interview Focus | Recognizing that a value's set of valid predecessors is exactly its divisors, and building sequences length by length using a divisor sum sieve. |

---

## 3. Understand the Problem

Since each number in the sequence must divide the next one, the sequence at any point is fully determined by which value it currently ends on, not by the specific path taken to get there. This means we can track, for every possible ending value and every sequence length, how many good sequences of that length end there. A sequence of length one ending at any value v is trivially valid, since there is nothing before it to check. A sequence of length i plus one, ending at value v, can be built by appending v to any good sequence of length i that ends at one of v's divisors.

> **A Simple Way to Picture This**
> 
> Picture every possible value as its own small counter, tracking how many good sequences of the current length end exactly there. To grow every sequence by one more step, each value hands its current count forward to every one of its multiples, since appending that multiple keeps the divisibility rule intact.

---

## 4. Understand with Examples

### Example: n = 3, k = 2

Starting with length 1, every value from 1 to 3 has exactly 1 sequence ending there. To build length 2 sequences, value 1 can be followed by 1, 2, or 3, since 1 divides everything. Value 2 can only be followed by 2, since only multiples of 2 within range work, and 4 exceeds n. Value 3 can only be followed by 3. This gives the sequences 1 1, 1 2, 1 3, 2 2, and 3 3, a total of 5, matching the expected output.

![Every value hands its count of length one sequences forward to its multiples, building up length two sequences.](../images/cf-414b-mashmokh-and-acm/1786228564457-402971426.png)

*Every value hands its count of length one sequences forward to its multiples, building up length two sequences.*

### Example: how counts accumulate over more steps

For larger k, this same handing forward process repeats, each round building sequences one step longer using the previous round's counts. A value with many multiples within range receives contributions from many predecessors, accumulating a much larger count than a value like n itself, which usually has very few multiples still fitting inside the range.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A good sequence is entirely determined, going forward, by its current ending value, since the divisibility rule only depends on the two most recent elements.  
>   
> Observation 2: The number of length one sequences ending at any value is exactly 1, since a single element sequence trivially satisfies the rule.  
>   
> Observation 3: To extend every current sequence by one step, each value's count should be added to the count of every one of its multiples within range, since those are exactly the valid next values.  
>   
> Observation 4: Repeating this extension step k minus 1 times, then summing every value's final count, gives the total number of good sequences of length k.

![Each round, every value spreads its current count forward to its multiples, extending all sequences by one step at once.](../images/cf-414b-mashmokh-and-acm/1786228566590-670227920.png)

*Each round, every value spreads its current count forward to its multiples, extending all sequences by one step at once.*

This means the whole problem reduces to a dynamic program over sequence length, using a divisor based sweep to move counts forward each round.

---

## 6. Brute Force Solution

A much slower way to think about this is to recursively build every possible sequence directly, trying every valid next value at each step, and counting how many complete sequences of length k are produced.

### Step by step algorithm

- Start building a sequence with any single value from 1 to n as the first element.
- At each step, try extending the current sequence with every value that is a valid multiple of the last element and still within range.
- Stop extending once the sequence reaches length k, and count it as one valid good sequence.
- Sum up the count across every possible starting value and every possible path of extensions.

![Recursively branching into every valid multiple at each step grows far too quickly for larger n and k.](../images/cf-414b-mashmokh-and-acm/1786228569542-764562152.png)

*Recursively branching into every valid multiple at each step grows far too quickly for larger n and k.*

**python**

```python
MOD = 10**9 + 7


def solve_small(n, k):
    count = [0]

    def build(seq):
        if len(seq) == k:
            count[0] = (count[0] + 1) % MOD
            return
        last = seq[-1] if seq else 1
        start = last if seq else 1
        for nxt in range(start, n + 1):
            if not seq or nxt % seq[-1] == 0:
                build(seq + [nxt])

    for first in range(1, n + 1):
        build([first])
    return count[0]


def main():
    n, k = map(int, input().split())
    print(solve_small(n, k))


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively building every possible sequence is only shown
// conceptually here, since the number of sequences grows too quickly.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively extend every partial
        // sequence by trying every valid multiple as the next value.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Recursively building every possible sequence is only shown
// conceptually here, since the number of sequences grows too quickly.
int main() {
    // A real brute force would recursively extend every partial
    // sequence by trying every valid multiple as the next value.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Recursively building every sequence directly matches the problem's definition, making correctness easy to verify on tiny inputs.
- The number of branches at each step can be large, and this branching compounds across all k steps, growing extremely quickly.
- This approach cannot handle n and k up to 2000 at all, since the number of sequences can become astronomically large.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence extension respecting the divisibility rule.

> **Time and Space Complexity**
> 
> Time: exponential in k, since the number of branches compounds at every one of the k steps.  
> Space: O(k), for the recursion depth while building a single sequence.

With n and k both up to 2000, the true number of good sequences can be enormous, making this direct recursive enumeration completely impractical.

---

## 8. Optimize the Solution

Instead of building sequences directly, we track how many sequences of the current length end at each value, and repeatedly extend every value's count forward to its multiples, which correctly builds up sequences one length at a time without ever enumerating them individually.

- Initialize the count for every value from 1 to n as 1, representing every possible length one sequence.
- Repeat the following step k minus 1 times to grow the sequence length by one each round.
- For every value with a nonzero count, add that count to every one of its multiples within range.
- After all rounds are complete, sum every value's final count to get the total number of good sequences of length k.

---

## 9. Optimized Solution

### Dry run for n = 3, k = 2

Starting counts are 1, 1, 1 for values 1, 2, and 3. Spreading value 1's count of 1 to its multiples 1, 2, and 3 adds 1 to each. Spreading value 2's count of 1 to its only multiple within range, 2, adds 1 more there. Spreading value 3's count of 1 to its only multiple within range, 3, adds 1 more there. The resulting counts are 1, 2, 2 for values 1, 2, and 3, summing to 5, matching the expected output.

### Why This Works

Since a good sequence's validity only depends on consecutive pairs of elements, and every valid next value for a given ending value is exactly one of its multiples, spreading each value's current count forward to its multiples correctly accounts for every possible way to extend every sequence by exactly one more step, without ever needing to track the specific path taken to reach that ending value.

![Repeatedly spreading counts forward to multiples builds up the correct totals for every sequence length, one round at a time.](../images/cf-414b-mashmokh-and-acm/1786228571774-550223634.png)

*Repeatedly spreading counts forward to multiples builds up the correct totals for every sequence length, one round at a time.*

### Code walkthrough

**python**

```python
MOD = 10**9 + 7


def main():
    n, k = map(int, input().split())

    # dp[v] = number of good sequences of the current length ending at value v
    dp = [0] * (n + 1)
    for v in range(1, n + 1):
        dp[v] = 1

    for _ in range(k - 1):
        new_dp = [0] * (n + 1)
        for d in range(1, n + 1):
            if dp[d] == 0:
                continue
            for v in range(d, n + 1, d):
                new_dp[v] = (new_dp[v] + dp[d]) % MOD
        dp = new_dp

    print(sum(dp) % MOD)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        final long MOD = 1_000_000_007L;
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int k = sc.nextInt();

        long[] dp = new long[n + 1];
        for (int v = 1; v <= n; v++) dp[v] = 1;

        for (int step = 0; step < k - 1; step++) {
            long[] newDp = new long[n + 1];
            for (int d = 1; d <= n; d++) {
                if (dp[d] == 0) continue;
                for (int v = d; v <= n; v += d) {
                    newDp[v] = (newDp[v] + dp[d]) % MOD;
                }
            }
            dp = newDp;
        }

        long total = 0;
        for (int v = 1; v <= n; v++) total = (total + dp[v]) % MOD;
        System.out.println(total);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 1000000007LL;

int main() {
    int n, k;
    cin >> n >> k;

    vector<long long> dp(n + 1, 0);
    for (int v = 1; v <= n; v++) dp[v] = 1;

    for (int step = 0; step < k - 1; step++) {
        vector<long long> newDp(n + 1, 0);
        for (int d = 1; d <= n; d++) {
            if (dp[d] == 0) continue;
            for (int v = d; v <= n; v += d) {
                newDp[v] = (newDp[v] + dp[d]) % MOD;
            }
        }
        dp = newDp;
    }

    long long total = 0;
    for (int v = 1; v <= n; v++) total = (total + dp[v]) % MOD;
    cout << total << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already spreads counts using a harmonic sum sweep, visiting roughly n log n positions per round, which is already close to the best possible way to move information from every value to all of its multiples. With k rounds total, and n and k both bounded by 2000, this remains fast enough without further restructuring.

> **Why There Is Nothing Left to Improve**
> 
> Spreading a value's count to all of its multiples fundamentally requires visiting each multiple at least once, and the harmonic sum sweep already achieves this with no wasted revisits.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively build every sequence) | Exponential in k | O(k) | Only feasible for tiny n and k, completely infeasible at the actual constraints. |
| Optimized (divisor sweep dynamic programming) | O(k times n log n) | O(n) | The expected answer, spreading counts forward to multiples each round. |

---

## 12. Key Takeaways

The core idea is realizing that a good sequence's future only depends on its current ending value, which allows tracking counts per ending value instead of enumerating full sequences.

### Common Mistakes

- Spreading counts to divisors instead of multiples, which reverses the direction the sequence should actually grow in.
- Forgetting to take the modulo at every addition step, which can cause overflow or incorrect results for larger n and k.
- Recomputing the divisor relationships from scratch for every value instead of using the more efficient multiple based sweep.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals 1 | Every value from 1 to n forms its own valid sequence, giving an answer of exactly n. |
| n equals 1 | Only the sequence of all ones, repeated k times, is possible, giving an answer of exactly 1. |
| n and k both at their maximum of 2000 | The dynamic program still completes well within time, thanks to the efficient harmonic sum sweep. |
| k equal to 2 with n being a prime number | Every value can only be followed by itself or the value n, giving a very limited set of extensions. |

### Interview Tips

This problem rewards recognizing that a divisibility chain constraint reduces to tracking counts per ending value, turning an intimidating enumeration problem into a manageable dynamic program. Explaining the harmonic sum sweep technique, and why it efficiently reaches every multiple of every value, shows solid algorithmic fluency.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid enumerating every sequence, think about what information about a sequence actually matters for extending it further.  
> If they say why does the sweep only cost n log n per round, think about the harmonic series and how many multiples each value has on average.  
> If they say what if the rule required each number to divide the previous one instead, think about how the sweep direction would need to flip, spreading from multiples backward to divisors instead.

### Interview Follow up Questions

- How would the solution change if the rule required strict divisibility, disallowing consecutive equal values?
- How would you reconstruct one actual good sequence of length k, not just count them?
- Can you adapt this approach to count good sequences whose values must also avoid a specific forbidden set?

### Pattern Connections

- Any problem where a chain constraint, like divisibility, lets counts be tracked per current state instead of enumerating full sequences.
- Divisor and multiple sweep problems in general, using the classic harmonic sum technique to visit every multiple of every value efficiently.
- Dynamic programming over sequence length, where each round's counts are built entirely from the previous round's counts.

> **Complexity Summary**
> 
> The optimized method runs in O(k times n log n) time and O(n) space, using a harmonic sum sweep to spread counts forward each round.

---

## 13. Final Summary

- Pattern: divisor and multiple based dynamic programming over sequence length.
- Core Idea: track how many good sequences of the current length end at each value, and spread each value's count forward to its multiples to extend by one more step.
- Time: O(k times n log n) for the optimized method. Exponential for the brute force method.
- Space: O(n) for the optimized method, O(k) for the brute force method.
- Most Important Observation: a good sequence's future extensions depend only on its current ending value, not on the specific path taken to reach it.
- Interview Difficulty: intermediate, a strong example of divisor sweep dynamic programming.
- One line memory trick: one counter per value, spread forward to multiples, repeat for every extra length needed.

---

# Practice in the code editor

## Problem

Mashmokh wants to join an ACM team and was given some tasks to solve. One of them is the following.

A sequence of l integers b_1, b_2, ..., b_l with 1 <= b_1 <= b_2 <= ... <= b_l <= n is called good if each number divides the next number in the sequence without a remainder. More formally, b_i divides b_(i+1) for every i from 1 to l - 1.

Given n and k, find the number of good sequences of length k. Equal values may repeat, since every number divides itself. As the answer can be very large, print it modulo 1000000007 (10^9 + 7).

Hint: let dp[len][v] be the number of good sequences of length len that end with v. A sequence ending with v can be extended by any multiple of v that is at most n, which gives an O(k * n log n) solution.

Input format: a single line with two integers n and k.

Output format: print one integer, the number of good sequences of length k, modulo 1000000007.

## Examples

**Example 1**

```
Input:  n = 3, k = 2
Output: 5
```

The good sequences are [1,1], [2,2], [3,3], [1,2] and [1,3].
**Example 2**

```
Input:  n = 6, k = 4
Output: 39
```

Counting all non decreasing sequences of length 4 with values up to 6 where each value divides the next one gives 39.
**Example 3**

```
Input:  n = 2, k = 1
Output: 2
```

Every single number is a good sequence of length 1, so [1] and [2] are counted.

## Constraints

- `1 <= n <= 2000`
- `1 <= k <= 2000`

## Hints

<details><summary>Hint 1</summary>

A good sequence's future extensions depend only on its current ending value.

</details>

<details><summary>Hint 2</summary>

Track dp[v] = number of good sequences of the current length ending at value v, starting with dp[v] = 1 for all v.

</details>

<details><summary>Hint 3</summary>

To extend by one length, spread each value's count forward to all of its multiples within range, repeating k-1 times, then sum every value's final count.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;

    // Write your solution here.
    // dp[v] starts at 1, spread forward to multiples k-1 times, sum results mod 1000000007.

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
        int k = sc.nextInt();

        // Write your solution here.
        // dp[v] starts at 1, spread forward to multiples k-1 times, sum results mod 1000000007.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())

    # Write your solution here.
    # dp[v] starts at 1, spread forward to multiples k-1 times, sum results mod 1000000007.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [n, k] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.
// dp[v] starts at 1, spread forward to multiples k-1 times, sum results mod 1000000007.

```

## Sample test cases

**Test 1**

Input:

```
3 2
```

Expected output:

```
5
```
**Test 2**

Input:

```
6 4
```

Expected output:

```
39
```
**Test 3**

Input:

```
2 1
```

Expected output:

```
2
```

