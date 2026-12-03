# Balanced Array

Difficulty: **Beginner** · Level 1 · 12 min read · Tags: Constructive Algorithms, Math, Codeforces · Category: Strings

> A parity argument decides feasibility instantly, and a one line closed form construction builds the answer with no search at all.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1343b-balanced-array  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1343b-balanced-array

## Problem Statement

## Problem Statement

You are given an even positive integer n. Build an array of length n where the first n over 2 entries are all even, the last n over 2 entries are all odd, every entry in the whole array is distinct and positive, and the sum of the first half equals the sum of the second half.

If such an array exists, print it, any valid one is accepted. If it does not exist for the given n, say so instead.

| Constraint | Value |
|---|---|
| Array length n | 2 to 2 times 10^5, always even |
| Sum of n across all test cases | up to 2 times 10^5 |
| Each array entry | 1 to 10^9 |

> **Note**
> 
> It is explicitly stated that an answer is not guaranteed to exist for every n, so the first job is figuring out exactly which values of n are even possible.

## Pattern Detection

## Pattern Detection

Whenever a problem separates numbers strictly by parity, even ones in one group and odd ones in another, and then asks for equal sums between the groups, checking what the sum's own parity has to be is usually the fastest way to rule out impossible cases before attempting any construction.

![The parity argument behind feasibility](../images/cf-1343b-balanced-array/1786229384231-994846150.png)

*A sum of even numbers is always even. A sum of odd numbers flips parity with the count of numbers in it.*

- A sum of any number of even values is always even, no matter how many there are.
- A sum of m odd values has the same parity as m itself, since pairing up odd numbers always cancels their oddness two at a time.
- For the two sums to match, the odd half's parity has to line up with the even half's, which pins down a condition on m alone.

## Understand the Problem

## Understand the Problem

![The structure of a valid array](../images/cf-1343b-balanced-array/1786229386299-202644715.png)

*The array splits cleanly into an even half and an odd half, and the whole task is getting their sums to agree.*

Let m equal n over 2, the size of each half. The even half needs m distinct positive even numbers, and the odd half needs m distinct positive odd numbers, with both halves summing to the same total.

Since the sum of m even numbers is always even, and the sum of m odd numbers is even exactly when m itself is even, a matching pair of sums can only ever happen when m is even. When m is odd, the two sums can never agree, no matter which specific numbers are chosen.

> **Note**
> 
> So the very first check is whether n over 2 is even, which is the same as checking whether n is divisible by 4.

## Understand with Examples

## Understand with Examples

Take n = 4, so m = 2, which is even, meaning a valid array should exist.

![A valid split for n = 4](../images/cf-1343b-balanced-array/1786229388280-789014263.png)

*Evens 2 and 4 sum to 6, matching odds 1 and 5, which also sum to 6.*

- Evens: 2 and 4, summing to 6.
- Odds: 1 and 5, summing to 6 as well.

This matches the official sample output for n = 4 exactly. Now take n = 2, so m = 1, which is odd. No pair of one even number and one odd number can ever have equal value, since they always differ by an odd amount, so the official answer is NO, and the same reasoning rules out every other n where n over 2 is odd, matching the NO answers for n = 6 and n = 10 in the official examples.

## How Should We Think?

## How Should We Think?

Once m is confirmed even, build one concrete valid array instead of searching for one. Start from the simplest natural choices, the first m even numbers and the first m odd numbers, and see how far off their sums are, then patch the difference with one adjustment.

> 💡 **Think about it**
> 
> The first m even numbers, 2, 4, up to 2m, sum to m(m+1). The first m odd numbers, 1, 3, up to 2m minus 1, sum to m squared. Their difference is exactly m. If you are allowed to change just one of the odd numbers to a larger, still odd, still unused value, can you close that gap in one move?

- Keep the evens exactly as 2, 4, up to 2m, whose sum is m(m+1).
- Keep the first m minus 1 odd numbers, 1, 3, up to 2m minus 3, whose sum is (m minus 1) squared.
- Replace only the last odd number with whatever value makes the odd total reach m(m+1) as well.

## Brute Force Solution

## Brute Force Solution

Search over sets of m distinct even numbers and m distinct odd numbers, checking each pair of sets for a sum match.

![Searching for a matching pair of sets](../images/cf-1343b-balanced-array/1786229390766-167049949.png)

*Trying combination after combination of even and odd sets until a matching pair of sums turns up.*

**python**

```python
from itertools import combinations

def brute_force(n):
    m = n // 2
    even_pool = [2 * i for i in range(1, 50)]
    odd_pool = [2 * i - 1 for i in range(1, 50)]
    for evens in combinations(even_pool, m):
        target = sum(evens)
        for odds in combinations(odd_pool, m):
            if sum(odds) == target:
                return list(evens) + list(odds)
    return None
```

This works on tiny cases but the number of combinations to check grows extremely fast as m grows, and there is no guarantee a small search window even contains a match.

## Analyze the Brute Force

## Analyze the Brute Force

| Piece of the cost | Size |
|---|---|
| Even sets to try from a pool of size p | p choose m |
| Odd sets to try for each even set | p choose m again |
| With n up to 2 times 10^5 | far too many combinations, and no bound on how large the pool needs to be |

> **Why this fails at scale**
> 
> Beyond being slow, this approach does not even guarantee finding a match within any fixed search window, since the needed adjustment could require arbitrarily large numbers.

## Optimize the Solution

## Optimize the Solution

Build the array directly using the smallest possible fixed choices, then patch just one number to close the sum gap, guaranteeing both a match and that every value stays distinct and within bounds.

![The direct construction](../images/cf-1343b-balanced-array/1786229392382-929968462.png)

*Fixed evens, mostly fixed odds, and one adjusted odd number to force the sums to agree.*

- If m is odd, print NO immediately.
- Otherwise, output evens 2, 4, 6, up to 2m, summing to m(m+1).
- Output the first m minus 1 odd numbers, 1, 3, up to 2m minus 3, then one more odd number equal to 3m minus 1.
- Since m is even, 3m minus 1 is odd, it is strictly larger than every other odd number used, so it stays distinct, and the odd total becomes (m minus 1) squared plus (3m minus 1), which simplifies to exactly m(m+1), matching the even total.

> **Note**
> 
> 3m minus 1 stays comfortably within the allowed value bound of 10^9 for every n up to 2 times 10^5, so no overflow or range concerns come up.

## Optimized Solution

## Optimized Solution

One parity check followed by printing two straightforward sequences of numbers.

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    scanf("%d", &t);
    while (t--) {
        long long n;
        scanf("%lld", &n);
        long long m = n / 2;

        if (m % 2 != 0) {
            printf("NO\n");
            continue;
        }

        printf("YES\n");
        for (long long i = 1; i <= m; i++) {
            printf("%lld ", 2 * i);
        }
        for (long long i = 1; i <= m - 1; i++) {
            printf("%lld ", 2 * i - 1);
        }
        printf("%lld\n", 3 * m - 1);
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
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            long n = Long.parseLong(br.readLine().trim());
            long m = n / 2;

            if (m % 2 != 0) {
                sb.append("NO\n");
                continue;
            }

            sb.append("YES\n");
            for (long i = 1; i <= m; i++) {
                sb.append(2 * i).append(' ');
            }
            for (long i = 1; i <= m - 1; i++) {
                sb.append(2 * i - 1).append(' ');
            }
            sb.append(3 * m - 1).append('\n');
        }
        System.out.print(sb);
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
        m = n // 2

        if m % 2 != 0:
            out.append("NO")
            continue

        evens = [2 * i for i in range(1, m + 1)]
        odds = [2 * i - 1 for i in range(1, m)] + [3 * m - 1]

        out.append("YES")
        out.append(" ".join(map(str, evens + odds)))

    print("\n".join(out))

main()
```

Every test case does O(m) work just to print the array, which is unavoidable since the output itself has n numbers in it.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

Printing n numbers per test case already takes O(n) time, and that is unavoidable since the array itself has n entries that must all appear in the output. With the sum of n bounded by 2 times 10^5, the whole solution runs comfortably fast regardless.

The one practical detail worth double checking is output speed: using buffered or batched output instead of many small individual print calls avoids unnecessary overhead when n is large across many test cases.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for n up to 2*10^5? |
|---|---|---|---|
| Brute force search over sets | combinatorial explosion | grows with the search pool | No |
| Direct construction | O(n) per test case | O(n) to store and print the array | Yes, instantly |

Once the parity condition rules out impossible cases and a single closed form construction covers every remaining case, there is nothing left to search for.

## Key Takeaways

## Key Takeaways

- When a problem splits numbers by parity and demands equal sums between the groups, check the parity of each group's sum first, it often rules out entire ranges of input instantly.
- A sum of k odd numbers always shares k's own parity, a small fact worth having ready any time odd numbers and sums appear together.
- For constructive problems, starting from the simplest natural sequence and patching just one element to fix a leftover difference is a common and reliable pattern.
- Confirm that a patched value stays distinct from everything else used and within the allowed bounds before trusting a construction.

## Final Summary

## Final Summary

A valid array exists exactly when m, half the array length, is even, since a sum of even numbers is always even while a sum of m odd numbers only matches that parity when m itself is even.

When it exists, the simplest even numbers 2 through 2m and the simplest odd numbers 1 through 2m minus 3, plus one adjusted odd number 3m minus 1, always sum to the same total, m(m+1), giving a direct O(n) construction with no search involved.

---

The lesson worth carrying forward is to check the parity of a required sum before trying to construct anything, since it frequently eliminates half the input space in one line of reasoning.

---

# Practice in the code editor

## Problem

You are given a positive integer n, and it is guaranteed that n is even. You want to construct an array a of length n such that:
- the first n/2 elements of a are even (divisible by 2);
- the second n/2 elements of a are odd (not divisible by 2);
- all elements of a are distinct and positive;
- the sum of the first half equals the sum of the second half.

It is not guaranteed that such an array exists. You have to answer t independent test cases.

A valid array exists exactly when n is divisible by 4: the first half has an even sum, while the second half is a sum of n/2 odd numbers, which is even only when n/2 is even.

Codeforces accepts any valid array. This judge expects one fixed array: the first half is 2, 4, 6, ..., n, and the second half is 1, 3, 5, ..., n - 3 followed by the last element n - 1 + n/2, which makes the two sums equal.

Input format: the first line contains an integer t, the number of test cases. Each of the next t lines contains one even integer n.

Output format: for each test case, print NO on one line if no valid array exists. Otherwise print YES on one line and the n elements a_1, ..., a_n on the next line, separated by spaces.

## Examples

**Example 1**

```
Input:  t = 5, n = [2, 4, 6, 8, 10]
Output: NO
YES
2 4 1 5
NO
YES
2 4 6 8 1 3 5 11
NO
```

n = 2 and n = 6 and n = 10 are not divisible by 4, so the answer is NO. For n = 4: 2 + 4 = 6 and 1 + 5 = 6. For n = 8: 2 + 4 + 6 + 8 = 20 and 1 + 3 + 5 + 11 = 20, where 11 = 8 - 1 + 4.
**Example 2**

```
Input:  t = 1, n = [16]
Output: YES
2 4 6 8 10 12 14 16 1 3 5 7 9 11 13 23
```

The first half is 2, 4, ..., 16 with sum 72. The second half is 1, 3, ..., 13 with sum 49, followed by 16 - 1 + 8 = 23, giving 72 as well.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5`
- `n is even`
- `The sum of n over all test cases does not exceed 2 * 10^5`
- `Every printed element must satisfy 1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A sum of even numbers is always even. A sum of m odd numbers shares m's own parity.

</details>

<details><summary>Hint 2</summary>

Work out exactly what condition on m, half the array length, makes the two sums able to match at all.

</details>

<details><summary>Hint 3</summary>

When a match is possible, try the simplest even numbers and the simplest odd numbers first, then see how big the leftover difference between their sums is.

</details>

<details><summary>Hint 4</summary>

Adjust just one number in the odd half to close that leftover difference completely.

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
        // TODO: check if n / 2 is even, and if so print n / 2 even numbers
        // and n / 2 odd numbers with matching sums.
        cout << "NO" << "\n";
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
            // TODO: check if n / 2 is even, and if so print n / 2 even numbers
            // and n / 2 odd numbers with matching sums.
            System.out.println("NO");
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
        # TODO: check if n // 2 is even, and if so print n // 2 even numbers
        # and n // 2 odd numbers with matching sums.
        out.append("NO")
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
  // TODO: check if n / 2 is even, and if so print n / 2 even numbers
  // and n / 2 odd numbers with matching sums.
  out.push("NO");
}
console.log(out.join("\n"));

```

## Sample test cases

**Test 1**

Input:

```
5
2
4
6
8
10
```

Expected output:

```
NO
YES
2 4 1 5
NO
YES
2 4 6 8 1 3 5 11
NO
```

