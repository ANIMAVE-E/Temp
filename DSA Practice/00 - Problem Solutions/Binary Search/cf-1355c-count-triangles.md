# Count Triangles

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: binary-search, two-pointers, math, implementation · Category: Binary Search

> Count non-degenerate triangles with sides drawn from three nested ranges, using threshold points and closed form arithmetic instead of a triple nested loop.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1355c-count-triangles  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1355c-count-triangles

## Problem Statement

You are given four integers A, B, C, and D with A at most B at most C at most D. Count how many non-degenerate triangles with integer sides x, y, and z exist such that A is at most x, x is at most B, B is at most y, y is at most C, C is at most z, and z is at most D. A triangle is non-degenerate if its three vertices are not collinear, meaning the sum of any two sides must exceed the third.

![The three sides are pinned to nested ranges, with x smallest, y in the middle, and z largest.](../images/cf-1355c-count-triangles/1786229471507-480611421.png)

*The three sides are pinned to nested ranges, with x smallest, y in the middle, and z largest.*

| Field | Detail |
|---|---|
| Problem Summary | Count integer triples x, y, z from nested ranges A to B, B to C, and C to D that form a valid non-degenerate triangle. |
| Input | Four integers A, B, C, and D. |
| Output | The total count of valid triangles. |
| Constraints | All four values are between 1 and 500000, with A at most B at most C at most D. |
| Requirements | Only the triangle inequality involving the two smaller sides against the largest side ever needs checking here. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Threshold counting with binary search over sorted ranges. |
| Difficulty | Advanced |
| Tags | Binary Search, Two Pointers, Math, Implementation |
| Interview Focus | Recognizing that since the ranges are nested and ordered, z is always the largest side, reducing the triangle inequality to a single condition that can be counted with range arithmetic. |

---

## Understand the Problem

Because x is bounded by B, y is bounded between B and C, and z is bounded between C and D, we always have x at most y and y at most z, meaning z is always the largest of the three sides. For a triangle with a largest side z, the only inequality that can ever fail is the sum of the two smaller sides exceeding z, since the other two triangle inequalities are automatically satisfied whenever z is the largest side. This means counting valid triangles reduces to counting triples where x plus y is strictly greater than z.

> **A Simple Way to Picture This**
> 
> Picture three ropes of different lengths, chosen from three separate baskets ordered from shortest to longest. Since the basket for z always contains ropes at least as long as anything from the other two baskets, the only way the ropes can fail to form a triangle is if the two shorter ropes combined are still not long enough to beat the longest one.

---

## Understand with Examples

### Example: A = 1, B = 2, C = 3, D = 4

Trying every combination of x from 1 to 2, y from 2 to 3, and z from 3 to 4, and checking x plus y greater than z, four combinations succeed, with sides 1, 3, 3, then 2, 2, 3, then 2, 3, 3, and finally 2, 3, 4, matching the expected answer of 4.

![Every valid triple satisfies x plus y exceeding z, the only inequality that can ever fail here.](../images/cf-1355c-count-triangles/1786229473437-406310608.png)

*Every valid triple satisfies x plus y exceeding z, the only inequality that can ever fail here.*

### Example: A = 500000, B = 500000, C = 500000, D = 500000

Here every range collapses to the single value 500000, so the only possible triple is 500000, 500000, 500000, and since the sum of any two sides clearly exceeds the third, this forms exactly one valid equilateral triangle, matching the expected answer of 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since z is always the largest side, the entire counting problem reduces to counting triples where x plus y is strictly greater than z.  
>   
> Observation 2: fixing a value of y, as x increases the largest allowed z, which is x plus y minus 1, also increases, so the number of valid z values for a fixed x and y grows in a predictable, steadily increasing way.  
>   
> Observation 3: for a fixed y, the range of valid z values, capped between C and D, can be described directly using two threshold points, the smallest x for which any z becomes valid, and the largest x for which the cap D itself becomes the limiting factor instead of x plus y.  
>   
> Observation 4: once these threshold points are found, for each fixed y, the total count of valid x and z combinations can be computed directly using arithmetic series formulas, without checking every individual x and z pair.

![For a fixed y, two threshold points along the x range split the count into a growing region and a saturated region.](../images/cf-1355c-count-triangles/1786229475383-312424392.png)

*For a fixed y, two threshold points along the x range split the count into a growing region and a saturated region.*

This turns the whole problem into looping over each possible value of y, finding two threshold points using binary search or direct arithmetic, and adding up a closed form count for each of them.

---

## Brute Force Solution

The most direct way to solve this is to try every possible combination of x, y, and z within their respective ranges and check the triangle inequality for each one directly.

### Step by step algorithm

- Loop over every possible value of x from A to B.
- For each x, loop over every possible value of y from B to C.
- For each pair of x and y, loop over every possible value of z from C to D.
- Check whether x plus y is strictly greater than z, and count every triple that satisfies this.

![Checking every possible triple directly eventually counts every valid triangle, but at overwhelming cost.](../images/cf-1355c-count-triangles/1786229477325-590164866.png)

*Checking every possible triple directly eventually counts every valid triangle, but at overwhelming cost.*

**python**

```python
def brute_force(a, b, c, d):
    count = 0
    for x in range(a, b + 1):
        for y in range(b, c + 1):
            for z in range(c, d + 1):
                if x + y > z:
                    count += 1
    return count
```

**java**

```java
static long bruteForce(int a, int b, int c, int d) {
    long count = 0;
    for (int x = a; x <= b; x++) {
        for (int y = b; y <= c; y++) {
            for (int z = c; z <= d; z++) {
                if (x + y > z) count++;
            }
        }
    }
    return count;
}
```

**cpp**

```cpp
long long bruteForce(int a, int b, int c, int d) {
    long long count = 0;
    for (int x = a; x <= b; x++) {
        for (int y = b; y <= c; y++) {
            for (int z = c; z <= d; z++) {
                if (x + y > z) count++;
            }
        }
    }
    return count;
}
```

### Why the code is written this way

- Every possible x, y, and z combination is generated directly, covering every conceivable triple.
- The triangle inequality is checked directly for each triple, mirroring the problem's own condition.
- Every valid triple found increases a running total count.

---

## Analyze the Brute Force

This method is correct, since it checks every possible triple directly against the triangle inequality. But each of the three ranges can span up to 500000 values, making the total number of triples potentially reach into the hundreds of billions, far too slow to check one at a time.

> **Time and Space Complexity**
> 
> Time: O of the product of the three range sizes, completely infeasible for the given constraints.  
> Space: O(1) extra beyond simple counters.

The brute force wastes enormous effort checking individual z values one at a time when, for a fixed x and y, every valid z forms one single contiguous range that can be counted directly with simple arithmetic.

---

## Optimize the Solution

Loop over each possible value of y once, and for each y, use two threshold points along the x range to split the count of valid x and z combinations into a closed form sum, avoiding any explicit loop over z.

- For each value of y from B to C, find the smallest x for which at least one z in the valid range satisfies the triangle inequality.
- Find the largest x for which the upper bound D itself, rather than x plus y minus 1, becomes the limiting factor on z.
- For x values between these two threshold points, the count of valid z grows steadily with x, summed using an arithmetic series formula.
- For x values beyond the second threshold point, the count of valid z stays constant at its maximum possible value, summed as a simple multiplication.
- Add the contribution from every value of y together to get the final total.

---

## Optimized Solution

### Dry run for A = 1, B = 2, C = 3, D = 4

For y equal to 2, the smallest x making any z valid is found where x plus y minus 1 reaches at least C, giving x at least 2, capped within the range 1 to 2, so x0 is 2. The largest x where D itself becomes the limiting factor is where x plus y minus 1 reaches at least D, giving x at least 3, but capped at B equal to 2, so no x reaches full saturation here. For x equal to 2, the valid z values range from C up to the smaller of D and x plus y minus 1, which is 3, giving exactly 1 valid z. This contributes 1 triple for y equal to 2. Repeating this process for y equal to 3 and summing every contribution gives a total of 4, matching the expected answer.

### Why This Works

Since z is always the largest side, the triangle inequality reduces to a single threshold condition on x plus y compared to z, and for a fixed y, the number of valid z values as x increases grows in a simple, predictable pattern, first increasing steadily and then staying flat once the upper bound D is reached. Splitting the x range into these two regions using threshold points lets each region's contribution be computed with a direct arithmetic formula instead of individually checking every z value.

![Splitting the x range at two threshold points turns a triple nested loop into a sum of two arithmetic series per value of y.](../images/cf-1355c-count-triangles/1786229479271-642956377.png)

*Splitting the x range at two threshold points turns a triple nested loop into a sum of two arithmetic series per value of y.*

### Code walkthrough

**python**

```python
def solve(a, b, c, d):
    total = 0
    for y in range(b, c + 1):
        x0 = max(a, c - y + 1)
        if x0 > b:
            continue
        x1 = min(b, d - y + 1)
        if x1 >= x0:
            n_terms = x1 - x0 + 1
            total += n_terms * ((x0 + y - c) + (x1 + y - c)) // 2
        x2_start = max(x1 + 1, x0)
        if x2_start <= b:
            n_terms2 = b - x2_start + 1
            total += n_terms2 * (d - c + 1)
    return total
```

**java**

```java
static long solve(int a, int b, int c, int d) {
    long total = 0;
    for (int y = b; y <= c; y++) {
        int x0 = Math.max(a, c - y + 1);
        if (x0 > b) continue;
        int x1 = Math.min(b, d - y + 1);
        if (x1 >= x0) {
            long nTerms = x1 - x0 + 1;
            total += nTerms * ((long)(x0 + y - c) + (x1 + y - c)) / 2;
        }
        int x2Start = Math.max(x1 + 1, x0);
        if (x2Start <= b) {
            long nTerms2 = b - x2Start + 1;
            total += nTerms2 * (d - c + 1);
        }
    }
    return total;
}
```

**cpp**

```cpp
long long solve(int a, int b, int c, int d) {
    long long total = 0;
    for (int y = b; y <= c; y++) {
        int x0 = max(a, c - y + 1);
        if (x0 > b) continue;
        int x1 = min(b, d - y + 1);
        if (x1 >= x0) {
            long long nTerms = x1 - x0 + 1;
            total += nTerms * ((long long)(x0 + y - c) + (x1 + y - c)) / 2;
        }
        int x2Start = max(x1 + 1, x0);
        if (x2Start <= b) {
            long long nTerms2 = b - x2Start + 1;
            total += nTerms2 * (d - c + 1);
        }
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since the loop over y already runs in time proportional to the size of the middle range, and every value of y is handled in constant time using direct arithmetic, this approach is already close to the fastest possible, since every value of y genuinely needs to be considered at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the two threshold points per value of y are found, the entire contribution collapses into two arithmetic series sums. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every triple directly) | O of the product of the three range sizes | O(1) extra | Correct but far too slow for the given constraints. |
| Optimized (threshold counting per value of y) | O(C minus B) | O(1) extra | The expected answer, one pass over the middle range using closed form sums. |

---

## Key Takeaways

The core idea is that the nested, ordered ranges guarantee z is always the largest side, reducing the triangle inequality to a single condition, and threshold points along the x range let each value of y be handled with direct arithmetic instead of nested loops.

### Common Mistakes

- Forgetting that the other two triangle inequalities are automatically satisfied once z is guaranteed to be the largest side.
- Getting the threshold point formulas backward, mixing up which one bounds the growing region and which one bounds the saturated region.
- Forgetting to clip the threshold points within the valid x range before using them in the arithmetic series formulas.
- Using 32-bit integer arithmetic for the final total, which can overflow given how large the ranges can be.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All four values equal | Exactly one valid equilateral triangle, since the sum of any two equal sides always exceeds the third. |
| No valid triples exist for some or all values of y | Those values of y simply contribute zero to the total. |
| Very large ranges close to the maximum constraint | The closed form arithmetic keeps the total computation fast despite the large range sizes. |
| The smallest possible ranges, single values throughout | Reduces directly to checking one single triple. |

### Interview Tips

This problem rewards recognizing that ordered, nested ranges guarantee which side is always the largest, collapsing three separate triangle inequalities down to just one. Explaining why counting valid z values for a fixed x and y forms a single contiguous range, rather than needing to be checked value by value, demonstrates the exact insight needed to replace a triple nested loop with closed form arithmetic.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the ranges were not guaranteed to be ordered this way, think about how you would first need to determine which side is largest before applying any triangle inequality shortcut.  
>   
> If they say can you count triangles satisfying a stricter inequality, like a right triangle condition, think about how the threshold arithmetic would need to change to a different comparison.  
>   
> If they say what if you needed to enumerate the actual triples, not just count them, think about how the threshold points could guide a direct enumeration instead of just a count.

### Interview Follow up Questions

- How would you adapt this approach if the three ranges were not guaranteed to be ordered relative to each other?
- Can you count triangles satisfying an additional condition, like being isosceles, using a similar threshold approach?
- What changes if you needed to find the actual list of valid triples instead of just their count?
- How would you solve this if there were more than three sides, counting valid non-degenerate polygons instead?

### Pattern Connections

- Threshold counting problems, where a growing condition splits a range into a rising region and a saturated region.
- Two pointer and binary search problems, where finding boundary points replaces checking every individual value.
- Triangle inequality problems, where knowing which side is largest simplifies three conditions down to just one.

> **Complexity Summary**
> 
> The optimized method runs in O(C minus B) time and O(1) extra space, using closed form arithmetic for each value of y.

---

## Final Summary

- Pattern: threshold counting with binary search over sorted ranges.
- Core Idea: since z is always the largest side, the triangle inequality reduces to one condition, and threshold points let each value of y be counted with direct arithmetic.
- Time: O(C minus B) for the optimized method. O of the product of the three range sizes for the brute force.
- Space: O(1) extra for the optimized method.
- Most Important Observation: for a fixed y, the count of valid z values as x increases first grows steadily, then saturates at a constant maximum.
- Interview Difficulty: hard, a strong example of using range structure to replace nested loops with closed form sums.
- One line memory trick: z is always largest, so count x plus y greater than z using two threshold points per value of y.

---

# Practice in the code editor

## Problem

Yuri has favourite numbers A, B, C and D, where A  z.

Two triangles are counted separately if their triples (x, y, z) differ.

Input format: a single line with four integers A, B, C and D.

Output format: print a single integer, the number of such triangles.

## Examples

**Example 1**

```
Input:  A = 1, B = 2, C = 3, D = 4
Output: 4
```

The valid triangles are (1, 3, 3), (2, 2, 3), (2, 3, 3) and (2, 3, 4), so the answer is 4.
**Example 2**

```
Input:  A = 1, B = 2, C = 2, D = 5
Output: 3
```

The valid triangles are (1, 2, 2), (2, 2, 2) and (2, 2, 3), so the answer is 3.
**Example 3**

```
Input:  A = 500000, B = 500000, C = 500000, D = 500000
Output: 1
```

The only triple is (500000, 500000, 500000), an equilateral triangle, so the answer is 1.

## Constraints

- `1 <= A <= B <= C <= D <= 5 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Since x  z needs checking.

</details>

<details><summary>Hint 2</summary>

For a fixed y, as x increases, the largest allowed z also increases, up to the cap D.

</details>

<details><summary>Hint 3</summary>

Find two threshold points along the x range: where z first becomes valid, and where D becomes the limiting factor, then sum each region with closed form arithmetic.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int a, b, c, d;
    cin >> a >> b >> c >> d;

    // Write your solution here.
    // For each y, find two threshold points along x and sum closed form contributions.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int a = sc.nextInt(), b = sc.nextInt(), c = sc.nextInt(), d = sc.nextInt();

        // Write your solution here.
        // For each y, find two threshold points along x and sum closed form contributions.
    }
}

```

**python**

```python
def main():
    a, b, c, d = map(int, input().split())

    # Write your solution here.
    # For each y, find two threshold points along x and sum closed form contributions.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [a, b, c, d] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.
// For each y, find two threshold points along x and sum closed form contributions.

```

## Sample test cases

**Test 1**

Input:

```
1 2 3 4
```

Expected output:

```
4
```
**Test 2**

Input:

```
1 2 2 5
```

Expected output:

```
3
```
**Test 3**

Input:

```
500000 500000 500000 500000
```

Expected output:

```
1
```

