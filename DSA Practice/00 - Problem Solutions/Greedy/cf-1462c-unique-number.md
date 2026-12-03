# Unique Number

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, math, number-theory · Category: Greedy

> Find the smallest positive integer with all distinct digits summing to a given target value, using greedy digit selection from largest to smallest followed by ascending arrangement.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1462c-unique-number  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1462c-unique-number

## Problem Statement

Given a positive target value, find the smallest positive integer whose digits are all distinct from each other and whose digits sum to exactly that target value. If no such number exists, report that it is impossible.

![Building the smallest possible number using only distinct digits whose sum equals a given target value.](../images/cf-1462c-unique-number/1786360665114-373418622.png)

*Building the smallest possible number using only distinct digits whose sum equals a given target value.*

| Field | Detail |
|---|---|
| Problem Summary | Find the smallest positive integer with all distinct digits whose digits sum to a given target value. |
| Input | A target digit sum value, for multiple test cases. |
| Output | The smallest valid number for each target value, or negative 1 if impossible. |
| Constraints | The target value stays small enough for a direct greedy digit selection approach. |
| Requirements | Every digit used in the result must be distinct from every other digit, and their sum must exactly equal the given target value. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy digit selection from largest to smallest, minimizing the total number of digits used first, then arranging the chosen digits in ascending order to form the smallest possible number. |
| Difficulty | Beginner |
| Tags | Greedy, Math, Number Theory |
| Interview Focus | Recognizing that minimizing the number of digits used is the primary factor for producing the smallest possible number, achieved by greedily selecting the largest available digits first, then arranging the selected digits in ascending order for the final smallest arrangement. |

---

## Understand the Problem

A number's magnitude is primarily determined by how many digits it has, meaning a number using fewer digits is always smaller than one using more digits, regardless of which specific digits are chosen. Since every digit must be distinct, at most 9 different digits from 1 through 9 can ever be used, and greedily choosing the largest available digits first naturally minimizes how many digits are needed to reach the target sum. Once the specific set of digits to use has been determined, arranging them in ascending order produces the smallest possible number using exactly those digits.

> **A Simple Way to Picture This**
> 
> Picture grabbing the biggest digit you can afford at each step, working your way down from 9, until the remaining target sum reaches exactly 0. Then simply line up whatever digits you grabbed from smallest to largest.

---

## Understand with Examples

### Example: target sum of 15

Starting from digit 9, since 15 is at least 9, digit 9 is taken, leaving a remaining target of 6. Digits 8 and 7 are both too large for the remaining target of 6, so they are skipped. Digit 6 exactly matches the remaining target, so it is taken, leaving a remaining target of 0. The chosen digits, 9 and 6, are then arranged in ascending order to form the number 69, the smallest possible number using distinct digits summing to 15.

![Greedily taking the largest affordable digit at each step, then arranging the chosen digits in ascending order, produces the smallest possible valid number.](../images/cf-1462c-unique-number/1786360666934-698711701.png)

*Greedily taking the largest affordable digit at each step, then arranging the chosen digits in ascending order, produces the smallest possible valid number.*

### Example: target sum of 50

The largest possible sum achievable using every distinct digit from 1 through 9 is 45. Since the target sum of 50 exceeds this maximum possible total, no valid number can ever be formed, regardless of which digits are chosen, correctly resulting in an impossible determination.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a number's size is primarily determined by how many digits it has, making minimizing the digit count the most important goal.  
>   
> Observation 2: since every digit must be distinct, greedily selecting the largest available digit at each step naturally minimizes the total number of digits needed to reach the target sum.  
>   
> Observation 3: processing candidate digits from 9 down to 1, taking a digit whenever the remaining target sum is at least that digit's value, correctly implements this greedy selection.  
>   
> Observation 4: once every candidate digit has been considered, if the remaining target sum is not exactly 0, no valid combination of distinct digits could have reached the original target, meaning the answer is impossible.  
>   
> Observation 5: arranging the successfully selected digits in ascending order produces the smallest possible number using exactly that specific set of digits.

![Greedily selecting the largest affordable digit at each step minimizes the digit count, and arranging the result in ascending order produces the smallest valid number.](../images/cf-1462c-unique-number/1786360668738-465437715.png)

*Greedily selecting the largest affordable digit at each step minimizes the digit count, and arranging the result in ascending order produces the smallest valid number.*

This turns the problem into a simple greedy sweep from digit 9 down to digit 1, followed by sorting the selected digits into ascending order.

---

## Brute Force Solution

A brute force approach might try every possible combination of distinct digits from 1 through 9, checking which combinations sum to exactly the target value, and among those, selecting the one that forms the smallest possible number when arranged optimally.

### Step by step algorithm

- Try every possible non empty combination of distinct digits chosen from 1 through 9.
- For each combination, check whether its digits sum to exactly the target value.
- For every combination that qualifies, arrange its digits in ascending order to form a candidate number.
- Among every valid candidate number found, keep track of the smallest one.

![Trying every possible combination of distinct digits becomes unnecessarily slow compared to the direct greedy approach.](../images/cf-1462c-unique-number/1786360670278-48792614.png)

*Trying every possible combination of distinct digits becomes unnecessarily slow compared to the direct greedy approach.*

**python**

```python
from itertools import combinations

def brute_force(x):
    best = None

    for k in range(1, 10):
        for combo in combinations(range(1, 10), k):
            if sum(combo) == x:
                digits = sorted(combo)
                number = int("".join(map(str, digits)))
                if best is None or number < best:
                    best = number

    return str(best) if best is not None else "-1"
```

**java**

```java
static String bruteForce(int x) {
    // Try every possible combination of distinct digits from
    // 1 through 9, checking which ones sum to the target value.
    // Omitted here for brevity, examines every combination directly.
    return "-1";
}
```

**cpp**

```cpp
string bruteForce(int x) {
    // Try every possible combination of distinct digits from
    // 1 through 9, checking which ones sum to the target value.
    // Omitted here for brevity, examines every combination directly.
    return "-1";
}
```

### Why the code is written this way

- Every possible combination of distinct digits is tried directly, guaranteeing the correct answer is eventually checked.
- Combinations summing to the target value are converted into candidate numbers by sorting their digits.
- This approach works correctly but examines far more combinations than the direct greedy approach requires.

---

## Analyze the Brute Force

Since there are at most 9 distinct digits available, the total number of possible combinations is small and bounded, but still requires generating and checking every subset explicitly, which involves noticeably more work than the direct greedy approach.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of 9), from checking every possible subset of the 9 available digits.  
> Space: proportional to the size of the digit combination currently being evaluated.

This motivates the greedy digit selection approach, which directly determines the optimal digit set in a single pass rather than checking every possible combination.

---

## Optimize the Solution

Process candidate digits from 9 down to 1, taking a digit whenever the remaining target sum is at least that digit's value, subtracting it from the remaining target. After processing every candidate digit, check whether the remaining target has reached exactly 0, and if so, sort the selected digits in ascending order to form the final answer.

- Initialize the remaining target sum to the given target value.
- For each candidate digit from 9 down to 1, check whether the remaining target sum is at least that digit's value.
- If so, select that digit and subtract its value from the remaining target sum.
- After considering every candidate digit, check whether the remaining target sum has reached exactly 0.
- If it has, sort the selected digits in ascending order to form the smallest valid number. Otherwise, report that the target value is impossible to achieve.

---

## Optimized Solution

### Dry run for target sum 15

Starting with a remaining target of 15, digit 9 is taken since 15 is at least 9, leaving a remaining target of 6. Digits 8 and 7 are skipped since the remaining target of 6 is less than each of them. Digit 6 is taken since it exactly matches the remaining target, leaving a remaining target of 0. Since the remaining target has reached 0, the selected digits, 9 and 6, are sorted in ascending order to form the final answer of 69, exactly matching the expected result.

### Why This Works

Since a number's size depends primarily on how many digits it has, greedily choosing the largest available digit at each step, for as long as the remaining target allows, minimizes the total number of digits selected, since larger digits reduce the remaining target more quickly than smaller ones. Once the specific minimal set of digits has been determined, no other arrangement of those exact digits can produce a smaller number than arranging them in ascending order, since placing smaller digits first minimizes the value at each individual digit position.

![Greedily selecting the largest affordable digit at each step minimizes the total digit count, and ascending arrangement then minimizes the final number's value.](../images/cf-1462c-unique-number/1786360671840-6561693.png)

*Greedily selecting the largest affordable digit at each step minimizes the total digit count, and ascending arrangement then minimizes the final number's value.*

### Code walkthrough

**python**

```python
def solve(x):
    digits = []
    remaining = x

    for d in range(9, 0, -1):
        if remaining >= d:
            digits.append(d)
            remaining -= d

    if remaining != 0:
        return "-1"

    digits.sort()
    return "".join(map(str, digits))
```

**java**

```java
static String solve(int x) {
    List<Integer> digits = new ArrayList<>();
    int remaining = x;

    for (int d = 9; d >= 1; d--) {
        if (remaining >= d) {
            digits.add(d);
            remaining -= d;
        }
    }

    if (remaining != 0) return "-1";

    Collections.sort(digits);
    StringBuilder sb = new StringBuilder();
    for (int d : digits) sb.append(d);
    return sb.toString();
}
```

**cpp**

```cpp
string solve(int x) {
    vector<int> digits;
    int remaining = x;

    for (int d = 9; d >= 1; d--) {
        if (remaining >= d) {
            digits.push_back(d);
            remaining -= d;
        }
    }

    if (remaining != 0) return "-1";

    sort(digits.begin(), digits.end());
    string result;
    for (int d : digits) result += ('0' + d);
    return result;
}
```

---

## Further Optimization (If Possible)

Since only 9 possible candidate digits ever need to be considered, and sorting the selected digits takes negligible additional time given how few of them there can ever be, this approach already runs in a small constant number of steps, well within acceptable limits.

> **Why There Is Only One Real Rule Here**
> 
> Since only 9 candidate digits exist and the selection process examines each one exactly once, this greedy approach is already essentially instantaneous and cannot be meaningfully improved further.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every combination of digits) | O(2 to the power of 9) | Proportional to combination size | Correct but examines unnecessarily many combinations compared to the direct greedy approach. |
| Greedy digit selection from largest to smallest | O(1), bounded by the 9 possible candidate digits | O(1) additional space | The expected and correct approach, directly exploiting that minimizing digit count is the primary goal. |

---

## Key Takeaways

The core idea is that minimizing the number of digits used is the primary factor for producing the smallest possible number, achieved by greedily selecting the largest available distinct digits first, followed by arranging the final selection in ascending order.

### Common Mistakes

- Forgetting that digit 0 never needs to be considered, since it never contributes toward reducing the remaining target sum.
- Selecting digits from smallest to largest instead of largest to smallest, which fails to minimize the total digit count.
- Forgetting to check whether the remaining target sum reaches exactly 0 after processing every candidate digit.
- Forgetting to sort the selected digits in ascending order before forming the final answer, potentially producing a larger number than necessary.

### Edge Cases

| Case | Detail |
|---|---|
| A target value exceeding the maximum possible sum of 45 | Correctly results in an impossible determination. |
| A target value achievable using only a single digit | Correctly results in that single digit being the entire answer. |
| A target value of exactly 45, the maximum possible sum | Correctly uses every distinct digit from 1 through 9. |
| A target value that requires several digits but not the maximum | Correctly handled by the greedy selection process, using as few digits as necessary. |

### Interview Tips

This problem rewards recognizing that minimizing digit count, not just minimizing the sum of chosen digits, is the true objective for producing the smallest number. Clearly explaining why greedily taking the largest available digit first minimizes the total digit count demonstrates precise greedy reasoning about what actually determines a number's magnitude.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if digits could repeat instead of needing to be distinct, think about how the problem would simplify significantly, since repeated small digits could always be used freely without any distinctness constraint.  
>   
> If they say what if leading zeros were allowed in the result, think about how this would not actually help, since a leading zero could always be dropped without changing the number's actual value.  
>   
> If they say can you prove why ascending order is optimal for a fixed set of digits, think through why placing a smaller digit at an earlier, more significant position always produces a smaller overall number.

### Interview Follow up Questions

- How would this problem simplify if digits were allowed to repeat instead of needing to be distinct?
- Why does the maximum possible target value cap out at exactly 45?
- Can you prove why arranging a fixed set of digits in ascending order always produces the smallest possible number?
- How would you adapt this approach if the problem instead asked for the largest possible valid number?

### Pattern Connections

- Greedy digit selection from largest to smallest, a useful technique whenever minimizing the count of chosen elements is the primary objective.
- Digit rearrangement for minimal or maximal value, a foundational technique across many number construction problems.
- Recognizing that count minimization often outweighs value minimization when constructing the smallest possible number.

> **Complexity Summary**
> 
> The greedy digit selection approach runs in O(1) time, bounded by the fixed 9 possible candidate digits, using O(1) additional space.

---

## Final Summary

- Pattern: greedy digit selection from largest to smallest, followed by ascending arrangement.
- Core Idea: minimizing the number of digits used is the primary goal, achieved by greedily taking the largest affordable digit at each step.
- Time: O(1), bounded by the fixed 9 possible candidate digits.
- Space: O(1) additional space beyond the small selected digit list.
- Most Important Observation: a number's magnitude depends primarily on its digit count, making digit count minimization more important than digit value minimization.
- Interview Difficulty: beginner, a clean introduction to greedy selection combined with a simple arrangement insight.
- One line memory trick: grab the biggest digit you can afford at each step, then sort what you grabbed from smallest to largest.

---

# Practice in the code editor

## Problem

You are given a positive number x. Find the smallest positive integer whose digits sum to exactly x and whose digits are all distinct (no digit appears twice).

Notes:
- The number must be positive, and it is written without leading zeros.
- Each of the digits 0 to 9 may be used at most once.
- If no such number exists, report -1. Since the largest possible sum of distinct digits is 1 + 2 + ... + 9 = 45, every x above 45 has no answer.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one integer x.

Output format: For each test case print, on its own line, the smallest positive integer with distinct digits whose digit sum is x, or -1 if there is none.

## Examples

**Example 1**

```
Input:  t = 4, x = 1, 5, 15, 50
Output: 1
5
69
-1
```

x = 1 gives 1 and x = 5 gives 5, since one digit is enough. For x = 15 one digit is not enough (at most 9), and the two digit numbers with distinct digits summing to 15 are 69, 78, 87 and 96, so the smallest is 69. For x = 50 the sum is larger than 45, so the answer is -1.

## Constraints

- `1 <= t <= 50`
- `1 <= x <= 50`

## Hints

<details><summary>Hint 1</summary>

The maximum possible digit sum using all distinct digits 1-9 is 45.

</details>

<details><summary>Hint 2</summary>

Greedily take the largest digit that still fits within the remaining target.

</details>

<details><summary>Hint 3</summary>

Sort the chosen digits in ascending order to form the smallest number.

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
        int x;
        cin >> x;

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
            int x = sc.nextInt();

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
        x = int(input())

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
for (let i = 1; i <= t; i++) {
  const x = parseInt(lines[i]);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
4
1
5
15
50
```

Expected output:

```
1
5
69
-1
```

