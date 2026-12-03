# Last Stone Weight

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: heap · Category: Heaps

> Brute force to optimized: re-sorting the whole array after every smash versus a max-heap giving O(log n) access to the two heaviest stones.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/last-stone-weight  
Code editor: https://algorithmxlr8.io/solve-dsa/last-stone-weight

## 1. Problem Statement

**Problem Summary:** Given an array of stone weights, repeatedly pick the two heaviest stones and smash them together. If they are equal, both are destroyed; otherwise, the lighter is destroyed and the heavier becomes the difference of the two weights. Return the weight of the last remaining stone, or 0 if none remain.

![](../images/last-stone-weight/1785407274289-982527211.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | stones, an array of positive integers |
| Output | The weight of the last remaining stone, or 0 |
| Goal | Repeatedly find the two heaviest stones efficiently |
| Constraints | 1 <= stones.length <= 30; 1 <= stones[i] <= 1000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Repeatedly need "the two largest values" as the array changes | A max-heap, giving O(log n) access to the current largest value |
| Each operation replaces two values with at most one new one | The heap shrinks or stays the same size each round, naturally terminating |

---

## 3. Understand the Problem

Repeatedly take the two heaviest stones, smash them (destroying both if equal, or replacing them with their weight difference otherwise), until at most one stone remains.

> **Analogy: Repeatedly Combining the Two Heaviest Weights on a Scale**
> 
> Picture a set of weights, and repeatedly taking the two heaviest ones off a scale to combine them (with a heavier one absorbing a lighter one, or both canceling out if equal), until only one weight, or none, remains.

---

## 4. Understand with Examples

### Example: stones = [2, 7, 4, 1, 8, 1]

Repeatedly smashing the two heaviest stones eventually leaves a single stone of weight 1.

---

## 5. How Should We Think?

Before re-sorting the whole array after every smash, notice that only the two LARGEST values are ever needed at each step, exactly what a max-heap provides directly.

> 💡 **Building the Intuition**
> 
> Observation 1: Each round only cares about the two heaviest stones currently remaining, not the full sorted order of every stone.  
>   
> Observation 2: A max-heap gives O(log n) access to the current largest value, and O(log n) insertion for the new stone (if any) created by a smash.  
>   
> Observation 3: Repeating this pop-pop-push cycle naturally shrinks the heap by one or two stones each round, terminating once at most one stone remains.  
>   
> Observation 4: This avoids ever re-sorting the entire remaining array after each individual smash.

This leads to maintaining a max-heap of stone weights, repeatedly popping the two largest, and pushing back their difference if it is nonzero.

---

## 6. Brute Force Solution

Sort the array after every smash, take the two largest, and repeat.

### Step by step algorithm

- Sort the stones in descending order.
- Remove the two heaviest, and if they differ, insert their difference back into the array.
- Re-sort and repeat until at most one stone remains.

**python**

```python
def last_stone_weight(stones):
    stones = sorted(stones, reverse=True)
    while len(stones) > 1:
        y, x = stones[0], stones[1]
        stones = stones[2:]
        if y != x:
            stones.append(y - x)
        stones.sort(reverse=True)               # re-sort from scratch every round
    return stones[0] if stones else 0
```

**java**

```java
import java.util.*;

public class Main {
    static int lastStoneWeight(int[] stones) {
        List<Integer> list = new ArrayList<>();
        for (int s : stones) list.add(s);
        Collections.sort(list, Collections.reverseOrder());
        while (list.size() > 1) {
            int y = list.remove(0), x = list.remove(0);
            if (y != x) list.add(y - x);
            Collections.sort(list, Collections.reverseOrder());   // re-sort from scratch every round
        }
        return list.isEmpty() ? 0 : list.get(0);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int lastStoneWeight(vector<int> stones) {
    sort(stones.rbegin(), stones.rend());
    while (stones.size() > 1) {
        int y = stones[0], x = stones[1];
        stones.erase(stones.begin(), stones.begin() + 2);
        if (y != x) stones.push_back(y - x);
        sort(stones.rbegin(), stones.rend());       // re-sort from scratch every round
    }
    return stones.empty() ? 0 : stones[0];
}
```

### Why the code is written this way

- The array is fully re-sorted after every single smash, guaranteeing the next two heaviest are found correctly.
- This repeats the sorting cost every round, even though only two elements typically change.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared log n), up to n rounds, each with an O(n log n) sort.  
> **Space:** O(n).

**Limitation:** re-sorting the entire array every round is unnecessary; only the two largest values change each time, a max-heap tracks exactly that.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why full re-sorting is wasteful: only two elements are removed, and at most one added, each round, the rest of the order is unaffected.  
>   
> What tracks the two largest efficiently: a max-heap, giving O(log n) pop and push operations instead of an O(n log n) full sort.  
>   
> The core idea: build a max-heap once, then repeatedly pop the two largest and push back their difference (if nonzero), each operation O(log n).

Build a max-heap from all the stones. While more than one stone remains, pop the two largest, and if they differ, push their difference back onto the heap. Return the last remaining stone's weight, or 0 if none remain.

---

## 9. Optimized Solution

**python**

```python
import heapq

def last_stone_weight(stones):
    heap = [-s for s in stones]                # negate for a max-heap using heapq's min-heap
    heapq.heapify(heap)
    while len(heap) > 1:
        y = -heapq.heappop(heap)
        x = -heapq.heappop(heap)
        if y != x:
            heapq.heappush(heap, -(y - x))       # O(log n), no full re-sort
    return -heap[0] if heap else 0
```

**java**

```java
import java.util.*;

public class Main {
    static int lastStoneWeight(int[] stones) {
        PriorityQueue<Integer> heap = new PriorityQueue<>(Collections.reverseOrder());
        for (int s : stones) heap.offer(s);
        while (heap.size() > 1) {
            int y = heap.poll(), x = heap.poll();
            if (y != x) heap.offer(y - x);          // O(log n), no full re-sort
        }
        return heap.isEmpty() ? 0 : heap.peek();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int lastStoneWeight(vector<int>& stones) {
    priority_queue<int> heap(stones.begin(), stones.end());
    while (heap.size() > 1) {
        int y = heap.top(); heap.pop();
        int x = heap.top(); heap.pop();
        if (y != x) heap.push(y - x);               // O(log n), no full re-sort
    }
    return heap.empty() ? 0 : heap.top();
}
```

### Why This Works

A max-heap always exposes the current largest value at its top, and supports removing it (and inserting a new value) in O(log n), exactly matching what each smash operation needs, without ever needing to re-sort the entire remaining collection.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), building the heap once and performing O(n) pop/push operations, each O(log n).  
> **Space:** O(n) for the heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (re-sort every round) | O(n squared log n) | O(n) | Correct, but repeats full sorting work unnecessarily. |
| Optimized (max-heap) | O(n log n) | O(n) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

This is a textbook max-heap application: whenever a problem repeatedly needs "the current largest value(s)" from a shrinking or changing collection, a heap avoids the cost of re-sorting from scratch every time.

### Common Mistakes

- Forgetting to push the difference back only when the two stones are unequal.
- Using a min-heap without negation (in languages where only a min-heap is built in), forgetting to flip the comparison.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single stone | Returned directly, no smashing needed. |
| All stones smash down to nothing | Returns 0. |

### Interview Tips

Recognizing "repeatedly need the current largest value(s)" as a direct signal for a heap is the fastest path to the optimal solution here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid re-sorting every round"**, think: a max-heap gives the current largest values in O(log n) without a full sort.

### Interview Follow-up Questions

- How would you track which original stones combined to form the final result?
- How does this compare to Minimum Cost to Connect Sticks, which uses a min-heap instead?

### Pattern Connections

- Minimum Cost to Connect Sticks, the same repeated-extremes pattern using a min-heap instead of a max-heap.
- Any "repeatedly combine or remove extreme values" problem, a natural fit for a heap.

> **Complexity Summary**
> 
> The brute force runs in O(n squared log n) time; the optimized max-heap approach runs in O(n log n) time. Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** a max-heap, repeatedly extracting the two largest values.
- **Core Idea:** maintain stone weights in a max-heap; pop the two largest each round, and push back their difference if nonzero.
- **Time:** O(n squared log n) for the brute force, O(n log n) for the optimized max-heap.
- **Space:** O(n) for both.
- **Most Important Observation:** only the two largest values matter each round, exactly what a max-heap provides without a full re-sort.
- **Interview Difficulty:** a standard, quick heap application.
- **One line memory trick:** max-heap, pop 2, push the difference.

---

# Practice in the code editor

## Problem

You are given an array of integers stones where stones[i] is the weight of the ith stone.

We are playing a game with the stones. On each turn, we choose the heaviest two stones and smash them together. Suppose the heaviest two stones have weights x and y with x <= y. The result of this smash is:
- If x == y, both stones are destroyed, and
- If x != y, the stone of weight x is destroyed, and the stone of weight y has new weight y - x.

At the end of the game, there is at most one stone left. Return the weight of the last remaining stone. If there are no stones left, return 0.

Input format: The first line contains n, the number of stones. The second line contains the n integers of stones separated by spaces.

Output format: Print a single integer, the weight of the last remaining stone, or 0 if no stone is left.

## Examples

**Example 1**

```
Input:  stones = [2,7,4,1,8,1]
Output: 1
```

We combine 7 and 8 to get 1, so the array becomes [2,4,1,1,1]. Then we combine 2 and 4 to get 2, giving [2,1,1,1]. Then we combine 2 and 1 to get 1, giving [1,1,1]. Then we combine 1 and 1 to get 0, giving [1]. That one stone of weight 1 is left.
**Example 2**

```
Input:  stones = [1]
Output: 1
```

There is only one stone, so no smash happens and its weight 1 is the answer.

## Constraints

- `1 <= stones.length <= 30`
- `1 <= stones[i] <= 1000`

## Hints

<details><summary>Hint 1</summary>

Use a max-heap to always access the two heaviest stones in O(log n).

</details>

<details><summary>Hint 2</summary>

Pop the two largest; if they differ, push their difference back onto the heap.

</details>

<details><summary>Hint 3</summary>

Repeat until at most one stone remains.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> stones(n);
    for (int i = 0; i < n; i++) cin >> stones[i];

    // Write your solution here.
    // Print the weight of the last remaining stone, or 0.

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
        int[] stones = new int[n];
        for (int i = 0; i < n; i++) stones[i] = sc.nextInt();

        // Write your solution here.
        // Print the weight of the last remaining stone, or 0.
    }
}

```

**python**

```python
def main():
    n = int(input())
    stones = list(map(int, input().split()))

    # Write your solution here.
    # Print the weight of the last remaining stone, or 0.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const stones = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the weight of the last remaining stone, or 0.

```

## Sample test cases

**Test 1**

Input:

```
6
2 7 4 1 8 1
```

Expected output:

```
1
```

