# Annoying Present

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: greedy, math · Category: CF data Structures

> Choosing the best position for every array altering change to maximize the final arithmetic mean, using a simple endpoint versus middle distance sum insight.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1009c-annoying-present  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1009c-annoying-present

## 1. Problem Statement

Alice has an array of length n filled entirely with zeros. Bob applies m changes to cheer her up. Each change is described by two integers x and d, and for that change Bob is free to choose any position i from 1 to n. Every position j in the array then receives an addition of x plus d times the distance between i and j, where distance means the absolute difference between the two positions. Bob wants to choose the position i for every change so that the final arithmetic mean of the whole array is as large as possible, and we need to output that maximum possible mean.

![Every change adds x plus d times distance from a freely chosen position, and we want the largest possible final mean.](../images/cf-1009c-annoying-present/1786228897365-119788981.png)

*Every change adds x plus d times distance from a freely chosen position, and we want the largest possible final mean.*

| Field | Detail |
|---|---|
| Problem Summary | Choose a position for each of m changes, each adding x plus d times distance from that position, to maximize the final array's arithmetic mean. |
| Input | First line has n and m. Each of the next m lines has x and d for one change. |
| Output | The maximum achievable arithmetic mean, printed as a reduced fraction p over q. |
| Constraints | 1 <= n, m <= 100000, and -1000 <= x, d <= 1000 for every change. |
| Requirements | Bob chooses the position i for every change independently, and cannot pick a position outside the array. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy decomposition into independent per operation contributions. |
| Difficulty | Intermediate |
| Tags | Greedy, Math |
| Interview Focus | Recognizing that the total sum splits cleanly into one term per change, and that each term's best position only depends on the sign of d. |

---

## 3. Understand the Problem

Since each change lets Bob pick its position i completely independently of every other change, the total sum added to the array by all changes together is just the sum of what each individual change contributes on its own. A single change with parameters x and d, applied at position i, adds x plus d times distance to every one of the n positions, so its total contribution to the array sum is n times x plus d times the sum of distances from i to every position. Maximizing the overall mean is the same as maximizing this total sum, one change at a time, since dividing by n at the very end does not change which choices are best.

> **A Simple Way to Picture This**
> 
> Picture standing at some position on a number line from 1 to n and measuring your total distance to every other position. Standing right at one end makes that total distance as large as possible, while standing near the middle makes it as small as possible. Since each change gets to pick where to stand, and different changes might want a large or a small total distance depending on the sign of d, this single observation about endpoints and middles is really all that is needed.

---

## 4. Understand with Examples

### Example: a change with a positive d

Consider a change with x equal to negative 1 and d equal to 2 on an array of length 4. Since d is positive, Bob wants the sum of distances from the chosen position to be as large as possible, which happens at an endpoint. Choosing position 1, the distances to positions 1, 2, 3, 4 are 0, 1, 2, 3, giving a distance sum of 6. This change then contributes 4 times negative 1 plus 2 times 6, which equals negative 4 plus 12, or 8, to the total array sum.

![Choosing an endpoint maximizes the distance sum, while choosing the middle minimizes it.](../images/cf-1009c-annoying-present/1786228908584-991436071.png)

*Choosing an endpoint maximizes the distance sum, while choosing the middle minimizes it.*

### Example: a change with a negative d

Now consider a change with x equal to 3 and d equal to negative 2 on the same array of length 4. Since d is negative, Bob instead wants the sum of distances to be as small as possible, which happens near the middle. Choosing position 2, the distances to positions 1, 2, 3, 4 are 1, 0, 1, 2, giving a distance sum of 4. This change contributes 4 times 3 plus negative 2 times 4, which equals 12 minus 8, or 4, to the total array sum.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: because Bob picks a fresh position for every change, the total array sum is just the sum of each change's own best possible contribution, considered completely independently.  
>   
> Observation 2: a single change at position i contributes n times x plus d times the sum of distances from i to every position from 1 to n.  
>   
> Observation 3: the sum of distances from a point to every position in a line is maximized by standing at either endpoint, and minimized by standing as close to the middle as possible.  
>   
> Observation 4: since d can be positive or negative, each change should pick the endpoint distance sum when d is non negative, and the middle distance sum when d is negative, and both of these values can be computed once in advance with a simple formula.

![Each change's best contribution depends only on whether d is non negative or negative, using a precomputed endpoint or middle distance sum.](../images/cf-1009c-annoying-present/1786228915501-292474423.png)

*Each change's best contribution depends only on whether d is non negative or negative, using a precomputed endpoint or middle distance sum.*

This turns a problem that looks like it needs choosing among n positions for every one of m changes into a single formula applied m times.

---

## 6. Brute Force Solution

A more direct but slower way to think about this is to actually try every possible position for every change, recomputing the full distance sum from scratch each time, and keep whichever position gives the largest contribution.

### Step by step algorithm

- For each of the m changes, read its x and d values.
- Try every position i from 1 to n as the chosen position for this change.
- For each candidate i, sum the distance from i to every position from 1 to n, and compute the resulting contribution.
- Keep the largest contribution found for this change, add it to a running total, then move to the next change.

![Trying every position and recomputing its full distance sum from scratch finds the best answer, but repeats a lot of work.](../images/cf-1009c-annoying-present/1786228922051-82603547.png)

*Trying every position and recomputing its full distance sum from scratch finds the best answer, but repeats a lot of work.*

**python**

```python
from math import gcd


def main():
    n, m = map(int, input().split())
    total = 0
    for _ in range(m):
        x, d = map(int, input().split())
        best = None
        # trying every possible position i and recomputing its full
        # distance sum from scratch is correct but wasteful
        for i in range(1, n + 1):
            dist_sum = sum(abs(i - j) for j in range(1, n + 1))
            val = n * x + d * dist_sum
            if best is None or val > best:
                best = val
        total += best

    g = gcd(total, n)
    print(f"{total // g}/{n // g}")


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every position i for every change, and recomputing its full
// distance sum from scratch each time, is only shown conceptually here,
// since it repeats a huge amount of avoidable work for large n.
public class Main {
    public static void main(String[] args) {
        // A real brute force would loop i from 1 to n for each change,
        // summing |i - j| over every j from scratch, and keep the best.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Trying every position i for every change, and recomputing its full
// distance sum from scratch each time, is only shown conceptually here,
// since it repeats a huge amount of avoidable work for large n.
int main() {
    // A real brute force would loop i from 1 to n for each change,
    // summing |i - j| over every j from scratch, and keep the best.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every position directly matches the problem statement, making correctness obvious.
- For every one of the m changes, this recomputes a full distance sum of length n for every one of n candidate positions.
- This results in roughly n squared work per change, which becomes far too slow once n and m both grow large.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely tries every possible position and measures its real contribution before picking the best one.

> **Time and Space Complexity**
> 
> Time: O(m times n squared), since every one of the m changes tries all n positions and recomputes an O(n) distance sum for each.  
> Space: O(1) extra, beyond the running total.

With n and m both allowed up to 100000, this quadratic per change cost makes the brute force far too slow to finish in time.

---

## 8. Optimize the Solution

Instead of searching through every position for every change, we precompute once, in advance, the largest possible distance sum, which occurs at an endpoint, and the smallest possible distance sum, which occurs near the middle. Every change then only needs to check the sign of its own d to pick the right one of these two precomputed values.

- Compute the maximum possible distance sum once, using the formula for standing at an endpoint of a line of length n.
- Compute the minimum possible distance sum once, using the formula for standing at the middle of a line of length n.
- For each change, add n times x, plus d times the maximum distance sum if d is non negative, or plus d times the minimum distance sum if d is negative.
- Divide the final total sum by n, reducing the fraction using the greatest common divisor, and print the result.

---

## 9. Optimized Solution

### Dry run on a small case

For n equal to 4, the maximum distance sum at an endpoint is 0 plus 1 plus 2 plus 3, which equals 6, matching the formula n times n minus 1, divided by 2. The minimum distance sum near the middle, at position 2, is 1 plus 0 plus 1 plus 2, which equals 4, matching the formula of n divided by 2, multiplied by n plus 1 divided by 2 using integer division. A change with x equal to negative 1 and d equal to 2 then contributes 4 times negative 1 plus 2 times 6, which is 8, using the maximum distance sum since d is positive.

### Why This Works

Since Bob is free to choose a completely different position for every single change, and the contribution of each change depends only on its own x, its own d, and whichever distance sum it picks, there is no interaction at all between different changes. This means the best choice for one change never affects what is best for another, so precomputing the two extreme distance sums once and reusing them for every change is exactly equivalent to trying every position for every change individually.

![Reusing two precomputed distance sums for every change replaces searching through every position from scratch each time.](../images/cf-1009c-annoying-present/1786228927382-472094563.png)

*Reusing two precomputed distance sums for every change replaces searching through every position from scratch each time.*

### Code walkthrough

**python**

```python
from math import gcd


def main():
    n, m = map(int, input().split())

    max_dist = n * (n - 1) // 2
    min_dist = (n // 2) * ((n + 1) // 2)

    total = 0
    for _ in range(m):
        x, d = map(int, input().split())
        if d >= 0:
            total += n * x + d * max_dist
        else:
            total += n * x + d * min_dist

    g = gcd(total, n)
    if g == 0:
        g = 1
    print(f"{total // g}/{n // g}")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;
import java.math.BigInteger;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong();
        int m = sc.nextInt();

        long maxDist = n * (n - 1) / 2;
        long minDist = (n / 2) * ((n + 1) / 2);

        long total = 0;
        for (int i = 0; i < m; i++) {
            long x = sc.nextLong();
            long d = sc.nextLong();
            if (d >= 0) total += n * x + d * maxDist;
            else total += n * x + d * minDist;
        }

        long g = BigInteger.valueOf(total).gcd(BigInteger.valueOf(n)).longValue();
        if (g == 0) g = 1;
        System.out.println((total / g) + "/" + (n / g));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, m;
    cin >> n >> m;

    long long maxDist = n * (n - 1) / 2;
    long long minDist = (n / 2) * ((n + 1) / 2);

    long long total = 0;
    for (int i = 0; i < m; i++) {
        long long x, d;
        cin >> x >> d;
        if (d >= 0) total += n * x + d * maxDist;
        else total += n * x + d * minDist;
    }

    long long g = __gcd(total < 0 ? -total : total, n);
    if (g == 0) g = 1;
    cout << (total / g) << "/" << (n / g) << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since each change now only needs a constant amount of work using the two precomputed distance sums, and every change must still be read from the input at least once, this approach already runs in the minimum possible time relative to the input size.

> **Why There Is Nothing Left to Improve**
> 
> Reading and processing all m changes with only constant work each already takes the minimum possible time relative to the size of the input, since every change must be read at least once.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every position per change) | O(m times n squared) | O(1) extra | Correct but far too slow once n and m grow large. |
| Optimized (precomputed endpoint and middle sums) | O(n + m) | O(1) extra | The expected answer, using two formulas computed once. |

---

## 12. Key Takeaways

The core idea is that when a choice can be made completely independently for each part of a problem, the overall optimum is just the sum of each part's own best choice, and here that best choice reduces to a simple sign check on d.

### Common Mistakes

- Forgetting that the minimum distance sum happens near the middle, not at the very center only when n is odd, and needs a careful integer division formula for even n.
- Not reducing the final fraction using the greatest common divisor before printing it.
- Assuming the changes interact with each other, when in fact each one can be optimized completely independently.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equal to 1 | Both the endpoint and middle distance sums are 0, so every change simply contributes x. |
| All d values equal to 0 | Every change always contributes n times x regardless of position, matching both formulas equally. |
| A total sum that reduces evenly by n | The final fraction reduces to a whole number over 1. |
| A negative total sum | The fraction is still printed correctly, with the sign kept on the numerator. |

### Interview Tips

This problem is a good test of recognizing when a seemingly complex optimization over many independent choices reduces to a simple per item decision. Explaining why the endpoint and middle positions are the only candidates worth considering shows strong mathematical reasoning about sums of absolute values.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do the changes affect each other, think about whether each one can be optimized on its own without affecting the others.  
> If they say why is the middle position best for negative d, think about how the sum of absolute distances from a point is a well known convex function minimized at the median.  
> If they say what if the array were circular instead of linear, think about how the distance function and its extreme points would need to be redefined.

### Interview Follow up Questions

- How would you prove that the sum of distances from a point to every position is maximized only at the two endpoints?
- How would the solution change if Bob had to use the same position for every change?
- What would change if distance were measured in a circular array instead of a straight line?

### Pattern Connections

- Any problem where a total objective decomposes into a sum of independent per item contributions that can each be optimized separately.
- Problems involving the sum of absolute distances, where the minimum is always found at a median and the maximum at an extreme point.
- Greedy problems where precomputing a small number of extreme case values in advance replaces a much larger per item search.

> **Complexity Summary**
> 
> The optimized method runs in O(n + m) time, using two values computed once in constant time and applied to every change, with O(1) extra space.

---

## 13. Final Summary

- Pattern: greedy decomposition into independent per operation contributions.
- Core Idea: since every change can pick its own position freely, the best overall answer is the sum of each change's own best contribution, using either the endpoint or middle distance sum depending on the sign of d.
- Time: O(n + m) for the optimized method, O(m times n squared) for the brute force method.
- Space: O(1) extra for both methods, beyond the input itself.
- Most Important Observation: the sum of distances from a point to every position is maximized at an endpoint and minimized near the middle, and this single fact resolves every change independently.
- Interview Difficulty: intermediate, a clean example of turning many independent choices into one reusable formula.
- One line memory trick: positive d wants the far end, negative d wants the middle.

---

# Practice in the code editor

## Problem

Alice got an array of length n as a birthday present, filled entirely with zeros.

Bob decided to apply m changes to the array. The i-th change is described by two integers x_i and d_i. For it, Bob chooses an arbitrary position p (1 <= p <= n), and for every j from 1 to n he adds x_i + d_i * |p - j| to the value of the j-th cell. Bob cannot choose a position outside the array.

For example, if the array is [2, 1, 2, 2] and Bob chooses position 3 for x = -1 and d = 2, the array becomes [2 - 1 + 2 * 2, 1 - 1 + 2 * 1, 2 - 1 + 2 * 0, 2 - 1 + 2 * 1] = [5, 2, 1, 3].

Bob applies all m changes and chooses the position of every change independently. He wants the arithmetic mean of the final array to be as large as possible. Find the maximum arithmetic mean he can achieve.

This version prints the answer exactly instead of as a real number. The maximum mean is always a rational number p / q; print it as an irreducible fraction with a positive denominator. The sign, if any, is on the numerator, and an integer answer is printed with denominator 1 (for example 5/1).

Input format: The first line contains two integers n and m. Each of the next m lines contains two integers x_i and d_i.

Output format: Print the maximum arithmetic mean as p/q in lowest terms.

## Examples

**Example 1**

```
Input:  n = 2, changes = [[-1,3],[0,0],[-1,-4]]
Output: -5/2
```

For n = 2 the sum of distances to all cells is 1 from either position. The changes add -2 + 3 * 1 = 1, then 0, then -2 - 4 * 1 = -6. The total is -5, so the mean is -5/2.
**Example 2**

```
Input:  n = 4, changes = [[0,2],[1,0],[-3,3]]
Output: 11/2
```

For positive d the best position is an end of the array, where the distance sum is 0 + 1 + 2 + 3 = 6. The changes add 0 + 2 * 6 = 12, 4 + 0 = 4 and -12 + 3 * 6 = 6. The total is 22 and the mean is 22/4 = 11/2.
**Example 3**

```
Input:  n = 5, changes = [[0,-1]]
Output: -6/5
```

For negative d the best position is the middle, cell 3, with distance sum 2 + 1 + 0 + 1 + 2 = 6. The total is -6 and the mean is -6/5.

## Constraints

- `1 <= n, m <= 10^5`
- `-1000 <= x_i, d_i <= 1000`

## Hints

<details><summary>Hint 1</summary>

Each change can pick its position independently, so the total sum is the sum of each change's own best contribution.

</details>

<details><summary>Hint 2</summary>

A change's contribution is n*x + d*(distance sum from the chosen position). The distance sum is maximized at an endpoint and minimized near the middle.

</details>

<details><summary>Hint 3</summary>

Precompute the endpoint distance sum n*(n-1)/2 and the middle distance sum (n/2)*((n+1)/2) once, then pick the right one based on the sign of d for every change.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, m;
    cin >> n >> m;

    // Write your solution here.
    // Precompute endpoint and middle distance sums, sum contributions, print as reduced fraction.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong();
        int m = sc.nextInt();

        // Write your solution here.
        // Precompute endpoint and middle distance sums, sum contributions, print as reduced fraction.
    }
}

```

**python**

```python
from math import gcd


def main():
    n, m = map(int, input().split())

    # Write your solution here.
    # Precompute endpoint and middle distance sums, sum contributions, print as reduced fraction.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);

// Write your solution here.
// Precompute endpoint and middle distance sums, sum contributions, print as reduced fraction.

```

## Sample test cases

**Test 1**

Input:

```
2 3
-1 3
0 0
-1 -4
```

Expected output:

```
-5/2
```
**Test 2**

Input:

```
4 3
0 2
1 0
-3 3
```

Expected output:

```
11/2
```

