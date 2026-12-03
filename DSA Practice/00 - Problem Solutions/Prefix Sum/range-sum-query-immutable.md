# Range Sum Query - Immutable

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: prefix-sum · Category: Prefix Sum

> Brute force to optimized: walking the range on every call versus a precomputed prefix sum array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/range-sum-query-immutable  
Code editor: https://algorithmxlr8.io/solve-dsa/range-sum-query-immutable

## 1. Problem Statement

Design a data structure that, given a fixed integer array **nums**, can efficiently answer multiple queries asking for the sum of elements between two indices **left** and **right** (inclusive).

![](../images/range-sum-query-immutable/1784971294490-841536969.png)

*Precompute prefix sums once, then answer every range query with a single subtraction*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array fixed after construction, then a sequence of sumRange(left, right) queries |
| Output | sumRange returns the sum of nums[left] through nums[right] inclusive, for each query |
| Goal | Answer every query in O(1) time after an initial O(n) setup, since nums never changes |
| Constraints | 1 <= nums.length <= 10000, -100000 <= nums[i] <= 100000, 0 <= left <= right < nums.length, at most 10000 calls to sumRange |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The same array is queried repeatedly, and the array itself never changes | Precompute once in the constructor, answer every query cheaply afterward |
| Need the sum of an arbitrary contiguous range, many times | Prefix sums: precompute cumulative sums so any range sum becomes a single subtraction |
| A range sum equals a running total up to right minus a running total up to left minus 1 | One array of running totals answers every possible range query in O(1) |

---

## 3. Understand the Problem

Design a data structure that, given a fixed integer array **nums**, can efficiently answer multiple queries asking for the sum of elements between two indices **left** and **right** (inclusive).

> **Analogy: A Running Odometer Reading for Instant Trip Distances**
> 
> Like a car's odometer that records the total distance traveled at every single mile marker; to find the distance between any two markers, there is no need to re-drive the route, just subtract one odometer reading from another.

![](../images/range-sum-query-immutable/1784971296344-466417032.png)

*The distance between two points is just the difference between two running readings*

---

## 4. Understand with Examples

### Example: nums = [-2, 0, 3, -5, 2, -1], several sumRange calls

| Query | Result | Why |
|---|---|---|
| sumRange(0, 2) | -2 + 0 + 3 = 1 | This sums exactly the three elements from index 0 through index 2, inclusive of both endpoints |
| sumRange(2, 5) | 3 + (-5) + 2 + (-1) = -1 | This sums the four elements from index 2 through index 5, a completely different, overlapping range than the previous query |
| sumRange(0, 5) | -2 + 0 + 3 + (-5) + 2 + (-1) = -3 | This sums the entire array, since the range spans from the very first index to the very last |

### Edge case: left equals right

When left and right refer to the same index, sumRange should return just that single element's value, since the range contains exactly one element, giving for example sumRange(3, 3) equal to nums[3] alone, which here is **-5**.

---

## 5. How Should We Think?

Before writing any code, notice the defining feature of this problem: the same array is queried over and over, many times, and it never changes in between. That single fact is what should shape the entire approach, since anything computed once can be reused across every future query.

> 💡 **Building the Intuition**
> 
> Observation 1: A single sumRange call can always be answered correctly by just walking from left to right and adding up every element in between, but doing that fresh for every one of potentially thousands of queries repeats an enormous amount of identical work, since many queries overlap heavily with each other.  
>   
> Observation 2: What actually changes between two different range-sum answers is only which elements are included, and that is completely determined by two boundaries, so if the running total up to any given index were already known in advance, any range sum could be recovered by simple subtraction instead of a fresh walk.  
>   
> Observation 3: Precomputing, once, the cumulative sum of every prefix of the array, the sum of the first 0 elements, the first 1 element, the first 2 elements, and so on, captures exactly that running total at every possible boundary, all in a single O(n) pass done just once, at construction time.  
>   
> Observation 4: Once that prefix array exists, the sum of any range from left to right is just prefix[right + 1] minus prefix[left], since the larger prefix already includes everything the smaller one does, plus exactly the extra elements the range actually needs, and subtracting removes exactly the part that should not be counted.  
>   
> Whenever the same fixed data is queried repeatedly for a range sum, precompute a running prefix sum once, and answer every future range query with a single subtraction instead of ever re-scanning the data.

This prefix sum idea is one of the most foundational and widely reused techniques in all of array processing, appearing again and again whenever a problem needs fast, repeated access to the sum, count, or aggregate of a contiguous range.

---

## 6. Brute Force Solution

Store the array directly, and for every sumRange call, walk from left to right, adding up every element along the way.

### Step by step algorithm

- Store the input array as-is in the constructor, with no precomputation at all.
- For every sumRange(left, right) call, loop from index left to index right, adding each element to a running total.
- Return that running total once the loop finishes.

**python**

```python
class NumArray:
    def __init__(self, nums):
        self.nums = nums

    def sum_range(self, left, right):
        total = 0
        for i in range(left, right + 1):                          # walks the range fresh on every single call
            total += self.nums[i]
        return total


if __name__ == "__main__":
    num_array = NumArray([-2, 0, 3, -5, 2, -1])
    print(num_array.sum_range(0, 2))
    print(num_array.sum_range(2, 5))
    print(num_array.sum_range(0, 5))
```

**java**

```java
import java.util.*;

public class Main {
    class NumArray {
        int[] nums;

        NumArray(int[] nums) {
            this.nums = nums;
        }

        int sumRange(int left, int right) {
            int total = 0;
            for (int i = left; i <= right; i++) {                          // walks the range fresh on every single call
                total += nums[i];
            }
            return total;
        }
    }

    public static void main(String[] args) {
        NumArray numArray = new NumArray(new int[]{-2, 0, 3, -5, 2, -1});
        System.out.println(numArray.sumRange(0, 2));
        System.out.println(numArray.sumRange(2, 5));
        System.out.println(numArray.sumRange(0, 5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class NumArray {
public:
    vector<int> nums;

    NumArray(vector<int>& nums) {
        this->nums = nums;
    }

    int sumRange(int left, int right) {
        int total = 0;
        for (int i = left; i <= right; i++) {                            // walks the range fresh on every single call
            total += nums[i];
        }
        return total;
    }
};

int main() {
    vector<int> nums = {-2, 0, 3, -5, 2, -1};
    NumArray numArray(nums);
    cout << numArray.sumRange(0, 2) << endl;
    cout << numArray.sumRange(2, 5) << endl;
    cout << numArray.sumRange(0, 5) << endl;
    return 0;
}
```

### Why the code is written this way

- The constructor does nothing beyond storing a reference to the array, since the brute force intentionally defers all actual work to query time rather than doing any upfront preparation.
- The loop bound is left to right inclusive, not exclusive, since the range sumRange(left, right) is explicitly defined to include both endpoints.
- A running total is accumulated with a simple addition inside the loop, rather than any more complex bookkeeping, since a plain sum is all a single, isolated query needs.

---

## 7. Analyze the Brute Force

Every element within the requested range is directly added exactly once, so the returned sum is always correct.

> **Time and Space Complexity**
> 
> **Time:** O(1) for the constructor, but O(n) for every single sumRange call in the worst case, since a call spanning the whole array walks every element.  
> **Space:** O(n), for storing a copy of, or reference to, the original array.

**Limitation:** if sumRange is called q times, the total work across all queries can reach O(n times q) in the worst case, which becomes very slow once both the array and the number of queries grow large, even though the array itself never changes between calls.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force's real waste is temporal, not logical: it re-derives, from scratch, the exact same running totals for overlapping portions of the array on every single call, even though nums never changes between one query and the next. If that running total were computed once, ahead of time, for every possible starting boundary, the specific value needed for any future range query would already be sitting there, ready to be looked up instead of recomputed. Concretely, keeping a running cumulative sum, prefix[i] equal to the sum of the first i elements, lets any range sum from left to right be recovered as prefix[right + 1] minus prefix[left], since prefix[right + 1] already includes the range being asked about, and everything before it, and subtracting prefix[left] removes exactly that extra leading part, leaving only the range itself. This shifts all the real work into a single O(n) pass done once, at construction time, leaving each individual query as a single O(1) subtraction.

Precompute a prefix sum array in the constructor, where prefix[i] holds the sum of the first i elements of nums, with prefix[0] equal to 0, representing an empty prefix. Then sumRange(left, right) is answered directly as prefix[right + 1] minus prefix[left], a single subtraction with no loop needed at query time at all.

---

## 9. Optimized Solution

Build the prefix sum array once, then answer every query with a single subtraction.

### Dry run for nums = [-2, 0, 3, -5, 2, -1]

| Step | Result | Why |
|---|---|---|
| Build prefix array: prefix[0] = 0 | starts at 0, representing the sum of zero elements | An empty prefix has nothing in it, so its sum is trivially 0, which is what makes the subtraction formula work correctly even for a range starting at index 0 |
| prefix[1] = prefix[0] + nums[0] = 0 + (-2) = -2 | running total after including nums[0] | Each prefix entry adds exactly one more element to the running total from the previous entry |
| Continuing: prefix = [0, -2, -2, 1, -4, -2, -3] | the complete prefix array, one entry longer than nums | Every one of the 6 elements of nums has now been folded into a running cumulative total, with one extra leading 0 |
| sumRange(0, 2): prefix[3] - prefix[0] = 1 - 0 = 1 | matches the direct sum of -2 + 0 + 3 | prefix[3] already includes everything from index 0 through index 2, and prefix[0] is 0, so the subtraction leaves exactly that range's sum |
| sumRange(2, 5): prefix[6] - prefix[2] = -3 - (-2) = -1 | matches the direct sum of 3 + (-5) + 2 + (-1) | prefix[6] includes everything through index 5, and prefix[2] includes everything up through index 1; subtracting removes exactly the part before index 2, leaving indices 2 through 5 |

![](../images/range-sum-query-immutable/1784971298083-424440837.png)

*Building the prefix array once, then reading off any range sum as a single subtraction*

**python**

```python
class NumArray:
    def __init__(self, nums):
        n = len(nums)
        self.prefix = [0] * (n + 1)                               # one extra slot: prefix[0] represents an empty range
        for i in range(n):
            self.prefix[i + 1] = self.prefix[i] + nums[i]              # build the running total in a single pass

    def sum_range(self, left, right):
        return self.prefix[right + 1] - self.prefix[left]              # O(1): one subtraction, no loop at all


if __name__ == "__main__":
    num_array = NumArray([-2, 0, 3, -5, 2, -1])
    print(num_array.sum_range(0, 2))
    print(num_array.sum_range(2, 5))
    print(num_array.sum_range(0, 5))
```

**java**

```java
import java.util.*;

public class Main {
    class NumArray {
        int[] prefix;

        NumArray(int[] nums) {
            int n = nums.length;
            prefix = new int[n + 1];                                        // one extra slot: prefix[0] represents an empty range
            for (int i = 0; i < n; i++) {
                prefix[i + 1] = prefix[i] + nums[i];                             // build the running total in a single pass
            }
        }

        int sumRange(int left, int right) {
            return prefix[right + 1] - prefix[left];                            // O(1): one subtraction, no loop at all
        }
    }

    public static void main(String[] args) {
        NumArray numArray = new NumArray(new int[]{-2, 0, 3, -5, 2, -1});
        System.out.println(numArray.sumRange(0, 2));
        System.out.println(numArray.sumRange(2, 5));
        System.out.println(numArray.sumRange(0, 5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class NumArray {
public:
    vector<int> prefix;

    NumArray(vector<int>& nums) {
        int n = (int)nums.size();
        prefix.assign(n + 1, 0);                                          // one extra slot: prefix[0] represents an empty range
        for (int i = 0; i < n; i++) {
            prefix[i + 1] = prefix[i] + nums[i];                               // build the running total in a single pass
        }
    }

    int sumRange(int left, int right) {
        return prefix[right + 1] - prefix[left];                              // O(1): one subtraction, no loop at all
    }
};

int main() {
    vector<int> nums = {-2, 0, 3, -5, 2, -1};
    NumArray numArray(nums);
    cout << numArray.sumRange(0, 2) << endl;
    cout << numArray.sumRange(2, 5) << endl;
    cout << numArray.sumRange(0, 5) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n) for the constructor's one-time prefix computation, and O(1) for every individual sumRange call afterward.  
> **Space:** O(n), for the prefix array, one element longer than the original array.

### Why This Works

prefix[i] is defined as the sum of nums[0] through nums[i-1], so prefix[right+1] is the sum of everything from the start of the array up through index right, and prefix[left] is the sum of everything from the start up through index left minus 1, exactly the part that should not be included in the range. Subtracting the second from the first cancels out that unwanted leading portion entirely, leaving precisely the sum of nums[left] through nums[right], with no element double-counted or missed.

| Expression | What it represents |
|---|---|
| prefix[right + 1] | The sum of every element from index 0 up to and including index right |
| prefix[left] | The sum of every element from index 0 up to but not including index left, exactly the portion to exclude |
| prefix[right + 1] minus prefix[left] | The sum of exactly the elements from index left to index right, inclusive |

### Code walkthrough

- The prefix array is allocated with one extra slot beyond nums' own length, since prefix[0] represents the sum of zero elements, a value that has no corresponding index in nums itself.
- Each entry is built directly from the previous one, so the entire array is constructed in a single linear pass, never revisiting an earlier element.
- sumRange itself contains no loop at all, just one array lookup for each of the two prefix values and one subtraction, which is what makes every single query O(1) regardless of how wide the requested range is.
- The off-by-one shift, using prefix[right + 1] rather than prefix[right], is what correctly makes the upper bound of the query inclusive, matching the problem's own definition of sumRange.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (walk the range on every call) | O(1) construct, O(n) per query | O(n) | Every call re-walks its own range from scratch, with no work shared between queries |
| Optimized (precomputed prefix sums) | O(n) construct, O(1) per query | O(n) | All the real work happens once, at construction; every query afterward is a single subtraction |

---

## 11. Key Takeaways

This problem is the foundational, textbook introduction to the prefix sum technique: whenever the same fixed array needs repeated range-sum queries, trading a one-time O(n) preprocessing cost for O(1) per query is almost always the right move.

### Common mistakes

- Off-by-one errors in the prefix array's indexing, most commonly forgetting the extra leading 0 slot, which shifts every subsequent lookup by one position and silently produces wrong answers.
- Recomputing the prefix sums, or any part of them, inside sumRange itself, instead of doing it once in the constructor, which defeats the entire purpose of the optimization.
- Using prefix[right] instead of prefix[right + 1], which would incorrectly exclude the element at index right from the range sum, since sumRange's right boundary is meant to be inclusive.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A query where left equals right | Correctly returns just that single element's value, since prefix[right + 1] minus prefix[left] collapses to exactly one element's contribution |
| A query covering the entire array | Correctly returns the total sum of the whole array, since the final prefix entry holds the complete running total and prefix[0] is 0 |

### Interview tips

- Explicitly name the technique as "prefix sums" and mention its O(n) construction plus O(1) query tradeoff up front, since interviewers are often specifically listening for that vocabulary and complexity framing on this exact problem.

> **If The Interviewer Says This, Think This**
> 
> "The same array or data is queried repeatedly for a range sum, or range aggregate, and the data itself does not change" points toward prefix sums: precompute cumulative totals once, then answer every future range query with a single subtraction.

### Interview Follow-up Questions

- What if the array could be updated between queries, a mix of point updates and range sum queries? A plain prefix sum array breaks down, since a single update would require rebuilding the entire array; a Fenwick tree, also called a Binary Indexed Tree, or a segment tree supports both operations in O(log n) each instead.
- How would you extend this to a 2D grid, answering sum queries over rectangular sub-regions? Build a 2D prefix sum table using inclusion-exclusion, adding and subtracting overlapping rectangular regions, generalizing the same one-subtraction-per-query idea to two dimensions.
- What if queries needed the product of a range instead of the sum? The same prefix technique applies directly using running products instead of running sums, as long as division by zero, from a zero element in the array, is handled carefully, since it breaks the simple prefix-division approach.

### Pattern Connections

- The direct foundation for every other prefix-sum problem in this category, including Subarray Sum Equals K, Product of Array Except Self, and Range Sum Query 2D.
- Same "precompute once, query in O(1) forever after" philosophy as building a lookup table or memoization cache for any repeatedly-queried, unchanging piece of data.
- Same underlying cumulative-total idea used in Kadane's Algorithm and various sliding window problems, where a running sum is maintained incrementally rather than recomputed.

> **Complexity Summary**
> 
> Brute force: O(1) construction, O(n) per query, O(n) space.  
> Optimized (prefix sums): O(n) construction, O(1) per query, O(n) space.

---

## 12. Final Summary

- **Pattern:** Prefix sum precomputation for O(1) repeated range-sum queries
- **Core Idea:** Precompute a running cumulative sum once at construction time, then answer any range sum as a single subtraction between two prefix values
- **Time:** O(n) to build, O(1) per query
- **Space:** O(n), for the prefix array
- **Most Important Observation:** When the same fixed array is queried repeatedly for range sums, moving all the real work into a one-time O(n) setup makes every future query O(1)
- **Interview Difficulty:** Easy
- **One-line memory trick:** prefix[right plus 1] minus prefix[left] is the whole trick

---

# Practice in the code editor

## Problem

Given an integer array nums, handle multiple queries of the following type:
- Calculate the sum of the elements of nums between indices left and right inclusive where left <= right.

Implement the NumArray class:
- NumArray(int[] nums) Initializes the object with the integer array nums.
- int sumRange(int left, int right) Returns the sum of the elements of nums between indices left and right inclusive (i.e. nums[left] + nums[left + 1] + ... + nums[right]).

Indices start at 0 and both ends of the range are included, so sumRange(i, i) is just nums[i]. The array never changes between queries, so it can be preprocessed once, for example into prefix sums where prefix[i] is the sum of the first i elements, and then every query is answered in O(1) as prefix[right + 1] - prefix[left].

Input format: the first line contains n, the length of nums. The second line contains the n integers of nums separated by spaces. The third line contains q, the number of queries. Each of the next q lines contains two integers left and right.

Output format: for each query, in the given order, print the sum of nums[left..right] on its own line.

## Examples

**Example 1**

```
Input:  nums = [-2,0,3,-5,2,-1], queries = [[0,2],[2,5],[0,5]]
Output: [1,-1,-3]
```

sumRange(0, 2) = (-2) + 0 + 3 = 1. sumRange(2, 5) = 3 + (-5) + 2 + (-1) = -1. sumRange(0, 5) = (-2) + 0 + 3 + (-5) + 2 + (-1) = -3.

## Constraints

- `1 <= nums.length <= 10^4`
- `-10^5 <= nums[i] <= 10^5`
- `0 <= left <= right < nums.length`
- `At most 10^4 calls will be made to sumRange`

## Hints

<details><summary>Hint 1</summary>

Recomputing a range's sum by adding up every element in it, for every single query, wastes a lot of repeated work when there are many queries.

</details>

<details><summary>Hint 2</summary>

Precompute a prefix sum array once: prefix[i] holds the sum of every element from the start of nums up to (but not including) index i.

</details>

<details><summary>Hint 3</summary>

Any range sum from left to right (inclusive) can then be answered in O(1) as prefix[right + 1] minus prefix[left].

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];
    int q;
    cin >> q;
    vector<pair<int,int>> queries(q);
    for (int i = 0; i < q; i++) cin >> queries[i].first >> queries[i].second;

    // Write your solution here.
    // Precompute a prefix sum array once, then for each query [left, right],
    // print sum(nums[left..right]) (inclusive) on its own line.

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
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();
        int q = sc.nextInt();
        int[][] queries = new int[q][2];
        for (int i = 0; i < q; i++) {
            queries[i][0] = sc.nextInt();
            queries[i][1] = sc.nextInt();
        }

        // Write your solution here.
        // Precompute a prefix sum array once, then for each query [left, right],
        // print sum(nums[left..right]) (inclusive) on its own line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))
    q = int(input())
    queries = [tuple(map(int, input().split())) for _ in range(q)]

    # Write your solution here.
    # Precompute a prefix sum array once, then for each query (left, right),
    # print sum(nums[left..right]) (inclusive) on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);
const q = parseInt(data[2]);
const queries = [];
for (let i = 0; i < q; i++) {
  queries.push(data[3 + i].split(/\s+/).map(Number));
}

// Write your solution here.
// Precompute a prefix sum array once, then for each query [left, right],
// print sum(nums[left..right]) (inclusive) on its own line.

```

## Sample test cases

**Test 1**

Input:

```
6
-2 0 3 -5 2 -1
3
0 2
2 5
0 5
```

Expected output:

```
1
-1
-3
```

