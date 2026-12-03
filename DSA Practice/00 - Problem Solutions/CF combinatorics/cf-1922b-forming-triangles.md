# Forming Triangles

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: combinatorics, math, sorting · Category: CF combinatorics

> Counting triples of power-of-two length sticks forming a valid triangle, using exponent grouping and combination formulas.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1922b-forming-triangles  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1922b-forming-triangles

## 1. Problem Statement

We have n sticks, where the i-th stick has length 2 raised to the power a sub i. We want to choose exactly 3 sticks that can form a non-degenerate triangle, meaning a triangle with strictly positive area. We need to count how many such triples of sticks exist.

![We are counting triples of sticks, with lengths that are powers of two, that can form a real triangle.](../images/cf-1922b-forming-triangles/1786228774281-756240747.png)

*We are counting triples of sticks, with lengths that are powers of two, that can form a real triangle.*

| Field | Detail |
|---|---|
| Problem Summary | Count triples of sticks, with lengths that are powers of two, satisfying the triangle inequality. |
| Input | An integer t for the number of test cases, then for each test case an integer n, followed by n integers representing the exponents. |
| Output | For each test case, print the number of valid triples. |
| Constraints | n is up to 300000, each exponent is between 0 and n, and the sum of n across test cases is at most 300000. |
| Requirements | A valid triple must satisfy the strict triangle inequality, the sum of the two smaller sides must exceed the largest side. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Grouping by value combined with combination counting. |
| Difficulty | Intermediate |
| Tags | Combinatorics, Math, Sorting |
| Interview Focus | Recognizing that powers of two grow so fast that a valid triangle can only form when the two largest sticks share the exact same exponent. |

---

## 3. Understand the Problem

Since stick lengths are powers of two, they grow extremely fast. If the two largest sticks in a chosen triple have different exponents, the smaller of those two is at most half the length of the largest, and even added together with the smallest stick in the triple, their combined length can never exceed the largest stick's length. This means a valid triangle can only form when the two largest sticks in the triple share the exact same exponent, since only then can their combined length actually exceed the third stick's length. The smallest stick in the triple can then be any stick with an exponent at most that shared value.

> **A Simple Way to Picture This**
> 
> Picture powers of two as a very steep staircase, where each step is roughly twice as tall as the one before it. Two sticks from different steps can never combine to reach as high as an even taller step, no matter how you add them, unless the two tallest sticks in your chosen trio are standing on the exact same step.

---

## 4. Understand with Examples

### Example: 7 sticks, all sharing exponent 1

Since every stick shares the same exponent, any two of them automatically tie for the largest, and their sum always exceeds any third stick's length, since all lengths are identical. This means every possible triple of the 7 sticks works, giving the full combination count of 7 choose 3, which is 35, matching the expected output.

![When many sticks share the same exponent, every triple drawn from them automatically forms a valid triangle.](../images/cf-1922b-forming-triangles/1786228785462-720189722.png)

*When many sticks share the same exponent, every triple drawn from them automatically forms a valid triangle.*

### Example: exponents 3, 2, 1, 3

The two sticks with exponent 3 tie for the largest. Combined with either the stick with exponent 2 or the stick with exponent 1 as the third, smaller side, both combinations satisfy the triangle inequality, since the two matching largest sticks always sum to more than any smaller stick. This gives exactly 2 valid triples, matching the expected output.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: For powers of two, if the two largest sticks in a triple have different exponents, their combined length can never exceed the largest one, since the smaller of the two is at most half its length.  
>   
> Observation 2: A valid triple therefore requires its two largest sticks to share the exact same exponent, which automatically guarantees their sum exceeds any third, smaller or equal, stick.  
>   
> Observation 3: Grouping sticks by their exponent lets us count, for each group, how many valid triples use that group's value as the shared largest exponent.  
>   
> Observation 4: For a group of size c, this includes triples entirely within the group, and pairs from the group combined with any single stick from a strictly smaller exponent.

![Only two sticks sharing the exact same exponent can ever anchor a valid triangle as the largest pair.](../images/cf-1922b-forming-triangles/1786228792698-744950126.png)

*Only two sticks sharing the exact same exponent can ever anchor a valid triangle as the largest pair.*

This means the whole problem reduces to grouping sticks by exponent, then applying a small combination formula to each group.

---

## 6. Brute Force Solution

A much slower way to think about this is to check every possible triple of sticks directly, computing their actual lengths and testing the triangle inequality for each one.

### Step by step algorithm

- Try every combination of 3 sticks out of the n available.
- Compute the actual length of each stick by raising 2 to its exponent.
- Sort the three lengths and check whether the two smaller ones sum to more than the largest.
- Count the triple if the triangle inequality holds.

![Checking every possible triple of sticks directly is far too slow once n grows large.](../images/cf-1922b-forming-triangles/1786228797623-666028182.png)

*Checking every possible triple of sticks directly is far too slow once n grows large.*

**python**

```python
def solve_small(n, a):
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            for k in range(j + 1, n):
                x, y, z = sorted([2 ** a[i], 2 ** a[j], 2 ** a[k]])
                if x + y > z:
                    count += 1
    return count


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))
        out.append(str(solve_small(n, a)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Checking every triple of sticks directly with the triangle inequality
// is only shown conceptually here, since it does not scale to n up to 300000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would check every triple of sticks directly
        // against the triangle inequality. See the optimized solution
        // for the actual working approach.
    }
}
```

**cpp**

```cpp
// Checking every triple of sticks directly with the triangle inequality
// is only shown conceptually here, since it does not scale to n up to 300000.
int main() {
    // A real brute force would check every triple of sticks directly
    // against the triangle inequality. See the optimized solution
    // for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Checking every triple directly matches the problem's definition exactly, making correctness easy to verify.
- Computing actual powers of two can also produce extremely large numbers for bigger exponents, adding unnecessary overhead.
- With n up to 300000, the number of triples grows cubically, making this approach far too slow.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible triple of sticks against the true triangle inequality.

> **Time and Space Complexity**
> 
> Time: O(n cubed), since every triple of sticks is checked directly.  
> Space: O(1) extra, beyond a running count.

With n up to 300000, this cubic approach is far too slow, since the number of triples can reach into the trillions.

---

## 8. Optimize the Solution

Instead of checking every triple, we group sticks by their exponent, and for each group, directly compute how many valid triples use that group's value as the shared largest exponent, using a simple combination formula.

- Count how many sticks share each distinct exponent value.
- Process exponent values from smallest to largest, maintaining a running total of how many sticks have a strictly smaller exponent so far.
- For each exponent's group of size c, add the number of triples entirely within the group, and the number of pairs from the group combined with any strictly smaller stick.
- Sum these contributions across every distinct exponent value to get the final answer.

---

## 9. Optimized Solution

### Dry run for exponents 3, 2, 1, 3

Processing exponent 1 first, with count 1 and no smaller sticks, contributes 0. Processing exponent 2, with count 1 and 1 smaller stick, still contributes 0, since a group of size 1 has no pairs. Processing exponent 3, with count 2 and 2 smaller sticks, contributes 0 triples within the group, plus 1 pair times 2 smaller sticks, giving 2. Summing gives a total of 2, matching the expected output.

### Why This Works

Since a valid triple always needs its two largest sticks to share the same exponent, grouping by exponent and processing values from smallest to largest lets us directly count, for each group, both the triples fully contained within it and the pairs from it combined with any already processed, strictly smaller stick, covering every valid triple exactly once.

![Grouping by exponent and applying a small combination formula to each group directly counts every valid triple.](../images/cf-1922b-forming-triangles/1786228808312-535299668.png)

*Grouping by exponent and applying a small combination formula to each group directly counts every valid triple.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    for _ in range(t):
        n = int(data[idx]); idx += 1
        a = list(map(int, data[idx:idx + n])); idx += n

        counts = {}
        for v in a:
            counts[v] = counts.get(v, 0) + 1

        total = 0
        smaller_count = 0
        for v in sorted(counts.keys()):
            c = counts[v]
            # 3 sticks all sharing this exponent
            triples_within = c * (c - 1) * (c - 2) // 6
            # 2 sticks sharing this exponent, 1 strictly smaller stick
            pairs_with_smaller = (c * (c - 1) // 2) * smaller_count
            total += triples_within + pairs_with_smaller
            smaller_count += c

        out.append(str(total))

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            TreeMap<Integer, Long> counts = new TreeMap<>();
            for (int v : a) counts.merge(v, 1L, Long::sum);

            long total = 0;
            long smallerCount = 0;
            for (Map.Entry<Integer, Long> e : counts.entrySet()) {
                long c = e.getValue();
                long triplesWithin = c * (c - 1) * (c - 2) / 6;
                long pairsWithSmaller = (c * (c - 1) / 2) * smallerCount;
                total += triplesWithin + pairsWithSmaller;
                smallerCount += c;
            }

            sb.append(total).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        int n;
        cin >> n;
        vector<int> a(n);
        for (auto &v : a) cin >> v;

        map<int, long long> counts;
        for (int v : a) counts[v]++;

        long long total = 0;
        long long smallerCount = 0;
        for (auto& [v, c] : counts) {
            long long triplesWithin = c * (c - 1) * (c - 2) / 6;
            long long pairsWithSmaller = (c * (c - 1) / 2) * smallerCount;
            total += triplesWithin + pairsWithSmaller;
            smallerCount += c;
        }

        out += to_string(total) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already processes each distinct exponent value once, using only a small constant amount of arithmetic per group, which is already close to the minimum work needed, since every stick must be counted at least once toward its group. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every stick needs to be grouped by its exponent at least once, and the optimized method already achieves this with a single counting pass followed by one pass over the distinct exponent values.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every triple directly) | O(n cubed) | O(1) extra | Completely infeasible for n up to 300000, checks far more triples than necessary. |
| Optimized (grouping by exponent with combination formulas) | O(n log n) | O(n) | The expected answer, using grouping and simple counting formulas. |

---

## 12. Key Takeaways

The core idea is recognizing that powers of two grow so fast that a valid triangle can only form when the two largest sticks share the exact same exponent, which reduces the problem to grouping and simple combination counting.

### Common Mistakes

- Actually computing 2 raised to large exponents, which can produce enormous numbers and unnecessary overhead, when the exponents alone are enough to determine validity.
- Forgetting to include triples entirely within a single group, only counting pairs combined with a smaller stick.
- Processing exponent values out of order, which breaks the running count of strictly smaller sticks needed for the pair combination term.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n is less than 3 | No triple can be chosen at all, so the answer is always 0. |
| Every stick shares the same exponent | Every possible triple is valid, giving the full combination count of n choose 3. |
| Every stick has a distinct exponent | No valid triple exists at all, since no two sticks ever share the same exponent. |
| One exponent value dominates with a very large group size | The triples entirely within that group alone can contribute a very large portion of the total answer. |

### Interview Tips

This problem rewards recognizing a special numeric property, that powers of two make most triangle inequality checks trivially fail unless two sticks tie exactly. Explaining why a smaller and even a second smaller power of two can never reach a strictly larger power of two shows a sharp grasp of exponential growth.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking the actual triangle inequality directly, think about what special property powers of two have that most other numbers do not.  
> If they say what if the stick lengths were not powers of two, think about how the problem would then require a genuinely different, more general triangle counting approach.  
> If they say how would you handle very large exponents efficiently, think about why comparing the exponents themselves, rather than the actual lengths, avoids any overflow concerns entirely.

### Interview Follow up Questions

- How would the solution change if the stick lengths were an arbitrary sorted array of integers instead of powers of two?
- How would you count triples forming a triangle with a strictly larger area than some given threshold?
- Can you adapt this grouping approach to count valid quadruples forming some other geometric shape condition?

### Pattern Connections

- Any problem where a special numeric property, like exponential growth, reduces a general condition to a much simpler special case.
- Grouping and combination counting problems, where sorting or bucketing by value turns an expensive pairwise or triple check into a direct formula.
- Triangle inequality problems in general, often solved efficiently for sorted values using a two pointer or grouping technique.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting or grouping the exponent values, using O(n) space to store the counts.

---

## 13. Final Summary

- Pattern: grouping by value combined with combination counting.
- Core Idea: since stick lengths are powers of two, a valid triangle requires its two largest sticks to share the exact same exponent, reducing the count to a per group formula.
- Time: O(n log n) for the optimized method. O(n cubed) for the brute force method.
- Space: O(n) for the optimized method, O(1) extra for the brute force method.
- Most Important Observation: powers of two grow too fast for two smaller values to ever reach a strictly larger one, forcing the two largest chosen sticks to tie exactly.
- Interview Difficulty: intermediate, a clean example of using a numeric property to simplify a geometric counting problem.
- One line memory trick: two largest must tie, group by exponent, and count triples within plus pairs with anything smaller.

---

# Practice in the code editor

## Problem

You have n sticks, numbered from 1 to n. The length of the i-th stick is 2^(a_i), that is, 2 raised to the power a_i.

You want to choose exactly 3 sticks out of the given n sticks and form a non-degenerate triangle out of them, using the sticks as the sides of the triangle. A triangle is non-degenerate if its area is strictly greater than 0, which for side lengths x, y and z means x + y > z, x + z > y and y + z > x all hold.

Count the number of ways to choose exactly 3 sticks so that a non-degenerate triangle can be formed from them. The order in which the sticks are chosen does not matter: two ways are different only if they use different sets of stick indices, even if the stick lengths are equal.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the number of sticks. The second line contains n integers a_1, a_2, ..., a_n, where the length of stick i is 2^(a_i).

Output format: For each test case print one line with a single integer, the number of ways to choose 3 sticks that form a non-degenerate triangle. The answer can exceed 2^31, so use a 64 bit integer.

## Examples

**Example 1**

```
Input:  t = 1
n = 5, a = [0, 0, 0, 1, 1]
Output: 4
```

The lengths are [1, 1, 1, 2, 2]. The three sticks of length 1 form a triangle (1 way). Two sticks of length 2 with any stick of length 1 also work, since 1 + 2 > 2 (3 ways). Two sticks of length 1 with one of length 2 do not, since 1 + 1 = 2 is not greater than 2. The total is 1 + 3 = 4.
**Example 2**

```
Input:  t = 4
n = 7, a = [1, 1, 1, 1, 1, 1, 1]
n = 4, a = [3, 2, 1, 3]
n = 3, a = [1, 2, 3]
n = 1, a = [1]
Output: 35
2
0
0
```

In the first test all 7 sticks have length 2, so any 3 of them form an equilateral triangle: C(7, 3) = 35. In the second test the lengths are [8, 4, 2, 8], and only the two sticks of length 8 together with one other stick work, giving 2. In the third test the lengths 2, 4, 8 fail because 2 + 4 < 8. In the last test there are fewer than 3 sticks.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 3 * 10^5`
- `0 <= a_i <= n`
- `The sum of n over all test cases does not exceed 3 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Since stick lengths are powers of two, a valid triangle requires its two largest sticks to share the exact same exponent.

</details>

<details><summary>Hint 2</summary>

Group sticks by exponent value, and process the groups from smallest to largest exponent.

</details>

<details><summary>Hint 3</summary>

For a group of size c with 'smaller' sticks counted so far, add C(c,3) + C(c,2) * smaller to the answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // Group by exponent, sum C(c,3) + C(c,2) * smaller_count for each group in increasing order.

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

        // Write your solution here.
        // Group by exponent, sum C(c,3) + C(c,2) * smaller_count for each group in increasing order.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1

    # Write your solution here.
    # Group by exponent, sum C(c,3) + C(c,2) * smaller_count for each group in increasing order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Group by exponent, sum C(c,3) + C(c,2) * smaller_count for each group in increasing order.

```

## Sample test cases

**Test 1**

Input:

```
4
7
1 1 1 1 1 1 1
4
3 2 1 3
3
1 2 3
1
1
```

Expected output:

```
35
2
0
0
```

