# X-Magic Pair

Difficulty: **Advanced** · Level 2 · 9 min read · Tags: math, number-theory, euclidean-algorithm · Category: Math And Number Theory

> Determine whether a target value x can ever appear in a pair under repeated absolute difference replacement, by recognizing this process as the Euclidean algorithm and checking each resulting arithmetic stretch directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1203d-x-magic-pair  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1203d-x-magic-pair

## Problem Statement

Given a pair of positive integers a and b, and a target value x, an operation replaces either value in the pair with the absolute difference of the current pair. This operation may be applied any number of times, in any order, choosing either value to replace each time. Determine whether x can ever appear as 1 of the 2 values in the pair at some point during this process, either from the start or after some sequence of operations.

![Repeatedly replacing either value with the absolute difference of the pair produces a whole sequence of reachable pairs, and x may or may not ever appear among them.](../images/cf-1203d-x-magic-pair/1786377291894-849823560.png)

*Repeatedly replacing either value with the absolute difference of the pair produces a whole sequence of reachable pairs, and x may or may not ever appear among them.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a target value x can ever appear as 1 of the 2 values in a pair, starting from a and b, under repeated absolute difference replacement. |
| Input | The starting values a and b, and the target value x. |
| Output | Yes if x is reachable, No otherwise. |
| Constraints | The values can be extremely large, ruling out directly simulating every single operation one at a time. |
| Requirements | Either value in the pair may be replaced by the absolute difference on each operation, and any number of operations, including 0, may be applied. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Euclidean style reduction, recognizing that this replacement process mirrors the slow subtraction based Euclidean algorithm, and that reachable values come in large predictable stretches rather than needing to be checked 1 at a time. |
| Difficulty | Advanced |
| Tags | Math, Number Theory, Euclidean Algorithm |
| Interview Focus | Recognizing that while the smaller value in the pair stays fixed, the larger value only ever decreases by that fixed amount, producing an entire arithmetic stretch of reachable values that can be checked with a single divisibility test instead of individual simulation. |

---

## Understand the Problem

Whenever the smaller of the 2 current values stays the same, the larger value only ever decreases by exactly that smaller amount each time it gets replaced, exactly like the classic slow, subtraction based version of the Euclidean algorithm for finding a greatest common divisor. During any such stretch, the smaller value remains reachable the entire time, and the larger value passes through an entire arithmetic sequence of reachable values, each one smaller than the last by the fixed smaller amount, until it finally drops below the smaller value and the roles swap.

> **A Simple Way to Picture This**
> 
> Picture the larger number sliding downward in fixed size steps equal to the smaller number, like a staircase, with the smaller number staying put as a constant landmark the whole time, until the staircase reaches a step below the landmark and the roles trade places.

---

## Understand with Examples

### Example: pair 13 and 5, looking for 8

With 5 as the fixed smaller value, the larger value 13 can be replaced by 13 minus 5, giving 8, and 8 is itself a valid reachable value that can appear in the pair alongside 5. Since 8 is exactly 13 minus 1 copy of 5, it falls within the reachable stretch, so the answer is yes.

![Starting from 13 and 5, subtracting 5 once from 13 reaches 8 directly, so 8 is reachable.](../images/cf-1203d-x-magic-pair/1786377294073-922168243.png)

*Starting from 13 and 5, subtracting 5 once from 13 reaches 8 directly, so 8 is reachable.*

### Example: pair 13 and 5, looking for 6

The reachable stretch while 5 stays fixed covers 13, 13 minus 5 equals 8, and 13 minus 2 times 5 equals 3, at which point the larger value has dropped below 5 and the roles swap to continue with 5 and 3. 6 does not appear in that first stretch, since 13 minus a whole multiple of 5 never lands exactly on 6. Continuing the process with 5 and 3, then 3 and 2, then 2 and 1, then 1 and 0, 6 never appears at any stage, so the answer is no.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: this replacement process is exactly the slow, subtraction based Euclidean algorithm, which normally computes a greatest common divisor 1 subtraction at a time.  
>   
> Observation 2: while the smaller value stays fixed, the larger value passes through every value obtained by subtracting whole multiples of the smaller value, forming a predictable arithmetic stretch.  
>   
> Observation 3: checking whether x falls inside 1 of these stretches only needs a divisibility test, not simulating every individual subtraction.  
>   
> Observation 4: once the larger value drops below the smaller, the roles swap and a new stretch begins with a smaller pair, mirroring exactly how the fast, modulo based Euclidean algorithm proceeds.  
>   
> Observation 5: since each stretch shrinks the values the same way the Euclidean algorithm does, only a logarithmic number of stretches ever need to be checked.

![Each stretch of the process can be checked with 1 divisibility test, and the whole process mirrors the fast Euclidean algorithm's logarithmic number of steps.](../images/cf-1203d-x-magic-pair/1786377295895-900037637.png)

*Each stretch of the process can be checked with 1 divisibility test, and the whole process mirrors the fast Euclidean algorithm's logarithmic number of steps.*

This turns a process that could in principle take an enormous number of individual steps into a small number of stretch checks, each done directly with arithmetic.

---

## Brute Force Solution

A brute force approach might directly simulate the replacement operation, exploring every reachable pair 1 step at a time, branching into 2 new pairs from each one, and checking whether x ever appears as either value across every pair discovered.

### Step by step algorithm

- Start with the initial pair, and keep a record of every pair discovered so far.
- From each newly discovered pair, compute the absolute difference and branch into 2 new candidate pairs, replacing either the first or the second value with that difference.
- Skip any candidate pair that has already been discovered before.
- Check whether x equals either value of every discovered pair.
- Continue exploring until no new pairs remain to be discovered, then report whether x was ever found.

![Exploring every reachable pair 1 step at a time repeats a huge amount of structure that a stretch based approach captures directly.](../images/cf-1203d-x-magic-pair/1786377297723-497134283.png)

*Exploring every reachable pair 1 step at a time repeats a huge amount of structure that a stretch based approach captures directly.*

**python**

```python
def brute_force(a, b, x):
    seen = {(a, b)}
    frontier = [(a, b)]

    if x == a or x == b:
        return True

    while frontier:
        na, nb = frontier.pop()
        d = abs(na - nb)
        for cand in [(d, nb), (na, d)]:
            if cand not in seen:
                seen.add(cand)
                if x in cand:
                    return True
                frontier.append(cand)

    return False
```

**java**

```java
static boolean bruteForce(long a, long b, long x) {
    // Explore every reachable pair directly by branching into 2 new
    // pairs from each one, checking for x along the way.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(long long a, long long b, long long x) {
    // Explore every reachable pair directly by branching into 2 new
    // pairs from each one, checking for x along the way.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

### Why the code is written this way

- Every reachable pair is explored directly, guaranteeing correctness by exhaustive search.
- A seen set avoids revisiting the exact same pair more than once.
- This approach works correctly on small values, but the number of reachable pairs can grow proportionally to the values themselves, far too slow at the actual problem's guaranteed scale of up to a quintillion.

---

## Analyze the Brute Force

Exploring 1 subtraction at a time means the number of reachable pairs can grow proportionally to the size of the starting values, which becomes completely impractical once those values reach anywhere near the actual problem's guaranteed scale of up to 10 to the 18th power.

> **Time and Space Complexity**
> 
> Time: proportional to the values themselves in the worst case, from simulating 1 subtraction at a time.  
> Space: grows with the number of distinct pairs discovered during the search.

This motivates recognizing the Euclidean algorithm structure underneath the process, replacing individual simulation with direct stretch checks.

---

## Optimize the Solution

Repeatedly identify the larger and smaller of the current pair, check whether x equals the smaller value directly, then check whether x falls within the arithmetic stretch reachable by subtracting whole multiples of the smaller value from the larger, and if not found, reduce the larger value modulo the smaller value and continue, exactly like the fast Euclidean algorithm.

![Checking each stretch with a direct divisibility test, then reducing exactly like the Euclidean algorithm, replaces the entire simulation with a logarithmic number of checks.](../images/cf-1203d-x-magic-pair/1786377299677-731865995.png)

*Checking each stretch with a direct divisibility test, then reducing exactly like the Euclidean algorithm, replaces the entire simulation with a logarithmic number of checks.*

- Identify the larger and smaller of the current 2 values.
- If the smaller value is 0, the process has ended, so check whether x equals the remaining larger value and stop.
- Check whether x equals the smaller value directly, reporting success immediately if so.
- Check whether x is at most the larger value and whether the larger value minus x is evenly divisible by the smaller value, reporting success immediately if so.
- Otherwise, reduce the larger value to the larger value modulo the smaller value, and repeat the whole process with the new pair.

---

## Optimized Solution

### Dry run for pair 13 and 5, looking for 3

The larger value is 13 and the smaller is 5. 3 does not equal 5. Checking the stretch, 3 is at most 13, and 13 minus 3 equals 10, which is evenly divisible by 5, so 3 falls within the reachable stretch, and the answer is yes immediately, without ever needing to reduce further.

![Testing 3 against the stretch from 13 and 5 succeeds in a single divisibility check, with no further reduction needed.](../images/cf-1203d-x-magic-pair/1786377301491-532838073.png)

*Testing 3 against the stretch from 13 and 5 succeeds in a single divisibility check, with no further reduction needed.*

### Why This Works

Since the smaller value stays completely unchanged while the larger value is repeatedly reduced by that same fixed amount, the set of values the larger position can take during that stretch is exactly every value obtained by subtracting a whole number of copies of the smaller value, which is precisely captured by checking that x does not exceed the larger value and that their difference divides evenly by the smaller value. Once the larger value would drop below the smaller value, continuing the subtraction is equivalent to jumping straight to the remainder, exactly matching how the fast Euclidean algorithm replaces repeated subtraction with a single modulo operation, and the smaller value is separately confirmed reachable at every stretch since it never changes during that stretch.

### Code walkthrough

**python**

```python
def solve(a, b, x):
    while True:
        if a < b:
            a, b = b, a
        if b == 0:
            return x == a
        if x == b:
            return True
        if x <= a and (a - x) % b == 0:
            return True
        a = a % b
```

**java**

```java
static boolean solve(long a, long b, long x) {
    while (true) {
        if (a < b) { long t = a; a = b; b = t; }
        if (b == 0) return x == a;
        if (x == b) return true;
        if (x <= a && (a - x) % b == 0) return true;
        a = a % b;
    }
}
```

**cpp**

```cpp
bool solve(long long a, long long b, long long x) {
    while (true) {
        if (a < b) swap(a, b);
        if (b == 0) return x == a;
        if (x == b) return true;
        if (x <= a && (a - x) % b == 0) return true;
        a = a % b;
    }
}
```

---

## Further Optimization (If Possible)

Since each stretch reduces the larger value using the exact same modulo step the fast Euclidean algorithm uses, the total number of stretches examined is already logarithmic in the size of the starting values, matching the best possible bound for this style of reduction, so no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> The number of stretches shrinks the same way the Euclidean algorithm's steps do, already achieving a logarithmic bound, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every subtraction) | Proportional to the values themselves | Grows with pairs discovered | Correct on tiny values only, completely impractical at the actual problem's scale. |
| Euclidean style stretch checking | O(log of the smaller starting value) | O(1) additional space | The expected and correct approach, directly exploiting the Euclidean algorithm structure. |

---

## Key Takeaways

The core idea is that this replacement process is the slow Euclidean algorithm in disguise, and while the smaller value stays fixed, the larger value passes through an entire arithmetic stretch of reachable values that a single divisibility check can test directly, letting the whole process finish in a logarithmic number of steps.

### Common Mistakes

- Simulating the subtraction 1 step at a time instead of jumping directly to the modulo reduction.
- Forgetting to check whether x equals the smaller value directly, since it is not automatically covered by the stretch formula.
- Mixing up which of the 2 values is currently the larger one before applying the stretch check.
- Forgetting to handle the case where 1 of the values eventually reaches 0.

### Edge Cases

| Case | Detail |
|---|---|
| x equal to the larger starting value | Correctly captured immediately by the stretch check with 0 subtractions applied. |
| x equal to the eventual greatest common divisor | Correctly captured once 1 of the values reaches 0, leaving the other as the answer to compare against. |
| a and b already equal to each other | Correctly handled, since the stretch check or direct equality check catches this immediately. |
| x larger than both starting values | Correctly rejected immediately, since it can never fall within any shrinking stretch. |

### Interview Tips

This problem rewards recognizing a disguised classical algorithm underneath an unfamiliar operation, specifically noticing that repeated absolute difference replacement is exactly the subtraction based Euclidean algorithm. Clearly explaining why an entire stretch of values can be checked with 1 divisibility test, instead of simulating every step, demonstrates strong number theoretic insight.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed to output the actual sequence of operations reaching x, think about how the stretch calculation already tells you exactly how many subtractions to apply.  
>   
> If they say what if 3 numbers were involved instead of 2, think about how the pairwise Euclidean reduction idea would need to be generalized.  
>   
> If they say can you find the greatest common divisor of a and b using this same process, think about what happens once neither value can be reduced any further, which is exactly the final result of this method.

### Interview Follow up Questions

- How would you modify this approach to output the exact sequence of operations that reaches x?
- How does this process relate to computing the greatest common divisor of a and b directly?
- What would change if the operation instead computed the sum of the pair rather than the absolute difference?
- Can you bound the total number of stretches examined in terms of the Euclidean algorithm's known logarithmic behavior?

### Pattern Connections

- Euclidean style reduction, a technique that recurs whenever a process resembles repeated subtraction between 2 quantities.
- Recognizing arithmetic stretches, a valuable general technique for replacing repeated simulation with a single divisibility or modular check.
- Reducing an exponential or linear simulation into a logarithmic number of steps by matching a classical algorithm's structure.

> **Complexity Summary**
> 
> The Euclidean style stretch checking approach runs in O(log of the smaller starting value) time, from a logarithmic number of stretch checks, using O(1) additional space.

---

## Final Summary

- Pattern: Euclidean style reduction with arithmetic stretch checks.
- Core Idea: this process is the slow Euclidean algorithm in disguise, and each stretch of reachable values can be tested with a single divisibility check.
- Time: O(log of the smaller starting value), matching the Euclidean algorithm's own step count.
- Space: O(1) additional space beyond the current pair.
- Most Important Observation: while the smaller value stays fixed, the larger value passes through an entire arithmetic stretch, testable directly without simulation.
- Interview Difficulty: advanced, since recognizing the hidden Euclidean structure takes real insight.
- One line memory trick: this is the slow Euclidean algorithm, so jump straight to the modulo instead of subtracting 1 step at a time.

---

# Practice in the code editor

## Problem

You are given a pair of positive integers (a, b) and an integer x.

You can change the pair in two different ways:
- set a := |a - b|;
- set b := |a - b|,
where |a - b| is the absolute difference between a and b.

The pair (a, b) is called x-magic if x can be obtained either as a or as b using only these operations, any number of times (possibly zero). In other words, the pair is x-magic if a = x or b = x after some sequence of operations. If x already equals a or b, the pair is x-magic without any operation.

Determine whether the given pair is x-magic.

The original Codeforces problem has several test cases per input; here the input contains a single test case.

Input format: A single line containing three integers a, b and x.

Output format: Print YES if the pair (a, b) is x-magic, and NO otherwise.

## Examples

**Example 1**

```
Input:  a = 13, b = 5, x = 8
Output: YES
```

One operation a := |13 - 5| = 8 turns the pair into (8, 5), which contains 8.
**Example 2**

```
Input:  a = 13, b = 5, x = 6
Output: NO
```

Starting from (13, 5), the only values that can ever appear in the pair are 13, 8, 5, 3, 2, 1 and 0. The value 6 never appears.
**Example 3**

```
Input:  a = 13, b = 5, x = 3
Output: YES
```

(13, 5) -> a := 8 gives (8, 5) -> a := 3 gives (3, 5), which contains 3.

## Constraints

- `1 <= a, b, x <= 10^18`

## Hints

<details><summary>Hint 1</summary>

This operation is exactly the slow, subtraction based Euclidean algorithm.

</details>

<details><summary>Hint 2</summary>

While the smaller value stays fixed, the larger value passes through an entire arithmetic stretch.

</details>

<details><summary>Hint 3</summary>

Check whether x equals the smaller value, or whether it falls within that stretch using a single divisibility test.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long a, b, x;
    cin >> a >> b >> x;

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
        long a = sc.nextLong();
        long b = sc.nextLong();
        long x = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    a, b, x = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [a, b, x] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
13 5 8
```

Expected output:

```
YES
```

