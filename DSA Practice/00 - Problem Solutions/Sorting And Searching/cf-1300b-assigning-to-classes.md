# Assigning to Classes

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: sorting, greedy, median · Category: Sorting And Searching

> Split 2n students into 2 odd sized classes to minimize the absolute difference between their median skill values, by sorting once and reading off the 2 middle values.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1300b-assigning-to-classes  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1300b-assigning-to-classes

## Problem Statement

There are twice as many students as some given count, each with a skill value. Split every student into 2 classes so that each class ends up with an odd number of students, with every student assigned to exactly 1 class. A class's overall skill value is defined as the median of its students' individual skill values. Find the minimum possible absolute difference between the 2 classes' skill values, over every valid way of splitting the students.

![Splitting students into 2 odd sized classes so their median skill values land as close together as possible is the goal.](../images/cf-1300b-assigning-to-classes/1786391992275-445705469.png)

*Splitting students into 2 odd sized classes so their median skill values land as close together as possible is the goal.*

| Field | Detail |
|---|---|
| Problem Summary | Split 2n students into 2 odd sized classes to minimize the absolute difference between their median skill values. |
| Input | The value n, followed by the 2n students' skill values. |
| Output | The minimum possible absolute difference between the 2 classes' medians. |
| Constraints | The number of students stays large enough that checking every possible split directly is far too slow. |
| Requirements | Both classes must end up with an odd number of students, and every student must be assigned to exactly 1 class. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sort then read the middle, recognizing that sorting all the students once reveals exactly which 2 values can ever become the 2 classes' medians, without needing to search through the many possible ways of splitting them. |
| Difficulty | Beginner |
| Tags | Sorting, Greedy, Median |
| Interview Focus | Recognizing that a median is fundamentally a positional, sorted order concept, so questions about achievable medians are usually best answered by sorting first and reasoning about positions rather than by searching over subsets directly. |

---

## Understand the Problem

Since a class's median is just its middle value once its own students are sorted, and every class must have an odd size, a class's median is always some specific student's skill value from the full sorted list of everyone. The question becomes which 2 students, 1 for each class, can serve as those medians, and how close together those 2 chosen students can be made in value.

> **A Simple Way to Picture This**
> 
> Picture lining up every student from lowest to highest skill, and realizing the 2 best possible class medians are always found sitting right next to each other, exactly in the middle of that line.

---

## Understand with Examples

### Example: skills 1, 1

With only 2 students, both skill value 1, each class must contain exactly 1 of them, giving both classes a median of 1, and an absolute difference of 0, the best possible outcome.

![Sorting the students and reading off the 2 middle values directly gives the minimum possible difference between the 2 classes' medians.](../images/cf-1300b-assigning-to-classes/1786391995420-583422690.png)

*Sorting the students and reading off the 2 middle values directly gives the minimum possible difference between the 2 classes' medians.*

### Example: skills 6, 4, 2, 5, 1, 3

Sorting these 6 students gives 1, 2, 3, 4, 5, 6. The 2 middle values are 3 and 4, so building 1 class from the 3 lowest values with median 3, and the other class from the 3 highest values with median 4, achieves a difference of exactly 1, matching this problem's known best outcome for this input.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: once every student is sorted by skill, a class's median must always be 1 specific student's value from that sorted order.  
>   
> Observation 2: the 2 medians, 1 per class, therefore correspond to 2 positions in the sorted order, and the goal is to make the values at those 2 positions as close together as possible.  
>   
> Observation 3: the 2 values sitting immediately in the middle of the full sorted order are always the closest possible pair of values overall, since nothing in a sorted list is ever closer together than 2 adjacent middle entries.  
>   
> Observation 4: it is always possible to actually build 2 valid odd sized classes achieving exactly this pair as their medians, by filling 1 class entirely from the lower half and the other entirely from the upper half.  
>   
> Observation 5: this means the answer is always simply the difference between these 2 middle sorted values, with no further search required.

![The 2 values sitting immediately in the middle of the full sorted order are always the closest achievable pair of class medians.](../images/cf-1300b-assigning-to-classes/1786391997702-460291032.png)

*The 2 values sitting immediately in the middle of the full sorted order are always the closest achievable pair of class medians.*

This turns the problem into 1 sort, followed by a single subtraction.

---

## Brute Force Solution

A brute force approach might try every possible way of splitting the students into 2 groups of odd size, recomputing each group's median directly, and keeping track of the smallest difference found.

### Step by step algorithm

- Consider every possible odd size for the first class, and every possible choice of which students belong to it.
- For each such choice, sort that class's students and its complementary class's students separately to find both medians.
- Compute the absolute difference between these 2 medians.
- Keep track of the smallest difference found across every possible choice.
- Report that smallest difference once every choice has been considered.

![Testing every possible way of splitting the students into 2 groups repeats work that reading the sorted middle values directly would avoid entirely.](../images/cf-1300b-assigning-to-classes/1786392000070-127984845.png)

*Testing every possible way of splitting the students into 2 groups repeats work that reading the sorted middle values directly would avoid entirely.*

**python**

```python
def brute_force(a):
    from itertools import combinations

    n2 = len(a)
    idx = list(range(n2))
    best = None

    for size1 in range(1, n2, 2):
        for combo in combinations(idx, size1):
            set1 = set(combo)
            class1 = sorted(a[i] for i in combo)
            class2 = sorted(a[i] for i in idx if i not in set1)
            if len(class2) % 2 == 0:
                continue
            med1 = class1[len(class1) // 2]
            med2 = class2[len(class2) // 2]
            diff = abs(med1 - med2)
            if best is None or diff < best:
                best = diff

    return best
```

**java**

```java
static int bruteForce(int[] a) {
    // Try every possible odd sized split of the students,
    // recomputing both medians directly each time.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a) {
    // Try every possible odd sized split of the students,
    // recomputing both medians directly each time.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible split is considered directly, guaranteeing correctness by exhaustive search.
- Recomputing each class's median by sorting matches the problem's own definition exactly.
- This approach works correctly on tiny inputs, but the number of possible splits grows explosively as the student count grows.

---

## Analyze the Brute Force

Considering every possible way to split the students into 2 odd sized groups means the total number of splits grows exponentially with the student count, which becomes utterly impractical well before the given limits are reached, especially since the best possible split turns out to be identifiable directly from the sorted order alone.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of the number of students, times the cost of sorting each split).  
> Space: O(number of students), for tracking a split.

This motivates recognizing that only the 2 values immediately in the middle of the full sorted order ever need to be considered.

---

## Optimize the Solution

Sort every student's skill value once, then directly read off the 2 values sitting immediately in the middle of this sorted order, and report their absolute difference as the final answer.

![Sorting once and reading the 2 middle values directly replaces searching over every possible way of splitting the students.](../images/cf-1300b-assigning-to-classes/1786392001977-28575583.png)

*Sorting once and reading the 2 middle values directly replaces searching over every possible way of splitting the students.*

- Sort every student's skill value from lowest to highest.
- Locate the 2 positions immediately in the middle of this sorted list.
- Read the values at these 2 positions.
- Compute the absolute difference between these 2 values.
- Report this difference as the final answer.

---

## Optimized Solution

### Dry run for skills 6, 4, 2, 5, 1, 3

Sorting gives 1, 2, 3, 4, 5, 6. With 6 students total, the 2 middle positions hold the values 3 and 4, giving an absolute difference of 1, matching the earlier walkthrough exactly.

### Why This Works

Since a class's median must always correspond to some specific student's value from the fully sorted order, and the 2 values sitting immediately next to each other in the middle of that order are always the closest possible pair of values overall, no other choice of 2 median positions could ever produce a smaller difference, and building 1 class entirely from the lower half of the sorted order with the lower middle value as its own median, together with the other class entirely from the upper half with the upper middle value as its median, always produces a valid pair of odd sized classes achieving exactly this best possible difference.

### Code walkthrough

**python**

```python
def solve(a):
    a = sorted(a)
    n = len(a) // 2
    return a[n] - a[n - 1]
```

**java**

```java
static int solve(int[] a) {
    Arrays.sort(a);
    int n = a.length / 2;
    return a[n] - a[n - 1];
}
```

**cpp**

```cpp
int solve(vector<int> a) {
    sort(a.begin(), a.end());
    int n = a.size() / 2;
    return a[n] - a[n - 1];
}
```

---

## Further Optimization (If Possible)

Since the answer only ever depends on 2 specific values from the sorted order, and sorting itself is already the fastest general way to expose those positions, this approach is already close to optimal, dominated only by the unavoidable cost of the sort.

> **Why There Is Only One Real Rule Here**
> 
> Every student's skill value must be examined at least once to determine the sorted order, so no approach can do better than 1 full sort.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every possible split) | O(2 to the power of the number of students, times sorting cost) | O(number of students) | Correct only on tiny inputs, hopelessly slow otherwise. |
| Sort once, read the middle | O(number of students times its logarithm) | O(number of students), for the sorted copy | The expected and correct approach, exploiting the sorted order directly. |

---

## Key Takeaways

The core idea is that a median is fundamentally a positional concept once a collection is sorted, so questions about achievable medians across a split are usually answered by sorting once and reasoning about specific positions rather than by searching over every possible split.

### Common Mistakes

- Attempting to search over possible splits directly instead of recognizing the fixed pair of middle sorted values.
- Using the wrong pair of positions, off by 1, when locating the 2 middle values in the sorted order.
- Forgetting that both classes must have odd size, though this constraint turns out not to affect which 2 values are optimal.
- Recomputing a full sort for each class separately instead of sorting the combined list just once.

### Edge Cases

| Case | Detail |
|---|---|
| Only 2 students total | Correctly results in a single valid split, with the difference equal to the 2 students' own values. |
| Every student sharing the same skill value | Correctly results in a difference of 0, since the 2 middle sorted values are then identical. |
| A single extreme outlier among otherwise close values | Correctly handled, since the outlier alone cannot affect the 2 middle sorted positions. |
| Very large skill values | Correctly handled, since only a direct subtraction is needed once sorted. |

### Interview Tips

This problem rewards recognizing that a median, once a group is sorted, always points to a specific position, and that reasoning about 2 medians across a split reduces to reasoning about 2 positions in 1 combined sorted order. Clearly explaining why the 2 adjacent middle values are always the closest achievable pair demonstrates a strong intuitive grasp of how sorted order constrains achievable positional values.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the classes needed to be split into more than 2 groups, think about how the same positional reasoning would need to consider more than just 2 middle values.  
>   
> If they say what if each class needed a fixed given size rather than any odd size, think about whether the same 2 middle values would still always be achievable under that extra constraint.  
>   
> If they say what if you needed to maximize the difference instead of minimizing it, think about how the extreme ends of the sorted order, rather than its middle, would then become relevant instead.

### Interview Follow up Questions

- How would this approach change if the students needed to be split into 3 or more classes instead of 2?
- How would you prove that the 2 adjacent middle sorted values are always achievable as actual class medians?
- What would change if each class needed a fixed given odd size, rather than any odd size being allowed?
- How would you adapt this approach to maximize, rather than minimize, the difference between the 2 medians?

### Pattern Connections

- Sort then reason about positions, a foundational pattern whenever a problem's answer depends on median or order statistic values.
- Median as a positional concept, a recurring idea across many problems involving splitting or balancing a collection.
- Greedy construction from a sorted order, a widely applicable technique once the optimal positions are known.

> **Complexity Summary**
> 
> The sort once, read the middle approach runs in O(number of students times its logarithm) time, using O(number of students) space for the sorted list.

---

## Final Summary

- Pattern: sort then reason about positions for median based splitting.
- Core Idea: the 2 values immediately in the middle of the full sorted order are always the closest achievable pair of class medians.
- Time: O(number of students times its logarithm), from 1 sort.
- Space: O(number of students), for the sorted list.
- Most Important Observation: a class's median always corresponds to a specific position in the fully sorted order of everyone.
- Interview Difficulty: beginner, a clean introduction to reasoning about medians through sorted positions.
- One line memory trick: sort once, then subtract the 2 middle values.

---

# Practice in the code editor

## Problem

The median of an array [a_1, a_2, ..., a_{2k+1}] with an odd number of elements is defined as follows: let [b_1, b_2, ..., b_{2k+1}] be the elements in sorted order; then the median is b_{k+1}.

There are 2n students, and the i-th student has skill level a_i. Skill levels are not necessarily distinct.

The skill level of a class is the median of the skill levels of its students. You must assign every student to exactly one of 2 classes so that each class has an odd number of students. The two classes may have equal or different sizes.

Among all such partitions, choose one where the absolute difference between the skill levels of the two classes is as small as possible, and print that minimum difference.

This version has a single test case per input.

Input format: the first line contains an integer n. The second line contains 2n integers a_1, a_2, ..., a_{2n}, the skill levels of the students.

Output format: print a single integer, the minimum possible absolute difference between the skill levels of the two classes.

## Examples

**Example 1**

```
Input:  n = 3, a = [6,4,2,5,1,3]
Output: 1
```

Put students with skills {1, 3, 5} in one class (median 3) and {2, 4, 6} in the other (median 4). The difference is 1. It cannot be 0 because all skills are distinct and the two medians are different students.
**Example 2**

```
Input:  n = 1, a = [1,1]
Output: 0
```

Each class gets one student with skill 1, so both medians are 1 and the difference is 0.
**Example 3**

```
Input:  n = 5, a = [3,4,13,13,20,2,5,8,16,17]
Output: 5
```

In sorted order the skills are 2 3 4 5 8 13 13 16 17 20. The medians can be the 5th and 6th values, 8 and 13, giving a difference of 5, for example with classes {2, 3, 8, 16, 17} and {4, 5, 13, 13, 20}.

## Constraints

- `1 <= n <= 10^5`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A class's median always corresponds to a specific position in the full sorted order of every student.

</details>

<details><summary>Hint 2</summary>

The 2 values immediately in the middle of the sorted order are always the closest achievable pair.

</details>

<details><summary>Hint 3</summary>

Sort once, then subtract these 2 middle values directly.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> a(2 * n);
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
        long[] a = new long[2 * n];
        for (int i = 0; i < 2 * n; i++) a[i] = sc.nextLong();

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
6 4 2 5 1 3
```

Expected output:

```
1
```

