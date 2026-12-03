# Fancy Fence

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: geometry, math · Category: Geometry

> Determine whether a given angle matches the interior angle of some regular polygon with at least 3 sides, using direct rearrangement of the standard interior angle formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-270a-fancy-fence  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-270a-fancy-fence

## Problem Statement

A fence building robot can only make corners at a single fixed angle. Determine whether some regular polygon exists whose every interior angle exactly equals this given angle, meaning the robot could successfully build a fence shaped like that polygon.

![Every regular polygon with a specific number of sides has exactly 1 corresponding interior angle, and checking whether a given angle matches any valid polygon comes down to a direct formula.](../images/cf-270a-fancy-fence/1786310527140-972098295.png)

*Every regular polygon with a specific number of sides has exactly 1 corresponding interior angle, and checking whether a given angle matches any valid polygon comes down to a direct formula.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a given angle matches the interior angle of some regular polygon with at least 3 sides. |
| Input | The number of test cases, followed by each test case's angle in degrees. |
| Output | YES if a matching regular polygon exists, otherwise NO, for each test case. |
| Constraints | The angle is always strictly between 0 and 180 degrees. |
| Requirements | A valid regular polygon must have at least 3 sides, since fewer sides cannot form a closed polygon. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct formula application, using the well known relationship between a regular polygon's side count and its interior angle to check for a valid match. |
| Difficulty | Beginner |
| Tags | Geometry, Math |
| Interview Focus | Recognizing the standard formula connecting a regular polygon's number of sides to its interior angle, and correctly rearranging it to check whether a given angle corresponds to some valid integer side count of at least 3. |

---

## Understand the Problem

The interior angle of a regular polygon with n sides is always exactly 180 minus 360 divided by n degrees. Rearranging this relationship allows solving directly for n given a specific angle, and checking whether this computed n comes out to a whole number that is also at least 3 correctly determines whether a valid regular polygon exists with that exact interior angle.

> **A Simple Way to Picture This**
> 
> Picture every regular polygon shape, triangle, square, pentagon, and so on, each having its own fixed, unique corner angle that never changes for that specific shape. Checking whether a given corner angle matches any of these shapes simply requires plugging it into the well known formula connecting angle to side count and verifying the result comes out to a whole, valid number of sides.

---

## Understand with Examples

### Example: angle 60 degrees

Solving the standard interior angle formula for 60 degrees gives exactly 3 sides, corresponding to a regular triangle, whose well known interior angle is indeed exactly 60 degrees, confirming a valid match and giving an answer of YES.

![An angle of 60 degrees corresponds exactly to a regular triangle, confirming a valid matching polygon exists.](../images/cf-270a-fancy-fence/1786310529128-270159895.png)

*An angle of 60 degrees corresponds exactly to a regular triangle, confirming a valid matching polygon exists.*

### Example: angle 30 degrees

Solving the standard interior angle formula for 30 degrees does not produce a whole number of sides at all, meaning no regular polygon exists with this exact interior angle, correctly giving an answer of NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every regular polygon with n sides has a fixed, well known interior angle equal to 180 minus 360 divided by n degrees.  
>   
> Observation 2: rearranging this relationship allows directly solving for n given any specific target angle.  
>   
> Observation 3: the computed n must come out to be an exact whole number, since a polygon cannot have a fractional number of sides.  
>   
> Observation 4: the computed n must also be at least 3, since no valid closed polygon can exist with fewer than 3 sides.

![Directly solving the standard interior angle formula for the number of sides, then checking for a valid whole number result, immediately answers the question.](../images/cf-270a-fancy-fence/1786310530803-587410538.png)

*Directly solving the standard interior angle formula for the number of sides, then checking for a valid whole number result, immediately answers the question.*

This turns the whole problem into a single direct formula application, checking whether the computed number of sides comes out to a valid whole number of at least 3.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every possible number of sides starting from 3 upward, computing that specific regular polygon's interior angle each time and checking whether it exactly matches the given target angle.

### Step by step algorithm

- Starting with 3 sides, compute the interior angle of a regular polygon with that many sides using the standard formula.
- Check whether this computed angle exactly matches the given target angle.
- If it matches, report that a valid polygon exists.
- If it does not match, try the next larger number of sides, repeating until either a match is found or it becomes clear no match will ever occur.

![Directly trying every possible number of sides one at a time works correctly but performs unnecessary repeated computation compared to solving the formula directly.](../images/cf-270a-fancy-fence/1786310532448-217381054.png)

*Directly trying every possible number of sides one at a time works correctly but performs unnecessary repeated computation compared to solving the formula directly.*

**python**

```python
def brute_force(a):
    for n in range(3, 361):
        angle = 180 - 360 / n
        if abs(angle - a) < 1e-9:
            return "YES"
    return "NO"
```

**java**

```java
static String bruteForce(int a) {
    // Try every possible number of sides one at a time, computing
    // that polygon's interior angle and checking for a match.
    // Omitted here for brevity, mirrors the direct approach above.
    return "NO";
}
```

**cpp**

```cpp
string bruteForce(int a) {
    // Try every possible number of sides one at a time, computing
    // that polygon's interior angle and checking for a match.
    // Omitted here for brevity, mirrors the direct approach above.
    return "NO";
}
```

### Why the code is written this way

- Every possible number of sides, starting from the minimum valid value of 3, is directly tried in increasing order.
- For each candidate, the corresponding interior angle is computed fresh using the standard formula.
- The search stops as soon as a match is found, or continues until every reasonable candidate has been checked.

---

## Analyze the Brute Force

This method is correct, and given the small range of reasonable side counts here, it remains fast enough in practice, but it performs unnecessary repeated computation when the same formula could instead be directly rearranged and solved for the answer in a single step.

> **Time and Space Complexity**
> 
> Time: O(360) per test case in the worst case, checking every reasonable side count.  
> Space: O(1) beyond the loop counter.

Since directly solving the rearranged formula avoids this repeated checking entirely, it remains the cleaner and more direct approach, even though both methods are fast enough given this problem's very small constraints.

---

## Optimize the Solution

Directly rearrange the standard interior angle formula to solve for the number of sides given the target angle, then check whether this computed value is a valid whole number of at least 3.

- Compute 180 minus the given target angle, representing the exterior angle contribution per side.
- Check whether 360 divides evenly by this computed value.
- If it divides evenly, compute the resulting number of sides directly.
- Report YES if this number of sides is at least 3, otherwise report NO.

---

## Optimized Solution

### Dry run for angle 90 degrees

Computing 180 minus 90 gives exactly 90. Checking whether 360 divides evenly by 90 confirms it does, giving a computed side count of exactly 4. Since 4 is at least 3, this correctly corresponds to a regular square, giving an answer of YES.

### Why This Works

Since every regular polygon's interior angle follows this exact, well known formula, directly rearranging it to solve for the number of sides correctly and completely determines whether any valid matching polygon exists. Checking that the result is both a whole number and at least 3 correctly enforces the requirement that only genuine, valid polygons are counted as matches.

![Directly rearranging the standard interior angle formula to solve for the side count correctly and completely answers whether a matching polygon exists.](../images/cf-270a-fancy-fence/1786310534018-39688694.png)

*Directly rearranging the standard interior angle formula to solve for the side count correctly and completely answers whether a matching polygon exists.*

### Code walkthrough

**python**

```python
def solve(a):
    denom = 180 - a
    if denom <= 0:
        return "NO"
    if 360 % denom == 0:
        n = 360 // denom
        if n >= 3:
            return "YES"
    return "NO"
```

**java**

```java
static String solve(int a) {
    // Rearrange the standard interior angle formula to solve for
    // the side count directly, then check its validity.
    // Omitted here for brevity, mirrors the logic described above.
    return "NO";
}
```

**cpp**

```cpp
string solve(int a) {
    // Rearrange the standard interior angle formula to solve for
    // the side count directly, then check its validity.
    // Omitted here for brevity, mirrors the logic described above.
    return "NO";
}
```

---

## Further Optimization (If Possible)

Since this approach only requires a small, fixed number of arithmetic operations per test case, entirely independent of any range of values to search through, it already runs in constant time per test case, matching the theoretical lower bound since the input angle itself must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the standard interior angle formula is correctly rearranged, directly checking whether the resulting side count is a valid whole number of at least 3 is already the simplest possible way to answer the question.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible side count directly) | O(360) per test case | O(1) | Correct and fast enough here, though it performs unnecessary repeated work. |
| Optimized (direct formula rearrangement) | O(1) per test case | O(1) | The expected answer, cleanly demonstrating direct formula application. |

---

## Key Takeaways

The core idea is that every regular polygon's interior angle follows a single, well known formula connecting it to the number of sides, and directly rearranging this formula to solve for the side count, then validating the result, efficiently answers the entire question.

### Common Mistakes

- Forgetting to check that the computed side count is a genuine whole number, rather than just checking if it is positive.
- Forgetting the minimum requirement of at least 3 sides for a valid closed polygon.
- Using floating point comparisons carelessly, risking subtle precision errors when checking for an exact whole number match.
- Mixing up the interior angle formula with a different, unrelated angle formula, leading to an incorrect side count calculation.

### Edge Cases

| Case | Detail |
|---|---|
| An angle very close to 180 degrees | Corresponds to a regular polygon with a very large number of sides, still correctly handled by the same direct formula. |
| An angle very close to 0 degrees | Never corresponds to any valid regular polygon, since interior angles can never approach 0 degrees for any polygon with 3 or more sides. |
| An angle exactly matching a well known simple polygon like a triangle or square | Directly and correctly confirmed as a valid match. |
| An angle that computes to a fractional side count | Correctly identified as invalid, since polygons cannot have a fractional number of sides. |

### Interview Tips

This problem rewards recognizing and correctly applying the standard geometric formula connecting a regular polygon's interior angle to its number of sides, then carefully validating the result against the problem's specific requirements. Clearly explaining why both a whole number check and a minimum side count check are both necessary demonstrates careful attention to complete correctness.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the exterior angle instead of the interior angle, think about how the formula would simplify directly, since the exterior angle is always exactly 360 divided by the number of sides.  
>   
> If they say can you also report the specific number of sides found, not just whether a match exists, think about directly returning the computed side count itself when a valid match is confirmed.  
>   
> If they say what if angles needed to be compared with some allowed tolerance instead of an exact match, think about how the whole number divisibility check would need to be replaced with an approximate comparison instead.

### Interview Follow up Questions

- How would you also report the specific number of sides found, not just whether a valid match exists?
- What if you were instead given the exterior angle, how would the formula simplify?
- Can you explain why both a whole number check and a minimum side count check are both necessary for correctness?
- How would this approach change if angles needed to be compared with some allowed tolerance instead of requiring an exact match?

### Pattern Connections

- Direct geometric formula application, a common technique whenever a well known mathematical relationship can be directly rearranged to answer a question.
- Divisibility and whole number validation, a recurring pattern whenever a computed value must represent a genuine discrete count.
- Regular polygon properties generally, a foundational area of geometry appearing across many related problems.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time per test case, using O(1) additional space beyond the input value itself.

---

## Final Summary

- Pattern: direct formula application, rearranging the standard interior angle formula to solve for the side count.
- Core Idea: every regular polygon's interior angle follows a single, well known formula connecting it to the number of sides.
- Time: O(1) per test case for the optimized method, compared to O(360) for the brute force.
- Space: O(1) for the optimized method.
- Most Important Observation: the computed side count must be both a whole number and at least 3 to represent a valid polygon.
- Interview Difficulty: beginner, a clean introduction to direct geometric formula application.
- One line memory trick: solve 360 divided by 180 minus the angle, check for a whole number of at least 3.

---

# Practice in the code editor

## Problem

Emuskald needs a fence around his farm, but he is too lazy to build it himself, so he bought a fence building robot. He wants the fence to be a regular polygon. The robot builds the fence along a single path, but it can only make fence corners at one fixed angle a.

Will the robot be able to build the fence Emuskald wants? In other words, is there a regular polygon whose interior angles are all equal to a degrees?

A regular polygon with k sides (k >= 3) has every interior angle equal to 180 * (k - 2) / k degrees. Equivalently, the exterior angle 180 - a must divide 360 exactly, and then the polygon has k = 360 / (180 - a) sides. For example, a = 60 gives an equilateral triangle and a = 90 gives a square.

You have to answer several independent questions, one for each given angle.

Input format: the first line contains an integer t, the number of tests. Each of the next t lines contains one integer a, the angle in degrees that the robot can make.

Output format: for each test print on its own line "YES" if a regular polygon with interior angle a exists, otherwise print "NO".

## Examples

**Example 1**

```
Input:  t = 1, a = [60]
Output: YES
```

An equilateral triangle has every angle equal to 60 degrees. Indeed 180 - 60 = 120 divides 360, giving 3 sides.
**Example 2**

```
Input:  t = 1, a = [30]
Output: NO
```

The exterior angle would be 180 - 30 = 150, and 360 is not divisible by 150, so no regular polygon has 30 degree angles.

## Constraints

- `1 <= t <= 179`
- `1 <= a <= 179`

## Hints

<details><summary>Hint 1</summary>

The interior angle of a regular n-gon is 180 - 360/n.

</details>

<details><summary>Hint 2</summary>

Rearrange to solve for n given a.

</details>

<details><summary>Hint 3</summary>

Check that n is a whole number and at least 3.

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
        int a;
        cin >> a;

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
            int a = sc.nextInt();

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
        a = int(input())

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
  const a = parseInt(lines[idx++]);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
60
```

Expected output:

```
YES
```
**Test 2**

Input:

```
1
30
```

Expected output:

```
NO
```

