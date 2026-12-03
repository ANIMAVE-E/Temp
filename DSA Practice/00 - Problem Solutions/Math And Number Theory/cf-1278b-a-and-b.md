# A and B

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, math, number-theory · Category: Math And Number Theory

> Find the minimum number of increasing increments, distributed between two numbers, needed to make them equal, using a greedy triangular number search checking size and parity conditions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1278b-a-and-b  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1278b-a-and-b

## Problem Statement

Given 2 integers, a sequence of operations can be performed where the 1st operation adds 1 to a chosen one of the 2 numbers, the 2nd operation adds 2 to a chosen one of them, and so on, with each successive operation adding 1 more than the previous. Determine the minimum number of operations needed to make the 2 numbers equal.

![Choosing which of the 2 numbers receives each successive increasing increment, aiming to make both numbers equal using as few operations as possible.](../images/cf-1278b-a-and-b/1786365337237-431608975.png)

*Choosing which of the 2 numbers receives each successive increasing increment, aiming to make both numbers equal using as few operations as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of increasing increments, distributed between 2 numbers, needed to make them equal. |
| Input | The 2 starting integers, for multiple test cases. |
| Output | The minimum number of operations needed to make the 2 integers equal. |
| Constraints | The 2 starting integers can be large, requiring an efficient approach rather than exhaustive search. |
| Requirements | Every operation from 1 up to the chosen total count must be used exactly once, each applied to exactly 1 of the 2 numbers. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy triangular number search, incrementing the total operation count 1 step at a time and checking whether the accumulated total increment can be split into 2 parts matching the required gap and parity between the 2 numbers. |
| Difficulty | Beginner |
| Tags | Greedy, Math, Number Theory |
| Interview Focus | Recognizing that after choosing to use exactly the first k operations, their total sum can always be split into any 2 non negative parts summing to that total, as long as the required part matches the correct parity, reducing the problem to a search for the smallest triangular number satisfying a specific parity condition. |

---

## Understand the Problem

Since every operation from 1 up to some chosen total count must be used exactly once, applied to whichever of the 2 numbers is chosen each time, the total sum of these operations is fixed once the count is chosen, and it simply gets split between the 2 numbers. For the 2 numbers to end up equal, the difference between them must be exactly closed by the difference between however much each number receives, meaning the portion given to the currently smaller number must exceed the portion given to the currently larger number by exactly the original gap between them.

> **A Simple Way to Picture This**
> 
> Picture choosing how many total operations to use, then splitting their combined sum between the 2 numbers so that the smaller one catches up exactly to the larger one. Since consecutive whole number sums can be split into essentially any combination adding up to that total, the real question becomes finding the smallest total that allows the required exact split.

---

## Understand with Examples

### Example: numbers 1 and 3

The gap between these 2 numbers is 2. Trying successively larger operation counts, using 3 operations gives a combined total of 1 plus 2 plus 3, equal to 6. Since 6 is at least the gap of 2, and the difference between 6 and 2 is 4, an even number, this total can be validly split so that the smaller number receives 4 more than the larger number, closing the gap exactly, confirming 3 operations suffice.

![Trying successively larger operation counts and checking whether the resulting total sum can validly close the required gap finds the minimum number of operations needed.](../images/cf-1278b-a-and-b/1786365339268-239052754.png)

*Trying successively larger operation counts and checking whether the resulting total sum can validly close the required gap finds the minimum number of operations needed.*

### Example: numbers 30 and 20

The gap between these 2 numbers is 10. Using 4 operations gives a combined total of 1 plus 2 plus 3 plus 4, equal to 10, exactly matching the required gap. This means the entire total can be given to the smaller number, closing the gap exactly using 4 operations, matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: choosing to use exactly the first k operations fixes their combined total sum, which then gets split between the 2 numbers in whatever way needed.  
>   
> Observation 2: for the 2 numbers to end up equal, the portion given to the currently smaller number must exceed the portion given to the larger number by exactly the original gap between them.  
>   
> Observation 3: since the combined total and the required gap must have a difference that splits evenly into 2 equal halves, the combined total and the gap must share the same parity.  
>   
> Observation 4: the combined total must also be at least as large as the gap itself, since the smaller number cannot receive more than the entire available total.  
>   
> Observation 5: incrementing the number of operations used 1 at a time, and checking both the size and parity conditions at each step, finds the smallest valid operation count directly.

![Incrementing the operation count and checking both the size and parity conditions at each step finds the minimum number of operations needed.](../images/cf-1278b-a-and-b/1786365341037-564778281.png)

*Incrementing the operation count and checking both the size and parity conditions at each step finds the minimum number of operations needed.*

This turns the problem into a simple search over increasing operation counts, checking a size condition and a parity condition at each step.

---

## Brute Force Solution

A brute force approach might try every possible way of assigning each operation, from 1 up to some candidate count, to either of the 2 numbers, checking after each complete assignment whether the 2 numbers have become equal.

### Step by step algorithm

- Try every possible candidate number of total operations, starting from 0 and increasing.
- For each candidate count, try every possible way of assigning each individual operation to 1 of the 2 numbers.
- Check whether any such assignment results in the 2 numbers becoming exactly equal.
- Report the smallest candidate count for which some valid assignment achieves equality.

![Trying every possible assignment of operations to either number becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-1278b-a-and-b/1786365342819-668176731.png)

*Trying every possible assignment of operations to either number becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
def brute_force(a, b):
    from itertools import product

    k = 0
    while True:
        for assignment in product([0, 1], repeat=k):
            x, y = a, b
            for i, choice in enumerate(assignment, start=1):
                if choice == 0:
                    x += i
                else:
                    y += i
            if x == y:
                return k
        k += 1
```

**java**

```java
static int bruteForce(int a, int b) {
    // Try every possible assignment of operations to either number,
    // for successively larger operation counts.
    // Omitted here for brevity, grows explosively for larger counts.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int a, int b) {
    // Try every possible assignment of operations to either number,
    // for successively larger operation counts.
    // Omitted here for brevity, grows explosively for larger counts.
    return 0;
}
```

### Why the code is written this way

- Every possible assignment of operations to either number is tried directly, for successively larger operation counts, guaranteeing the correct minimum is eventually found.
- Checking equality directly after each complete assignment confirms whether that specific combination succeeds.
- This approach only works correctly on very small operation counts, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

The number of possible assignments of operations to either number grows exponentially with the number of operations being considered, making this brute force approach completely impractical well before reaching the actual problem's guaranteed scale.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of operation count), from trying every possible assignment at each candidate count.  
> Space: O(operation count) for tracking a single candidate assignment.

This motivates the greedy triangular number search, which directly checks a simple size and parity condition at each candidate count rather than exploring every possible assignment.

---

## Optimize the Solution

Compute the gap between the 2 starting numbers. Starting from 0 operations, incrementally increase the operation count, tracking the running combined total, and stop as soon as this total is at least the gap and shares the same parity as the gap.

- Compute the absolute difference between the 2 starting numbers as the required gap.
- Initialize the operation count and the running combined total to 0.
- Check whether the running combined total is at least the gap and shares the same parity as the gap.
- If not, increase the operation count by 1, add this new count to the running combined total, and check again.
- Report the operation count as soon as both conditions are satisfied.

---

## Optimized Solution

### Dry run for numbers 1 and 3

The gap between these numbers is 2. Starting with 0 operations and a total of 0, since 0 is less than the gap, the operation count increases to 1, with a running total of 1, still less than the gap of 2. Increasing to 2 operations gives a running total of 3, which is at least the gap of 2, but 3 minus 2 equals 1, an odd number, failing the parity check. Increasing to 3 operations gives a running total of 6, which is at least the gap of 2, and 6 minus 2 equals 4, an even number, satisfying both conditions, giving a final answer of 3 operations, exactly matching the expected result.

### Why This Works

Since the combined total of the first k operations can always be split into any 2 non negative parts summing to that total, achieving a required gap between those 2 parts is possible exactly when the combined total is at least the gap and shares the same parity as the gap, since the difference between 2 parts summing to a fixed total always has the same parity as that total. Searching for the smallest operation count satisfying both conditions therefore correctly and directly finds the true minimum, without needing to consider any specific assignment of individual operations.

![Checking the size and parity conditions at each successively larger operation count correctly finds the minimum number of operations needed.](../images/cf-1278b-a-and-b/1786365344629-880034510.png)

*Checking the size and parity conditions at each successively larger operation count correctly finds the minimum number of operations needed.*

### Code walkthrough

**python**

```python
def solve(a, b):
    gap = abs(a - b)
    k = 0
    total = 0

    while not (total >= gap and (total - gap) % 2 == 0):
        k += 1
        total += k

    return k
```

**java**

```java
static int solve(int a, int b) {
    long gap = Math.abs((long) a - b);
    long k = 0, total = 0;

    while (!(total >= gap && (total - gap) % 2 == 0)) {
        k++;
        total += k;
    }

    return (int) k;
}
```

**cpp**

```cpp
long long solve(long long a, long long b) {
    long long gap = abs(a - b);
    long long k = 0, total = 0;

    while (!(total >= gap && (total - gap) % 2 == 0)) {
        k++;
        total += k;
    }

    return k;
}
```

---

## Further Optimization (If Possible)

Since the combined total grows roughly with the square of the operation count, the number of steps needed to reach a total at least as large as the gap grows only with the square root of the gap, making this direct search already very fast even for large starting numbers.

> **Why There Is Only One Real Rule Here**
> 
> Since the running total grows quadratically with the operation count, only a number of steps proportional to the square root of the gap is ever needed, making this approach already efficient without further refinement.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every assignment of operations) | O(2 to the power of operation count) | O(operation count) | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy triangular number search | O(square root of the gap) | O(1) additional space | The expected and correct approach, directly exploiting the size and parity conditions for splitting a fixed total. |

---

## Key Takeaways

The core idea is that the combined total of the first k operations can always be split to achieve any target gap that is both achievable in size and matches the required parity, reducing the problem to a simple search over increasing operation counts checking these 2 conditions.

### Common Mistakes

- Forgetting to check both the size condition and the parity condition together, checking only 1 of the 2 requirements.
- Assuming any operation count with a large enough total automatically works, without verifying the parity condition.
- Attempting to explicitly track which specific operations go to which number, when only the combined total and its parity actually matter.
- Starting the search from 1 instead of 0, potentially missing the case where the 2 numbers are already equal.

### Edge Cases

| Case | Detail |
|---|---|
| The 2 starting numbers already equal | Correctly results in 0 operations needed. |
| A very small gap between the 2 numbers | Correctly handled, though the parity condition may require slightly more operations than the size condition alone suggests. |
| A very large gap between the 2 numbers | Correctly handled, since the search still only requires a number of steps proportional to the square root of the gap. |
| A gap that already exactly matches a triangular number | Correctly results in exactly that many operations needed, giving the entire total to the smaller number. |

### Interview Tips

This problem rewards recognizing that a seemingly assignment heavy problem reduces to a simple size and parity check on the combined total, since any achievable total can always be split as needed. Clearly explaining why the difference between 2 parts summing to a fixed total always shares that total's parity demonstrates precise number theory reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were 3 numbers to equalize instead of 2, think about how the splitting argument would need to generalize to distributing a fixed total among 3 parts to satisfy multiple simultaneous equality conditions.  
>   
> If they say what if each operation could only be applied a limited number of times instead of exactly once, think about how the fixed total sum assumption would break down, requiring a different approach entirely.  
>   
> If they say can you also determine which specific operations should go to which number, think about how a straightforward greedy assignment, always assigning the largest remaining operation to whichever side still needs more, would achieve any valid target split.

### Interview Follow up Questions

- How would this approach need to change if there were 3 numbers to equalize instead of just 2?
- How would the approach change if each operation could only be used a limited number of times instead of applied exactly once?
- How would you determine which specific operations should be assigned to which number to achieve the required split?
- Why does the difference between 2 parts summing to a fixed total always share that total's parity?

### Pattern Connections

- Greedy triangular number search, a useful technique whenever a problem involves distributing the sum of consecutive integers to satisfy a target condition.
- Parity based feasibility reasoning, a foundational technique across many number theory problems involving splitting a fixed total into 2 parts.
- Searching over an increasing parameter until a simple feasibility condition holds, a broadly applicable technique whenever brute force assignment is unnecessary.

> **Complexity Summary**
> 
> The greedy triangular number search runs in O(square root of the gap) time, since the running total grows quadratically with the operation count, using O(1) additional space.

---

## Final Summary

- Pattern: greedy triangular number search checking a size and parity condition.
- Core Idea: the combined total of the first k operations can be split to close any gap that is both achievable in size and matches the required parity.
- Time: O(square root of the gap), since the running total grows quadratically with the operation count.
- Space: O(1) additional space beyond the running total and operation count.
- Most Important Observation: the difference between 2 parts summing to a fixed total always shares that total's parity, making a simple parity check sufficient for feasibility.
- Interview Difficulty: beginner, a clean introduction to combining size and parity reasoning for a splitting problem.
- One line memory trick: grow the running total 1 triangular step at a time until it covers the gap with matching parity.

---

# Practice in the code editor

## Problem

You are given two integers a and b. You can perform a sequence of operations: during the first operation you choose one of these numbers and increase it by 1; during the second operation you choose one of these numbers and increase it by 2; and so on. In general, the i-th operation adds i to one of the two numbers of your choice. You choose the number of operations yourself, and it may be zero.

For example, if a = 1 and b = 3, you can perform the following three operations: add 1 to a, so a = 2 and b = 3; add 2 to b, so a = 2 and b = 5; add 3 to a, so a = 5 and b = 5.

Calculate the minimum number of operations required to make a and b equal.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each of the next t lines contains two integers a and b.

Output format: for each test case print one line with a single integer, the minimum number of operations needed to make a and b equal.

## Examples

**Example 1**

```
Input:  t = 3, cases = [[1,3],[11,11],[30,20]]
Output: [3,0,4]
```

Case 1: as shown above, a = 1 and b = 3 become equal after 3 operations (+1 to a, +2 to b, +3 to a), and 1 or 2 operations are not enough. Case 2: the numbers are already equal, so 0 operations are needed. Case 3: the difference is 10. Adding all four steps to b gives b = 20 + 1 + 2 + 3 + 4 = 30 = a after 4 operations, while 3 operations add only 1 + 2 + 3 = 6 in total, which cannot close a gap of 10.

## Constraints

- `1 <= t <= 100`
- `1 <= a, b <= 10^9`

## Hints

<details><summary>Hint 1</summary>

The combined sum of the first k operations can be split into any two non-negative parts.

</details>

<details><summary>Hint 2</summary>

Achieving a target gap requires the total to be at least the gap and share its parity.

</details>

<details><summary>Hint 3</summary>

Search for the smallest k where 1+2+...+k satisfies both conditions.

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
        long long a, b;
        cin >> a >> b;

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
            long a = sc.nextLong();
            long b = sc.nextLong();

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
        a, b = map(int, input().split())

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
for (let i = 1; i <= t; i++) {
  const [a, b] = lines[i].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
3
1 3
11 11
30 20
```

Expected output:

```
3
0
4
```

