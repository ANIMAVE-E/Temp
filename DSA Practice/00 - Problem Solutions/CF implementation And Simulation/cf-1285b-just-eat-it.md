# Just Eat It!

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: kadane, arrays, prefix-reasoning · Category: CF implementation And Simulation

> Deciding if the full array sum always beats every proper contiguous segment sum, using two runs of Kadane's algorithm.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1285b-just-eat-it  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1285b-just-eat-it

## 1. Problem Statement

There are n cupcake types in a row, each with its own tastiness value, which can be positive, zero, or negative. Yasser buys every single cupcake, giving him a fixed total tastiness. Adel picks any proper segment of consecutive types, meaning any segment except the one covering the entire row, and buys exactly those. Yasser is happy only if his total is strictly greater than every possible segment Adel could have chosen. We need to determine if Yasser is guaranteed to be happy.

![Yasser is happy only if his full total beats every possible proper segment Adel could pick.](../images/cf-1285b-just-eat-it/1786229491313-856861659.png)

*Yasser is happy only if his full total beats every possible proper segment Adel could pick.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether the sum of the whole array is strictly greater than the sum of every proper contiguous segment of it. |
| Input | An integer t for the number of test cases, then for each test case an integer n followed by n integers representing tastiness values. |
| Output | For each test case, print YES if the full sum beats every proper segment sum, otherwise print NO. |
| Constraints | n is between 2 and 100000, each value can be as low as negative one billion or as high as one billion, and the sum of n across test cases is at most 100000. |
| Requirements | The full array itself is not considered a valid choice for Adel, only proper segments count. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Maximum subarray sum, restricted to proper segments, using Kadane's algorithm. |
| Difficulty | Intermediate |
| Tags | Kadane's Algorithm, Arrays, Prefix Reasoning |
| Interview Focus | Realizing that every proper segment is fully contained in either the array without its first element or the array without its last element. |

---

## 3. Understand the Problem

Any proper segment of the array must leave out at least one element from either end, since the only segment that could include everything is the full array itself, which is not allowed. This means every proper segment fits entirely inside the array with its first element removed, or entirely inside the array with its last element removed, or possibly inside both. So the maximum possible sum among all proper segments is simply the larger of the best subarray sum found in each of those two shortened arrays. Once we know that maximum, we just compare it against the full array's total sum.

> **A Simple Way to Picture This**
> 
> Picture the row of cupcakes with its very first item covered by one hand and its very last item covered by another hand. Any segment Adel picks that is not the whole row must be visible with at least one hand still covering something, so it always fits under one of the two covered views.

---

## 4. Understand with Examples

### Example: 7 4 -1, total sum 10

The array without its last element is 7, 4, whose best subarray sum is 11, taking both values. The array without its first element is 4, -1, whose best subarray sum is 4. The larger of these is 11, which is not less than the total of 10, so Adel can beat Yasser using the segment 7, 4. The answer is NO.

![The segment 7, 4 sums to 11, which is not beaten by Yasser's total of 10.](../images/cf-1285b-just-eat-it/1786229494053-2919550.png)

*The segment 7, 4 sums to 11, which is not beaten by Yasser's total of 10.*

### Example: 1 2 3 4, total sum 10

The array without its last element is 1, 2, 3, whose best subarray sum is 6. The array without its first element is 2, 3, 4, whose best subarray sum is 9. The larger of these is 9, which is strictly less than the total of 10, so no proper segment can beat Yasser. The answer is YES.

![Every proper segment sum stays below the full total of 10, so Yasser is always happy.](../images/cf-1285b-just-eat-it/1786229496275-340950290.png)

*Every proper segment sum stays below the full total of 10, so Yasser is always happy.*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A proper segment can never cover the entire array, so it must be missing at least its first element, its last element, or both.  
>   
> Observation 2: This means every proper segment is a subarray of either the array without its first element, or the array without its last element.  
>   
> Observation 3: The best possible proper segment sum is therefore the larger of the best subarray sum in each of those two shortened arrays, and Kadane's algorithm finds a best subarray sum in linear time.  
>   
> Observation 4: Once that best possible proper segment sum is known, comparing it against the total sum answers the whole question in one step.

![Every proper segment fits inside one of two shortened arrays, so two runs of Kadane's algorithm cover every case.](../images/cf-1285b-just-eat-it/1786229498166-832527076.png)

*Every proper segment fits inside one of two shortened arrays, so two runs of Kadane's algorithm cover every case.*

This means the whole problem reduces to two applications of Kadane's algorithm and one final comparison.

---

## 6. Brute Force Solution

A much slower way to think about this is to actually try every possible segment of the array, skip the one segment that covers everything, and check whether any of the remaining segments has a sum at least as large as the total.

### Step by step algorithm

- Try every possible starting index l and ending index r for a segment.
- Skip the segment where l is the first index and r is the last index, since that represents Yasser's own full purchase.
- Compute the sum of each remaining segment.
- If any segment sum is at least the total sum, Yasser cannot be guaranteed happy.

![Every possible segment is checked directly against the total sum, except the one covering the whole array.](../images/cf-1285b-just-eat-it/1786229499980-500735320.png)

*Every possible segment is checked directly against the total sum, except the one covering the whole array.*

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
        total = sum(a)

        happy = True
        for l in range(n):
            for r in range(l, n):
                if l == 0 and r == n - 1:
                    continue  # this is Yasser's own full purchase, skip it
                segment_sum = sum(a[l:r + 1])
                if segment_sum >= total:
                    happy = False
                    break
            if not happy:
                break

        out.append("YES" if happy else "NO")

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Brute force checking every segment is O(n cubed) or O(n squared) with a
// running sum, shown here conceptually since it does not scale to
// n up to 100000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every segment [l, r] except the full
        // array, and compare its sum against the total. See the optimized
        // solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Brute force checking every segment is O(n cubed) or O(n squared) with a
// running sum, shown here conceptually since it does not scale to
// n up to 100000.
int main() {
    // A real brute force would try every segment [l, r] except the full
    // array, and compare its sum against the total. See the optimized
    // solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every pair of start and end indices directly checks the full definition of the problem, which makes correctness easy to see.
- Recomputing each segment sum from scratch, or even with a running sum, still requires looking at a huge number of segments.
- This becomes far too slow once n grows large, since the number of segments grows roughly with n squared.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every proper segment and compares its sum against the total.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, since there are roughly n squared over two segments to check, even with a running sum for each one.  
> Space: O(1) extra, beyond the array itself.

With n up to 100000, this approach would be far too slow, since the number of segments grows quadratically with the array size.

---

## 8. Optimize the Solution

Since every proper segment fits inside the array without its first element, or the array without its last element, we only need the best subarray sum within each of those two shortened arrays. Kadane's algorithm finds the best subarray sum of any array in a single linear pass, so running it twice gives us everything we need.

- Compute the total sum of the whole array.
- Run Kadane's algorithm on the array with its first element removed, to get the best proper segment sum that skips the very first cupcake.
- Run Kadane's algorithm on the array with its last element removed, to get the best proper segment sum that skips the very last cupcake.
- Compare the larger of these two results against the total sum, and answer YES only if it is strictly smaller.

---

## 9. Optimized Solution

### Dry run for 7 4 -1, total sum 10

Removing the last element gives 7, 4, and Kadane's algorithm on this finds a best sum of 11, taking both values together. Removing the first element gives 4, -1, and Kadane's algorithm finds a best sum of 4. The larger of 11 and 4 is 11, which is not less than 10, so the answer is NO, matching what we found by checking segments directly.

### Why This Works

Since every proper segment is guaranteed to be a subarray of one of the two shortened arrays, the best subarray sum found across both of them is exactly the best possible sum Adel could ever achieve with a proper segment. Comparing that single best value against the total sum is enough to answer the entire question, because if even the best possible proper segment fails to beat the total, then no proper segment ever could.

![Two runs of Kadane's algorithm, one per shortened array, capture every possible proper segment.](../images/cf-1285b-just-eat-it/1786229501770-466577258.png)

*Two runs of Kadane's algorithm, one per shortened array, capture every possible proper segment.*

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
        total = sum(a)

        def kadane(arr):
            if not arr:
                return float("-inf")
            best = cur = arr[0]
            for x in arr[1:]:
                cur = max(x, cur + x)
                best = max(best, cur)
            return best

        best_without_first = kadane(a[1:])
        best_without_last = kadane(a[:-1])
        worst_case_for_yasser = max(best_without_first, best_without_last)

        out.append("YES" if worst_case_for_yasser < total else "NO")

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static long kadane(long[] arr, int from, int to) {
        // best subarray sum of arr[from..to] inclusive
        long best = arr[from], cur = arr[from];
        for (int i = from + 1; i <= to; i++) {
            cur = Math.max(arr[i], cur + arr[i]);
            best = Math.max(best, cur);
        }
        return best;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int n = sc.nextInt();
            long[] a = new long[n];
            long total = 0;
            for (int i = 0; i < n; i++) { a[i] = sc.nextLong(); total += a[i]; }

            long bestWithoutFirst = kadane(a, 1, n - 1);
            long bestWithoutLast = kadane(a, 0, n - 2);
            long worstCase = Math.max(bestWithoutFirst, bestWithoutLast);

            sb.append(worstCase < total ? "YES" : "NO").append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long kadane(const vector<long long>& arr, int from, int to) {
    long long best = arr[from], cur = arr[from];
    for (int i = from + 1; i <= to; i++) {
        cur = max(arr[i], cur + arr[i]);
        best = max(best, cur);
    }
    return best;
}

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        int n;
        cin >> n;
        vector<long long> a(n);
        long long total = 0;
        for (auto &x : a) { cin >> x; total += x; }

        long long bestWithoutFirst = kadane(a, 1, n - 1);
        long long bestWithoutLast = kadane(a, 0, n - 2);
        long long worstCase = max(bestWithoutFirst, bestWithoutLast);

        out += (worstCase < total ? "YES" : "NO");
        out += "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already runs in linear time using two passes of Kadane's algorithm, so there is no algorithmic work left to remove. Both passes could technically be merged into a single combined pass over the array, but this would only save a constant factor, not change the overall time complexity.

> **Why There Is Nothing Left to Improve**
> 
> Every element of the array needs to be looked at at least once to know its value, and two linear passes already achieve exactly that, with no repeated or wasted work.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every segment) | O(n squared) | O(1) extra | Too slow for n up to 100000, checks far more segments than necessary. |
| Optimized (two runs of Kadane's algorithm) | O(n) | O(1) extra | The expected answer, using the key insight that only two shortened arrays need checking. |

---

## 12. Key Takeaways

The core idea is realizing that any proper segment must miss at least one end of the array, which reduces an apparent need to check all segments down to just two linear scans.

### Common Mistakes

- Forgetting to exclude the full array itself as a valid choice for Adel, which would incorrectly compare the total against itself.
- Running Kadane's algorithm on the full array instead of the two shortened versions, which would miss the proper segment restriction entirely.
- Using a strict versus non strict comparison incorrectly, since the problem specifically requires Yasser's total to be strictly greater, not just greater than or equal.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All values positive | Removing any single element still leaves a large positive sum, so the check depends on how much value sits at the very ends. |
| All values negative | Every proper segment sum is likely to be higher than the more negative full total, often making the answer NO. |
| Smallest array size, n equals 2 | Only two proper segments exist, each a single element, and both need checking. |
| A single very large value at one end | Removing the other end still leaves that large value included, which can easily beat the total. |

### Interview Tips

This problem rewards noticing a structural fact about proper segments before reaching for any algorithm. Explaining clearly why every proper segment fits inside one of two shortened arrays, before mentioning Kadane's algorithm, shows strong problem decomposition skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking every segment, think about which segments are actually impossible to miss by removing just one end of the array.  
> If they say what if the full segment were allowed too, think about how the answer would then always be NO, since the full array trivially equals itself.  
> If they say what if we needed the actual best segment, not just a yes or no answer, think about tracking the segment boundaries alongside the running Kadane's computation.

### Interview Follow up Questions

- How would you find the exact segment that Adel would choose to maximize his advantage?
- How would the solution change if Adel were also allowed to choose an empty segment?
- Can you solve this without running Kadane's algorithm twice, perhaps in a single combined pass?

### Pattern Connections

- Any problem asking about the maximum or minimum subarray sum, where Kadane's algorithm is the standard linear time tool.
- Problems involving a full range versus a restricted proper range, where excluding one endpoint at a time is often the key structural insight.
- Comparison problems where a single aggregate value, like a total sum, needs to be checked against every possible sub-range efficiently.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, using two linear passes of Kadane's algorithm and a single comparison at the end.

---

## 13. Final Summary

- Pattern: maximum subarray sum restricted to proper segments, solved with two applications of Kadane's algorithm.
- Core Idea: every proper segment is fully contained in the array without its first element or the array without its last element.
- Time: O(n) for the optimized method. O(n squared) for the brute force method.
- Space: O(1) extra for both methods, beyond the array itself.
- Most Important Observation: leaving out one endpoint at a time is enough to cover every possible proper segment, no direct enumeration needed.
- Interview Difficulty: intermediate, a strong example of turning a structural observation into a linear time algorithm.
- One line memory trick: drop one end at a time, run Kadane's twice, compare the best against the whole.

---

# Practice in the code editor

## Problem

Yasser and Adel are buying cupcakes. There are n cupcake types, arranged from 1 to n on the shelf, and there are infinitely many cupcakes of each type. The tastiness of a cupcake of type i is an integer a_i, which can be positive, zero or negative.

Yasser wants to try them all, so he buys exactly one cupcake of each type, and his total tastiness is a_1 + a_2 + ... + a_n.

Adel chooses some segment [l, r] with 1 <= l <= r <= n that does not include all of the cupcakes, so he cannot choose [l, r] = [1, n]. He buys exactly one cupcake of each of the types l, l + 1, ..., r.

Yasser is happy if his total tastiness is strictly greater than the total tastiness of Adel's cupcakes, no matter which allowed segment Adel chooses. For example, for tastiness [7, 4, -1], Yasser gets 7 + 4 - 1 = 10, but Adel can choose the segment [7, 4] with total 11, which is not less than 10, so Yasser is not happy.

Find out whether Yasser will be happy.

Input format: the first line contains an integer t, the number of test cases. Each test case takes two lines: the first contains an integer n, and the second contains n integers a_1, a_2, ..., a_n.

Output format: for each test case print one line with YES if Yasser will be happy, otherwise NO.

## Examples

**Example 1**

```
Input:  t = 3, cases = [[1,2,3,4],[7,4,-1],[5,-5,5]]
Output: [YES,NO,NO]
```

Case 1: Yasser gets 10, and every segment Adel may choose has a smaller sum (the best is [2,3,4] with 9), so the answer is YES. Case 2: Adel can choose [7,4] with sum 11, which is not less than 10. Case 3: Yasser gets 5, and Adel can choose the segment [5] with sum 5, which is not strictly smaller.
**Example 2**

```
Input:  t = 1, a = [1, 1]
Output: YES
```

Yasser's total is 1 + 1 = 2. Adel must choose a segment that is not the whole array, so he can only take [1] with tastiness 1. Since 2 > 1, Yasser is strictly happier and the answer is YES.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 10^5`
- `-10^9 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

Any proper segment must be missing at least the first or the last element of the array.

</details>

<details><summary>Hint 2</summary>

So every proper segment is a subarray of the array without its first element, or the array without its last element.

</details>

<details><summary>Hint 3</summary>

Run Kadane's algorithm on each of those two shortened arrays, and compare the larger result against the total sum.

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
    // Run Kadane's algorithm on a[1..n-1] and a[0..n-2], compare the best to the total sum.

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
        // Run Kadane's algorithm on a[1..n-1] and a[0..n-2], compare the best to the total sum.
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
    # Run Kadane's algorithm on a[1:] and a[:-1], compare the best to the total sum.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Run Kadane's algorithm on a[1:] and a[:-1], compare the best to the total sum.

```

## Sample test cases

**Test 1**

Input:

```
3
4
1 2 3 4
3
7 4 -1
3
5 -5 5
```

Expected output:

```
YES
NO
NO
```

