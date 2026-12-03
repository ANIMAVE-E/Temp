# Sport Mafia

Difficulty: **Beginner** · Level 1 · 12 min read · Tags: Math, Binary Search, Implementation, Codeforces · Category: Strings

> A candy counting puzzle that collapses to a single quadratic equation once you track only the number of put actions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1195b-sport-mafia  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1195b-sport-mafia

## Problem Statement

## Problem Statement

Alya performs n actions on a box of candies. The very first action always puts exactly 1 candy in. Every later action is either eating exactly 1 candy from the box, or putting in candies again, and each time she puts candies in, she puts in exactly 1 more than she did the previous time she put candies in.

After all n actions, the box has k candies left. Find how many of the n actions were eating actions.

| Constraint | Value |
|---|---|
| Total actions n | 1 to 10^9 |
| Final candy count k | 0 to 10^9 |
| Answer | guaranteed to exist and be unique |

> **Note**
> 
> The sequence of amounts put in is always 1, 2, 3, 4, and so on in that exact order, since each put is defined relative to the previous put, not to any fixed rule about which action number it is.

## Pattern Detection

## Pattern Detection

The amounts put into the box form the fixed sequence 1, 2, 3, and so on, regardless of how the eating actions are interspersed between them. That means the total number of puts alone determines the total candies ever put in, since it is just the sum of the first that many positive integers.

![Reducing the problem to one unknown](../images/cf-1195b-sport-mafia/1786230387852-878624368.png)

*The number of puts and the number of eats are the only two unknowns, and they must add up to n.*

- A running total built from a fixed, order independent sequence of additions is a strong hint to replace it with a closed form sum instead of tracking it step by step.
- Two quantities that must add up to a known total, with one clean equation connecting them, usually means the whole problem collapses to solving for a single unknown.

## Understand the Problem

## Understand the Problem

![One possible sequence of actions](../images/cf-1195b-sport-mafia/1786230389756-995807716.png)

*Puts always grow by exactly 1 more candy than the previous put, eats always remove exactly 1 candy.*

Suppose across all n actions there were exactly m actions that put candies in. Since puts always follow the pattern 1, 2, 3, and so on regardless of what happens in between, the total candies ever put in is 1 plus 2 plus all the way up to m, which is m times m plus 1, divided by 2.

The remaining n minus m actions are all eating actions, each removing exactly 1 candy. So the final candy count k equals the total put in minus the total eaten, that is, m(m+1)/2 minus (n minus m).

> **Note**
> 
> There is exactly one unknown here, m, the number of puts. Once m is known, the answer, the number eaten, is simply n minus m.

## Understand with Examples

## Understand with Examples

Take n = 9 total actions ending with k = 11 candies in the box.

![Solving for the number of puts](../images/cf-1195b-sport-mafia/1786230391424-766414522.png)

*Setting up and solving m(m+1)/2 minus (9 minus m) equals 11 gives m = 5.*

- Guess that there were m puts and 9 minus m eats.
- The total ever put in is m(m+1)/2.
- Set up the equation: m(m+1)/2 minus (9 minus m) equals 11.
- Solving gives m = 5, meaning 5 actions were puts and the remaining 9 minus 5 equals 4 actions were eats.

This matches the sequence described in the problem: put 1, put 2, eat, eat, put 3, eat, put 4, eat, put 5, which is 5 puts and 4 eats over 9 actions, ending with 1 + 2 minus 1 minus 1 + 3 minus 1 + 4 minus 1 + 5, which is 11.

The simplest case is n = 1, k = 1. With only one action, it must be the mandatory first put of 1 candy, so m = 1 and the number eaten is 0.

## How Should We Think?

## How Should We Think?

Write the final candy count purely as a function of m, the number of puts, since n is already known. As m grows by 1, the sum of puts grows by m plus 1, a positive amount, and the number of eats, n minus m, shrinks by 1, which also pushes the final total up by 1 more. So the final candy count only ever increases as m increases.

![Why the equation has a unique solution](../images/cf-1195b-sport-mafia/1786230393055-729108230.png)

*Every unit increase in the number of puts strictly increases the final candy count, so there is exactly one value of m that works.*

> 💡 **Think about it**
> 
> Since the final candy count is strictly increasing in m, you could binary search over m to find the value that produces exactly k. But this relationship is described by a simple quadratic equation. Is there a way to skip the search entirely?

- m(m+1)/2 minus (n minus m) equals k rearranges to m squared plus 3m minus 2 times (k plus n) equals 0, a plain quadratic in m.
- The quadratic formula gives m directly, and since m must be a positive whole number, rounding and a small correction step handles any floating point imprecision.

## Brute Force Solution

## Brute Force Solution

Try every possible number of puts m from 1 up to n, and for each one check whether it produces the given k.

![Linear scan over the number of puts](../images/cf-1195b-sport-mafia/1786230394619-89640506.png)

*Scan every candidate number of puts and stop at the one that matches k.*

**python**

```python
def brute_force(n, k):
    for m in range(1, n + 1):
        eaten = n - m
        put_total = m * (m + 1) // 2
        if put_total - eaten == k:
            return eaten
    return -1  # guaranteed not to happen
```

This checks every candidate directly and is easy to trust, which is exactly why it is useful for confirming the formula on small cases before relying on it.

## Analyze the Brute Force

## Analyze the Brute Force

| Piece of the cost | Size |
|---|---|
| Candidates for m checked | up to n |
| Work per candidate | O(1) |
| Total time | O(n) |

> **Why this fails at scale**
> 
> With n up to 10^9, a loop over every candidate is far too slow, even though each individual check is instant. The fix does not need a smarter check, it needs far fewer candidates.

## Optimize the Solution

## Optimize the Solution

Since the final candy count strictly increases as m increases, binary search over m already turns the O(n) scan into O(log n). But the exact relationship is simple enough to solve directly.

![From the candy equation to a direct formula](../images/cf-1195b-sport-mafia/1786230396114-104632437.png)

*Rearranging the equation into standard quadratic form lets the quadratic formula produce m in one step.*

- Start from m(m+1)/2 minus (n minus m) equals k.
- Multiply through and collect terms: m squared plus 3m minus 2(k plus n) equals 0.
- Apply the quadratic formula, keeping only the positive root, since m must be a positive count.
- Round to the nearest integer and nudge by 1 in either direction if needed to land exactly on the integer solution, guarding against floating point rounding.

> **Note**
> 
> Both binary search and the direct quadratic formula are valid here. The direct formula is used below since the relationship is clean enough to solve in closed form, but a binary search over m works identically and is worth knowing as the more general fallback for similar monotonic equations.

## Optimized Solution

## Optimized Solution

Compute m from the quadratic formula, correct for any rounding, then answer with n minus m.

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, k;
    cin >> n >> k;

    long long target = k + n;
    long long m = (long long)((-3.0 + sqrt(9.0 + 8.0 * (double)target)) / 2.0);

    // correct for floating point rounding
    while (m * (m + 3) / 2 < target) m++;
    while (m > 1 && (m - 1) * (m + 2) / 2 >= target) m--;

    cout << (n - m) << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong(), k = sc.nextLong();

        long target = k + n;
        long m = (long) ((-3.0 + Math.sqrt(9.0 + 8.0 * (double) target)) / 2.0);

        while (m * (m + 3) / 2 < target) m++;
        while (m > 1 && (m - 1) * (m + 2) / 2 >= target) m--;

        System.out.println(n - m);
    }
}
```

**python**

```python
import sys
import math

def main():
    n, k = map(int, sys.stdin.read().split())

    target = k + n
    m = int((-3 + math.isqrt(9 + 8 * target)) // 2)

    while m * (m + 3) // 2 < target:
        m += 1
    while m > 1 and (m - 1) * (m + 2) // 2 >= target:
        m -= 1

    print(n - m)

main()
```

math.isqrt gives an exact integer square root in Python, avoiding floating point error entirely, and the two correction loops in every language run at most a couple of times, keeping this solidly O(1).

## Further Optimization (If Possible)

## Further Optimization (If Possible)

The formula already runs in constant time, so there is nothing left to speed up asymptotically. The only real engineering concern is correctness under large values and floating point rounding.

- n and k can each be up to 10^9, so k plus n can approach 2 times 10^9, and squaring anything close to that overflows a 32 bit integer. Use 64 bit integers throughout.
- Prefer an exact integer square root, such as isqrt in Python or a manually verified integer square root routine in C++ and Java, over floating point square roots when the input size allows it, to avoid the correction loop entirely.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for n up to 10^9? |
|---|---|---|---|
| Brute force scan over m | O(n) | O(1) | No, too slow |
| Binary search over m | O(log n) | O(1) | Yes |
| Direct quadratic formula | O(1) | O(1) | Yes, instantly |

Recognizing that the final candy count is a simple, strictly increasing function of one unknown is what turns a linear scan into a single formula evaluation.

## Key Takeaways

## Key Takeaways

- A quantity built from a fixed, order independent sequence of additions, like puts always growing by 1 more than the last put, can usually be replaced by a closed form sum.
- When two unknowns must add up to a known total and one equation connects them, the problem reduces to solving for a single variable.
- Checking that an expression is strictly increasing in the unknown justifies both binary search and, when the expression is simple enough, a direct algebraic solution.
- Watch for integer overflow whenever an input near 10^9 gets squared or multiplied by another large value, and prefer exact integer arithmetic over floating point when it is available.

## Final Summary

## Final Summary

The candies put in always follow the fixed sequence 1, 2, 3, and so on, so the number of puts m alone determines both the total put in, m(m+1)/2, and, since puts plus eats equal n, the number eaten, n minus m. The final candy count is a strictly increasing function of m, giving exactly one valid value.

Solving m(m+1)/2 minus (n minus m) equals k as a quadratic in m gives that value directly in constant time, and the answer is simply n minus m.

---

The habit worth keeping is noticing when a process described step by step actually only depends on one count, here the number of puts, and collapsing the whole simulation into a single equation for that count.

---

# Practice in the code editor

## Problem

Alya puts candies into a box, which will serve as a prize. To do that, she performs n actions.

The first action always puts a single candy into the box. For each of the remaining actions she chooses one of two options:
- If the box contains at least one candy, she takes exactly one candy out and eats it. The number of candies in the box decreases by 1.
- She puts candies into the box, putting exactly 1 more candy than she put the previous time she used this option.

If the box is empty, only the second option is available. For example, the sequence put 1, put 2, eat, eat, put 3, eat, put 4, eat, put 5 has 9 actions, ends with 11 candies in the box, and Alya eats 4 candies.

You know the total number of actions n and the number of candies k in the box at the end. Find the number of candies Alya ate, that is, the number of actions of the first option. For the given n and k the answer always exists and it is unique.

Input format: a single line with two integers n and k: the total number of actions and the number of candies in the box at the end. It is guaranteed that the answer exists.

Output format: print one integer, the number of candies Alya ate.

## Examples

**Example 1**

```
Input:  n = 9, k = 11
Output: 4
```

Alya put candies in 5 times (1 + 2 + 3 + 4 + 5 = 15 candies) and ate 4 of them, leaving 11 candies after 9 actions. One possible order is: put 1, put 2, put 3, eat, eat, put 4, put 5, eat, eat.
**Example 2**

```
Input:  n = 5, k = 0
Output: 3
```

One possible order is: put 1, eat, put 2, eat, eat. Alya put in 1 + 2 = 3 candies and ate all 3, so the box is empty after 5 actions.

## Constraints

- `1 <= n <= 10^9`
- `0 <= k <= 10^9`
- `For every line the answer exists`

## Hints

<details><summary>Hint 1</summary>

The amounts put into the box always follow the fixed sequence 1, 2, 3, and so on, no matter how the eating actions are mixed in between.

</details>

<details><summary>Hint 2</summary>

If there are m puts, the total ever put in is m(m+1)/2, and the number eaten is n minus m.

</details>

<details><summary>Hint 3</summary>

Write the final candy count as a function of m alone, using n and k as known values.

</details>

<details><summary>Hint 4</summary>

Check that this function only ever increases as m increases, which means there is exactly one m that works, findable directly from a quadratic equation.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, k;
    cin >> n >> k;
    // TODO: find the number of puts m such that m(m+1)/2 - (n - m) == k,
    // then print n - m, the number of candies eaten.
    cout << 0 << "\n";
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong(), k = sc.nextLong();
        // TODO: find the number of puts m such that m(m+1)/2 - (n - m) == k,
        // then print n - m, the number of candies eaten.
        System.out.println(0);
    }
}

```

**python**

```python
import sys

def main():
    n, k = map(int, sys.stdin.read().split())
    # TODO: find the number of puts m such that m(m+1)//2 - (n - m) == k,
    # then print n - m, the number of candies eaten.
    print(0)

main()

```

**javascript**

```javascript
const [n, k] = require("fs").readFileSync("/dev/stdin", "utf8").trim().split(/\s+/).map(Number);
// TODO: find the number of puts m such that m*(m+1)/2 - (n - m) === k,
// then print n - m, the number of candies eaten.
console.log(0);

```

## Sample test cases

**Test 1**

Input:

```
9 11
```

Expected output:

```
4
```

