# Another Problem About Dividing Numbers

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: constructive algorithms, math · Category: Constructive Algorithms

> Determine whether two integers can be made equal using exactly k division moves, using a gcd based minimum and a prime factorization based maximum to define the achievable range.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1538d-equalizing-by-division  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1538d-equalizing-by-division

## Problem Statement

Given two integers a and b, a move consists of dividing either a or b by any integer greater than 1 that evenly divides it. Determine whether a and b can be made exactly equal using exactly k moves, no more and no fewer.

![Each move must strictly reduce either a or b by dividing out some factor greater than 1.](../images/cf-1538d-equalizing-by-division/1786267983603-878536103.png)

*Each move must strictly reduce either a or b by dividing out some factor greater than 1.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a and b can be made equal using exactly k division moves, where each move divides one of them by a factor greater than 1. |
| Input | Multiple test cases, each giving 3 integers a, b, and k. |
| Output | For each test case, Yes if exactly k moves can make a equal to b, No otherwise. |
| Constraints | a, b, and k are each up to 1000000000. |
| Requirements | Exactly k moves must be used, no more and no fewer, and every move must strictly divide the chosen number by a factor greater than 1. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prime factorization based range determination, exploiting the freedom to split a total reduction into anywhere from 1 up to its full count of prime factors. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Math |
| Interview Focus | Recognizing that reducing a number down to any target divisor can be split into any number of moves between 1 and its count of prime factors, with multiplicity, and that this flexibility determines exactly which totals of k are achievable. |

---

## Understand the Problem

Reducing a to any particular target value can be accomplished in a single move, by dividing by the entire needed factor at once, or spread across as many moves as that factor has prime factors, dividing out one prime at a time, or anything in between by grouping the prime factors into however many moves are desired. Since both a and b can independently be reduced all the way down to 1, and 1 trivially equals 1, the largest possible number of moves is the total count of prime factors, with multiplicity, of both a and b combined. The smallest possible number of moves depends on how far each of a and b already sits above their greatest common divisor, since reducing both down to that shared value is the cheapest way to make them equal.

> **A Simple Way to Picture This**
> 
> Picture each number as a bag of prime factor tokens. Removing tokens one at a time takes many small moves, while removing a whole handful at once takes just a single move. Since both bags can be fully emptied down to nothing, matching each other trivially at that point, the total number of moves available ranges smoothly between the minimum needed to reach their shared common ground and the maximum needed to empty both bags completely.

---

## Understand with Examples

### Example: a = 36, b = 48, k = 2

The greatest common divisor of 36 and 48 is 12. Since 36 is 3 times 12, one move suffices to reduce it, and since 48 is 4 times 12, one move suffices to reduce that as well, giving a minimum of 2 moves. With exactly 2 moves requested, dividing 36 by 3 and 48 by 4 achieves equality at 12, matching the expected output of YES.

![The minimum number of moves needed reduces each number to their greatest common divisor using the fewest possible steps on each side.](../images/cf-1538d-equalizing-by-division/1786267985574-500656658.png)

*The minimum number of moves needed reduces each number to their greatest common divisor using the fewest possible steps on each side.*

### Example: a = 1000000000, b = 1000000000, k = 1000000000

Since a and b are already equal, the count of prime factors of each, with multiplicity, is 18, since 1000000000 factors as 2 raised to the 9th power times 5 raised to the 9th power. The maximum possible number of moves, reducing both all the way to 1, is 18 plus 18, which is 36. Since the requested k, 1000000000, vastly exceeds this maximum, the answer is NO, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the greatest common divisor of a and b represents the natural cheapest shared target, and reducing each of a and b down to it requires at most 1 move per side, giving the minimum possible total moves.  
>   
> Observation 2: reducing a number down to any specific target can always be split into anywhere from 1 move up to as many moves as that reduction has prime factors, with multiplicity, simply by grouping those prime factors into fewer or more individual divisions.  
>   
> Observation 3: the absolute maximum number of moves is achieved by reducing both a and b all the way down to 1, one prime factor at a time, giving a total equal to the combined count of prime factors, with multiplicity, of the original a and b.  
>   
> Observation 4: when a and b are already equal from the start, achieving exactly 1 move is impossible, since any single move only touches one of the two numbers, immediately breaking their equality with no further move available to restore it, while every other value from 0, or from 2 up through the maximum, remains achievable.

![The achievable range of exact move counts stretches from the minimum needed to reach the greatest common divisor up to the maximum needed to empty both numbers entirely, with a special gap at exactly 1 move when the numbers start already equal.](../images/cf-1538d-equalizing-by-division/1786267987749-875379933.png)

*The achievable range of exact move counts stretches from the minimum needed to reach the greatest common divisor up to the maximum needed to empty both numbers entirely, with a special gap at exactly 1 move when the numbers start already equal.*

This turns the whole problem into computing the minimum moves needed to reach the greatest common divisor, the maximum moves needed to fully reduce both numbers to 1 using their total prime factor count, and checking whether k falls within this range, with a special exception excluding exactly 1 move whenever a and b already start equal.

---

## Brute Force Solution

A more roundabout way to solve this is to explore every possible sequence of moves directly, tracking every distinct move count at which a and b become equal, using a search over all reachable divisor states.

### Step by step algorithm

- Starting from the initial values of a and b, explore every possible single move, dividing either a or b by any valid factor greater than 1.
- Track every distinct pair of values reached, along with how many moves it took to reach them.
- Whenever a reached pair has equal values, record that specific move count as achievable.
- Continue exploring until no new states are reachable, then check whether the requested k was ever recorded as achievable.

![Exploring every possible sequence of moves directly finds every achievable move count, but at overwhelming cost as the numbers grow large.](../images/cf-1538d-equalizing-by-division/1786267989368-666738464.png)

*Exploring every possible sequence of moves directly finds every achievable move count, but at overwhelming cost as the numbers grow large.*

**python**

```python
from collections import deque


def divisors_gt1(n):
    return [c for c in range(2, n + 1) if n % c == 0]


def brute_force(a, b, max_k):
    seen = {(a, b, 0)}
    reachable = set()
    if a == b:
        reachable.add(0)
    queue = deque([(a, b, 0)])
    while queue:
        ca, cb, moves = queue.popleft()
        if moves >= max_k:
            continue
        for c in divisors_gt1(ca):
            state = (ca // c, cb, moves + 1)
            if state not in seen:
                seen.add(state)
                if state[0] == state[1]:
                    reachable.add(state[2])
                queue.append(state)
        for c in divisors_gt1(cb):
            state = (ca, cb // c, moves + 1)
            if state not in seen:
                seen.add(state)
                if state[0] == state[1]:
                    reachable.add(state[2])
                queue.append(state)
    return reachable
```

**java**

```java
static Set<Integer> bruteForce(int a, int b, int maxK) {
    // Explore every possible move sequence directly, tracking achievable move counts.
    // Omitted here for brevity, mirrors the breadth first search described above.
    return new HashSet<>();
}
```

**cpp**

```cpp
set<int> bruteForce(int a, int b, int maxK) {
    // Explore every possible move sequence directly, tracking achievable move counts.
    // Omitted here for brevity, mirrors the breadth first search described above.
    return {};
}
```

### Why the code is written this way

- Every possible divisor greater than 1 is tried as a valid move for either number at each step.
- Every newly reached state is tracked to avoid revisiting the same combination of values and move count.
- Whenever a reached state has equal values, its move count is recorded as achievable.

---

## Analyze the Brute Force

This method is correct, since it explores every reachable state directly, but the number of distinct reachable states grows extremely quickly, and the number of possible divisors for large values can itself be substantial, making this approach entirely infeasible once a, b, or k grow large, especially given they can each reach up to 1000000000.

> **Time and Space Complexity**
> 
> Time: exponential in the worst case, since the state space grows with every possible combination of remaining divisors.  
> Space: exponential, storing every reachable state.

The brute force wastes enormous effort exploring countless intermediate states, when a direct computation based on prime factorization and the greatest common divisor determines the exact achievable range of move counts immediately.

---

## Optimize the Solution

Compute the greatest common divisor of a and b, the minimum moves needed to reach it, and the maximum moves needed to fully reduce both to 1, then check whether k falls within this range, excluding exactly 1 move when a already equals b.

- Compute the greatest common divisor of a and b.
- Compute the minimum moves needed as 1 for each of a and b that currently exceeds this greatest common divisor.
- Compute the maximum moves needed as the total count of prime factors, with multiplicity, of the original a and b.
- If a already equals b, the answer is Yes exactly when k equals 0, or when k falls between 2 and the maximum, inclusive.
- Otherwise, the answer is Yes exactly when k falls between the minimum and the maximum, inclusive.

---

## Optimized Solution

### Dry run for a = 2, b = 8, k = 1

The greatest common divisor of 2 and 8 is 2. Since a already equals this greatest common divisor, no move is needed on a's side. Since b is 4 times this greatest common divisor, exactly 1 move suffices to reduce it, giving a minimum of 1 move. The maximum moves needed is the prime factor count of 2, which is 1, plus the prime factor count of 8, which is 3, giving a maximum of 4. Since the requested k, 1, falls within the range from 1 to 4, the answer is YES, matching the expected output.

### Why This Works

Since reducing a number down to any specific target can always be split into anywhere from 1 move up to its full count of prime factors, every value within the range from the minimum needed to reach the greatest common divisor up to the maximum needed to fully reduce both numbers to 1 is achievable, by choosing progressively finer or coarser groupings of the required prime factor removals on each side. The single exception occurs when a and b already start equal, since achieving exactly 1 total move is structurally impossible, as any lone move can only ever touch one of the two numbers, immediately breaking their initial equality with no remaining move to restore it.

![Every move count between the minimum and maximum is achievable by adjusting how finely the required prime factor removals are grouped into individual moves.](../images/cf-1538d-equalizing-by-division/1786267991013-623260877.png)

*Every move count between the minimum and maximum is achievable by adjusting how finely the required prime factor removals are grouped into individual moves.*

### Code walkthrough

**python**

```python
import math


def prime_factor_count(n):
    count = 0
    d = 2
    while d * d <= n:
        while n % d == 0:
            count += 1
            n //= d
        d += 1
    if n > 1:
        count += 1
    return count


def solve(a, b, k):
    g = math.gcd(a, b)
    need_a = 1 if a > g else 0
    need_b = 1 if b > g else 0
    min_k = need_a + need_b
    max_k = prime_factor_count(a) + prime_factor_count(b)

    if a == b:
        return k == 0 or (2 <= k <= max_k)
    return min_k <= k <= max_k
```

**java**

```java
static boolean solve(long a, long b, long k) {
    long g = gcd(a, b);
    int needA = a > g ? 1 : 0;
    int needB = b > g ? 1 : 0;
    long minK = needA + needB;
    long maxK = primeFactorCount(a) + primeFactorCount(b);

    if (a == b) {
        return k == 0 || (k >= 2 && k <= maxK);
    }
    return k >= minK && k <= maxK;
}
```

**cpp**

```cpp
bool solve(long long a, long long b, long long k) {
    long long g = __gcd(a, b);
    int needA = a > g ? 1 : 0;
    int needB = b > g ? 1 : 0;
    long long minK = needA + needB;
    long long maxK = primeFactorCount(a) + primeFactorCount(b);

    if (a == b) {
        return k == 0 || (k >= 2 && k <= maxK);
    }
    return k >= minK && k <= maxK;
}
```

---

## Further Optimization (If Possible)

Since computing the greatest common divisor and factoring each number into its prime factors both run in time proportional to the square root of the values involved, and each test case requires only a small, fixed number of such computations, this approach already runs comfortably within the given constraints. There is no meaningful further optimization to pursue.

> **Why There Is Only One Real Rule Here**
> 
> Once the minimum and maximum achievable move counts are known, checking whether k falls within that range, with the single equal-numbers exception, is already the simplest possible correctness check.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explore every move sequence) | Exponential | Exponential | Correct but entirely infeasible for the given constraints. |
| Optimized (gcd and prime factorization range check) | O(square root of the maximum value) | O(1) | The expected answer, computed directly without any search. |

---

## Key Takeaways

The core idea is that the achievable range of exact move counts stretches from the minimum needed to reach the greatest common divisor up to the maximum needed to fully reduce both numbers to 1, since prime factor removals can always be grouped into more or fewer moves, with the single exception that exactly 1 move is never achievable when the numbers already start equal.

### Common Mistakes

- Forgetting the special exception for exactly 1 move when a and b already start equal, incorrectly reporting Yes in that specific case.
- Computing the maximum achievable moves based on the greatest common divisor's reduction alone, rather than the full prime factor count of the original a and b.
- Miscounting prime factors by counting distinct primes instead of counting them with their full multiplicity.

### Edge Cases

| Case | Detail |
|---|---|
| a already equals b | Achievable move counts are 0, or anywhere from 2 up to the maximum, explicitly excluding exactly 1. |
| k equals 0 | Achievable only when a already equals b from the start. |
| One of a or b already equals their greatest common divisor | The minimum achievable moves reduces to just 1, needed only on the other side. |
| k exceeds the maximum possible moves | Always No, regardless of any other property of a and b. |

### Interview Tips

This problem rewards recognizing that the flexibility to group prime factor removals into anywhere from 1 to many moves creates a smooth, continuous range of achievable totals, and separately noticing the subtle but important edge case where starting from equal numbers structurally forbids exactly 1 move. Explaining both the range argument and this specific exception clearly demonstrates careful, complete reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if moves needed to alternate strictly between a and b, think about how this would introduce parity constraints on which move counts remain achievable.  
>   
> If they say can you construct an explicit sequence of moves achieving a given valid k, think about splitting the needed prime factors between the 2 sides in whatever proportion matches the requested total.  
>   
> If they say what if the operation instead multiplied by a factor rather than dividing, think about how the achievable range would need to be reframed entirely around growth rather than reduction.

### Interview Follow up Questions

- How would you construct an explicit sequence of moves achieving a specific valid value of k?
- What changes if moves had to alternate strictly between operating on a and on b?
- How would the achievable range change if the operation instead multiplied by a factor instead of dividing?
- Can you determine the achievable range if 3 numbers needed to be made equal instead of just 2?

### Pattern Connections

- Prime factorization based range problems, where the flexibility to group factors into fewer or more moves determines a continuous achievable interval.
- Greatest common divisor based construction problems, where the shared common ground of 2 numbers anchors the cheapest possible equalizing strategy.
- Parity and structural exception problems generally, where an otherwise smooth range of achievable values has a specific, provable gap due to a structural constraint.

> **Complexity Summary**
> 
> The optimized method runs in O(square root of the maximum value) time and O(1) space, dominated by computing the prime factorization of a and b.

---

## Final Summary

- Pattern: prime factorization based range determination, exploiting the freedom to split a total reduction into anywhere from 1 up to its full count of prime factors.
- Core Idea: the achievable exact move counts range from reaching the greatest common divisor up to fully reducing both numbers to 1, except exactly 1 move is impossible when the numbers already start equal.
- Time: O(square root of the maximum value) for the optimized method, exponential for the brute force.
- Space: O(1) for the optimized method.
- Most Important Observation: prime factor removals can always be grouped into more or fewer individual moves, making every value in the achievable range reachable.
- Interview Difficulty: hard, a subtle combination of prime factorization reasoning and a specific structural exception.
- One line memory trick: check k against the gcd based minimum and the total prime factor based maximum, excluding exactly 1 when already equal.

---

# Practice in the code editor

## Problem

You are given two integers a and b. In one turn, you can do one of the following operations:
- take an integer c (c > 1 and a must be divisible by c) and replace a with a / c;
- take an integer c (c > 1 and b must be divisible by c) and replace b with b / c.

Your goal is to make a equal to b using exactly k turns.

For example, the numbers a = 36 and b = 48 can be made equal in 4 moves:
- c = 6, divide b by c, so a = 36, b = 8;
- c = 2, divide a by c, so a = 18, b = 8;
- c = 9, divide a by c, so a = 2, b = 8;
- c = 4, divide b by c, so a = 2, b = 2.

For the given numbers a and b, determine whether it is possible to make them equal using exactly k turns. Every one of the k turns must be a real division by some c > 1; you cannot skip a turn.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains three integers a, b and k.

Output format: For each test case print YES on its own line if a and b can be made equal in exactly k turns, otherwise print NO.

## Examples

**Example 1**

```
Input:  t = 8, cases (a, b, k) = (36,48,2), (36,48,3), (36,48,4), (2,8,1), (2,8,2), (1000000000,1000000000,1000000000), (1,2,1), (2,2,1)
Output: YES
YES
YES
YES
YES
NO
YES
NO
```

36 and 48 can become equal in 2 turns (36 / 3 = 12 and 48 / 4 = 12), in 3 turns and in 4 turns, so YES three times. 2 and 8 work in 1 turn (8 / 4 = 2) and in 2 turns (2 / 2 = 1 and 8 / 8 = 1). 10^9 has only 18 prime factors, so a and b together allow at most 36 turns, far fewer than 10^9: NO. 1 and 2 work in 1 turn (2 / 2 = 1): YES. 2 and 2 are already equal, but one turn would change exactly one of them and make them differ: NO.

## Constraints

- `1 <= t <= 10^4`
- `1 <= a, b, k <= 10^9`

## Hints

<details><summary>Hint 1</summary>

The minimum moves needed reduces each of a and b to their greatest common divisor.

</details>

<details><summary>Hint 2</summary>

The maximum moves needed reduces both a and b all the way to 1, using their total prime factor count.

</details>

<details><summary>Hint 3</summary>

Exactly 1 move is always impossible whenever a already equals b.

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
        long long a, b, k;
        cin >> a >> b >> k;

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
            long a = sc.nextLong(), b = sc.nextLong(), k = sc.nextLong();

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
        a, b, k = map(int, input().split())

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
  const [a, b, k] = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
8
36 48 2
36 48 3
36 48 4
2 8 1
2 8 2
1000000000 1000000000 1000000000
1 2 1
2 2 1
```

Expected output:

```
YES
YES
YES
YES
YES
NO
YES
NO
```

