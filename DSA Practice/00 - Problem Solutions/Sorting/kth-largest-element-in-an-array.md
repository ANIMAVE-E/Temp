# Kth Largest Element in an Array

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: Sorting, Heap, Array · Category: Sorting

> Find the kth largest element in an array, using a size-capped min-heap instead of a full sort.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/kth-largest-element-in-an-array  
Code editor: https://algorithmxlr8.io/solve-dsa/kth-largest-element-in-an-array

## 1. Problem Statement

Given an integer array nums and an integer k, return the kth largest element in the array. This means the kth largest element in sorted order, not the kth distinct value.

![](../images/kth-largest-element-in-an-array/1785092422629-109265373.png)

*A size-capped min-heap always holds the k largest numbers seen so far, with the smallest of them on top.*

| Field | Details |
|---|---|
| Input | nums[] (may contain duplicates), k (1-indexed rank from the largest) |
| Output | The kth largest value (duplicates count individually, not as one distinct value) |

---

## 2. Pattern Detection

"The kth largest (or smallest) element" is the classic signal for a size-capped heap: maintain a min-heap of size k, and whenever a new element would grow it beyond k, evict the smallest. Whatever remains at the top of the heap at the end is exactly the kth largest overall.

> 💡 **Connection**
> 
> This exact size-capped-heap pattern reused across many problems in this project (Maximum Performance of a Team's speed heap, Maximum Number of Robots' deque) for maintaining "the k best candidates so far."

---

## 3. Understand the Problem

Picture a podium with only k spots, open to any new contender. Whenever a new contender is stronger than the weakest spot currently on the podium, that weakest spot is replaced. After every contender has been considered, the weakest spot remaining on the podium is exactly the kth strongest overall.

![](../images/kth-largest-element-in-an-array/1785092424539-694736117.png)

*The podium always holds the k strongest so far, with the weakest of them easily replaced.*

- Push every number into a min-heap.
- Whenever the heap exceeds size k, pop the smallest, since it can no longer be among the top k.
- After processing all numbers, the heap's top (the smallest of the remaining k) is exactly the kth largest.

---

## 4. Understand with Examples

nums = [3,2,1,5,6,4], k = 2.

| Number processed | Heap after (size capped at 2) |
|---|---|
| 3 | [3] |
| 2 | [2, 3] |
| 1 | [2, 3] (1 pushed then popped as the smallest) |
| 5 | [3, 5] (2 popped) |
| 6 | [5, 6] (3 popped) |
| 4 | [5, 6] (4 pushed then popped) |

> **Answer**
> 
> The final heap is [5, 6], with 5 on top (the smaller of the two), matching the expected output of 5, the 2nd largest value in the array.

---

## 5. How Should We Think?

The simplest approach sorts the entire array and reads off the kth-from-the-end element directly. This is correct and simple, but sorts the ENTIRE array even when k is small.

A size-capped min-heap only ever holds k elements at a time, doing less work overall when k is much smaller than n, since only the top k candidates are maintained rather than a full sorted order of everything.

---

## 6. Brute Force Solution

Sort the entire array and read the kth-from-the-end element directly.

**python**

```python
def find_kth_largest(nums, k):
    sorted_nums = sorted(nums, reverse=True)
    return sorted_nums[k - 1]


if __name__ == "__main__":
    print(find_kth_largest([3, 2, 1, 5, 6, 4], 2))
    print(find_kth_largest([3, 2, 3, 1, 2, 4, 5, 5, 6], 4))
```

**java**

```java
import java.util.*;

public class Main {
    static int findKthLargest(int[] nums, int k) {
        int[] sorted = nums.clone();
        Arrays.sort(sorted);
        return sorted[sorted.length - k];
    }

    public static void main(String[] args) {
        System.out.println(findKthLargest(new int[]{3, 2, 1, 5, 6, 4}, 2));
        System.out.println(findKthLargest(new int[]{3, 2, 3, 1, 2, 4, 5, 5, 6}, 4));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findKthLargest(vector<int>& nums, int k) {
    vector<int> sorted = nums;
    sort(sorted.begin(), sorted.end());
    return sorted[sorted.size() - k];
}

int main() {
    vector<int> nums1 = {3, 2, 1, 5, 6, 4};
    cout << findKthLargest(nums1, 2) << endl;
    vector<int> nums2 = {3, 2, 3, 1, 2, 4, 5, 5, 6};
    cout << findKthLargest(nums2, 4) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n log n) | Full sort of the entire array |
| Space | O(n) | The sorted copy |

> **Bottleneck**
> 
> Sorting the entire array does unnecessary work when only the top k elements actually matter, especially when k is much smaller than n.

---

## 8. Optimize the Solution

Maintain a min-heap capped at size k. Push every number; whenever the heap exceeds k elements, pop the smallest. At the end, the heap's top is the kth largest element, since only the k largest values survive in the heap.

- Push each number into the heap, O(log k) per push.
- If the heap size exceeds k, pop the smallest, O(log k).
- The heap top at the end is the answer, O(1) to read.

---

## 9. Optimized Solution

**python**

```python
import heapq


def find_kth_largest(nums, k):
    heap = []
    for n in nums:
        heapq.heappush(heap, n)
        if len(heap) > k:
            heapq.heappop(heap)
    return heap[0]


if __name__ == "__main__":
    print(find_kth_largest([3, 2, 1, 5, 6, 4], 2))
    print(find_kth_largest([3, 2, 3, 1, 2, 4, 5, 5, 6], 4))
```

**java**

```java
import java.util.*;

public class Main {
    static int findKthLargest(int[] nums, int k) {
        PriorityQueue<Integer> heap = new PriorityQueue<>();
        for (int n : nums) {
            heap.add(n);
            if (heap.size() > k) {
                heap.poll();
            }
        }
        return heap.peek();
    }

    public static void main(String[] args) {
        System.out.println(findKthLargest(new int[]{3, 2, 1, 5, 6, 4}, 2));
        System.out.println(findKthLargest(new int[]{3, 2, 3, 1, 2, 4, 5, 5, 6}, 4));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findKthLargest(vector<int>& nums, int k) {
    priority_queue<int, vector<int>, greater<int>> heap;
    for (int n : nums) {
        heap.push(n);
        if ((int)heap.size() > k) {
            heap.pop();
        }
    }
    return heap.top();
}

int main() {
    vector<int> nums1 = {3, 2, 1, 5, 6, 4};
    cout << findKthLargest(nums1, 2) << endl;
    vector<int> nums2 = {3, 2, 3, 1, 2, 4, 5, 5, 6};
    cout << findKthLargest(nums2, 4) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, full sort | O(n log n) | O(n) |
| Optimized, size-capped min-heap | O(n log k) | O(k) |

---

## 11. Key Takeaways

- "The kth largest/smallest" is a strong signal for a size-capped heap, avoiding a full sort of the whole collection.
- A min-heap capped at size k naturally surfaces the kth largest at its top, since anything weaker than the current top k is discarded immediately.
- This pattern scales especially well when k is much smaller than the total input size n.

---

## 12. Final Summary

Kth Largest Element in an Array is solved with a min-heap capped at size k: every number is pushed, and the smallest is evicted whenever the heap exceeds k elements. The heap's top at the end is exactly the kth largest, giving O(n log k) time instead of a full O(n log n) sort.

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, return the kth largest element in the array.

Note that it is the kth largest element in sorted order, not the kth distinct element. Duplicates are counted separately, so in [3,2,3,1] the largest is 3 and the 2nd largest is also 3.

Can you solve it without sorting? An expected O(n) solution is possible with quickselect, and an O(n log k) solution with a heap of size k.

Input format: The first line contains two integers n and k, where n is the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the kth largest element of nums.

## Examples

**Example 1**

```
Input:  nums = [3,2,1,5,6,4], k = 2
Output: 5
```

Sorted from largest to smallest the array is [6,5,4,3,2,1], so the 2nd largest element is 5.
**Example 2**

```
Input:  nums = [3,2,3,1,2,4,5,5,6], k = 4
Output: 4
```

Sorted from largest to smallest the array is [6,5,5,4,3,3,2,2,1]. The two 5s count separately, so the 4th largest element is 4.

## Constraints

- `1 <= k <= nums.length <= 10^5`
- `-10^4 <= nums[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Maintain a min-heap capped at size k.

</details>

<details><summary>Hint 2</summary>

Push every number into the heap; whenever it exceeds k elements, pop the smallest.

</details>

<details><summary>Hint 3</summary>

After processing every number, the heap's top is exactly the kth largest.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Maintain a min-heap capped at size k. Push every number; pop the
    // smallest whenever the heap exceeds k elements. Print the heap's
    // top at the end, the kth largest value.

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Maintain a min-heap capped at size k. Push every number; pop the
        // smallest whenever the heap exceeds k elements. Print the heap's
        // top at the end, the kth largest value.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Maintain a min-heap capped at size k. Push every number; pop the
    # smallest whenever the heap exceeds k elements. Print the heap's
    # top at the end, the kth largest value.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Maintain a min-heap capped at size k. Push every number; pop the
// smallest whenever the heap exceeds k elements. Print the heap's
// top at the end, the kth largest value.

```

## Sample test cases

**Test 1**

Input:

```
6 2
3 2 1 5 6 4
```

Expected output:

```
5
```
**Test 2**

Input:

```
9 4
3 2 3 1 2 4 5 5 6
```

Expected output:

```
4
```

