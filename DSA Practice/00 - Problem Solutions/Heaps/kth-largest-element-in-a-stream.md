# Kth Largest Element in a Stream

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: heap, design · Category: Heaps

> Brute force to optimized: appending and re-sorting the entire stream on every add versus a min-heap capped at size k, keeping the kth largest at the top.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/kth-largest-element-in-a-stream  
Code editor: https://algorithmxlr8.io/solve-dsa/kth-largest-element-in-a-stream

## 1. Problem Statement

**Problem Summary:** Design a class that keeps track of the kth largest element in a growing stream of numbers. It is initialized with an integer k and an initial array of numbers. It supports an add(val) operation that adds val to the stream and returns the current kth largest element in the stream, after the addition.

![](../images/kth-largest-element-in-a-stream/1785401480098-20726565.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | k, an initial array of numbers, then a sequence of add(val) calls |
| Output | The kth largest element in the stream so far, returned after every add |
| Goal | Answer each add efficiently, without re-sorting everything seen so far |
| Constraints | 1 <= k <= 10^4; at least k elements will exist in the stream by the time a query needing them occurs |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only the kth largest value is ever needed, not the full sorted order | A min-heap holding just the k largest values seen so far |
| New values keep arriving continuously (a stream) | A data structure that supports fast insertion and fast access to the boundary value, exactly what a heap provides |

---

## 3. Understand the Problem

Maintain a running stream of numbers, and after every new number is added, report what the kth largest value in the entire stream so far would be.

> **Analogy: A Leaderboard That Only Tracks the Top k Scores**
> 
> Picture a leaderboard that only ever needs to display the top k scores, and specifically needs fast access to the LOWEST score currently among those top k (since that is exactly the kth largest overall). Every new score either doesn't make the cut, or bumps out whichever of the current top k was weakest.

![](../images/kth-largest-element-in-a-stream/1785401481829-189873150.png)

*A min-heap of just the k largest values; its smallest entry is the kth largest overall*

---

## 4. Understand with Examples

### Example: k = 3, initial nums = [4,5,8,2]

add(3) returns 4 (the 3rd largest among 4,5,8,2,3 is 4); add(5) returns 5; add(10) returns 5; add(9) returns 8; add(4) returns 8.

### Edge case: fewer than k elements exist so far

The problem guarantees add will only be called when at least k elements will exist in the stream, so the kth largest is always well defined at query time.

---

## 5. How Should We Think?

Before re-sorting the entire stream on every single add, notice that only the boundary value, the smallest among the current top k, is ever actually needed.

> 💡 **Building the Intuition**
> 
> Observation 1: The kth largest value overall is exactly the smallest value among the top k largest values seen so far.  
>   
> Observation 2: A min-heap of size k, holding only those top k candidates, has its smallest value sitting right at the top, an O(1) lookup.  
>   
> Observation 3: When a new value arrives, push it into the heap; if the heap now holds more than k elements, the smallest one (previously the kth largest) is no longer in the top k, and should be removed.  
>   
> Observation 4: After this adjustment, the heap always holds exactly the k largest values seen so far, and its top is always the current kth largest.

This leads to maintaining a min-heap capped at size k, pushing every new value in and popping the smallest whenever the heap exceeds size k, always leaving the answer sitting at the top.

---

## 6. Brute Force Solution

Keep every number seen so far in a list; on each add, insert the new value, sort the entire list, and read off the kth value from the end.

### Step by step algorithm

- Maintain a plain list of every number added so far.
- On add(val), append val to the list.
- Sort the entire list, and return the element at position (length minus k) from the start.

![](../images/kth-largest-element-in-a-stream/1785401483267-123723050.png)

*Brute force flow: append, then sort the entire stream, on every single add*

**python**

```python
class KthLargest:
    def __init__(self, k, nums):
        self.k = k
        self.nums = list(nums)

    def add(self, val):
        self.nums.append(val)
        self.nums.sort()                 # re-sort everything seen so far
        return self.nums[-self.k]
```

**java**

```java
import java.util.*;

public class KthLargest {
    int k;
    List<Integer> nums;

    KthLargest(int k, int[] initial) {
        this.k = k;
        nums = new ArrayList<>();
        for (int x : initial) nums.add(x);
    }

    int add(int val) {
        nums.add(val);
        Collections.sort(nums);            // re-sort everything seen so far
        return nums.get(nums.size() - k);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class KthLargest {
public:
    int k;
    vector<int> nums;

    KthLargest(int k, vector<int>& initial) : k(k), nums(initial) {}

    int add(int val) {
        nums.push_back(val);
        sort(nums.begin(), nums.end());     // re-sort everything seen so far
        return nums[nums.size() - k];
    }
};
```

### Why the code is written this way

- Every value ever added is retained in full, with no attempt to discard values that can never matter to the answer.
- Sorting the whole list on every add guarantees correctness, at the cost of repeating almost all of the previous sort's work.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n) per add, where n is the number of elements seen so far, since the entire list is re-sorted every time.  
> **Space:** O(n), storing every value ever added.

**Limitation:** only the top k values, and specifically just the smallest of those, are ever relevant to the answer; storing and re-sorting every value ever seen wastes enormous effort on values that can never affect the result.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why keeping every value is unnecessary: any value that is not among the current top k can never become the kth largest again just by more values being added, since add only ever adds a new value, it never removes from the stream.  
>   
> What structure needs only k elements: a min-heap holding exactly the k largest values seen so far, its smallest element (the top of a min-heap) is exactly the kth largest overall.  
>   
> What happens when a new value arrives: push it into the heap; if the heap now holds more than k elements, pop the smallest one, since it has been displaced from the top k.  
>   
> The core idea: maintain a min-heap capped at size k, so its top is always instantly the current kth largest value, no sorting required on any add.

Maintain a min-heap that never holds more than k elements. On add(val), push val into the heap; if the heap's size exceeds k, pop its smallest element. The heap's top, after this adjustment, is always the current kth largest value.

---

## 9. Optimized Solution

### Dry run for k = 3, initial nums = [4,5,8,2], then add(3)

| Step | Heap contents (min-heap) | Action |
|---|---|---|
| After inserting 4,5,8,2 one at a time, capped at size 3 | {4,5,8} (2 was popped as the smallest once size exceeded 3) | top = 4 |
| add(3) | push 3: {3,4,5,8}, size 4 > 3, pop smallest (3) | heap back to {4,5,8}, top = 4 |

![](../images/kth-largest-element-in-a-stream/1785401484698-705712868.png)

*Optimized flow: push into a size-k min-heap, pop the smallest if it overflows*

**python**

```python
import heapq

class KthLargest:
    def __init__(self, k, nums):
        self.k = k
        self.heap = []
        for x in nums:
            self.add(x)

    def add(self, val):
        heapq.heappush(self.heap, val)
        if len(self.heap) > self.k:
            heapq.heappop(self.heap)       # discard the value no longer in the top k
        return self.heap[0]
```

**java**

```java
import java.util.*;

public class KthLargest {
    int k;
    PriorityQueue<Integer> heap = new PriorityQueue<>();

    KthLargest(int k, int[] initial) {
        this.k = k;
        for (int x : initial) add(x);
    }

    int add(int val) {
        heap.offer(val);
        if (heap.size() > k) heap.poll();   // discard the value no longer in the top k
        return heap.peek();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class KthLargest {
public:
    int k;
    priority_queue<int, vector<int>, greater<int>> heap;

    KthLargest(int k, vector<int>& initial) : k(k) {
        for (int x : initial) add(x);
    }

    int add(int val) {
        heap.push(val);
        if ((int)heap.size() > k) heap.pop();   // discard the value no longer in the top k
        return heap.top();
    }
};
```

### Why This Works

A min-heap capped at size k always holds exactly the k largest values seen so far, once any value falls out of that top-k group, it can never re-enter just by more values being added, so discarding it permanently is always safe. Its smallest element, sitting at the top of a min-heap, is therefore always precisely the kth largest value overall.

> **Time and Space Complexity**
> 
> **Time:** O(log k) per add, a single heap push and possibly one pop.  
> **Space:** O(k), the heap never holds more than k elements.

---

## 10. Complexity Comparison

| Solution | Time per add | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (append and re-sort everything) | O(n log n) | O(n) | Correct, but grows slower and slower as the stream lengthens. |
| Optimized (size-k min-heap) | O(log k) | O(k) | The expected answer, cost depends only on k, not on the stream's total length. |

---

## 11. Key Takeaways

The key insight is realizing that only the k largest values ever matter, and specifically only the smallest among them, which a size-capped min-heap tracks directly at its top, with no need to remember or re-sort the full history of the stream.

### Common Mistakes

- Using a max-heap of the entire stream instead of a min-heap capped at size k, which would not efficiently expose the kth largest value.
- Forgetting to pop when the heap exceeds size k, letting it grow unbounded and defeating the whole optimization.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals the total count of initial elements | The heap starts already at capacity k. |
| Repeated duplicate values added | Handled naturally, the heap treats duplicates as ordinary values. |

### Interview Tips

Stating clearly why a value that falls out of the top k can never re-enter it (since the stream is append-only) is the key justification for why permanently discarding it from a size-capped heap is always safe.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid resorting on every insert"**, think: only k values ever matter, keep just those in a min-heap and read its top.

### Interview Follow-up Questions

- How would you support a "remove" operation on this stream as well as add?
- How does this same size-capped min-heap idea extend to "kth smallest" instead of "kth largest"?

### Pattern Connections

- Top K Frequent Elements and other "maintain the top k" problems, all built on a size-capped heap.
- Sliding Window Median, which similarly maintains only the relevant boundary values instead of a fully sorted structure.

> **Complexity Summary**
> 
> The brute force runs in O(n log n) time per add and O(n) space. The optimized size-k min-heap runs in O(log k) time per add and O(k) space.

---

## 12. Final Summary

- **Pattern:** a min-heap capped at size k, tracking only the top k values of a stream.
- **Core Idea:** the kth largest value overall is always the smallest value among the top k, exactly the top of a size-capped min-heap.
- **Time:** O(n log n) per add for the brute force, O(log k) per add for the optimized heap.
- **Space:** O(n) for the brute force, O(k) for the optimized heap.
- **Most Important Observation:** a value that falls out of the top k can never become relevant again in an append-only stream, so it can be permanently discarded.
- **Interview Difficulty:** a standard heap application, quick to implement once the size-capping idea is recognized.
- **One line memory trick:** keep only the top k in a min-heap; its top is always the answer.

---

# Practice in the code editor

## Problem

Design a class to find the kth largest element in a stream of integers. Note that it is the kth largest element in sorted order, not the kth distinct element, so equal values are counted separately.

Implement the KthLargest class:
- KthLargest(int k, int[] nums) Initializes the object with the integer k and the stream of integers nums.
- int add(int val) Appends the integer val to the stream and returns the element representing the kth largest element in the stream.

The initial nums may contain fewer than k elements (at least k - 1), but it is guaranteed that there are at least k elements in the stream whenever add returns its answer.

Input format: The first line contains two integers n and k, where n is the number of initial elements in nums. The second line contains the n integers of nums separated by spaces. The third line contains q, the number of add calls. Each of the next q lines contains one integer val, the argument of one add call, in the order the calls are made.

Output format: Print q lines. Line i is the value returned by the ith add call, that is, the kth largest element of the stream right after that val has been added.

## Examples

**Example 1**

```
Input:  k = 3, nums = [4,5,8,2], add(3), add(5), add(10), add(9), add(4)
Output: [4,5,5,8,8]
```

add(3): the stream is [2,3,4,5,8] and the 3rd largest is 4. add(5): [2,3,4,5,5,8] gives 5. add(10): [2,3,4,5,5,8,10] gives 5. add(9): [2,3,4,5,5,8,9,10] gives 8. add(4): [2,3,4,4,5,5,8,9,10] gives 8.
**Example 2**

```
Input:  k = 3, nums = [4,5,8,2], add(3)
Output: [4]
```

After adding 3 the stream is [2,3,4,5,8]. In sorted order from largest it is 8, 5, 4, so the 3rd largest is 4.

## Constraints

- `0 <= nums.length <= 10^4`
- `1 <= k <= nums.length + 1`
- `-10^4 <= nums[i] <= 10^4`
- `-10^4 <= val <= 10^4`
- `At most 10^4 calls will be made to add`
- `It is guaranteed that there will be at least k elements in the stream when you search for the kth element`

## Hints

<details><summary>Hint 1</summary>

Maintain a min-heap that never holds more than k elements.

</details>

<details><summary>Hint 2</summary>

On each add, push the new value in; if the heap now exceeds size k, pop the smallest element.

</details>

<details><summary>Hint 3</summary>

The heap's top, after this adjustment, is always the current kth largest value.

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
    int q;
    cin >> q;

    // Write your solution here.
    // Maintain a size-k min-heap seeded with nums, then for each of the
    // q add(val) calls, print the resulting kth largest value.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();
        int q = sc.nextInt();

        // Write your solution here.
        // Maintain a size-k min-heap seeded with nums, then for each of the
        // q add(val) calls, print the resulting kth largest value.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))
    q = int(input())

    # Write your solution here.
    # Maintain a size-k min-heap seeded with nums, then for each of the
    # q add(val) calls, print the resulting kth largest value.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, k] = data[idx++].split(/\s+/).map(Number);
const nums = data[idx++].split(/\s+/).map(Number);
const q = parseInt(data[idx++]);

// Write your solution here.
// Maintain a size-k min-heap seeded with nums, then for each of the
// q add(val) calls, print the resulting kth largest value.

```

## Sample test cases

**Test 1**

Input:

```
4 3
4 5 8 2
1
3
```

Expected output:

```
4
```

