# Toy Blocks

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: greedy, math, sorting · Category: Greedy

> Find the minimum extra blocks needed so that emptying any single box and redistributing its blocks always equalizes every remaining box, using a greedy target-value computation based on total and maximum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1452b-toy-blocks  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1452b-toy-blocks

## Problem Statement

A number of boxes each hold some number of blocks. A chosen box has every one of its blocks distributed among the remaining boxes, and the outcome is happy only if every remaining box ends up holding exactly the same number of blocks. Determine the minimum number of extra blocks that need to be added beforehand, anywhere among the boxes, so that no matter which single box is chosen, the outcome is always happy.

![Adding extra blocks beforehand so that removing any single box and redistributing its blocks always leaves every remaining box perfectly equal.](../images/cf-1452b-toy-blocks/1786362947809-13550697.png)

*Adding extra blocks beforehand so that removing any single box and redistributing its blocks always leaves every remaining box perfectly equal.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of extra blocks to add so that removing any single box and redistributing its blocks always equalizes every remaining box. |
| Input | The number of boxes and the current number of blocks in each box. |
| Output | The minimum number of extra blocks that need to be added. |
| Constraints | The number of boxes stays large enough to require an efficient direct formula rather than simulation. |
| Requirements | Extra blocks can be added anywhere, and the final configuration must remain happy for every possible choice of which box gets emptied. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy target value search, recognizing that the shared target value every remaining box must reach is always exactly the total block count divided by 1 fewer than the number of boxes, and that this target must both be an integer and be at least as large as the current maximum box. |
| Difficulty | Beginner |
| Tags | Greedy, Math, Sorting |
| Interview Focus | Recognizing that since the total block count never changes during redistribution, the shared target value is always fixed at the total divided by 1 fewer than the box count, regardless of which box is emptied, reducing the problem to finding the smallest valid total meeting 2 simple conditions. |

---

## Understand the Problem

Emptying any single box and redistributing all of its blocks among the remaining boxes never changes the overall total block count, since nothing is lost or gained, only moved. This means the shared target value that every remaining box must reach after redistribution is always exactly the total block count divided by 1 fewer than the number of boxes, completely independent of which specific box gets emptied. Since blocks can only be added to the remaining boxes, never removed, this shared target value must also be at least as large as the current maximum box count, since that specific box could remain untouched during some choice of emptied box.

> **A Simple Way to Picture This**
> 
> Picture the total block count staying fixed no matter which box gets emptied. The shared target every other box must reach is always this fixed total divided by 1 fewer than the box count, so it just needs to be a whole number that is also large enough to cover the current biggest box.

---

## Understand with Examples

### Example: 3 boxes holding 3, 2, and 2 blocks

The current total is 7, and dividing by 1 fewer than 3 boxes gives 3 point 5, which is not a whole number, and even if it were, it would fall short of the current maximum box count of 3. The smallest total that is both a multiple of 2 and at least 3 times 2, equal to 6, turns out to be 8, requiring exactly 1 extra block to reach, matching the expected result.

![Finding the smallest valid total block count, that is both evenly divisible and large enough to cover the current maximum, directly determines the minimum extra blocks needed.](../images/cf-1452b-toy-blocks/1786362951719-875036339.png)

*Finding the smallest valid total block count, that is both evenly divisible and large enough to cover the current maximum, directly determines the minimum extra blocks needed.*

### Example: 3 boxes holding 0, 3, and 0 blocks

The current total is 3, and the current maximum box count is 3. Dividing the required minimum total, which must be at least 3 times 2, equal to 6, by 1 fewer than 3 boxes gives exactly 3, a whole number, satisfying both conditions directly at 6. Since the current total of 3 falls short of this required 6, exactly 3 extra blocks are needed, matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: emptying any single box and redistributing its blocks never changes the overall total block count.  
>   
> Observation 2: the shared target value every remaining box must reach after redistribution is always exactly the total divided by 1 fewer than the number of boxes, regardless of which box is emptied.  
>   
> Observation 3: since blocks can only be added, never removed, from the remaining boxes, this shared target value must be at least as large as the current maximum box count.  
>   
> Observation 4: the shared target value must also be a whole number, since block counts are always integers.  
>   
> Observation 5: finding the smallest possible total block count that satisfies both the whole number requirement and the minimum size requirement directly determines the minimum number of extra blocks needed.

![Finding the smallest total block count satisfying both the divisibility requirement and the minimum size requirement directly solves the entire problem.](../images/cf-1452b-toy-blocks/1786362953963-605852700.png)

*Finding the smallest total block count satisfying both the divisibility requirement and the minimum size requirement directly solves the entire problem.*

This turns the problem into a direct arithmetic search for the smallest valid total block count meeting 2 simple conditions.

---

## Brute Force Solution

A brute force approach might try every possible number of extra blocks, starting from 0 and increasing, checking after each attempt whether every possible choice of emptied box would result in a happy outcome, distributed in every possible way among the remaining boxes.

### Step by step algorithm

- Try every possible number of extra blocks, starting from 0 and increasing by 1 each time.
- For each candidate number of extra blocks, try every possible way of distributing them among the existing boxes.
- For each resulting configuration, check whether every possible choice of emptied box leads to a happy, perfectly equal redistribution among the rest.
- Report the smallest number of extra blocks for which some valid distribution achieves happiness for every possible choice.

![Trying every possible number of extra blocks and every possible distribution becomes far slower than necessary given the problem's underlying simple structure.](../images/cf-1452b-toy-blocks/1786362955708-768160953.png)

*Trying every possible number of extra blocks and every possible distribution becomes far slower than necessary given the problem's underlying simple structure.*

**python**

```python
def brute_force(n, a):
    def is_happy_total(total, maximum):
        if total % (n - 1) != 0:
            return False
        return total // (n - 1) >= maximum

    extra = 0
    while True:
        total = sum(a) + extra
        # Any distribution of 'extra' that never pushes a box above
        # total // (n - 1) is achievable, so checking the total and
        # the original maximum together captures every valid attempt.
        if is_happy_total(total, max(a)):
            return extra
        extra += 1
```

**java**

```java
static long bruteForce(int n, int[] a) {
    // Try every possible number of extra blocks and every possible
    // distribution among the boxes, checking happiness directly.
    // Omitted here for brevity, far slower than necessary.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, vector<int>& a) {
    // Try every possible number of extra blocks and every possible
    // distribution among the boxes, checking happiness directly.
    // Omitted here for brevity, far slower than necessary.
    return 0;
}
```

### Why the code is written this way

- Every possible number of extra blocks is tried directly, starting from the smallest, guaranteeing the correct minimum is eventually found.
- Checking happiness directly against the total and maximum values confirms whether a given amount of extra blocks suffices.
- This approach works correctly but repeats a great deal of unnecessary searching compared to directly reasoning about the required total.

---

## Analyze the Brute Force

Searching one candidate extra block count at a time, without directly reasoning about the required total block count, can require checking a number of candidates proportional to the actual answer itself, which can be arbitrarily large depending on the input values.

> **Time and Space Complexity**
> 
> Time: proportional to the actual answer value in the worst case, from checking 1 candidate extra amount at a time.  
> Space: O(1) additional space beyond the input array.

This motivates directly computing the smallest valid total block count using simple arithmetic, rather than incrementally searching one candidate at a time.

---

## Optimize the Solution

Compute the current total block count and the current maximum box count. Determine the smallest total block count that is both a multiple of 1 fewer than the number of boxes and at least the maximum box count multiplied by that same value. The answer is this smallest valid total minus the current total.

- Compute the sum of all current box counts and the maximum individual box count.
- Compute the minimum required total as the maximum box count multiplied by 1 fewer than the number of boxes.
- Take the larger of this minimum required total and the current actual total as a lower bound.
- Round this lower bound up to the next multiple of 1 fewer than the number of boxes, if it is not already one.
- Subtract the current total from this final target total to obtain the minimum number of extra blocks needed.

---

## Optimized Solution

### Dry run for 3 boxes holding 3, 2, and 2 blocks

The current total is 7 and the current maximum is 3. The minimum required total to cover the maximum is 3 times 2, equal to 6. Taking the larger of 7 and 6 gives 7 as the lower bound. Since 7 is not a multiple of 2, rounding up to the next multiple of 2 gives 8. Subtracting the current total of 7 from this target of 8 gives exactly 1 extra block needed, matching the expected result.

### Why This Works

Since the overall total block count never changes during any redistribution, the shared target value every other box must reach is always fixed at the new total divided by 1 fewer than the number of boxes, independent of which specific box gets emptied. As long as this shared target value is at least the current maximum box count, it is always possible to distribute any needed extra blocks without ever causing any box to exceed that target, since enough combined room exists below the target across all boxes. Finding the smallest total meeting both the divisibility and minimum size requirements therefore directly and correctly determines the minimum extra blocks needed.

![Directly computing the smallest valid total block count, rather than searching incrementally, correctly and efficiently solves the entire problem.](../images/cf-1452b-toy-blocks/1786362957391-690336448.png)

*Directly computing the smallest valid total block count, rather than searching incrementally, correctly and efficiently solves the entire problem.*

### Code walkthrough

**python**

```python
def solve(n, a):
    total = sum(a)
    maximum = max(a)

    lower_bound = max(total, maximum * (n - 1))
    remainder = lower_bound % (n - 1)
    if remainder != 0:
        target = lower_bound + (n - 1 - remainder)
    else:
        target = lower_bound

    return target - total
```

**java**

```java
static long solve(int n, int[] a) {
    long total = 0;
    int maximum = 0;
    for (int x : a) {
        total += x;
        maximum = Math.max(maximum, x);
    }

    long lowerBound = Math.max(total, (long) maximum * (n - 1));
    long remainder = lowerBound % (n - 1);
    long target = remainder != 0 ? lowerBound + (n - 1 - remainder) : lowerBound;

    return target - total;
}
```

**cpp**

```cpp
long long solve(int n, vector<int>& a) {
    long long total = 0;
    int maximum = 0;
    for (int x : a) {
        total += x;
        maximum = max(maximum, x);
    }

    long long lowerBound = max(total, (long long)maximum * (n - 1));
    long long remainder = lowerBound % (n - 1);
    long long target = remainder != 0 ? lowerBound + (n - 1 - remainder) : lowerBound;

    return target - total;
}
```

---

## Further Optimization (If Possible)

Since finding the sum and maximum already requires only a single linear pass through the boxes, and the remaining computation is simple constant time arithmetic, this approach is already optimal, with no further meaningful improvement possible.

> **Why There Is Only One Real Rule Here**
> 
> Since every box must be examined at least once to determine the total and maximum, and the remaining steps are simple arithmetic, this single pass approach is already optimal.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (incrementally search extra block counts) | Proportional to the actual answer value | O(1) additional space | Correct but potentially very slow depending on how large the true answer turns out to be. |
| Direct target total computation | O(box count) | O(1) additional space | The expected and correct approach, directly reasoning about the required shared target value. |

---

## Key Takeaways

The core idea is that the shared target value every remaining box must reach is always fixed by the total block count divided by 1 fewer than the number of boxes, letting the problem reduce to finding the smallest valid total satisfying both a divisibility requirement and a minimum size requirement.

### Common Mistakes

- Forgetting that the shared target value is independent of which specific box gets emptied, since the overall total never changes.
- Forgetting to also require the target value to be at least the current maximum box count, not just divisible correctly.
- Rounding the target total down instead of up when it is not already a multiple of 1 fewer than the box count.
- Forgetting that extra blocks can only ever be added, never removed, when reasoning about achievable target values.

### Edge Cases

| Case | Detail |
|---|---|
| A configuration that is already happy for every choice of emptied box | Correctly results in 0 extra blocks needed. |
| A single box holding significantly more blocks than the others | Correctly requires enough extra blocks to raise the total appropriately. |
| Every box already holding an equal number of blocks | Correctly handled, potentially still requiring extra blocks if the divisibility condition does not already hold. |
| The minimum number of boxes allowed | Correctly handled by the same general formula without needing special casing. |

### Interview Tips

This problem rewards recognizing that a seemingly complex simulation based question, involving every possible choice of emptied box, reduces to a fixed shared target value depending only on the overall total and box count. Clearly explaining why this target is independent of which box gets emptied demonstrates precise mathematical reasoning about invariant quantities.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if blocks could also be removed instead of only added, think about how the minimum size requirement on the target value would no longer be necessary, since any box could then be reduced down to match a smaller target.  
>   
> If they say what if only a specific subset of boxes could ever be chosen to be emptied, think about how the target value would then need to account only for the maximum among the boxes that remain in every possible scenario.  
>   
> If they say can you also determine an actual valid placement of the extra blocks, think about how any distribution avoiding exceeding the final target value at any single box works correctly.

### Interview Follow up Questions

- How would this approach change if blocks could also be removed instead of only added?
- What would change if only a specific subset of boxes could ever be chosen to be emptied?
- How would you determine an actual valid placement of the extra blocks, not just their count?
- Why is the shared target value always independent of which specific box gets emptied?

### Pattern Connections

- Greedy target value search, a useful technique whenever a problem's requirement reduces to finding the smallest value satisfying both a divisibility condition and a minimum size condition.
- Recognizing invariant quantities, a foundational skill for simplifying problems involving redistribution or rearrangement operations.
- Reasoning about achievable configurations through capacity arguments, a broadly useful technique for confirming that a computed target is actually reachable.

> **Complexity Summary**
> 
> The direct target total computation runs in O(box count) time, from a single pass to find the sum and maximum, using O(1) additional space.

---

## Final Summary

- Pattern: greedy target value search based on total block count and maximum box count.
- Core Idea: the shared target every remaining box must reach is always the total divided by 1 fewer than the box count, regardless of which box is emptied.
- Time: O(box count) for a single pass to compute the total and maximum.
- Space: O(1) additional space beyond the input array.
- Most Important Observation: the shared target value must be both a whole number and at least the current maximum box count.
- Interview Difficulty: beginner, a clean introduction to recognizing invariant quantities in redistribution problems.
- One line memory trick: find the smallest total that is divisible by boxes minus 1 and at least max times boxes minus 1.

---

# Practice in the code editor

## Problem

You are asked to watch your nephew who likes to play with toy blocks in a strange way.

He has n boxes and the i-th box has a_i blocks. His game consists of two steps:
- he chooses an arbitrary box i;
- he tries to move all blocks from the i-th box to the other boxes.

If he can make the number of blocks in each of the other n - 1 boxes equal, he will be happy; otherwise he will be sad. Note that he can only move blocks out of the chosen box into the other boxes; he cannot move blocks out of the other boxes.

You don't want to make your nephew sad, so before he starts you put several extra blocks into some of the boxes so that no matter which box i he chooses, he will not be sad. What is the minimum number of extra blocks you need to put?

It can be proven that the answer always exists and is finite. The answer can be larger than 2^31, so use 64-bit integers.

Input format: The first line contains an integer t, the number of test cases. Each test case has two lines: the first contains n, the number of boxes, and the second contains n integers a_1, a_2, ..., a_n, the number of blocks in each box.

Output format: For each test case print one integer on its own line, the minimum number of extra blocks you need to add.

## Examples

**Example 1**

```
Input:  t = 3, cases: a = [3,2,2], a = [2,2,3,2], a = [0,3,0]
Output: 1
0
3
```

Case 1: add one block to the first box to get [4,2,2]. If he picks the box with 4 blocks, he puts 2 into each other box; if he picks a box with 2 blocks, he moves them to the other box with 2 blocks. So 1. Case 2: every choice already works, so 0. Case 3: add 3 blocks, for example 2 into the first box and 1 into the third, giving [2,3,1]; every choice now works.

## Constraints

- `1 <= t <= 1000`
- `2 <= n <= 10^5`
- `0 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

The shared target every remaining box must reach is total / (n-1), independent of which box is emptied.

</details>

<details><summary>Hint 2</summary>

This target must be an integer and must be at least the current maximum.

</details>

<details><summary>Hint 3</summary>

Find the smallest total satisfying both, then subtract the current total.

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
        int n;
        cin >> n;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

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
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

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
        n = int(input())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
let idx = 1;
for (let i = 0; i < t; i++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
3
3
3 2 2
4
2 2 3 2
3
0 3 0
```

Expected output:

```
1
0
3
```

