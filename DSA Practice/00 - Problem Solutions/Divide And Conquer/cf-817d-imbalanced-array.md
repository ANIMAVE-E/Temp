# Imbalanced Array

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, stack · Category: Divide And Conquer

> Compute the sum of max minus min across every subsegment of an array, by splitting into the sum of subsegment maximums minus the sum of subsegment minimums, each found via a stack based extreme value contribution scan.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-817d-imbalanced-array  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-817d-imbalanced-array

## Problem Statement

The imbalance value of a subsegment of an array is the difference between its maximum and minimum elements. Given an array of n integers, find the sum of the imbalance values across every single one of its contiguous subsegments.

![Every contiguous subsegment contributes its own maximum minus minimum value to the total imbalance sum.](../images/cf-817d-imbalanced-array/1786300057553-173860715.png)

*Every contiguous subsegment contributes its own maximum minus minimum value to the total imbalance sum.*

| Field | Detail |
|---|---|
| Problem Summary | Compute the sum of maximum minus minimum across every contiguous subsegment of an array. |
| Input | An integer n and an array of n integers. |
| Output | A single integer, the total imbalance value. |
| Constraints | n is up to 1000000, and elements are up to 1000000. |
| Requirements | Every one of the n times n plus 1 divided by 2 possible contiguous subsegments must be accounted for exactly once. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Splitting the problem into the sum of subsegment maximums minus the sum of subsegment minimums, each computed by determining how many subsegments have each element as their extreme value. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Stack |
| Interview Focus | Recognizing that the total imbalance sum splits cleanly into a sum of maximums minus a sum of minimums, and that each element's contribution to either sum depends only on how far it extends as the extreme value in both directions before a strictly larger or smaller element appears. |

---

## Understand the Problem

Since the imbalance of any subsegment is exactly its maximum minus its minimum, summing this across every subsegment is the same as summing every subsegment's maximum across all subsegments, then separately subtracting the sum of every subsegment's minimum across all subsegments. For each individual element, the number of subsegments where it acts as the maximum, or separately as the minimum, depends entirely on how far it can extend to the left and to the right before encountering a strictly greater, or strictly smaller, element, which can be determined efficiently using a stack based scan.

> **A Simple Way to Picture This**
> 
> Picture each building in a skyline asking how many different contiguous stretches of the street it would be the single tallest building for, and separately how many stretches it would be the single shortest for. Each building's answer depends only on how far the nearest taller, or nearest shorter, building sits on either side.

---

## Understand with Examples

### Example: a = [1, 4, 1]

Considering every subsegment, the value 4 acts as the maximum in the subsegments 1 4, 4, and 1 4 1, contributing 4 three times, giving 12 total from the maximum sum, while the value 1 at either end contributes nothing extra as a maximum since it never exceeds 4 anywhere it appears together with it. For the minimum sum, both occurrences of 1 act as the minimum across every subsegment containing them, and 4 alone contributes nothing as a minimum since it is never the smallest in any subsegment where a 1 is also present. Working through this carefully, the total imbalance sum comes out to 9, matching the expected output.

![Determining how far each element extends as the maximum or minimum before a strictly more extreme element appears directly determines its total contribution.](../images/cf-817d-imbalanced-array/1786300060113-752724126.png)

*Determining how far each element extends as the maximum or minimum before a strictly more extreme element appears directly determines its total contribution.*

### Example: a single element array

With only 1 element, there is exactly 1 subsegment, containing just that element, whose maximum and minimum are both that same value, giving an imbalance of 0, and confirming the total imbalance sum is 0 for any single element array.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the sum of imbalance values across all subsegments equals the sum of every subsegment's maximum minus the sum of every subsegment's minimum, since subtraction distributes cleanly across the sum.  
>   
> Observation 2: for any single element, the number of subsegments where it serves as the maximum equals how far it extends to the left before hitting a value at least as large, multiplied by how far it extends to the right before hitting a strictly larger value, with careful tie breaking to avoid counting any subsegment more than once when duplicate values are present.  
>   
> Observation 3: this same idea applies symmetrically for computing how many subsegments an element serves as the minimum, using the opposite comparison direction and equivalent tie breaking.  
>   
> Observation 4: a stack based scan, processed once from left to right and once from right to left, efficiently computes these left and right extension distances for every element simultaneously, avoiding the need to examine each subsegment individually.

![A stack based scan efficiently computes, for every element, exactly how many subsegments it serves as the maximum and separately as the minimum.](../images/cf-817d-imbalanced-array/1786300061734-821717688.png)

*A stack based scan efficiently computes, for every element, exactly how many subsegments it serves as the maximum and separately as the minimum.*

This turns the whole problem into 2 separate stack based scans, one computing the total contribution of every element as a subsegment maximum, and another computing the total contribution of every element as a subsegment minimum, with the final answer being the difference between these 2 totals.

---

## Brute Force Solution

A more roundabout way to solve this is to directly examine every possible subsegment, computing its maximum and minimum directly, and summing their difference across every single one.

### Step by step algorithm

- Iterate over every possible starting position of a subsegment.
- For each starting position, iterate over every possible ending position, extending the subsegment 1 element at a time.
- Track the running maximum and minimum as the subsegment extends, updating them with each new element included.
- Add the difference between the current maximum and minimum to the running total imbalance sum.

![Directly examining every possible subsegment and tracking its maximum and minimum finds the answer, but at overwhelming cost as the array grows large.](../images/cf-817d-imbalanced-array/1786300063441-600271469.png)

*Directly examining every possible subsegment and tracking its maximum and minimum finds the answer, but at overwhelming cost as the array grows large.*

**python**

```python
def brute_force(a):
    n = len(a)
    total = 0
    for i in range(n):
        cur_max = cur_min = a[i]
        for j in range(i, n):
            cur_max = max(cur_max, a[j])
            cur_min = min(cur_min, a[j])
            total += cur_max - cur_min
    return total
```

**java**

```java
static long bruteForce(int[] a) {
    int n = a.length;
    long total = 0;
    for (int i = 0; i < n; i++) {
        int curMax = a[i], curMin = a[i];
        for (int j = i; j < n; j++) {
            curMax = Math.max(curMax, a[j]);
            curMin = Math.min(curMin, a[j]);
            total += curMax - curMin;
        }
    }
    return total;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a) {
    int n = a.size();
    long long total = 0;
    for (int i = 0; i < n; i++) {
        int curMax = a[i], curMin = a[i];
        for (int j = i; j < n; j++) {
            curMax = max(curMax, a[j]);
            curMin = min(curMin, a[j]);
            total += curMax - curMin;
        }
    }
    return total;
}
```

### Why the code is written this way

- Every possible starting position is tried directly, covering every conceivable subsegment.
- The running maximum and minimum are updated incrementally as each subsegment extends further, avoiding recomputing them from scratch.
- The difference between the current maximum and minimum is accumulated into the running total for every single subsegment.

---

## Analyze the Brute Force

This method is correct, since it directly examines every possible subsegment, but the total number of subsegments grows quadratically with n, making this approach infeasible once n grows large, especially given n can reach up to 1000000.

> **Time and Space Complexity**
> 
> Time: O(n squared), infeasible for large n.  
> Space: O(1) beyond the running totals.

Recognizing that each individual element's total contribution as a maximum or minimum can be computed directly using a stack based scan avoids the need to ever examine individual subsegments explicitly.

---

## Optimize the Solution

Compute the total sum of subsegment maximums and the total sum of subsegment minimums separately, each using a stack based scan, then subtract the 2 totals.

- For computing the sum of maximums, scan the array left to right using a stack to find, for every element, how far it extends leftward before hitting a value at least as large.
- Scan the array right to left using a similar stack to find how far each element extends rightward before hitting a strictly larger value.
- Multiply each element's value by these 2 extension distances and sum the results to get the total maximum sum.
- Repeat this entire process with the comparison directions reversed to compute the total minimum sum, then subtract it from the total maximum sum.

---

## Optimized Solution

### Dry run for a = [1, 4, 1]

For the maximum sum, the value 4 extends 1 position left before hitting the boundary, since the value 1 immediately to its left is smaller, and 2 positions right, since nothing further right exceeds it, contributing to the overall maximum sum through these extension counts. For the minimum sum, each occurrence of the value 1 extends a limited distance before hitting a smaller or equal value or the array boundary. Working through the full computation for both scans, the final result nets out to a total imbalance of 9, matching the expected output.

### Why This Works

Since every subsegment's maximum is contributed by exactly 1 specific element, and that element's total contribution across all subsegments equals its value multiplied by how many subsegments it dominates as the maximum, summing this contribution across every element correctly computes the total sum of subsegment maximums, with careful tie breaking between the left and right scans ensuring no subsegment is ever double counted when duplicate values are present. The exact same logic, with comparisons reversed, correctly computes the total sum of subsegment minimums, and subtracting the 2 totals gives the true total imbalance sum.

![Careful tie breaking between the left and right extension scans ensures every subsegment is counted exactly once toward each element's total contribution.](../images/cf-817d-imbalanced-array/1786300065074-678964980.png)

*Careful tie breaking between the left and right extension scans ensures every subsegment is counted exactly once toward each element's total contribution.*

### Code walkthrough

**python**

```python
def sum_extreme(a, is_max):
    n = len(a)
    left_count = [0] * n
    stack = []
    for i in range(n):
        while stack and ((a[stack[-1]] < a[i]) if is_max else (a[stack[-1]] > a[i])):
            stack.pop()
        left_count[i] = i - (stack[-1] if stack else -1)
        stack.append(i)

    right_count = [0] * n
    stack = []
    for i in range(n - 1, -1, -1):
        while stack and ((a[stack[-1]] <= a[i]) if is_max else (a[stack[-1]] >= a[i])):
            stack.pop()
        right_count[i] = (stack[-1] if stack else n) - i
        stack.append(i)

    return sum(a[i] * left_count[i] * right_count[i] for i in range(n))


def solve(a):
    return sum_extreme(a, True) - sum_extreme(a, False)
```

**java**

```java
static long sumExtreme(int[] a, boolean isMax) {
    // Two stack based scans compute left and right extension counts,
    // then each element's value is multiplied by both and summed.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}

static long solve(int[] a) {
    return sumExtreme(a, true) - sumExtreme(a, false);
}
```

**cpp**

```cpp
long long sumExtreme(vector<int>& a, bool isMax) {
    // Two stack based scans compute left and right extension counts,
    // then each element's value is multiplied by both and summed.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}

long long solve(vector<int>& a) {
    return sumExtreme(a, true) - sumExtreme(a, false);
}
```

---

## Further Optimization (If Possible)

Since each stack based scan processes every element exactly once, with each element pushed and popped from the stack at most once across the entire scan, this approach already runs in O(n) time overall, which is optimal since every element must be examined at least once to determine its contribution.

> **Why There Is Only One Real Rule Here**
> 
> Once the stack based extension counting is correctly implemented with proper tie breaking, computing the maximum sum and minimum sum separately, then subtracting, already gives the complete and efficient solution.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (examine every subsegment directly) | O(n squared) | O(1) | Correct but infeasible for large n. |
| Optimized (stack based extreme value contribution) | O(n) | O(n) | The expected answer, computing every element's total contribution directly. |

---

## Key Takeaways

The core idea is that the total imbalance sum splits cleanly into the sum of subsegment maximums minus the sum of subsegment minimums, and each element's total contribution to either sum can be computed directly using a stack based scan that determines how far it extends as the extreme value in both directions.

### Common Mistakes

- Using the same tie breaking rule on both the left and right scans, causing subsegments with duplicate extreme values to be double counted.
- Forgetting to compute the minimum sum separately using reversed comparison directions, rather than reusing the maximum sum logic directly.
- Using a data type too small to hold the total imbalance sum, since it can grow very large for big n with widely varying element values.
- Not correctly handling the boundary cases where no element to the left or right satisfies the stopping condition, requiring a sentinel boundary value.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | Only 1 subsegment exists, with an imbalance of 0, giving a total answer of 0. |
| All elements are identical | Every subsegment has an imbalance of 0, since its maximum and minimum are always the same value. |
| A strictly increasing or strictly decreasing array | Every element's extension distances follow a simple pattern, making manual verification straightforward. |
| An array with many duplicate values | The careful tie breaking between the 2 scans becomes essential to avoid double counting subsegments correctly. |

### Interview Tips

This problem rewards recognizing the classic decomposition of a max minus min sum into 2 separate sums, each solvable using the well known stack based technique for counting how many subsegments an element dominates as an extreme value. Explaining why careful, consistent tie breaking between the left and right scans is essential for correctness with duplicate values demonstrates attention to a commonly overlooked detail.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the sum of maximum plus minimum instead of the difference, think about how the same 2 separate sums would simply need to be added together instead of subtracted.  
>   
> If they say can you extend this to compute the sum over every subsegment of some other range based statistic, think about whether that statistic also decomposes into a per element contribution computable with a similar scan.  
>   
> If they say what if the array were extremely large and needed to be processed in a streaming fashion, think about whether the stack based technique can be adapted to work incrementally as new elements arrive.

### Interview Follow up Questions

- How would this approach change if you needed the sum of maximum plus minimum instead of maximum minus minimum?
- Can you adapt this stack based technique to process the array in a streaming fashion, one element at a time?
- What is the theoretical maximum possible total imbalance sum given the constraints, and what array achieves it?
- How would you extend this approach to compute the sum of some other range statistic across all subsegments?

### Pattern Connections

- Sum of subarray maximums or minimums problems, a classic stack based technique for computing every element's total contribution across all subsegments efficiently.
- Nearest greater or smaller element problems generally, where a monotonic stack efficiently finds boundary positions for every element in a single linear pass.
- Contribution counting problems, where instead of summing over every subsegment directly, the total is computed by summing each individual element's total contribution across all subsegments it participates in.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, using 2 linear stack based scans to compute every element's total contribution.

---

## Final Summary

- Pattern: splitting the problem into the sum of subsegment maximums minus the sum of subsegment minimums, each computed by determining how many subsegments have each element as their extreme value.
- Core Idea: each element's total contribution as a maximum or minimum equals its value multiplied by how far it extends as the extreme value in both directions, computed efficiently using a stack based scan.
- Time: O(n) for the optimized method, O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: careful, consistent tie breaking between the left and right extension scans is essential to avoid double counting subsegments with duplicate extreme values.
- Interview Difficulty: hard, a classic and highly reusable stack based contribution counting technique.
- One line memory trick: sum of max minus sum of min, each found by how far every element extends as the extreme value before a stricter one appears.

---

# Practice in the code editor

## Problem

You are given an array a consisting of n elements. The imbalance value of some subsegment of this array is the difference between the maximum and minimum element of this segment. The imbalance value of the array is the sum of the imbalance values of all subsegments of this array.

For example, the imbalance value of the array [1, 4, 1] is 9, because there are 6 different subsegments of this array:
- [1] (from index 1 to index 1), imbalance value is 0;
- [1, 4] (from index 1 to index 2), imbalance value is 3;
- [1, 4, 1] (from index 1 to index 3), imbalance value is 3;
- [4] (from index 2 to index 2), imbalance value is 0;
- [4, 1] (from index 2 to index 3), imbalance value is 3;
- [1] (from index 3 to index 3), imbalance value is 0.

You have to determine the imbalance value of the array a.

Notes:
- A subsegment is a contiguous part of the array. Subsegments at different positions are counted separately, even if they contain the same values.
- The answer can be as large as about 5 * 10^17, so use a 64 bit integer.

Input format:
The first line contains a single integer n, the size of the array. The second line contains n integers a_1, a_2, ..., a_n separated by spaces.

Output format:
Print a single integer, the imbalance value of a.

## Examples

**Example 1**

```
Input:  n = 3, a = [1,4,1]
Output: 9
```

The subsegments [1], [4] and [1] have imbalance 0. The subsegments [1,4], [4,1] and [1,4,1] each have maximum 4 and minimum 1, so imbalance 3. The total is 3 + 3 + 3 = 9.

## Constraints

- `1 <= n <= 10^6`
- `1 <= a_i <= 10^6`

## Hints

<details><summary>Hint 1</summary>

The total splits into the sum of subsegment maximums minus the sum of subsegment minimums.

</details>

<details><summary>Hint 2</summary>

Each element's contribution equals its value times how far it extends as the extreme value in both directions.

</details>

<details><summary>Hint 3</summary>

Use a monotonic stack scan, with consistent tie breaking, to compute these extension distances efficiently.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n);
    for (auto &x : a) cin >> x;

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
        int n = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
1 4 1
```

Expected output:

```
9
```

