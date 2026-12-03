# K Closest Points to Origin

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: heap, sorting · Category: Heaps

> Brute force to optimized: fully sorting every point by distance versus a max-heap capped at size k, keeping only the current closest candidates.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/k-closest-points-to-origin  
Code editor: https://algorithmxlr8.io/solve-dsa/k-closest-points-to-origin

## 1. Problem Statement

**Problem Summary:** Given an array of points on the X-Y plane and an integer k, return the k points closest to the origin (0, 0), in any order.

![](../images/k-closest-points-to-origin/1785407561863-835930748.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | points, k |
| Output | The k points closest to the origin |
| Goal | Find the k closest without fully sorting every point by distance |
| Constraints | 1 <= k <= points.length <= 10000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only the k SMALLEST distances are needed, not a full sorted order | A max-heap of size k, keeping only the current best k candidates |
| Comparing squared distances avoids unnecessary square root computations | Compare x squared plus y squared directly, since it preserves the same ordering as true distance |

---

## 3. Understand the Problem

Among all the given points, find the k whose distance to the origin is smallest, returning them in any order.

> **Analogy: Finding the k Nearest Shops to Home on a Map**
> 
> Picture a map with many shop locations, and needing to find just the k closest ones to home, without needing to know the exact distance-sorted order of every single shop on the map.

![](../images/k-closest-points-to-origin/1785407563603-932195485.png)

*A max-heap capped at size k always holds the current k closest points*

---

## 4. Understand with Examples

### Example: points = [[1,3],[-2,2]], k = 1

(-2,2) is closer to the origin than (1,3), so the closest 1 point is [[-2,2]].

### Example: points = [[3,3],[5,-1],[-2,4]], k = 2

The 2 closest points are [[3,3],[-2,4]] (order may vary).

---

## 5. How Should We Think?

Before fully sorting every point by its distance, notice that only the k smallest distances are ever needed, exactly what a size-capped max-heap tracks directly.

> 💡 **Building the Intuition**
> 
> Observation 1: The squared distance, x squared plus y squared, preserves the same relative ordering as true distance, avoiding unnecessary square root computations.  
>   
> Observation 2: A max-heap capped at size k, ordered by distance, always holds the current k CLOSEST points, with the FARTHEST of those k sitting at the top.  
>   
> Observation 3: For each new point, if the heap has fewer than k points, add it directly; otherwise, compare it to the current worst of the top k (the heap's top) and swap it in only if it is closer.  
>   
> Observation 4: After processing every point, the heap holds exactly the k closest points.

This leads to maintaining a max-heap of size k (ordered by distance), pushing each point in and popping the farthest whenever the heap exceeds size k.

---

## 6. Brute Force Solution

Sort every point by its distance to the origin, and take the first k.

### Step by step algorithm

- Compute the squared distance to the origin for every point.
- Sort all points by this distance.
- Return the first k points from the sorted list.

![](../images/k-closest-points-to-origin/1785407565104-736762706.png)

*Brute force flow: sort every point by distance, take the first k*

**python**

```python
def k_closest(points, k):
    sorted_points = sorted(points, key=lambda pt: pt[0] ** 2 + pt[1] ** 2)   # sort ALL points
    return sorted_points[:k]
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] kClosest(int[][] points, int k) {
        int[][] sorted = points.clone();
        Arrays.sort(sorted, (a, b) -> (a[0]*a[0] + a[1]*a[1]) - (b[0]*b[0] + b[1]*b[1]));  // sort ALL points
        return Arrays.copyOfRange(sorted, 0, k);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> kClosest(vector<vector<int>>& points, int k) {
    vector<vector<int>> sorted = points;
    sort(sorted.begin(), sorted.end(), [](auto& a, auto& b) {
        return a[0]*a[0] + a[1]*a[1] < b[0]*b[0] + b[1]*b[1];      // sort ALL points
    });
    return vector<vector<int>>(sorted.begin(), sorted.begin() + k);
}
```

### Why the code is written this way

- Every point is fully sorted by distance, even though only the k smallest distances are ever needed.
- The first k entries of the sorted list are simply sliced off at the end.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n), sorting every point.  
> **Space:** O(n) for the sorted copy.

**Limitation:** fully sorting every point is unnecessary work when only the k closest are ever needed, a size-capped heap avoids sorting anything beyond those k.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why full sorting is unnecessary: only the k smallest distances matter, not the exact order of every point beyond them.  
>   
> What tracks the current best k efficiently: a max-heap capped at size k, ordered by distance, whose top is always the farthest among the current best k.  
>   
> How new points are processed: push each point in; if the heap exceeds size k, pop the farthest, since it is no longer among the k closest.  
>   
> The core idea: maintain a size-k max-heap by distance; after processing every point, the heap holds exactly the k closest.

Maintain a max-heap ordered by squared distance, capped at size k. For each point, push it onto the heap; if the heap now holds more than k points, pop the one with the largest distance. After processing every point, the heap contains exactly the k closest points.

---

## 9. Optimized Solution

![](../images/k-closest-points-to-origin/1785407566459-345722561.png)

*Optimized flow: size-k max-heap by distance, pop the farthest when it overflows*

**python**

```python
import heapq

def k_closest(points, k):
    heap = []                                # max-heap via negated distance
    for x, y in points:
        dist = x * x + y * y
        heapq.heappush(heap, (-dist, x, y))
        if len(heap) > k:
            heapq.heappop(heap)               # remove the farthest, no longer in the top k
    return [[x, y] for _, x, y in heap]
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] kClosest(int[][] points, int k) {
        PriorityQueue<int[]> heap = new PriorityQueue<>(
            (a, b) -> (b[0]*b[0] + b[1]*b[1]) - (a[0]*a[0] + a[1]*a[1])   // max-heap by distance
        );
        for (int[] pt : points) {
            heap.offer(pt);
            if (heap.size() > k) heap.poll();      // remove the farthest, no longer in the top k
        }
        return heap.toArray(new int[0][]);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> kClosest(vector<vector<int>>& points, int k) {
    auto cmp = [](vector<int>& a, vector<int>& b) {
        return a[0]*a[0] + a[1]*a[1] < b[0]*b[0] + b[1]*b[1];      // max-heap by distance
    };
    priority_queue<vector<int>, vector<vector<int>>, decltype(cmp)> heap(cmp);
    for (auto& pt : points) {
        heap.push(pt);
        if (heap.size() > (size_t)k) heap.pop();         // remove the farthest, no longer in the top k
    }
    vector<vector<int>> result;
    while (!heap.empty()) { result.push_back(heap.top()); heap.pop(); }
    return result;
}
```

### Why This Works

A max-heap capped at size k always holds the current k smallest-distance points seen so far, since any point that would make the heap exceed size k is only removed if it is the FARTHEST among the current top k plus the new point, guaranteeing every point that stays is genuinely among the k closest seen at that point. After every point has been processed, exactly the k closest overall remain.

> **Time and Space Complexity**
> 
> **Time:** O(n log k), each of n points triggering at most one O(log k) heap operation.  
> **Space:** O(k) for the heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (sort all points) | O(n log n) | O(n) | Correct, but sorts more than necessary when k is much smaller than n. |
| Optimized (size-k max-heap) | O(n log k) | O(k) | The expected answer, especially efficient when k is small relative to n. |

---

## 11. Key Takeaways

K Closest Points to Origin is a direct application of the size-capped heap pattern: whenever only the top (or bottom) k elements of a collection are needed, a heap of size k avoids the cost of fully sorting everything.

### Common Mistakes

- Computing the true Euclidean distance (with a square root) instead of comparing squared distances directly, unnecessary extra computation.
- Using a min-heap of unbounded size instead of a max-heap capped at size k.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals points.length | Every point is returned, sorted or not. |
| Multiple points at the same distance | Any valid selection of k points at the boundary distance is acceptable. |

### Interview Tips

Mentioning that squared distance avoids unnecessary square root computations, and that a size-capped heap is the natural fit for "top k" problems, shows attention to both correctness and efficiency.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid sorting everything"**, think: a max-heap capped at size k keeps only the current best k candidates.

### Interview Follow-up Questions

- How would you solve this with a quickselect-style partition instead of a heap, and how do the complexities compare?
- How would this change if points streamed in continuously, one at a time, needing the current k closest at every moment?

### Pattern Connections

- Kth Largest Element in a Stream and Minimum Cost to Hire K Workers, both using the same size-capped heap pattern.
- Quickselect, an alternative average-O(n) approach for "top k" problems.

> **Complexity Summary**
> 
> The brute force runs in O(n log n) time and O(n) space. The optimized size-k max-heap runs in O(n log k) time and O(k) space.

---

## 12. Final Summary

- **Pattern:** a max-heap capped at size k, keeping only the current best k candidates.
- **Core Idea:** push each point's squared distance onto a size-k max-heap, popping the farthest whenever it overflows; the heap ends up holding exactly the k closest points.
- **Time:** O(n log n) for the brute force, O(n log k) for the optimized approach.
- **Space:** O(n) for the brute force, O(k) for the optimized approach.
- **Most Important Observation:** only the k smallest distances are ever needed, making a full sort unnecessary.
- **Interview Difficulty:** a standard, well-known heap application.
- **One line memory trick:** size-k max-heap by distance; pop the farthest on overflow.

---

# Practice in the code editor

## Problem

Given an array of points where points[i] = [x_i, y_i] represents a point on the X-Y plane and an integer k, return the k closest points to the origin (0, 0).

The distance between two points on the X-Y plane is the Euclidean distance (i.e., sqrt((x1 - x2)^2 + (y1 - y2)^2)).

You may return the answer in any order. The answer is guaranteed to be unique (except for the order that it is in).

Since only the order of distances matters, you can compare the squared distances x^2 + y^2 and avoid square roots.

Input format: the first line contains two integers n and k, where n is the number of points. Each of the next n lines contains two integers x and y.

Output format: print the k closest points, one per line, each as x and y separated by a space.

## Examples

**Example 1**

```
Input:  points = [[1,3],[-2,2]], k = 1
Output: [[-2,2]]
```

The distance between (1, 3) and the origin is sqrt(10).
The distance between (-2, 2) and the origin is sqrt(8).
Since sqrt(8) < sqrt(10), (-2, 2) is closer to the origin.
We only want the closest k = 1 points from the origin, so the answer is just [[-2,2]].

## Constraints

- `1 <= k <= points.length <= 10^4`
- `-10^4 <= x_i, y_i <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Compare squared distances (x squared plus y squared) to avoid unnecessary square roots.

</details>

<details><summary>Hint 2</summary>

Maintain a max-heap capped at size k, ordered by distance.

</details>

<details><summary>Hint 3</summary>

Pop the farthest point whenever the heap exceeds size k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<pair<int,int>> points(n);
    for (auto& pt : points) cin >> pt.first >> pt.second;

    // Write your solution here.
    // Print the k closest points to the origin, one per line as "x y".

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
        int[][] points = new int[n][2];
        for (int i = 0; i < n; i++) { points[i][0] = sc.nextInt(); points[i][1] = sc.nextInt(); }

        // Write your solution here.
        // Print the k closest points to the origin, one per line as "x y".
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    points = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the k closest points to the origin, one per line as "x y".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const points = [];
for (let i = 1; i <= n; i++) points.push(data[i].split(/\s+/).map(Number));

// Write your solution here.
// Print the k closest points to the origin, one per line as "x y".

```

## Sample test cases

**Test 1**

Input:

```
2 1
1 3
-2 2
```

Expected output:

```
-2 2
```

