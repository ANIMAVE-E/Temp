# Decrease the Sum of Digits

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, math · Category: Greedy

> Find the minimum number of increments needed to reduce a number's digit sum to or below a target, using greedy rounding to increasing powers of 10.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1409d-decrease-the-sum-of-digits  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1409d-decrease-the-sum-of-digits

## Problem Statement

Given a positive integer, a single move increases it by exactly 1. Determine the minimum number of moves needed so that the sum of the digits of the resulting number becomes less than or equal to a given target value.

![Repeatedly incrementing a number by 1, aiming to reach a value whose digit sum drops to or below a given target as quickly as possible.](../images/cf-1409d-decrease-the-sum-of-digits/1786363228478-809729885.png)

*Repeatedly incrementing a number by 1, aiming to reach a value whose digit sum drops to or below a given target as quickly as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of increment operations needed to reduce a number's digit sum to or below a given target value. |
| Input | The starting number and the target maximum digit sum, for multiple test cases. |
| Output | The minimum number of increments needed for each test case. |
| Constraints | The starting number can be extremely large, requiring an approach that avoids simulating individual increments. |
| Requirements | Every move increases the current number by exactly 1, and the process stops as soon as the digit sum condition is satisfied. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy rounding to the next power of 10, trying each possible number of trailing zero digits in increasing order and stopping at the first one that brings the digit sum within the target. |
| Difficulty | Beginner |
| Tags | Greedy, Math |
| Interview Focus | Recognizing that the only numbers worth ever incrementing up to are those obtained by rounding the current number up to the next multiple of some power of 10, since these are exactly the points where trailing digits reset to 0, and trying increasing numbers of trailing zeros in order finds the cheapest such point satisfying the digit sum requirement. |

---

## Understand the Problem

Repeatedly incrementing a number by 1 eventually causes its trailing digits to roll over to 0 once a round number is reached, and this rollover is exactly what tends to reduce the digit sum, since trailing 9s or other high digits get replaced by 0s while a single higher digit increases by 1. Rounding the current number up to the next multiple of 10, then the next multiple of 100, and so on, produces a sequence of candidate stopping points, each cheaper to reach than the next, and checking their digit sums in this increasing order finds the cheapest one that satisfies the target requirement.

> **A Simple Way to Picture This**
> 
> Picture rounding the number up to the next multiple of 10, then the next multiple of 100, and so on. Each of these rounding points is a natural candidate stopping place, and checking them in order of increasing cost quickly finds the cheapest one with a small enough digit sum.

---

## Understand with Examples

### Example: starting number 2, with a target digit sum of 1

The digit sum of 2 is already 2, exceeding the target of 1. Rounding up to the next multiple of 10 gives 10, whose digit sum is exactly 1, satisfying the target. This requires 8 increments to go from 2 to 10, matching the expected result.

![Rounding up to the next multiple of 10, then 100, and so on, in increasing order, finds the cheapest stopping point meeting the digit sum target.](../images/cf-1409d-decrease-the-sum-of-digits/1786363230420-834718958.png)

*Rounding up to the next multiple of 10, then 100, and so on, in increasing order, finds the cheapest stopping point meeting the digit sum target.*

### Example: starting number 500, with a target digit sum of 4

The digit sum of 500 is 5, exceeding the target of 4. Since 500 is already a multiple of both 10 and 100, rounding up to those does not change the number at all, still leaving a digit sum of 5. Rounding up to the next multiple of 1000 gives 1000, whose digit sum is exactly 1, satisfying the target, requiring 500 increments, matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: incrementing a number repeatedly eventually causes trailing digits to roll over to 0 at each multiple of a power of 10 encountered along the way.  
>   
> Observation 2: rounding the current number up to the next multiple of some power of 10 is always a valid candidate stopping point, since it is reachable through a specific number of increments.  
>   
> Observation 3: rounding up to a larger power of 10 tends to produce a smaller or equal digit sum, since more trailing digits get reset to 0, but also tends to cost more increments to reach.  
>   
> Observation 4: checking candidate rounding points starting from the smallest power of 10 and increasing finds the cheapest one, since it is the first one encountered that satisfies the digit sum requirement.  
>   
> Observation 5: since the number of digits in the starting number is small, only a small number of candidate rounding points ever need to be checked.

![Checking candidate rounding points in increasing order of cost finds the cheapest one satisfying the digit sum requirement.](../images/cf-1409d-decrease-the-sum-of-digits/1786363231942-212180594.png)

*Checking candidate rounding points in increasing order of cost finds the cheapest one satisfying the digit sum requirement.*

This turns the problem into checking a small number of candidate rounding points, starting from the cheapest, and stopping at the first one meeting the digit sum target.

---

## Brute Force Solution

A brute force approach might directly simulate incrementing the number 1 step at a time, checking the digit sum after every single increment, and stopping as soon as the target condition is met.

### Step by step algorithm

- Start with the given number and a move counter set to 0.
- Repeatedly check whether the current number's digit sum meets the target requirement.
- If not, increment the number by 1 and increase the move counter by 1.
- Stop as soon as the target requirement is met, reporting the final move counter.

![Directly simulating every single increment one at a time becomes impractically slow given how large the starting number can be.](../images/cf-1409d-decrease-the-sum-of-digits/1786363233507-784045823.png)

*Directly simulating every single increment one at a time becomes impractically slow given how large the starting number can be.*

**python**

```python
def brute_force(n, s):
    def digit_sum(x):
        return sum(int(c) for c in str(x))

    moves = 0
    while digit_sum(n) > s:
        n += 1
        moves += 1

    return moves
```

**java**

```java
static long bruteForce(long n, int s) {
    // Repeatedly increment by 1, checking the digit sum after
    // every single step.
    // Omitted here for brevity, impractically slow for large n.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(long long n, int s) {
    // Repeatedly increment by 1, checking the digit sum after
    // every single step.
    // Omitted here for brevity, impractically slow for large n.
    return 0;
}
```

### Why the code is written this way

- Every single increment is simulated directly, guaranteeing the correct stopping point is eventually found.
- The digit sum is recomputed after every increment to check the stopping condition.
- This approach only works correctly on very small starting numbers, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

Since the starting number can be as large as 1 followed by 18 zeros, and the required number of increments can itself be astronomically large, simulating every single increment individually is completely impractical at the actual problem's guaranteed scale.

> **Time and Space Complexity**
> 
> Time: proportional to the actual number of increments needed, which can be extremely large.  
> Space: O(1) additional space beyond the current number.

This motivates the greedy rounding approach, which directly jumps to a small number of meaningful candidate stopping points instead of simulating every individual increment.

---

## Optimize the Solution

Check whether the starting number's digit sum already meets the target, reporting 0 moves if so. Otherwise, try rounding the number up to the next multiple of increasingly larger powers of 10, checking the digit sum after each rounding, and report the number of increments needed for the first one that satisfies the target.

- Check whether the current number's digit sum already meets the target requirement, reporting 0 moves immediately if so.
- Starting from the smallest power of 10, round the current number up to the next multiple of that power.
- Compute the digit sum of this rounded value.
- If the digit sum meets the target requirement, report the difference between the rounded value and the original number as the answer.
- Otherwise, move to the next larger power of 10 and repeat the process.

---

## Optimized Solution

### Dry run for starting number 500 with a target digit sum of 4

The digit sum of 500 is 5, exceeding the target. Rounding up to the next multiple of 10 gives 500 itself, unchanged, still with a digit sum of 5. Rounding up to the next multiple of 100 also gives 500 itself, unchanged. Rounding up to the next multiple of 1000 gives 1000, whose digit sum is exactly 1, meeting the target. The difference between 1000 and the original 500 is exactly 500, matching the expected result.

### Why This Works

Since incrementing a number by 1 repeatedly only ever produces meaningful digit sum reductions at the specific points where trailing digits roll over to 0, checking only these rounding points, rather than every individual number in between, correctly captures every opportunity for the digit sum to drop. Trying these candidate points in increasing order of cost, starting from the cheapest, guarantees that the first one satisfying the target requirement is indeed the cheapest valid stopping point overall.

![Checking rounding points in increasing order of cost, and stopping at the first one satisfying the digit sum target, correctly finds the minimum number of increments needed.](../images/cf-1409d-decrease-the-sum-of-digits/1786363235089-591476509.png)

*Checking rounding points in increasing order of cost, and stopping at the first one satisfying the digit sum target, correctly finds the minimum number of increments needed.*

### Code walkthrough

**python**

```python
def solve(n, s):
    def digit_sum(x):
        return sum(int(c) for c in str(x))

    if digit_sum(n) <= s:
        return 0

    power = 1
    for _ in range(19):
        rounded = ((n // power) + 1) * power
        if digit_sum(rounded) <= s:
            return rounded - n
        power *= 10

    return -1
```

**java**

```java
static long solve(long n, int s) {
    if (digitSum(n) <= s) return 0;

    long power = 1;
    for (int i = 0; i < 19; i++) {
        long rounded = (n / power + 1) * power;
        if (digitSum(rounded) <= s) return rounded - n;
        power *= 10;
    }
    return -1;
}

static int digitSum(long x) {
    int sum = 0;
    while (x > 0) {
        sum += x % 10;
        x /= 10;
    }
    return sum;
}
```

**cpp**

```cpp
int digitSum(long long x) {
    int sum = 0;
    while (x > 0) {
        sum += x % 10;
        x /= 10;
    }
    return sum;
}

long long solve(long long n, int s) {
    if (digitSum(n) <= s) return 0;

    long long power = 1;
    for (int i = 0; i < 19; i++) {
        long long rounded = (n / power + 1) * power;
        if (digitSum(rounded) <= s) return rounded - n;
        power *= 10;
    }
    return -1;
}
```

---

## Further Optimization (If Possible)

Since the starting number can have at most around 19 digits, only around 19 candidate rounding points ever need to be checked, each requiring only a quick digit sum computation, making this approach already extremely fast regardless of how large the starting number is.

> **Why There Is Only One Real Rule Here**
> 
> Since the number of meaningful rounding points is bounded directly by the number of digits in the starting number, and this is already very small, no further optimization is needed.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every increment) | Proportional to the actual number of increments needed | O(1) additional space | Correct but completely impractical given how large the required number of increments can be. |
| Greedy rounding to increasing powers of 10 | O(digit count) per test case | O(1) additional space | The expected and correct approach, directly exploiting where digit sum reductions actually occur. |

---

## Key Takeaways

The core idea is that meaningful digit sum reductions only occur at points where trailing digits roll over to 0, letting a small number of candidate rounding points, checked in increasing order of cost, replace an otherwise impossibly large simulation.

### Common Mistakes

- Attempting to simulate individual increments directly, which becomes impossibly slow given how large the starting number and required increments can be.
- Forgetting to first check whether the original number already satisfies the target requirement before searching for a rounding point.
- Checking candidate rounding points out of order, potentially reporting a more expensive stopping point instead of the cheapest valid one.
- Using a fixed, insufficient number of digit positions to check, missing the correct rounding point for very large starting numbers.

### Edge Cases

| Case | Detail |
|---|---|
| A starting number that already meets the target digit sum | Correctly results in 0 moves needed. |
| A starting number that is already a multiple of several small powers of 10 | Correctly skips over rounding points that produce no actual change. |
| An extremely large starting number near the maximum allowed value | Correctly handled, since only a small, bounded number of rounding points ever need checking. |
| A very restrictive target digit sum | Correctly may require rounding up to a very large power of 10 to satisfy the requirement. |

### Interview Tips

This problem rewards recognizing that a seemingly simulation heavy problem reduces to checking only a handful of meaningful candidate points, directly tied to the number's digit structure. Clearly explaining why digit sum reductions only happen at rounding points demonstrates precise numerical reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if decrementing were also allowed instead of only incrementing, think about how the set of meaningful candidate points would need to expand to include rounding down as well as up.  
>   
> If they say what if the target were a minimum digit sum instead of a maximum, think about how the direction of the search and the choice of candidate points would need to change entirely.  
>   
> If they say can you bound how many candidate rounding points ever need to be checked, think through why this bound is directly tied to the number of digits in the starting value, never more.

### Interview Follow up Questions

- How would this approach need to change if decrementing were also allowed in addition to incrementing?
- What would change if the target were a minimum digit sum instead of a maximum digit sum?
- Can you prove why checking rounding points in increasing order of cost always finds the true minimum number of increments?
- Why is the number of candidate rounding points bounded directly by the digit count of the starting number?

### Pattern Connections

- Greedy rounding to powers of 10, a useful technique whenever a problem involves repeatedly incrementing a number and caring about its digit structure.
- Checking a small set of meaningful candidate points instead of simulating every step, a broadly applicable technique for converting an impractical simulation into an efficient direct computation.
- Digit based reasoning, a foundational skill across many problems involving numeric representations and their properties.

> **Complexity Summary**
> 
> The greedy rounding approach runs in O(digit count) time per test case, checking a small, bounded number of candidate rounding points, using O(1) additional space.

---

## Final Summary

- Pattern: greedy rounding to increasing powers of 10.
- Core Idea: meaningful digit sum reductions only occur at rounding points where trailing digits reset to 0, and checking these in increasing order of cost finds the cheapest valid stopping point.
- Time: O(digit count) per test case, since only a small, bounded number of rounding points ever need checking.
- Space: O(1) additional space beyond the current number and power of 10 being tried.
- Most Important Observation: the number of meaningful candidate stopping points is directly bounded by the digit count of the starting number.
- Interview Difficulty: beginner, a clean introduction to recognizing meaningful candidate points instead of brute force simulation.
- One line memory trick: round up to the next power of 10, checking increasing sizes until the digit sum drops low enough.

---

# Practice in the code editor

## Problem

You are given a positive integer n. In one move you can increase n by one (that is, replace n with n + 1).

Your task is to find the minimum number of moves needed to make the sum of the digits of n less than or equal to s.

You have to answer t independent test cases.

Notes:
- If the digit sum of n is already at most s, the answer is 0.
- Otherwise the best target is found by rounding n up to the next multiple of a power of 10, which sets the lower digits to zero.
- Both n and the answer can be close to 10^18, so use 64 bit integers.

Input format:
The first line contains an integer t, the number of test cases. Each of the next t lines contains two integers n and s.

Output format:
For each test case print a single line with the minimum number of moves needed.

## Examples

**Example 1**

```
Input:  t = 5, cases: (n = 2, s = 1), (n = 1, s = 1), (n = 500, s = 4), (n = 217871987498122, s = 10), (n = 100000000000000001, s = 1)
Output: 8
0
500
2128012501878
899999999999999999
```

Case 1: the first number after 2 with digit sum at most 1 is 10, so 8 moves. Case 2: 1 already has digit sum 1. Case 3: the target is 1000, so 500 moves. Case 4: the target is 220000000000000 with digit sum 4, which is 2128012501878 moves away. Case 5: the target is 10^18, which is 899999999999999999 moves away.

## Constraints

- `1 <= t <= 2 * 10^4`
- `1 <= n <= 10^18`
- `1 <= s <= 162`

## Hints

<details><summary>Hint 1</summary>

Digit sum only meaningfully drops when trailing digits roll over to 0.

</details>

<details><summary>Hint 2</summary>

Try rounding n up to the next multiple of 10, then 100, then 1000, etc.

</details>

<details><summary>Hint 3</summary>

Stop at the first (cheapest) rounding point whose digit sum meets the target.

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
        int s;
        cin >> n >> s;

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
            int s = sc.nextInt();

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
        n, s = map(int, input().split())

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
for (let i = 1; i <= t; i++) {
  const [n, s] = lines[i].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
5
2 1
1 1
500 4
217871987498122 10
100000000000000001 1
```

Expected output:

```
8
0
500
2128012501878
899999999999999999
```

