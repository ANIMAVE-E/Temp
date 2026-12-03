# Super Ugly Number

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: math, dynamic programming, heap, pointers · Category: Maths Geometry

> Brute force to optimized: expanding every number with a min heap and a seen set versus merging k sorted streams with one pointer per prime.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/super-ugly-number  
Code editor: https://algorithmxlr8.io/solve-dsa/super-ugly-number

## 1. Problem Statement

**Problem Summary:** Return the nth positive integer whose prime factors all come from the given list of primes, counting 1 as the first one.

| Aspect | Detail |
|---|---|
| Input | n and a sorted array of k distinct primes |
| Output | The nth super ugly number |
| Key Insight | The sequence is the sorted union of the streams ugly * p, one stream per prime |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Prime factors are in the array primes" | Numbers built by multiplying by a fixed set |
| "nth" in sorted order | Generate in order, do not test every integer |
| k ways to extend a number | k pointers, or a heap over k streams |

---

## 3. Understand the Problem

This is Ugly Number II with any set of primes instead of 2, 3 and 5. Every super ugly number after 1 equals u * p for a smaller super ugly number u and a prime p in the list. So for each prime p, the values ugly[0] * p, ugly[1] * p, ... form a sorted stream, and the answer is the nth value of the merge of all k streams with duplicates removed.

> **Analogy: k Factory Lines**
> 
> Each prime runs a factory line that stamps the next unused super ugly number with its own factor. You always ship the cheapest product on any line. If several lines offer the same product, you ship it once and all those lines move on.

---

## 4. Understand with Examples

### Example: n = 12, primes = [2,7,13,19]

Merging gives 1, 2, 4, 7, 8, 13, 14, 16, 19, 26, 28, 32. The value 14 comes from 7 * 2 and from 2 * 7, and 26 comes from 13 * 2 and 2 * 13, but each is stored once. The 12th value is 32.

### Example: n = 1, primes = [2,3,5]

The first super ugly number is always 1, so the answer is 1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If x is super ugly, x * p is super ugly for every p in primes.  
>   
> Observation 2: Every super ugly number greater than 1 is a smaller super ugly number times one of the primes.  
>   
> Observation 3: For a fixed prime p the stream ugly[i] * p is sorted, so one pointer per prime is enough to know its next candidate.

So the problem is a k way merge where the k lists are produced from the answer list itself.

---

## 6. Brute Force Solution

Start a min heap with 1 and a set of numbers already seen. Pop the smallest value n - 1 times. Each time, push value * p for every prime p that has not been seen before. After n - 1 pops, the top of the heap is the nth super ugly number.

**python**

```python
import heapq


def nth_super_ugly_number(n, primes):
    heap, seen = [1], {1}
    for _ in range(n - 1):
        x = heapq.heappop(heap)
        for p in primes:
            y = x * p
            if y not in seen:
                seen.add(y)
                heapq.heappush(heap, y)
    return heap[0]
```

**java**

```java
import java.util.*;

class Solution {
    public int nthSuperUglyNumber(int n, int[] primes) {
        PriorityQueue<Long> heap = new PriorityQueue<>();
        Set<Long> seen = new HashSet<>();
        heap.add(1L);
        seen.add(1L);
        for (int i = 1; i < n; i++) {
            long x = heap.poll();
            for (int p : primes) {
                long y = x * p;
                if (seen.add(y)) heap.add(y);
            }
        }
        return (int) (long) heap.peek();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int nthSuperUglyNumber(int n, vector<int>& primes) {
        priority_queue<long long, vector<long long>, greater<long long>> heap;
        unordered_set<long long> seen;
        heap.push(1);
        seen.insert(1);
        for (int i = 1; i < n; i++) {
            long long x = heap.top();
            heap.pop();
            for (int p : primes) {
                long long y = x * p;
                if (seen.insert(y).second) heap.push(y);
            }
        }
        return (int) heap.top();
    }
};
```

### Why the code is written this way

- Every super ugly number is reached from a smaller one by multiplying by a prime, so all of them enter the heap.
- The heap always gives back the smallest unprocessed value, so values are popped in increasing order.
- The seen set stops the same value, such as 14 = 2 * 7 = 7 * 2, from being pushed twice.
- Products are stored as 64 bit values because x * p can exceed the int range.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n * k * log(n * k)), since each pop pushes up to k values.  
> **Space:** O(n * k) for the heap and the set.

**Limitation:** it pushes k new values for every popped number, so with n = 10^5 and k = 100 the heap and the set hold millions of values that are never used.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Most pushed values are far too large to matter yet. For each prime we only need its next candidate, which is ugly[idx[j]] * primes[j] where idx[j] is the first super ugly number that has not been multiplied by primes[j]. Keep ugly[0] = 1 and every idx[j] = 0. The next number is the minimum candidate. After storing it, advance every j whose candidate equals it. This is the three pointer merge of Ugly Number II with k pointers.

k pointers replace the big heap: O(n * k) time and O(n + k) space, with no hashing.

---

## 9. Optimized Solution

### Dry run for n = 12, primes = [2,7,13,19]

| i | Candidates for 2, 7, 13, 19 | ugly[i] | Pointers moved |
|---|---|---|---|
| 1 | 2, 7, 13, 19 | 2 | 2 |
| 2 | 4, 7, 13, 19 | 4 | 2 |
| 3 | 8, 7, 13, 19 | 7 | 7 |
| 4 | 8, 14, 13, 19 | 8 | 2 |
| 5 | 14, 14, 13, 19 | 13 | 13 |
| 6 | 14, 14, 26, 19 | 14 | 2, 7 |
| 7 | 16, 28, 26, 19 | 16 | 2 |
| 8 | 26, 28, 26, 19 | 19 | 19 |
| 9 | 26, 28, 26, 38 | 26 | 2, 13 |
| 10 | 28, 28, 52, 38 | 28 | 2, 7 |
| 11 | 32, 49, 52, 38 | 32 | 2 |

**python**

```python
def nth_super_ugly_number(n, primes):
    k = len(primes)
    ugly = [1] * n
    idx = [0] * k
    for i in range(1, n):
        nxt = min(ugly[idx[j]] * primes[j] for j in range(k))
        ugly[i] = nxt
        for j in range(k):
            if ugly[idx[j]] * primes[j] == nxt:
                idx[j] += 1
    return ugly[n - 1]
```

**java**

```java
class Solution {
    public int nthSuperUglyNumber(int n, int[] primes) {
        int k = primes.length;
        long[] ugly = new long[n];
        int[] idx = new int[k];
        ugly[0] = 1;
        for (int i = 1; i < n; i++) {
            long next = Long.MAX_VALUE;
            for (int j = 0; j < k; j++) next = Math.min(next, ugly[idx[j]] * primes[j]);
            ugly[i] = next;
            for (int j = 0; j < k; j++) {
                if (ugly[idx[j]] * primes[j] == next) idx[j]++;
            }
        }
        return (int) ugly[n - 1];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int nthSuperUglyNumber(int n, vector<int>& primes) {
        int k = primes.size();
        vector<long long> ugly(n, 1);
        vector<int> idx(k, 0);
        for (int i = 1; i < n; i++) {
            long long next = LLONG_MAX;
            for (int j = 0; j < k; j++) next = min(next, ugly[idx[j]] * primes[j]);
            ugly[i] = next;
            for (int j = 0; j < k; j++) {
                if (ugly[idx[j]] * primes[j] == next) idx[j]++;
            }
        }
        return (int) ugly[n - 1];
    }
};
```

### Why This Works

For each prime, idx[j] marks the smallest super ugly number not yet multiplied by primes[j], so ugly[idx[j]] * primes[j] is the front of that prime's sorted stream. The minimum over all fronts is the next value of the merged sequence. Advancing every pointer that produced it removes duplicates. The products are kept in 64 bit integers because a candidate can pass the int range even though the answer fits, for example n = 5911 with primes [2,3,5,7].

> **Time and Space Complexity**
> 
> **Time:** O(n * k).  
> **Space:** O(n + k).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Heap with a seen set | O(n * k * log(n * k)) | O(n * k) | Simple but heavy. |
| k pointers | O(n * k) | O(n + k) | Recommended. |
| Heap of k pointers | O(n * log k) plus duplicates | O(n + k) | Faster when k is large. |

---

## 11. Key Takeaways

Ugly Number II generalises directly: one pointer per factor, take the minimum candidate, and advance every pointer that matches it.

### Common Mistakes

- Advancing only one pointer when several candidates tie, which inserts duplicates.
- Computing ugly[idx[j]] * primes[j] in 32 bit ints, which overflows on some inputs.
- Forgetting that 1 is always the first super ugly number.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | The answer is 1 for any primes. |
| A single prime p | The answer is p^(n - 1). |
| Ties between several primes | Every matching pointer moves, so the value appears once. |

### Interview Tips

Start from Ugly Number II and say "replace the three pointers with an array of k pointers". Then mention the heap of k pointers as the O(n log k) refinement.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"k is large, can you avoid scanning all k pointers each step?"**, think: keep the k candidates in a min heap of (value, prime, index), pop the smallest, and push that prime's next candidate.

### Interview Follow-up Questions

- How would you reduce the per step cost from O(k) to O(log k)?
- Why can a candidate overflow a 32 bit int even though the answer fits?
- How would you count the super ugly numbers up to a bound X instead?

### Pattern Connections

- Ugly Number II (the same idea with three primes).
- Merge k Sorted Lists (k way merge).
- Kth Smallest Element in a Sorted Matrix (heap over sorted streams).

> **Complexity Summary**
> 
> The heap with a set grows to n * k values; the k pointer merge does O(k) work per number with only O(n + k) memory.

---

## 12. Final Summary

- **Pattern:** k way merge of streams built from the answer itself.
- **Step 1:** ugly[0] = 1, idx[j] = 0 for every prime.
- **Step 2:** next = min(ugly[idx[j]] * primes[j]) and advance every matching pointer.
- **Time:** O(n * k); **Space:** O(n + k).

---

# Practice in the code editor

## Problem

A super ugly number is a positive integer whose prime factors are in the array primes.

Given an integer n and an array of integers primes, return the nth super ugly number.

The nth super ugly number is guaranteed to fit in a 32-bit signed integer.

The number 1 is always the first super ugly number because it has no prime factors. For example, with primes = [2, 7, 13, 19] the sequence starts 1, 2, 4, 7, 8, 13, 14, 16, 19, 26, 28, 32, ...

Input format: the first line is n. The second line is k, the length of primes. The third line has the k primes in ascending order.

Output format: print the nth super ugly number.

## Examples

**Example 1**

```
Input:  n = 12, primes = [2,7,13,19]
Output: 32
```

[1,2,4,7,8,13,14,16,19,26,28,32] is the sequence of the first 12 super ugly numbers given primes = [2,7,13,19].
**Example 2**

```
Input:  n = 1, primes = [2,3,5]
Output: 1
```

1 has no prime factors, therefore all of its prime factors are in the array primes = [2,3,5].

## Constraints

- `1 <= n <= 10^5`
- `1 <= primes.length <= 100`
- `2 <= primes[i] <= 1000`
- `primes[i] is guaranteed to be a prime number.`
- `All the values of primes are unique and sorted in ascending order.`

## Hints

<details><summary>Hint 1</summary>

Every super ugly number other than 1 is a smaller super ugly number multiplied by one of the primes.

</details>

<details><summary>Hint 2</summary>

Keep one pointer per prime into the list built so far. The candidate for prime p is ugly[pointer] * p.

</details>

<details><summary>Hint 3</summary>

Take the smallest candidate as the next number, and advance every pointer whose candidate equals it so duplicates never enter the list. Use 64 bit values for the products.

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
12
4
2 7 13 19
```

Expected output:

```
32
```
**Test 2**

Input:

```
1
3
2 3 5
```

Expected output:

```
1
```

