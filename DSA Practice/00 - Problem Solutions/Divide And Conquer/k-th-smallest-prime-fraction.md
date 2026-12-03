# K-th Smallest Prime Fraction

Difficulty: **Advanced** · Level 2 · 11 min read · Tags: binary-search, two-pointers, array, divide-and-conquer · Category: Divide And Conquer

> Brute force to optimized: generating and sorting all fractions versus binary searching the fraction value with an O(n) two-pointer count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/k-th-smallest-prime-fraction  
Code editor: https://algorithmxlr8.io/solve-dsa/k-th-smallest-prime-fraction

## 1. Problem Statement

**Problem Summary:** Given a sorted array arr of distinct positive integers (representing a set of primes, though the algorithm works for any sorted positive values) and an integer k, consider every fraction arr[i]/arr[j] where 0 <= i < j < arr.length. Return the k-th smallest such fraction as an array [numerator, denominator].

![](../images/k-th-smallest-prime-fraction/1785417437244-357394129.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | arr (sorted ascending, distinct positive values), k |
| Output | The k-th smallest fraction arr[i]/arr[j] (i<j), as [numerator, denominator] |
| Goal | Find the k-th smallest fraction efficiently without generating and sorting all fractions |
| Constraints | 2 <= arr.length <= 1000, 1 <= k <= arr.length*(arr.length-1)/2 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "k-th smallest value among a huge implicit set of pairs" | Binary search on the answer VALUE, counting how many pairs are <= a candidate at each step |
| All fractions are between 0 and 1 (since arr[i] < arr[j] for i<j) | A natural binary search range of [0, 1] for the fraction value |

---

## 3. Understand the Problem

Since arr is sorted and i < j is required, every fraction arr[i]/arr[j] is strictly less than 1. As a candidate threshold x increases from 0 to 1, the COUNT of fractions arr[i]/arr[j] that are <= x increases monotonically, which is exactly the condition needed to binary search directly on x rather than generating all fractions.

> **Analogy: Finding the k-th Cheapest Price Ratio Among Many Product Pairs**
> 
> Picture many products with known prices, and considering every possible ratio of a cheaper product's price to a pricier one's. Instead of computing every ratio and sorting them (which could be a huge list), you can binary search directly on a candidate ratio value and count how many pairs fall below it, homing in on the exact k-th one.

![](../images/k-th-smallest-prime-fraction/1785417441364-858165622.png)

*The count of fractions below a threshold x grows monotonically as x increases, enabling binary search on x itself*

---

## 4. Understand with Examples

### Example: arr = [1, 2, 3, 5], k = 3

Result: [2, 5]. The fractions in sorted order are 1/5, 1/3, 2/5, 1/2, 3/5, 2/3, and the 3rd smallest is 2/5.

---

## 5. How Should We Think?

Before generating all O(n squared) fractions and sorting them, notice that binary searching directly on the fraction VALUE, and counting how many arr[i]/arr[j] pairs fall below a candidate threshold using a two-pointer sweep (since arr is sorted), finds the k-th smallest fraction without ever materializing the full list.

> 💡 **Building the Intuition**
> 
> Observation 1: For a fixed numerator index i, as the candidate threshold x increases, more denominator indices j satisfy arr[i]/arr[j] <= x, specifically all j from some point onward (since arr is sorted ascending, larger arr[j] means a smaller fraction).  
>   
> Observation 2: This means for each i, a two-pointer approach (a single pointer j that only moves forward as i increases) can count, in amortized O(1) per i, how many valid j indices satisfy arr[i] <= x*arr[j].  
>   
> Observation 3: Summing this count across all i gives the TOTAL number of fractions <= x, in O(n) total for a fixed x, which lets a binary search over x locate the threshold where this count first reaches exactly k.  
>   
> Observation 4: While counting, tracking the LARGEST fraction encountered that is still <= x directly gives the actual k-th smallest fraction once the count matches k exactly, avoiding a separate reconstruction step.

This leads to binary searching over the fraction value x in [0, 1], using a two-pointer sweep to count fractions <= x in O(n) per check, and tracking the largest such fraction to directly report the answer once the count equals k.

---

## 6. Brute Force Solution

Generate every fraction arr[i]/arr[j] for i < j, sort them all, and return the k-th smallest.

### Step by step algorithm

- For every pair i < j, compute the fraction arr[i]/arr[j] (or keep it as a pair to avoid floating-point comparison issues).
- Sort all these fractions by value.
- Return the k-th smallest (index k-1) from this sorted list.

**python**

```python
def kth_smallest_prime_fraction_brute(arr, k):
    n = len(arr)
    fractions = []
    for i in range(n):
        for j in range(i + 1, n):                     # every pair, generated directly
            fractions.append((arr[i], arr[j]))
    fractions.sort(key=lambda pair: pair[0] / pair[1])
    return list(fractions[k - 1])
```

**java**

```java
import java.util.*;

public class Main {
    static int[] kthSmallestPrimeFractionBrute(int[] arr, int k) {
        int n = arr.length;
        List<int[]> fractions = new ArrayList<>();
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++)                  // every pair, generated directly
                fractions.add(new int[]{arr[i], arr[j]});
        fractions.sort((a, b) -> Double.compare((double) a[0] / a[1], (double) b[0] / b[1]));
        return fractions.get(k - 1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> kthSmallestPrimeFractionBrute(vector<int>& arr, int k) {
    int n = arr.size();
    vector<pair<int,int>> fractions;
    for (int i = 0; i < n; i++)
        for (int j = i + 1; j < n; j++)                      // every pair, generated directly
            fractions.push_back({arr[i], arr[j]});
    sort(fractions.begin(), fractions.end(), [](auto& a, auto& b) {
        return (double)a.first / a.second < (double)b.first / b.second;
    });
    return {fractions[k-1].first, fractions[k-1].second};
}
```

### Why the code is written this way

- Generating and sorting all fractions directly implements the definition, and is straightforward to verify.
- It costs O(n squared log n) for n up to 1000 (about half a million fractions), noticeably slower than the binary search approach.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared log n), generating O(n squared) fractions and sorting them.  
> **Space:** O(n squared) to store all fractions.

**Limitation:** materializing every fraction is unnecessary; binary searching directly on the fraction value, counting via a two-pointer sweep, finds the answer in O(n log(max value)) without ever storing all pairs.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why generating all fractions is wasteful: the actual goal is just to identify ONE specific fraction (the k-th smallest), not to have the full sorted list available.  
>   
> The binary-search-on-value trick: since the count of fractions <= x is a monotonically non-decreasing function of x, binary search can directly narrow in on the threshold value where this count first reaches k.  
>   
> Counting efficiently for a fixed x: for each numerator index i (from left to right), the smallest valid denominator index j satisfying arr[i] <= x*arr[j] only moves FORWARD as i increases (since arr is sorted), enabling an O(n) two-pointer sweep per count check instead of a nested loop.  
>   
> Recovering the actual answer: while performing the count for the current candidate x, tracking the LARGEST fraction found that is still <= x directly gives the actual k-th smallest fraction once the count exactly equals k, avoiding any separate reconstruction pass.

Binary search x in [0, 1]. For each candidate x, use a two-pointer sweep over i and j to count fractions arr[i]/arr[j] <= x in O(n), tracking the largest such fraction. Narrow the search range based on whether the count is below, above, or exactly k.

---

## 9. Optimized Solution

### Dry run for arr = [1, 2, 3, 5], k = 3

| Candidate x | Count of fractions <= x | Largest fraction found <= x | Action |
|---|---|---|---|
| 0.5 | 4 (1/5,1/3,2/5,1/2) | 1/2 | count(4) > k(3), search smaller x |
| 0.3 | 2 (1/5,1/3) | 1/3 | count(2) < k(3), search larger x |
| 0.4 | 3 (1/5,1/3,2/5) | 2/5 | count(3) == k(3), return [2,5] |

![](../images/k-th-smallest-prime-fraction/1785417444636-288964385.png)

*Binary search on the fraction value, counting via a two-pointer sweep, tracking the largest qualifying fraction*

**python**

```python
def kth_smallest_prime_fraction(arr, k):
    n = len(arr)
    lo, hi = 0.0, 1.0
    while True:
        mid = (lo + hi) / 2
        count = 0
        max_p, max_q = 0, 1
        j = 1
        for i in range(n - 1):
            while j < n and arr[i] > mid * arr[j]:
                j += 1                                         # two-pointer advance, never resets
            count += n - j
            if j < n and arr[i] * max_q > max_p * arr[j]:       # track the largest fraction <= x
                max_p, max_q = arr[i], arr[j]
        if count == k:
            return [max_p, max_q]
        elif count < k:
            lo = mid
        else:
            hi = mid
```

**java**

```java
public class Main {
    static int[] kthSmallestPrimeFraction(int[] arr, int k) {
        int n = arr.length;
        double lo = 0.0, hi = 1.0;
        while (true) {
            double mid = (lo + hi) / 2;
            int count = 0, maxP = 0, maxQ = 1, j = 1;
            for (int i = 0; i < n - 1; i++) {
                while (j < n && arr[i] > mid * arr[j]) j++;      // two-pointer advance, never resets
                count += n - j;
                if (j < n && (long) arr[i] * maxQ > (long) maxP * arr[j]) {  // track the largest fraction <= x
                    maxP = arr[i]; maxQ = arr[j];
                }
            }
            if (count == k) return new int[]{maxP, maxQ};
            else if (count < k) lo = mid;
            else hi = mid;
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> kthSmallestPrimeFraction(vector<int>& arr, int k) {
    int n = arr.size();
    double lo = 0.0, hi = 1.0;
    while (true) {
        double mid = (lo + hi) / 2;
        int count = 0, maxP = 0, maxQ = 1, j = 1;
        for (int i = 0; i < n - 1; i++) {
            while (j < n && arr[i] > mid * arr[j]) j++;          // two-pointer advance, never resets
            count += n - j;
            if (j < n && (long long)arr[i] * maxQ > (long long)maxP * arr[j]) {  // track the largest fraction <= x
                maxP = arr[i]; maxQ = arr[j];
            }
        }
        if (count == k) return {maxP, maxQ};
        else if (count < k) lo = mid;
        else hi = mid;
    }
}
```

### Why This Works

Because arr is sorted, for a fixed candidate x, as i increases the required denominator index j (the smallest j satisfying arr[i] <= x*arr[j]) only moves forward, never backward, allowing a single two-pointer pass to count all qualifying pairs in O(n) total rather than O(n squared). Since the count of fractions <= x is monotonic in x, binary search correctly converges on the threshold where the count exactly equals k; the largest fraction tracked during that final count check is, by construction, exactly the k-th smallest fraction overall.

> **Time and Space Complexity**
> 
> **Time:** O(n log(precision needed)), each binary search iteration costs O(n) via the two-pointer count.  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate all fractions, sort, pick k-th | O(n squared log n) | O(n squared) | Correct, but far more memory and time than needed. |
| Binary search on the fraction value, two-pointer count | O(n log(precision)) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

K-th Smallest Prime Fraction is a strong example of "binary search on the answer" combined with an O(n) two-pointer counting subroutine, avoiding the need to ever materialize the full set of candidate values.

### Common Mistakes

- Resetting the two-pointer j back to 1 for every i within a single count pass, which would make each count check O(n squared) instead of O(n).
- Comparing arr[i]/arr[j] using floating-point division for the "largest fraction" tracking instead of cross-multiplication, risking precision errors.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k = 1 | Returns the overall smallest fraction, arr[0]/arr[n-1]. |
| k equals the total number of pairs | Returns the overall largest fraction, arr[n-2]/arr[n-1]. |

### Interview Tips

Explicitly naming this as "binary search on the answer, with an O(n) counting subroutine enabled by the sorted input" ties it clearly to a broader, reusable technique family.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"k-th smallest value among an implicit, huge set of pairs"**, think: binary search on the value itself, count qualifying pairs with a two-pointer sweep.

### Interview Follow-up Questions

- How would you solve this using a min-heap approach instead, and how would its complexity compare?
- How would you adapt this if arr were not guaranteed sorted?

### Pattern Connections

- Kth Smallest Element in a Sorted Matrix, using the identical binary-search-on-value-plus-counting technique.
- Any "k-th smallest among an implicit combinatorial set" problem, solvable via binary search on the answer.

> **Complexity Summary**
> 
> The brute force runs in O(n squared log n) time and O(n squared) space; the binary search approach runs in O(n log(precision)) time and O(1) space, directly exploiting the sorted input and monotonic count.

---

## 12. Final Summary

- **Pattern:** binary search on the answer value, combined with an O(n) two-pointer counting subroutine.
- **Core Idea:** binary search the fraction value x; count fractions <= x via a two-pointer sweep (j never resets); track the largest qualifying fraction to directly report the answer.
- **Time:** O(n squared log n) for the brute force, O(n log(precision)) for the optimized approach.
- **Space:** O(n squared) versus O(1).
- **Most Important Observation:** the count of pairs below a threshold is monotonic, and a sorted array enables an O(n) (not O(n squared)) two-pointer count per threshold check.
- **Interview Difficulty:** a strong, non-obvious application of binary search on the answer combined with two pointers.
- **One line memory trick:** binary search the fraction value; count with a two-pointer sweep; track the largest qualifying fraction.

---

# Practice in the code editor

## Problem

You are given a sorted integer array arr containing 1 and prime numbers, where all the integers of arr are unique. You are also given an integer k.

For every i and j where 0 <= i < j < arr.length, we consider the fraction arr[i] / arr[j]. Because arr is strictly increasing, every such fraction is smaller than 1, and because the values are 1 and distinct primes, no two pairs give the same fraction value.

Return the kth smallest fraction considered. Return your answer as an array of integers of size 2, where answer[0] == arr[i] and answer[1] == arr[j].

Input format: The first line contains two integers n and k, where n is the length of arr. The second line contains the n integers of arr in strictly increasing order, separated by spaces.

Output format: Print two integers separated by a space: the numerator arr[i] and the denominator arr[j] of the kth smallest fraction.

## Examples

**Example 1**

```
Input:  arr = [1,2,3,5], k = 3
Output: [2,5]
```

The fractions to be considered in sorted order are 1/5, 1/3, 2/5, 1/2, 3/5 and 2/3. The third fraction is 2/5.
**Example 2**

```
Input:  arr = [1,7], k = 1
Output: [1,7]
```

The only fraction is 1/7, so it is also the smallest.

## Constraints

- `2 <= arr.length <= 1000`
- `1 <= arr[i] <= 3 * 10^4`
- `arr[0] == 1`
- `arr[i] is a prime number for i > 0`
- `All the numbers of arr are unique and sorted in strictly increasing order`
- `1 <= k <= arr.length * (arr.length - 1) / 2`

## Hints

<details><summary>Hint 1</summary>

Binary search on the fraction VALUE x, not on indices.

</details>

<details><summary>Hint 2</summary>

For a fixed x, count fractions <= x using a two-pointer sweep where j never resets across i.

</details>

<details><summary>Hint 3</summary>

Track the largest fraction seen that is still <= x; return it once the count equals k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print "numerator denominator".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Print "numerator denominator".
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print "numerator denominator".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const arr = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print "numerator denominator".

```

## Sample test cases

**Test 1**

Input:

```
4 3
1 2 3 5
```

Expected output:

```
2 5
```

