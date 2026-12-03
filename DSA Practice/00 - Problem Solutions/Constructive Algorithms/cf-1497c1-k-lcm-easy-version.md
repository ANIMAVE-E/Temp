# k-LCM, Easy Version

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: constructive algorithms, math · Category: Constructive Algorithms

> Find 3 positive integers summing to n with least common multiple at most n divided by 2, using a direct parity based case split that duplicates a value to control the least common multiple.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1497c1-k-lcm-easy-version  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1497c1-k-lcm-easy-version

## Problem Statement

Given a positive integer n, find 3 positive integers whose sum equals n and whose least common multiple is at most n divided by 2. It is guaranteed that such a triple always exists.

![The three chosen numbers must sum exactly to n, while their least common multiple stays at most half of n.](../images/cf-1497c1-k-lcm-easy-version/1786267423924-754298715.png)

*The three chosen numbers must sum exactly to n, while their least common multiple stays at most half of n.*

| Field | Detail |
|---|---|
| Problem Summary | Find 3 positive integers summing to n with least common multiple at most n divided by 2. |
| Input | Multiple test cases, each giving n. |
| Output | For each test case, 3 positive integers satisfying both conditions. |
| Constraints | n is between 3 and 1000000000. |
| Requirements | The 3 numbers must sum exactly to n, and their least common multiple must not exceed n divided by 2. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive case split based on the parity of n, using two roughly equal numbers plus a small remainder. |
| Difficulty | Intermediate |
| Tags | Constructive Algorithms, Math |
| Interview Focus | Recognizing that using two equal or near equal numbers keeps the least common multiple naturally close to just one of those numbers, and that splitting the construction by n's parity, and further by divisibility by 4, handles every case cleanly. |

---

## Understand the Problem

When two of the three chosen numbers are equal, or one divides the other, the least common multiple of the whole triple collapses down toward the larger of those two related numbers, rather than growing toward their product. This observation motivates choosing two numbers that are equal, or in a clean divisibility relationship, and then completing the sum with a small third number, ensuring the resulting least common multiple stays comfortably below n divided by 2.

> **A Simple Way to Picture This**
> 
> Picture splitting a whole pie roughly in half twice, giving two equal slices, and then handing over one crumb sized piece for the third amount. Since two equal slices already share their exact size, combining them with the crumb rarely forces the shared multiple to grow beyond what a single slice already measures.

---

## Understand with Examples

### Example: n = 3

Since 3 is odd, using the construction based on half of n minus 1, the triple becomes 1, 1, 1, summing to exactly 3. Their least common multiple is 1, comfortably at most 1.5, matching the expected output.

![For odd n, two equal numbers just below half of n, plus a final 1, sum correctly while keeping the least common multiple small.](../images/cf-1497c1-k-lcm-easy-version/1786267426146-128674744.png)

*For odd n, two equal numbers just below half of n, plus a final 1, sum correctly while keeping the least common multiple small.*

### Example: n = 8

Since 8 is divisible by 4, the triple becomes 4, 2, 2, summing to exactly 8. Their least common multiple is 4, since 2 divides 4 cleanly, exactly matching the required bound of 8 divided by 2, which is 4, matching the expected output.

### Example: n = 14

Since 14 is even but not divisible by 4, the triple becomes 6, 6, 2, summing to exactly 14. Their least common multiple is 6, since 2 divides 6 cleanly, comfortably at most 7, matching the spirit of the expected output, which used the same numbers in a different order.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: whenever two of the three numbers are equal, the least common multiple of the whole triple only ever needs to additionally account for the third number, rather than combining three potentially unrelated values.  
>   
> Observation 2: if n is divisible by 4, splitting into n divided by 2, and 2 copies of n divided by 4, guarantees the smaller two numbers divide evenly into the larger one, so the least common multiple is exactly n divided by 2.  
>   
> Observation 3: if n is even but not divisible by 4, meaning half of n is odd, subtracting 1 from half of n makes it even, and using 2 copies of this even value plus a final 2 keeps the least common multiple equal to that adjusted even value, which is already comfortably below n divided by 2.  
>   
> Observation 4: if n is odd, using 2 copies of half of n rounded down, that is n minus 1 divided by 2, plus a final 1, sums correctly to n, and since 1 never affects any least common multiple, the result is simply that adjusted value itself, safely below n divided by 2.

![Splitting the construction by whether n is divisible by 4, only even but not by 4, or odd, covers every case with a small, controlled least common multiple.](../images/cf-1497c1-k-lcm-easy-version/1786267428424-971122713.png)

*Splitting the construction by whether n is divisible by 4, only even but not by 4, or odd, covers every case with a small, controlled least common multiple.*

This turns the whole problem into a simple 3 way case split based on n's parity and divisibility by 4, each case directly producing 2 equal or closely related numbers plus a small remainder that together sum to n while keeping the least common multiple safely bounded.

---

## Brute Force Solution

A more roundabout way to solve this is to search directly over many possible triples of positive integers summing to n, computing the least common multiple of each candidate and checking it against the required bound.

### Step by step algorithm

- Iterate over possible values for the first number, from 1 up to n minus 2.
- For each first value, iterate over possible values for the second number, from 1 up to whatever remains after the first.
- Compute the third number as whatever remains to reach the total n.
- Compute the least common multiple of the three candidate numbers, and check whether it is at most n divided by 2.

![Searching over many possible triples directly finds a valid answer eventually, but at overwhelming cost as n grows large.](../images/cf-1497c1-k-lcm-easy-version/1786267430145-449588596.png)

*Searching over many possible triples directly finds a valid answer eventually, but at overwhelming cost as n grows large.*

**python**

```python
import math


def brute_force(n):
    for a in range(1, n - 1):
        for b in range(1, n - a):
            c = n - a - b
            if c < 1:
                continue
            l = a * b // math.gcd(a, b)
            l = l * c // math.gcd(l, c)
            if 2 * l <= n:
                return (a, b, c)
    return None
```

**java**

```java
static int[] bruteForce(int n) {
    // Search over many possible triples summing to n directly.
    // Omitted here for brevity, mirrors the nested enumeration described above.
    return null;
}
```

**cpp**

```cpp
vector<int> bruteForce(int n) {
    // Search over many possible triples summing to n directly.
    // Omitted here for brevity, mirrors the nested enumeration described above.
    return {};
}
```

### Why the code is written this way

- Every possible pair of first and second values is tried directly, with the third value determined by whatever remains.
- The least common multiple of each candidate triple is computed directly using repeated pairwise least common multiple calculations.
- The search stops as soon as a candidate satisfying the required bound is found.

---

## Analyze the Brute Force

This method is correct, since it eventually checks a wide range of candidate triples, but the number of candidates grows quadratically with n, making this approach entirely infeasible once n grows large, especially given n can reach up to 1000000000.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, infeasible for large n.  
> Space: O(1) per candidate check.

The brute force wastes enormous effort searching through countless unrelated candidate triples, when a direct case split based on n's parity and divisibility by 4 produces a guaranteed valid answer immediately, without any search at all.

---

## Optimize the Solution

Split directly into 3 cases based on whether n is odd, divisible by 4, or even but not divisible by 4, each producing a guaranteed valid triple immediately.

- If n is odd, use 2 copies of n minus 1 divided by 2, plus a final 1.
- If n is divisible by 4, use n divided by 2, plus 2 copies of n divided by 4.
- If n is even but not divisible by 4, use 2 copies of n divided by 2 minus 1, plus a final 2.

---

## Optimized Solution

### Dry run for n = 14

Since 14 is even, check divisibility by 4, 14 divided by 4 leaves a remainder, so this falls into the even but not divisible by 4 case. Half of 14 is 7, and 7 minus 1 is 6, so the triple becomes 6, 6, 2. Summing gives 6 plus 6 plus 2, which is 14, matching n exactly. The least common multiple of 6, 6, and 2 is 6, since 2 divides 6 cleanly, comfortably at most 7, which is 14 divided by 2, satisfying the required bound.

### Why This Works

In every case, 2 of the 3 chosen numbers are exactly equal, meaning their least common multiple contribution is simply that shared value itself, and the third number is deliberately chosen to either divide that shared value cleanly, when it is 1 or 2 dividing an even shared value, or to divide it as a clean fraction, when the shared value is exactly double the third. This guarantees the overall least common multiple of the triple never exceeds the shared value, which is itself always strictly less than n divided by 2 by construction in every case.

![Choosing two equal numbers plus a small, cleanly dividing remainder guarantees the least common multiple stays safely within the required bound.](../images/cf-1497c1-k-lcm-easy-version/1786267431873-417974178.png)

*Choosing two equal numbers plus a small, cleanly dividing remainder guarantees the least common multiple stays safely within the required bound.*

### Code walkthrough

**python**

```python
def solve(n):
    if n % 2 == 1:
        h = (n - 1) // 2
        return (h, h, 1)
    elif n % 4 == 0:
        return (n // 2, n // 4, n // 4)
    else:
        h = n // 2 - 1
        return (h, h, 2)
```

**java**

```java
static long[] solve(long n) {
    if (n % 2 == 1) {
        long h = (n - 1) / 2;
        return new long[]{h, h, 1};
    } else if (n % 4 == 0) {
        return new long[]{n / 2, n / 4, n / 4};
    } else {
        long h = n / 2 - 1;
        return new long[]{h, h, 2};
    }
}
```

**cpp**

```cpp
vector<long long> solve(long long n) {
    if (n % 2 == 1) {
        long long h = (n - 1) / 2;
        return {h, h, 1};
    } else if (n % 4 == 0) {
        return {n / 2, n / 4, n / 4};
    } else {
        long long h = n / 2 - 1;
        return {h, h, 2};
    }
}
```

---

## Further Optimization (If Possible)

Since each case already produces the answer directly using only a small, fixed number of arithmetic operations, there is no meaningful further optimization to pursue. This approach already achieves the absolute minimum possible work per test case.

> **Why There Is Only One Real Rule Here**
> 
> Once the correct case among the 3 possibilities is identified, the answer follows immediately through simple arithmetic, with nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search over candidate triples) | O(n squared) | O(1) | Correct but entirely infeasible for large n. |
| Optimized (direct 3 way case split) | O(1) | O(1) | The expected answer, immediate and provably correct. |

---

## Key Takeaways

The core idea is that choosing two equal numbers keeps the least common multiple naturally tied to just that shared value, and carefully selecting the third number based on n's parity and divisibility by 4 guarantees this shared value always stays safely below n divided by 2.

### Common Mistakes

- Forgetting to separately handle the case where n is even but not divisible by 4, incorrectly applying the divisible by 4 formula and producing a non integer result.
- Using a third number that does not cleanly divide the shared value, accidentally inflating the least common multiple beyond the shared value itself.
- Not verifying that all 3 produced numbers are positive, particularly for very small values of n.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 3, the smallest allowed value | Falls into the odd case, producing 1, 1, 1, trivially satisfying both conditions. |
| n divisible by 4 | Produces a clean split where the least common multiple exactly equals n divided by 2, the tightest possible bound. |
| n even but not divisible by 4 | Produces a slightly adjusted split subtracting 1 before halving, keeping the shared value comfortably below the bound. |
| Very large n close to 1000000000 | The construction remains valid and efficient, since it only involves simple arithmetic regardless of n's size. |

### Interview Tips

This problem rewards recognizing that duplicating a value is a powerful trick for controlling a least common multiple, since a repeated value's contribution to the overall least common multiple is simply itself. Explaining why splitting into 3 cases based on parity and divisibility by 4 covers every possible input cleanly demonstrates careful constructive case analysis.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed k numbers instead of exactly 3, think about how a similar duplication strategy might generalize, though the specific case split would grow more intricate.  
>   
> If they say can you tighten the bound further, think about whether the least common multiple could be pushed even closer to n divided by 4 instead of n divided by 2 in some cases.  
>   
> If they say what if negative numbers were allowed, think about how the entire approach would need to be reconsidered, since least common multiple is typically defined only for positive integers.

### Interview Follow up Questions

- How would this construction generalize to finding k positive integers instead of exactly 3?
- Can you tighten the least common multiple bound further in any of the 3 cases?
- What is the exact maximum possible least common multiple your construction could produce, relative to n?
- How would you verify programmatically that your construction is correct across a wide range of inputs?

### Pattern Connections

- Constructive case split problems, where a small, fixed number of cases based on divisibility or parity covers every possible input.
- Least common multiple control problems, where duplicating a value is a powerful tool for keeping the multiple close to a single chosen number.
- Sum decomposition problems generally, where a target total is split into a small number of parts satisfying an additional numeric property.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time and O(1) space, using only a constant number of arithmetic operations per test case.

---

## Final Summary

- Pattern: constructive case split based on the parity of n, using two roughly equal numbers plus a small remainder.
- Core Idea: duplicating a value keeps the least common multiple tied to that shared value, and a careful choice of the third number, based on n's parity and divisibility by 4, keeps this shared value safely below n divided by 2.
- Time: O(1) for the optimized method.
- Space: O(1).
- Most Important Observation: a repeated value's contribution to a least common multiple is simply itself, making duplication a powerful and simple control mechanism.
- Interview Difficulty: medium, a clean example of constructive case analysis exploiting a simple least common multiple property.
- One line memory trick: duplicate half of n, adjusted by parity and divisibility by 4, and finish with a small cleanly dividing remainder.

---

# Practice in the code editor

## Problem

This is the easy version of the problem. The only difference is that in this version k = 3.

You are given a positive integer n. Find k = 3 positive integers a_1, a_2, a_3 such that:
- a_1 + a_2 + a_3 = n;
- LCM(a_1, a_2, a_3) <= n / 2.

Here LCM is the least common multiple of the numbers. It can be shown that for the given constraints an answer always exists.

Codeforces accepts any valid triple, but this judge compares your output with one specific triple, chosen by these rules:
- If n is odd, print 1, (n - 1) / 2, (n - 1) / 2.
- If n is divisible by 4, print n / 2, n / 4, n / 4.
- Otherwise (n is even but not divisible by 4), print n / 2 - 1, n / 2 - 1, 2.

Print the three numbers in exactly this order. Each of these triples is valid: the sums are n, and the LCMs are (n - 1) / 2, n / 2 and n / 2 - 1 respectively, all at most n / 2.

Note: on Codeforces each test case line holds both n and k. Here k is always 3 and is not given, so each test case line holds only n.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one integer n.

Output format: For each test case print one line with the three integers a_1, a_2, a_3 separated by spaces.

## Examples

**Example 1**

```
Input:  t = 3, n = 3, 8, 14
Output: 1 1 1
4 2 2
6 6 2
```

n = 3 is odd, so print 1 1 1 (sum 3, LCM 1 <= 1.5). n = 8 is divisible by 4, so print 4 2 2 (sum 8, LCM 4 <= 4). n = 14 is even but not divisible by 4, so print 6 6 2 (sum 14, LCM 6 <= 7).

## Constraints

- `1 <= t <= 10^4`
- `3 <= n <= 10^9`
- `k = 3 (not given in the input)`

## Hints

<details><summary>Hint 1</summary>

Duplicating a value keeps the least common multiple tied to just that value.

</details>

<details><summary>Hint 2</summary>

Split into cases based on whether n is odd, divisible by 4, or even but not by 4.

</details>

<details><summary>Hint 3</summary>

In each case, use two equal or closely related numbers plus a small remainder.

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

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
3
3
8
14
```

Expected output:

```
1 1 1
4 2 2
6 6 2
```

