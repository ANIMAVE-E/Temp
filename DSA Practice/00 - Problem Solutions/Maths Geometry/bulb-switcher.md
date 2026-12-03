# Bulb Switcher

Difficulty: **Intermediate** · Level 2 · 6 min read · Tags: math, brainteaser, number theory · Category: Maths Geometry

> Brute force to optimized: simulating every round versus counting perfect squares with one square root.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/bulb-switcher  
Code editor: https://algorithmxlr8.io/solve-dsa/bulb-switcher

## 1. Problem Statement

**Problem Summary:** n bulbs start off. In round i every i th bulb is toggled, for i from 1 to n. Return how many bulbs are on at the end.

| Aspect | Detail |
|---|---|
| Input | An integer n with 0 <= n <= 10^9 |
| Output | The number of bulbs that are on after n rounds |
| Key Insight | Bulb j is toggled once per divisor of j, and only perfect squares have an odd number of divisors |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Toggle every i th item in round i" | Count divisors of each position |
| "On or off" after many toggles | Only the parity of the toggle count matters |
| n up to 10^9 | Simulation is impossible, a formula is needed |

---

## 3. Understand the Problem

Look at one bulb, say bulb j. In round i it is toggled exactly when i divides j. So the number of times bulb j is toggled equals the number of divisors of j. The bulb starts off, so it ends on exactly when it is toggled an odd number of times. The whole problem becomes: how many numbers from 1 to n have an odd number of divisors?

> **Analogy: Shaking Hands in Pairs**
> 
> Divisors of a number come in pairs, like dancers: 12 pairs 1 with 12, 2 with 6 and 3 with 4. Every pair flips the bulb twice, so it cancels out. Only a perfect square has a dancer who pairs with itself, such as 3 with 3 for 9, and that single unpaired flip leaves the bulb on.

---

## 4. Understand with Examples

### Example: n = 3

Bulb 1 has divisor 1 only, so it is toggled once and stays on. Bulbs 2 and 3 are prime and are toggled twice, so they end off. The answer is 1.

### Example: n = 10

Bulbs 1, 4 and 9 have 1, 3 and 3 divisors. Every other bulb has an even number of divisors. The answer is 3, which is floor(sqrt(10)).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Bulb j is toggled in round i if and only if i divides j.  
>   
> Observation 2: Divisors pair up as (d, j / d). The pairs have two different members unless d * d = j.  
>   
> Observation 3: So j has an odd number of divisors exactly when j is a perfect square, and those are 1, 4, 9, ..., up to n.

The number of perfect squares between 1 and n is floor(sqrt(n)), so the answer is just the integer square root of n.

---

## 6. Brute Force Solution

Simulate the process. Keep an array of n bulbs. For every round i from 1 to n, walk over bulbs i, 2i, 3i, ... and flip each one. Finally count the bulbs that are on.

**python**

```python
def bulb_switch(n):
    bulbs = [False] * (n + 1)
    for i in range(1, n + 1):
        for j in range(i, n + 1, i):
            bulbs[j] = not bulbs[j]
    return sum(bulbs)
```

**java**

```java
class Solution {
    public int bulbSwitch(int n) {
        boolean[] bulbs = new boolean[n + 1];
        for (int i = 1; i <= n; i++) {
            for (int j = i; j <= n; j += i) bulbs[j] = !bulbs[j];
        }
        int on = 0;
        for (int j = 1; j <= n; j++) if (bulbs[j]) on++;
        return on;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int bulbSwitch(int n) {
        vector<bool> bulbs(n + 1, false);
        for (int i = 1; i <= n; i++) {
            for (int j = i; j <= n; j += i) bulbs[j] = !bulbs[j];
        }
        int on = 0;
        for (int j = 1; j <= n; j++) if (bulbs[j]) on++;
        return on;
    }
};
```

### Why the code is written this way

- Index j of the array is bulb j, so index 0 is unused.
- Starting the inner loop at i and stepping by i visits exactly the bulbs that round i toggles.
- Round 1 turns every bulb on and round 2 turns every second bulb off, so both are covered by the same loop.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n), because round i does n / i flips and n / 1 + n / 2 + ... + n / n is about n ln n.  
> **Space:** O(n) for the bulb array.

**Limitation:** for n = 10^9 this needs a billion bulbs in memory and about 2 * 10^10 flips. But running it for small n prints 1, 1, 1, 2, 2, 2, 2, 2, 3, ... and the jumps happen exactly at 1, 4, 9, the perfect squares.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Stop thinking about rounds and think about one bulb. Bulb j is flipped once for each divisor of j. Divisors come in pairs d and j / d, and a pair flips the bulb twice, which cancels. The only divisor without a partner is sqrt(j) when j is a perfect square. So the bulbs that stay on are exactly the perfect squares 1, 4, 9, ..., k * k with k * k <= n. There are floor(sqrt(n)) of them.

The answer is the integer square root of n, computed in O(1).

---

## 9. Optimized Solution

### Dry run for n = 10

| Bulb | Divisors | Toggles | Final state |
|---|---|---|---|
| 1 | 1 | 1 | on |
| 2 | 1, 2 | 2 | off |
| 3 | 1, 3 | 2 | off |
| 4 | 1, 2, 4 | 3 | on |
| 5 | 1, 5 | 2 | off |
| 6 | 1, 2, 3, 6 | 4 | off |
| 7 | 1, 7 | 2 | off |
| 8 | 1, 2, 4, 8 | 4 | off |
| 9 | 1, 3, 9 | 3 | on |
| 10 | 1, 2, 5, 10 | 4 | off |
| Answer | squares 1, 4, 9 |  | floor(sqrt(10)) = 3 |

**python**

```python
from math import isqrt


def bulb_switch(n):
    return isqrt(n)
```

**java**

```java
class Solution {
    public int bulbSwitch(int n) {
        return (int) Math.sqrt(n);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int bulbSwitch(int n) {
        return (int) sqrt((double) n);
    }
};
```

### Why This Works

Bulb j is toggled once for every divisor of j and ends on exactly when that count is odd. Divisors of j pair up as d and j / d, and the two are different unless d * d = j. So the count is odd if and only if j is a perfect square. The perfect squares in 1..n are 1 * 1, 2 * 2, ..., k * k where k is the largest integer with k * k <= n, which is floor(sqrt(n)). For n up to 10^9 a double square root is exact enough that the cast never lands on the wrong integer.

> **Time and Space Complexity**
> 
> **Time:** O(1).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Simulate all rounds | O(n log n) | O(n) | Only to discover the pattern. |
| Count divisors of every bulb | O(n sqrt(n)) | O(1) | Still far too slow. |
| Integer square root | O(1) | O(1) | Recommended. |

---

## 11. Key Takeaways

When a process toggles position j once for every divisor of j, the final state depends on the parity of the divisor count, and only perfect squares have an odd number of divisors. Reason about one item instead of one round.

### Common Mistakes

- Trying to simulate 10^9 rounds.
- Saying primes stay on, when primes have exactly two divisors and end off.
- Using a floating square root on huge values without checking k * k <= n (fine for 10^9, risky near 10^18).
- Forgetting that n = 0 must return 0.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | 0, there are no bulbs. |
| n = 1 | 1. |
| n is a perfect square, such as 16 | 4, the bulb n itself is on. |
| n = 10^9 | 31622. |

### Interview Tips

Run the simulation for n = 1 to 16 on paper or in your head, point out that the answer only grows at 1, 4, 9 and 16, and then give the divisor pairing proof. The proof is the part interviewers care about.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"which bulbs are on, not how many"**, think: list the perfect squares 1, 4, 9, ... up to n, there are floor(sqrt(n)) of them.

### Interview Follow-up Questions

- Bulb Switcher II: four buttons with different toggle rules and m presses.
- What if round i toggled every i th bulb only when i is prime?
- How would you compute an exact integer square root for n up to 10^18?

### Pattern Connections

- Bulb Switcher II (state patterns that repeat).
- Count Primes (reasoning about divisors of every number up to n).
- Sqrt(x) (integer square root by binary search).

> **Complexity Summary**
> 
> Simulation is O(n log n) time and O(n) space; the perfect square argument gives an O(1) answer.

---

## 12. Final Summary

- **Pattern:** math, divisor parity.
- **Fact:** only perfect squares have an odd number of divisors.
- **Answer:** floor(sqrt(n)).
- **Time:** O(1); **Space:** O(1).

---

# Practice in the code editor

## Problem

There are n bulbs that are initially off. You first turn on all the bulbs, then you turn off every second bulb.

On the third round, you toggle every third bulb (turning on if it's off or turning off if it's on). For the ith round, you toggle every i bulb. For the nth round, you only toggle the last bulb.

Return the number of bulbs that are on after n rounds.

Input format: one line containing n.

Output format: a single integer, the number of bulbs that are on after n rounds.

## Examples

**Example 1**

```
Input:  n = 3
Output: 1
```

At first, the three bulbs are [off, off, off].
After the first round, the three bulbs are [on, on, on].
After the second round, the three bulbs are [on, off, on].
After the third round, the three bulbs are [on, off, off].
So you should return 1 because there is only one bulb that is on.
**Example 2**

```
Input:  n = 0
Output: 0
```

There are no bulbs, so no bulb is on.
**Example 3**

```
Input:  n = 1
Output: 1
```

The only bulb is turned on in the first round and stays on.

## Constraints

- `0 <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Bulb j is toggled once in round i for every i that divides j.

</details>

<details><summary>Hint 2</summary>

So bulb j ends up on exactly when j has an odd number of divisors.

</details>

<details><summary>Hint 3</summary>

Only perfect squares have an odd number of divisors. Count the perfect squares from 1 to n.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
```

Expected output:

```
1
```
**Test 2**

Input:

```
0
```

Expected output:

```
0
```
**Test 3**

Input:

```
1
```

Expected output:

```
1
```

