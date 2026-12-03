# Top K Frequent Elements

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: hash-table, heaps, sorting · Category: Hash Tables

> Brute force to optimized: sorting every distinct value versus a bounded min heap versus bucket sort by frequency.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/top-k-frequent-elements  
Code editor: https://algorithmxlr8.io/solve-dsa/top-k-frequent-elements

## 1. Problem Statement

Given an integer array **nums** and an integer **k**, return the k most frequently occurring elements, in any order.

![](../images/top-k-frequent-elements/1784885487357-158526741.png)

*Bucket distinct values by frequency, then scan from the highest bucket down*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array, and k, an integer |
| Output | The k most frequently occurring elements of nums, in any order |
| Goal | Find these efficiently, without fully sorting every distinct value by frequency |
| Constraints | 1 <= nums.length <= 100000, k is guaranteed to be valid, the answer is guaranteed to be unique |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Need only the top k elements by some metric, not a full ranking | "Top-k" pattern: a size-bounded heap avoids sorting everything |
| The metric, frequency, is bounded by a small, known range (0 to n) | Bucket sort by frequency achieves O(n), better than a heap's O(d log k) |
| Counting occurrences of each value first | Hash map frequency counting as the first step, same as many hash-table problems |

---

## 3. Understand the Problem

Given an integer array **nums** and an integer **k**, return the k most frequently occurring elements, in any order.

> **Analogy: The Most Requested Songs on a Playlist**
> 
> Like tallying how many times each song on a long playlist has been played, and pulling out just the handful of songs requested most often, without needing to fully rank every single song on the list.

![](../images/top-k-frequent-elements/1784728371731-180102602.png)

*Find the k elements that occur most often in the array*

---

## 4. Understand with Examples

### Example: nums = [1, 1, 1, 2, 2, 3], k = 2

| Step | Result | Why |
|---|---|---|
| 1 appears 3 times, 2 appears 2 times, 3 appears 1 time | the top 2 most frequent are 1 and 2 | 1 and 2 have the two highest frequencies among all distinct values, 3 and 2 respectively |
| Answer | [1, 2] | These are the 2 elements with the highest occurrence counts, in either order |

### Example: nums = [1], k = 1

| Step | Result | Why |
|---|---|---|
| Only one distinct value exists | it is trivially the most frequent | With no other values to compare against, the single distinct value automatically ranks first |
| Answer | [1] | The only possible choice for the single most frequent element |

### Edge case: k equal to the number of distinct elements

If k equals the total number of distinct values, the answer is simply **every distinct value**, in any order.

---

## 5. How Should We Think?

Before sorting every distinct value by frequency, notice the question only asks for the top k, not a full ranking of every single distinct value, and "only the top k" is a strong hint that a full sort is doing more work than the question actually needs.

> 💡 **Building the Intuition**
> 
> Observation 1: Sorting every distinct value by frequency correctly finds the top k, but it fully orders every one of the d distinct values, even though only the k largest ones are ever used.  
>   
> Observation 2: A heap capped at size k, popping the smallest whenever it exceeds that size, keeps exactly the k largest frequencies seen so far without ever needing the other d minus k values sorted relative to each other.  
>   
> Observation 3: Frequency itself has a special property this problem's values do not: it can never exceed n, the array's own length, a small, fixed, known range regardless of how large the actual values in nums are.  
>   
> Observation 4: Since frequency is bounded by n, an array of n plus 1 buckets, one per possible frequency, lets every distinct value be placed directly into its bucket in O(1), and scanning those buckets from highest to lowest frequency reads off the top k values without comparing anything at all.  
>   
> Whenever a "find the top k by some metric" problem's metric itself is bounded by a small, known range, consider bucket sort by that metric instead of a heap, trading a log factor for direct array indexing.

This problem is a clean progression through 3 genuinely different levels of the same "top k" idea: full sort, bounded heap, and finally frequency-bucketing, each removing a bit more unnecessary work than the last.

---

## 6. Brute Force Solution

Count every value's frequency, then sort every distinct value by its frequency in descending order and take the first k.

### Step by step algorithm

- Count how many times each distinct value appears.
- Sort the distinct values by frequency, highest first.
- Take the first k values from that sorted order.

**python**

```python
def top_k_frequent(nums, k):
    counts = {}
    for num in nums:
        counts[num] = counts.get(num, 0) + 1
    sorted_values = sorted(counts.keys(), key=lambda v: counts[v], reverse=True)  # sorts every distinct value
    return sorted_values[:k]


if __name__ == "__main__":
    print(top_k_frequent([1, 1, 1, 2, 2, 3], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int[] topKFrequent(int[] nums, int k) {
        Map<Integer, Integer> counts = new HashMap<>();
        for (int num : nums) counts.put(num, counts.getOrDefault(num, 0) + 1);
        List<Integer> values = new ArrayList<>(counts.keySet());
        values.sort((a, b) -> counts.get(b) - counts.get(a));                 // sorts every distinct value
        int[] result = new int[k];
        for (int i = 0; i < k; i++) result[i] = values.get(i);
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.topKFrequent(new int[]{1, 1, 1, 2, 2, 3}, 2)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> topKFrequent(vector<int>& nums, int k) {
    unordered_map<int, int> counts;
    for (int num : nums) counts[num]++;
    vector<int> values;
    for (auto& entry : counts) values.push_back(entry.first);
    sort(values.begin(), values.end(), [&](int a, int b) {
        return counts[a] > counts[b];                                        // sorts every distinct value
    });
    return vector<int>(values.begin(), values.begin() + k);
}

int main() {
    vector<int> nums = {1, 1, 1, 2, 2, 3};
    vector<int> result = topKFrequent(nums, 2);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- counts is built in a single pass over nums before any sorting begins, since sorting needs each distinct value's total frequency to already be known.
- The sort key is the frequency associated with each distinct value, not the frequencies themselves, since the actual values are what the function must return.
- Only the first k entries of the fully sorted list are returned, discarding the sorting work already done on the remaining d minus k values, which is exactly the wasted effort the later optimizations target.

---

## 7. Analyze the Brute Force

Sorting every distinct value by frequency and taking the top k correctly produces the most frequent elements.

> **Time and Space Complexity**
> 
> **Time:** O(d log d), where d is the number of distinct values, dominated by the sort.  
> **Space:** O(d), for the counts and the sorted list.

**Limitation:** sorting every distinct value is more work than necessary when only the top k are actually needed, especially when d is much larger than k.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Full sorting spends effort establishing a total order across every one of the d distinct values, but the question only ever consumes the top k of that order, throwing the rest away. A size-bounded min heap captures this insight directly: it only ever needs to know "is this new candidate better than the worst one currently being kept", a single comparison against the heap's smallest element, rather than a comparison against every other candidate. Popping the smallest whenever the heap exceeds size k guarantees that, at every point, the heap holds the k best candidates seen so far, and by the time every distinct value has been considered, those k candidates are exactly the true global top k, achieved with only O(log k) work per candidate instead of O(log d) for a full sort.

Use a min heap that never grows beyond size k. Push every (frequency, value) pair onto the heap, and whenever the heap size exceeds k, pop the smallest frequency element off. Once every distinct value has been processed, the heap holds exactly the k most frequent values, without ever fully sorting all d of them.

---

## 9. Optimized Solution

A size-bounded min heap, keeping only the k most frequent elements seen so far.

### Dry run for nums = [1, 1, 1, 2, 2, 3], k = 2

| Step | Heap contents (value: frequency) | Why |
|---|---|---|
| Push 1 (frequency 3) | {1:3} | The heap has room (size 1, cap 2), so the new candidate is simply added |
| Push 2 (frequency 2) | {1:3, 2:2} | The heap still has room (size 2, cap 2), so this candidate is also added directly |
| Push 3 (frequency 1), heap now exceeds size 2, pop the smallest | 3 (frequency 1) is popped, leaving {1:3, 2:2} | Adding 3 pushed the heap over its cap of 2, so the currently weakest candidate, 3, the smallest frequency, is evicted |

![](../images/top-k-frequent-elements/1784728373869-714316313.png)

*Optimized: a min heap capped at size k, popping the smallest whenever it overflows*

**python**

```python
import heapq

def top_k_frequent(nums, k):
    counts = {}
    for num in nums:
        counts[num] = counts.get(num, 0) + 1
    heap = []
    for value, freq in counts.items():
        heapq.heappush(heap, (freq, value))
        if len(heap) > k:
            heapq.heappop(heap)                                       # remove the current smallest frequency
    return [value for freq, value in heap]


if __name__ == "__main__":
    print(top_k_frequent([1, 1, 1, 2, 2, 3], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int[] topKFrequent(int[] nums, int k) {
        Map<Integer, Integer> counts = new HashMap<>();
        for (int num : nums) counts.put(num, counts.getOrDefault(num, 0) + 1);
        PriorityQueue<int[]> heap = new PriorityQueue<>((a, b) -> a[1] - b[1]);
        for (Map.Entry<Integer, Integer> entry : counts.entrySet()) {
            heap.offer(new int[]{entry.getKey(), entry.getValue()});
            if (heap.size() > k) heap.poll();                                 // remove the current smallest frequency
        }
        int[] result = new int[k];
        for (int i = 0; i < k; i++) result[i] = heap.poll()[0];
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.topKFrequent(new int[]{1, 1, 1, 2, 2, 3}, 2)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> topKFrequent(vector<int>& nums, int k) {
    unordered_map<int, int> counts;
    for (int num : nums) counts[num]++;
    priority_queue<pair<int, int>, vector<pair<int, int>>, greater<>> heap;
    for (auto& entry : counts) {
        heap.push({entry.second, entry.first});
        if ((int)heap.size() > k) heap.pop();                               // remove the current smallest frequency
    }
    vector<int> result;
    while (!heap.empty()) {
        result.push_back(heap.top().second);
        heap.pop();
    }
    return result;
}

int main() {
    vector<int> nums = {1, 1, 1, 2, 2, 3};
    vector<int> result = topKFrequent(nums, 2);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(d log k), pushing every distinct value onto a heap capped at size k.  
> **Space:** O(d plus k), for the frequency map and the heap.

### Why This Works

A min heap capped at size k always exposes its current smallest element at the top, which is exactly the weakest candidate among everything kept so far. Popping that element whenever a new, better candidate arrives and the heap overflows guarantees the heap never holds more than the k strongest candidates seen up to that point, and since every distinct value is eventually considered, the heap converges to holding precisely the true global top k by the end.

| Heap state | Meaning |
|---|---|
| Size less than k | Every candidate seen so far is automatically kept, since there is no need to evict anything yet |
| Size equal to k after a push | The weakest of the k plus 1 candidates currently held is evicted, keeping only the k strongest |

### Code walkthrough

- The heap stores frequency first in each pushed pair, since the heap orders elements by their first component, frequency, not the value itself.
- The size check and pop run after every single push, immediately trimming the heap back down to size k whenever it briefly grows to k plus 1.
- The final result is extracted by reading only the value component out of each remaining pair, discarding the frequency once it has served its purpose of ordering the heap.
- No explicit sort is ever applied to the final k elements, since the problem only requires them in any order, and a heap does not maintain a sorted structure beyond guaranteeing quick access to its minimum.

---

## 10. Further Optimization: Bucket Sort by Frequency

Frequency can never exceed the total length of the array, so instead of a heap, create an array of buckets indexed by frequency (0 through n), and place each distinct value into the bucket matching its frequency. Then scan the buckets from the highest frequency down to the lowest, collecting values until k of them have been gathered. This avoids the log factor from the heap entirely.

### Dry run for nums = [1, 1, 1, 2, 2, 3], k = 2

| Bucket (indexed by frequency) | Values placed here |
|---|---|
| bucket 3 | [1] |
| bucket 2 | [2] |
| bucket 1 | [3] |

| Step | Result |
|---|---|
| Scan from bucket 3 down: collect 1 from bucket 3 | one value collected |
| Continue to bucket 2: collect 2 | two values collected, k reached, stop |
| Answer | [1, 2] |

![](../images/top-k-frequent-elements/1784728375667-840064801.png)

*Further optimization: bucket values by frequency, scan from the highest bucket down*

**python**

```python
def top_k_frequent(nums, k):
    counts = {}
    for num in nums:
        counts[num] = counts.get(num, 0) + 1
    buckets = [[] for _ in range(len(nums) + 1)]                # one bucket per possible frequency
    for value, freq in counts.items():
        buckets[freq].append(value)
    result = []
    for freq in range(len(buckets) - 1, 0, -1):
        for value in buckets[freq]:
            result.append(value)
            if len(result) == k:
                return result
    return result


if __name__ == "__main__":
    print(top_k_frequent([1, 1, 1, 2, 2, 3], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int[] topKFrequent(int[] nums, int k) {
        Map<Integer, Integer> counts = new HashMap<>();
        for (int num : nums) counts.put(num, counts.getOrDefault(num, 0) + 1);
        List<List<Integer>> buckets = new ArrayList<>();
        for (int i = 0; i <= nums.length; i++) buckets.add(new ArrayList<>());    // one bucket per possible frequency
        for (Map.Entry<Integer, Integer> entry : counts.entrySet()) {
            buckets.get(entry.getValue()).add(entry.getKey());
        }
        int[] result = new int[k];
        int idx = 0;
        for (int freq = buckets.size() - 1; freq > 0 && idx < k; freq--) {
            for (int value : buckets.get(freq)) {
                result[idx++] = value;
                if (idx == k) break;
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.topKFrequent(new int[]{1, 1, 1, 2, 2, 3}, 2)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> topKFrequent(vector<int>& nums, int k) {
    unordered_map<int, int> counts;
    for (int num : nums) counts[num]++;
    vector<vector<int>> buckets(nums.size() + 1);                       // one bucket per possible frequency
    for (auto& entry : counts) buckets[entry.second].push_back(entry.first);
    vector<int> result;
    for (int freq = (int)buckets.size() - 1; freq > 0 && (int)result.size() < k; freq--) {
        for (int value : buckets[freq]) {
            result.push_back(value);
            if ((int)result.size() == k) break;
        }
    }
    return result;
}

int main() {
    vector<int> nums = {1, 1, 1, 2, 2, 3};
    vector<int> result = topKFrequent(nums, 2);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), counting frequencies and bucketing in linear passes, with no sorting or heap operations at all.  
> **Space:** O(n), for the buckets array.

### Code walkthrough

- The buckets array allocates exactly one bucket per possible frequency value, from 0 up to the maximum possible frequency of n, every element being the same value.
- Each distinct value is placed directly into the bucket matching its own frequency, an O(1) operation per distinct value with no comparisons at all.
- The final scan runs from the highest possible frequency index down to 1, skipping bucket 0 entirely, since a value's frequency is always at least 1 for it to have appeared in nums in the first place.
- The scan stops the instant k values have been collected, avoiding any unnecessary work scanning through lower-frequency buckets once the answer is already complete.

---

## 11. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (full sort by frequency) | O(d log d) | O(d) | d is the number of distinct values; every one of them is fully ordered even though only k are needed |
| Optimized (bounded min heap) | O(d log k) | O(d plus k) | Only a size-k heap is maintained; each of the d candidates costs O(log k) instead of O(log d) |
| Further optimized (bucket sort by frequency) | O(n) | O(n) | No comparisons at all; frequency's bounded range (0 to n) allows direct bucket placement and a single scan |

---

## 12. Key Takeaways

Bucket sort by frequency works here because frequency is bounded by the array length, a much smaller and more structured range than the values themselves, letting the "sort by frequency" step be done in linear time instead of using a heap or comparison sort.

### Common mistakes

- Forgetting that a min heap capped at size k keeps the least frequent of the top candidates at the top, which is exactly what should be popped when the heap overflows, not the most frequent, a natural but incorrect instinct.
- Sorting the entire bucket array by index instead of simply scanning it directly from the highest index down, which is already naturally ordered by frequency and needs no additional sorting.
- Forgetting to stop the bucket scan the moment k values have been collected, which would waste time continuing to scan through the remaining lower-frequency buckets unnecessarily.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k equal to the total number of distinct values | The scan naturally collects every one of them, since it only stops early once k is reached, which happens to be everything here |
| Many values sharing the exact same frequency | The bucket approach handles this naturally by grouping them together in the same bucket, with no special handling needed |

### Interview tips

- Present the heap approach first since it directly demonstrates the "top k" pattern in a widely applicable form, then offer bucket sort as the further optimization once the frequency-is-bounded-by-n insight is recognized.

> **If The Interviewer Says This, Think This**
> 
> "Find the top k, k most frequent, or k largest, without needing everything else ranked" points toward a size-bounded heap first, since it is widely applicable, then checking whether the ranking metric itself has a small bounded range that would let bucket sort remove the log factor entirely.

### Interview Follow-up Questions

- How would you solve this if k could change between repeated queries on the same array? Precompute the frequency counts once, and either keep the full bucket array around to re-scan per query, or maintain a persistent sorted structure if queries happen very frequently.
- What if the array were a live, continuously updating stream? A heap-based approach adapts more naturally to a stream than bucket sort, since frequencies, and thus bucket assignments, would otherwise need constant re-bucketing as counts change.
- How would Top K Frequent Words differ from this problem? The same bucket-by-frequency idea applies, but ties in frequency must then be broken by a secondary rule, such as alphabetical order, requiring each bucket's contents to also be sorted or compared on that secondary key.

### Pattern Connections

- Classic "top-k" pattern also seen in K Closest Points to Origin and Kth Largest Element, all solvable with the same size-bounded heap technique.
- Same "the ranking metric itself has a small bounded range, so bucket by it directly" insight as counting sort and radix sort style optimizations over comparison-based sorting.
- Same hash map frequency counting foundation as Ransom Note, Contains Duplicate, and Longest Consecutive Sequence, just paired here with a top-k selection step on top.

> **Complexity Summary**
> 
> Brute force (full sort): O(d log d) time, O(d) space.  
> Optimized (bounded min heap): O(d log k) time, O(d plus k) space.  
> Further optimized (bucket sort by frequency): O(n) time, O(n) space.

---

## 13. Final Summary

- **Pattern:** Frequency counting combined with top-k selection, refined from full sort to a bounded heap to bucket sort
- **Core Idea:** Since frequency is bounded by the array's own length, bucketing distinct values by frequency and scanning from the highest bucket down avoids comparisons entirely
- **Time:** O(n) for the bucket sort version, O(d log k) for the heap version
- **Space:** O(n)
- **Most Important Observation:** When a "find the top k" problem's ranking metric has a small, known bounded range, bucket sort by that metric beats both a full sort and a heap
- **Interview Difficulty:** Medium
- **One-line memory trick:** Frequency can't exceed n, so bucket by frequency and read off the top from the top bucket down

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, return the k most frequent elements.

The frequency of a value is the number of times it appears in nums. The answer consists of the k distinct values with the largest frequencies. It is guaranteed that the answer is unique, which means the set of the k most frequent values never depends on how ties are broken.

LeetCode accepts the answer in any order, but this page asks for one fixed order: print the values from the highest frequency to the lowest, and when two of the chosen values have the same frequency, print first the one whose first occurrence in nums comes earlier.

Input format: the first line contains two integers n and k separated by a space. The second line contains the n integers of nums separated by single spaces.

Output format: print the k most frequent values on one line, separated by single spaces, in the order described above.

Follow up: Your algorithm's time complexity must be better than O(n log n), where n is the array's size.

## Examples

**Example 1**

```
Input:  nums = [1,1,1,2,2,3], k = 2
Output: [1,2]
```

1 appears 3 times, 2 appears 2 times and 3 appears once. The two most frequent values are 1 and 2, printed from the highest frequency to the lowest.
**Example 2**

```
Input:  nums = [1], k = 1
Output: [1]
```

The only value is 1, so it is the single most frequent element.

## Constraints

- `1 <= nums.length <= 10^5`
- `-10^4 <= nums[i] <= 10^4`
- `k is in the range [1, the number of unique elements in the array]`
- `It is guaranteed that the answer is unique`

## Hints

<details><summary>Hint 1</summary>

First count how many times each distinct value appears in nums.

</details>

<details><summary>Hint 2</summary>

Sorting every distinct value by its frequency directly works, but there's a faster approach: bucket sort by frequency, since frequency can never exceed the array's length, using an array of buckets indexed by frequency.

</details>

<details><summary>Hint 3</summary>

Placing each distinct value into the bucket matching its count, then reading buckets from the highest frequency down, lets you collect the top k values in linear time instead of a full sort.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the k most frequent elements, space-separated, ordered by
    // frequency descending; break ties by which distinct value appeared
    // first in nums.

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
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print the k most frequent elements, space-separated, ordered by
        // frequency descending; break ties by which distinct value appeared
        // first in nums.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the k most frequent elements, space-separated, ordered by
    # frequency descending; break ties by which distinct value appeared
    # first in nums.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the k most frequent elements, space-separated, ordered by
// frequency descending; break ties by which distinct value appeared
// first in nums.

```

## Sample test cases

**Test 1**

Input:

```
6 2
1 1 1 2 2 3
```

Expected output:

```
1 2
```
**Test 2**

Input:

```
1 1
1
```

Expected output:

```
1
```

