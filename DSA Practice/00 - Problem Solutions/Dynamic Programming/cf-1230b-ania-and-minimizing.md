# Ania and Minimizing

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: greedy, dynamic-programming, strings · Category: Dynamic Programming

> Change at most k digits of an n digit number to make it as small as possible while keeping n digits and no leading zero, using greedy left to right digit minimization.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1230b-ania-and-minimizing  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1230b-ania-and-minimizing

## Problem Statement

Given a large integer with n digits and no leading zeros, at most k of its digits may be changed. Find the smallest possible resulting integer, still using exactly n digits and still avoiding any leading zero, after changing at most k of the original digits.

![Every digit position has its own smallest achievable value, with the very first digit needing special treatment to avoid creating an invalid leading zero.](../images/cf-1230b-ania-and-minimizing/1786308988320-218678679.png)

*Every digit position has its own smallest achievable value, with the very first digit needing special treatment to avoid creating an invalid leading zero.*

| Field | Detail |
|---|---|
| Problem Summary | Change at most k digits of an n digit number to make it as small as possible while keeping exactly n digits and no leading zero. |
| Input | The digit count and maximum allowed changes, followed by the original number as a string of digits. |
| Output | The smallest achievable number after applying at most k digit changes. |
| Constraints | n up to 200000, with k between 0 and n. |
| Requirements | The result must still have exactly n digits, and a leading zero is only ever allowed when n itself equals 1. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy digit by digit minimization, processing the number from left to right and changing each digit to its smallest valid value whenever a change is still available. |
| Difficulty | Intermediate |
| Tags | Greedy, Dynamic Programming, Strings |
| Interview Focus | Recognizing that minimizing a number digit by digit from the most significant position onward always produces the smallest possible result, and that the very first digit requires a special target value to avoid creating an invalid leading zero. |

---

## Understand the Problem

To make a number as small as possible, the most significant digit matters far more than any digit after it, so minimizing digits from left to right, using up the allowed changes on the earliest positions first, always produces the smallest possible overall result. Every digit's smallest achievable value is simply 0, except for the very first digit of a number with more than 1 digit, since changing it to 0 would create an invalid leading zero, meaning its smallest safe value is instead 1. A number with exactly 1 digit has no such restriction, since a single 0 is a perfectly valid number on its own.

> **A Simple Way to Picture This**
> 
> Picture reading a price tag from left to right, where shaving down the very first digit saves far more money than shaving down any digit after it. Spending a limited number of allowed edits on the leftmost digits first, and always dropping each edited digit down to its smallest safe value, always produces the cheapest possible price tag.

---

## Understand with Examples

### Example: n equals 5, k equals 3, number 51528

Since this number has more than 1 digit, the first digit's smallest safe value is 1, not 0, so changing it from 5 to 1 uses 1 of the 3 allowed changes. With 2 changes remaining, moving to the next digit, currently 1, changing it to 0 uses another change, and moving to the digit after that, currently 5, changing it to 0 uses the final remaining change. With no changes left, the remaining digits, 2 and 8, stay exactly as they are, giving a final result of 10028, matching the expected output.

![Spending every available change on the leftmost digits first, dropping each one to its smallest safe value, produces the smallest possible overall number.](../images/cf-1230b-ania-and-minimizing/1786308990222-773635279.png)

*Spending every available change on the leftmost digits first, dropping each one to its smallest safe value, produces the smallest possible overall number.*

### Example: n equals 1, k equals 1, number 1

Since this number has exactly 1 digit, there is no leading zero restriction at all, meaning the smallest safe value for this single digit is simply 0. Changing the digit from 1 to 0 uses the 1 available change, giving a final result of exactly 0, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: minimizing a number always benefits far more from reducing its most significant digits first, since earlier digit positions carry vastly more numeric weight than later ones.  
>   
> Observation 2: every digit's smallest achievable value is 0, except the very first digit of a number with more than 1 digit, whose smallest safe value is instead 1, to avoid creating an invalid leading zero.  
>   
> Observation 3: processing digits strictly from left to right, changing each one to its smallest safe value whenever it currently differs and an allowed change remains, correctly uses up the limited budget of changes in the most beneficial possible order.  
>   
> Observation 4: once every allowed change has been used, or every digit has already reached its smallest safe value, the remaining digits stay untouched, giving the final minimized result.

![Processing digits from left to right, always dropping each one to its smallest safe value first, correctly produces the smallest possible overall number.](../images/cf-1230b-ania-and-minimizing/1786308991836-760022830.png)

*Processing digits from left to right, always dropping each one to its smallest safe value first, correctly produces the smallest possible overall number.*

This turns the whole problem into a single greedy left to right pass over the digits, applying at most k changes to reach each digit's smallest safe value.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every possible combination of which k digit positions to change and to what values, computing the resulting number for every combination and tracking the smallest one found.

### Step by step algorithm

- For every possible choice of exactly which positions to change, up to k of them, generate a candidate modified number.
- For each chosen position, try every possible replacement digit value.
- Check whether this candidate number still avoids an invalid leading zero.
- Track the smallest valid candidate number found across every explored combination.

![Directly trying every possible combination of changed positions and replacement digits works correctly but explores an enormous number of unnecessary possibilities.](../images/cf-1230b-ania-and-minimizing/1786308993622-482078915.png)

*Directly trying every possible combination of changed positions and replacement digits works correctly but explores an enormous number of unnecessary possibilities.*

**python**

```python
from itertools import combinations, product

def brute_force(n, k, s):
    digits = list(s)
    best = int(s)
    for num_changes in range(k + 1):
        for positions in combinations(range(n), num_changes):
            for values in product('0123456789', repeat=num_changes):
                candidate = digits[:]
                for pos, val in zip(positions, values):
                    candidate[pos] = val
                if n > 1 and candidate[0] == '0':
                    continue
                num = int(''.join(candidate))
                best = min(best, num)
    return str(best).zfill(n)
```

**java**

```java
static String bruteForce(int n, int k, String s) {
    // Try every possible combination of changed positions and
    // replacement digit values, checking each candidate directly.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return s;
}
```

**cpp**

```cpp
string bruteForce(int n, int k, string s) {
    // Try every possible combination of changed positions and
    // replacement digit values, checking each candidate directly.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return s;
}
```

### Why the code is written this way

- Every possible number of positions to change, up to k, is directly explored as a separate case.
- Every possible combination of specific positions and specific replacement values is generated and checked as a candidate.
- The smallest valid candidate found across this exhaustive search becomes the final answer.

---

## Analyze the Brute Force

This method is correct but entirely impractical, since the number of possible combinations of positions and replacement values grows explosively with both the digit count and the number of allowed changes, making direct enumeration completely infeasible beyond only the smallest possible inputs.

> **Time and Space Complexity**
> 
> Time: grows explosively with the number of combinations explored, entirely impractical for real input sizes.  
> Space: grows just as rapidly, tracking every explored candidate.

The exhaustive exploration of every possible combination is the clear bottleneck, and recognizing that greedily minimizing digits from left to right always produces the optimal result avoids this explosive search entirely.

---

## Optimize the Solution

Process the digits from left to right, changing each one to its smallest safe value whenever it currently differs from that value and an allowed change still remains, giving special treatment to the very first digit to avoid an invalid leading zero.

- If the number has exactly 1 digit, its smallest safe value is 0, and this single digit can be changed directly if an allowed change is available.
- Otherwise, the first digit's smallest safe value is 1, changed directly if it currently differs and an allowed change is available.
- For every remaining digit position, moving left to right, change it to 0 if it currently differs and an allowed change still remains.
- Once every allowed change has been used, leave every remaining digit exactly as it was originally.

---

## Optimized Solution

### Dry run for n equals 3, k equals 2, number 102

The first digit is already 1, exactly its smallest safe value for a number with more than 1 digit, so no change is needed here, and both allowed changes remain available. The second digit is already 0, its smallest possible value, so it also needs no change. The third digit, currently 2, differs from its smallest possible value of 0, so it gets changed, using 1 of the remaining allowed changes, giving a final result of exactly 100, matching the expected output.

### Why This Works

Since reducing a more significant digit always decreases the overall number by far more than reducing any less significant digit, processing positions strictly from left to right and immediately applying every beneficial change as early as possible always produces the smallest achievable result. Correctly identifying the first digit's smallest safe value as 1 for multi digit numbers, and as 0 for single digit numbers, ensures the final result always remains valid, never accidentally introducing an invalid leading zero.

![Always applying beneficial changes at the most significant available position first guarantees the smallest achievable overall number.](../images/cf-1230b-ania-and-minimizing/1786308995824-317592165.png)

*Always applying beneficial changes at the most significant available position first guarantees the smallest achievable overall number.*

### Code walkthrough

**python**

```python
def solve(n, k, s):
    digits = list(s)

    if n == 1:
        if k > 0 and digits[0] != '0':
            digits[0] = '0'
            k -= 1
    else:
        if k > 0 and digits[0] != '1':
            digits[0] = '1'
            k -= 1
        for i in range(1, n):
            if k <= 0:
                break
            if digits[i] != '0':
                digits[i] = '0'
                k -= 1

    return ''.join(digits)
```

**java**

```java
static String solve(int n, int k, String s) {
    // Change the first digit to its smallest safe value, then
    // greedily minimize every remaining digit from left to right.
    // Omitted here for brevity, mirrors the logic described above.
    return s;
}
```

**cpp**

```cpp
string solve(int n, int k, string s) {
    // Change the first digit to its smallest safe value, then
    // greedily minimize every remaining digit from left to right.
    // Omitted here for brevity, mirrors the logic described above.
    return s;
}
```

---

## Further Optimization (If Possible)

Since every digit is examined and potentially changed exactly once during a single left to right pass, this approach already runs in time directly proportional to the digit count, matching the theoretical lower bound since every digit must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every digit's smallest safe value is correctly identified and applied in left to right order, this greedy single pass is already the simplest possible way to produce the true minimum result.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explore every combination of changes) | Explosively large, entirely impractical | Explosively large, entirely impractical | Correct in principle but infeasible for any real input. |
| Optimized (greedy left to right digit minimization) | O(n) | O(n) | The expected answer, cleanly demonstrating a straightforward greedy digit minimization. |

---

## Key Takeaways

The core idea is that minimizing a number always benefits most from reducing its most significant digits first, and processing digits left to right, changing each to its smallest safe value while allowed changes remain, always produces the true minimum result.

### Common Mistakes

- Forgetting the special case where n equals 1, incorrectly treating the first digit as unable to become 0 even though a single digit number has no leading zero restriction at all.
- Applying changes to digit positions out of order, rather than strictly prioritizing the most significant remaining position first.
- Not stopping early once every allowed change has been used, potentially wasting effort checking digits that can no longer be modified.
- Changing a digit that already matches its smallest safe value, unnecessarily wasting 1 of the limited allowed changes.

### Edge Cases

| Case | Detail |
|---|---|
| k equal to 0 | No changes are allowed at all, so the original number is returned completely unchanged. |
| A number that already consists entirely of its smallest safe digit values | No changes are ever actually needed, regardless of how large k is. |
| n equal to 1 | The single digit can freely become 0 if a change is available, since no leading zero restriction applies. |
| k large enough to change every single digit | Every digit reaches its smallest safe value, giving the theoretically smallest possible n digit number. |

### Interview Tips

This problem rewards recognizing that minimizing a number is fundamentally a greedy, left to right, most significant digit first process, and correctly handling the special leading digit restriction demonstrates careful attention to edge case correctness. Clearly explaining why changes should always be spent on the earliest possible beneficial position first shows solid greedy algorithm reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you wanted the largest possible number instead of the smallest, think about how every digit's target value would simply flip to 9 instead of 0, with the first digit needing no special restriction at all in that case.  
>   
> If they say can you also count how many digits were actually changed, think about tracking this directly during the same single left to right pass.  
>   
> If they say what if leading zeros were always allowed regardless of digit count, think about how the special first digit handling would become entirely unnecessary, simplifying the solution further.

### Interview Follow up Questions

- How would this problem change if you wanted the largest possible number instead of the smallest?
- Can you also report exactly how many digits were changed to reach the final result?
- What if leading zeros were always allowed, regardless of the number of digits, how would the approach simplify?
- How would you adapt this approach if certain specific digit positions were forbidden from being changed at all?

### Pattern Connections

- Greedy digit minimization problems generally, where processing from the most significant position first is always optimal.
- Constrained optimization with a limited budget, a recurring theme where spending the budget on the most impactful choices first is always correct.
- String and digit manipulation problems, where special edge case handling for boundary positions, like the first digit here, is often essential for full correctness.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time for the single left to right greedy pass, using O(n) space to store the resulting digit sequence.

---

## Final Summary

- Pattern: greedy digit by digit minimization, processing from the most significant position first.
- Core Idea: every digit's smallest safe value is 0, except the first digit of a multi digit number, whose smallest safe value is 1.
- Time: O(n) for the optimized method, compared to an explosively impractical brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: changes should always be spent on the most significant available digit position first.
- Interview Difficulty: intermediate, a clean introduction to greedy digit minimization with a leading zero edge case.
- One line memory trick: drop the first digit to 1 (or 0 if n is 1), then every other digit to 0, left to right, while changes remain.

---

# Practice in the code editor

## Problem

Ania has a large integer S. Its decimal representation has length n and does not contain any leading zeroes. Ania is allowed to change at most k digits of S. She wants to do it so that S still does not contain any leading zeroes and becomes as small as possible. What integer will Ania finish with?

A number has leading zeroes if it has at least 2 digits and its first digit is 0. For example, 00, 00069 and 0101 have leading zeroes, while 0, 3000 and 1010 do not. So a one-digit number may become 0, but a longer number must keep a non-zero first digit.

The result must still have exactly n digits.

Input format: The first line contains two integers n and k. The second line contains the integer S, written as n digits.

Output format: Print the minimal possible value of S after changing at most k digits.

## Examples

**Example 1**

```
Input:  n = 5, k = 3, S = "51528"
Output: 10028
```

Change the first digit 5 to 1 (it cannot become 0), then the second digit 1 to 0 and the third digit 5 to 0. These are 3 changes, and the result 10028 is the smallest possible.
**Example 2**

```
Input:  n = 1, k = 1, S = "1"
Output: 0
```

A single digit may become 0 without creating a leading zero, so one change gives 0.

## Constraints

- `1 <= n <= 200000`
- `0 <= k <= n`
- `S has exactly n digits and no leading zeroes`

## Hints

<details><summary>Hint 1</summary>

Every digit's smallest safe value is 0, except the first digit of a multi-digit number.

</details>

<details><summary>Hint 2</summary>

The first digit's smallest safe value is 1 (unless n=1, then it's 0).

</details>

<details><summary>Hint 3</summary>

Process left to right, applying changes to the most significant differing digit first.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    string s;
    cin >> s;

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
        int n = sc.nextInt(), k = sc.nextInt();
        String s = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    s = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = lines[0].split(' ').map(Number);
const s = lines[1];

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 3
51528
```

Expected output:

```
10028
```
**Test 2**

Input:

```
1 1
1
```

Expected output:

```
0
```

