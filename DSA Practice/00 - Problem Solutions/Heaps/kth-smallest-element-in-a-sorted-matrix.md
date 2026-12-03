# Kth Smallest Element in a Sorted Matrix

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: heap, matrix, binary search · Category: Heaps

> Brute force to optimized: flattening and sorting the whole matrix versus a min heap that merges the sorted rows and stops after k elements.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/kth-smallest-element-in-a-sorted-matrix  
Code editor: https://algorithmxlr8.io/solve-dsa/kth-smallest-element-in-a-sorted-matrix

## 1. Problem Statement

**Problem Summary:** Every row and every column of an n x n matrix is sorted. Return the value that would sit at position k (1 based) if all n^2 values were sorted, counting duplicates.

| Aspect | Detail |
|---|---|
| Input | An n x n matrix with sorted rows and columns (n up to 300) and k with 1 <= k <= n^2 |
| Output | The kth smallest value |
| Key Insight | The rows are n sorted lists; a min heap merges them and the kth pop is the answer |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "kth smallest" | A heap or a counting binary search |
| Rows are sorted | Merge k sorted lists with a min heap |
| "Memory better than O(n^2)" | Do not copy the whole matrix |

---

## 3. Understand the Problem

If we wrote all n^2 numbers in one sorted list, the answer is the number at index k - 1. Duplicates count separately, so in [1,5,9,10,11,12,13,13,15] the 7th and the 8th smallest are both 13. We are not allowed to build that whole list, because that uses O(n^2) memory. But each row is already sorted, so the sorted list is just the merge of n sorted rows, and we only need its first k elements.

> **Analogy: Several Sorted Ticket Queues**
> 
> Picture n ticket counters, each with a queue already sorted by ticket number. To call tickets in global order, you only look at the front person of each queue, call the smallest one, and let that queue move forward. The kth person you call holds the kth smallest ticket, and you never needed to line everyone up in one big queue.

---

## 4. Understand with Examples

### Example: matrix = [[1,5,9],[10,11,13],[12,13,15]], k = 8

Merging the rows gives 1, 5, 9, 10, 11, 12, 13, 13, 15. The 8th value is 13.

### Example: matrix = [[-5]], k = 1

Only one value exists, so the answer is -5.

### Example: matrix = [[1,2],[1,3]], k = 2

The sorted values are 1, 1, 2, 3. The 2nd smallest is 1, because duplicates are counted.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The smallest element is always matrix[0][0], and the largest is matrix[n - 1][n - 1].  
>   
> Observation 2: Each row is sorted, so the next candidate from a row is always the element right after the last one taken from it.  
>   
> Observation 3: At any moment the next smallest overall value is the smallest among the current front elements of the rows, which is what a min heap returns.  
>   
> Observation 4: Rows below row k - 1 cannot hold anything smaller than the kth smallest that we need, since column 0 alone already gives k values that are not larger, so at most min(n, k) rows have to start in the heap.

This is the merge k sorted lists pattern, stopped early after k steps.

---

## 6. Brute Force Solution

Copy all n^2 values into one array, sort it, and return the element at index k - 1.

**python**

```python
def kth_smallest(matrix, k):
    values = [x for row in matrix for x in row]
    values.sort()
    return values[k - 1]
```

**java**

```java
import java.util.*;

class Solution {
    public int kthSmallest(int[][] matrix, int k) {
        int n = matrix.length;
        int[] values = new int[n * n];
        int idx = 0;
        for (int[] row : matrix) {
            for (int x : row) values[idx++] = x;
        }
        Arrays.sort(values);
        return values[k - 1];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int kthSmallest(vector<vector<int>>& matrix, int k) {
        vector<int> values;
        for (auto& row : matrix) {
            for (int x : row) values.push_back(x);
        }
        sort(values.begin(), values.end());
        return values[k - 1];
    }
};
```

### Why the code is written this way

- Sorting all values gives exactly the order the problem talks about, duplicates included.
- Index k - 1 converts the 1 based k into a 0 based index.
- It ignores the sorted rows and columns completely, which is why it is easy to trust.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2 log n).  
> **Space:** O(n^2), which breaks the memory requirement of the problem.

**Limitation:** it copies and sorts all n^2 values, even when k is small, and it does not use the fact that rows and columns are already sorted. The problem explicitly asks for memory better than O(n^2).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Treat each row as a sorted list and merge them lazily. Push (matrix[r][0], r, 0) for the first min(n, k) rows into a min heap. The heap top is always the smallest value not yet taken. Pop it k - 1 times; each time you pop (value, r, c), push the next element of the same row, (matrix[r][c + 1], r, c + 1), if it exists. After k - 1 pops the heap top is the kth smallest value. The heap never holds more than min(n, k) entries, so memory drops from O(n^2) to O(n). For the O(1) memory follow up, binary search on the value range [matrix[0][0], matrix[n - 1][n - 1]] and count elements <= mid with a staircase walk from the top right corner.

A min heap merges the sorted rows and stops after k elements, using O(min(n, k)) memory.

---

## 9. Optimized Solution

### Dry run for matrix = [[1,5,9],[10,11,13],[12,13,15]], k = 8

| Pop # | Popped (value, row, col) | Pushed | Heap values after |
|---|---|---|---|
| start | - | (1,0,0), (10,1,0), (12,2,0) | 1, 10, 12 |
| 1 | (1,0,0) | (5,0,1) | 5, 10, 12 |
| 2 | (5,0,1) | (9,0,2) | 9, 10, 12 |
| 3 | (9,0,2) | nothing, row 0 ended | 10, 12 |
| 4 | (10,1,0) | (11,1,1) | 11, 12 |
| 5 | (11,1,1) | (13,1,2) | 12, 13 |
| 6 | (12,2,0) | (13,2,1) | 13, 13 |
| 7 | (13,1,2) | nothing, row 1 ended | 13 |
| done | heap top is (13,2,1) | - | answer 13 |

**python**

```python
import heapq

def kth_smallest(matrix, k):
    n = len(matrix)
    heap = [(matrix[r][0], r, 0) for r in range(min(n, k))]
    heapq.heapify(heap)
    for _ in range(k - 1):
        value, r, c = heapq.heappop(heap)
        if c + 1 < n:
            heapq.heappush(heap, (matrix[r][c + 1], r, c + 1))
    return heap[0][0]
```

**java**

```java
import java.util.*;

class Solution {
    public int kthSmallest(int[][] matrix, int k) {
        int n = matrix.length;
        PriorityQueue<int[]> heap = new PriorityQueue<>((a, b) -> Integer.compare(a[0], b[0]));
        for (int r = 0; r < Math.min(n, k); r++) heap.offer(new int[]{matrix[r][0], r, 0});
        for (int i = 0; i < k - 1; i++) {
            int[] top = heap.poll();
            int r = top[1], c = top[2];
            if (c + 1 < n) heap.offer(new int[]{matrix[r][c + 1], r, c + 1});
        }
        return heap.peek()[0];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int kthSmallest(vector<vector<int>>& matrix, int k) {
        int n = matrix.size();
        priority_queue<array<int, 3>, vector<array<int, 3>>, greater<array<int, 3>>> heap;
        for (int r = 0; r < min(n, k); r++) heap.push({matrix[r][0], r, 0});
        for (int i = 0; i < k - 1; i++) {
            auto [value, r, c] = heap.top();
            heap.pop();
            if (c + 1 < n) heap.push({matrix[r][c + 1], r, c + 1});
        }
        return heap.top()[0];
    }
};
```

### Why This Works

The heap always holds the smallest untaken element of every active row. Since each row is sorted, the smallest untaken element overall is one of these fronts, so every pop returns the next value of the global sorted order. After k - 1 pops, the first k - 1 values of that order are gone and the heap top is the kth. Rows that never enter the heap start at matrix[r][0] with r >= k, and column 0 already has k values that are not larger, so skipping those rows cannot change the kth value.

> **Time and Space Complexity**
> 
> **Time:** O(min(n, k) + k log(min(n, k))).  
> **Space:** O(min(n, k)) for the heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Flatten and sort | O(n^2 log n) | O(n^2) | Easy, but breaks the memory rule. |
| Min heap merge of rows | O(k log(min(n, k))) | O(min(n, k)) | Recommended in a heap interview. |
| Binary search on the value with a staircase count | O(n log(max - min)) | O(1) | Best answer for the O(1) memory follow up. |

---

## 11. Key Takeaways

Whenever you have several sorted lists and need the kth smallest or the first k values overall, merge them with a min heap that holds one front element per list. Stopping after k pops keeps both time and memory small.

### Common Mistakes

- Comparing heap entries with a[0] - b[0] in Java; with values near -10^9 and 10^9 the subtraction overflows, so use Integer.compare.
- Popping k times and returning the last pop, then also reading the heap top, which is off by one.
- Counting distinct values only; duplicates must be counted.
- Pushing the next element of the row without checking c + 1 < n.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | The only element is the answer. |
| k = 1 | matrix[0][0]. |
| k = n^2 | matrix[n - 1][n - 1]. |
| All elements equal | That value, whatever k is. |
| Values near -10^9 and 10^9 | No overflow as long as values are compared, not subtracted. |

### Interview Tips

Start by naming the pattern, merge k sorted lists. Write the heap solution, then mention the binary search on the value range with a staircase count as the way to reach O(1) memory. That usually covers both what the interviewer wants and the follow up.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"use constant memory"**, think: binary search on the value. For a candidate mid, start at the top right corner and walk left while values are bigger than mid and down otherwise, counting elements <= mid in O(n). The smallest mid whose count is at least k is the answer.

### Interview Follow-up Questions

- How would you solve it in O(1) extra memory?
- How would you find the kth smallest sum of pairs from two sorted arrays?
- What changes if the matrix is m x n instead of n x n?

### Pattern Connections

- Merge k Sorted Lists (the same heap merge).
- Find K Pairs with Smallest Sums (heap over an implicit sorted matrix).
- Search a 2D Matrix II (the staircase walk used in the counting step).

> **Complexity Summary**
> 
> Sorting everything is O(n^2 log n) time and O(n^2) space; the heap merge is O(k log(min(n, k))) time and O(min(n, k)) space; binary search on the value is O(n log(range)) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** merge sorted rows with a min heap.
- **Steps:** push row fronts, pop k - 1 times, push the next element of the popped row.
- **Answer:** the heap top.
- **Time:** O(k log(min(n, k))); **Space:** O(min(n, k)).

---

# Practice in the code editor

## Problem

Given an n x n matrix where each of the rows and columns is sorted in ascending order, return the kth smallest element in the matrix.

Note that it is the kth smallest element in the sorted order, not the kth distinct element.

You must find a solution with a memory complexity better than O(n^2).

Input format: the first line has the number of rows and the number of columns of matrix (both equal to n). Each of the next n lines has the n values of one row. The last line is k.

Output format: a single integer, the kth smallest element of the matrix.

Follow up: Could you solve the problem with a constant memory (i.e., O(1) memory complexity)? Could you solve the problem in O(n) time complexity? The solution may be too advanced for an interview.

## Examples

**Example 1**

```
Input:  matrix = [[1,5,9],[10,11,13],[12,13,15]], k = 8
Output: 13
```

The elements in the matrix are [1,5,9,10,11,12,13,13,15], and the 8th smallest number is 13.
**Example 2**

```
Input:  matrix = [[-5]], k = 1
Output: -5
```

The matrix has a single element, so the 1st smallest element is -5.

## Constraints

- `n == matrix.length == matrix[i].length`
- `1 <= n <= 300`
- `-10^9 <= matrix[i][j] <= 10^9`
- `All the rows and columns of matrix are guaranteed to be sorted in non-decreasing order.`
- `1 <= k <= n^2`

## Hints

<details><summary>Hint 1</summary>

Each row is a sorted list, so the problem is like merging n sorted lists and stopping at the kth element.

</details>

<details><summary>Hint 2</summary>

Put the first element of each row into a min heap. Pop k - 1 times, and every time you pop an element push the next element of the same row. The heap top is then the answer.

</details>

<details><summary>Hint 3</summary>

For O(1) memory, binary search on the value instead: count the elements <= mid by walking a staircase from the top right corner in O(n).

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
3 3
1 5 9
10 11 13
12 13 15
8
```

Expected output:

```
13
```
**Test 2**

Input:

```
1 1
-5
1
```

Expected output:

```
-5
```

