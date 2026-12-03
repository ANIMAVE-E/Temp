# Ichihime and Triangle

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: sorting, math, construction · Category: Sorting And Searching

> Find x, y, and z from 3 overlapping ranges forming a valid triangle, using the always valid direct construction x equal to b, y and z equal to c.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1337a-ichihime-and-triangle  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1337a-ichihime-and-triangle

## Problem Statement

Given 4 positive integers a, b, c, and d, with a at most b, b at most c, and c at most d, find integers x, y, and z, with x between a and b, y between b and c, and z between c and d, such that x, y, and z form a triangle with a positive, non zero area.

![Choosing 1 value from each of 3 overlapping ranges so the 3 chosen values always form a genuine triangle.](../images/cf-1337a-ichihime-and-triangle/1786389547326-241361420.png)

*Choosing 1 value from each of 3 overlapping ranges so the 3 chosen values always form a genuine triangle.*

| Field | Detail |
|---|---|
| Problem Summary | Find x, y, and z from 3 given overlapping ranges such that they form a valid triangle with positive area. |
| Input | The 4 non decreasing values a, b, c, and d defining the 3 ranges. |
| Output | Any valid x, y, and z satisfying both the range and triangle requirements. |
| Constraints | A solution is always guaranteed to exist for any valid input. |
| Requirements | x must fall between a and b, y between b and c, and z between c and d, and the 3 values together must satisfy the triangle inequality in every direction. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Always valid construction, recognizing that choosing 2 of the 3 values to be equal at a shared boundary point automatically satisfies most of the triangle requirement, regardless of the specific numbers involved. |
| Difficulty | Beginner |
| Tags | Sorting, Math, Construction |
| Interview Focus | Recognizing that a specific, always available choice guarantees a valid answer without needing to reason about the actual magnitudes of a, b, c, and d at all. |

---

## Understand the Problem

Since b sits at the boundary shared by the first 2 ranges, and c sits at the boundary shared by the last 2 ranges, choosing x equal to b, and both y and z equal to c, is always a legal choice within every range, because b never exceeds b, and c always falls at or above b and at or below d. With y and z both equal to c, 2 of the 3 triangle inequality checks become trivial, since c plus c always exceeds any smaller or equal positive x, and the third check, x plus c exceeding c, holds automatically for any positive x.

> **A Simple Way to Picture This**
> 
> Picture picking the exact boundary values that the 3 ranges already share with each other, since lining up 2 of the 3 chosen values at the same point always leaves more than enough room to satisfy every triangle check.

---

## Understand with Examples

### Example: a equals 1, b equals 3, c equals 5, d equals 8

Choosing x equal to 3, y equal to 5, and z equal to 5 stays within every required range, since 3 is between 1 and 3, and 5 is between 3 and 5, and also between 5 and 8. Checking the triangle requirement, 3 plus 5 exceeds 5, and 5 plus 5 exceeds 3, and 5 plus 3 exceeds 5, confirming a valid triangle.

![Choosing x equal to b, and y and z both equal to c, always lands within every required range and always forms a valid triangle.](../images/cf-1337a-ichihime-and-triangle/1786389549407-129699421.png)

*Choosing x equal to b, and y and z both equal to c, always lands within every required range and always forms a valid triangle.*

### Example: a equals b equals c equals d equals 4

With every range collapsed to the single value 4, choosing x, y, and z all equal to 4 gives an equilateral triangle, which is always a valid triangle with positive area.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: b is always a legal choice for x, since it sits at the very top of x's allowed range.  
>   
> Observation 2: c is always a legal choice for both y and z, since it sits at the bottom of y's range and the top of z's range simultaneously.  
>   
> Observation 3: choosing y and z both equal to c means 2 sides of the triangle are identical, immediately satisfying the triangle check between those 2 sides.  
>   
> Observation 4: the remaining check, x plus c exceeding c, reduces to simply requiring x to be a positive number, which it always is by the problem's own guarantees.  
>   
> Observation 5: this single fixed choice works for every possible input, with no dependence on the actual magnitudes involved.

![A single fixed choice, using the shared boundary values, satisfies every requirement regardless of the actual numbers given.](../images/cf-1337a-ichihime-and-triangle/1786389551434-190468430.png)

*A single fixed choice, using the shared boundary values, satisfies every requirement regardless of the actual numbers given.*

This turns the problem into recognizing 1 universally valid construction, rather than searching for a solution at all.

---

## Brute Force Solution

A brute force approach might try every possible value of x within its range, every possible value of y within its range, and every possible value of z within its range, checking the triangle requirement for each combination.

### Step by step algorithm

- Try every possible value of x from a up to b.
- For each value of x, try every possible value of y from b up to c.
- For each pair of x and y, try every possible value of z from c up to d.
- Check whether x, y, and z together satisfy the triangle requirement.
- Report the first combination found that works.

![Searching through every possible combination of values directly repeats far more work than recognizing a single construction that always works.](../images/cf-1337a-ichihime-and-triangle/1786389553214-587875022.png)

*Searching through every possible combination of values directly repeats far more work than recognizing a single construction that always works.*

**python**

```python
def brute_force(a, b, c, d):
    for x in range(a, b + 1):
        for y in range(b, c + 1):
            for z in range(c, d + 1):
                if x + y > z and y + z > x and z + x > y:
                    return x, y, z
    return None
```

**java**

```java
static int[] bruteForce(int a, int b, int c, int d) {
    // Try every possible combination of x, y, and z within their
    // ranges directly, checking the triangle requirement each time.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return null;
}
```

**cpp**

```cpp
tuple<int,int,int> bruteForce(int a, int b, int c, int d) {
    // Try every possible combination of x, y, and z within their
    // ranges directly, checking the triangle requirement each time.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {0, 0, 0};
}
```

### Why the code is written this way

- Every possible combination is checked directly, guaranteeing a valid answer is found by exhaustive search.
- The triangle check mirrors the problem's own requirement exactly.
- This approach works correctly, but searching through every possible combination is unnecessary work when a single fixed construction always succeeds.

---

## Analyze the Brute Force

Searching through every possible value of x, y, and z means the number of combinations checked grows with the product of the 3 range sizes, which is far more work than necessary given that a specific, always valid choice can be identified directly without any search at all.

> **Time and Space Complexity**
> 
> Time: O(the product of the 3 range sizes), from checking every combination directly.  
> Space: O(1) additional space beyond the current candidate values.

This motivates recognizing a fixed construction that always satisfies every requirement, replacing the entire search with a direct, constant time answer.

---

## Optimize the Solution

Choose x equal to b, and both y and z equal to c, directly, without checking any other candidates at all.

![A single always valid choice, using the shared boundary values b and c, replaces the entire search with a direct answer.](../images/cf-1337a-ichihime-and-triangle/1786389554970-42092007.png)

*A single always valid choice, using the shared boundary values b and c, replaces the entire search with a direct answer.*

- Set x equal to b, the shared upper boundary of x's range and lower boundary of y's range.
- Set y equal to c, the shared upper boundary of y's range and lower boundary of z's range.
- Set z equal to c as well, reusing the same shared boundary value.
- Report x, y, and z as the answer directly, without any further checking.

---

## Optimized Solution

### Dry run for a equals 1, b equals 3, c equals 5, d equals 8

Setting x equal to b, which is 3, y equal to c, which is 5, and z equal to c as well, which is also 5, gives the triple 3, 5, 5. Every range requirement is satisfied directly by construction, and the triangle check passes immediately, since 3 plus 5 exceeds 5, and twice 5 exceeds 3.

### Why This Works

Since b always lies within x's allowed range by definition, and c always lies within both y's and z's allowed ranges by definition, this construction never violates any of the range requirements. With y and z both set to the same value c, the triangle inequality between them, y plus z exceeding x, becomes 2 times c exceeding x, which always holds since x is at most b, and b is at most c. The remaining 2 triangle checks, involving x plus c exceeding c, hold automatically for any positive x, completing the guarantee that this construction always produces a valid triangle.

### Code walkthrough

**python**

```python
def solve(a, b, c, d):
    return b, c, c
```

**java**

```java
static int[] solve(int a, int b, int c, int d) {
    return new int[]{b, c, c};
}
```

**cpp**

```cpp
tuple<int,int,int> solve(int a, int b, int c, int d) {
    return {b, c, c};
}
```

---

## Further Optimization (If Possible)

Since the answer is produced directly from the given values with no computation, comparison, or search of any kind, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> The answer is read directly from the input values themselves, already achieved in constant time, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search every combination) | O(the product of the 3 range sizes) | O(1) additional space | Correct but unnecessary work compared to a direct always valid construction. |
| Direct construction using shared boundaries | O(1) | O(1) | The expected and correct approach, requiring no search or computation at all. |

---

## Key Takeaways

The core idea is that choosing x equal to b, and both y and z equal to c, always produces a valid triangle within every required range, regardless of the specific values of a, b, c, and d, making the entire problem a direct, constant time construction.

### Common Mistakes

- Searching for a solution through trial and error instead of recognizing the always valid fixed construction.
- Choosing y and z to be different values unnecessarily, requiring extra case analysis that is not actually needed.
- Forgetting that the ranges overlap at shared boundary points, which is exactly what makes the simple construction work.
- Overcomplicating the triangle inequality check when 2 of the 3 chosen values are already equal.

### Edge Cases

| Case | Detail |
|---|---|
| a, b, c, and d all equal to the same value | Correctly produces an equilateral triangle, still valid. |
| b and c far apart from each other | Correctly handled the same way, since the construction never depends on the gap size. |
| a equal to b, collapsing the first range to a single point | Correctly handled, since x is forced to that single value anyway. |
| c equal to d, collapsing the last range to a single point | Correctly handled, since z is forced to that single value anyway. |

### Interview Tips

This problem rewards resisting the urge to search or case split when a simple, universally valid construction is available, especially when ranges overlap at natural boundary points. Clearly explaining why setting 2 sides equal simplifies the triangle inequality down to a trivial check demonstrates efficient, confident problem solving.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the 3 ranges did not overlap at shared boundary points, think about how the always valid construction would break down and a real search might become necessary.  
>   
> If they say what if you needed 3 distinct values instead of allowing repeats, think about how choosing values slightly inside the ranges instead of exactly at the boundaries might still work.  
>   
> If they say can you prove this construction always satisfies the triangle inequality, think through each of the 3 checks individually using the fact that y and z are equal.

### Interview Follow up Questions

- How would this approach need to change if the 3 ranges did not share boundary points with each other?
- What would change if x, y, and z were required to be 3 distinct values?
- Can you prove rigorously why setting y and z both equal to c always satisfies the triangle inequality?
- How would you find a different valid triple if this specific construction were disallowed for some reason?

### Pattern Connections

- Always valid construction, a broadly useful technique whenever a problem guarantees a solution exists and a fixed pattern can be shown to always work.
- Exploiting shared boundary values between overlapping ranges, a recurring idea in problems involving several linked constraints.
- Simplifying an inequality by making 2 quantities equal, a common trick for collapsing multiple conditions into 1 trivial check.

> **Complexity Summary**
> 
> The direct construction using shared boundaries approach runs in O(1) time and O(1) space, reading the answer directly from the given values.

---

## Final Summary

- Pattern: always valid construction using shared range boundaries.
- Core Idea: choosing x equal to b, and both y and z equal to c, always satisfies both the range and triangle requirements.
- Time: O(1), a direct construction with no computation needed.
- Space: O(1), no additional data structures needed.
- Most Important Observation: setting 2 of the 3 triangle sides equal reduces the triangle inequality to a trivial, always true check.
- Interview Difficulty: beginner, once the always valid construction is recognized.
- One line memory trick: answer b, c, c every single time.

---

# Practice in the code editor

## Problem

You are given four positive integers a, b, c, d such that a  c because b >= 1, and c + c > b because c >= b >= 1.

The original Codeforces problem has several test cases per input; this version reads a single test case.

Input format: a single line with four integers a, b, c and d.

Output format: print the three integers x, y and z on one line, separated by spaces.

## Examples

**Example 1**

```
Input:  a = 1, b = 3, c = 5, d = 8
Output: 3 5 5
```

x = 3, y = 5, z = 5 satisfy the ranges, and 3 + 5 > 5, 5 + 5 > 3, so the triangle has positive area.
**Example 2**

```
Input:  a = 4, b = 4, c = 4, d = 4
Output: 4 4 4
```

All values are forced to be 4, and 4, 4, 4 is an equilateral triangle.
**Example 3**

```
Input:  a = 1, b = 1, c = 1000000000, d = 1000000000
Output: 1 1000000000 1000000000
```

x = 1, y = z = 1000000000 gives an isosceles triangle, since 1 + 1000000000 > 1000000000.

## Constraints

- `1 <= a <= b <= c <= d <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A solution is always guaranteed to exist.

</details>

<details><summary>Hint 2</summary>

Try setting x equal to b, the shared boundary of the first 2 ranges.

</details>

<details><summary>Hint 3</summary>

Try setting y and z both equal to c, the shared boundary of the last 2 ranges.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long a, b, c, d;
    cin >> a >> b >> c >> d;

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
        long c = sc.nextLong();
        long d = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    a, b, c, d = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [a, b, c, d] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1 3 5 8
```

Expected output:

```
3 5 5
```

