# Less or Equal

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: sorting, arrays, implementation · Category: CF implementation And Simulation

> Finding a threshold value so that exactly k array elements are at most that value, by sorting and checking the k-th smallest element.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-977c-less-or-equal  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-977c-less-or-equal

## 1. Problem Statement

We are given a sequence of n integers and a target count k. We need to find any integer x between 1 and one billion such that exactly k elements of the sequence are less than or equal to x. If no such x exists, we print -1 instead.

![We need any value x so that exactly k of the given numbers are at most x, or report that no such value exists.](../images/cf-977c-less-or-equal/1786229662007-884186238.png)

*We need any value x so that exactly k of the given numbers are at most x, or report that no such value exists.*

| Field | Detail |
|---|---|
| Problem Summary | Find any integer x in the range 1 to one billion such that exactly k elements of the sequence are at most x, or print -1 if impossible. |
| Input | Two integers n and k on the first line, then n integers on the second line. |
| Output | Any valid x, or -1 if no valid x exists. |
| Constraints | n is up to 200000, k is between 0 and n, and each array value is between 1 and one billion. |
| Requirements | The sequence may contain duplicate values, which affects whether a valid x can exist. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sorting to directly locate a threshold value. |
| Difficulty | Beginner to Intermediate |
| Tags | Sorting, Arrays, Implementation |
| Interview Focus | Recognizing that sorting turns the search for a threshold into a direct lookup, and handling the tricky duplicate value edge case correctly. |

---

## 3. Understand the Problem

Once the array is sorted, the count of elements at most x only grows as x grows. This means the k-th smallest value in the sorted array is a natural candidate for x, since choosing it includes exactly the k smallest elements, as long as none of them tie with the very next value in the sorted order. If the k-th smallest value ties with the value right after it, then any x large enough to include the k-th smallest value would also include that tied value, making it impossible to get exactly k. The special case of k equal to zero needs its own handling, since then x must sit strictly below the smallest element in the array.

> **A Simple Way to Picture This**
> 
> Picture the sorted numbers laid out on a number line. Walking a pointer x from left to right, the count of numbers behind it only ever grows. We want to catch x exactly on a step where the count becomes precisely k, which only works if there is a real gap right after the k-th number, not a tie.

---

## 4. Understand with Examples

### Example: 3 7 5 1 10 3 20, k = 4

Sorted, the array is 1, 3, 3, 5, 7, 10, 20. The 4th smallest value is 5, and the 5th smallest value is 7, which is strictly larger. So choosing x equal to 5 includes exactly the first four values, giving exactly 4 elements at most x. The answer 5 is valid.

![The 4th smallest value is followed by a strictly larger value, so it works directly as the answer.](../images/cf-977c-less-or-equal/1786229664036-580256980.png)

*The 4th smallest value is followed by a strictly larger value, so it works directly as the answer.*

### Example: 3 7 5 1 10 3 20, k = 2

Sorted, the array is still 1, 3, 3, 5, 7, 10, 20. The 2nd smallest value is 3, but the 3rd smallest value is also 3. Any x large enough to include the 2nd 3 automatically includes the 3rd 3 as well, so it is impossible to get exactly 2 elements at most x. The answer is -1.

![A tie right after the target position makes it impossible to land on exactly k elements.](../images/cf-977c-less-or-equal/1786229666157-224055476.png)

*A tie right after the target position makes it impossible to land on exactly k elements.*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Once the array is sorted, the count of elements at most x is a non decreasing function of x, so we only need to check a small number of candidate positions, not every possible x.  
>   
> Observation 2: For k greater than zero, the k-th smallest sorted value is the natural candidate, and it works exactly when it is not tied with the very next sorted value, or when k equals n so there is no next value at all.  
>   
> Observation 3: For k equal to zero, x must sit strictly below the smallest array value, so the candidate is the smallest value minus one, valid only if that stays within the allowed range starting at 1.  
>   
> Observation 4: This means the entire problem reduces to sorting once and then checking a small, fixed number of conditions.

![Sorting reduces the problem to checking the k-th smallest value and its immediate neighbor.](../images/cf-977c-less-or-equal/1786229667920-673376182.png)

*Sorting reduces the problem to checking the k-th smallest value and its immediate neighbor.*

This means the whole problem can be solved with one sort and a constant number of comparisons afterward.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible integer value from 1 up to one billion as a candidate for x, counting how many array elements are at most that candidate each time, and stopping once the count matches k.

### Step by step algorithm

- Try every candidate value x starting from 1.
- For each candidate, count how many array elements are at most x by scanning the whole array.
- If the count equals k, that candidate is a valid answer.
- If no candidate up to one billion produces a count of exactly k, the answer is -1.

![Testing every candidate value directly and rescanning the array each time is far too slow.](../images/cf-977c-less-or-equal/1786229669711-746236718.png)

*Testing every candidate value directly and rescanning the array each time is far too slow.*

**python**

```python
def solve_small(n, k, a):
    # try every candidate value directly, only feasible for a small range
    for x in range(1, 10**9 + 1):
        count = sum(1 for v in a if v <= x)
        if count == k:
            return x
        if count > k:
            break  # counts only grow as x grows, so we can stop early here
    return -1


def main():
    n, k = map(int, input().split())
    a = list(map(int, input().split()))
    print(solve_small(n, k, a))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every candidate value from 1 to one billion, recounting the
// array each time, is only shown conceptually here since it is far too
// slow to run directly at this scale.
public class Main {
    public static void main(String[] args) {
        // A real brute force would test each candidate x one at a time and
        // recount how many array elements are at most x. See the
        // optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every candidate value from 1 to one billion, recounting the
// array each time, is only shown conceptually here since it is far too
// slow to run directly at this scale.
int main() {
    // A real brute force would test each candidate x one at a time and
    // recount how many array elements are at most x. See the
    // optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Testing every candidate value directly matches the problem's description, which makes correctness easy to verify.
- Rescanning the entire array for every candidate value repeats a huge amount of work.
- With candidates up to one billion and arrays up to 200000 elements, this approach is far too slow to run in any reasonable time.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible candidate value and counts matching elements directly.

> **Time and Space Complexity**
> 
> Time: O(one billion times n) in the worst case, since every candidate value up to one billion could require a full array scan.  
> Space: O(1) extra, beyond the array itself.

This is completely impractical given the scale of both the candidate range and the array size, since the combination makes the total work astronomically large.

---

## 8. Optimize the Solution

Instead of testing every possible value, we can sort the array once and look directly at the position that would need to hold exactly k elements at or below it. This turns a huge search into a handful of direct comparisons.

- Sort the array once.
- If k is zero, the candidate is the smallest value minus one, valid only if it stays at least 1.
- Otherwise, the candidate is the k-th smallest value in the sorted array.
- That candidate is valid only if k equals n, meaning there is no following value to worry about, or if the very next sorted value is strictly larger than the candidate.

---

## 9. Optimized Solution

### Dry run for 3 7 5 1 10 3 20, k = 4

Sorting gives 1, 3, 3, 5, 7, 10, 20. Since k is 4, the candidate is the 4th smallest value, which is 5. The 5th smallest value is 7, which is strictly larger than 5, so the candidate is valid, and we print 5, matching a valid answer for this test case.

### Why This Works

Because the count of elements at most x only grows as x grows in a sorted array, the k-th smallest value is the only reasonable place a valid x could sit for a positive k. If the following sorted value ties with it, no x can separate them, making the target count impossible to hit exactly, which is exactly what the tie check detects.

![Sorting once and checking a single neighboring pair decides both the answer and its validity.](../images/cf-977c-less-or-equal/1786229671799-884861795.png)

*Sorting once and checking a single neighboring pair decides both the answer and its validity.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    n = int(data[0]); k = int(data[1])
    a = list(map(int, data[2:2 + n]))
    a.sort()

    if k == 0:
        x = a[0] - 1
        print(x if x >= 1 else -1)
    else:
        x = a[k - 1]
        if k == n or a[k] > a[k - 1]:
            print(x)
        else:
            print(-1)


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
        int k = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();
        Arrays.sort(a);

        if (k == 0) {
            int x = a[0] - 1;
            System.out.println(x >= 1 ? x : -1);
        } else {
            int x = a[k - 1];
            if (k == n || a[k] > a[k - 1]) {
                System.out.println(x);
            } else {
                System.out.println(-1);
            }
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> a(n);
    for (auto &x : a) cin >> x;
    sort(a.begin(), a.end());

    if (k == 0) {
        int x = a[0] - 1;
        cout << (x >= 1 ? x : -1) << "\n";
    } else {
        int x = a[k - 1];
        if (k == n || a[k] > a[k - 1]) {
            cout << x << "\n";
        } else {
            cout << -1 << "\n";
        }
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already reduces the problem to a single sort followed by constant time checks, so there is no meaningful algorithmic work left to remove. The sort itself is the only necessary cost, since some ordering of the values is required to reason about the k-th smallest one directly.

> **Why There Is Nothing Left to Improve**
> 
> Determining the k-th smallest value inherently requires some form of ordering information, and sorting is the standard, well understood way to obtain that, leaving nothing further to optimize beyond the sort itself.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (test every candidate value) | O(one billion times n) | O(1) extra | Completely infeasible given the scale of both the candidate range and the array. |
| Optimized (sort and check the k-th smallest value) | O(n log n) | O(1) extra beyond the sort | The expected answer, using sorting to directly locate the threshold. |

---

## 12. Key Takeaways

The core idea is that sorting turns a search over an enormous candidate range into a direct lookup at the k-th smallest position, with a simple tie check deciding validity.

### Common Mistakes

- Forgetting the special case where k equals zero, which needs a value strictly below the smallest element instead of the k-th smallest value.
- Not checking for a tie between the k-th smallest value and the very next sorted value, which can silently produce a wrong, invalid answer.
- Forgetting to check that the k equals zero candidate stays within the allowed range starting at 1.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals zero and the smallest value is exactly 1 | No valid x exists, since going below 1 is not allowed. |
| k equals n | The largest sorted value always works, since there is no following value to tie with. |
| The k-th and (k plus 1)-th smallest values are equal | No valid x exists, since any x large enough for one is also large enough for the other. |
| All array values are identical | Only k equal to zero or k equal to n can produce a valid answer, any k in between fails. |

### Interview Tips

This problem tests whether a candidate reaches for sorting naturally once the count of elements below a threshold needs to be reasoned about. Explicitly mentioning the duplicate value tie check, and the k equals zero special case, shows careful attention to edge cases before writing any code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid testing every possible value, think about how sorting reveals the k-th smallest value directly, without any search at all.  
> If they say what if the sequence had no duplicates at all, think about how the tie check would then never trigger, simplifying the problem slightly.  
> If they say what if we needed every valid x, not just one, think about how the valid range of x would form a contiguous interval, and how to describe its exact bounds.

### Interview Follow up Questions

- How would you describe every valid value of x, not just a single example?
- How would the solution change if the array could contain negative numbers as well?
- Can you solve this without a full sort, perhaps using a selection algorithm to find just the k-th smallest value directly?

### Pattern Connections

- Any problem asking for a threshold value that produces an exact count when compared against a set of numbers.
- Order statistics problems, where finding the k-th smallest or largest element is the central operation.
- Problems involving duplicate values, where careful boundary checks around ties are essential for correctness.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by the sort, with O(1) extra space beyond what the sort itself requires.

---

## 13. Final Summary

- Pattern: sorting to directly locate a threshold value with an exact count.
- Core Idea: the k-th smallest sorted value is the natural candidate for x, valid only when it is not tied with the very next sorted value.
- Time: O(n log n) for the optimized method. O(one billion times n) for the brute force method.
- Space: O(1) extra for the optimized method beyond the sort, O(1) extra for the brute force method too.
- Most Important Observation: a tie between the k-th and (k plus 1)-th smallest values makes it impossible to hit exactly k, since no threshold can separate equal values.
- Interview Difficulty: easy to intermediate, a clean example of using sorting to replace a brute force search.
- One line memory trick: sort once, look at the k-th value and its neighbor, and watch out for ties.

---

# Practice in the code editor

## Problem

You are given a sequence of integers of length n and an integer k. You should print an integer x in the range [1, 10^9] (that is, 1 <= x <= 10^9) such that exactly k elements of the given sequence are less than or equal to x.

Note that the sequence can contain equal elements.

If there is no such x, print -1.

Notes:
- x must be at least 1, so when k = 0 a valid x exists only if every element is greater than 1.
- When several values of x work, print the smallest one. On Codeforces any valid x is accepted, but this version expects the smallest.

Input format:
The first line contains two integers n and k separated by a space. The second line contains n integers a_1, a_2, ..., a_n, the elements of the sequence.

Output format:
Print the smallest integer x with 1 <= x <= 10^9 such that exactly k elements of the sequence are less than or equal to x, or -1 if there is no such x.

## Examples

**Example 1**

```
Input:  n = 7, k = 4, a = [3,7,5,1,10,3,20]
Output: 5
```

Sorted, the sequence is 1 3 3 5 7 10 20. Every x with 5 <= x <= 6 has exactly 4 elements (1, 3, 3 and 5) less than or equal to it. The smallest such x is 5.
**Example 2**

```
Input:  n = 7, k = 2, a = [3,7,5,1,10,3,20]
Output: -1
```

Any x below 3 has at most 1 element less than or equal to it, and any x of at least 3 has at least 3 such elements, because 3 appears twice. Exactly 2 is impossible.
**Example 3**

```
Input:  n = 3, k = 0, a = [1,1,1]
Output: -1
```

x must be at least 1, and then all three elements are less than or equal to x. So no x gives exactly 0 elements.

## Constraints

- `1 <= n <= 2 * 10^5`
- `0 <= k <= n`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Sort the array first.

</details>

<details><summary>Hint 2</summary>

For k greater than zero, the k-th smallest sorted value is the natural candidate for x.

</details>

<details><summary>Hint 3</summary>

That candidate is valid only if k equals n, or if the next sorted value is strictly larger than it. Handle k equal to zero as its own special case.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;

    // Write your solution here.
    // Sort the array, then check the k-th smallest value and its neighbor.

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
        int k = sc.nextInt();

        // Write your solution here.
        // Sort the array, then check the k-th smallest value and its neighbor.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    n = int(data[0]); k = int(data[1])

    # Write your solution here.
    # Sort the array, then check the k-th smallest value and its neighbor.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
const n = data[0];
const k = data[1];

// Write your solution here.
// Sort the array, then check the k-th smallest value and its neighbor.

```

## Sample test cases

**Test 1**

Input:

```
7 4
3 7 5 1 10 3 20
```

Expected output:

```
5
```
**Test 2**

Input:

```
7 2
3 7 5 1 10 3 20
```

Expected output:

```
-1
```

