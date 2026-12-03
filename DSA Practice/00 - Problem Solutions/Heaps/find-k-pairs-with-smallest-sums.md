# Find K Pairs with Smallest Sums

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: heaps, arrays · Category: Heaps

> Generating and sorting every pair versus a min heap that lazily generates only the pairs actually needed.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-k-pairs-with-smallest-sums  
Code editor: https://algorithmxlr8.io/solve-dsa/find-k-pairs-with-smallest-sums

## 1. Problem Statement

**Problem Summary:** Given two integer arrays nums1 and nums2, both sorted in ascending order, and an integer k, return the k pairs, one number from each array, with the smallest sums.

![](../images/find-k-pairs-with-smallest-sums/1786177421158-367711624.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | nums1 and nums2, two sorted arrays, and k, the number of pairs to return. |
| Output | A list of k pairs, one element from each array, sorted so that their sums are the smallest possible. |
| Constraint | If either array is empty, or their combined number of possible pairs is less than k, fewer than k pairs may be returned. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Min heap over candidate pairs, taking advantage of both arrays already being sorted to avoid generating every possible pair. |
| Difficulty | Intermediate |
| Tags | Heaps, Arrays |
| Interview Focus | Recognising that only a small, carefully chosen set of candidate pairs ever needs to be considered at once, since both arrays are already sorted. |

---

## 3. Understand the Problem

Since both arrays are sorted, the smallest possible pair sums tend to come from pairing early elements of each array together, though not exclusively, so a systematic way of exploring candidates in increasing sum order is needed.

> **Imagine two menus, a list of starters and a list of mains, each already sorted from cheapest to most expensive. Finding the k cheapest starter plus main combinations without checking every single combination means starting with the cheapest starter paired against the cheapest mains, and expanding outward only as needed, always considering the next logically cheapest new combination available.**
> 
> Analogy: Finding The Cheapest Combos From Two Sorted Menus

![](../images/find-k-pairs-with-smallest-sums/1786177422200-456785550.png)

*Pairing the smallest elements from each sorted array tends to give the smallest sums first*

---

## 4. Understand with Examples

### Example: nums1 equal to 1, 7, 11, nums2 equal to 2, 4, 6, k equal to 3

| Step | Result |
|---|---|
| Smallest sum pairs found in order | 1 and 2, 1 and 4, 1 and 6 |
| Answer | these three pairs |

### Example: nums1 equal to 1, 1, 2, nums2 equal to 1, 2, 3, k equal to 2

| Step | Result |
|---|---|
| Smallest sum pairs | 1 and 1, then 1 and 1 again, using the second 1 from nums1 |
| Answer | these two pairs |

### Edge case: k larger than the total number of possible pairs

Only as many pairs as actually exist can be returned, so the answer simply contains every possible pair, sorted by sum.

---

## 5. How Should We Think?

Generating every possible pair and sorting them all works but wastes effort on pairs that could never be among the smallest k. A min heap over carefully chosen candidates avoids this.

> 💡 **How Should We Think?**
> 
> Observation 1: Since both arrays are sorted, pairing nums1 at index i with nums2 at index 0 is always a reasonable early candidate, since increasing the nums2 index only ever increases the sum for a fixed nums1 index.  
>   
> Observation 2: Starting a min heap with the pairs formed by every nums1 index paired against nums2 index 0, up to k of them, covers a safe starting set of candidates that includes the true smallest sum pair.  
>   
> Observation 3: Each time the current smallest sum pair is pulled from the heap and added to the answer, the next logical candidate to consider is the same nums1 index paired with the next nums2 index, since that is the next smallest sum reachable from that specific nums1 index.  
>   
> Observation 4: Repeating this pull and push process exactly k times, or until the heap is empty, correctly produces the k smallest sum pairs in order.

![](../images/find-k-pairs-with-smallest-sums/1786177422883-292249844.png)

*A min heap always gives the next smallest sum pair, and pulling one candidate reveals the next one to consider*

Using the sorted order of both arrays to generate only the necessary candidate pairs, one at a time through a heap, avoids ever generating the full set of possible pairs.

---

## 6. Brute Force Solution

Generate every possible pair combining an element from nums1 with an element from nums2, sort them all by their sum, and take the first k.

### Step by step algorithm

- For every element in nums1 and every element in nums2, form a pair and compute its sum.
- Sort all these pairs by their sum.
- Return the first k pairs from this sorted list.

![](../images/find-k-pairs-with-smallest-sums/1786177423650-402135533.png)

*Brute force, generate every pair, sort them all by sum, and take the smallest k*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> kSmallestPairs(vector<int>& nums1, vector<int>& nums2, int k) {
    vector<vector<int>> allPairs;
    for (int a : nums1) {
        for (int b : nums2) {
            allPairs.push_back({a, b});      // generates every possible pair
        }
    }
    sort(allPairs.begin(), allPairs.end(), [](vector<int>& p1, vector<int>& p2) {
        return (p1[0] + p1[1]) < (p2[0] + p2[1]);
    });
    if ((int)allPairs.size() > k) allPairs.resize(k);
    return allPairs;
}
```

**java**

```java
import java.util.*;

public class Main {
    List<int[]> kSmallestPairs(int[] nums1, int[] nums2, int k) {
        List<int[]> allPairs = new ArrayList<>();
        for (int a : nums1) {
            for (int b : nums2) {
                allPairs.add(new int[]{a, b});    // generates every possible pair
            }
        }
        allPairs.sort((p1, p2) -> (p1[0] + p1[1]) - (p2[0] + p2[1]));
        return allPairs.subList(0, Math.min(k, allPairs.size()));
    }
}
```

**python**

```python
def k_smallest_pairs(nums1, nums2, k):
    all_pairs = [[a, b] for a in nums1 for b in nums2]   # generates every possible pair
    all_pairs.sort(key=lambda pair: pair[0] + pair[1])
    return all_pairs[:k]
```

### Why the code is written this way

- Every combination of the two arrays is generated first, guaranteeing the true smallest k pairs are somewhere within this full set.
- Sorting by sum and taking the first k directly matches the problem's requirement.

---

## 7. Analyze the Brute Force

This always finds the correct k smallest sum pairs, since every possible pair is generated and considered.

> **Note**
> 
> **Time:** O of m times n log of m times n, where m and n are the lengths of the two arrays, dominated by sorting every generated pair.  
> **Space:** O of m times n, for storing every generated pair.

**Limitation:** generating and sorting every single pair is wasteful when k is much smaller than the total number of possible pairs, since the vast majority of generated pairs are never actually needed.

---

## 8. Optimize the Solution

> 💡 **Why A Min Heap Over Careful Candidates Is Far More Efficient**
> 
> Why generating every pair is unnecessary: because both arrays are sorted, the next smallest sum pair is always found among a small, well defined set of candidates, without ever needing to look at pairs with a much larger nums2 index than currently explored.  
>   
> What changes: use a min heap, seeded with a safe initial set of candidate pairs, one per nums1 index paired against the first nums2 index. Repeatedly pull the smallest sum pair, add it to the answer, and push the next candidate pair from that same nums1 index, moving one step further into nums2.

Push into a min heap every pair formed by each nums1 index up to min of k and the length of nums1, paired with nums2 index 0. Repeatedly pop the smallest sum pair from the heap, add it to the answer, and if there is a next element in nums2 for that same nums1 index, push that new candidate pair into the heap. Stop once k pairs have been collected or the heap is empty.

---

## 9. Optimized Solution

The heap only ever holds a small, carefully maintained set of live candidates, never the full cross product of both arrays.

### Dry run for nums1 equal to 1, 7, 11, nums2 equal to 2, 4, 6, k equal to 3

| Step | Heap Action | Result Collected |
|---|---|---|
| seed | push 1,2 and 7,2 and 11,2 | none yet |
| pop 1,2, sum 3 | push 1,4, the next candidate for nums1 index 0 | 1,2 |
| pop 1,4, sum 5 | push 1,6 | 1,2 then 1,4 |
| pop 1,6, sum 7 | stop, 3 pairs collected | 1,2 then 1,4 then 1,6 |

![](../images/find-k-pairs-with-smallest-sums/1786177424367-366473370.png)

*Each popped pair reveals the next candidate pair to push into the heap*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> kSmallestPairs(vector<int>& nums1, vector<int>& nums2, int k) {
    vector<vector<int>> result;
    if (nums1.empty() || nums2.empty() || k <= 0) return result;

    auto cmp = [&](tuple<int,int,int>& a, tuple<int,int,int>& b) {
        return (nums1[get<0>(a)] + nums2[get<1>(a)]) > (nums1[get<0>(b)] + nums2[get<1>(b)]);
    };
    priority_queue<tuple<int,int,int>, vector<tuple<int,int,int>>, decltype(cmp)> heap(cmp);

    for (int i = 0; i < min((int)nums1.size(), k); i++) {
        heap.push({i, 0, 0});      // seed with each nums1 index paired against nums2 index 0
    }

    while (!heap.empty() && (int)result.size() < k) {
        auto [i, j, _] = heap.top(); heap.pop();
        result.push_back({nums1[i], nums2[j]});
        if (j + 1 < (int)nums2.size()) {
            heap.push({i, j + 1, 0});   // next candidate from the same nums1 index
        }
    }
    return result;
}
```

**java**

```java
import java.util.*;

public class Main {
    List<int[]> kSmallestPairs(int[] nums1, int[] nums2, int k) {
        List<int[]> result = new ArrayList<>();
        if (nums1.length == 0 || nums2.length == 0 || k <= 0) return result;

        PriorityQueue<int[]> heap = new PriorityQueue<>(
            (a, b) -> (nums1[a[0]] + nums2[a[1]]) - (nums1[b[0]] + nums2[b[1]])
        );
        for (int i = 0; i < Math.min(nums1.length, k); i++) {
            heap.offer(new int[]{i, 0});     // seed with each nums1 index paired against nums2 index 0
        }

        while (!heap.isEmpty() && result.size() < k) {
            int[] cur = heap.poll();
            result.add(new int[]{nums1[cur[0]], nums2[cur[1]]});
            if (cur[1] + 1 < nums2.length) {
                heap.offer(new int[]{cur[0], cur[1] + 1});   // next candidate from the same nums1 index
            }
        }
        return result;
    }
}
```

**python**

```python
import heapq


def k_smallest_pairs(nums1, nums2, k):
    result = []
    if not nums1 or not nums2 or k <= 0:
        return result

    heap = []
    for i in range(min(len(nums1), k)):
        heapq.heappush(heap, (nums1[i] + nums2[0], i, 0))   # seed with each nums1 index paired against nums2 index 0

    while heap and len(result) < k:
        _, i, j = heapq.heappop(heap)
        result.append([nums1[i], nums2[j]])
        if j + 1 < len(nums2):
            heapq.heappush(heap, (nums1[i] + nums2[j + 1], i, j + 1))   # next candidate from the same nums1 index

    return result
```

### Why This Works

Seeding the heap with each nums1 index paired against the very first nums2 index guarantees the true globally smallest sum pair is already present among the initial candidates, since any pair using a later nums2 index for the same nums1 index can only have an equal or larger sum. Every time a pair is popped and its next candidate along the same nums1 row is pushed, the heap always contains the next best possible continuation, guaranteeing pairs come out of the heap in correct, non decreasing sum order.

> **Note**
> 
> **Time:** O of k log of min of k and the length of nums1, since the heap never grows larger than roughly the size of nums1, and at most k pop and push cycles occur.  
> **Space:** O of min of k and the length of nums1, for the heap.

---

## 10. Complexity Comparison

![](../images/find-k-pairs-with-smallest-sums/1786177425832-461783922.png)

*The heap based approach avoids generating far more pairs than the k actually required*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate every pair, sort all of them | O of m times n log of m times n | O of m times n | Correct but wasteful when k is much smaller than the total pair count. |
| Min heap over careful candidates | O of k log k roughly | O(k) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a strong example of using a min heap to generate results in increasing order lazily, producing exactly as many candidates as needed rather than the full combinatorial set.

### Common Mistakes

- Seeding the heap with too many or too few initial candidates, either wasting memory or missing the true smallest pair.
- Forgetting to cap the initial seeding at min of k and the length of nums1, which can waste effort seeding far more candidates than could ever be needed.
- Pushing the wrong next candidate, incrementing the nums1 index instead of the nums2 index, which breaks the guarantee of exploring sums in the correct order.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Either array is empty | No pairs exist at all, the answer is an empty list. |
| k larger than the total number of possible pairs | Every possible pair is returned, sorted by sum. |
| Arrays with negative numbers | Handled correctly, since sums and heap ordering work the same regardless of sign. |

### Interview Tips

Explain the seeding strategy clearly, since choosing exactly which initial candidates guarantee correctness without wasting memory is the specific insight interviewers want demonstrated here.

> **Note**
> 
> If the interviewer asks **"why is it safe to only push the next nums2 index, not also increment the nums1 index"**, think: incrementing the nums1 index for a new starting pair is already handled by the initial seeding step, so only advancing along nums2 for a pair already popped avoids ever generating duplicate candidate pairs.

### Interview Follow-up Questions

- How would you adapt this to find the k largest sum pairs instead of the smallest?
- How would this change if there were three sorted arrays instead of two?
- Can you solve this without a heap, using pure two pointer techniques instead?

### Pattern Connections

- Merge K Sorted Lists, which uses the same min heap idea to always pull the next smallest available element across multiple sorted sources.
- Kth Smallest Element in a Sorted Matrix, which applies a very similar heap based lazy generation technique over a 2D sorted structure.

> **Note**
> 
> Brute force: O of m times n log of m times n time, O of m times n space. Optimized: O of k log k roughly, O(k) space.

---

## 12. Final Summary

- **Pattern:** min heap over carefully seeded candidate pairs, taking advantage of both arrays already being sorted.
- **Core Idea:** seed the heap with the smallest possible starting candidate for each nums1 index, and always push the next candidate along the same row after popping one.
- **Time:** O of m times n log of m times n for the brute force, roughly O of k log k for the optimized version.
- **Space:** O of m times n for the brute force, O(k) for the optimized version.
- **Most Important Observation:** only a small, well defined set of candidates ever needs to be live in the heap at once, never the full cross product of both arrays.
- **Interview Difficulty:** medium to hard, correctly reasoning about the seeding and expansion strategy is the main challenge.
- **One line memory trick:** seed with column 0 for every row, always push the next column after popping a pair.

---

# Practice in the code editor

## Problem

You are given two integer arrays nums1 and nums2 sorted in non-decreasing order and an integer k.

Define a pair (u, v) which consists of one element from the first array and one element from the second array. Pairs are formed from positions, so equal values at different positions give different pairs.

Return the k pairs (u1, v1), (u2, v2), ..., (uk, vk) with the smallest sums.

Note: the original LeetCode problem accepts the pairs in any order. In this version the order is fixed: sort all pairs by sum, then by u, then by v, and print the first k of that order.

Input format: the first line is n1, the second line has the n1 values of nums1, the third line is n2, the fourth line has the n2 values of nums2 and the fifth line is k.

Output format: print k lines, each pair as "u v", in the order described above.

## Examples

**Example 1**

```
Input:  nums1 = [1,7,11], nums2 = [2,4,6], k = 3
Output: [[1,2],[1,4],[1,6]]
```

All pairs ordered by sum are [1,2], [1,4], [1,6], [7,2], [7,4], [11,2], [7,6], [11,4], [11,6]. The first 3 are [1,2], [1,4] and [1,6].
**Example 2**

```
Input:  nums1 = [1,1,2], nums2 = [1,2,3], k = 2
Output: [[1,1],[1,1]]
```

The first two pairs by sum are [1,1] using the first 1 of nums1 and [1,1] using the second 1 of nums1, both with sum 2.
**Example 3**

```
Input:  nums1 = [0,5,9], nums2 = [0,1,8], k = 5
Output: [[0,0],[0,1],[5,0],[5,1],[0,8]]
```

The sums in increasing order are 0 (0+0), 1 (0+1), 5 (5+0), 6 (5+1) and 8 (0+8), so those five pairs are printed in that order.

## Constraints

- `1 <= nums1.length, nums2.length <= 10^5`
- `-10^9 <= nums1[i], nums2[i] <= 10^9`
- `nums1 and nums2 both are sorted in non-decreasing order`
- `1 <= k <= 10^4`
- `k <= nums1.length * nums2.length`

## Hints

<details><summary>Hint 1</summary>

The smallest pair is (nums1[0], nums2[0]).

</details>

<details><summary>Hint 2</summary>

Use a min-heap seeded with (nums1[i], nums2[0]) for the first k values of i.

</details>

<details><summary>Hint 3</summary>

When you pop (i, j), push (i, j + 1).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
1 7 11
3
2 4 6
3
```

Expected output:

```
1 2
1 4
1 6
```

