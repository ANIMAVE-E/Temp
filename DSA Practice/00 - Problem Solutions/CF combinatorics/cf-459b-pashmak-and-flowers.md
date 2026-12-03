# Pashmak and Flowers

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: combinatorics, arrays, math · Category: CF combinatorics

> Finding the maximum beauty difference between two flowers and counting how many pairs achieve it, using extremes and their frequencies.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-459b-pashmak-and-flowers  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-459b-pashmak-and-flowers

## 1. Problem Statement

There are n flowers, and the i-th flower has a beauty value. We need to choose 2 flowers so that the difference between their beauty values is as large as possible, and we need to report both that maximum difference and how many different pairs of flowers achieve it.

![We want the pair of flowers with the largest possible beauty gap, and a count of how many such pairs exist.](../images/cf-459b-pashmak-and-flowers/1786228892486-123161330.png)

*We want the pair of flowers with the largest possible beauty gap, and a count of how many such pairs exist.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum beauty difference achievable by any pair of flowers, and count how many pairs achieve it. |
| Input | An integer n, then a line with n integers representing each flower's beauty value. |
| Output | Two integers, the maximum beauty difference and the number of pairs achieving it. |
| Constraints | n is between 2 and 200000, and each beauty value is between 1 and one billion. |
| Requirements | Two pairs are considered different if they do not choose exactly the same two flowers. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Extremes based combinatorial counting. |
| Difficulty | Beginner |
| Tags | Combinatorics, Arrays, Math |
| Interview Focus | Recognizing that the maximum possible difference must always come from pairing the overall largest and smallest values, then counting how many ways that specific pairing can be formed. |

---

## 3. Understand the Problem

The largest possible difference between any two values in the array is always achieved by pairing the single largest value with the single smallest value, since any other pair either uses a smaller maximum or a larger minimum, both of which shrink the gap. Once we know the maximum and minimum values, counting how many pairs achieve that exact gap becomes a simple multiplication, how many flowers share the maximum value, times how many flowers share the minimum value, since every combination of one flower from each group gives a valid, distinct pair.

> **A Simple Way to Picture This**
> 
> Picture lining up every flower by its beauty value. The biggest possible gap is always between the tallest flower and the shortest flower in this lineup. If several flowers tie for tallest, and several tie for shortest, any tallest flower can be paired with any shortest flower, and every such pairing gives the same maximum gap.

---

## 4. Understand with Examples

### Example: 3 1 2 3 1

The maximum value is 3, appearing twice, and the minimum value is 1, appearing twice. The maximum possible gap is 3 minus 1, which is 2. Since there are 2 choices for the flower with value 3 and 2 choices for the flower with value 1, there are 2 times 2, which is 4, valid pairs achieving this gap.

![Multiplying how many times the maximum and minimum values each appear gives the total number of valid pairs.](../images/cf-459b-pashmak-and-flowers/1786228897851-376418830.png)

*Multiplying how many times the maximum and minimum values each appear gives the total number of valid pairs.*

### Example: all flowers share the same beauty value

If every flower has the exact same beauty value, the maximum possible difference is 0, and every single pair of flowers achieves this difference, since there is no variation at all. In this special case, the count of valid pairs is simply the total number of ways to choose any 2 flowers out of n.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The maximum possible difference between any two values is always the overall maximum value minus the overall minimum value, since no other pairing can produce a larger gap.  
>   
> Observation 2: Every flower sharing the maximum value can be paired with every flower sharing the minimum value, and each such pairing achieves exactly this maximum gap.  
>   
> Observation 3: If the maximum and minimum values happen to be the same, meaning every flower shares one identical value, every possible pair achieves a gap of zero, requiring a separate counting rule.  
>   
> Observation 4: This reduces the entire problem to finding the maximum and minimum values, and counting how many times each appears.

![The largest gap always comes from pairing the overall maximum with the overall minimum, and counting is a simple multiplication.](../images/cf-459b-pashmak-and-flowers/1786228906574-946492767.png)

*The largest gap always comes from pairing the overall maximum with the overall minimum, and counting is a simple multiplication.*

This means the whole problem can be solved with a single pass through the array, tracking a few running values.

---

## 6. Brute Force Solution

A much slower way to think about this is to compare every possible pair of flowers directly, tracking the largest difference seen so far and how many pairs achieve it.

### Step by step algorithm

- Compare every pair of flowers using a nested loop.
- Compute the absolute difference in beauty values for each pair.
- If this difference is larger than the best seen so far, update the best difference and reset the count to 1.
- If this difference exactly matches the best seen so far, increase the count by 1.

![Checking every pair directly with a nested loop is far too slow once n grows large.](../images/cf-459b-pashmak-and-flowers/1786228916821-773100083.png)

*Checking every pair directly with a nested loop is far too slow once n grows large.*

**python**

```python
def solve_small(b):
    n = len(b)
    best_diff = -1
    ways = 0
    for i in range(n):
        for j in range(i + 1, n):
            diff = abs(b[i] - b[j])
            if diff > best_diff:
                best_diff = diff
                ways = 1
            elif diff == best_diff:
                ways += 1
    return best_diff, ways


def main():
    n = int(input())
    b = list(map(int, input().split()))
    diff, ways = solve_small(b)
    print(diff, ways)


if __name__ == "__main__":
    main()
```

**java**

```java
// Checking every pair of flowers directly is only shown conceptually
// here, since it does not scale to n up to 200000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would compare every pair of flowers, track
        // the largest beauty difference seen, and count how many pairs
        // reach it. See the optimized solution for the actual working
        // approach.
    }
}
```

**cpp**

```cpp
// Checking every pair of flowers directly is only shown conceptually
// here, since it does not scale to n up to 200000.
int main() {
    // A real brute force would compare every pair of flowers, track
    // the largest beauty difference seen, and count how many pairs
    // reach it. See the optimized solution for the actual working
    // approach.
    return 0;
}
```

### Why the code is written this way

- Comparing every pair directly matches the problem's definition exactly, making correctness very easy to verify.
- This approach recomputes information that a single pass through the array could gather far more efficiently.
- With n up to 200000, the number of pairs grows quadratically, making this approach far too slow.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely examines every possible pair and tracks both the maximum difference and the exact count of pairs achieving it.

> **Time and Space Complexity**
> 
> Time: O(n squared), since every pair of flowers is compared directly.  
> Space: O(1) extra, beyond a few tracking variables.

With n up to 200000, this quadratic approach is far too slow, since the number of pairs can reach into the tens of billions.

---

## 8. Optimize the Solution

Instead of comparing every pair, we make a single pass through the array to find the overall maximum and minimum values, along with how many times each one appears, and use these counts directly to compute both the answer and the number of valid pairs.

- Scan through the array once to find the maximum and minimum beauty values.
- Compute the maximum possible difference as the maximum value minus the minimum value.
- If the maximum and minimum are equal, every pair works, so count all possible pairs using the standard combination formula.
- Otherwise, count how many flowers share the maximum value and how many share the minimum value, and multiply these two counts together.

---

## 9. Optimized Solution

### Dry run for 3 1 2 3 1

Scanning the array finds a maximum value of 3 and a minimum value of 1, giving a difference of 2. Since these values differ, we count how many times each appears, 2 flowers with value 3 and 2 flowers with value 1, giving 2 times 2, which is 4, matching the expected output.

### Why This Works

Since no pair of values can ever produce a gap larger than the overall maximum minus the overall minimum, every valid pair achieving this maximum gap must use exactly one flower from the group sharing the maximum value and one flower from the group sharing the minimum value, and every such combination is distinct, making the multiplication of their counts exactly correct.

![A single pass to find the extremes and their counts replaces comparing every possible pair.](../images/cf-459b-pashmak-and-flowers/1786228922452-37359622.png)

*A single pass to find the extremes and their counts replaces comparing every possible pair.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    b = list(map(int, input().split()))

    mx = max(b)
    mn = min(b)
    diff = mx - mn

    if mx == mn:
        # every flower has the same beauty, any pair works
        ways = n * (n - 1) // 2
    else:
        cnt_max = b.count(mx)
        cnt_min = b.count(mn)
        ways = cnt_max * cnt_min

    print(diff, ways)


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
        int[] b = new int[n];
        for (int i = 0; i < n; i++) b[i] = sc.nextInt();

        int mx = Integer.MIN_VALUE, mn = Integer.MAX_VALUE;
        for (int v : b) {
            mx = Math.max(mx, v);
            mn = Math.min(mn, v);
        }
        int diff = mx - mn;

        long ways;
        if (mx == mn) {
            ways = (long) n * (n - 1) / 2;
        } else {
            long cntMax = 0, cntMin = 0;
            for (int v : b) {
                if (v == mx) cntMax++;
                if (v == mn) cntMin++;
            }
            ways = cntMax * cntMin;
        }

        System.out.println(diff + " " + ways);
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
    vector<int> b(n);
    for (auto &v : b) cin >> v;

    int mx = *max_element(b.begin(), b.end());
    int mn = *min_element(b.begin(), b.end());
    int diff = mx - mn;

    long long ways;
    if (mx == mn) {
        ways = (long long)n * (n - 1) / 2;
    } else {
        long long cntMax = count(b.begin(), b.end(), mx);
        long long cntMin = count(b.begin(), b.end(), mn);
        ways = cntMax * cntMin;
    }

    cout << diff << " " << ways << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already finds the answer using a single pass through the array, which is already the minimum possible amount of work, since every flower's value must be examined at least once to determine the overall maximum and minimum. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every flower needs to be looked at at least once to correctly identify the overall maximum and minimum values, and the optimized method already achieves this with a single linear pass.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (compare every pair) | O(n squared) | O(1) extra | Too slow for n up to 200000, checks far more pairs than necessary. |
| Optimized (single pass finding extremes and their counts) | O(n) | O(1) extra | The expected answer, using a single scan to find everything needed. |

---

## 12. Key Takeaways

The core idea is realizing that the maximum possible gap always comes from the overall extremes, which reduces a pairwise comparison problem down to a simple counting problem.

### Common Mistakes

- Forgetting the special case where every value in the array is identical, which requires counting all possible pairs instead of multiplying two separate counts.
- Using a 32 bit integer type in languages with fixed size integers, when the number of pairs can exceed that range for large n.
- Comparing every pair directly instead of realizing that only the counts of the maximum and minimum values actually matter.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 2, the smallest allowed size | There is only one possible pair, so the answer is always that single pair's difference with a count of 1. |
| Every value in the array is identical | The maximum difference is 0, and every possible pair of flowers achieves it. |
| Exactly one flower has the maximum value and exactly one has the minimum | There is exactly 1 way to achieve the maximum difference. |
| Many flowers share the maximum and minimum values | The count of valid pairs can grow large, requiring a wide enough integer type to hold the product. |

### Interview Tips

This problem is a clean test of recognizing that a pairwise maximization problem often reduces to a property of the overall extremes. Explicitly mentioning the special case where every value is identical, before writing any code, shows careful attention to edge cases.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking every pair, think about which specific values must be involved in any pair achieving the maximum possible difference.  
> If they say what if we wanted the minimum nonzero difference instead, think about how sorting the array and comparing adjacent values would become necessary instead.  
> If they say what if every value happened to be identical, think about how the counting rule needs to shift entirely to counting all possible pairs.

### Interview Follow up Questions

- How would you find the minimum possible nonzero difference between any two flowers instead of the maximum?
- How would the solution change if you needed the maximum difference among triples of flowers instead of pairs?
- Can you adapt this approach to answer similar queries efficiently on a subrange of the array?

### Pattern Connections

- Any problem where the answer to a pairwise optimization question is fully determined by the overall extremes of the data.
- Combinatorial counting problems where multiplying independent group sizes gives the total number of valid combinations.
- Single pass array problems, where tracking a small number of running values replaces an expensive nested comparison.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, using a single pass through the array.

---

## 13. Final Summary

- Pattern: extremes based combinatorial counting.
- Core Idea: the maximum possible difference always comes from pairing the overall maximum and minimum values, and counting valid pairs is a simple multiplication of their frequencies.
- Time: O(n) for the optimized method. O(n squared) for the brute force method.
- Space: O(1) extra for both methods.
- Most Important Observation: when the maximum and minimum values are equal, every pair in the array becomes valid, requiring a different counting formula.
- Interview Difficulty: beginner, a clean example of reducing a pairwise problem to a property of the data's extremes.
- One line memory trick: find the tallest and shortest, count how many of each, and multiply.

---

# Practice in the code editor

## Problem

Pashmak wants to give Parmida a pair of flowers from the garden. There are n flowers in the garden, and the i-th flower has a beauty number b_i.

Parmida does not necessarily want the two most beautiful flowers. She wants a pair of flowers whose beauty difference is as large as possible.

Calculate two things:
- The maximum beauty difference between two flowers that Pashmak can give.
- The number of ways Pashmak can choose such a pair. Two ways are different if at least one flower is chosen in one way and not in the other. The two flowers of a pair are different flowers, even if they have the same beauty.

The maximum difference is max(b) - min(b). If max(b) != min(b), the number of ways is (number of flowers with beauty max(b)) times (number of flowers with beauty min(b)). If all flowers have the same beauty, the difference is 0 and every pair works, giving n(n - 1) / 2 ways. The count can exceed 32 bit integers.

Input format: the first line contains an integer n. The second line contains n integers b_1, b_2, ..., b_n.

Output format: print two integers separated by a space: the maximum beauty difference and the number of ways to pick a pair with that difference.

## Examples

**Example 1**

```
Input:  n = 5, b = [3,1,2,3,1]
Output: 2 4
```

The maximum difference is 3 - 1 = 2. There are two flowers with beauty 3 and two with beauty 1, so there are 2 * 2 = 4 ways.
**Example 2**

```
Input:  n = 3, b = [1,4,5]
Output: 4 1
```

The maximum difference is 5 - 1 = 4, reached only by the pair of the flowers with beauty 1 and 5.
**Example 3**

```
Input:  n = 3, b = [5,5,5]
Output: 0 3
```

All beauties are equal, so the maximum difference is 0 and any of the 3 pairs of flowers works.

## Constraints

- `2 <= n <= 2 * 10^5`
- `1 <= b_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

The maximum possible difference always comes from pairing the overall maximum and minimum values.

</details>

<details><summary>Hint 2</summary>

Count how many times the maximum value appears and how many times the minimum value appears.

</details>

<details><summary>Hint 3</summary>

Multiply these two counts, unless the maximum equals the minimum, in which case every pair works.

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
    // Find max and min, count their frequencies, multiply (or use n*(n-1)/2 if equal).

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
        // Find max and min, count their frequencies, multiply (or use n*(n-1)/2 if equal).
    }
}

```

**python**

```python
def main():
    n = int(input())
    b = list(map(int, input().split()))

    # Write your solution here.
    # Find max and min, count their frequencies, multiply (or use n*(n-1)//2 if equal).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const n = parseInt(lines[0], 10);
const b = lines[1].trim().split(' ').map(Number);

// Write your solution here.
// Find max and min, count their frequencies, multiply (or use n*(n-1)/2 if equal).

```

## Sample test cases

**Test 1**

Input:

```
2
1 2
```

Expected output:

```
1 1
```
**Test 2**

Input:

```
3
1 4 5
```

Expected output:

```
4 1
```
**Test 3**

Input:

```
5
3 1 2 3 1
```

Expected output:

```
2 4
```

