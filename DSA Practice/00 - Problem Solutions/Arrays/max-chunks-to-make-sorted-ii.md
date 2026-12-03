# Max Chunks To Make Sorted II

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: arrays, stacks · Category: Arrays

> Brute force to optimized: rescanning prefix max and suffix min versus a single pass stack of chunk maximums.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/max-chunks-to-make-sorted-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/max-chunks-to-make-sorted-ii

## 1. Problem Statement

**Problem Summary:** Given an array arr that may contain duplicate values, split it into the maximum possible number of contiguous chunks, such that sorting each chunk individually and concatenating them back together in order produces the fully sorted version of the whole array.

![](../images/max-chunks-to-make-sorted-ii/1784799445978-224232120.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Split arr into the maximum number of contiguous chunks that can each be sorted independently to produce the fully sorted array. |
| Input | arr, an array of n integers, which may include duplicate values. |
| Output | A single integer, the maximum number of valid chunks. |
| Constraints | 1 <= arr.length <= 2000, values can repeat, unlike the simpler variant of this problem. |
| Requirements | A chunk boundary is valid only if every value before it is truly less than or equal to every value after it. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A monotonic stack of chunk maximums, merging adjacent chunks whenever a smaller value proves the split invalid. |
| Difficulty | Advanced |
| Tags | Arrays, Stacks |
| Interview Focus | Recognizing that a value smaller than the most recent chunk's maximum proves that chunk must merge with the new value, since it needed to be sorted inside that earlier chunk. |

---

## 3. Understand the Problem

Given an array **arr** that may contain duplicate values, split it into the maximum possible number of contiguous chunks, such that sorting each chunk individually and concatenating them back together in order produces the fully sorted version of the whole array.

> **Analogy: Cutting a Shuffled Deck Into the Fewest Safe Piles**
> 
> Like cutting a partially shuffled deck of numbered cards into as many separate piles as possible, where each pile can be shuffled and sorted entirely on its own without ever needing a card from another pile to end up in the correct final order.

![](../images/max-chunks-to-make-sorted-ii/1784664661592-970296220.png)

*A valid chunk boundary means everything before it is truly smaller than everything after it*

---

## 4. Understand with Examples

### Example: arr = [2, 1, 3, 4, 4]

| Chunk | Values | Why it is a valid boundary |
|---|---|---|
| Chunk 1 | [2, 1] | max of this chunk (2) is less than or equal to every later value |
| Chunk 2 | [3] | 3 is less than or equal to every later value |
| Chunk 3 | [4] | 4 is less than or equal to the final 4 |
| Chunk 4 | [4] | the last element always ends its own chunk |

### Example: arr = [5, 4, 3, 2, 1]

| Step | Result | Why |
|---|---|---|
| Every prefix has a maximum (5) larger than every remaining suffix | no boundary before the end is valid | the value 5 sits first but belongs last, so nothing can be safely cut off before it moves there |
| Answer | 1 chunk, the whole array | the entire array must be sorted together as a single unit |

### Edge case: arr = [1, 2, 3]

Since the array is already fully sorted, every single position is a valid boundary, giving the maximum possible **3** chunks, one per element.

---

## 5. How Should We Think?

It helps to ask exactly what fact about a boundary makes it safe to cut, and how much of that fact can be tracked without a full rescan.

> 💡 **How Should We Think?**
> 
> Observation 1: Sliding Window Maximum just showed that maintaining a monotonic structure, and reacting only when a new value violates it, can replace constantly rescanning the array from scratch.  
>   
> Observation 2: A candidate boundary is valid exactly when the maximum of everything before it is less than or equal to the minimum of everything after it, so the natural first attempt tracks a running maximum per chunk directly.  
>   
> Observation 3: A new value that is at least as large as the most recent chunk's maximum can always safely start a brand new chunk of its own, since nothing later needs to be smaller than it. But a new value smaller than that maximum proves the opposite, it actually needed to be sorted inside that earlier chunk, so the two must merge into one.  
>   
> Observation 4: Keeping a stack of chunk maximums, and merging by popping while the top still exceeds the incoming value, correctly collapses exactly the chunks that must combine, confirmed by tracing arr equal to [2, 1, 3, 4, 4] through to the correct answer, 4 chunks.

Recognizing that a smaller incoming value proves an earlier chunk boundary was invalid, forcing an immediate merge rather than a full backward rescan, is what turns this into a single pass with a stack.

---

## 6. Brute Force Solution

For every candidate boundary position, directly scan the prefix up to that point for its maximum and the suffix after it for its minimum, and the boundary is valid exactly when that prefix maximum is less than or equal to that suffix minimum.

### Step by step algorithm

- For every candidate boundary position i, scan arr[0..i] to find its maximum.
- Scan arr[i+1..end] to find its minimum.
- If the prefix maximum is less than or equal to the suffix minimum, i is a valid boundary, count it as ending a chunk.

**python**

```python
def max_chunks_to_sorted(arr):
    n = len(arr)
    chunks = 0
    for i in range(n):
        prefix_max = max(arr[:i + 1])                           # scan the prefix up to and including i
        suffix_min = min(arr[i + 1:]) if i + 1 < n else float('inf')  # scan everything after i
        if prefix_max <= suffix_min:
            chunks += 1                                             # this is a valid boundary
    return chunks


if __name__ == "__main__":
    arr = [2, 1, 3, 4, 4]
    print(max_chunks_to_sorted(arr))
```

**java**

```java
public class Main {
    int maxChunksToSorted(int[] arr) {
        int n = arr.length;
        int chunks = 0;
        for (int i = 0; i < n; i++) {
            int prefixMax = Integer.MIN_VALUE;
            for (int j = 0; j <= i; j++) prefixMax = Math.max(prefixMax, arr[j]);    // scan the prefix
            int suffixMin = Integer.MAX_VALUE;
            for (int j = i + 1; j < n; j++) suffixMin = Math.min(suffixMin, arr[j]);  // scan everything after i
            if (prefixMax <= suffixMin) chunks++;                                       // this is a valid boundary
        }
        return chunks;
    }

    public static void main(String[] args) {
        int[] arr = {2, 1, 3, 4, 4};
        Main solution = new Main();
        System.out.println(solution.maxChunksToSorted(arr));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxChunksToSorted(vector<int>& arr) {
    int n = (int)arr.size();
    int chunks = 0;
    for (int i = 0; i < n; i++) {
        int prefixMax = INT_MIN;
        for (int j = 0; j <= i; j++) prefixMax = max(prefixMax, arr[j]);          // scan the prefix
        int suffixMin = INT_MAX;
        for (int j = i + 1; j < n; j++) suffixMin = min(suffixMin, arr[j]);        // scan everything after i
        if (prefixMax <= suffixMin) chunks++;                                          // this is a valid boundary
    }
    return chunks;
}

int main() {
    vector<int> arr = {2, 1, 3, 4, 4};
    cout << maxChunksToSorted(arr) << endl;
    return 0;
}
```

### Why the code is written this way

- Every candidate boundary independently rescans the entire prefix and suffix, so no work is shared between neighboring candidate positions.
- The suffix minimum defaults to positive infinity when there is nothing left after position i, correctly treating the very last position as always a valid boundary.
- A boundary is only counted when the prefix maximum does not exceed the suffix minimum, directly matching the definition of a safe, independently sortable chunk.

---

## 7. Analyze the Brute Force

A boundary is valid precisely when nothing before it needs to move past anything after it during a full sort, which is exactly the prefix max versus suffix min comparison being checked here, so this is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), rescanning the prefix and suffix for every candidate boundary.  
> **Space:** O(1), no extra array is used.

**Limitation:** the prefix maximum and suffix minimum are each recomputed by a full rescan at every single candidate boundary, when the real decision at each position only depends on a small amount of information carried forward from before it.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: rescanning the full suffix for its minimum at every candidate boundary repeats almost the same scan over and over as the boundary shifts by one position at a time.  
>   
> What tracking chunk maximums as a stack fixes directly: a new value that is at least the most recent chunk's maximum can safely start its own new chunk, needing no suffix scan at all.  
>   
> What a smaller incoming value reveals: it proves the most recent chunk boundary was actually invalid, since this smaller value needed to be sorted inside that earlier chunk, forcing a merge.  
>   
> The core idea: maintain a stack of chunk maximums, push a new chunk when safe, and merge by repeatedly popping while the top of the stack still exceeds the incoming value, pushing back a single combined chunk maximum.

Walk through the array left to right while maintaining a stack of chunk maximums built up so far. When the next value is at least as large as the maximum on top of the stack, it can safely start its own brand new chunk, so push it. When the next value is smaller than the top of the stack, it cannot start a new chunk on its own, since it would need to be sorted into an earlier chunk. In that case, merge chunks by popping the stack while its top exceeds the new value, then push a single merged chunk whose maximum is the largest value among everything just popped (which is guaranteed to be at least the new value, since maximums only grow). The final number of entries left on the stack is the answer.

---

## 9. Optimized Solution

Maintain a stack of chunk maximums, merging chunks by popping whenever a smaller value arrives.

### Dry run for arr = [2, 1, 3, 4, 4]

| Value | Stack before | Action | Stack after |
|---|---|---|---|
| 2 | [] | empty stack, push as new chunk | [2] |
| 1 | [2] | 1 is smaller than top (2), pop and merge, push the larger max | [2] |
| 3 | [2] | 3 is at least the top (2), push as new chunk | [2, 3] |
| 4 | [2, 3] | 4 is at least the top (3), push as new chunk | [2, 3, 4] |
| 4 | [2, 3, 4] | 4 is at least the top (4), push as new chunk | [2, 3, 4, 4] |

![](../images/max-chunks-to-make-sorted-ii/1784664663579-142168005.png)

*Optimized: a stack of chunk maximums, merging chunks whenever a smaller value arrives*

**python**

```python
def max_chunks_to_sorted(arr):
    stack = []                                              # each entry is the max of one chunk seen so far
    for num in arr:
        if stack and stack[-1] > num:
            merged_max = stack.pop()
            while stack and stack[-1] > num:
                merged_max = max(merged_max, stack.pop())        # keep merging while the top still exceeds num
            stack.append(merged_max)                              # this merged chunk's max is at least num
        else:
            stack.append(num)                                     # this value safely starts its own new chunk
    return len(stack)


if __name__ == "__main__":
    arr = [2, 1, 3, 4, 4]
    print(max_chunks_to_sorted(arr))
```

**java**

```java
import java.util.*;

public class Main {
    int maxChunksToSorted(int[] arr) {
        Deque<Integer> stack = new ArrayDeque<>();                 // each entry is the max of one chunk seen so far
        for (int num : arr) {
            if (!stack.isEmpty() && stack.peek() > num) {
                int mergedMax = stack.pop();
                while (!stack.isEmpty() && stack.peek() > num) {
                    mergedMax = Math.max(mergedMax, stack.pop());        // keep merging while the top still exceeds num
                }
                stack.push(mergedMax);                                    // this merged chunk's max is at least num
            } else {
                stack.push(num);                                          // this value safely starts its own new chunk
            }
        }
        return stack.size();
    }

    public static void main(String[] args) {
        int[] arr = {2, 1, 3, 4, 4};
        Main solution = new Main();
        System.out.println(solution.maxChunksToSorted(arr));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxChunksToSorted(vector<int>& arr) {
    vector<int> stack;                                          // each entry is the max of one chunk seen so far
    for (int num : arr) {
        if (!stack.empty() && stack.back() > num) {
            int mergedMax = stack.back();
            stack.pop_back();
            while (!stack.empty() && stack.back() > num) {
                mergedMax = max(mergedMax, stack.back());              // keep merging while the top still exceeds num
                stack.pop_back();
            }
            stack.push_back(mergedMax);                                 // this merged chunk's max is at least num
        } else {
            stack.push_back(num);                                       // this value safely starts its own new chunk
        }
    }
    return (int)stack.size();
}

int main() {
    vector<int> arr = {2, 1, 3, 4, 4};
    cout << maxChunksToSorted(arr) << endl;
    return 0;
}
```

### Why This Works

This works because every entry left on the stack at the end represents one chunk whose maximum never needed to move past any later value, and merging collapses exactly the chunks that a smaller incoming value proves cannot be split apart, so the final stack size is exactly the maximum number of independently sortable chunks.

| Case | What Happens | Result |
|---|---|---|
| The incoming value is at least the current top of the stack | It is pushed as the start of a brand new chunk | The chunk count increases by one, since this value never needs to move backward |
| The incoming value is smaller than the current top of the stack | The stack is popped and merged until the top no longer exceeds it, then one combined maximum is pushed back | Exactly the chunks that must combine are merged, and no more |

> **Time and Space Complexity**
> 
> **Time:** O(n), each value is pushed and popped from the stack at most once overall.  
> **Space:** O(n) in the worst case, for the stack of chunk maximums.

---

## 10. Complexity Comparison

| Solution | Time | Space | Handles Duplicates | Interview Recommendation |
|---|---|---|---|---|
| Brute force (rescan prefix and suffix) | O(n squared) | O(1) | Yes, but slow | Correct, but does not scale to large arrays. |
| Optimized (stack of chunk maximums) | O(n) | O(n) | Yes, and efficiently | The expected answer, the standard monotonic stack pattern for this problem. |

---

## 11. Key Takeaways

This problem is a good test of recognizing when a running maximum comparison needs to be paired with a merge step, since duplicates and out of place small values can force several previously separate chunks to collapse back into one.

### Common Mistakes

- Applying the simpler running max versus expected running sum trick from this problem's easier sibling (which assumes the array is a permutation of 0 through n minus 1), which silently breaks the moment duplicate values are allowed.
- Forgetting to keep merging while the stack top still exceeds the current value, stopping after only a single pop.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An array that is already sorted | Never needs to merge, and ends with every element as its own chunk. |
| An array with many repeated values | Merges can cascade several chunks together at once. |

### Interview Tips

Explicitly contrast this with the simpler "Max Chunks to Make Sorted" variant that assumes distinct values 0 through n minus 1, and explain why that trick does not generalize once duplicates are allowed.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the values can repeat, unlike the simpler version"**, think: a stack of chunk maximums with a merge step, not the permutation based running sum trick.  
> If the interviewer says **"why does a smaller value force a merge"**, think: it proves that value needed to be sorted inside the earlier chunk, so the two cannot remain separate.  
> If the interviewer says **"can you do this without extra space"**, think: in the worst case (strictly decreasing input) the stack can still grow to size n, so O(n) space is unavoidable in general.

### Interview Follow-up Questions

- Why does a value at least as large as the current chunk maximum always safely start a new chunk?
- Why must merging continue popping while the stack top still exceeds the incoming value, rather than stopping after one pop?
- How does this approach differ from the simpler "Max Chunks to Make Sorted" variant that assumes a permutation of 0 through n minus 1?
- How would you also return the actual chunk boundaries, not just their count?
- What is the worst case size the stack can reach, and for what kind of input does that happen?

### Pattern Connections

- Sliding Window Maximum, whose monotonic deque merging on violation is the same overall shape applied here to a stack of chunk maximums instead.
- Any monotonic stack problem (next greater element, largest rectangle in a histogram, and similar), where popping and merging on a violating value is the standard technique.
- Prefix and suffix extremum problems throughout this sheet, whose "precompute once, compare directly" instinct underlies the brute force's prefix max versus suffix min check here.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(n) space, using a stack of chunk maximums.

---

## 12. Final Summary

- **Pattern:** a monotonic stack of chunk maximums, merging adjacent chunks whenever a smaller value proves the split invalid.
- **Core Idea:** a value at least as large as the current chunk maximum can safely start a new chunk, while a smaller value proves the most recent chunk boundary was invalid and forces a merge, collapsing exactly the chunks that cannot be separated.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(1) for the brute force, O(n) for the optimized approach's stack in the worst case.
- **Most Important Observation:** a smaller incoming value is proof, not just a signal, that an earlier chunk boundary was wrong, which is exactly what justifies merging rather than just comparing.
- **Interview Difficulty:** the brute force check is easy to state; correctly implementing the merge-while-popping step, and contrasting it with the simpler permutation based variant, is what shows real depth.
- **One line memory trick:** push a new chunk when safe, merge by popping while the top still exceeds the incoming value.

---

# Practice in the code editor

## Problem

You are given an integer array arr.

We split arr into some number of chunks (that is, partitions), and individually sort each chunk. After concatenating them, the result should equal the sorted array.

Return the largest number of chunks we can make to sort the array.

Each chunk is a contiguous, non-empty block of the array, and every element belongs to exactly one chunk. The values are not a permutation: they can be any non-negative integers and may repeat. A cut between position i and position i + 1 is allowed exactly when every value in arr[0..i] is less than or equal to every value in arr[i+1..n-1]. Keeping the whole array as one chunk always works, so the answer is at least 1.

Input format: The first line contains the integer n. The second line contains the n integers of arr separated by spaces.

Output format: Print a single integer, the maximum number of chunks.

## Examples

**Example 1**

```
Input:  arr = [5,4,3,2,1]
Output: 1
```

Splitting into two or more chunks will not return the required result. For example, splitting into [5, 4], [3, 2, 1] will result in [4, 5, 1, 2, 3], which is not sorted.
**Example 2**

```
Input:  arr = [2,1,3,4,4]
Output: 4
```

We can split into two chunks, such as [2, 1], [3, 4, 4]. However, splitting into [2, 1], [3], [4], [4] is the highest number of chunks possible.
**Example 3**

```
Input:  arr = [1,2,3,4]
Output: 4
```

The array is already sorted, so every element can be its own chunk.

## Constraints

- `1 <= arr.length <= 2000`
- `0 <= arr[i] <= 10^8`

## Hints

<details><summary>Hint 1</summary>

A chunk boundary can only be placed where every value in the chunks so far is guaranteed to be less than or equal to every value in every chunk that comes after.

</details>

<details><summary>Hint 2</summary>

Track the running maximum of each 'candidate chunk' using a stack. If a new value is smaller than the top of the stack, it means the current chunk boundary was wrong and needs to merge backward with previous chunks.

</details>

<details><summary>Hint 3</summary>

When a violation happens, pop the current chunk's maximum, then keep merging (popping) any previous chunk whose maximum is larger than the new value, since they can no longer stay separate; finally push the original maximum back on top, representing the newly merged, larger chunk.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print the maximum number of chunks arr can be split into, such that
    // sorting each chunk individually and concatenating them all together
    // equals the fully sorted array.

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
        long[] arr = new long[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextLong();

        // Write your solution here.
        // Print the maximum number of chunks arr can be split into, such that
        // sorting each chunk individually and concatenating them all together
        // equals the fully sorted array.
    }
}

```

**python**

```python
def main():
    n = int(input())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum number of chunks arr can be split into, such that
    # sorting each chunk individually and concatenating them all together
    # equals the fully sorted array.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const arr = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the maximum number of chunks arr can be split into, such that
// sorting each chunk individually and concatenating them all together
// equals the fully sorted array.

```

## Sample test cases

**Test 1**

Input:

```
5
5 4 3 2 1
```

Expected output:

```
1
```
**Test 2**

Input:

```
5
2 1 3 4 4
```

Expected output:

```
4
```

