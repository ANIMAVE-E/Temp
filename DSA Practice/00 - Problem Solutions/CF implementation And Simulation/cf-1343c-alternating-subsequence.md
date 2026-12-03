# Alternating Subsequence

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: greedy, arrays, implementation · Category: CF implementation And Simulation

> Finding the maximum sum among all longest alternating sign subsequences, using a single pass over same-sign stretches.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1343c-alternating-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1343c-alternating-subsequence

## 1. Problem Statement

We are given an array of n numbers, none of them zero, each either positive or negative. We need to choose a subsequence where the sign alternates between consecutive elements, like positive, negative, positive, and so on, and this subsequence must be as long as possible. Among every subsequence that reaches this maximum possible length, we need the one with the largest possible sum of its elements.

![Among all longest alternating sign subsequences, we want the one with the maximum total sum.](../images/cf-1343c-alternating-subsequence/1786229408486-261661712.png)

*Among all longest alternating sign subsequences, we want the one with the maximum total sum.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum sum among all alternating sign subsequences of maximum possible length. |
| Input | An integer t for the number of test cases, then for each test case an integer n followed by n nonzero integers. |
| Output | For each test case, print the maximum sum described above. |
| Constraints | n is up to 200000, each element's absolute value is up to one billion, and the sum of n across all test cases is at most 200000. |
| Requirements | The subsequence must alternate in sign, and among the longest such subsequences, we want the largest possible sum. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy selection within maximal same-sign runs. |
| Difficulty | Intermediate |
| Tags | Greedy, Arrays, Implementation |
| Interview Focus | Recognizing that consecutive same-sign elements can only ever contribute one element to an alternating subsequence, so only the best one from each group matters. |

---

## 3. Understand the Problem

Think of the array as broken into maximal stretches where every number has the same sign, one stretch of positives, then a stretch of negatives, then positives again, and so on. Since an alternating subsequence can never contain two numbers of the same sign next to each other, at most one number can be picked from each such stretch. Picking exactly one from every stretch already gives the longest possible alternating subsequence, since skipping a stretch entirely would only make it shorter. So the only real decision left is which single number to pick from each stretch, and picking the largest one in that stretch maximizes the sum without affecting the length at all.

> **A Simple Way to Picture This**
> 
> Picture the array split into colored blocks, a red block for negatives, a blue block for positives, alternating one after another. From every block, you must take exactly one number to keep the chain as long as possible, and naturally you should take the biggest number sitting in that block.

---

## 4. Understand with Examples

### Example: 1 2 3 -1 -2

The array splits into two stretches, a positive stretch of 1, 2, 3, and a negative stretch of -1, -2. The best number in the positive stretch is 3, and the best number in the negative stretch is -1, since -1 is larger than -2. Taking one from each gives 3 plus -1, which is 2.

![Taking the largest value from each same-sign stretch gives 3 and -1, summing to 2.](../images/cf-1343c-alternating-subsequence/1786229410545-935927310.png)

*Taking the largest value from each same-sign stretch gives 3 and -1, summing to 2.*

### Example: -2 8 3 8 -4 -15 5 -2 -3 1

This array has six alternating stretches: -2 alone, then 8, 3, 8 together, then -4, -15 together, then 5 alone, then -2, -3 together, then 1 alone. Picking the best from each stretch gives -2, 8, -4, 5, -2, 1, which sums to 6.

![Six alternating stretches, each contributing its own largest value to the final sum.](../images/cf-1343c-alternating-subsequence/1786229412474-842183517.png)

*Six alternating stretches, each contributing its own largest value to the final sum.*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A maximal stretch of same-sign numbers can contribute at most one number to any alternating subsequence, since two numbers from the same stretch would sit next to each other with the same sign.  
>   
> Observation 2: Taking exactly one number from every stretch always gives the maximum possible length, since there is no way to get a longer alternating subsequence than one element per stretch.  
>   
> Observation 3: Once the length is fixed at one element per stretch, the sum is maximized independently within each stretch, by picking that stretch's largest value.  
>   
> Observation 4: This means the choices in different stretches do not affect each other at all, so a single left to right scan is enough.

![Length is fixed by the number of stretches, so only the sum needs optimizing, one stretch at a time.](../images/cf-1343c-alternating-subsequence/1786229414235-406567692.png)

*Length is fixed by the number of stretches, so only the sum needs optimizing, one stretch at a time.*

This means the whole problem reduces to scanning the array once, tracking the current same-sign stretch, and adding its maximum value to a running total whenever the sign changes.

---

## 6. Brute Force Solution

A much slower way to think about this is to actually generate every possible subsequence of the array, check which ones alternate in sign, and among the longest of those, find the one with the maximum sum.

### Step by step algorithm

- Generate every possible subsequence of the array by choosing, for each element, whether to include it or not.
- Filter out any subsequence whose signs do not alternate.
- Among the remaining subsequences, find the maximum length.
- Among those with the maximum length, find the one with the maximum sum.

![Every possible subset of the array is generated and checked, which grows exponentially with n.](../images/cf-1343c-alternating-subsequence/1786229415835-809836347.png)

*Every possible subset of the array is generated and checked, which grows exponentially with n.*

**python**

```python
import itertools


def is_alternating(sub):
    for i in range(1, len(sub)):
        if (sub[i] > 0) == (sub[i - 1] > 0):
            return False
    return True


def solve_small(a):
    n = len(a)
    best_len = 0
    best_sum = float("-inf")
    # try every possible subsequence, only feasible for very small n
    for mask in range(1 << n):
        sub = [a[i] for i in range(n) if (mask >> i) & 1]
        if not sub or not is_alternating(sub):
            continue
        if len(sub) > best_len or (len(sub) == best_len and sum(sub) > best_sum):
            best_len = len(sub)
            best_sum = sum(sub)
    return best_sum


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))
        out.append(str(solve_small(a)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Brute force enumeration of every subsequence is exponential and only
// shown conceptually here, since it cannot handle n up to 200000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every subset of the array and check
        // which alternating subsequences have the maximum length and sum.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Brute force enumeration of every subsequence is exponential and only
// shown conceptually here, since it cannot handle n up to 200000.
int main() {
    // A real brute force would try every subset of the array and check
    // which alternating subsequences have the maximum length and sum.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Generating every subset only works for very small arrays, since the number of subsets doubles with every additional element.
- Checking alternation after generating each subsequence repeats a lot of work that a single pass could handle directly.
- This approach does not scale to n up to 200000, which is the actual constraint in this problem.

---

## 7. Analyze the Brute Force

This method is correct on tiny inputs, since it genuinely examines every possible subsequence and picks the best valid one.

> **Time and Space Complexity**
> 
> Time: O(2 to the power n times n), since there are 2 to the power n subsets and checking each one takes O(n) time.  
> Space: O(n), for building and checking each candidate subsequence.

With n up to 200000, this approach would never finish, since the number of subsets grows far too fast to enumerate directly.

---

## 8. Optimize the Solution

Instead of generating subsequences, we scan the array once from left to right, tracking the current maximal same-sign stretch. Whenever we detect that the sign has changed, we know the previous stretch has ended, so we add its largest value to our running total and start tracking a new stretch.

- Walk through the array while tracking the sign of the current stretch and the largest value seen in it so far.
- As long as the next element has the same sign as the current stretch, update the largest value if needed.
- As soon as the sign changes, add the largest value of the finished stretch to the running total, then start a fresh stretch.
- After the scan finishes, add the last stretch's largest value too, since it never got closed by a sign change.

---

## 9. Optimized Solution

### Dry run for 1 2 3 -1 -2

Starting at 1, the stretch is positive with a current best of 1. Seeing 2 and then 3 updates the best to 3, since both are positive and larger. Seeing -1 signals a sign change, so 3 gets added to the total, and a new negative stretch starts with best -1. Seeing -2 stays negative and does not beat -1, so the stretch continues. At the end, -1 gets added too, giving a total of 3 plus -1, which is 2.

### Why This Works

Since only one element can be taken from each same-sign stretch without breaking alternation, and taking one element from every stretch already achieves the longest possible subsequence, the only remaining choice is which element to take from each stretch. Taking the maximum in every stretch clearly maximizes the total sum, since each stretch's choice is completely independent of every other stretch's choice.

![A single left to right scan tracks the current stretch and adds its maximum whenever the sign changes.](../images/cf-1343c-alternating-subsequence/1786229417535-63710554.png)

*A single left to right scan tracks the current stretch and adds its maximum whenever the sign changes.*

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

        total = 0
        i = 0
        while i < n:
            sign_positive = a[i] > 0
            best = a[i]
            while i < n and (a[i] > 0) == sign_positive:
                if a[i] > best:
                    best = a[i]
                i += 1
            total += best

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
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

            long total = 0;
            int i = 0;
            while (i < n) {
                boolean signPositive = a[i] > 0;
                long best = a[i];
                while (i < n && (a[i] > 0) == signPositive) {
                    if (a[i] > best) best = a[i];
                    i++;
                }
                total += best;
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
        vector<long long> a(n);
        for (auto &x : a) cin >> x;

        long long total = 0;
        int i = 0;
        while (i < n) {
            bool signPositive = a[i] > 0;
            long long best = a[i];
            while (i < n && (a[i] > 0) == signPositive) {
                best = max(best, a[i]);
                i++;
            }
            total += best;
        }
        out += to_string(total) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already processes each element exactly once, and every element is looked at a constant number of times, so there is no algorithmic work left to remove. Reading all input at once and building the output as a single string before printing can help with speed in practice, especially with the sum of n reaching 200000 across many test cases, but the underlying algorithm is already optimal.

> **Why There Is Nothing Left to Improve**
> 
> Every element must be examined at least once to know its sign and value, and the single pass here already does exactly that, with no repeated work of any kind.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (enumerate all subsequences) | O(2 to the power n times n) | O(n) | Only works for tiny arrays, completely infeasible for n up to 200000. |
| Optimized (single pass over same-sign stretches) | O(n) | O(1) extra | The expected answer, a single scan that tracks the current stretch's maximum. |

---

## 12. Key Takeaways

The core idea is realizing that the longest alternating subsequence always takes exactly one element from every maximal same-sign stretch, which turns the sum maximization into a series of independent per-stretch choices.

### Common Mistakes

- Trying to track both length and sum with a more complicated dynamic programming setup, when a simple single pass already gives the optimal answer.
- Forgetting to add the very last stretch's maximum after the scan ends, since it is never closed by a following sign change.
- Using a 32 bit integer type in languages with fixed size integers, when the sum of large values can exceed that range.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The entire array has the same sign | Only one stretch exists, and the answer is simply the maximum value in the whole array. |
| The array already alternates perfectly | Every element is its own stretch, so the answer is just the sum of the whole array. |
| Single element array | The answer is just that one element, since it forms a stretch of its own. |
| Very large positive and negative values mixed | The running total should use a wide enough integer type to avoid overflow. |

### Interview Tips

This problem is a good test of whether a candidate can simplify a length and sum optimization into a series of independent local choices. Explaining clearly why exactly one element per stretch is both necessary and sufficient for the maximum length shows strong reasoning before any code is written.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking every subsequence, think about breaking the array into same-sign stretches first.  
> If they say what if we only cared about length, not sum, think about how the answer would simply be the number of stretches.  
> If they say what if we wanted the minimum sum instead, think about how the same stretch based approach would apply, just picking the smallest value from each stretch instead of the largest.

### Interview Follow up Questions

- How would you find the actual subsequence itself, not just its sum?
- How would the solution change if we wanted the minimum possible sum among the longest alternating subsequences?
- Could you solve this using dynamic programming, and how would that approach compare to the greedy scan?

### Pattern Connections

- Any problem where consecutive elements sharing a property, like sign, can be grouped and only one representative chosen from each group.
- Greedy problems where a length constrained choice can be decomposed into independent per group decisions.
- Run length style scanning problems, where detecting a change in some property marks the boundary of a segment.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, a single scan that tracks the current same-sign stretch and its maximum value.

---

## 13. Final Summary

- Pattern: greedy selection of the maximum value within each maximal same-sign stretch.
- Core Idea: an alternating subsequence takes exactly one element per same-sign stretch, so picking the largest in each stretch maximizes the sum without changing the length.
- Time: O(n) for the optimized method. O(2 to the power n times n) for the brute force method.
- Space: O(1) extra for the optimized method, O(n) for the brute force method.
- Most Important Observation: the length of the answer is already fixed by the number of same-sign stretches, so only the sum needs optimizing.
- Interview Difficulty: intermediate, a clean example of decomposing an optimization into independent local choices.
- One line memory trick: one stretch, one best value, add it up as you scan.

---

# Practice in the code editor

## Problem

Recall that a sequence b is a subsequence of a sequence a if b can be derived from a by removing zero or more elements without changing the order of the remaining elements. For example, if a = [1,2,1,3,1,2,1], then [1,1,1,1], [3] and [1,2,1,3,1,2,1] are subsequences, but [3,2,3] and [1,1,1,1,2] are not.

You are given a sequence a of n positive and negative elements (there are no zeros). Your task is to choose a maximum by size (length) alternating subsequence of the given sequence, that is, a subsequence in which the sign of each next element is the opposite of the sign of the current one, like positive-negative-positive and so on, or negative-positive-negative and so on.

Among all such longest alternating subsequences, choose one with the maximum sum of elements. In other words, if the maximum length of an alternating subsequence is k, find the maximum sum of elements of an alternating subsequence of length k.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each test case takes two lines: the first contains n, and the second contains n non-zero integers a_1, a_2, ..., a_n separated by spaces.

Output format: for each test case print one line with the maximum sum of a longest alternating subsequence.

## Examples

**Example 1**

```
Input:  t = 4, arrays = [[1,2,3,-1,-2], [-1,-2,-1,-3], [-2,8,3,8,-4,-15,5,-2,-3,1], [1,-1000000000,1,-1000000000,1,-1000000000]]
Output: 2
-1
6
-2999999997
```

Test 1: the longest alternating length is 2; taking the largest positive 3 and the largest negative -1 gives 2. Test 2: all elements are negative, so the length is 1 and the best choice is -1. Test 3: one element from each block of equal signs, choosing the maximum in each block: -2 + 8 - 4 + 5 - 2 + 1 = 6. Test 4: the whole array alternates, so its sum 3 - 3000000000 = -2999999997 is the answer.
**Example 2**

```
Input:  t = 1, arrays = [[-1,2,-3,4]]
Output: 2
```

The whole array alternates in sign, so it must be taken completely: -1 + 2 - 3 + 4 = 2.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `-10^9 <= a_i <= 10^9, a_i != 0`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Break the array into maximal stretches where every element shares the same sign.

</details>

<details><summary>Hint 2</summary>

At most one element can be taken from each stretch without breaking alternation.

</details>

<details><summary>Hint 3</summary>

Taking the maximum value from each stretch gives both the longest length and the largest possible sum.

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
    // Scan each test case once, tracking the max value in the current same-sign stretch.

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
        // Scan each test case once, tracking the max value in the current same-sign stretch.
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
    # Scan each test case once, tracking the max value in the current same-sign stretch.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Scan each test case once, tracking the max value in the current same-sign stretch.

```

## Sample test cases

**Test 1**

Input:

```
4
5
1 2 3 -1 -2
4
-1 -2 -1 -3
10
-2 8 3 8 -4 -15 5 -2 -3 1
6
1 -1000000000 1 -1000000000 1 -1000000000
```

Expected output:

```
2
-1
6
-2999999997
```

