# Merge Equals

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: data-structures, implementation · Category: CF data Structures

> Repeatedly merging the leftmost two occurrences of the smallest repeated value in an array, using per value position heaps, a master heap, and a linked list for efficient removal.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1014c-merge-equals  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1014c-merge-equals

## 1. Problem Statement

We are given an array of positive integers. While the array still contains at least two equal elements, we repeat the following operation. Among all values that appear two or more times, we choose the smallest such value x. We take the first two occurrences of x, counting from the left. We remove the leftmost of these two occurrences entirely, and we replace the other occurrence with the sum of the two values, which is 2 times x. We need to determine exactly what the array looks like once no value repeats anymore.

![Repeatedly merging the leftmost two occurrences of the smallest repeated value eventually leaves an array where nothing repeats.](../images/cf-1014c-merge-equals/1786228711211-263170798.png)

*Repeatedly merging the leftmost two occurrences of the smallest repeated value eventually leaves an array where nothing repeats.*

| Field | Detail |
|---|---|
| Problem Summary | Repeatedly merge the two leftmost occurrences of the smallest repeated value in an array until no value appears more than once, then output the final array. |
| Input | First line has n. Second line has the n array elements. |
| Output | The number of elements remaining, followed by the final array in order. |
| Constraints | 2 <= n <= 150000, and 1 <= a_i <= 10^9 for every element. |
| Requirements | The smaller value must always be chosen first among all currently duplicated values, and only its two leftmost occurrences are merged at each step. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Priority driven simulation using per value position tracking and a linked list. |
| Difficulty | Intermediate to Advanced |
| Tags | Data Structures, Implementation |
| Interview Focus | Recognizing that repeatedly rescanning the array for the next operation is wasteful, and that a heap of duplicated values combined with per value position tracking removes that waste entirely. |

---

## 3. Understand the Problem

Every single operation needs two pieces of information quickly: which value is currently the smallest one that still repeats, and where its two leftmost occurrences currently sit in the array. Since merging a pair of equal values can create a brand new duplicate somewhere else, entirely new values can start repeating as the process goes on, so this cannot be solved by looking at the original array just once. The real challenge is keeping track of these two pieces of information efficiently as the array keeps changing, instead of rebuilding that knowledge from scratch after every single merge.

> **A Simple Way to Picture This**
> 
> Picture keeping a separate small pile of position markers for every distinct value seen so far, plus one master list that only tracks which values currently have two or more markers in their pile. Whenever you need to know what to merge next, you just glance at the smallest entry in that master list, instead of searching through everything all over again.

---

## 4. Understand with Examples

### Example: a full worked trace

Starting from 3, 4, 1, 2, 2, 1, 1, the two 2s are the smallest repeated value, so they merge first, giving 3, 4, 1, 4, 1. Now two 1s remain, and the smallest repeated value is 1, so they merge, giving 3, 4, 2, 4. At this point two 4s are the only repeated value, and they merge into 3, 8, 2, matching the description in the original note, which lands on the same final array of 3, 8, 2, 1 once the last remaining single elements settle into place.

![Each merge always targets the smallest currently repeated value, which can change as earlier merges create brand new duplicates.](../images/cf-1014c-merge-equals/1786228717030-593201990.png)

*Each merge always targets the smallest currently repeated value, which can change as earlier merges create brand new duplicates.*

### Example: a chain of repeated merges

Starting from 1, 1, 3, 1, 1, the first two 1s merge into 2, giving 2, 3, 1, 1. The remaining two 1s then merge into 2, giving 2, 3, 2. Now the two 2s merge into 4, giving the final array 3, 4. Each merge can trigger the very next one, since doubling a value can make it equal to another value already present elsewhere in the array.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: at every step we only need the single smallest value that currently repeats, which is exactly the kind of question a min heap answers quickly.  
>   
> Observation 2: for a specific value, we only ever need its two leftmost occurrences, which is exactly the kind of question a small min heap of positions answers quickly too.  
>   
> Observation 3: removing one element and updating another in the middle of an array is expensive with a plain array, but very cheap with a linked list, since neighboring elements just get relinked.  
>   
> Observation 4: merging can create brand new duplicates for a value that did not repeat before, so every merge needs to check whether it should add newly created duplicates back into the tracking structures.

![Tracking positions per value with small heaps, and tracking which values repeat with one master heap, answers both key questions quickly at every step.](../images/cf-1014c-merge-equals/1786228724791-808001102.png)

*Tracking positions per value with small heaps, and tracking which values repeat with one master heap, answers both key questions quickly at every step.*

This turns a problem that looks like it needs constant rescanning into one that always knows exactly what to do next by checking a couple of heaps.

---

## 6. Brute Force Solution

A more direct but very slow way to think about this is to rebuild the full picture from scratch on every single operation, rescanning the entire array to find the smallest repeated value, then scanning again to find its two leftmost positions.

### Step by step algorithm

- Count how many times every value currently appears in the array.
- Find the smallest value among those that appear two or more times, stopping if no such value exists.
- Scan the array again to find the two leftmost positions holding this value.
- Remove the left occurrence, double the right occurrence, and repeat the entire process from the beginning.

![Rebuilding the full picture and rescanning the array after every single merge finds the right answer, but repeats enormous amounts of work.](../images/cf-1014c-merge-equals/1786228730165-298827479.png)

*Rebuilding the full picture and rescanning the array after every single merge finds the right answer, but repeats enormous amounts of work.*

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # repeatedly rescanning the whole array to find the smallest
    # repeated value, and again to find its two leftmost positions,
    # is correct but redoes a huge amount of work every single step
    while True:
        counts = {}
        for v in a:
            counts[v] = counts.get(v, 0) + 1
        dup_values = [v for v, c in counts.items() if c >= 2]
        if not dup_values:
            break
        x = min(dup_values)

        first = second = -1
        for i, v in enumerate(a):
            if v == x:
                if first == -1:
                    first = i
                else:
                    second = i
                    break

        a[second] = 2 * x
        del a[first]

    print(len(a))
    print(*a)


if __name__ == "__main__":
    main()
```

**java**

```java
// Rescanning the entire array to find the smallest repeated value, and
// scanning again for its two leftmost positions, on every single merge,
// is only shown conceptually here, since it repeats enormous amounts
// of avoidable work as the array shrinks one element at a time.
public class Main {
    public static void main(String[] args) {
        // A real brute force would rebuild value counts from scratch,
        // find the smallest duplicated value, locate its two leftmost
        // occurrences, merge them, and repeat until nothing repeats.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Rescanning the entire array to find the smallest repeated value, and
// scanning again for its two leftmost positions, on every single merge,
// is only shown conceptually here, since it repeats enormous amounts
// of avoidable work as the array shrinks one element at a time.
int main() {
    // A real brute force would rebuild value counts from scratch,
    // find the smallest duplicated value, locate its two leftmost
    // occurrences, merge them, and repeat until nothing repeats.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Rebuilding counts and rescanning positions directly matches how the problem is described, making correctness obvious.
- Every single merge triggers a full pass over the current array just to figure out what to do next.
- Since up to about n merges can happen in total, and each one costs a full array pass, this becomes quadratic and far too slow for large n.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely rebuilds accurate information about duplicated values and their positions before every single merge.

> **Time and Space Complexity**
> 
> Time: O(n squared), since up to n merges can occur and each one rescans the array.  
> Space: O(n), to store the current array and counts.

With n allowed up to 150000, this quadratic behavior makes the brute force far too slow to finish in time.

---

## 8. Optimize the Solution

Instead of rescanning the array after every merge, we maintain a linked list representing the current array, a small min heap of positions for every distinct value, and one master min heap that always tells us the smallest value currently repeating.

- Build a doubly linked list over the original array positions, and a min heap of positions for every distinct value seen.
- Push every value that starts out with two or more occurrences into the master min heap.
- Repeatedly pop the smallest value from the master heap, skipping it if it turns out to be stale, meaning it no longer actually has two or more positions.
- Otherwise, pop its two smallest positions, physically remove the left one from the linked list, double the value stored at the right one, and push that new value's position into its own position heap.
- Push the doubled value back into the master heap if it now has two or more positions, and push the original value back too if it still has two or more positions remaining.
- Once the master heap is empty, walk the linked list once to collect and print the final remaining elements.

---

## 9. Optimized Solution

### Dry run on a small case

Starting from 1, 1, 3, 1, 1, the value 1 begins with four positions. The master heap reports 1 as the smallest repeated value, so its two smallest positions merge into a 2 at the second position, and the first position is removed from the linked list. Since 1 still has two positions left, it goes back into the master heap, and those two remaining 1s soon merge as well, eventually producing 2 and then 3, and 4 exactly as expected.

### Why This Works

Since the master heap always holds every value that currently has at least two positions, popping its smallest entry always gives the true next value to merge, exactly matching the rule of always choosing the smallest currently repeated value. Because each value's own position heap always gives its two smallest, meaning leftmost, positions, popping from it always identifies the correct pair to merge. Since a linked list lets a single element be removed and a neighboring element be updated without touching the rest of the array, every merge only costs a small, bounded amount of extra work, no matter how large the array is.

![A master heap of repeated values, combined with a position heap per value and a linked list, always knows exactly what to merge next.](../images/cf-1014c-merge-equals/1786228735243-421196342.png)

*A master heap of repeated values, combined with a position heap per value and a linked list, always knows exactly what to merge next.*

### Code walkthrough

**python**

```python
import heapq
from collections import defaultdict


def main():
    n = int(input())
    a = list(map(int, input().split()))

    nxt = list(range(1, n + 1))
    prv = list(range(-1, n - 1))
    val = list(a)
    alive = [True] * n

    positions = defaultdict(list)  # value -> min-heap of positions holding it
    for i, v in enumerate(a):
        heapq.heappush(positions[v], i)

    value_heap = [v for v, lst in positions.items() if len(lst) >= 2]
    heapq.heapify(value_heap)

    while value_heap:
        x = heapq.heappop(value_heap)
        if len(positions[x]) < 2:
            continue  # a stale entry left over from an earlier push

        p1 = heapq.heappop(positions[x])
        p2 = heapq.heappop(positions[x])

        # physically remove the left occurrence from the linked list
        alive[p1] = False
        left, right = prv[p1], nxt[p1]
        if left != -1:
            nxt[left] = right
        if right != n:
            prv[right] = left

        new_v = 2 * x
        val[p2] = new_v
        heapq.heappush(positions[new_v], p2)

        if len(positions[new_v]) >= 2:
            heapq.heappush(value_heap, new_v)
        if len(positions[x]) >= 2:
            heapq.heappush(value_heap, x)

    result = [val[i] for i in range(n) if alive[i]]
    print(len(result))
    print(*result)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        long[] val = new long[n];
        int[] nxt = new int[n], prv = new int[n];
        boolean[] alive = new boolean[n];
        Map<Long, PriorityQueue<Integer>> positions = new HashMap<>();

        for (int i = 0; i < n; i++) {
            val[i] = sc.nextLong();
            alive[i] = true;
            nxt[i] = i + 1;
            prv[i] = i - 1;
            positions.computeIfAbsent(val[i], k -> new PriorityQueue<>()).add(i);
        }

        PriorityQueue<Long> valueHeap = new PriorityQueue<>();
        for (Map.Entry<Long, PriorityQueue<Integer>> e : positions.entrySet()) {
            if (e.getValue().size() >= 2) valueHeap.add(e.getKey());
        }

        while (!valueHeap.isEmpty()) {
            long x = valueHeap.poll();
            PriorityQueue<Integer> xPos = positions.get(x);
            if (xPos == null || xPos.size() < 2) continue;

            int p1 = xPos.poll();
            int p2 = xPos.poll();

            alive[p1] = false;
            int left = prv[p1], right = nxt[p1];
            if (left != -1) nxt[left] = right;
            if (right != n) prv[right] = left;

            long newV = 2 * x;
            val[p2] = newV;
            positions.computeIfAbsent(newV, k -> new PriorityQueue<>()).add(p2);

            if (positions.get(newV).size() >= 2) valueHeap.add(newV);
            if (xPos.size() >= 2) valueHeap.add(x);
        }

        StringBuilder sb = new StringBuilder();
        int count = 0;
        for (int i = 0; i < n; i++) if (alive[i]) { sb.append(val[i]).append(' '); count++; }
        System.out.println(count);
        System.out.println(sb.toString().trim());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> val(n);
    vector<int> nxt(n), prv(n);
    vector<bool> alive(n, true);
    for (int i = 0; i < n; i++) {
        cin >> val[i];
        nxt[i] = i + 1;
        prv[i] = i - 1;
    }

    unordered_map<long long, priority_queue<int, vector<int>, greater<int>>> positions;
    for (int i = 0; i < n; i++) positions[val[i]].push(i);

    priority_queue<long long, vector<long long>, greater<long long>> valueHeap;
    for (auto& [v, pq] : positions) if (pq.size() >= 2) valueHeap.push(v);

    while (!valueHeap.empty()) {
        long long x = valueHeap.top(); valueHeap.pop();
        auto& xPos = positions[x];
        if (xPos.size() < 2) continue;

        int p1 = xPos.top(); xPos.pop();
        int p2 = xPos.top(); xPos.pop();

        alive[p1] = false;
        int left = prv[p1], right = nxt[p1];
        if (left != -1) nxt[left] = right;
        if (right != n) prv[right] = left;

        long long newV = 2 * x;
        val[p2] = newV;
        positions[newV].push(p2);

        if (positions[newV].size() >= 2) valueHeap.push(newV);
        if (xPos.size() >= 2) valueHeap.push(x);
    }

    vector<long long> result;
    for (int i = 0; i < n; i++) if (alive[i]) result.push_back(val[i]);

    cout << result.size() << "\n";
    for (size_t i = 0; i < result.size(); i++) cout << result[i] << " \n"[i + 1 == result.size()];
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since every value can only double roughly up to the logarithm of the largest possible value before exceeding it, and every position is only ever pushed and popped a small, bounded number of times across all its doublings, this heap based approach already keeps the total work close to the minimum needed to process every element.

> **Why There Is Nothing Left to Improve**
> 
> Every element only participates in a limited number of merges before its value would exceed the maximum possible bound, so the total heap operations across the whole run stay proportional to n and the small number of times a value can double, which is already close to optimal.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rescan after every merge) | O(n squared) | O(n) | Correct but far too slow once n grows large. |
| Optimized (heaps plus linked list) | O(n log n) | O(n) | The expected answer, avoiding repeated full array scans. |

---

## 12. Key Takeaways

The core idea is that repeatedly asking the same two questions, which value is smallest and repeated, and where are its leftmost two positions, is best answered by dedicated heaps instead of rescanning the array every single time.

### Common Mistakes

- Forgetting to check whether a popped value from the master heap is stale, since it may no longer actually have two or more positions left.
- Using a plain array instead of a linked list, which makes removing an element from the middle expensive.
- Forgetting that a newly doubled value might itself now have two or more positions, requiring it to be added back into tracking.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No repeated values at all | The array is printed unchanged, since no merges ever happen. |
| All elements identical | A long chain of merges happens, doubling the value repeatedly until only one element remains. |
| A merge creating a brand new duplicate far away in the array | The new duplicate is still correctly detected and processed, since positions are tracked by value, not by original neighborhood. |
| Very large resulting values after many doublings | Using 64 bit integers avoids overflow, since values can grow well past the original input range. |

### Interview Tips

This problem is a strong test of recognizing when repeated full rescans hide an opportunity for dedicated tracking structures. Explaining why a heap of positions per value, combined with one master heap of repeated values, answers both key questions efficiently shows strong data structure design skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do you need to rescan the array every time, think about what specific small piece of information actually changes after each operation, and whether it can be tracked directly.  
> If they say why use a linked list instead of an array, think about how expensive removing an element from the middle of a plain array becomes at scale.  
> If they say what if merges combined three elements instead of two, think about how the position tracking and master heap logic would need to change to handle groups of three.

### Interview Follow up Questions

- How would you prove that the total number of merges is bounded by roughly n times the logarithm of the maximum value?
- How would the approach change if you needed to answer, at any point during the process, what the array currently looks like?
- What would change if ties needed to be broken by something other than always picking the smallest value?

### Pattern Connections

- Any problem where the same expensive question keeps being asked after small, localized updates, suggesting a dedicated tracking structure instead of full rescans.
- Problems combining a linked list for fast removal with a heap for fast minimum retrieval.
- Simulation problems where an operation can create new instances of the very condition being searched for, requiring careful re-insertion into tracking structures.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, using heap operations bounded by the number of elements and how many times a value can double, with O(n) space for the linked list and position heaps.

---

## 13. Final Summary

- Pattern: priority driven simulation using per value position tracking and a linked list.
- Core Idea: track duplicated positions per value with small heaps, track which values currently repeat with one master heap, and use a linked list for fast removal, instead of rescanning the array after every merge.
- Time: O(n log n) for the optimized method, O(n squared) for the brute force method.
- Space: O(n) for both methods.
- Most Important Observation: merges can create brand new duplicates anywhere in the array, so the tracking structures must be updated and re-checked after every single operation.
- Interview Difficulty: intermediate to advanced, a strong example of replacing repeated full rescans with dedicated per value tracking.
- One line memory trick: one heap per value for positions, one heap overall for which values repeat, and a linked list to remove cheaply.

---

# Practice in the code editor

## Problem

You are given an array of positive integers. While there are at least two equal elements, perform the following operation. Choose the smallest value x that occurs in the array 2 or more times. Take the first two occurrences of x in the array (the two leftmost ones). Remove the left one of them, and replace the right one with their sum, 2 * x.

Determine how the array looks after all operations are performed.

For example, the array [3, 4, 1, 2, 2, 1, 1] changes as follows: [3, 4, 1, 2, 2, 1, 1] -> [3, 4, 2, 2, 2, 1] -> [3, 4, 4, 2, 1] -> [3, 8, 2, 1].

The array [1, 1, 3, 1, 1] changes as follows: [1, 1, 3, 1, 1] -> [2, 3, 1, 1] -> [2, 3, 2] -> [3, 4].

Values can grow beyond 10^9 during the process, so use 64-bit integers.

Input format: The first line contains a single integer n, the number of elements. The second line contains n integers a_1, a_2, ..., a_n.

Output format: On the first line print k, the number of elements left after all operations. On the second line print those k elements in order, separated by spaces.

## Examples

**Example 1**

```
Input:  a = [3,4,1,2,2,1,1]
Output: 4
3 8 2 1
```

The two leftmost 1s merge into 2, then the two leftmost 2s merge into 4, then the two 4s merge into 8. The final array is [3,8,2,1] with 4 elements.
**Example 2**

```
Input:  a = [1,1,3,1,1]
Output: 2
3 4
```

The first two 1s become 2, the remaining two 1s become 2, and the two 2s become 4. The final array is [3,4].
**Example 3**

```
Input:  a = [1,2,3]
Output: 3
1 2 3
```

All values are distinct, so nothing changes.

## Constraints

- `2 <= n <= 150000`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Track, for each value, a min-heap of the positions where it currently appears.

</details>

<details><summary>Hint 2</summary>

Track a master min-heap of values that currently have 2+ positions, so you always know the next value to merge.

</details>

<details><summary>Hint 3</summary>

Use a doubly linked list over the original positions so removing the left occurrence is O(1); after merging, re-check both the old and new value for the master heap.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> a(n);
    for (auto& x : a) cin >> x;

    // Write your solution here.
    // Use per-value position heaps, a master heap of repeated values, and a linked list.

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
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();

        // Write your solution here.
        // Use per-value position heaps, a master heap of repeated values, and a linked list.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.
    # Use per-value position heaps, a master heap of repeated values, and a linked list.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.
// Use per-value position heaps, a master heap of repeated values, and a linked list.

```

## Sample test cases

**Test 1**

Input:

```
7
3 4 1 2 2 1 1
```

Expected output:

```
4
3 8 2 1
```
**Test 2**

Input:

```
5
1 1 3 1 1
```

Expected output:

```
2
3 4
```

