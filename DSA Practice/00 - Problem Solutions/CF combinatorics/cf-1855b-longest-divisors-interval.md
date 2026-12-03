# Longest Divisors Interval

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: Math, Number Theory, LCM · Category: CF combinatorics

> Find the largest interval of consecutive positive integers that all divide a given number n.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1855b-longest-divisors-interval  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1855b-longest-divisors-interval

## 1. Problem Statement

Given a positive integer n, find the largest possible size of an interval [l, r] of positive integers such that every integer in that interval divides n evenly.

![Looking for the longest run of divisors of n](../images/cf-1855b-longest-divisors-interval/1786228839234-851424361.png)

*Looking for the longest run of divisors of n*

| Field | Detail |
|---|---|
| Problem Summary | Find the interval [l, r] of positive integers where every value in the interval divides n, maximizing the interval size r-l+1. |
| Input | t test cases, each a single integer n. |
| Output | For each test case, one integer, the maximum interval size. |
| Constraints | 1 <= t <= 10^4, 1 <= n <= 10^18. |
| Requirements | The interval must be contiguous, meaning l, l+1, ..., r with no gaps, and every value in it must divide n. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Number theory greedy growth using least common multiple, rather than searching all possible intervals. |
| Difficulty | Easy |
| Tags | Math, Number Theory, LCM, GCD |
| Interview Focus | Recognizing that starting the interval at 1 is always at least as good as any other start, which collapses the search space enormously. |

---

## 3. Understand the Problem

An interval [l, r] is valid if every integer from l to r divides n. The size of the interval is r-l+1. The goal is to find the largest size over all valid intervals for a given n. A key idea is that any k consecutive integers dividing n means their least common multiple must also divide n, since the lcm is built entirely from those same numbers.

> **A Simple Way to Picture This**
> 
> Think of trying keys on a lock. Numbers 1, 2, 3, and so on are keys. A key fits if it divides n. The question is how many keys in a row, starting from some point, all fit at once. It turns out starting the search from key 1 is never a mistake, because the smallest set of consecutive keys is the easiest one to fit.

---

## 4. Understand with Examples

### Example: n = 40

Try the interval [4, 5]. Both 4 and 5 divide 40 evenly. No interval of size 3 exists here, since checking [1,2,3] fails on 3, because 40 is not divisible by 3. So the best size is 2.

![An interval of size 2 that fully divides 40](../images/cf-1855b-longest-divisors-interval/1786228846481-90933799.png)

*An interval of size 2 that fully divides 40*

### Example: n = 990990

Check starting from 1. Does 1 divide it, yes. Does 2 divide it, yes. Does 3 divide it, yes. Does 4 divide it, no. So the interval [1, 3] is valid and no longer interval starting at 1 exists, giving a best size of 3.

![Growing the interval from 1 until it breaks](../images/cf-1855b-longest-divisors-interval/1786228853978-374291886.png)

*Growing the interval from 1 until it breaks*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: If every number from l to r divides n, then their least common multiple also divides n, since lcm(l..r) is built purely from those numbers.  
>   
> Observation 2: Among all intervals of the same size k, the interval [1, k] has the smallest possible lcm, since 1, 2, ..., k are the smallest k consecutive integers.  
>   
> Observation 3: A smaller lcm is never harder to divide n by than a larger one. So if any interval of size k is valid, the interval [1, k] is guaranteed valid too.  
>   
> Observation 4: This means we never need to search other starting points, we only need to grow k starting at 1 as far as possible.

![Starting at 1 is never worse than any other start](../images/cf-1855b-longest-divisors-interval/1786228861162-310008850.png)

*Starting at 1 is never worse than any other start*

This turns the problem into a single growing process: keep extending k as long as lcm(1..k) still divides n, and stop the moment it does not.

---

## 6. Brute Force Solution

A direct way to solve this is to try every possible interval length, and for each length, try every possible starting point, checking whether all numbers in that range divide n.

### Step by step algorithm

- Try every interval length from 1 up to a small safe upper bound.
- For each length, try every starting point that could fit within that bound.
- For each candidate interval, check whether every integer in it divides n.
- Keep track of the largest length for which at least one valid interval was found.

![Checking every start and every length by hand](../images/cf-1855b-longest-divisors-interval/1786228868242-41710802.png)

*Checking every start and every length by hand*

**python**

```python
def max_interval(n):
    # brute force: try every interval length k starting from a guess upper bound,
    # and for each length try every start l, checking every element divides n
    best = 1
    # length can't reasonably exceed ~60 since lcm grows too fast, but we search plainly
    for length in range(1, 61):
        found = False
        for start in range(1, 61 - length + 1):
            ok = True
            for i in range(start, start + length):
                if n % i != 0:
                    ok = False
                    break
            if ok:
                found = True
                break
        if found:
            best = length
    return best


t = int(input())
for _ in range(t):
    n = int(input())
    print(max_interval(n))
```

**java**

```java
import java.util.*;
import java.math.BigInteger;

public class Main {
    static int maxInterval(long n) {
        // brute force over small candidate lengths and starts
        int best = 1;
        for (int length = 1; length <= 60; length++) {
            boolean found = false;
            for (long start = 1; start <= 60 - length + 1; start++) {
                boolean ok = true;
                for (long i = start; i < start + length; i++) {
                    if (n % i != 0) { ok = false; break; }
                }
                if (ok) { found = true; break; }
            }
            if (found) best = length;
        }
        return best;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            long n = sc.nextLong();
            sb.append(maxInterval(n)).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxInterval(long long n) {
    // brute force over small candidate lengths and starts
    int best = 1;
    for (int length = 1; length <= 60; length++) {
        bool found = false;
        for (long long start = 1; start <= 60 - length + 1; start++) {
            bool ok = true;
            for (long long i = start; i < start + length; i++) {
                if (n % i != 0) { ok = false; break; }
            }
            if (ok) { found = true; break; }
        }
        if (found) best = length;
    }
    return best;
}

int main() {
    int t; cin >> t;
    while (t--) {
        long long n; cin >> n;
        cout << maxInterval(n) << "\n";
    }
}
```

### Why the code is written this way

- The upper bound of 60 is safe because lcm(1..60) is astronomically larger than 10^18, so no valid interval can ever be that long.
- The innermost loop checks divisibility one number at a time and stops early the moment one fails, avoiding wasted checks.
- Every combination of start and length is tried independently, which is simple to reason about but repeats a lot of the same divisibility checks.

---

## 7. Analyze the Brute Force

This solution works because it exhaustively tries every interval within a safe bound, so it can never miss the true answer. It is simple and easy to verify by hand.

> **Time and Space Complexity**
> 
> Time: O(B^3) per test case where B is the small constant upper bound around 60, since it tries every length, every start, and every element check.  
> Space: O(1) extra space.

Limitation: this approach re-checks numbers like 1 and 2 over and over for every starting point tried, even though the earlier observation shows only starts at 1 ever matter.

---

## 8. Optimize the Solution

The key insight is that only intervals starting at 1 need to be considered, because they always have the smallest lcm among intervals of the same length, making them at least as likely to divide n as any other start.

- Maintain a running lcm value, beginning at 1 with k = 0.
- Try extending k by one, updating the running lcm using lcm(a, b) = a * b / gcd(a, b).
- If the new lcm still divides n, accept the extension and keep k.
- If the new lcm does not divide n, stop immediately, since no larger interval starting at 1 can work either.

---

## 9. Optimized Solution

### Dry run for n = 990990

Start with k=0, lcm=1. Extend to k=1: lcm becomes 1, and 990990 is divisible by 1, so accept. Extend to k=2: lcm becomes 2, still divides. Extend to k=3: lcm becomes 6, and 990990 divided by 6 is exact, so accept, k=3. Extend to k=4: lcm becomes 12, and 990990 is not divisible by 12, so stop. Final answer is 3.

### Why This Works

Because starting at 1 always gives the smallest possible lcm for any given interval length, the moment lcm(1..k+1) fails to divide n, no interval of length k+1 starting anywhere can work either. So stopping here is provably correct, not just a good guess.

![Growing k while the running lcm still divides n](../images/cf-1855b-longest-divisors-interval/1786228876603-410334806.png)

*Growing k while the running lcm still divides n*

### Code walkthrough

**python**

```python
import math

def max_interval(n):
    k = 0
    l = 1                          # running lcm(1..k)
    while True:
        nk = k + 1
        l2 = l * nk // math.gcd(l, nk)   # lcm(l, nk)
        if n % l2 != 0:
            break                  # extending to nk breaks divisibility
        l = l2
        k = nk
    return k


t = int(input())
for _ in range(t):
    n = int(input())
    print(max_interval(n))
```

**java**

```java
import java.util.*;

public class Main {
    static long gcd(long a, long b) { return b == 0 ? a : gcd(b, a % b); }

    static int maxInterval(long n) {
        int k = 0;
        long l = 1;                          // running lcm(1..k)
        while (true) {
            long nk = k + 1;
            long g = gcd(l, nk);
            long l2 = l / g * nk;             // lcm(l, nk), divide first to avoid overflow
            if (n % l2 != 0) break;           // extending to nk breaks divisibility
            l = l2;
            k = (int) nk;
        }
        return k;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            long n = sc.nextLong();
            sb.append(maxInterval(n)).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxInterval(long long n) {
    int k = 0;
    long long l = 1;                        // running lcm(1..k)
    while (true) {
        long long nk = k + 1;
        long long g = __gcd(l, nk);
        long long l2 = l / g * nk;           // lcm(l, nk), divide first to avoid overflow
        if (n % l2 != 0) break;              // extending to nk breaks divisibility
        l = l2;
        k = (int)nk;
    }
    return k;
}

int main() {
    int t; cin >> t;
    while (t--) {
        long long n; cin >> n;
        cout << maxInterval(n) << "\n";
    }
}
```

---

## 10. Further Optimization (If Possible)

This solution already runs in a handful of steps per test case, since the lcm grows so fast that k rarely exceeds about 45 even for n as large as 10^18. There is no meaningful further optimization needed.

> **Further Optimization**
> 
> Precomputing the sequence of lcm(1..k) values once, since it never depends on n, and reusing it for every test case saves repeated gcd computation across test cases.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute Force | O(B^3) per test case, B around 60 | O(1) | Fine to mention as a warm up, but too slow to be the final answer. |
| Optimized | O(log(max n)) per test case, roughly 45 steps at most | O(1) | This is the version to present as the final solution. |

---

## 12. Key Takeaways

The core trick is realizing the search space collapses to just one starting point, turning an interval search problem into a simple greedy growth using lcm.

### Common Mistakes

- Searching over all possible starting points instead of realizing only start = 1 matters.
- Overflowing when computing lcm without dividing by gcd first.
- Forgetting that n can be up to 10^18, requiring 64-bit integers.

### Edge Cases

| Case | Behavior |
|---|---|
| n = 1 | Only the interval [1,1] is valid, answer is 1. |
| n prime and large | Only 1 divides it besides itself, and the interval [1,1] is the best, answer is 1. |
| n = 10^18 | The running lcm still stops quickly, well within 64-bit range at every step. |

### Interview Tips

Explain the lcm argument clearly before coding. Interviewers want to see that you understand why starting at 1 is optimal, not just that you know the trick.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says a range of consecutive integers must all satisfy a divisibility property, think about combining them with lcm and growing from the smallest possible start.

### Interview Follow up Questions

- How would you prove that starting at 1 is always optimal?
- What is the maximum possible answer size for any n up to 10^18?
- How would the approach change if the condition were that n divides each i instead of the other way around?

### Pattern Connections

- Related to lcm and gcd based number theory problems in general.
- Similar greedy growth idea appears in problems about factorial divisibility and prime factor counting.

> **Complexity Summary**
> 
> Brute force O(B^3) per test case, optimized O(log(max n)) per test case, both O(1) extra space.

---

## 13. Final Summary

- Pattern: greedy growth using least common multiple.
- Core Idea: only the interval starting at 1 needs to be checked, since it has the smallest lcm for any given length.
- Time: O(log(max n)) per test case.
- Space: O(1) extra space.
- Most Important Observation: a smaller lcm can never be harder to divide by than a larger one, so start = 1 dominates every other start.
- Interview Difficulty: Easy.
- Memory Trick: grow the lcm from 1 until it stops dividing n.

---

# Practice in the code editor

## Problem

Given a positive integer n, find the maximum size of an interval [l, r] of positive integers such that, for every i in the interval (that is, l = 1. An interval of size 1 always exists, for example [1, 1], because every n is a multiple of 1. Note that n can be as large as 10^18, so the interval cannot be found by checking every possible l.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one integer n.

Output format: For each test case print one line with a single integer: the maximum size of a valid interval.

## Examples

**Example 1**

```
Input:  n = 2
Output: 2
```

Both 1 and 2 divide 2, so the interval [1, 2] of size 2 is valid. No interval of size 3 can work because it would contain a multiple of 3, which does not divide 2.
**Example 2**

```
Input:  t = 10, n values = [1, 40, 990990, 4204474560, 169958913706572972, 365988220345828080, 387701719537826430, 620196883578129853, 864802341280805662, 1000000000000000000]
Output: 1
2
3
6
4
22
3
1
2
2
```

n = 1: only [1, 1] works, size 1.
n = 40: [1, 2] or [4, 5] give size 2, while 3 does not divide 40.
n = 990990: 1, 2 and 3 divide it but 4 does not, size 3.
n = 4204474560: 1 through 6 divide it but 7 does not, size 6.
The remaining values give 4, 22, 3, 1, 2 and 2 in the same way.
**Example 3**

```
Input:  n = 999999999999999989
Output: 1
```

n is odd, so no two consecutive integers can both divide it (one of them is even). The answer is 1.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 10^18`

## Hints

<details><summary>Hint 1</summary>

If every number in an interval of length k divides n, so does their lcm.

</details>

<details><summary>Hint 2</summary>

The interval starting at 1 always has the smallest lcm among intervals of the same length.

</details>

<details><summary>Hint 3</summary>

Grow k from 1 while lcm(1..k) still divides n.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Read t test cases, each a single integer n (up to 10^18, use long long).
    // Find the max size of an interval of consecutive integers that all divide n.
    // TODO: implement
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        // Read t test cases, each a single integer n (up to 10^18, use long).
        // Find the max size of an interval of consecutive integers that all divide n.
        // TODO: implement
    }
}
```

**python**

```python
def solve():
    # Read t test cases, each a single integer n (up to 10^18).
    # Find the max size of an interval of consecutive integers that all divide n.
    # TODO: implement
    pass


solve()
```

**javascript**

```javascript
// Read t test cases, each a single integer n (up to 10^18, use BigInt).
// Find the max size of an interval of consecutive integers that all divide n.
// TODO: implement
```

## Sample test cases

**Test 1**

Input:

```
10
1
40
990990
4204474560
169958913706572972
365988220345828080
387701719537826430
620196883578129853
864802341280805662
1000000000000000000
```

Expected output:

```
1
2
3
6
4
22
3
1
2
2
```

