# Johnny and Another Rating Drop

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: bitmasks, math · Category: Bit Manipulation Bitmasks

> Find the total bit-difference sum between every consecutive pair of integers from 0 to n, using a formula based on summing n divided by successive powers of 2.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1362c-johnny-and-another-rating-drop  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1362c-johnny-and-another-rating-drop

## Problem Statement

Consider the sequence of integers from 0 to n, written in binary and padded with leading zeros to the same length. The difference between two consecutive numbers is the number of bit positions where they differ. The unfairness of the whole sequence is the sum of these differences between every pair of neighboring numbers, from 0 and 1, up through n minus 1 and n. Find this total unfairness.

![Every step from one number to the next flips a specific block of trailing bits, and the length of that block determines how many positions differ.](../images/cf-1362c-johnny-and-another-rating-drop/1786262433401-329026482.png)

*Every step from one number to the next flips a specific block of trailing bits, and the length of that block determines how many positions differ.*

| Field | Detail |
|---|---|
| Problem Summary | Find the total number of differing bit positions summed across every pair of consecutive integers from 0 to n. |
| Input | Several test cases, each a single integer n. |
| Output | For each test case, the total unfairness. |
| Constraints | n is between 1 and 1000000000000000000. |
| Requirements | None beyond correctly summing the bit differences between every consecutive pair. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Trailing bit run length summed via Legendre-style counting. |
| Difficulty | Intermediate |
| Tags | Bitmasks, Math |
| Interview Focus | Recognizing that the number of differing bits between consecutive integers is exactly one more than the number of trailing zero bits in the larger of the two, turning the sum into a classic power-of-two counting formula. |

---

## Understand the Problem

Incrementing an integer by 1 always flips a specific, predictable block of its bits, every trailing 1 bit turns into a 0, and the first 0 bit encountered turns into a 1. The number of bit positions that differ between a number and the one right before it is therefore exactly one more than the count of trailing zero bits in that number, since those trailing zeros were the bits that used to be trailing ones before the increment.

> **A Simple Way to Picture This**
> 
> Picture an odometer with binary digits instead of decimal ones. Rolling from 0111 to 1000 flips every one of the four digits at once, since three trailing nines, so to speak, all roll over together with the leading digit. The number of digits that flip during any single step is always exactly one more than however many trailing zeros the new reading ends up showing.

---

## Understand with Examples

### Example: n = 5

Writing 0 through 5 in binary with matching lengths gives 000, 001, 010, 011, 100, and 101. Comparing each consecutive pair gives differences of 1, 2, 1, 3, and 1. Adding these together gives 1 plus 2 plus 1 plus 3 plus 1, which is 8, matching the expected answer.

![Each step's difference count equals one plus the number of trailing zero bits in the number being stepped into.](../images/cf-1362c-johnny-and-another-rating-drop/1786262435287-214417641.png)

*Each step's difference count equals one plus the number of trailing zero bits in the number being stepped into.*

### Example: n = 1

The only step here is from 0 to 1, which differs in exactly 1 bit position. Since 1 has zero trailing zero bits, the difference is 0 plus 1, which is 1, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for every integer i from 1 to n, the number of bit positions differing between i and i minus 1 equals one plus the count of trailing zero bits in i.  
>   
> Observation 2: summing one across every i from 1 to n contributes exactly n to the total.  
>   
> Observation 3: summing the trailing zero bit counts across every i from 1 to n is a classic counting problem, since the number of integers up to n divisible by 2 is n divided by 2, divisible by 4 is n divided by 4, and so on, and each such division contributes one more to the running total of trailing zero counts.  
>   
> Observation 4: adding up n divided by 2, n divided by 4, n divided by 8, and so on, using integer division, until the divisor exceeds n, gives the total sum of trailing zero counts across every integer from 1 to n.

![Summing n divided by every power of 2 directly counts the total number of trailing zero bits across the whole range.](../images/cf-1362c-johnny-and-another-rating-drop/1786262437012-819729024.png)

*Summing n divided by every power of 2 directly counts the total number of trailing zero bits across the whole range.*

This turns the whole problem into computing n plus the sum of n divided by 2, n divided by 4, n divided by 8, and so on, using integer division at each step.

---

## Brute Force Solution

A more roundabout way to solve this is to directly compute the difference between every pair of consecutive integers from 0 to n, using a bit count function, and sum these differences one at a time.

### Step by step algorithm

- Loop through every integer i from 1 to n.
- For each i, compute the exclusive or of i and i minus 1.
- Count the number of set bits in this exclusive or result, which gives the difference for this particular step.
- Sum these differences across every step from 1 to n to get the total unfairness.

![Directly computing and summing the bit difference at every single step eventually gives the total, but far too slowly for large n.](../images/cf-1362c-johnny-and-another-rating-drop/1786262438697-841088080.png)

*Directly computing and summing the bit difference at every single step eventually gives the total, but far too slowly for large n.*

**python**

```python
def brute_force(n):
    total = 0
    for i in range(1, n + 1):
        total += bin(i ^ (i - 1)).count("1")
    return total
```

**java**

```java
static long bruteForce(long n) {
    long total = 0;
    for (long i = 1; i <= n; i++) {
        total += Long.bitCount(i ^ (i - 1));
    }
    return total;
}
```

**cpp**

```cpp
long long bruteForce(long long n) {
    long long total = 0;
    for (long long i = 1; i <= n; i++) {
        total += __builtin_popcountll(i ^ (i - 1));
    }
    return total;
}
```

### Why the code is written this way

- Every consecutive pair is checked directly, exactly matching the problem's own definition of unfairness.
- The exclusive or of each pair directly reveals which bit positions differ between them.
- A running total accumulates the difference count found at every single step.

---

## Analyze the Brute Force

This method is correct, since it checks every consecutive pair directly against the problem's own definition. But n can reach up to a quintillion, making a loop that runs n times completely infeasible within any reasonable time limit.

> **Time and Space Complexity**
> 
> Time: O(n), far too slow for the largest allowed n.  
> Space: O(1) extra.

The brute force wastes enormous effort recomputing individual differences one at a time, when the total sum of trailing zero counts across the whole range can be computed directly using a well known counting formula, without ever looping through individual integers.

---

## Optimize the Solution

Recognize that the total unfairness equals n plus the total count of trailing zero bits across every integer from 1 to n, and compute that count directly by summing n divided by increasing powers of 2.

- Start the running total at n, accounting for the guaranteed single differing bit at every step.
- Repeatedly divide n by 2, then by 4, then by 8, and so on, using integer division, adding each result to the running total.
- Stop once the divisor exceeds n, since further terms would only ever contribute 0.
- Report the final running total as the answer.

---

## Optimized Solution

### Dry run for n = 11

Starting the total at 11, adding 11 divided by 2, which is 5, gives 16. Adding 11 divided by 4, which is 2, gives 18. Adding 11 divided by 8, which is 1, gives 19. Dividing by 16 gives 0, so the process stops. The final total is 19, matching the expected answer.

### Why This Works

Since every step from i minus 1 to i differs in exactly one plus the trailing zero count of i, summing 1 across every step accounts for the guaranteed base difference at each one, contributing n in total. The remaining sum of trailing zero counts across every integer from 1 to n follows the same reasoning as counting how many multiples of 2 exist up to n, then how many multiples of 4, and so on, since an integer contributes one trailing zero for every power of 2 that divides it, and this classic counting technique sums up to exactly the total trailing zero count across the whole range.

![Adding n divided by successive powers of 2 directly computes the total trailing zero count across the whole range.](../images/cf-1362c-johnny-and-another-rating-drop/1786262440193-862825515.png)

*Adding n divided by successive powers of 2 directly computes the total trailing zero count across the whole range.*

### Code walkthrough

**python**

```python
def solve(n):
    total = n
    divisor = 2
    while divisor <= n:
        total += n // divisor
        divisor *= 2
    return total
```

**java**

```java
static long solve(long n) {
    long total = n;
    long divisor = 2;
    while (divisor <= n) {
        total += n / divisor;
        divisor *= 2;
    }
    return total;
}
```

**cpp**

```cpp
long long solve(long long n) {
    long long total = n;
    long long divisor = 2;
    while (divisor <= n) {
        total += n / divisor;
        divisor *= 2;
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since the divisor doubles at every step, the loop runs only around 60 times even for the largest allowed n, since n itself fits comfortably within 60 bits. This is already logarithmic in n, and there is no meaningful way to make this any faster, since the sum genuinely requires accounting for every relevant power of 2.

> **Why There Is Only One Real Rule Here**
> 
> Once the loop over powers of 2 is recognized, the entire computation collapses into a small, fixed number of divisions and additions. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (sum differences one step at a time) | O(n) | O(1) extra | Correct but far too slow for large n. |
| Optimized (sum n divided by powers of 2) | O(log n) | O(1) extra | The expected answer, a small fixed number of divisions. |

---

## Key Takeaways

The core idea is that the bit difference at each step equals one plus the trailing zero count of the current number, and the total trailing zero count across an entire range can be computed directly by summing the range divided by successive powers of 2.

### Common Mistakes

- Attempting to loop through every integer up to n directly, which is far too slow given how large n can be.
- Forgetting the base contribution of n itself, from the guaranteed single differing bit at every step.
- Stopping the power of 2 loop too early or too late, either missing valid terms or wasting time on terms that contribute 0.
- Using a data type too small to hold n, since it can reach up to a quintillion.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | Only one step exists, from 0 to 1, giving an answer of exactly 1. |
| n is a power of 2 | The trailing zero count sum includes a full contribution from that specific power of 2 term. |
| Very large n, near the upper constraint | The logarithmic approach still finishes in only around 60 steps. |
| n is odd | The formula still applies directly without any special casing needed. |

### Interview Tips

This problem rewards recognizing the predictable structure of binary increments, that each step flips a block of trailing bits whose length depends only on trailing zero counts, and connecting this to the classic technique of summing a range divided by increasing powers of 2. Explaining this connection clearly demonstrates fluency with a widely reused counting pattern that also appears in problems like counting the exponent of a prime in a factorial.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the sequence started from some value other than 0, think about how the trailing zero count formula would need to be computed as a difference between two prefix sums instead of a single one.  
>   
> If they say can you compute the unfairness for a specific range of the sequence, not just from 0, think about applying the same formula twice and subtracting.  
>   
> If they say what if the numbers were compared in a different base instead of binary, think about how the trailing zero counting technique would generalize to that base's own powers instead of powers of 2.

### Interview Follow up Questions

- How would you compute the unfairness for a range starting from some value other than 0?
- What changes if the numbers were written and compared in base 3 or some other base instead of binary?
- Can you relate this trailing zero counting technique to computing the largest power of a prime dividing a factorial?
- How would you solve this if n could be even larger, beyond what fits in a standard 64-bit integer?

### Pattern Connections

- Trailing zero bit counting problems, where binary increment structure reveals a predictable, countable pattern.
- Range summation via powers of a base problems, the same technique used to count prime factor exponents in factorials.
- Bitmask difference problems, where exclusive or and popcount directly measure how two binary representations differ.

> **Complexity Summary**
> 
> The optimized method runs in O(log n) time and O(1) extra space, summing n divided by successive powers of 2.

---

## Final Summary

- Pattern: trailing bit run length summed via Legendre-style counting.
- Core Idea: the bit difference between consecutive integers equals one plus the trailing zero count, and the total trailing zero count across a range is found by summing that range divided by increasing powers of 2.
- Time: O(log n) for the optimized method. O(n) for the brute force.
- Space: O(1) extra for both methods.
- Most Important Observation: this is the same counting technique used to find the exponent of 2 in the factorial of n.
- Interview Difficulty: medium, a clean example of connecting binary increment structure to a classic power-of-two counting formula.
- One line memory trick: start with n, then keep adding n divided by 2, 4, 8, and so on.

---

# Practice in the code editor

## Problem

Johnny looks at the ratings of consecutive participants written in the binary system. He defines the difference between two numbers as the number of bit positions where one number has 0 and the other has 1, assuming both numbers are padded with leading zeros to the same length.

For example, the difference of 5 = 101 (binary) and 14 = 1110 (binary) equals 3, since 0101 and 1110 differ in 3 positions.

Johnny defines the unfairness of the contest as the sum of such differences counted over all pairs of neighbouring participants.

The rating sequence is the sequence of consecutive integers from 0 to n. Find the unfairness of this sequence, that is, the sum of the differences between i and i + 1 for every i from 0 to n - 1.

Input format: the first line contains an integer t, the number of test cases. Each of the next t lines contains one integer n.

Output format: for each test case print one line with the unfairness of the sequence 0, 1, ..., n.

## Examples

**Example 1**

```
Input:  t = 5, n = [5, 7, 11, 1, 2000000000000]
Output: 8
11
19
1
3999999999987
```

For n = 5 the numbers are 000, 001, 010, 011, 100, 101, and the neighbouring differences are 1, 2, 1, 3, 1, so the unfairness is 8. In general bit k changes floor(n / 2^k) times, so the answer is n + floor(n/2) + floor(n/4) + ...: for n = 7 it is 7 + 3 + 1 = 11, for n = 11 it is 11 + 5 + 2 + 1 = 19, and for n = 1 it is 1.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 10^18`

## Hints

<details><summary>Hint 1</summary>

The bit difference between i and i-1 equals one plus the number of trailing zero bits in i.

</details>

<details><summary>Hint 2</summary>

Summing 1 across every step from 1 to n contributes n to the total.

</details>

<details><summary>Hint 3</summary>

The sum of trailing zero counts across 1 to n equals n divided by 2, plus n divided by 4, plus n divided by 8, and so on.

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
        long long n;
        cin >> n;

        // Write your solution here.
        // Sum n divided by successive powers of 2, plus n itself.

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
            long n = sc.nextLong();

            // Write your solution here.
            // Sum n divided by successive powers of 2, plus n itself.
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

        # Write your solution here.
        # Sum n divided by successive powers of 2, plus n itself.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  let n = BigInt(lines[idx++]);

  // Write your solution here.
  // Sum n divided by successive powers of 2, plus n itself.
}

```

## Sample test cases

**Test 1**

Input:

```
5
5
7
11
1
2000000000000
```

Expected output:

```
8
11
19
1
3999999999987
```

