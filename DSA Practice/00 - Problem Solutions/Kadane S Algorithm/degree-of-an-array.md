# Degree of an Array

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: rebuilding frequency counts per candidate window versus a single-pass first/last/count tracking approach.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/degree-of-an-array  
Code editor: https://algorithmxlr8.io/solve-dsa/degree-of-an-array

## 1. Problem Statement

Given a non-empty array of non-negative integers **nums**, the DEGREE of the array is defined as the maximum frequency of any element in it. Return the length of the shortest contiguous subarray of nums that has the same degree as nums itself.

![](../images/degree-of-an-array/1785010469028-374043872.png)

*Track the first index, last index, and count of every value in a single pass*

| Aspect | Detail |
|---|---|
| Input | A non-empty array of non-negative integers nums |
| Output | The length of the shortest contiguous subarray whose degree equals the degree of the whole array |
| Goal | Find this in a single linear pass, without checking every possible subarray individually |
| Constraints | 1 <= nums.length <= 5 * 10^4; 0 <= nums[i] <= 5 * 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The degree is the MAXIMUM frequency of any single value | Only the values achieving this maximum frequency ever matter for the answer |
| A qualifying subarray must contain every occurrence of some max-frequency value | Its shortest possible span for that value is exactly (last occurrence index - first occurrence index + 1) |
| Multiple values could tie for the maximum frequency | Compute this span for every value reaching the degree, and take the minimum |

---

## 3. Understand the Problem

Given nums, first find its degree (the highest frequency of any element), then find the length of the shortest contiguous subarray that still has that same degree.

> **Analogy: The Tightest Fence Around a Popular Landmark**
> 
> Like knowing which landmark (a repeated value) appears most often across a row of towns, and wanting to build the shortest possible fence that still encloses every single appearance of that landmark. The fence must start no later than the landmark's first appearance and end no earlier than its last, so the tightest possible fence spans exactly from the first to the last occurrence.

![](../images/degree-of-an-array/1785010470764-865337854.png)

*For each value reaching the degree, its tightest span is last occurrence minus first occurrence plus one*

---

## 4. Understand with Examples

### Example: nums = [1,2,2,3,1]

| Step | Result | Why |
|---|---|---|
| Frequencies: 1 appears twice, 2 appears twice, 3 appears once. Degree = 2 | Degree: 2 | The values 1 and 2 both tie for the highest frequency |
| Value 1: first index 0, last index 4, span 5. Value 2: first index 1, last index 2, span 2 | Spans: 5 and 2 | Only values achieving the degree need their span checked |
| Answer | 2 | The value 2's span of 2 is shorter than value 1's span of 5 |

### Example: nums = [1,2,2,3,1,4,2]

| Step | Result | Why |
|---|---|---|
| Frequencies: 2 appears three times (the highest); 1 appears twice. Degree = 3 | Degree: 3 | The value 2 alone achieves the highest frequency here |
| Value 2: first index 1, last index 6, span 6 | Span: 6 | This is the tightest possible span covering all three occurrences of 2 |
| Answer | 6 | Only value 2 reaches the degree, so its span is the answer directly |

---

## 5. How Should We Think?

Before checking every possible subarray's degree directly, notice that a qualifying subarray is entirely determined by whichever value it's built around.

> 💡 **Building the Intuition**
> 
> Observation 1: The degree of the whole array is simply the maximum frequency among all its values, easily found with a single frequency count.  
>   
> Observation 2: A subarray achieves this same degree only if it fully contains every occurrence of at least one value that reaches that frequency in the original array (a shorter subarray could never contain all of that value's occurrences, and thus couldn't match its count).  
>   
> Observation 3: For any single value, the SHORTEST possible subarray containing all of its occurrences is exactly the span from its first occurrence to its last occurrence, inclusive.  
>   
> Observation 4: Track the first index, last index, and total count of every distinct value in a single pass, then take the minimum span among only the values whose count equals the degree.  
>   
> Recognizing that the answer only depends on the extremes (first/last occurrence) of degree-reaching values collapses an apparently expensive subarray search into a single-pass tracking problem.

This is a single-pass tracking pattern: maintain running first-seen and last-seen indices (alongside a frequency count) for every distinct value, then derive the answer directly from that tracked information.

---

## 6. Brute Force Solution

First compute the degree directly, then check every possible subarray to find the shortest one matching that degree.

### Step by step algorithm

- Compute the frequency of every value in nums, and take the maximum as the degree.
- For every possible starting index, extend forward until the window's own maximum frequency equals the degree, recording the shortest such window found.

**python**

```python
def find_shortest_sub_array(nums):
    n = len(nums)
    from collections import Counter
    degree = max(Counter(nums).values())
    best = n
    for start in range(n):
        for end in range(start, n):
            window = nums[start:end + 1]                                   # slice out every candidate window directly
            counts = Counter(window)
            if max(counts.values()) == degree and len(window) < best:
                best = len(window)
                break                                                        # any longer window from this same start is never shorter
    return best


if __name__ == "__main__":
    print(find_shortest_sub_array([1, 2, 2, 3, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    int findShortestSubArray(int[] nums) {
        int n = nums.length;
        Map<Integer, Integer> fullCount = new HashMap<>();
        for (int x : nums) fullCount.merge(x, 1, Integer::sum);
        int degree = Collections.max(fullCount.values());
        int best = n;
        for (int start = 0; start < n; start++) {
            for (int end = start; end < n; end++) {
                Map<Integer, Integer> counts = new HashMap<>();
                int localMax = 0;
                for (int i = start; i <= end; i++) {
                    counts.merge(nums[i], 1, Integer::sum);                        // build up this candidate window's counts directly
                    localMax = Math.max(localMax, counts.get(nums[i]));
                }
                if (localMax == degree) {
                    best = Math.min(best, end - start + 1);
                    break;                                                          // any longer window from this same start is never shorter
                }
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findShortestSubArray(new int[]{1, 2, 2, 3, 1}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findShortestSubArray(vector<int>& nums) {
    int n = (int)nums.size();
    unordered_map<int,int> fullCount;
    for (int x : nums) fullCount[x]++;
    int degree = 0;
    for (auto& [k, v] : fullCount) degree = max(degree, v);
    int best = n;
    for (int start = 0; start < n; start++) {
        unordered_map<int,int> counts;
        int localMax = 0;
        for (int end = start; end < n; end++) {
            counts[nums[end]]++;                                                // build up this candidate window's counts directly
            localMax = max(localMax, counts[nums[end]]);
            if (localMax == degree) {
                best = min(best, end - start + 1);
                break;                                                            // any longer window from this same start is never shorter
            }
        }
    }
    return best;
}

int main() {
    vector<int> nums = {1, 2, 2, 3, 1};
    cout << findShortestSubArray(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- The degree is computed once upfront over the full array, since it never changes regardless of which subarray is being tested.
- A fresh count map is built for every starting position, since each candidate window's local frequencies must be tracked independently.
- The inner loop breaks as soon as a window matching the degree is found, since any longer window from that same start could never be shorter.

---

## 7. Analyze the Brute Force

Every possible subarray is checked directly against the target degree, so the correct minimum length is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case, since each of the n starting positions can extend forward and rebuild its count map up to n times.  
> **Space:** O(n) for the count maps.

**Limitation:** rebuilding a frequency count for every candidate window ignores that the answer only ever depends on the first and last occurrence indices of the handful of values that reach the array's degree, which can be tracked directly in a single pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rebuilds a frequency count for every candidate window. Instead, make a single pass over nums, tracking three things per distinct value: the index of its first occurrence, the index of its most recent (last) occurrence so far, and its running count. After this single pass, the degree is simply the maximum count seen, and the answer is the minimum span (last - first + 1) among only the values whose count equals that degree.

In one pass, update first[x] only the first time value x is seen, always update last[x] to the current index, and increment count[x]. Track the running maximum count as the degree. After the pass, scan every distinct value whose count equals the degree, and return the minimum of (last[x] - first[x] + 1) among them.

---

## 9. Optimized Solution

Track first-seen index, last-seen index, and count for every value in a single pass, then derive the answer directly.

### Dry run for nums = [1,2,2,3,1]

| i | nums[i] | first[x] | last[x] | count[x] | degree so far |
|---|---|---|---|---|---|
| 0 | 1 | first[1]=0 | last[1]=0 | count[1]=1 | 1 |
| 1 | 2 | first[2]=1 | last[2]=1 | count[2]=1 | 1 |
| 2 | 2 | (unchanged) | last[2]=2 | count[2]=2 | 2 |
| 3 | 3 | first[3]=3 | last[3]=3 | count[3]=1 | 2 |
| 4 | 1 | (unchanged) | last[1]=4 | count[1]=2 | 2 |

> **Deriving the final answer**
> 
> degree = 2. Values reaching degree 2: value 1 (first=0, last=4, span=5) and value 2 (first=1, last=2, span=2). The minimum span is 2, matching the expected answer.

**python**

```python
def find_shortest_sub_array(nums):
    first = {}
    last = {}
    count = {}
    degree = 0
    for i, x in enumerate(nums):
        if x not in first:
            first[x] = i                                                   # remember only the FIRST time this value appears
        last[x] = i                                                         # keep overwriting with the LATEST time this value appears
        count[x] = count.get(x, 0) + 1
        degree = max(degree, count[x])
    best = len(nums)
    for x in count:
        if count[x] == degree:
            best = min(best, last[x] - first[x] + 1)                       # the tightest span containing every occurrence of this value
    return best


if __name__ == "__main__":
    print(find_shortest_sub_array([1, 2, 2, 3, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    int findShortestSubArray(int[] nums) {
        Map<Integer, Integer> first = new HashMap<>();
        Map<Integer, Integer> last = new HashMap<>();
        Map<Integer, Integer> count = new HashMap<>();
        int degree = 0;
        for (int i = 0; i < nums.length; i++) {
            int x = nums[i];
            first.putIfAbsent(x, i);                                              // remember only the FIRST time this value appears
            last.put(x, i);                                                       // keep overwriting with the LATEST time this value appears
            count.merge(x, 1, Integer::sum);
            degree = Math.max(degree, count.get(x));
        }
        int best = nums.length;
        for (int x : count.keySet()) {
            if (count.get(x) == degree) {
                best = Math.min(best, last.get(x) - first.get(x) + 1);              // the tightest span containing every occurrence of this value
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findShortestSubArray(new int[]{1, 2, 2, 3, 1}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findShortestSubArray(vector<int>& nums) {
    unordered_map<int,int> first, last, count;
    int degree = 0;
    for (int i = 0; i < (int)nums.size(); i++) {
        int x = nums[i];
        if (!first.count(x)) first[x] = i;                                       // remember only the FIRST time this value appears
        last[x] = i;                                                              // keep overwriting with the LATEST time this value appears
        count[x]++;
        degree = max(degree, count[x]);
    }
    int best = (int)nums.size();
    for (auto& [x, c] : count) {
        if (c == degree) {
            best = min(best, last[x] - first[x] + 1);                              // the tightest span containing every occurrence of this value
        }
    }
    return best;
}

int main() {
    vector<int> nums = {1, 2, 2, 3, 1};
    cout << findShortestSubArray(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass to build the tracking maps, plus a pass over the distinct values (at most n) to find the minimum span.  
> **Space:** O(n) for the three tracking maps.

### Why This Works

Any subarray that matches the array's degree must fully contain every occurrence of at least one value that reaches that degree (otherwise, that value's count within the subarray would be strictly lower than its count in the full array, unable to reach the degree). The shortest possible subarray containing all occurrences of a specific value is necessarily bounded by that value's first and last occurrence, so checking only the values that reach the degree, and taking the minimum such span, finds the true answer.

| Case | What happens |
|---|---|
| A value's count equals the degree | Its span (last - first + 1) is a valid candidate answer |
| A value's count is less than the degree | It can never anchor a qualifying subarray, since no subarray containing it could match the full array's degree through this value alone |

### Code walkthrough

- first[x] is set only once, on the very first encounter of x, using a "set if absent" check.
- last[x] is overwritten on every encounter of x, always holding its most recent index by the end of the pass.
- degree is tracked as a running maximum during the same single pass that builds the tracking maps, avoiding any second full pass over nums itself.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rebuild counts per candidate window) | O(n squared) | O(n) | Every candidate subarray independently rebuilds its own frequency count |
| Optimized (single-pass first/last/count tracking) | O(n) | O(n) | A single pass tracks everything needed; the answer is derived directly afterward |

---

## 11. Key Takeaways

The key insight is that a qualifying subarray is entirely determined by the first and last occurrence of some degree-reaching value, turning what looks like a subarray search into a simple tracking-and-lookup problem.

### Common mistakes

- Checking every value's span, not just those reaching the degree, which can produce an incorrect (too-short) answer from a value that doesn't actually match the array's degree.
- Recomputing frequencies for every candidate subarray instead of tracking first/last/count directly in one pass over the original array.
- Forgetting to update last[x] on every occurrence (not just checking whether it exists), since it must always reflect the MOST RECENT index seen.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| nums has only 1 element | The degree is 1, and the answer is 1 (the single element itself) |
| Every value in nums is distinct | The degree is 1, and the answer is 1, since any single element already matches the degree |
| Multiple values tie for the highest frequency | The shortest span among all of them is the answer |

### Interview tips

- Explicitly justify why the shortest qualifying subarray must always span exactly from a value's first to its last occurrence, since this justification is the key logical step connecting the problem to a simple tracking solution.

> **If The Interviewer Says This, Think This**
> 
> "Shortest subarray matching some frequency/count property of the full array" points toward tracking first-seen and last-seen indices per value in a single pass, then deriving the answer from those extremes directly.

### Interview Follow-up Questions

- How would you handle this if the array were streamed (values arriving one at a time, unknown length)? The same first/last/count tracking works incrementally; only the final degree-and-minimum-span computation needs to wait until the stream ends (or be recomputed incrementally as new maximums appear).
- What if you needed the actual shortest subarray itself, not just its length? Track which value achieves the minimum span, then directly slice nums from that value's first to last occurrence.
- How would this change if "degree" were defined as the SECOND-highest frequency instead? The same tracking approach still works, just filtering for values whose count matches the second-highest frequency instead of the maximum.

### Pattern Connections

- A single-pass tracking pattern (first-seen / last-seen indices per value), distinct from the running-sum style of classic Kadane's Algorithm, though grouped in the same category for its similarly simple, single-linear-pass structure.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(n) space.  
> Optimized (single-pass tracking): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Single-pass tracking of first-occurrence index, last-occurrence index, and count per distinct value
- **Core Idea:** A qualifying subarray must span from some degree-reaching value's first to its last occurrence; take the minimum such span
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** The shortest subarray matching the array's degree is always bounded by the first and last occurrence of some value that reaches that degree
- **Interview Difficulty:** Easy
- **One-line memory trick:** Track first/last/count per value; answer is min(last - first + 1) among values at the degree

---

# Practice in the code editor

## Problem

Given a non empty array of non negative integers nums, the degree of this array is defined as the maximum frequency of any one of its elements.

Your task is to find the smallest possible length of a (contiguous) subarray of nums that has the same degree as nums.

A subarray keeps the original order and has no gaps. Several values may reach the maximum frequency; the answer is then the shortest span over all of them, where the span of a value runs from its first occurrence to its last occurrence. If every value appears once, the degree is 1 and the answer is 1.

Input format: the first line contains n, the length of nums. The second line contains the n elements of nums separated by spaces.

Output format: print a single integer, the length of the shortest subarray with the same degree as nums.

## Examples

**Example 1**

```
Input:  nums = [1,2,2,3,1]
Output: 2
```

The input array has a degree of 2 because both elements 1 and 2 appear twice. Of the subarrays that have the same degree: [1, 2, 2, 3, 1], [1, 2, 2, 3], [2, 2, 3, 1], [1, 2, 2], [2, 2, 3], [2, 2], the shortest length is 2. So return 2.
**Example 2**

```
Input:  nums = [1,2,2,3,1,4,2]
Output: 6
```

The degree is 3 because the element 2 is repeated 3 times. So [2,2,3,1,4,2] is the shortest subarray, therefore returning 6.

## Constraints

- `1 <= nums.length <= 5 * 10^4`
- `0 <= nums[i] < 5 * 10^4`

## Hints

<details><summary>Hint 1</summary>

The degree is simply the maximum frequency among all values in nums.

</details>

<details><summary>Hint 2</summary>

A qualifying subarray must fully contain every occurrence of some degree-reaching value, so its shortest possible span is exactly that value's first occurrence to its last occurrence.

</details>

<details><summary>Hint 3</summary>

In a single pass, track the first index, last index, and count of every distinct value, then take the minimum span among values whose count equals the degree.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the length of the shortest contiguous subarray of nums that
    // has the same degree (max frequency of any element) as nums itself.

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the length of the shortest contiguous subarray of nums that
        // has the same degree (max frequency of any element) as nums itself.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the length of the shortest contiguous subarray of nums that
    # has the same degree (max frequency of any element) as nums itself.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the length of the shortest contiguous subarray of nums that
// has the same degree (max frequency of any element) as nums itself.

```

## Sample test cases

**Test 1**

Input:

```
5
1 2 2 3 1
```

Expected output:

```
2
```
**Test 2**

Input:

```
7
1 2 2 3 1 4 2
```

Expected output:

```
6
```

