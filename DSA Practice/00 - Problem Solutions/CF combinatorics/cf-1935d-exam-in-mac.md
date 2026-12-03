# Exam in MAC

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: combinatorics, inclusion-exclusion, math · Category: CF combinatorics

> Counting pairs whose sum and difference both avoid a given set, using direct formulas combined through inclusion-exclusion.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1935d-exam-in-mac  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1935d-exam-in-mac

## 1. Problem Statement

We are given a set s of size n and an integer c. We need to count pairs of integers x and y with 0 at most x, x at most y, and y at most c, such that neither x plus y nor y minus x appears anywhere in the set s. This means both the sum and the difference of the chosen pair must avoid every value in the set.

![We count pairs whose sum and whose difference both stay outside the given set.](../images/cf-1935d-exam-in-mac/1786228797037-33083456.png)

*We count pairs whose sum and whose difference both stay outside the given set.*

| Field | Detail |
|---|---|
| Problem Summary | Count pairs 0 <= x <= y <= c such that neither x+y nor y-x is a member of the given set s. |
| Input | An integer t for the number of test cases, then for each test case two integers n and c, followed by a line of n strictly increasing integers, the set s. |
| Output | For each test case, print the count of valid pairs. |
| Constraints | n is up to 300000, c is up to one billion, every set element is between 0 and c, and the sum of n across test cases is at most 300000. |
| Requirements | Both the sum condition and the difference condition must hold simultaneously for a pair to be counted. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Inclusion-exclusion over two simultaneous exclusion conditions. |
| Difficulty | Advanced |
| Tags | Combinatorics, Inclusion-Exclusion, Math |
| Interview Focus | Recognizing that counting pairs excluded by each condition separately, then correcting for pairs excluded by both, replaces an impossibly large direct search. |

---

## 3. Understand the Problem

Since directly checking every pair up to a billion is impossible, we instead count the total number of pairs ignoring both conditions, then subtract the pairs that violate the sum condition, subtract the pairs that violate the difference condition, and add back the pairs that violate both conditions at once, since those got subtracted twice. For a fixed value in the set acting as a sum, we can directly compute how many pairs share that sum. For a fixed value acting as a difference, we can directly compute how many pairs share that difference. For pairs violating both at once, a specific sum value and a specific difference value together uniquely determine one exact pair, provided they share the same parity.

> **A Simple Way to Picture This**
> 
> Picture starting with every possible pair allowed by the boundary alone, then crossing out every pair whose sum happens to match a forbidden number, then separately crossing out every pair whose difference matches a forbidden number. Since some pairs get crossed out twice, once for each reason, you add those specific pairs back in once to correct the count.

---

## 4. Understand with Examples

### Example: s = 1, 2, 3, c = 3

The total number of pairs with x at most y at most 3 is 10. Among these, pairs whose sum lands on 1, 2, or 3 total 5, and pairs whose difference lands on 1, 2, or 3 total 6. Pairs violating both conditions at once, where the sum and difference are both in the set and share the same parity, total 4. Combining these with inclusion-exclusion gives 10 minus 5 minus 6 plus 4, which is 3, matching the expected output.

![Starting from the full pair count and correcting with inclusion-exclusion isolates exactly the valid pairs.](../images/cf-1935d-exam-in-mac/1786228808478-780576815.png)

*Starting from the full pair count and correcting with inclusion-exclusion isolates exactly the valid pairs.*

### Example: s = 0, 3, 5, 6, c = 6

Following the same process, the total pair count, the sum violation count, the difference violation count, and the both violation count are each computed directly from the set values, and combining them with inclusion-exclusion gives the expected output of 10 valid pairs.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The total number of pairs with 0 at most x at most y at most c follows a simple triangular counting formula, requiring no examination of the set at all.  
>   
> Observation 2: For a specific sum value v, every pair with that sum corresponds to choosing x from 0 up to half of v, giving a direct count without needing to check individual pairs.  
>   
> Observation 3: For a specific difference value d, every pair with that difference corresponds to choosing x from 0 up to c minus d, again a direct count.  
>   
> Observation 4: A pair violating both conditions at once is uniquely determined by a chosen sum value and a chosen difference value from the set, provided they share the same parity, letting this count be computed by grouping set values by parity.

![Direct formulas for total pairs, sum violations, difference violations, and both violations combine through inclusion-exclusion.](../images/cf-1935d-exam-in-mac/1786228821759-892212616.png)

*Direct formulas for total pairs, sum violations, difference violations, and both violations combine through inclusion-exclusion.*

This means the whole problem reduces to a handful of direct summations over the set, combined with one inclusion-exclusion formula.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible pair of x and y directly, checking both the sum and difference conditions for each one.

### Step by step algorithm

- Try every possible value of x from 0 to c.
- For each x, try every possible value of y from x to c.
- Check whether x plus y is absent from the set, and whether y minus x is absent from the set.
- Count every pair satisfying both conditions at once.

![Trying every possible pair directly is impossible once c reaches into the hundreds of millions or billions.](../images/cf-1935d-exam-in-mac/1786228837370-478334212.png)

*Trying every possible pair directly is impossible once c reaches into the hundreds of millions or billions.*

**python**

```python
def solve_small(c, s_set):
    count = 0
    for x in range(c + 1):
        for y in range(x, c + 1):
            if (x + y) not in s_set and (y - x) not in s_set:
                count += 1
    return count


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n, c = map(int, input().split())
        s = list(map(int, input().split()))
        out.append(str(solve_small(c, set(s))))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every pair x, y directly is only shown conceptually here,
// since c can be up to one billion, making this far too slow.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every pair with 0 <= x <= y <= c
        // and check whether x+y and y-x are both absent from the set.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every pair x, y directly is only shown conceptually here,
// since c can be up to one billion, making this far too slow.
int main() {
    // A real brute force would try every pair with 0 <= x <= y <= c
    // and check whether x+y and y-x are both absent from the set.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every pair directly matches the problem's definition exactly, making correctness easy to verify on tiny values of c.
- This requires examining a number of pairs proportional to c squared, which becomes astronomically large very quickly.
- With c up to one billion, this approach cannot possibly finish in any reasonable amount of time.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely examines every possible pair and checks both membership conditions directly.

> **Time and Space Complexity**
> 
> Time: O(c squared), since every pair up to c is checked directly.  
> Space: O(n), for storing the set to allow membership checks.

With c up to one billion, this quadratic approach is entirely infeasible, since the number of pairs to check would be far beyond any realistic computation.

---

## 8. Optimize the Solution

Instead of checking pairs directly, we compute the total pair count, the count of pairs violating each condition separately using direct formulas driven by the set values, and the count of pairs violating both conditions using a parity based grouping, then combine everything with inclusion-exclusion.

- Compute the total number of pairs with 0 at most x at most y at most c using the triangular counting formula.
- For every value in the set, compute how many pairs have that value as their sum, and add these counts together.
- For every value in the set, compute how many pairs have that value as their difference, and add these counts together.
- Group the set values by parity, and use a triangular formula within each parity group to count pairs violating both conditions at once, then combine everything using inclusion-exclusion.

---

## 9. Optimized Solution

### Dry run for s = 1, 2, 3, c = 3

The total pair count is 10. Summing sum violation counts for values 1, 2, and 3 gives 1, 2, and 2, totaling 5. Summing difference violation counts for the same values gives 3, 2, and 1, totaling 6. Grouping by parity, there is 1 even value and 2 odd values, giving both violation counts of 1 and 3, totaling 4. Combining gives 10 minus 5 minus 6 plus 4, which is 3, matching the expected output.

### Why This Works

Since the total count and each violation count can be computed directly from the set values without ever examining individual pairs, and inclusion-exclusion correctly accounts for pairs violating both conditions at once, this combination of direct formulas produces exactly the count of pairs that satisfy neither exclusion condition, which is precisely what the problem asks for.

![Direct formulas for total pairs and each type of violation, combined with inclusion-exclusion, replace an impossible direct search.](../images/cf-1935d-exam-in-mac/1786228845711-880976741.png)

*Direct formulas for total pairs and each type of violation, combined with inclusion-exclusion, replace an impossible direct search.*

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
        n = int(data[idx]); c = int(data[idx + 1]); idx += 2
        s = list(map(int, data[idx:idx + n])); idx += n

        # every pair with 0 <= x <= y <= c, ignoring both conditions
        total = (c + 1) * (c + 2) // 2

        # pairs whose sum x + y equals some value v in s
        sum_ruled_out = sum(v // 2 + 1 for v in s)

        # pairs whose difference y - x equals some value d in s
        diff_ruled_out = sum(c - d + 1 for d in s)

        # pairs ruled out by both at once: x+y = v and y-x = d, both in s,
        # requiring v >= d and v, d the same parity
        evens = sum(1 for v in s if v % 2 == 0)
        odds = n - evens
        both_ruled_out = evens * (evens + 1) // 2 + odds * (odds + 1) // 2

        answer = total - sum_ruled_out - diff_ruled_out + both_ruled_out
        out.append(str(answer))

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
            long c = sc.nextLong();
            long[] s = new long[n];
            for (int i = 0; i < n; i++) s[i] = sc.nextLong();

            long total = (c + 1) * (c + 2) / 2;

            long sumRuledOut = 0;
            long diffRuledOut = 0;
            long evens = 0;
            for (long v : s) {
                sumRuledOut += v / 2 + 1;
                diffRuledOut += c - v + 1;
                if (v % 2 == 0) evens++;
            }
            long odds = n - evens;
            long bothRuledOut = evens * (evens + 1) / 2 + odds * (odds + 1) / 2;

            long answer = total - sumRuledOut - diffRuledOut + bothRuledOut;
            sb.append(answer).append('\n');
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
        long long c;
        cin >> n >> c;
        vector<long long> s(n);
        for (auto& v : s) cin >> v;

        long long total = (c + 1) * (c + 2) / 2;

        long long sumRuledOut = 0, diffRuledOut = 0, evens = 0;
        for (long long v : s) {
            sumRuledOut += v / 2 + 1;
            diffRuledOut += c - v + 1;
            if (v % 2 == 0) evens++;
        }
        long long odds = n - evens;
        long long bothRuledOut = evens * (evens + 1) / 2 + odds * (odds + 1) / 2;

        long long answer = total - sumRuledOut - diffRuledOut + bothRuledOut;
        out += to_string(answer) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already computes every needed quantity using a single pass through the set values, combined with a handful of direct arithmetic formulas, which is already close to the minimum work needed, since every set value must be examined at least once. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every set value must contribute to both the sum violation count and the difference violation count at least once, and the optimized method already achieves this with a single pass through the set.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair directly) | O(c squared) | O(n) | Completely infeasible for c up to one billion. |
| Optimized (direct formulas with inclusion-exclusion) | O(n) | O(1) extra | The expected answer, using direct counting formulas combined through inclusion-exclusion. |

---

## 12. Key Takeaways

The core idea is recognizing that both exclusion conditions can be counted directly from the set values using simple formulas, and that inclusion-exclusion correctly reconciles pairs violating both conditions simultaneously.

### Common Mistakes

- Forgetting the inclusion-exclusion correction term entirely, which would undercount the final answer by double subtracting pairs that violate both conditions.
- Miscounting the both violation term by not correctly grouping set values by parity, since a valid sum and difference pair must share the same parity to produce integer coordinates.
- Using a fixed size integer type that overflows, since the final answer and intermediate totals can grow into the hundreds of quintillions for large c.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The set contains only the value 0 | Every pair with x equal to y gets excluded by the difference condition, since y minus x equals 0. |
| c is very large and the set is small | The total pair count dominates, and the violation counts remain a comparatively small correction. |
| Every set value shares the same parity | The both violation term concentrates entirely into a single triangular count, since the other parity group is empty. |
| The set contains the value c itself | This value can only ever be excluded as a sum, since a difference equal to c requires x equal to 0 and y equal to c specifically. |

### Interview Tips

This problem rewards recognizing that two separate exclusion conditions, each individually easy to count, require an inclusion-exclusion correction when combined. Explaining clearly why the both violation term depends on matching parity between a sum value and a difference value shows careful attention to the underlying arithmetic.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking every pair directly, think about whether each exclusion condition alone can be counted using a direct formula based on the set values.  
> If they say why do you need an inclusion-exclusion correction, think about which pairs might have been subtracted more than once by the two separate violation counts.  
> If they say why does parity matter for the both violation term, think about what equations relate a chosen sum and a chosen difference to the actual x and y values they represent.

### Interview Follow up Questions

- How would the solution change if the condition required x+y or y-x to be in the set, rather than requiring both to be absent?
- How would you count pairs where only one of the two conditions, not both, is violated?
- Can you adapt this inclusion-exclusion approach to handle three simultaneous exclusion conditions instead of two?

### Pattern Connections

- Any problem where multiple independent exclusion conditions need to be combined, a classic signal for inclusion-exclusion.
- Triangular counting problems in general, where a simple formula replaces enumerating pairs within a bounded range.
- Parity based grouping problems, where splitting values by even or odd unlocks a direct counting formula for combined conditions.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, using a single pass through the set combined with direct arithmetic formulas.

---

## 13. Final Summary

- Pattern: inclusion-exclusion over two simultaneous exclusion conditions.
- Core Idea: compute the total pair count and each violation count directly using formulas driven by the set values, then combine them with inclusion-exclusion.
- Time: O(n) for the optimized method. O(c squared) for the brute force method.
- Space: O(1) extra for the optimized method, O(n) for the brute force method.
- Most Important Observation: pairs violating both conditions at once are counted by grouping set values by parity, since a valid sum and difference pair must share the same parity.
- Interview Difficulty: advanced, a strong example of combining direct counting formulas through inclusion-exclusion.
- One line memory trick: total pairs, minus sum violations, minus difference violations, plus both violations grouped by parity.

---

# Practice in the code editor

## Problem

The Master's Assistance Center has announced an entrance exam with the following task.

You are given a set s of n non-negative integers and an integer c. Count the number of pairs of integers (x, y) such that all of the following hold:
- 0 <= x <= y <= c;
- x + y is not contained in the set s;
- y - x is not contained in the set s.

Pairs are ordered by the condition x <= y, so (x, y) and (y, x) are not counted twice; a pair with x = y is allowed.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains two integers n and c, the size of the set and the upper bound. The second line contains n distinct integers s_1, s_2, ..., s_n in strictly increasing order, the elements of the set.

Output format: For each test case print one line with a single integer, the number of suitable pairs. The answer can be close to 5 * 10^17, so use a 64 bit integer.

## Examples

**Example 1**

```
Input:  t = 8
n = 3, c = 3, s = [1, 2, 3]
n = 1, c = 179, s = [57]
n = 4, c = 6, s = [0, 3, 5, 6]
n = 1, c = 1, s = [1]
n = 5, c = 10, s = [0, 2, 4, 8, 10]
n = 5, c = 10, s = [1, 3, 5, 7, 9]
n = 4, c = 10, s = [2, 4, 6, 7]
n = 3, c = 1000000000, s = [228, 1337, 998244353]
Output: 3
16139
10
2
33
36
35
499999998999122959
```

Test 1: s = {1, 2, 3} and c = 3. The suitable pairs are (0, 0), (2, 2) and (3, 3): their sums 0, 4, 6 and differences 0 are not in s. Every other pair, such as (0, 1), (0, 2), (1, 1) or (1, 2), has a sum or a difference in s. The answer is 3.
Test 4: s = {1}, c = 1. The candidate pairs are (0, 0), (0, 1) and (1, 1). The pair (0, 1) fails because its sum 1 is in s. The pairs (0, 0) (sum 0, difference 0) and (1, 1) (sum 2, difference 0) are suitable, so the answer is 2.

## Constraints

- `1 <= t <= 2 * 10^4`
- `1 <= n <= 3 * 10^5`
- `1 <= c <= 10^9`
- `0 <= s_1 < s_2 < ... < s_n <= c`
- `The sum of n over all test cases does not exceed 3 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Total pairs with 0 <= x <= y <= c is (c+1)(c+2)/2.

</details>

<details><summary>Hint 2</summary>

For each v in s, pairs with x+y=v number floor(v/2)+1; for each d in s, pairs with y-x=d number c-d+1. Sum these separately.

</details>

<details><summary>Hint 3</summary>

Pairs violating both conditions need a sum value and a difference value from s sharing the same parity; group s by parity and use a triangular count within each group, then apply inclusion-exclusion.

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
    // total - sum(floor(v/2)+1) - sum(c-d+1) + (evens choose pairs + odds choose pairs).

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
        // total - sum(floor(v/2)+1) - sum(c-d+1) + (evens choose pairs + odds choose pairs).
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
    # total - sum(floor(v/2)+1) - sum(c-d+1) + (evens choose pairs + odds choose pairs).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// total - sum(floor(v/2)+1) - sum(c-d+1) + (evens choose pairs + odds choose pairs).

```

## Sample test cases

**Test 1**

Input:

```
8
3 3
1 2 3
1 179
57
4 6
0 3 5 6
1 1
1
5 10
0 2 4 8 10
5 10
1 3 5 7 9
4 10
2 4 6 7
3 1000000000
228 1337 998244353
```

Expected output:

```
3
16139
10
2
33
36
35
499999998999122959
```

