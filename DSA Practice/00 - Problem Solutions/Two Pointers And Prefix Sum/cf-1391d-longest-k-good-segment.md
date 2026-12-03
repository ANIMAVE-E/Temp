# Longest k-Good Segment

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: two-pointers, sliding-window, hashing · Category: Two Pointers And Prefix Sum

> Find the longest contiguous segment of an array containing at most k distinct values, using a sliding window maintained with a frequency map.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1391d-longest-k-good-segment  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1391d-longest-k-good-segment

## Problem Statement

Given an array a of n integers and an integer k, a segment is any sequence of 1 or more consecutive elements. A segment is called k-good if it contains at most k distinct values among its elements. Find and output the 1-indexed left and right endpoints of any longest k-good segment in the array.

![Among all contiguous segments of the array, find the longest one containing at most k distinct values.](../images/cf-1391d-longest-k-good-segment/1786444260298-274916081.png)

*Among all contiguous segments of the array, find the longest one containing at most k distinct values.*

| Field | Detail |
|---|---|
| Problem Summary | Find the longest contiguous segment of the array containing at most k distinct values. |
| Input | The array size n and the value k, followed by the n array values. |
| Output | The 1-indexed left and right endpoints of any longest k-good segment. |
| Constraints | 1 <= k <= n <= 5*10^5, 0 <= a_i <= 10^6. |
| Requirements | The chosen segment must be contiguous and must contain at most k distinct values. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sliding window with a frequency map, recognizing that the number of distinct values inside a window can be tracked incrementally as the window expands and shrinks across the array. |
| Difficulty | Intermediate |
| Tags | Two Pointers, Sliding Window, Hashing |
| Interview Focus | Combining a 2-pointer sliding window with a hashmap to maintain a running distinct-value count efficiently as the window moves across the array. |

---

## Understand the Problem

Whether a segment qualifies as k-good depends only on how many distinct values it contains, not on their specific arrangement. As a candidate window expands to the right, the number of distinct values inside it can only increase or stay the same, since adding an element either introduces a new value or repeats one already present, never removing one. This means once a window holds too many distinct values, shrinking it from the left is the natural way to bring the distinct count back within k.

> **A Simple Way to Picture This**
> 
> Picture a window sliding across the array, growing forward while it still holds at most k different kinds of values, and pulling its left edge forward the moment 1 too many different kinds sneak in.

---

## Understand with Examples

### Example: array [6, 5, 1, 2, 3, 2, 1, 4, 5], k = 3

The segment from position 3 to position 7, values 1, 2, 3, 2, 1, contains exactly 3 distinct values, 1, 2, and 3, satisfying the k-good condition across 5 elements, which turns out to be the longest such segment, giving the answer 3 to 7.

![The sliding window grows across the array while the number of distinct values inside stays at most k, shrinking from the left the moment it does not.](../images/cf-1391d-longest-k-good-segment/1786444262791-692607960.png)

*The sliding window grows across the array while the number of distinct values inside stays at most k, shrinking from the left the moment it does not.*

### Example: array [1, 2, 3], k = 1

Since every element here is distinct from its neighbors, no 2 consecutive elements can ever share the same value, meaning any segment longer than 1 element automatically contains more than 1 distinct value, so the best possible answer is any single element, for example position 1 to 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: whether a segment is k-good depends only on the count of distinct values inside it, which can be tracked with a frequency map.  
>   
> Observation 2: expanding a window's right edge can only ever increase or maintain its distinct value count, never decrease it.  
>   
> Observation 3: whenever the distinct count exceeds k, shrinking from the left is guaranteed to eventually bring it back to at most k, since removing elements can only decrease or maintain the distinct count.  
>   
> Observation 4: since both the window's edges only ever move forward across the whole scan, tracking the distinct count incrementally with a frequency map keeps every step efficient.

![As the window's right edge always moves forward and its left edge only ever catches up, the total work across the whole scan stays proportional to the array size.](../images/cf-1391d-longest-k-good-segment/1786444264759-764125812.png)

*As the window's right edge always moves forward and its left edge only ever catches up, the total work across the whole scan stays proportional to the array size.*

This turns the problem into a 2-pointer sliding window, paired with a frequency map tracking how many distinct values currently sit inside the window.

---

## Brute Force Solution

A brute force approach might check every possible contiguous segment directly, recounting its distinct values from scratch each time, and tracking the longest one satisfying the k-good condition.

### Step by step algorithm

- For each possible starting index of a segment.
- Extend the segment 1 element at a time, recomputing the set of distinct values seen so far.
- Whenever the distinct count exceeds k, stop extending this segment.
- Track the longest segment found that satisfies the k-good condition, along with its endpoints.
- Return the endpoints of the overall longest segment found across all starting indices.

![Recomputing the distinct value count from scratch for every possible starting index repeats work that a sliding window would avoid.](../images/cf-1391d-longest-k-good-segment/1786444266757-2502097.png)

*Recomputing the distinct value count from scratch for every possible starting index repeats work that a sliding window would avoid.*

**python**

```python
def brute_force(a, k):
    n = len(a)
    best_len = 0
    best_l, best_r = 0, 0
    for i in range(n):
        seen = set()
        for j in range(i, n):
            seen.add(a[j])
            if len(seen) <= k:
                if j - i + 1 > best_len:
                    best_len = j - i + 1
                    best_l, best_r = i, j
            else:
                break
    return best_l + 1, best_r + 1
```

**java**

```java
static int[] bruteForce(int[] a, int k) {
    int n = a.length;
    int bestLen = 0, bestL = 0, bestR = 0;
    for (int i = 0; i < n; i++) {
        Set<Integer> seen = new HashSet<>();
        for (int j = i; j < n; j++) {
            seen.add(a[j]);
            if (seen.size() <= k) {
                if (j - i + 1 > bestLen) { bestLen = j - i + 1; bestL = i; bestR = j; }
            } else break;
        }
    }
    return new int[]{bestL + 1, bestR + 1};
}
```

**cpp**

```cpp
pair<int,int> bruteForce(vector<int>& a, int k) {
    int n = a.size();
    int bestLen = 0, bestL = 0, bestR = 0;
    for (int i = 0; i < n; i++) {
        unordered_set<int> seen;
        for (int j = i; j < n; j++) {
            seen.insert(a[j]);
            if ((int)seen.size() <= k) {
                if (j - i + 1 > bestLen) { bestLen = j - i + 1; bestL = i; bestR = j; }
            } else break;
        }
    }
    return {bestL + 1, bestR + 1};
}
```

### Why the code is written this way

- Every possible starting index is tried directly, matching the problem's requirement of checking any valid segment.
- A set tracks distinct values seen so far within each starting index's inner loop.
- This approach correctly finds a valid answer, but repeats overlapping work across many different starting indices.

---

## Analyze the Brute Force

Since every possible starting index triggers its own inner scan with its own set of seen values, this approach takes time proportional to n squared in the worst case, which becomes far too slow once n reaches up to 5*10^5, especially since a sliding window can track the same distinct count incrementally without ever restarting from scratch.

> **Time and Space Complexity**
> 
> Time: O(n^2) in the worst case, from the nested scan over every starting index.  
> Space: O(n), for the set of seen values within each inner scan.

This motivates using a single sliding window across the array, paired with a frequency map that tracks the distinct count incrementally.

---

## Optimize the Solution

Maintain a frequency map as a window slides across the array, tracking how many times each value currently appears inside the window and how many distinct values that represents. Expand the window's right edge each step, and shrink its left edge whenever the distinct count exceeds k.

![A frequency map lets the sliding window's distinct value count be maintained in constant amortized time per step.](../images/cf-1391d-longest-k-good-segment/1786444268429-291889400.png)

*A frequency map lets the sliding window's distinct value count be maintained in constant amortized time per step.*

- Read the array and the value k.
- Maintain a frequency map counting occurrences of each value currently inside the window.
- Track a running count of how many distinct values currently have a nonzero frequency.
- Expand the window's right edge, incrementing the new value's frequency and updating the distinct count if it was newly introduced.
- While the distinct count exceeds k, shrink the window's left edge, decrementing frequencies and updating the distinct count when a value's frequency drops to 0.
- Track the longest window seen throughout the scan, along with its endpoints.

---

## Optimized Solution

### Dry run for array [6, 5, 1, 2, 3, 2, 1, 4, 5], k = 3

As the window expands through values 6, 5, 1, it holds exactly 3 distinct values, still within k. Adding value 2 next brings the distinct count to 4, exceeding k, so the left edge shrinks past 6, then past 5, bringing the window down to just 1, 2, holding 2 distinct values. Continuing to expand through 3, 2, 1, the window grows to hold 1, 2, 3, 2, 1, still exactly 3 distinct values, a window of length 5 spanning positions 3 through 7, which turns out to be the longest k-good segment found.

### Why This Works

Since adding an element to the window's right edge can only ever introduce a new distinct value or repeat an existing one, the distinct count never decreases as the window grows, meaning the left edge only ever needs to move forward, never backward, to bring an over-limit window back within k distinct values. The frequency map lets the distinct count be updated in constant time per step, since a value's contribution to the distinct count only changes when its frequency crosses between 0 and nonzero, and each array index enters and leaves the window at most once across the entire scan.

### Code walkthrough

**python**

```python
def solve(a, k):
    n = len(a)
    freq = {}
    left = 0
    distinct = 0
    best_len = 0
    best_l, best_r = 0, 0

    for right in range(n):
        v = a[right]
        if freq.get(v, 0) == 0:
            distinct += 1
        freq[v] = freq.get(v, 0) + 1

        while distinct > k:
            u = a[left]
            freq[u] -= 1
            if freq[u] == 0:
                distinct -= 1
            left += 1

        if right - left + 1 > best_len:
            best_len = right - left + 1
            best_l, best_r = left, right

    return best_l + 1, best_r + 1
```

**java**

```java
static int[] solve(int[] a, int k) {
    int n = a.length;
    Map<Integer, Integer> freq = new HashMap<>();
    int left = 0, distinct = 0, bestLen = 0, bestL = 0, bestR = 0;

    for (int right = 0; right < n; right++) {
        int v = a[right];
        if (freq.getOrDefault(v, 0) == 0) distinct++;
        freq.put(v, freq.getOrDefault(v, 0) + 1);

        while (distinct > k) {
            int u = a[left];
            freq.put(u, freq.get(u) - 1);
            if (freq.get(u) == 0) distinct--;
            left++;
        }

        if (right - left + 1 > bestLen) {
            bestLen = right - left + 1;
            bestL = left;
            bestR = right;
        }
    }

    return new int[]{bestL + 1, bestR + 1};
}
```

**cpp**

```cpp
pair<int,int> solve(vector<int>& a, int k) {
    int n = a.size();
    unordered_map<int,int> freq;
    int left = 0, distinct = 0, bestLen = 0, bestL = 0, bestR = 0;

    for (int right = 0; right < n; right++) {
        int v = a[right];
        if (freq[v] == 0) distinct++;
        freq[v]++;

        while (distinct > k) {
            int u = a[left];
            freq[u]--;
            if (freq[u] == 0) distinct--;
            left++;
        }

        if (right - left + 1 > bestLen) {
            bestLen = right - left + 1;
            bestL = left;
            bestR = right;
        }
    }

    return {bestL + 1, bestR + 1};
}
```

---

## Further Optimization (If Possible)

Since every array index must be examined at least once as the right edge of the window, and each index is added and removed from the frequency map at most once across the entire scan, this sliding window approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every array element must be considered at least once as a potential right edge of the window, so no approach can process fewer than n elements.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recount distinct values for every segment) | O(n^2) | O(n), for the set within each inner scan | Too slow for the given constraints, though simple to reason about. |
| Sliding window with a frequency map | O(n) | O(n), for the frequency map | The expected and correct approach, tracking the distinct count incrementally. |

---

## Key Takeaways

The core idea is that when a window's validity depends on a count that only ever grows as the window expands, here the number of distinct values, a sliding window paired with a frequency map can track that count incrementally in linear total time.

### Common Mistakes

- Recomputing the distinct value count from scratch after every shrink, instead of maintaining it incrementally with a frequency map.
- Forgetting to decrement the distinct count only when a value's frequency actually reaches 0, not simply whenever it decreases.
- Shrinking the window by more than necessary, instead of stopping as soon as the distinct count is at most k again.
- Reporting 0-indexed endpoints instead of the required 1-indexed endpoints in the final output.

### Edge Cases

| Case | Detail |
|---|---|
| k equal to the total number of distinct values in the whole array | Correctly handled, since the window can grow to cover the entire array. |
| k equal to 1 | Correctly handled, since the window can only ever grow while consecutive elements repeat the same value. |
| Every element in the array being identical | Correctly handled, since the entire array itself is always k-good for any k of at least 1. |
| The longest k-good segment occurring at the very end of the array | Correctly handled, since the window continues sliding all the way to the last index. |

### Interview Tips

This problem rewards recognizing that a sliding window's validity condition, here at most k distinct values, can be tracked incrementally with a frequency map rather than recomputed from scratch. Clearly explaining why the distinct count only ever grows as the window expands demonstrates strong sliding window technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the total count of all k-good segments instead of just the longest, think about how the same sliding window idea can be adapted to sum up valid segment counts at each right edge.  
>   
> If they say what if the array could be updated dynamically between queries, think about how maintaining the frequency map incrementally would need a different data structure to handle updates efficiently.  
>   
> If they say can you solve this without a hashmap, think about using an array-based frequency table instead, given the bounded range of possible values.

### Interview Follow up Questions

- How would you count the total number of k-good segments instead of just finding the longest one?
- How would this approach change if the array could be updated between queries?
- What would change if you needed exactly k distinct values instead of at most k?
- How would you adapt this approach if array values could be arbitrarily large instead of bounded by 10^6?

### Pattern Connections

- Sliding window with a frequency map, a recurring technique whenever a window's validity depends on counting distinct or repeated elements.
- 2-pointer window shrinking, a widely useful idea whenever a window's validity condition only ever gets worse as it grows, requiring the left edge to catch up.
- Maintaining running counts incrementally, a common theme whenever recomputing a count from scratch at every step would be wasteful.

> **Complexity Summary**
> 
> The sliding window with a frequency map approach runs in O(n) time, using O(n) space for the frequency map.

---

## Final Summary

- Pattern: sliding window combined with a frequency map tracking distinct value counts.
- Core Idea: a window's distinct count only ever grows as it expands, so shrinking from the left always restores the k-good condition.
- Time: O(n), since every index enters and leaves the frequency map at most once.
- Space: O(n), for the frequency map.
- Most Important Observation: the left edge only ever moves forward, keeping the total sliding window work linear across the whole scan.
- Interview Difficulty: intermediate, a strong combination of 2-pointer sliding window with frequency map maintenance.
- One line memory trick: slide the window, track distinct count with a frequency map, shrink from the left while distinct exceeds k.

---

# Practice in the code editor

## Problem

An array a of n integers is given. A segment is a sequence of one or more consecutive elements of a. A segment is called k-good if it contains no more than k different values.

Find a longest k-good segment and print its left and right endpoints, using 1-based indices.

Codeforces accepts any longest k-good segment. The tests here expect one specific answer: among all longest k-good segments, print the one with the smallest left endpoint.

Notes:
- Since k >= 1, every single element is a k-good segment, so an answer always exists.
- The input can be large, so fast input and output methods are recommended.

Input format:
The first line contains two integers n and k. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
Print two integers l and r (1 <= l <= r <= n), the endpoints of the longest k-good segment with the smallest left endpoint.

## Examples

**Example 1**

```
Input:  n = 5, k = 5, a = [1,2,3,4,5]
Output: 1 5
```

The whole array has 5 different values, which is at most k = 5, so the answer is the segment from 1 to 5.
**Example 2**

```
Input:  n = 9, k = 3, a = [6,5,1,2,3,2,1,4,5]
Output: 3 7
```

The segment from 3 to 7 is [1,2,3,2,1], which has 3 different values and length 5. Every segment of length 6 contains at least 4 different values.
**Example 3**

```
Input:  n = 3, k = 1, a = [1,2,3]
Output: 1 1
```

All values differ, so the longest 1-good segments have length 1. The one with the smallest left endpoint is from 1 to 1.

## Constraints

- `1 <= k <= n <= 5 * 10^5`
- `0 <= a_i <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Track the number of distinct values inside a sliding window using a frequency map.

</details>

<details><summary>Hint 2</summary>

The distinct count only grows as the window expands, so shrink from the left when it exceeds k.

</details>

<details><summary>Hint 3</summary>

Only update the distinct count when a value's frequency crosses between 0 and nonzero.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> a(n);
    for (auto &x : a) cin >> x;

    // Write your solution here.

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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 5
1 2 3 4 5
```

Expected output:

```
1 5
```
**Test 2**

Input:

```
9 3
6 5 1 2 3 2 1 4 5
```

Expected output:

```
3 7
```
**Test 3**

Input:

```
3 1
1 2 3
```

Expected output:

```
1 1
```

