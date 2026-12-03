# Count of Range Sum

Difficulty: **Advanced** · Level 3 · 13 min read · Tags: prefix-sum, fenwick-tree, binary-search · Category: Prefix Sum

> Brute force to optimized: checking every pair of prefix sums directly versus a Fenwick tree over compressed prefix values, counting range membership in O(log n) per prefix.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-of-range-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/count-of-range-sum

## 1. Problem Statement

**Problem Summary:** Given an integer array nums and two integers lower and upper, return the number of range sums that lie within the range [lower, upper], inclusive. A range sum, S(i, j), is the sum of nums[i] through nums[j], for i less than or equal to j.

![](../images/count-of-range-sum/1785401170141-596738695.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, lower, upper |
| Output | The count of contiguous range sums lying within [lower, upper] |
| Goal | Count without computing and checking every range sum independently |
| Constraints | 1 <= nums.length <= 100000; values and lower/upper fit comfortably in 64-bit range |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A range sum is a difference of two prefix sums | Reduce to counting pairs of prefix sums whose difference falls within a range |
| Values can be negative, ruling out a simple sliding window | A structure that can efficiently count "how many earlier prefix sums fall in a range," such as a Fenwick tree over compressed prefix values |

---

## 3. Understand the Problem

Every contiguous range sum S(i, j) equals prefix[j plus 1] minus prefix[i], where prefix is the running sum array. The task is to count how many such (i, j) pairs produce a difference that falls between lower and upper, inclusive.

> **Analogy: Counting Pairs of Milestones a Fixed Distance Apart**
> 
> Picture markers along a number line, one for each running total as you walk through the array. Two markers, taken in order, define a "range sum," the distance between them. The task is to count how many pairs of markers are a distance apart that falls within an acceptable window.

![](../images/count-of-range-sum/1785401171886-750636642.png)

*Every range sum is the difference between two prefix sums*

---

## 4. Understand with Examples

### Example: nums = [-2, 5, -1], lower = -2, upper = 2

The qualifying range sums are S(0,0) = -2, S(2,2) = -1, and S(0,2) = 2, giving a count of 3.

### Example: nums = [0], lower = 0, upper = 0

The only range sum is S(0,0) = 0, which qualifies, giving a count of 1.

---

## 5. How Should We Think?

Before checking every pair of positions directly, notice that every range sum reduces to the difference between two entries of a single prefix sum array.

> 💡 **Building the Intuition**
> 
> Observation 1: S(i, j) equals prefix[j plus 1] minus prefix[i], so counting range sums in [lower, upper] is the same as counting ordered pairs of prefix sums whose difference lies in that range.  
>   
> Observation 2: For each prefix[j plus 1], the valid partners are every earlier prefix[i] satisfying prefix[j plus 1] minus upper is at most prefix[i], which is at most prefix[j plus 1] minus lower, a RANGE of acceptable earlier values, not a single exact one.  
>   
> Observation 3: Answering "how many earlier prefix values fall within a range" quickly, as new prefixes are processed one at a time, is exactly what a Fenwick tree (or a balanced search structure) over the compressed prefix values supports.  
>   
> Observation 4: Since prefix values can be large or negative, they are first compressed to ranks (their position among all the distinct prefix and prefix-shifted values that will ever be queried or inserted), so the Fenwick tree only needs indices from 1 up to the number of distinct values.

This leads to processing prefix sums one at a time, and for each one, querying a Fenwick tree over the compressed values for how many earlier prefix sums fall in the needed range, then inserting the current prefix sum for future queries.

---

## 6. Brute Force Solution

Build the prefix sum array, then check every pair of positions directly, counting how many produce a difference within [lower, upper].

### Step by step algorithm

- Build the prefix sum array from nums.
- For every pair i less than j (both indices into the prefix array), compute prefix[j] minus prefix[i].
- If that difference lies within [lower, upper], increment the count.

![](../images/count-of-range-sum/1785401173303-679641480.png)

*Brute force flow: every pair of prefix sums, checked directly*

**python**

```python
def count_range_sum(nums, lower, upper):
    n = len(nums)
    prefix = [0] * (n + 1)
    for i in range(n):
        prefix[i + 1] = prefix[i] + nums[i]

    count = 0
    for i in range(n + 1):
        for j in range(i + 1, n + 1):
            s = prefix[j] - prefix[i]                # every pair, checked directly
            if lower <= s <= upper:
                count += 1
    return count
```

**java**

```java
public class Main {
    static int countRangeSum(int[] nums, long lower, long upper) {
        int n = nums.length;
        long[] prefix = new long[n + 1];
        for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + nums[i];

        int count = 0;
        for (int i = 0; i <= n; i++) {
            for (int j = i + 1; j <= n; j++) {
                long s = prefix[j] - prefix[i];             // every pair, checked directly
                if (s >= lower && s <= upper) count++;
            }
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countRangeSum(vector<int>& nums, long long lower, long long upper) {
    int n = nums.size();
    vector<long long> prefix(n + 1, 0);
    for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + nums[i];

    int count = 0;
    for (int i = 0; i <= n; i++) {
        for (int j = i + 1; j <= n; j++) {
            long long s = prefix[j] - prefix[i];              // every pair, checked directly
            if (s >= lower && s <= upper) count++;
        }
    }
    return count;
}
```

### Why the code is written this way

- The prefix sum array is built once, turning every range sum into a single subtraction.
- Every pair of prefix indices is still checked explicitly, which is where the quadratic cost comes from.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), every pair of prefix indices is examined.  
> **Space:** O(n) for the prefix sum array.

**Limitation:** for each new prefix value, the check against every earlier prefix value is repeated independently, when in fact "how many earlier prefixes fall in a range" can be answered incrementally as prefixes are processed one at a time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every pair is wasteful: as prefix values are processed left to right, the question at each step is always the same shape, "how many previously seen values fall within a specific range," which does not require re-scanning everything seen so far.  
>   
> What structure answers that question efficiently: a Fenwick tree (binary indexed tree) that supports adding a value and querying a prefix count in O(log n), letting a RANGE count be found as one query minus another.  
>   
> Why compress the values first: prefix sums, and the shifted values (prefix minus lower, prefix minus upper) used in queries, can be large or negative, so they are mapped to small positive ranks before being used as Fenwick tree indices.  
>   
> The core idea: process prefix sums left to right, and for each one, query the Fenwick tree for how many earlier prefix sums fall within [current minus upper, current minus lower], then insert the current prefix sum for future queries.

Collect every prefix sum value, along with prefix sum minus lower and prefix sum minus upper for every prefix, and compress them all to ranks. Process prefix sums left to right: for each one, query the Fenwick tree for how many earlier prefix sums have rank within the needed range, add that to the count, then insert the current prefix sum's rank into the tree.

---

## 9. Optimized Solution

![](../images/count-of-range-sum/1785401174786-625774122.png)

*Optimized flow: compress prefix values to ranks, use a Fenwick tree to count range membership*

**python**

```python
def count_range_sum(nums, lower, upper):
    n = len(nums)
    prefix = [0] * (n + 1)
    for i in range(n):
        prefix[i + 1] = prefix[i] + nums[i]

    candidates = set()
    for s in prefix:
        candidates.update([s, s - lower, s - upper])       # every value ever inserted or queried
    sorted_vals = sorted(candidates)
    rank = {v: i + 1 for i, v in enumerate(sorted_vals)}
    m = len(sorted_vals)
    bit = [0] * (m + 1)

    def update(i):
        while i <= m:
            bit[i] += 1
            i += i & (-i)

    def query(i):
        s = 0
        while i > 0:
            s += bit[i]
            i -= i & (-i)
        return s

    count = 0
    update(rank[prefix[0]])
    for j in range(1, n + 1):
        lo_r = rank[prefix[j] - upper]                        # earlier prefixes in [prefix[j]-upper, prefix[j]-lower]
        hi_r = rank[prefix[j] - lower]
        count += query(hi_r) - query(lo_r - 1)
        update(rank[prefix[j]])
    return count
```

**java**

```java
import java.util.*;

public class Main {
    static int[] bit;
    static int m;

    static void update(int i) {
        for (; i <= m; i += i & (-i)) bit[i]++;
    }

    static int query(int i) {
        int s = 0;
        for (; i > 0; i -= i & (-i)) s += bit[i];
        return s;
    }

    static int countRangeSum(int[] nums, long lower, long upper) {
        int n = nums.length;
        long[] prefix = new long[n + 1];
        for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + nums[i];

        TreeSet<Long> candidates = new TreeSet<>();
        for (long s : prefix) { candidates.add(s); candidates.add(s - lower); candidates.add(s - upper); }
        Map<Long, Integer> rank = new HashMap<>();
        int idx = 1;
        for (long v : candidates) rank.put(v, idx++);
        m = candidates.size();
        bit = new int[m + 1];

        int count = 0;
        update(rank.get(prefix[0]));
        for (int j = 1; j <= n; j++) {
            int loR = rank.get(prefix[j] - upper);              // earlier prefixes in this rank range
            int hiR = rank.get(prefix[j] - lower);
            count += query(hiR) - query(loR - 1);
            update(rank.get(prefix[j]));
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> bit;
int m;

void update(int i) { for (; i <= m; i += i & (-i)) bit[i]++; }
int query(int i) { int s = 0; for (; i > 0; i -= i & (-i)) s += bit[i]; return s; }

int countRangeSum(vector<int>& nums, long long lower, long long upper) {
    int n = nums.size();
    vector<long long> prefix(n + 1, 0);
    for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + nums[i];

    vector<long long> candidates;
    for (long long s : prefix) { candidates.push_back(s); candidates.push_back(s - lower); candidates.push_back(s - upper); }
    sort(candidates.begin(), candidates.end());
    candidates.erase(unique(candidates.begin(), candidates.end()), candidates.end());
    auto rankOf = [&](long long v) {
        return (int)(lower_bound(candidates.begin(), candidates.end(), v) - candidates.begin()) + 1;
    };
    m = candidates.size();
    bit.assign(m + 1, 0);

    int count = 0;
    update(rankOf(prefix[0]));
    for (int j = 1; j <= n; j++) {
        int loR = rankOf(prefix[j] - upper);                    // earlier prefixes in this rank range
        int hiR = rankOf(prefix[j] - lower);
        count += query(hiR) - query(loR - 1);
        update(rankOf(prefix[j]));
    }
    return count;
}
```

### Why This Works

Since S(i, j) equals prefix[j] minus prefix[i], counting qualifying range sums ending at j is exactly counting earlier prefix values falling within [prefix[j] minus upper, prefix[j] minus lower]. A Fenwick tree over the compressed prefix values supports both inserting a new prefix and querying how many fall at or below a given rank in O(log n), so a range count is just two such queries subtracted, letting the whole array be processed in O(n log n).

> **Time and Space Complexity**
> 
> **Time:** O(n log n), n Fenwick tree updates and queries, each O(log n).  
> **Space:** O(n), for the prefix sums, the compressed rank mapping, and the Fenwick tree.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every pair of prefix sums) | O(n squared) | O(n) | Correct, but does not scale for large n. |
| Optimized (compressed Fenwick tree over prefix sums) | O(n log n) | O(n) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

Count of Range Sum is a direct application of "reduce range sums to prefix sum differences," combined with a Fenwick tree to efficiently count how many earlier prefix values fall within a needed range as new prefixes are processed one at a time.

### Common Mistakes

- Forgetting to include the shifted query values (prefix minus lower, prefix minus upper) when building the coordinate compression, which would make later lookups fail.
- Off-by-one errors in the Fenwick tree's range query, remember a range count is query(hi) minus query(lo minus 1), not query(hi) minus query(lo).
- Inserting the current prefix into the tree before querying against it, which would incorrectly count a range sum against itself.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All range sums are outside [lower, upper] | The count is 0. |
| lower equals upper | Only range sums exactly equal to that single value are counted. |

### Interview Tips

Stating the reduction to prefix sum differences first, then explaining why a Fenwick tree over compressed values answers "how many earlier prefixes are in this range" efficiently, demonstrates the full reasoning chain clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every pair of prefix sums"**, think: process prefixes one at a time, and use a Fenwick tree over compressed values to count how many earlier ones fall in the needed range.

### Interview Follow-up Questions

- How would a merge-sort-based counting approach solve this same problem, and how does it compare to the Fenwick tree approach?
- Why is coordinate compression necessary here, and what would break without it?
- How would this problem change if range updates to nums were also allowed between queries?

### Pattern Connections

- Any "count pairs with a difference in a range" problem, solvable with a Fenwick tree or balanced search structure over compressed values.
- Range Sum Query problems in general, which rely on the same prefix-sum-difference reduction, just without a range-count requirement.

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time; the optimized Fenwick tree approach runs in O(n log n) time. Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** reduce range sums to prefix sum differences, then count qualifying pairs with a Fenwick tree over compressed values.
- **Core Idea:** process prefix sums one at a time, querying a Fenwick tree for how many earlier prefixes fall within the range needed to make the current difference qualify.
- **Time:** O(n squared) for the brute force, O(n log n) for the optimized Fenwick tree approach.
- **Space:** O(n) for both.
- **Most Important Observation:** every range sum is a difference of two prefix sums, turning this into a range-counting problem over a single 1D sequence of values.
- **Interview Difficulty:** the prefix-sum reduction is standard; correctly compressing coordinates and querying a Fenwick tree range is the harder, higher-value part.
- **One line memory trick:** range sums are prefix differences, count them with a Fenwick tree over compressed prefix values.

---

# Practice in the code editor

## Problem

Given an integer array nums and two integers lower and upper, return the number of range sums that lie in [lower, upper] inclusive.

Range sum S(i, j) is defined as the sum of the elements in nums between indices i and j inclusive, where i <= j.

Notes:
- Every pair (i, j) with i <= j is a separate range, so single elements count as ranges too.
- Sums can exceed the 32 bit integer range because nums[i] can be as large as 2^31 - 1. Use 64 bit arithmetic for prefix sums.

Input format: the first line contains three integers n, lower and upper. The second line contains the n integers of nums separated by spaces.

Output format: print a single integer, the number of range sums S(i, j) with lower <= S(i, j) <= upper.

## Examples

**Example 1**

```
Input:  nums = [-2,5,-1], lower = -2, upper = 2
Output: 3
```

The three ranges are: [0,0], [2,2], and [0,2] and their respective sums are: -2, -1, 2.
**Example 2**

```
Input:  nums = [0], lower = 0, upper = 0
Output: 1
```

The only range is [0,0] with sum 0, which lies in [0, 0].
**Example 3**

```
Input:  nums = [1,2,3,4,5], lower = 5, upper = 10
Output: 7
```

The ranges with sums in [5, 10] are [4,4] = 5, [1,2] = 5, [2,3] = 7, [3,4] = 9, [0,2] = 6, [1,3] = 9 and [0,3] = 10, which is 7 ranges.

## Constraints

- `1 <= nums.length <= 10^5`
- `-2^31 <= nums[i] <= 2^31 - 1`
- `-10^5 <= lower <= upper <= 10^5`
- `The answer is guaranteed to fit in a 32-bit integer.`

## Hints

<details><summary>Hint 1</summary>

Every range sum S(i, j) equals prefix[j+1] minus prefix[i]; reduce the problem to counting pairs of prefix sums with a difference in range.

</details>

<details><summary>Hint 2</summary>

Compress every prefix sum, and every prefix sum shifted by lower and by upper, into small ranks.

</details>

<details><summary>Hint 3</summary>

Process prefix sums left to right, using a Fenwick tree to query how many earlier prefixes fall within the needed rank range before inserting the current one.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long lower, upper;
    cin >> n >> lower >> upper;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the number of range sums lying within [lower, upper].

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
        long lower = sc.nextLong(), upper = sc.nextLong();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the number of range sums lying within [lower, upper].
    }
}

```

**python**

```python
def main():
    n, lower, upper = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the number of range sums lying within [lower, upper].


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, lower, upper] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the number of range sums lying within [lower, upper].

```

## Sample test cases

**Test 1**

Input:

```
3 -2 2
-2 5 -1
```

Expected output:

```
3
```
**Test 2**

Input:

```
1 0 0
0
```

Expected output:

```
1
```

