# Balanced Team

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: two-pointers, sorting, greedy · Category: Two Pointers And Prefix Sum

> Find the largest team of programmers whose skill difference stays within 5, using a sort then sliding window approach.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1364c-balanced-team  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1364c-balanced-team

## Problem Statement

Given the skill levels of n programmers, find the largest possible team such that the skill difference between any 2 chosen team members never exceeds 5.

![Finding the largest team where every pair's skill difference stays within a fixed limit is the goal here.](../images/cf-1364c-balanced-team/1786442042944-504174123.png)

*Finding the largest team where every pair's skill difference stays within a fixed limit is the goal here.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum number of programmers that can form a team where every pair's skill difference is at most 5. |
| Input | The number of programmers and their skill levels. |
| Output | The maximum team size achievable. |
| Constraints | The number of programmers can be large enough that checking every possible team directly is far too slow. |
| Requirements | Every pair of chosen team members, not just consecutive ones, must satisfy the skill difference limit. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sort then sliding window, recognizing that once every skill level is sorted, a valid team always corresponds to a single unbroken stretch, since only the stretch's own minimum and maximum ever need checking. |
| Difficulty | Beginner |
| Tags | Two Pointers, Sorting, Greedy |
| Interview Focus | Recognizing that a condition depending on every pair within a group often simplifies enormously once the group is sorted, since only its extreme values ever need to be compared. |

---

## Understand the Problem

Since the skill difference limit only ever depends on the largest and smallest values within a chosen team, sorting every programmer's skill level once means a valid team is always exactly 1 unbroken stretch of this sorted order, because the stretch's own first and last values automatically bound every value in between. This means finding the largest valid team reduces to finding the longest stretch of the sorted list whose first and last values differ by at most 5.

> **A Simple Way to Picture This**
> 
> Picture every programmer lined up by skill level from weakest to strongest, and sliding a flexible window along this line, stretching it wider whenever it still fits within the allowed skill range, and pulling it back in the moment it does not.

---

## Understand with Examples

### Example: skills 1, 2, 10, 12, 15, 17

Sorting these skill levels and sliding a window along them, the stretch covering 10, 12, and 15 spans a difference of exactly 5, a valid team of size 3, matching the best possible team achievable here, since no wider stretch anywhere in the sorted list stays within the allowed skill range.

![Sliding a window across the sorted skill levels, growing while it stays valid and shrinking when it does not, finds the longest valid team directly.](../images/cf-1364c-balanced-team/1786442045714-616605018.png)

*Sliding a window across the sorted skill levels, growing while it stays valid and shrinking when it does not, finds the longest valid team directly.*

### Example: widely scattered skill levels

With skill levels scattered extremely far apart from each other, no 2 of them ever come within the allowed difference of 5, meaning the best possible team size is just 1, a single programmer working alone.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the skill difference limit for a team only ever depends on its largest and smallest members, never on any pairing in between.  
>   
> Observation 2: once every skill level is sorted, a valid team is always exactly 1 unbroken stretch of this sorted order.  
>   
> Observation 3: growing a candidate stretch's right edge outward only ever needs the left edge to move forward too, catching up whenever the stretch grows too wide, since the sorted order guarantees neither edge ever needs to move backward.  
>   
> Observation 4: tracking the largest valid stretch length found while sliding this window across the entire sorted list directly gives the answer.  
>   
> Observation 5: this sliding process visits each programmer's skill level only a small, bounded number of times in total.

![Both edges of the sliding window only ever move forward through the sorted skill levels, never needing to backtrack.](../images/cf-1364c-balanced-team/1786442048662-254441590.png)

*Both edges of the sliding window only ever move forward through the sorted skill levels, never needing to backtrack.*

This turns the problem into 1 sort, followed by a single sliding window pass.

---

## Brute Force Solution

A brute force approach might try every possible pair of positions in the sorted skill levels as a candidate team's boundaries, checking whether the entire stretch between them satisfies the skill difference limit.

### Step by step algorithm

- Sort every programmer's skill level once.
- Consider every possible pair of starting and ending positions within this sorted order.
- For each candidate pair, check whether the skill difference between the stretch's first and last values stays within the allowed limit.
- Track the largest valid stretch length found across every candidate pair.
- Report this largest length as the maximum team size.

![Testing every possible pair of team boundaries directly repeats work that a single sliding window pass would avoid entirely.](../images/cf-1364c-balanced-team/1786442051223-952206831.png)

*Testing every possible pair of team boundaries directly repeats work that a single sliding window pass would avoid entirely.*

**python**

```python
def brute_force(n, skills):
    skills = sorted(skills)
    best = 1

    for left in range(n):
        for right in range(left, n):
            if skills[right] - skills[left] <= 5:
                best = max(best, right - left + 1)

    return best
```

**java**

```java
static int bruteForce(int n, int[] skills) {
    // Test every possible pair of boundaries directly,
    // far too slow once the group grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 1;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<int>& skills) {
    // Test every possible pair of boundaries directly,
    // far too slow once the group grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 1;
}
```

### Why the code is written this way

- Every possible pair of boundaries is checked directly, guaranteeing correctness by exhaustive search.
- Comparing only the first and last values of a candidate stretch matches the fact that sorted order bounds every value in between.
- This approach works correctly, but checking every pair of boundaries becomes far too slow once the group of programmers grows large.

---

## Analyze the Brute Force

Checking every possible pair of boundaries means the total work grows with the square of the number of programmers, which becomes impractical once the group grows large, especially since both edges of the best possible stretch only ever need to move forward through the sorted order, never requiring a fresh comparison against every other possible boundary.

> **Time and Space Complexity**
> 
> Time: O(programmer count squared), from checking every pair of boundaries.  
> Space: O(1) additional space beyond the sorted copy.

This motivates sliding a single window across the sorted skill levels instead of checking every possible pair.

---

## Optimize the Solution

Sort every skill level once, then slide a window across this sorted order, growing its right edge outward 1 step at a time, and moving its left edge forward whenever the window's current spread exceeds the allowed skill difference, tracking the largest valid window size found throughout.

![Sliding a single window across the sorted skill levels, both edges only ever moving forward, replaces checking every possible pair of boundaries.](../images/cf-1364c-balanced-team/1786442053487-854168023.png)

*Sliding a single window across the sorted skill levels, both edges only ever moving forward, replaces checking every possible pair of boundaries.*

- Sort every programmer's skill level from smallest to largest.
- Start both edges of a window at the very beginning of this sorted order.
- Grow the window's right edge outward 1 step at a time.
- Whenever the window's current spread exceeds the allowed skill difference, move its left edge forward until the window becomes valid again.
- Track the largest window size found throughout this entire sliding process, and report it as the final answer.

---

## Optimized Solution

### Dry run for skills 1, 2, 10, 12, 15, 17

Sorting gives 1, 2, 10, 12, 15, 17. Sliding the window, it first grows to cover 1 and 2, a valid spread of 1, then must shrink entirely once 10 is reached, since 10 minus 1 exceeds 5. From there, the window grows again to cover 10, 12, and 15, a valid spread of exactly 5, the largest window found throughout the entire pass, matching the earlier walkthrough exactly.

### Why This Works

Since a valid team's skill difference is entirely determined by its largest and smallest members, and sorting guarantees that any unbroken stretch's first and last values are exactly its minimum and maximum, sliding a window across the sorted order and only ever moving its edges forward correctly explores every possible valid stretch without ever needing to reconsider any position already passed, since once a position falls outside the window's valid range from the left, it can never become valid again as the window continues moving rightward.

### Code walkthrough

**python**

```python
def solve(n, skills):
    skills = sorted(skills)
    left = 0
    best = 1

    for right in range(n):
        while skills[right] - skills[left] > 5:
            left += 1
        best = max(best, right - left + 1)

    return best
```

**java**

```java
static int solve(int n, int[] skills) {
    Arrays.sort(skills);
    int left = 0, best = 1;

    for (int right = 0; right < n; right++) {
        while (skills[right] - skills[left] > 5) {
            left++;
        }
        best = Math.max(best, right - left + 1);
    }
    return best;
}
```

**cpp**

```cpp
int solve(int n, vector<int>& skills) {
    sort(skills.begin(), skills.end());
    int left = 0, best = 1;

    for (int right = 0; right < n; right++) {
        while (skills[right] - skills[left] > 5) {
            left++;
        }
        best = max(best, right - left + 1);
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Since the left edge of the window only ever moves forward, and each position is only ever passed over once across the entire sliding process, this approach already runs in time proportional to the number of programmers, dominated only by the unavoidable cost of the initial sort.

> **Why There Is Only One Real Rule Here**
> 
> Every skill level must be examined at least once to determine the sorted order, so no approach can do better than 1 full sort followed by 1 linear pass.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every pair of boundaries) | O(programmer count squared) | O(1) additional space | Correct but far too slow once the group grows large. |
| Sort then sliding window | O(programmer count times its logarithm) | O(programmer count), for the sorted copy | The expected and correct approach, both window edges moving forward only. |

---

## Key Takeaways

The core idea is that a pairwise condition depending only on a group's extreme values simplifies dramatically once sorted, letting a sliding window with both edges moving forward only replace an otherwise quadratic search over every possible boundary pair.

### Common Mistakes

- Forgetting to sort the skill levels first, without which a valid team is no longer guaranteed to be an unbroken stretch.
- Moving the left edge backward by mistake, breaking the guarantee that both edges only ever move forward.
- Checking the wrong pair of values for the spread, comparing something other than the window's own first and last elements.
- Forgetting to track the best window size seen throughout the entire pass, only checking the final window instead.

### Edge Cases

| Case | Detail |
|---|---|
| Every skill level identical | Correctly results in every programmer forming 1 single valid team together. |
| No pair of skill levels within the allowed difference at all | Correctly results in a maximum team size of 1. |
| Only 1 programmer given | Correctly results in a team size of 1 automatically. |
| Skill levels already sorted in the input | Correctly handled identically, since sorting an already sorted array changes nothing. |

### Interview Tips

This problem rewards recognizing that a condition depending on every pair within a group reduces to comparing only its extreme values once sorted, a common simplification enabling a sliding window approach. Clearly explaining why both window edges only ever need to move forward, never backward, demonstrates a solid grasp of why this technique achieves linear time after the initial sort.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the allowed skill difference could vary per query, think about how the same sorted array could be reused, sliding a fresh window for each different limit.  
>   
> If they say what if you also needed to report the actual team members, not just the count, think about how the window's final left and right edges already identify them directly.  
>   
> If they say can you handle skill levels being added over time, think about whether maintaining the sorted order incrementally would still support an efficient sliding window.

### Interview Follow up Questions

- How would you efficiently answer this question for several different allowed skill differences on the same group?
- How would you also report the actual team members achieving the maximum size, not just the count?
- What would change if programmers could be added to the pool dynamically over time?
- How would you adapt this approach if the team also needed to satisfy a minimum size requirement?

### Pattern Connections

- Sort then sliding window, a foundational pattern whenever a pairwise condition depends only on a group's extreme values.
- 2 pointers moving only forward, a widely applicable technique whenever a monotonic property guarantees no backtracking is ever needed.
- Reducing pairwise conditions to boundary checks, a recurring idea across many array and interval based problems.

> **Complexity Summary**
> 
> The sort then sliding window approach runs in O(programmer count times its logarithm) time, using O(programmer count) space for the sorted copy.

---

## Final Summary

- Pattern: sort then sliding window for a pairwise skill difference constraint.
- Core Idea: once sorted, a valid team is always an unbroken stretch, letting a sliding window find the longest 1 directly.
- Time: O(programmer count times its logarithm), from 1 sort and 1 linear sliding pass.
- Space: O(programmer count), for the sorted copy.
- Most Important Observation: a team's validity depends only on its largest and smallest members, both bounded automatically once sorted.
- Interview Difficulty: beginner, a clean introduction to the sort then sliding window pattern.
- One line memory trick: sort once, then slide a window forward, shrinking from the left whenever the spread grows too wide.

---

# Practice in the code editor

## Problem

You are a coach at your local university. There are n students under your supervision, and the programming skill of the i-th student is a_i.

You have to create a team for a new programming competition. The more students a team has, the more likely it is to win, so you want the team to be as large as possible. However, the team must be balanced: the programming skills of every pair of students in the team must differ by no more than 5.

Report the maximum possible number of students in a balanced team.

Notes:
- A team of one student is always balanced, so the answer is at least 1.
- Students with equal skill differ by 0, so they can always be in the same team.
- Equivalently, you are looking for the largest group of skills that all fit inside some window [v, v + 5].

Input format:
The first line contains an integer n, the number of students. The second line contains n integers a_1, a_2, ..., a_n, the skills of the students.

Output format:
Print a single integer, the maximum possible number of students in a balanced team.

## Examples

**Example 1**

```
Input:  a = [1,10,17,12,15,2]
Output: 3
```

The students with skills 12, 15 and 17 form a team where every difference is at most 5 (the largest is 17 - 12 = 5). No group of 4 students fits inside a window of width 5, so the answer is 3.
**Example 2**

```
Input:  a = [1337,1337,1337,1337,1337,1337,1337,1337,1337,1337]
Output: 10
```

All skills are equal, so all 10 students can be in one team.
**Example 3**

```
Input:  a = [1,1000,10000,10,100,1000000000]
Output: 1
```

Every two skills differ by more than 5, so each team can contain only one student.

## Constraints

- `1 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A team's validity depends only on its largest and smallest members.

</details>

<details><summary>Hint 2</summary>

Once sorted, a valid team is always an unbroken stretch of the sorted order.

</details>

<details><summary>Hint 3</summary>

Slide a window across the sorted array, shrinking from the left whenever the spread exceeds 5.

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
    for (auto &v : a) cin >> v;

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
6
1 10 17 12 15 2
```

Expected output:

```
3
```

