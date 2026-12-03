# Minimum Cost to Connect Sticks

Difficulty: **Beginner** · Level 4 · 9 min read · Tags: heap, greedy · Category: Heaps

> Brute force to optimized: re-sorting after every join versus a min-heap giving O(log n) access to the two shortest sticks, Huffman-style.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-cost-to-connect-sticks  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-cost-to-connect-sticks

## 1. Problem Statement

**Problem Summary:** Given the lengths of sticks, connect all of them into one stick. The cost of connecting two sticks is the sum of their lengths. Return the minimum total cost to connect all the sticks into one.

![](../images/minimum-cost-to-connect-sticks/1785407352959-582687920.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | sticks, an array of positive integer lengths |
| Output | The minimum total cost to connect all sticks into one |
| Goal | Choose the joining order that minimizes total cost |
| Constraints | 1 <= sticks.length <= 10000; 1 <= sticks[i] <= 10000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every join's cost gets ADDED to every later join it participates in | Join the smallest sticks first, so their cost is "carried forward" the fewest times |
| Repeatedly need "the two smallest values" as the collection changes | A min-heap, giving O(log n) access to the current smallest values |

---

## 3. Understand the Problem

Repeatedly join any two sticks into one (paying a cost equal to their combined length), until only one stick remains, choosing the joining order that minimizes the total cost paid across all joins.

> **Analogy: Merging Files With a Cost Proportional to Their Combined Size**
> 
> Picture repeatedly merging pairs of files into one, where merging costs exactly the combined size of the two files being merged, and needing to choose a merge order that minimizes total cost, exactly like Huffman-style optimal merging.

![](../images/minimum-cost-to-connect-sticks/1785407354696-847139088.png)

*Always joining the two shortest sticks first minimizes their length being re-counted later*

---

## 4. Understand with Examples

### Example: sticks = [2, 4, 3]

Joining 2 and 3 first (cost 5), then joining that with 4 (cost 9), gives a total cost of 14.

### Example: sticks = [1, 8, 3, 5]

The optimal joining order gives a total cost of 30.

---

## 5. How Should We Think?

Before trying every possible joining order, notice that a stick's length gets added to the total cost once for every join it participates in afterward, so joining SHORT sticks first minimizes how many times their length gets "carried forward."

> 💡 **Building the Intuition**
> 
> Observation 1: Every join adds the combined length of the two sticks being joined to the total cost, and that combined stick may itself be joined again later, adding its length again.  
>   
> Observation 2: To minimize the total, the sticks contributing to the MOST joins (deepest in the "merge tree") should be as SHORT as possible, exactly the same reasoning behind Huffman coding's optimal merge strategy.  
>   
> Observation 3: Always joining the two currently shortest sticks greedily achieves this, since it keeps larger sticks out of early, frequently-recounted joins.  
>   
> Observation 4: A min-heap gives O(log n) access to the two currently shortest sticks at every step, without needing to re-sort the whole collection each time.

This leads to a greedy strategy, always joining the two currently shortest sticks, implemented efficiently with a min-heap.

---

## 6. Brute Force Solution

Sort the remaining sticks after every join, take the two shortest, join them, and repeat.

### Step by step algorithm

- Sort the sticks in ascending order.
- Remove the two shortest, add their sum to the total cost, and insert the combined length back.
- Re-sort and repeat until one stick remains.

**python**

```python
def connect_sticks(sticks):
    sticks = sorted(sticks)
    cost = 0
    while len(sticks) > 1:
        a, b = sticks[0], sticks[1]
        sticks = sticks[2:]
        combined = a + b
        cost += combined
        sticks.append(combined)
        sticks.sort()                          # re-sort from scratch every round
    return cost
```

**java**

```java
import java.util.*;

public class Main {
    static int connectSticks(int[] sticks) {
        List<Integer> list = new ArrayList<>();
        for (int s : sticks) list.add(s);
        Collections.sort(list);
        int cost = 0;
        while (list.size() > 1) {
            int a = list.remove(0), b = list.remove(0);
            int combined = a + b;
            cost += combined;
            list.add(combined);
            Collections.sort(list);              // re-sort from scratch every round
        }
        return cost;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int connectSticks(vector<int> sticks) {
    sort(sticks.begin(), sticks.end());
    int cost = 0;
    while (sticks.size() > 1) {
        int a = sticks[0], b = sticks[1];
        sticks.erase(sticks.begin(), sticks.begin() + 2);
        int combined = a + b;
        cost += combined;
        sticks.push_back(combined);
        sort(sticks.begin(), sticks.end());        // re-sort from scratch every round
    }
    return cost;
}
```

### Why the code is written this way

- The array is fully re-sorted after every join to correctly find the next two shortest sticks.
- This repeats the full sorting cost every round, even though only one new value is added each time.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared log n), up to n rounds, each with an O(n log n) sort.  
> **Space:** O(n).

**Limitation:** only one new combined stick is added each round, but the brute force re-sorts everything, when a min-heap would maintain order incrementally.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why full re-sorting is wasteful: only two sticks are removed and one added each round; the rest of the order is unaffected.  
>   
> What tracks the two smallest efficiently: a min-heap, giving O(log n) pop and push instead of an O(n log n) full sort.  
>   
> The core idea: build a min-heap once, then repeatedly pop the two smallest, add their sum to the cost, and push the sum back, each step O(log n).

Build a min-heap from all stick lengths. While more than one stick remains, pop the two smallest, add their sum to the running cost, and push that sum back onto the heap. Return the total cost once only one stick remains.

---

## 9. Optimized Solution

### Dry run for sticks = [2, 4, 3]

| Step | Pop 2 smallest | Cost added | Heap after push |
|---|---|---|---|
| 1 | 2, 3 | 5 | {4, 5} |
| 2 | 4, 5 | 9 | {9} |
| Total | - | 5 + 9 = 14 | - |

![](../images/minimum-cost-to-connect-sticks/1785407358169-814730819.png)

*Optimized flow: min-heap, pop the 2 smallest, push their sum back*

**python**

```python
import heapq

def connect_sticks(sticks):
    heap = list(sticks)
    heapq.heapify(heap)
    cost = 0
    while len(heap) > 1:
        a = heapq.heappop(heap)
        b = heapq.heappop(heap)
        combined = a + b
        cost += combined
        heapq.heappush(heap, combined)      # O(log n), no full re-sort
    return cost
```

**java**

```java
import java.util.*;

public class Main {
    static int connectSticks(int[] sticks) {
        PriorityQueue<Integer> heap = new PriorityQueue<>();
        for (int s : sticks) heap.offer(s);
        int cost = 0;
        while (heap.size() > 1) {
            int a = heap.poll(), b = heap.poll();
            int combined = a + b;
            cost += combined;
            heap.offer(combined);                 // O(log n), no full re-sort
        }
        return cost;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int connectSticks(vector<int>& sticks) {
    priority_queue<int, vector<int>, greater<int>> heap(sticks.begin(), sticks.end());
    int cost = 0;
    while (heap.size() > 1) {
        int a = heap.top(); heap.pop();
        int b = heap.top(); heap.pop();
        int combined = a + b;
        cost += combined;
        heap.push(combined);                    // O(log n), no full re-sort
    }
    return cost;
}
```

### Why This Works

Always joining the two currently shortest sticks is the same greedy strategy that Huffman coding uses to minimize total weighted merge cost: it keeps the shortest sticks participating in the fewest "carried forward" additions, and the longest sticks joined last, contributing their length only once. A min-heap provides the current two smallest values in O(log n) at every step, without ever needing a full re-sort.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), building the heap once and performing O(n) pop/push operations, each O(log n).  
> **Space:** O(n) for the heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (re-sort every round) | O(n squared log n) | O(n) | Correct, but repeats full sorting work unnecessarily. |
| Optimized (min-heap) | O(n log n) | O(n) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

Minimum Cost to Connect Sticks is a direct application of the Huffman-coding-style greedy: always combine the two smallest values first, implemented efficiently with a min-heap instead of repeated full sorts.

### Common Mistakes

- Joining sticks in the wrong order (e.g. largest first), which increases the total cost since large values get "carried forward" more.
- Using a max-heap instead of a min-heap by mistake.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single stick | No joins needed, cost is 0. |
| All sticks the same length | Any join order gives the same optimal total, since symmetry removes any advantage. |

### Interview Tips

Explicitly connecting this to Huffman coding's greedy merge strategy, "always combine the two smallest first," demonstrates recognition of a well-known optimal-merge pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how do you decide the join order"**, think: always join the two currently smallest sticks, the same greedy as Huffman coding.

### Interview Follow-up Questions

- How does this problem relate directly to building an optimal Huffman code?
- How would you reconstruct the actual sequence of joins, not just the total cost?

### Pattern Connections

- Last Stone Weight, the same repeated-extremes pattern using a max-heap instead of a min-heap.
- Huffman coding, the direct parent pattern behind this greedy strategy.

> **Complexity Summary**
> 
> The brute force runs in O(n squared log n) time; the optimized min-heap approach runs in O(n log n) time. Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** a min-heap, always combining the two smallest values, the same greedy behind Huffman coding.
- **Core Idea:** maintain stick lengths in a min-heap; pop the two smallest each round, add their sum to the cost, and push the sum back.
- **Time:** O(n squared log n) for the brute force, O(n log n) for the optimized min-heap.
- **Space:** O(n) for both.
- **Most Important Observation:** joining the shortest sticks first minimizes how many times their length gets re-added in later joins.
- **Interview Difficulty:** a standard heap application, quick once the Huffman-style greedy is recognized.
- **One line memory trick:** min-heap, always join the 2 smallest, Huffman-style.

---

# Practice in the code editor

## Problem

You have some number of sticks with positive integer lengths. These lengths are given as an array sticks, where sticks[i] is the length of the ith stick.

You can connect any two sticks of lengths x and y into one stick by paying a cost of x + y. You must connect all the sticks until there is only one stick remaining.

Return the minimum cost of connecting all the given sticks into one stick in this way.

A stick created by a connection can be used again in later connections, and its full length counts toward their cost. If there is only one stick, no connection is needed and the cost is 0.

Input format: the first line contains an integer n, the number of sticks. The second line contains the n stick lengths separated by spaces.

Output format: print a single integer, the minimum total cost.

## Examples

**Example 1**

```
Input:  sticks = [2,4,3]
Output: 14
```

You start with sticks = [2,4,3].
1. Combine sticks 2 and 3 for a cost of 2 + 3 = 5. Now you have sticks = [5,4].
2. Combine sticks 5 and 4 for a cost of 5 + 4 = 9. Now you have sticks = [9].
There is only one stick left, so you are done. The total cost is 5 + 9 = 14.
**Example 2**

```
Input:  sticks = [1,8,3,5]
Output: 30
```

You start with sticks = [1,8,3,5].
1. Combine sticks 1 and 3 for a cost of 1 + 3 = 4. Now you have sticks = [4,8,5].
2. Combine sticks 4 and 5 for a cost of 4 + 5 = 9. Now you have sticks = [9,8].
3. Combine sticks 9 and 8 for a cost of 9 + 8 = 17. Now you have sticks = [17].
There is only one stick left, so you are done. The total cost is 4 + 9 + 17 = 30.
**Example 3**

```
Input:  sticks = [5]
Output: 0
```

There is only one stick, so you do not need to do anything. The total cost is 0.

## Constraints

- `1 <= sticks.length <= 10^4`
- `1 <= sticks[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Always join the two currently SHORTEST sticks (Huffman-style greedy).

</details>

<details><summary>Hint 2</summary>

Use a min-heap for O(log n) access to the two smallest sticks.

</details>

<details><summary>Hint 3</summary>

Repeat until only one stick remains, accumulating the join costs.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> sticks(n);
    for (int i = 0; i < n; i++) cin >> sticks[i];

    // Write your solution here.
    // Print the minimum total cost to connect all sticks into one.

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
        int[] sticks = new int[n];
        for (int i = 0; i < n; i++) sticks[i] = sc.nextInt();

        // Write your solution here.
        // Print the minimum total cost to connect all sticks into one.
    }
}

```

**python**

```python
def main():
    n = int(input())
    sticks = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum total cost to connect all sticks into one.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const sticks = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimum total cost to connect all sticks into one.

```

## Sample test cases

**Test 1**

Input:

```
3
2 4 3
```

Expected output:

```
14
```
**Test 2**

Input:

```
4
1 8 3 5
```

Expected output:

```
30
```

