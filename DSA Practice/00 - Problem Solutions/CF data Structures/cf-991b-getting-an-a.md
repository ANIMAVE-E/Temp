# Getting an A

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, sorting, arrays · Category: CF data Structures

> Finding the minimum number of grades to upgrade to 5 so a rounded average reaches 5, using a greedy sorted approach.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-991b-getting-an-a  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-991b-getting-an-a

## 1. Problem Statement

Vasya has n grades for his lab works, each between 2 and 5. His final course grade is the simple average of all these grades, rounded to the nearest integer, with ties rounded in his favor, so 4.5 rounds up to 5. Vasya can choose to redo some of his lab works, and any lab work he redoes automatically becomes a 5. He wants to redo as few lab works as possible so that his final rounded average becomes exactly 5.

![Redoing a grade turns it into a 5, and we want the fewest redos so the rounded average reaches 5.](../images/cf-991b-getting-an-a/1786228764154-469801603.png)

*Redoing a grade turns it into a 5, and we want the fewest redos so the rounded average reaches 5.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of grades to change to 5 so that the average, rounded in the student's favor, becomes exactly 5. |
| Input | An integer n, then a line with n integers, each between 2 and 5, the current grades. |
| Output | The minimum number of grades that need to be redone. |
| Constraints | n is between 1 and 100. |
| Requirements | Rounding favors the student, so an average of exactly 4.5 already counts as a final grade of 5. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy selection using sorted order. |
| Difficulty | Beginner |
| Tags | Greedy, Sorting, Arrays |
| Interview Focus | Recognizing that redoing the currently smallest grade always gives the largest possible boost to the running sum, making a greedy sorted approach optimal. |

---

## 3. Understand the Problem

Since every redo turns a grade into a 5, the improvement gained from redoing a grade equals 5 minus that grade's current value. A smaller grade always offers a bigger improvement than a larger one, since 5 minus a smaller number is bigger. This means the best strategy is always to redo whichever grade is currently smallest, since that gives the largest possible boost to the total sum for each redo used. Sorting the grades once, then repeatedly upgrading from the smallest end, greedily maximizes progress toward the required average with the fewest possible redos.

> **A Simple Way to Picture This**
> 
> Picture lining up every grade from worst to best. Each time you redo a grade, you are essentially swapping out the current worst one for a 5, giving the biggest possible jump in the total. Repeating this from the worst grade onward gets you to the required average using the fewest possible swaps.

---

## 4. Understand with Examples

### Example: grades 4, 4, 4

The average starts at 4, which rounds down, not up. Redoing the first 4 gives grades of 5, 4, 4, with a new average of about 4.33, still rounding down. Redoing a second 4 gives 5, 5, 4, with an average of about 4.67, which rounds up to 5. Only 2 redos were needed, matching the expected output.

![Redoing the smallest grades one at a time steadily raises the average until it finally rounds up to 5.](../images/cf-991b-getting-an-a/1786228772276-256942540.png)

*Redoing the smallest grades one at a time steadily raises the average until it finally rounds up to 5.*

### Example: grades 5, 3, 3, 5

The average starts at 4, rounding down. Redoing one of the 3s gives grades of 5, 5, 3, 5, with an average of 4.5, which rounds up to 5 in the student's favor. Only 1 redo was needed, matching the expected output.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Redoing a grade always improves the sum by exactly 5 minus that grade's current value, so smaller grades offer bigger improvements.  
>   
> Observation 2: Since we want the fewest redos, always picking the currently smallest grade to redo next maximizes progress per redo, making this a natural greedy strategy.  
>   
> Observation 3: Sorting the grades once lets us process them from smallest to largest directly, without needing to search for the smallest remaining grade repeatedly.  
>   
> Observation 4: To avoid floating point rounding issues, the condition average is at least 4.5 can be checked directly using whole numbers, by comparing twice the sum against nine times the count of grades.

![Always redoing the currently smallest grade gives the biggest possible boost per redo, which is optimal for minimizing the total number of redos.](../images/cf-991b-getting-an-a/1786228778696-821092190.png)

*Always redoing the currently smallest grade gives the biggest possible boost per redo, which is optimal for minimizing the total number of redos.*

This means the whole problem reduces to sorting once, then greedily upgrading from the smallest grade until the average condition is met.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible subset of grades to redo, starting from the smallest subset sizes, and check whether the resulting average rounds up to 5 for each one.

### Step by step algorithm

- Try every possible number of redos, starting from zero.
- For each count, try every possible combination of that many grades to redo.
- Compute the resulting average for each combination and check whether it rounds up to 5.
- Stop and report the current count as soon as any valid combination is found.

![Trying every possible combination of grades to redo grows quickly and is unnecessary compared to a direct greedy approach.](../images/cf-991b-getting-an-a/1786228797413-198842418.png)

*Trying every possible combination of grades to redo grows quickly and is unnecessary compared to a direct greedy approach.*

**python**

```python
import itertools


def rounds_to_five(total, n):
    # average rounds to 5 exactly when it is at least 4.5,
    # checked without floating point using 2 * total >= 9 * n
    return 2 * total >= 9 * n


def solve_small(n, grades):
    for redo_count in range(n + 1):
        for combo in itertools.combinations(range(n), redo_count):
            new_grades = grades[:]
            for i in combo:
                new_grades[i] = 5
            if rounds_to_five(sum(new_grades), n):
                return redo_count
    return n


def main():
    n = int(input())
    grades = list(map(int, input().split()))
    print(solve_small(n, grades))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible subset of grades to redo is only shown
// conceptually here, since it does not scale well as n grows.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every possible subset of grades
        // to redo, checking if the resulting average rounds to 5.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every possible subset of grades to redo is only shown
// conceptually here, since it does not scale well as n grows.
int main() {
    // A real brute force would try every possible subset of grades
    // to redo, checking if the resulting average rounds to 5.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every combination directly matches the problem's definition, making correctness easy to verify on small inputs.
- This checks many combinations that could never be optimal, since redoing anything other than the smallest grades first is always wasteful.
- While technically bounded since n is small here, this approach does far more work than the direct greedy method actually requires.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks combinations in increasing size order and stops at the first valid one found.

> **Time and Space Complexity**
> 
> Time: O(2 to the power n times n), since combinations of every possible size are checked in the worst case.  
> Space: O(n), for storing each candidate combination.

Even though n is small here, this approach does unnecessary work by considering combinations that are never optimal, when a direct greedy method already guarantees the best answer.

---

## 8. Optimize the Solution

Instead of checking combinations, we sort the grades once and repeatedly redo the currently smallest grade, checking after each redo whether the average now rounds up to 5.

- Sort the grades in ascending order.
- Compute the total sum of all grades.
- While the average, checked using whole number arithmetic, does not yet round up to 5, redo the current smallest grade, updating the running sum and count.
- Report the number of redos performed once the condition is satisfied.

---

## 9. Optimized Solution

### Dry run for grades 4, 4, 4

Sorting gives 4, 4, 4 already in order, with a total sum of 12. Checking whether twice the sum, 24, is at least nine times the count, 27, fails, so we redo the first 4, updating the sum to 13. Checking again, 26 is still less than 27, so we redo the next 4, updating the sum to 14. Now 28 is at least 27, so we stop, having used 2 redos, matching the expected output.

### Why This Works

Since redoing the smallest grade always provides the largest possible improvement to the sum for a single redo, and we specifically want the fewest redos needed, always choosing the smallest remaining grade at each step is guaranteed to reach the required average using the minimum number of redos possible.

![Sorting once and greedily redoing the smallest grade first reaches the required average using the fewest possible redos.](../images/cf-991b-getting-an-a/1786228808772-871754221.png)

*Sorting once and greedily redoing the smallest grade first reaches the required average using the fewest possible redos.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    grades = sorted(map(int, input().split()))

    total = sum(grades)
    count = 0
    i = 0

    while 2 * total < 9 * n:
        total += 5 - grades[i]
        i += 1
        count += 1

    print(count)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] grades = new int[n];
        for (int i = 0; i < n; i++) grades[i] = sc.nextInt();
        Arrays.sort(grades);

        long total = 0;
        for (int g : grades) total += g;

        int count = 0;
        int i = 0;
        while (2 * total < 9L * n) {
            total += 5 - grades[i];
            i++;
            count++;
        }

        System.out.println(count);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> grades(n);
    for (auto& g : grades) cin >> g;
    sort(grades.begin(), grades.end());

    long long total = 0;
    for (int g : grades) total += g;

    int count = 0;
    int i = 0;
    while (2 * total < 9LL * n) {
        total += 5 - grades[i];
        i++;
        count++;
    }

    cout << count << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already sorts the grades once and processes each one at most a single time while checking the rounding condition, which is already close to the minimum work needed, since every grade may need to be examined at least once. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every grade needs to be considered at least once to know its value, and the optimized method already achieves this with a single sort followed by a single pass through the sorted grades.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every combination of redos) | O(2 to the power n times n) | O(n) | Unnecessarily slow, checks many combinations that could never be optimal. |
| Optimized (sort and greedily redo the smallest grade) | O(n log n) | O(1) extra beyond the sort | The expected answer, using sorting and a single greedy pass. |

---

## 12. Key Takeaways

The core idea is recognizing that redoing the smallest grade always gives the largest possible improvement, making a sorted, greedy approach both simple and provably optimal.

### Common Mistakes

- Using floating point arithmetic to check the rounding condition, which can introduce subtle precision errors near the exact threshold of 4.5.
- Forgetting that ties round in the student's favor, meaning an average of exactly 4.5 should already count as reaching a final grade of 5.
- Redoing grades in the original order instead of sorted order, which could waste redos on grades that were not actually the smallest.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All grades already 5 | No redos are needed at all, since the average is already exactly 5. |
| Average exactly at the 4.5 threshold already | No redos are needed, since ties round in the student's favor. |
| Every grade is the lowest possible, 2 | The maximum possible number of redos may be needed to reach the required average. |
| n equals 1 | A single grade either already rounds to 5 or needs exactly one redo to become a 5 outright. |

### Interview Tips

This problem is a clean test of recognizing a greedy exchange argument, that always improving the currently worst element gives the fastest path to a target average. Explaining why using whole number arithmetic avoids floating point pitfalls near the exact rounding threshold shows careful attention to correctness.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid trying every combination, think about which single grade, if redone, would improve the average the most at any given moment.  
> If they say why is sorting helpful here, think about how it lets you always access the current smallest grade without searching for it repeatedly.  
> If they say how do you avoid floating point issues, think about comparing whole number multiples instead of computing a decimal average directly.

### Interview Follow up Questions

- How would the solution change if redoing a grade could result in any value from 2 to 5, chosen by the student, rather than always becoming a 5?
- How would you handle a rounding rule that did not favor the student, rounding exactly 4.5 down instead of up?
- Can you prove formally why always redoing the smallest grade is optimal, using an exchange argument?

### Pattern Connections

- Any problem where improving the smallest or worst element first is provably optimal for reaching a target sum or average with minimum operations.
- Greedy algorithms in general, where sorting first enables a simple, provably correct pass through the data.
- Threshold checking problems, where comparing scaled whole numbers avoids floating point precision issues near an exact boundary.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by the sort, using O(1) extra space beyond what the sort itself requires.

---

## 13. Final Summary

- Pattern: greedy selection using sorted order.
- Core Idea: redoing the currently smallest grade always gives the biggest possible boost to the average, making a sorted greedy pass optimal for minimizing redos.
- Time: O(n log n) for the optimized method. O(2 to the power n times n) for the brute force method.
- Space: O(1) extra for the optimized method beyond the sort, O(n) for the brute force method.
- Most Important Observation: ties round in the student's favor, so reaching an average of exactly 4.5 already counts as success.
- Interview Difficulty: beginner, a clean example of a greedy exchange argument combined with sorting.
- One line memory trick: sort ascending, upgrade the smallest grade repeatedly, stop once twice the sum reaches nine times the count.

---

# Practice in the code editor

## Problem

In Russia's most widespread grading system there are four grades: 5, 4, 3 and 2, the higher the better, roughly corresponding to A, B, C and F in the American grading system.

The term is coming to an end and students start thinking about their grades. Today, a professor told his students that the grades for his course would be given out automatically: he would calculate the simple average (arithmetic mean) of all grades given out for lab works this term and round it to the nearest integer. The rounding is done in favour of the student: 4.5 would be rounded up to 5, but 4.4 would be rounded down to 4.

This does not bode well for Vasya, who did not think those lab works would influence anything, so he may receive a grade worse than 5 (maybe even the dreaded 2). However, the professor allowed him to redo some of his works, of Vasya's choosing, to increase his average grade. Vasya wants to redo as few lab works as possible in order to get 5 for the course. Of course, Vasya will get 5 for every lab work he chooses to redo.

Help Vasya: calculate the minimum number of lab works Vasya has to redo.

Notes:
- The final grade is 5 exactly when the average is at least 4.5.
- It is always possible to get 5, since redoing every lab work gives an average of 5.

Input format:
The first line contains a single integer n, the number of Vasya's grades. The second line contains n integers, each from 2 to 5, Vasya's grades for his lab works.

Output format:
Print a single integer, the minimum number of lab works Vasya has to redo to get 5 for the course.

## Examples

**Example 1**

```
Input:  n = 3, grades = [4,4,4]
Output: 2
```

The average is 4, which rounds to 4. Redoing one work gives 5, 4, 4 with average 4.33, which still rounds to 4. Redoing two works gives 5, 5, 4 with average 4.67, which rounds to 5.
**Example 2**

```
Input:  n = 4, grades = [5,4,5,5]
Output: 0
```

The average is 4.75, which already rounds to 5, so nothing needs to be redone.
**Example 3**

```
Input:  n = 4, grades = [5,3,3,5]
Output: 1
```

The average is 4. Redoing one of the 3s gives 5, 5, 3, 5 with average 4.5, which is rounded up to 5.

## Constraints

- `1 <= n <= 100`
- `2 <= each grade <= 5`

## Hints

<details><summary>Hint 1</summary>

The average rounds up to 5 exactly when 2 * sum >= 9 * n (avoiding floating point).

</details>

<details><summary>Hint 2</summary>

Redoing the currently smallest grade always gives the biggest possible boost to the sum.

</details>

<details><summary>Hint 3</summary>

Sort the grades ascending, then greedily upgrade from the smallest until the condition is met.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // Sort ascending, greedily upgrade smallest grades to 5 until 2*sum >= 9*n.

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

        // Write your solution here.
        // Sort ascending, greedily upgrade smallest grades to 5 until 2*sum >= 9*n.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Sort ascending, greedily upgrade smallest grades to 5 until 2*sum >= 9*n.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const n = parseInt(lines[0], 10);
const grades = lines[1].trim().split(' ').map(Number);

// Write your solution here.
// Sort ascending, greedily upgrade smallest grades to 5 until 2*sum >= 9*n.

```

## Sample test cases

**Test 1**

Input:

```
3
4 4 4
```

Expected output:

```
2
```
**Test 2**

Input:

```
4
5 4 5 5
```

Expected output:

```
0
```
**Test 3**

Input:

```
4
5 3 3 5
```

Expected output:

```
1
```

