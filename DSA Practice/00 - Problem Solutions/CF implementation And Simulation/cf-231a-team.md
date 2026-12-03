# Team

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: implementation, simulation · Category: CF implementation And Simulation

> Counting how many problems get at least 2 out of 3 votes, a simple per-row threshold check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-231a-team  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-231a-team

## 1. Problem Statement

A team of 3 people is looking at n problems. For each problem, each of the 3 team members says either 1, meaning they think they can solve it, or 0, meaning they do not think so. The team decides to code a problem if at least 2 of the 3 members think they can solve it. We need to count how many of the n problems the team decides to code.

![A problem gets coded only if at least 2 of the 3 team members agree they can solve it.](../images/cf-231a-team/1786229092157-579581907.png)

*A problem gets coded only if at least 2 of the 3 team members agree they can solve it.*

| Field | Detail |
|---|---|
| Problem Summary | Given n problems, each with 3 opinions of 0 or 1, count how many problems have at least 2 opinions equal to 1. |
| Input | An integer n, then n lines, each with 3 integers, each 0 or 1. |
| Output | One integer, the number of problems the team decides to code. |
| Constraints | n is between 1 and 1000. |
| Requirements | A problem only needs 2 out of 3 members to agree, not all 3. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Simple counting with a per-row threshold condition. |
| Difficulty | Beginner |
| Tags | Implementation, Simulation |
| Interview Focus | Reading grouped input correctly, and recognizing when a fixed condition should be written as a general threshold instead of hardcoded cases. |

---

## 3. Understand the Problem

For each problem, we are given 3 numbers, each 0 or 1. If at least 2 of them are 1, the team codes that problem. We just need to count, across all n problems, how many of them reach that threshold.

> **A Simple Way to Picture This**
> 
> Think of 3 friends voting yes or no on whether to watch a movie. If at least 2 of the 3 vote yes, they watch it. We are just counting, across many such votes, how many times the group ends up saying yes.

---

## 4. Understand with Examples

### Example: 1 1 0

Two members said yes, one said no. At least 2 agree, so this problem gets coded.

![1 1 0 has at least 2 members saying yes, so the problem is coded.](../images/cf-231a-team/1786229095026-102270708.png)

*1 1 0 has at least 2 members saying yes, so the problem is coded.*

### Example: 1 0 0

Only one member said yes. Fewer than 2 agree, so this problem does not get coded.

![1 0 0 has only 1 member saying yes, so the problem is skipped.](../images/cf-231a-team/1786229097801-888758277.png)

*1 0 0 has only 1 member saying yes, so the problem is skipped.*

### Example: a full set of 3 problems

With rows 1 1 0, then 1 1 1, then 1 0 0, the first two rows have at least 2 members agreeing, the third does not. The answer for this input is 2.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Each problem is independent, the decision for one problem never affects any other problem.  
>   
> Observation 2: For any single problem, at least 2 of the 3 agreeing is the same as at least one of the three possible pairs both being 1.  
>   
> Observation 3: Checking every pair by name works, but only because there are exactly 3 members, it does not scale if the team size changes.  
>   
> Observation 4: Adding all 3 opinions together and comparing the sum to 2 captures the same rule in a way that would still work even if the team had more members.

![Each row is summed independently, and compared to the fixed threshold of 2.](../images/cf-231a-team/1786229100111-955769061.png)

*Each row is summed independently, and compared to the fixed threshold of 2.*

This means there are two equally correct ways to check the condition, one that lists out the specific pairs, and one that just adds the numbers up.

---

## 6. Brute Force Solution

The most literal way to check whether at least 2 of the 3 members agree is to check every possible pair by name, since with only 3 members there are only 3 pairs to consider.

### Step by step algorithm

- Read the 3 opinions for a problem, call them a, b, and c.
- Check if a and b are both 1.
- Check if a and c are both 1.
- Check if b and c are both 1.
- If any of these three checks is true, the problem is coded, add 1 to the count.

![Every possible pair of members is checked by name to see if both agree.](../images/cf-231a-team/1786229102704-482137621.png)

*Every possible pair of members is checked by name to see if both agree.*

**python**

```python
def main():
    n = int(input())
    count = 0
    for _ in range(n):
        a, b, c = map(int, input().split())
        # explicitly check every pair that would make 2 or more agree
        if (a == 1 and b == 1) or (a == 1 and c == 1) or (b == 1 and c == 1):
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
        int count = 0;
        for (int i = 0; i < n; i++) {
            int a = sc.nextInt(), b = sc.nextInt(), c = sc.nextInt();
            // explicitly check every pair that would make 2 or more agree
            if ((a == 1 && b == 1) || (a == 1 && c == 1) || (b == 1 && c == 1)) {
                count++;
            }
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
    int count = 0;
    for (int i = 0; i < n; i++) {
        int a, b, c;
        cin >> a >> b >> c;
        // explicitly check every pair that would make 2 or more agree
        if ((a == 1 && b == 1) || (a == 1 && c == 1) || (b == 1 && c == 1)) {
            count++;
        }
    }
    cout << count << "\n";
    return 0;
}
```

### Why the code is written this way

- Each pair is checked with its own explicit condition, matching the problem's rule exactly as stated, one pair at a time.
- The three checks are combined with or, since agreeing on any one pair is already enough to code the problem.
- This works correctly, but the number of pairs to write out grows quickly if the team size were ever larger than 3.

---

## 7. Analyze the Brute Force

This method is correct, since with exactly 3 members, checking all 3 possible pairs covers every way at least 2 of them could agree.

> **Time and Space Complexity**
> 
> Time: O(n), one problem read and checked at a time.  
> Space: O(1), just the 3 opinion values per problem.

The time complexity is already good here. The real limitation is that this method does not generalize, if the team had 5 or 7 members, we would need to list out many more pairs by hand, and the code would quickly become unmanageable.

---

## 8. Optimize the Solution

Instead of naming every pair, we can just add up all the opinions for a problem. A sum of 2 or more means at least 2 members said yes, no matter which two they were.

- Read the 3 opinions for a problem.
- Add them together into a single sum.
- If the sum is 2 or more, the problem is coded.
- This same idea works for any number of members, not just 3.

---

## 9. Optimized Solution

### Dry run for 1 1 0

Adding 1 plus 1 plus 0 gives a sum of 2. Since 2 is at least 2, the problem is coded, matching what we found by checking pairs by hand.

### Why This Works

If at least 2 of the 3 opinions are 1, their sum must be at least 2, and if fewer than 2 are 1, the sum can be at most 1. So comparing the sum to 2 is exactly equivalent to checking whether some pair of members both agreed, without ever needing to name which pair.

![Summing the 3 opinions and comparing to 2 gives the same result as checking every pair.](../images/cf-231a-team/1786229105216-473240573.png)

*Summing the 3 opinions and comparing to 2 gives the same result as checking every pair.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    count = 0
    for _ in range(n):
        a, b, c = map(int, input().split())
        if a + b + c >= 2:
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
        int count = 0;
        for (int i = 0; i < n; i++) {
            int a = sc.nextInt(), b = sc.nextInt(), c = sc.nextInt();
            if (a + b + c >= 2) count++;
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
    int count = 0;
    for (int i = 0; i < n; i++) {
        int a, b, c;
        cin >> a >> b >> c;
        if (a + b + c >= 2) count++;
    }
    cout << count << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The sum based check already reads each problem once and does a constant amount of work per problem, so there is no further speedup to look for here. The real benefit of this version is not raw speed, it is that the same idea keeps working even if the team size changes, which the pair-by-pair version cannot do without being rewritten.

> **Why There Is Only One Real Rule Here**
> 
> Both methods run at the same speed for a team of exactly 3. The sum based check is preferred because it expresses the rule in a way that stays correct no matter how many members are on the team, not because it does less work here.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (name every pair) | O(n) | O(1) | Correct for exactly 3 members, but does not generalize to a larger team without rewriting. |
| Optimized (sum and threshold) | O(n) | O(1) | The expected answer, same speed here, and it generalizes to any team size. |

---

## 12. Key Takeaways

The core idea is that a rule like at least 2 out of 3 can be checked either by naming every qualifying combination, or by summing and comparing to a threshold, and the second way scales far better.

### Common Mistakes

- Requiring all 3 members to agree, using a sum equal to 3, instead of the correct threshold of at least 2.
- Mixing up which count is being printed, the number of problems coded, not the number skipped.
- Writing out pairs by hand for a team size that might change, instead of using a threshold that automatically adapts.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All three opinions are 0 for a problem | Sum is 0, that problem is not coded. |
| All three opinions are 1 for a problem | Sum is 3, that problem is coded. |
| Exactly two opinions are 1 | Sum is 2, that problem is coded, meeting the threshold exactly. |
| n = 1 | Only one problem to check, the answer is 0 or 1 depending on its sum. |

### Interview Tips

This problem is mostly about careful, correct input reading and applying the threshold exactly as stated. Choosing the sum based check over hardcoded pairs is a small but real signal that you write code that generalizes, not just code that passes the given case.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the team had 5 members needing a majority, think about the sum based check, it already handles this with no changes beyond the threshold value.  
> If they say can you avoid writing out every pair, think about summing the opinions instead.  
> If they say what if opinions had different weights, think about a weighted sum compared to a threshold.

### Interview Follow up Questions

- How would the answer change if the team had 5 members instead of 3, needing a majority to code a problem?
- Can you also report which specific problems were coded, not just the count?
- What if each member's opinion carried a different weight instead of counting equally?

### Pattern Connections

- Any voting or majority style problem, where a threshold decides an outcome from a group.
- Simple row-by-row counting problems, where each row is processed independently and a running total is kept.
- Problems where a fixed-size hardcoded check can be replaced by a general sum-and-threshold rule that scales.

> **Complexity Summary**
> 
> Both methods run in O(n) time and O(1) extra space here. The sum based method is preferred for how well it generalizes, not for raw speed.

---

## 13. Final Summary

- Pattern: per-row threshold counting.
- Core Idea: sum each problem's 3 opinions, and count how many problems reach a sum of at least 2.
- Time: O(n) for both the brute force and optimized methods.
- Space: O(1) for both methods.
- Most Important Observation: the threshold is at least 2 out of 3, not all 3, and a sum based check generalizes better than naming pairs.
- Interview Difficulty: very easy, mostly a test of careful reading and correct comparisons.
- One line memory trick: sum each row, count the rows that reach 2 or more.

---

# Practice in the code editor

## Problem

Three best friends, Petya, Vasya and Tonya, have formed a team and take part in programming contests. During a contest the participants are offered several problems. Long before the start the friends agreed on a simple rule: they will implement a problem only if at least two of the three friends are sure about the solution. Otherwise they will not write a solution for that problem.

This contest offers n problems. For every problem you know which of the friends is sure about the solution: a 1 means that friend is sure, a 0 means that friend is not sure.

Count the number of problems for which the friends will write a solution, that is, the number of problems where at least two of the three values are 1.

Input format: the first line contains one integer n, the number of problems. Each of the next n lines contains three integers separated by spaces, each equal to 0 or 1. The first number of a line is Petya's opinion, the second is Vasya's and the third is Tonya's.

Output format: print one integer, the number of problems the friends will solve.

## Examples

**Example 1**

```
Input:  n = 3, opinions = [[1,1,0],[1,1,1],[1,0,0]]
Output: 2
```

Problem 1: Petya and Vasya are sure, two of three, so it is solved. Problem 2: all three are sure, so it is solved. Problem 3: only Petya is sure, so it is skipped. The answer is 2.
**Example 2**

```
Input:  n = 2, opinions = [[1,0,0],[0,1,1]]
Output: 1
```

Problem 1 has only one sure friend and is skipped. Problem 2 has two sure friends (Vasya and Tonya) and is solved. The answer is 1.
**Example 3**

```
Input:  n = 4, opinions = [[0,0,0],[1,1,0],[0,1,1],[1,0,1]]
Output: 3
```

The first problem has no sure friend. Each of the other three problems has exactly two sure friends, so 3 problems are solved.

## Constraints

- `1 <= n <= 1000`
- `each opinion is 0 or 1`

## Hints

<details><summary>Hint 1</summary>

Each problem only needs its own 3 opinions summed, problems do not affect each other.

</details>

<details><summary>Hint 2</summary>

A problem is coded when the sum of its 3 opinions is 2 or 3.

</details>

<details><summary>Hint 3</summary>

Keep a running count of how many problems reach that threshold as you read the input.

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
    // Count how many of the n problems have at least 2 of their 3 opinions equal to 1.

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
        // Count how many of the n problems have at least 2 of their 3 opinions equal to 1.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Count how many of the n problems have at least 2 of their 3 opinions equal to 1.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);

// Write your solution here.
// Count how many of the n problems have at least 2 of their 3 opinions equal to 1.

```

## Sample test cases

**Test 1**

Input:

```
3
1 1 0
1 1 1
1 0 0
```

Expected output:

```
2
```
**Test 2**

Input:

```
2
1 0 0
0 1 1
```

Expected output:

```
1
```

