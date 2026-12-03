# Smallest Range Covering Elements from K Lists

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: Sorting, Heap, Sliding Window · Category: Sorting

> Find the smallest range including at least one element from each of k sorted lists, using a min-heap k-way merge with a running maximum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/smallest-range-covering-elements-from-k-lists  
Code editor: https://algorithmxlr8.io/solve-dsa/smallest-range-covering-elements-from-k-lists

## 1. Problem Statement

Given k lists of sorted integers, find the smallest range [start, end] that includes at least one number from each of the k lists. If multiple ranges are equally small, return the one with the smallest start.

![](../images/smallest-range-covering-elements-from-k-lists/1785096694233-24252013.png)

*A min-heap tracks the current smallest pointer value across all lists, while a running maximum tracks the largest.*

| Field | Details |
|---|---|
| Input | k lists, each individually sorted ascending |
| Output | [start, end], the smallest range containing at least one element from every list |
| Tie-break | Among equally small ranges, prefer the smaller start |

---

## 2. Pattern Detection

Needing "the current smallest among k pointers, one per sorted list" is the classic k-way merge pattern, solved with a min-heap holding one candidate per list. Advancing only the SMALLEST pointer at each step (since it is the one holding back the range from shrinking) while tracking a running maximum finds every relevant candidate range in order.

> 💡 **Connection**
> 
> This is the same k-way-merge min-heap technique used for problems like merging k sorted lists, adapted here to track a RANGE (min to max across all pointers) rather than merging into one combined sequence.

---

## 3. Understand the Problem

Picture one runner starting at the front of each sorted list, all moving forward together. At any moment, the range from the slowest (smallest value) runner to the fastest (largest value) runner is a valid candidate, since it spans at least one value from every list. Advancing the SLOWEST runner is always the best move, since only advancing them can possibly shrink this range further.

![](../images/smallest-range-covering-elements-from-k-lists/1785096696942-547793011.png)

*Advancing the slowest runner is the only move that can shrink the current range.*

- Seed a min-heap with the first element of every list, and track the running maximum across all current pointers.
- Repeatedly pop the minimum (the current worst/slowest pointer); measure the range against the running maximum, updating the best answer if smaller.
- Advance ONLY the list the minimum came from; if that list runs out, no further range can include all k lists, so stop.

---

## 4. Understand with Examples

nums = [[4,10,15,24,26],[0,9,12,20],[5,18,22,30]].

| Step | Popped (value, list) | Running max | Range, width |
|---|---|---|---|
| 1 | (0, list1) | 5 | [0,5], width 5 (new best) |
| 2 | (4, list0) | 9 | [4,9], width 5 |
| 3 | (5, list2) | 10 | [5,10], width 5 |
| 4 | (9, list1) | 18 | [9,18], width 9 |
| 5 | (10, list0) | 18 | [10,18], width 8 |
| 6 | (12, list1) | 18 | [12,18], width 6 |
| 7 | (15, list0) | 20 | [15,20], width 5 |
| 8 | (18, list2) | 24 | [18,24], width 6 |
| 9 | (20, list1) | 24 | [20,24], width 4 (new best, list1 now exhausted, stop) |

> **Answer**
> 
> The smallest range found across the full sweep is [20, 24] (width 4), matching the expected output exactly. This range includes 24 from list0, 20 from list1, and 22 from list2.

---

## 5. How Should We Think?

A direct approach re-scans all k current pointer values on every step to find both the minimum and maximum, advancing the list holding the minimum. This is correct but costs O(k) per step instead of O(log k).

A min-heap answers "which list currently holds the minimum" in O(log k), while a separately tracked running maximum (updated only when a new, larger value is pushed) avoids ever rescanning all k pointers just to find the maximum.

---

## 6. Brute Force Solution

At each step, scan all k current pointer values directly to find both the minimum (to advance) and maximum (to measure the range).

**python**

```python
def smallest_range(nums):
    k = len(nums)
    pointers = [0] * k
    best_start, best_end = -float('inf'), float('inf')

    while True:
        cur_min = min(nums[i][pointers[i]] for i in range(k))
        cur_max = max(nums[i][pointers[i]] for i in range(k))

        if cur_max - cur_min < best_end - best_start:
            best_start, best_end = cur_min, cur_max

        min_list = min(range(k), key=lambda i: nums[i][pointers[i]])
        pointers[min_list] += 1
        if pointers[min_list] == len(nums[min_list]):
            break

    return [best_start, best_end]


if __name__ == "__main__":
    print(smallest_range([[4, 10, 15, 24, 26], [0, 9, 12, 20], [5, 18, 22, 30]]))
    print(smallest_range([[1, 2, 3], [1, 2, 3], [1, 2, 3]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] smallestRange(List<List<Integer>> nums) {
        int k = nums.size();
        int[] pointers = new int[k];
        int bestStart = 0, bestEnd = 0, bestWidth = Integer.MAX_VALUE;

        while (true) {
            int curMin = Integer.MAX_VALUE, curMax = Integer.MIN_VALUE, minList = -1;
            for (int i = 0; i < k; i++) {
                int val = nums.get(i).get(pointers[i]);
                if (val < curMin) { curMin = val; minList = i; }
                curMax = Math.max(curMax, val);
            }
            if (curMax - curMin < bestWidth) {
                bestWidth = curMax - curMin;
                bestStart = curMin;
                bestEnd = curMax;
            }
            pointers[minList]++;
            if (pointers[minList] == nums.get(minList).size()) break;
        }
        return new int[]{bestStart, bestEnd};
    }

    public static void main(String[] args) {
        List<List<Integer>> nums1 = Arrays.asList(
            Arrays.asList(4, 10, 15, 24, 26),
            Arrays.asList(0, 9, 12, 20),
            Arrays.asList(5, 18, 22, 30)
        );
        System.out.println(Arrays.toString(smallestRange(nums1)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> smallestRange(vector<vector<int>>& nums) {
    int k = nums.size();
    vector<int> pointers(k, 0);
    int bestStart = 0, bestEnd = 0, bestWidth = INT_MAX;

    while (true) {
        int curMin = INT_MAX, curMax = INT_MIN, minList = -1;
        for (int i = 0; i < k; i++) {
            int val = nums[i][pointers[i]];
            if (val < curMin) { curMin = val; minList = i; }
            curMax = max(curMax, val);
        }
        if (curMax - curMin < bestWidth) {
            bestWidth = curMax - curMin;
            bestStart = curMin;
            bestEnd = curMax;
        }
        pointers[minList]++;
        if (pointers[minList] == (int)nums[minList].size()) break;
    }
    return {bestStart, bestEnd};
}

int main() {
    vector<vector<int>> nums1 = {{4, 10, 15, 24, 26}, {0, 9, 12, 20}, {5, 18, 22, 30}};
    auto r1 = smallestRange(nums1);
    cout << "[" << r1[0] << "," << r1[1] << "]" << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(k * n) | n is the total number of elements across all lists, each step scans all k pointers |
| Space | O(k) | The pointers array |

> **Bottleneck**
> 
> Rescanning all k pointers every step to find the minimum is unnecessary once a min-heap can answer that in O(log k).

---

## 8. Optimize the Solution

Seed a min-heap with the first element (value, list index, position) from every list, and track a running maximum. Repeatedly pop the minimum, compare the range (runningMax - poppedValue) against the best found, then advance that list's pointer, pushing its next value and updating the running maximum. Stop the moment any list is exhausted, since no range can then cover all k lists.

- Seed the heap with one entry per list, O(k log k), tracking the initial running maximum.
- Each step: pop the min (O(log k)), measure the range, push the next element of that list if one exists (O(log k)), update the running maximum.
- Stop when any list is exhausted.

---

## 9. Optimized Solution

**python**

```python
import heapq


def smallest_range(nums):
    k = len(nums)
    heap = []
    cur_max = -float('inf')

    for i in range(k):
        heapq.heappush(heap, (nums[i][0], i, 0))
        cur_max = max(cur_max, nums[i][0])

    best_start, best_end = -float('inf'), float('inf')

    while True:
        val, list_idx, elem_idx = heapq.heappop(heap)
        if cur_max - val < best_end - best_start:
            best_start, best_end = val, cur_max

        elem_idx += 1
        if elem_idx == len(nums[list_idx]):
            break

        next_val = nums[list_idx][elem_idx]
        cur_max = max(cur_max, next_val)
        heapq.heappush(heap, (next_val, list_idx, elem_idx))

    return [best_start, best_end]


if __name__ == "__main__":
    print(smallest_range([[4, 10, 15, 24, 26], [0, 9, 12, 20], [5, 18, 22, 30]]))
    print(smallest_range([[1, 2, 3], [1, 2, 3], [1, 2, 3]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] smallestRange(List<List<Integer>> nums) {
        int k = nums.size();
        PriorityQueue<int[]> heap = new PriorityQueue<>((a, b) -> a[0] - b[0]);
        int curMax = Integer.MIN_VALUE;

        for (int i = 0; i < k; i++) {
            int val = nums.get(i).get(0);
            heap.add(new int[]{val, i, 0});
            curMax = Math.max(curMax, val);
        }

        int bestStart = 0, bestEnd = 0, bestWidth = Integer.MAX_VALUE;

        while (true) {
            int[] top = heap.poll();
            int val = top[0], listIdx = top[1], elemIdx = top[2];
            if (curMax - val < bestWidth) {
                bestWidth = curMax - val;
                bestStart = val;
                bestEnd = curMax;
            }

            elemIdx++;
            if (elemIdx == nums.get(listIdx).size()) break;

            int nextVal = nums.get(listIdx).get(elemIdx);
            curMax = Math.max(curMax, nextVal);
            heap.add(new int[]{nextVal, listIdx, elemIdx});
        }
        return new int[]{bestStart, bestEnd};
    }

    public static void main(String[] args) {
        List<List<Integer>> nums1 = Arrays.asList(
            Arrays.asList(4, 10, 15, 24, 26),
            Arrays.asList(0, 9, 12, 20),
            Arrays.asList(5, 18, 22, 30)
        );
        System.out.println(Arrays.toString(smallestRange(nums1)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> smallestRange(vector<vector<int>>& nums) {
    int k = nums.size();
    using T = tuple<int,int,int>;
    priority_queue<T, vector<T>, greater<T>> heap;
    int curMax = INT_MIN;

    for (int i = 0; i < k; i++) {
        heap.push({nums[i][0], i, 0});
        curMax = max(curMax, nums[i][0]);
    }

    int bestStart = 0, bestEnd = 0, bestWidth = INT_MAX;

    while (true) {
        auto [val, listIdx, elemIdx] = heap.top(); heap.pop();
        if (curMax - val < bestWidth) {
            bestWidth = curMax - val;
            bestStart = val;
            bestEnd = curMax;
        }

        elemIdx++;
        if (elemIdx == (int)nums[listIdx].size()) break;

        int nextVal = nums[listIdx][elemIdx];
        curMax = max(curMax, nextVal);
        heap.push({nextVal, listIdx, elemIdx});
    }
    return {bestStart, bestEnd};
}

int main() {
    vector<vector<int>> nums1 = {{4, 10, 15, 24, 26}, {0, 9, 12, 20}, {5, 18, 22, 30}};
    auto r1 = smallestRange(nums1);
    cout << "[" << r1[0] << "," << r1[1] << "]" << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, full pointer rescan each step | O(k * n) | O(k) |
| Optimized, min-heap k-way merge | O(n log k) | O(k) |

---

## 11. Key Takeaways

- A min-heap of one candidate per sorted list is the standard k-way-merge technique for "which list currently holds the smallest/next value."
- Advancing only the list holding the current minimum is always the correct greedy move for shrinking a min-to-max range across multiple pointers.
- Tracking the running maximum separately (updated only on push) avoids ever needing to rescan all k pointers just to find it.

---

## 12. Final Summary

Smallest Range Covering Elements from K Lists is solved with a min-heap holding one pointer per list, paired with a running maximum. Repeatedly advancing the list holding the current minimum, while tracking the smallest range seen, finds the answer in O(n log k) time, the classic k-way-merge pattern adapted to range-tracking instead of full merging.

---

# Practice in the code editor

## Problem

You have k lists of sorted integers in non-decreasing order. Find the smallest range that includes at least one number from each of the k lists.

We define the range [a, b] is smaller than range [c, d] if b - a < d - c or a < c if b - a == d - c.

A range [a, b] includes a number x when a <= x <= b, and both ends are integers. The answer range always uses values that appear in the lists, and a range with a == b is allowed when one value appears in every list. Among all ranges of the minimum width, the one with the smallest start is the answer, so the result is unique.

Input format: The first line contains an integer k, the number of lists. Each of the next k lines describes one list: it starts with the length of the list, followed by its elements in non-decreasing order, all separated by single spaces.

Output format: Print the two integers a and b of the smallest range, separated by a single space.

## Examples

**Example 1**

```
Input:  nums = [[4,10,15,24,26],[0,9,12,20],[5,18,22,30]]
Output: [20,24]
```

List 1 has 24 in the range [20,24], list 2 has 20 and list 3 has 22. No range of width less than 4 contains a number from all three lists.
**Example 2**

```
Input:  nums = [[1,2,3],[1,2,3],[1,2,3]]
Output: [1,1]
```

The value 1 appears in every list, so the range [1,1] of width 0 works. [2,2] and [3,3] also have width 0, but [1,1] has the smallest start.

## Constraints

- `nums.length == k`
- `1 <= k <= 3500`
- `1 <= nums[i].length <= 50`
- `-10^5 <= nums[i][j] <= 10^5`
- `nums[i] is sorted in non-decreasing order`

## Hints

<details><summary>Hint 1</summary>

Seed a min-heap with the first element of each list, tracking the running maximum across all current pointers.

</details>

<details><summary>Hint 2</summary>

Repeatedly pop the minimum, compare its range against the best found, then advance only that list's pointer.

</details>

<details><summary>Hint 3</summary>

Stop the moment any list is exhausted, since no further range can include all k lists; avoid computing width as bestEnd - bestStart with sentinel values, since that can overflow.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int k;
    cin >> k;
    vector<vector<int>> nums(k);
    for (int i = 0; i < k; i++) {
        int len;
        cin >> len;
        nums[i].resize(len);
        for (int j = 0; j < len; j++) cin >> nums[i][j];
    }

    // Write your solution here.
    // Seed a min-heap with the first element of every list, tracking
    // a running maximum. Pop the min, measure the range against the
    // best found (using a separate bestWidth variable, not
    // bestEnd - bestStart, to avoid overflow), then advance that
    // list's pointer. Stop when any list is exhausted. Print the
    // range as "start end".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int k = sc.nextInt();
        int[][] nums = new int[k][];
        for (int i = 0; i < k; i++) {
            int len = sc.nextInt();
            nums[i] = new int[len];
            for (int j = 0; j < len; j++) nums[i][j] = sc.nextInt();
        }

        // Write your solution here.
        // Seed a min-heap with the first element of every list, tracking
        // a running maximum. Pop the min, measure the range against the
        // best found (using a separate bestWidth variable, not
        // bestEnd - bestStart, to avoid overflow), then advance that
        // list's pointer. Stop when any list is exhausted. Print the
        // range as "start end".
    }
}

```

**python**

```python
def main():
    k = int(input())
    nums = []
    for _ in range(k):
        parts = list(map(int, input().split()))
        nums.append(parts[1:])

    # Write your solution here.
    # Seed a min-heap with the first element of every list, tracking
    # a running maximum. Pop the min, measure the range against the
    # best found, then advance that list's pointer. Stop when any
    # list is exhausted. Print the range as "start end".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const k = parseInt(data[idx++]);
const nums = [];
for (let i = 0; i < k; i++) {
  const parts = data[idx++].split(' ').map(Number);
  nums.push(parts.slice(1));
}

// Write your solution here.
// Seed a min-heap with the first element of every list, tracking
// a running maximum. Pop the min, measure the range against the
// best found, then advance that list's pointer. Stop when any
// list is exhausted. Print the range as "start end".

```

## Sample test cases

**Test 1**

Input:

```
3
5 4 10 15 24 26
4 0 9 12 20
4 5 18 22 30
```

Expected output:

```
20 24
```
**Test 2**

Input:

```
3
3 1 2 3
3 1 2 3
3 1 2 3
```

Expected output:

```
1 1
```

