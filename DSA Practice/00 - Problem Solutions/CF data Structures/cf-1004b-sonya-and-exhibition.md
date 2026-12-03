# Sonya and Exhibition

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: constructive-algorithms, greedy, implementation, math · Category: CF data Structures

> Arranging roses and lilies so that every possible viewing segment reaches the maximum possible beauty at once, using a simple alternating construction.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1004b-sonya-and-exhibition  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1004b-sonya-and-exhibition

## 1. Problem Statement

Sonya is arranging flowers for an exhibition using only roses and lilies. There are n positions in a row, and each position must hold exactly one flower, either a rose marked as 0 or a lily marked as 1. There are m visitors, and each visitor views a specific segment of the row given by a range from l to r. The beauty of a segment is defined as the number of roses in it multiplied by the number of lilies in it. We need to choose an arrangement of flowers that maximizes the total beauty summed across all m visitors.

![Each visitor views one segment, and its beauty is the product of the rose count and lily count inside it.](../images/cf-1004b-sonya-and-exhibition/1786228790672-11371591.png)

*Each visitor views one segment, and its beauty is the product of the rose count and lily count inside it.*

| Field | Detail |
|---|---|
| Problem Summary | Arrange n flowers as roses or lilies to maximize the total beauty (roses times lilies) summed across m given segments. |
| Input | First line has n and m. Each of the next m lines has a segment given by l and r. |
| Output | A string of n characters, 0 for rose and 1 for lily, describing one arrangement achieving the maximum total beauty. |
| Constraints | 1 <= n, m <= 1000, and 1 <= l <= r <= n for every segment. |
| Requirements | Any arrangement achieving the maximum total beauty is accepted, since multiple correct answers can exist. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive greedy insight based on balancing counts inside every window at once. |
| Difficulty | Beginner to Intermediate |
| Tags | Constructive Algorithms, Greedy, Implementation, Math |
| Interview Focus | Recognizing that a single, simple, query independent arrangement can simultaneously be optimal for every possible segment, removing the need to even look at the queries. |

---

## 3. Understand the Problem

For any segment of length k, if it contains a roses and b lilies, then a plus b always equals k. Among all the ways to split a fixed total k into two non negative integers, the product a times b is largest exactly when a and b are as close to each other as possible. This is a simple and well known fact about products with a fixed sum. The real challenge here is that we are not choosing a and b independently for one segment. We are choosing a single arrangement of flowers for the entire row, and it needs to behave well for every one of the m segments simultaneously, since each segment is just a different window into the same underlying arrangement.

> **A Simple Way to Picture This**
> 
> Picture laying out coins along a row, where each coin is either heads or tails. If you place heads and tails strictly alternating, then no matter which contiguous stretch of coins you look at, the number of heads and the number of tails in that stretch can never differ by more than one. That single property, staying balanced everywhere at once, is exactly what makes one arrangement good for every possible segment.

---

## 4. Understand with Examples

### Example: comparing two arrangements on the same segment

Consider the segment 0, 1, 1, which has 1 rose and 2 lilies, giving a beauty of 1 times 2 equals 2. Now compare it with the segment 0, 1, 0, which has 2 roses and 1 lily, giving a beauty of 2 times 1 equals 2 as well. Both arrangements give the same beauty for this particular length 3 segment, because 1 and 2 are the closest possible split of 3, in either order.

![Different arrangements of the same length can still reach the same maximum beauty, as long as the counts stay balanced.](../images/cf-1004b-sonya-and-exhibition/1786228797037-914626503.png)

*Different arrangements of the same length can still reach the same maximum beauty, as long as the counts stay balanced.*

### Example: why balance must hold everywhere, not just once

If an arrangement keeps the counts of roses and lilies balanced within every single window, then it automatically reaches the best possible beauty for every segment, no matter which specific ranges the m visitors happen to choose. This is why the queries themselves end up not mattering at all once such an arrangement is found.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for a segment of fixed length k, splitting it into a roses and b lilies with a plus b equal to k gives the largest product a times b exactly when a and b are as close together as possible.  
>   
> Observation 2: this balance condition needs to hold for every possible segment length and starting position at once, since the m queries can be any set of ranges.  
>   
> Observation 3: a strictly alternating arrangement of roses and lilies guarantees that any contiguous window has counts differing by at most one, which is exactly the balance condition needed.  
>   
> Observation 4: since this single arrangement already reaches the theoretical maximum beauty for every possible segment individually, it is automatically optimal for any specific set of m segments, without ever needing to look at where those segments actually are.

![Balancing the counts inside every possible window at once is exactly what a strictly alternating arrangement guarantees.](../images/cf-1004b-sonya-and-exhibition/1786228809285-494298447.png)

*Balancing the counts inside every possible window at once is exactly what a strictly alternating arrangement guarantees.*

This turns the problem from something that looks query dependent into a single, fixed construction that works no matter what the queries are.

---

## 6. Brute Force Solution

A more direct but extremely slow way to think about this is to try every possible arrangement of roses and lilies, score each one by actually summing the beauty across all m given segments, and keep whichever arrangement scores the highest.

### Step by step algorithm

- Generate every possible binary string of length n, representing every possible arrangement of roses and lilies.
- For each arrangement, loop through all m segments and compute the beauty of each one.
- Sum the beauty values for the current arrangement to get its total score.
- Keep track of the arrangement with the highest total score seen so far, and print it at the end.

![Searching over every possible arrangement and scoring it against all queries directly finds the best answer, but far too slowly.](../images/cf-1004b-sonya-and-exhibition/1786228824941-928619785.png)

*Searching over every possible arrangement and scoring it against all queries directly finds the best answer, but far too slowly.*

**python**

```python
def score(s, queries):
    total = 0
    for l, r in queries:
        seg = s[l - 1:r]
        c0 = seg.count('0')
        c1 = seg.count('1')
        total += c0 * c1
    return total


def main():
    n, m = map(int, input().split())
    queries = [tuple(map(int, input().split())) for _ in range(m)]

    # trying every possible arrangement of length n and scoring each one
    # only works for very small n, since there are 2^n arrangements
    best_s, best_score = None, -1
    for mask in range(1 << n):
        s = ''.join(str((mask >> i) & 1) for i in range(n))
        sc = score(s, queries)
        if sc > best_score:
            best_score, best_s = sc, s

    print(best_s)


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every one of the 2^n arrangements and scoring each against all
// m queries is only feasible for very small n, and is shown conceptually
// here as the naive baseline before the constant time pattern insight.
public class Main {
    public static void main(String[] args) {
        // A real brute force would enumerate every binary string of length n,
        // score it against every query, and keep the best one.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Trying every one of the 2^n arrangements and scoring each against all
// m queries is only feasible for very small n, and is shown conceptually
// here as the naive baseline before the constant time pattern insight.
int main() {
    // A real brute force would enumerate every binary string of length n,
    // score it against every query, and keep the best one.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every arrangement and scoring it directly against the actual queries matches the problem statement exactly, making correctness obvious.
- There are 2 to the power n possible arrangements, which is only realistic for very small values of n.
- Scoring a single arrangement against all m queries also takes extra time on top of the exponential search itself.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely considers every possible arrangement and measures its real total beauty against the given queries.

> **Time and Space Complexity**
> 
> Time: O(2 raised to n times m times n), since every one of the 2 raised to n arrangements is scored against all m segments.  
> Space: O(n), to store the current arrangement being tested.

With n allowed up to 1000, this exponential search is far too slow to ever finish, so it only serves to confirm what a good arrangement should look like on tiny cases.

---

## 8. Optimize the Solution

Instead of searching for an arrangement that happens to work well for the specific queries given, we construct one single arrangement that is provably optimal for every possible segment at once, which means the actual queries never need to be inspected at all beyond reading them from the input.

- Read n and m, along with the m query ranges, without using their values for anything beyond input parsing.
- Build a string of length n where positions alternate between rose and lily, starting with either one.
- Print this single alternating arrangement as the final answer.

---

## 9. Optimized Solution

### Dry run on a small case

For n equal to 5, the alternating arrangement is 0, 1, 0, 1, 0. Checking the segment from position 1 to position 3 gives 0, 1, 0, which has 2 roses and 1 lily, a beauty of 2. Checking the segment from position 2 to position 4 gives 1, 0, 1, which has 1 rose and 2 lilies, also a beauty of 2. Every possible segment of this arrangement reaches the best beauty available for its own length, so any combination of visitor queries automatically receives the maximum possible total.

### Why This Works

Since a strictly alternating sequence never repeats the same flower type twice in a row, any contiguous window of it can have its two counts differ by at most one, which is precisely the condition needed to maximize the product of those two counts for that window's length. Because this holds for literally every possible window simultaneously, it also holds for whichever specific m segments the visitors happen to choose, so the queries can be safely ignored once this single construction is known.

![An alternating arrangement keeps every possible window balanced at once, so no query can ever do better.](../images/cf-1004b-sonya-and-exhibition/1786228844283-809300094.png)

*An alternating arrangement keeps every possible window balanced at once, so no query can ever do better.*

### Code walkthrough

**python**

```python
def main():
    n, m = map(int, input().split())
    for _ in range(m):
        input()  # the queries never actually change the answer

    result = ''.join('0' if i % 2 == 0 else '1' for i in range(n))
    print(result)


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
        int m = sc.nextInt();
        for (int i = 0; i < m; i++) { sc.nextInt(); sc.nextInt(); }

        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < n; i++) sb.append(i % 2 == 0 ? '0' : '1');
        System.out.println(sb.toString());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    for (int i = 0; i < m; i++) { int l, r; cin >> l >> r; }

    string result(n, '0');
    for (int i = 1; i < n; i += 2) result[i] = '1';
    cout << result << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Building the alternating arrangement already takes time proportional only to n, which is the minimum possible since the answer itself has n characters that must be produced. There is no meaningful way to go faster than reading n and writing n characters.

> **Why There Is Nothing Left to Improve**
> 
> The final answer is a string of length n, so producing it necessarily takes at least O(n) time and space, which the alternating construction already achieves exactly.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search every arrangement) | O(2^n times m times n) | O(n) | Only useful for confirming correctness on tiny cases, far too slow for the real constraints. |
| Optimized (alternating construction) | O(n + m) | O(n) | The expected answer, a single query independent construction. |

---

## 12. Key Takeaways

The core idea is that maximizing a product with a fixed sum always favors balance, and a strictly alternating arrangement achieves that balance inside every possible window at the same time, which makes the specific queries irrelevant.

### Common Mistakes

- Trying to design an arrangement based on the specific queries given, when a single fixed pattern already works for any possible set of queries.
- Forgetting that both starting choices, beginning with a rose or beginning with a lily, are equally valid answers.
- Miscounting that an alternating sequence keeps counts within one of each other for every window length, not just even lengths.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equal to 1 | Every segment has length 1, so beauty is always 0 regardless of the single flower chosen. |
| A query covering the entire row | The alternating arrangement still gives the best possible balance for this full length segment too. |
| Many overlapping queries | Since every window is already individually optimal, overlapping queries never conflict with each other. |
| m much smaller or larger relative to n | The construction time depends only on n, so it stays efficient regardless of how many queries are given. |

### Interview Tips

This problem is a strong example of recognizing when a problem that looks query dependent actually has a single universal answer. Explaining why balance inside every window follows from strict alternation, and why that implies optimality for any query set, demonstrates strong mathematical reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do the queries actually affect the answer, think about whether a single arrangement could already be optimal for every possible segment, making the queries irrelevant.  
> If they say why does balance maximize the product, think about how a product with a fixed sum grows fastest as the two parts move closer together.  
> If they say what changes if there were three flower types instead of two, think about whether balance across three fixed proportions can still be captured by a repeating pattern.

### Interview Follow up Questions

- How would you prove that no other arrangement can ever beat the alternating one, for any possible set of queries?
- How would the approach change if the beauty function used a sum instead of a product?
- What if the exhibition allowed three types of flowers instead of two?

### Pattern Connections

- Any problem where maximizing or minimizing a product with a fixed sum benefits from keeping the two parts as balanced as possible.
- Constructive problems where a single fixed pattern turns out to satisfy many different constraints simultaneously.
- Problems where recognizing that certain input values do not actually affect the final answer simplifies the whole solution.

> **Complexity Summary**
> 
> The optimized method runs in O(n + m) time, reading the input and producing the alternating arrangement directly, using O(n) space for the resulting string.

---

## 13. Final Summary

- Pattern: constructive greedy insight based on balancing counts inside every window at once.
- Core Idea: since a product with a fixed sum is largest when its two parts are balanced, and a strictly alternating arrangement keeps every window balanced simultaneously, this single pattern is optimal for any set of queries.
- Time: O(n + m) for the optimized method, O(2^n times m times n) for the brute force method.
- Space: O(n) for both methods, to store the arrangement.
- Most Important Observation: the specific queries never actually influence the best possible arrangement, since one universal pattern already dominates every window at once.
- Interview Difficulty: beginner to intermediate, a clean example of turning an apparently query dependent problem into a query independent construction.
- One line memory trick: alternate roses and lilies, since balance everywhere beats guessing from the queries.

---

# Practice in the code editor

## Problem

Sonya decided to organize an exhibition of flowers. Since the girl likes only roses and lilies, only these two kinds of flowers will be in the exhibition.

There are n positions in a row, and each position must contain exactly one flower: a rose or a lily. Exactly m people will visit the exhibition, and the i-th visitor will look at all flowers from position l_i to position r_i inclusive. Each segment has a beauty equal to the number of roses in it multiplied by the number of lilies in it.

Sonya wants to place the flowers so that the sum of beauties of all m visited segments is as large as possible.

Write a rose as the character 0 and a lily as the character 1. In the original problem any optimal arrangement is accepted. This version expects one fixed answer: the alternating arrangement 0101..., where position i holds 0 when i is odd and 1 when i is even. This arrangement is always optimal, because in it every segment contains roses and lilies in counts that differ by at most one, which maximizes the beauty of every segment at the same time.

Input format: The first line contains two integers n and m. Each of the next m lines contains two integers l_i and r_i, the segment seen by the i-th visitor.

Output format: Print a string of n characters, each 0 or 1, the arrangement described above.

## Examples

**Example 1**

```
Input:  n = 5, segments = [[1,3],[2,4],[2,5]]
Output: 01010
```

For 01010 the segment [1,3] is 010 with beauty 2 * 1 = 2, the segment [2,4] is 101 with beauty 1 * 2 = 2, and [2,5] is 1010 with beauty 2 * 2 = 4. The total 8 is the maximum possible.
**Example 2**

```
Input:  n = 6, segments = [[5,6],[1,4],[4,6]]
Output: 010101
```

For 010101 the beauties are 1 (segment 01), 4 (segment 0101) and 2 (segment 101), total 7, which is the maximum.
**Example 3**

```
Input:  n = 1, segments = [[1,1]]
Output: 0
```

A single flower always gives beauty 0. The alternating arrangement of length 1 is 0.

## Constraints

- `1 <= n, m <= 1000`
- `1 <= l_i <= r_i <= n`

## Hints

<details><summary>Hint 1</summary>

For a fixed segment length k, splitting into a and b with a+b=k maximizes a*b when a and b are as close as possible.

</details>

<details><summary>Hint 2</summary>

A strictly alternating arrangement keeps the counts in any window differing by at most 1, which is exactly this balance condition.

</details>

<details><summary>Hint 3</summary>

Since this holds for every possible window, the specific queries never need to be inspected: just output an alternating string.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    for (int i = 0; i < m; i++) { int l, r; cin >> l >> r; }

    // Write your solution here.
    // Output an alternating string of '0' and '1' of length n.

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
        int m = sc.nextInt();
        for (int i = 0; i < m; i++) { sc.nextInt(); sc.nextInt(); }

        // Write your solution here.
        // Output an alternating string of '0' and '1' of length n.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    for _ in range(m):
        input()

    # Write your solution here.
    # Output an alternating string of '0' and '1' of length n.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);

// Write your solution here.
// Output an alternating string of '0' and '1' of length n.

```

## Sample test cases

**Test 1**

Input:

```
5 3
1 3
2 4
2 5
```

Expected output:

```
01010
```
**Test 2**

Input:

```
6 3
5 6
1 4
4 6
```

Expected output:

```
010101
```

