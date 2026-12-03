# Merge k Sorted Lists

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: sorting everything from scratch versus a min-heap-driven k-way merge that exploits each list already being sorted.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/merge-k-sorted-lists  
Code editor: https://algorithmxlr8.io/solve-dsa/merge-k-sorted-lists

## 1. Problem Statement

Given an array of k linked lists, each sorted in ascending order, merge all the lists into ONE sorted linked list and return its head.

![](../images/merge-k-sorted-lists/1785020749527-639051397.png)

*A min-heap always tracks the current smallest front node across all k lists, popping and replacing one at a time*

| Aspect | Detail |
|---|---|
| Input | An array of k linked lists, each individually sorted in ascending order (any list may be empty) |
| Output | The head of a single linked list containing all values from every input list, fully sorted |
| Goal | Merge all k lists efficiently, ideally in O(N log k) time, where N is the total number of nodes across all lists |
| Constraints | 0 <= k <= 10^4; 0 <= number of nodes in each list <= 500; -10^4 <= Node.val <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Need to repeatedly find the SMALLEST among k current candidates (one per list) | A min-heap of size k, since it answers "what is the smallest right now" in O(log k) per operation |
| Each list is already individually sorted | A direct generalization of the standard "merge two sorted lists" technique, extended from 2 lists to k lists using a heap instead of a simple 2-way comparison |

---

## 3. Understand the Problem

Instead of merging just two sorted lists (a well-known simpler problem), this asks to merge k of them together into one fully sorted list, where k itself can be large.

> **Analogy: Merging k Sorted Stacks of Papers Into One**
> 
> Imagine k separate stacks of numbered papers, each stack already sorted (smallest on top). To merge them all into one sorted stack, repeatedly look at the TOP paper of every stack, take whichever is smallest, and place it next. A min-heap makes "which stack currently has the smallest top paper" a fast lookup, rather than scanning all k stacks' tops every single time.

![](../images/merge-k-sorted-lists/1785020751877-697859919.png)

*Seed the heap with all k list heads; repeatedly pop the smallest and push its list's next node back in*

---

## 4. Understand with Examples

### Example: lists = [[1,4,5],[1,3,4],[2,6]]

| Step | Result | Why |
|---|---|---|
| Heap seeded with the three heads: 1, 1, 2 | Smallest is one of the two 1s | A min-heap always exposes the current smallest instantly |
| Repeatedly pop smallest, push its list's next node | Values emerge in order: 1,1,2,3,4,4,5,6 | Each pop reveals a new "current smallest" candidate from that same list |
| Answer | [1,1,2,3,4,4,5,6] | All 8 values across the 3 lists, fully sorted |

### Example: lists = [] (no lists at all)

| Step | Result | Why |
|---|---|---|
| Heap starts (and stays) empty | Nothing to merge | No lists means no nodes to process |
| Answer | [] | An empty result |

---

## 5. How Should We Think?

Before sorting everything from scratch (ignoring that each list is ALREADY sorted), notice that a min-heap directly generalizes the classic two-list merge technique to any number of lists.

> 💡 **Building the Intuition**
> 
> Observation 1: Merging just TWO sorted lists is simple: repeatedly compare their two current front nodes, take the smaller, advance that list.  
>   
> Observation 2: With k lists, the same idea works, but comparing all k fronts one-by-one every single time would cost O(k) per output node, giving O(N*k) total.  
>   
> Observation 3: A min-heap (priority queue) tracks the current smallest among UP TO k candidates in O(log k) per operation, rather than O(k), directly speeding up the repeated "which front is smallest" comparison.  
>   
> Observation 4: Seeding the heap with each list's head, then repeatedly popping the smallest and pushing THAT SAME list's next node back in, correctly reproduces the merged order while never needing more than k items in the heap at once.  
>   
> Recognizing this problem as "merge two sorted lists, but generalized to k using a heap for the repeated minimum-finding step" is the key pattern transfer.

This is a min-heap-driven k-way merge: exactly the two-list merge technique generalized using a priority queue to efficiently track the current smallest among k candidates.

---

## 6. Brute Force Solution

Collect every value from every list into one big array, then sort that array directly, ignoring that each individual list was already sorted.

### Step by step algorithm

- Walk through all k lists, appending every value into one combined array.
- Sort the combined array using a standard comparison sort.

**python**

```python
def merge_k_lists(lists):
    merged = []
    for values in lists:
        merged.extend(values)                                              # collect every value from every list
    merged.sort()                                                          # sort everything together
    return merged


if __name__ == "__main__":
    print(merge_k_lists([[1, 4, 5], [1, 3, 4], [2, 6]]))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> mergeKLists(List<List<Integer>> lists) {
        List<Integer> merged = new ArrayList<>();
        for (List<Integer> values : lists) merged.addAll(values);                   // collect every value from every list
        Collections.sort(merged);                                                     // sort everything together
        return merged;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        List<List<Integer>> lists = Arrays.asList(Arrays.asList(1, 4, 5), Arrays.asList(1, 3, 4), Arrays.asList(2, 6));
        System.out.println(solution.mergeKLists(lists));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> mergeKLists(vector<vector<int>>& lists) {
    vector<int> merged;
    for (auto& values : lists) {
        merged.insert(merged.end(), values.begin(), values.end());                  // collect every value from every list
    }
    sort(merged.begin(), merged.end());                                              // sort everything together
    return merged;
}

int main() {
    vector<vector<int>> lists = {{1, 4, 5}, {1, 3, 4}, {2, 6}};
    vector<int> result = mergeKLists(lists);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Collecting into a flat array first ignores each list's existing sorted order entirely, treating the problem as "sort N arbitrary numbers."
- A standard library sort (typically O(N log N)) is used directly on the combined array.

---

## 7. Analyze the Brute Force

Correctly produces a fully sorted combined result, since sorting works regardless of the input's original order.

> **Time and Space Complexity**
> 
> **Time:** O(N log N), where N is the total number of nodes across all lists (a full sort ignoring the pre-existing per-list order).  
> **Space:** O(N), for the combined array.

**Limitation:** sorting from scratch wastes the fact that each list is ALREADY sorted; a min-heap-driven merge achieves O(N log k) instead, which is faster whenever k is smaller than N (the typical case).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force ignores that each list is pre-sorted, resorting everything from scratch at O(N log N). Instead, use a min-heap seeded with all k list heads. Repeatedly pop the current smallest node, append it to the result, and push that SAME list's next node back into the heap (if it exists). This never holds more than k nodes in the heap at once, giving O(N log k) total.

Seed a min-heap with each list's head node (skipping empty lists). Use a dummy head for the result. While the heap is non-empty: pop the smallest node, attach it to the result's tail, and if that node has a next, push it into the heap. Terminate the result's final tail with null.

---

## 9. Optimized Solution

Use a min-heap of size at most k to always know the current smallest front node across all lists, in O(log k) per operation.

### Dry run for lists = [[1,4,5],[1,3,4],[2,6]]

| Step | Heap contents (values) | Popped | Result so far |
|---|---|---|---|
| Seed | 1(list A), 1(list B), 2(list C) | - | [] |
| Pop 1 | Remove 1(A), push 4(A) | 1 (from list A) | [1] |
| Pop 1 | Remove 1(B), push 3(B) | 1 (from list B) | [1,1] |
| Pop 2 | Remove 2(C), push 6(C) | 2 (from list C) | [1,1,2] |
| Pop 3 | Remove 3(B), push 4(B) | 3 (from list B) | [1,1,2,3] |
| ... continues | Repeats until heap empty | 4,4,5,6 | [1,1,2,3,4,4,5,6] |

> **Final answer**
> 
> The fully merged result is [1,1,2,3,4,4,5,6], matching the expected output.

**python**

```python
import heapq

def merge_k_lists(lists):
    heap = []
    for i, node in enumerate(lists):
        if node:
            heapq.heappush(heap, (node.val, i, node))                       # (value, tie-breaker index, node) -- index avoids comparing nodes directly

    dummy = ListNode(0)
    tail = dummy
    while heap:
        val, i, node = heapq.heappop(heap)                                  # always pop the CURRENT smallest front node across all lists
        tail.next = node
        tail = node
        if node.next:
            heapq.heappush(heap, (node.next.val, i, node.next))            # push that same list's next node back in
    tail.next = None
    return dummy.next


if __name__ == "__main__":
    lists = [
        ListNode(1, ListNode(4, ListNode(5))),
        ListNode(1, ListNode(3, ListNode(4))),
        ListNode(2, ListNode(6)),
    ]
    result = merge_k_lists(lists)
    values = []
    while result:
        values.append(result.val)
        result = result.next
    print(values)
```

**java**

```java
import java.util.*;

public class Main {
    ListNode mergeKLists(ListNode[] lists) {
        PriorityQueue<ListNode> heap = new PriorityQueue<>((a, b) -> a.val - b.val);
        for (ListNode node : lists) {
            if (node != null) heap.offer(node);                                        // seed the heap with every list's head
        }

        ListNode dummy = new ListNode(0);
        ListNode tail = dummy;
        while (!heap.isEmpty()) {
            ListNode node = heap.poll();                                                  // always pop the CURRENT smallest front node across all lists
            tail.next = node;
            tail = node;
            if (node.next != null) heap.offer(node.next);                                 // push that same list's next node back in
        }
        tail.next = null;
        return dummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode[] lists = {
            new ListNode(1, new ListNode(4, new ListNode(5))),
            new ListNode(1, new ListNode(3, new ListNode(4))),
            new ListNode(2, new ListNode(6)),
        };
        ListNode result = solution.mergeKLists(lists);
        StringBuilder sb = new StringBuilder();
        while (result != null) { sb.append(result.val).append(" "); result = result.next; }
        System.out.println(sb.toString().trim());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

ListNode* mergeKLists(vector<ListNode*>& lists) {
    auto cmp = [](ListNode* a, ListNode* b) { return a->val > b->val; };
    priority_queue<ListNode*, vector<ListNode*>, decltype(cmp)> heap(cmp);
    for (ListNode* node : lists) {
        if (node) heap.push(node);                                                       // seed the heap with every list's head
    }

    ListNode dummy(0);
    ListNode* tail = &dummy;
    while (!heap.empty()) {
        ListNode* node = heap.top(); heap.pop();                                            // always pop the CURRENT smallest front node across all lists
        tail->next = node;
        tail = node;
        if (node->next) heap.push(node->next);                                                // push that same list's next node back in
    }
    tail->next = nullptr;
    return dummy.next;
}

int main() {
    vector<ListNode*> lists = {
        new ListNode(1, new ListNode(4, new ListNode(5))),
        new ListNode(1, new ListNode(3, new ListNode(4))),
        new ListNode(2, new ListNode(6)),
    };
    ListNode* result = mergeKLists(lists);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(N log k), where N is the total number of nodes and k is the number of lists: each of the N nodes is pushed and popped exactly once, each operation costing O(log k).  
> **Space:** O(k), the heap never holds more than one node per list at a time.

### Why This Works

At every point, the heap contains exactly one "candidate" node per non-exhausted list: specifically, the earliest not-yet-output node of that list. Since each list is individually sorted, that candidate is always the SMALLEST remaining value from its own list. The heap's pop operation correctly picks the smallest among all these candidates, guaranteeing the overall output is fully sorted, one node at a time.

| Case | What happens |
|---|---|
| A list is empty from the start | Simply never seeded into the heap, contributing nothing |
| A list becomes exhausted (its current node has no next) | Nothing is pushed back for it; the heap naturally shrinks |
| Heap becomes empty | All lists are exhausted; the merge is complete |

### Code walkthrough

- The heap must be seeded with EVERY list's head (skipping null/empty lists), establishing one initial candidate per list.
- A tie-breaking index (in the Python version) avoids comparing ListNode objects directly when two values are equal, since nodes are not inherently comparable.
- The result is built with a dummy head, exactly like the two-list merge technique, avoiding special-casing the very first node.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (collect all, sort from scratch) | O(N log N) | O(N) | Ignores that each list is already individually sorted |
| Optimized (min-heap k-way merge) | O(N log k) | O(k) | Exploits the pre-sorted structure of each list, faster whenever k < N |

---

## 11. Key Takeaways

Merging k already-sorted sequences generalizes the classic two-way merge using a min-heap, which efficiently tracks the current smallest among k candidates in O(log k) per step, rather than scanning all k every time.

### Common mistakes

- Comparing ListNode objects directly in languages/heaps that need a well-defined ordering, without a tie-breaker for equal values (can cause runtime errors in some heap implementations).
- Forgetting to push a popped node's NEXT node back into the heap, which would silently drop the rest of that list.
- Not skipping null/empty lists when seeding the initial heap, which could crash on a null dereference.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k = 0 (no lists at all) | The heap starts and stays empty, producing an empty result |
| Some lists are empty, others are not | Empty lists simply contribute nothing to the initial heap seeding |
| All lists contain a single, identical value | The tie-breaking mechanism (or any well-defined comparator) still produces a correctly sorted (if repetitive) result |

### Interview tips

- Explicitly starting from "how would you merge just 2 sorted lists?" and then generalizing to k using a heap demonstrates the exact reasoning path this problem is designed to test.

> **If The Interviewer Says This, Think This**
> 
> "Merge K sorted [lists/arrays/streams]" points directly toward a min-heap holding one current candidate per source, generalizing the standard two-way merge.

### Interview Follow-up Questions

- How else could this be solved without a heap? A divide-and-conquer approach (pairwise merging the k lists, similar to merge sort's combine step) also achieves O(N log k) time.
- What is the space complexity difference between the heap approach and divide-and-conquer? The heap approach uses O(k) extra space; divide-and-conquer additionally needs O(log k) recursion stack depth.
- How would this scale if k were extremely large (say, 10^6) but each list very short? The O(log k) heap factor grows slowly, so this approach remains efficient even as k scales up.

### Pattern Connections

- A direct k-way generalization of the two-list merge technique used in Merge Two Sorted Lists and internally within Sort List's merge sort, elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(N log N) time, O(N) space.  
> Optimized (min-heap k-way merge): O(N log k) time, O(k) space.

---

## 12. Final Summary

- **Pattern:** Min-heap-driven k-way merge
- **Core Idea:** Seed a min-heap with each list's head; repeatedly pop the current smallest and push that same list's next node back in, generalizing the two-list merge to k lists
- **Time:** O(N log k)
- **Space:** O(k)
- **Most Important Observation:** The heap only ever needs to hold ONE candidate per list at a time (the earliest not-yet-output node), since each list is individually pre-sorted
- **Interview Difficulty:** Hard
- **One-line memory trick:** Seed heap with k heads; pop smallest, push its next, repeat until empty

---

# Practice in the code editor

## Problem

You are given an array of k linked-lists lists, each linked-list is sorted in ascending order.

Merge all the linked-lists into one sorted linked-list and return it.

The lists may contain duplicate values, and every value must appear in the result as many times as it appears in the input. Any of the lists may be empty, and k itself may be 0. If the merged list has no nodes, the result is an empty list.

Input format: the first line contains k, the number of lists. Each of the next k lines describes one list: it starts with the number of nodes in that list, followed by that many values in ascending order, all separated by spaces. An empty list is a line containing just 0.

Output format: print the values of the merged list on one line, separated by single spaces. If the merged list is empty, print (empty).

## Examples

**Example 1**

```
Input:  lists = [[1,4,5],[1,3,4],[2,6]]
Output: 1 1 2 3 4 4 5 6
```

The linked-lists are:
1->4->5
1->3->4
2->6
merging them into one sorted list:
1->1->2->3->4->4->5->6
**Example 2**

```
Input:  lists = [[]]
Output: (empty)
```

There is one list and it has no nodes, so the merged list is empty and the program prints (empty).
**Example 3**

```
Input:  lists = [[1],[],[]]
Output: 1
```

Only the first list has a node. Merging it with the two empty lists gives the single node 1.

## Constraints

- `k == lists.length`
- `0 <= k <= 10^4`
- `0 <= lists[i].length <= 500`
- `-10^4 <= lists[i][j] <= 10^4`
- `lists[i] is sorted in ascending order`
- `The sum of lists[i].length will not exceed 10^4`

## Hints

<details><summary>Hint 1</summary>

Seed a min-heap with each list's head node (skipping empty lists).

</details>

<details><summary>Hint 2</summary>

Repeatedly pop the current smallest node from the heap and append it to the result.

</details>

<details><summary>Hint 3</summary>

Whenever a popped node has a next node, push that next node back into the heap; this generalizes merging two sorted lists to k lists.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int k;
    cin >> k;
    vector<vector<int>> lists(k);
    for (int i = 0; i < k; i++) {
        int cnt;
        cin >> cnt;
        lists[i].resize(cnt);
        for (int j = 0; j < cnt; j++) cin >> lists[i][j];
    }

    // Write your solution here.
    // Build k linked lists from the given values (each already sorted),
    // merge them all into one sorted linked list (a min-heap of the
    // current front node of each list works well), and print the
    // resulting list space-separated (or "(empty)" if empty).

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
        int[][] lists = new int[k][];
        for (int i = 0; i < k; i++) {
            int cnt = sc.nextInt();
            lists[i] = new int[cnt];
            for (int j = 0; j < cnt; j++) lists[i][j] = sc.nextInt();
        }

        // Write your solution here.
        // Build k linked lists from the given values (each already sorted),
        // merge them all into one sorted linked list (a min-heap of the
        // current front node of each list works well), and print the
        // resulting list space-separated (or "(empty)" if empty).
    }
}

```

**python**

```python
def main():
    k = int(input())
    lists = []
    for _ in range(k):
        parts = list(map(int, input().split()))
        cnt = parts[0]
        lists.append(parts[1:1 + cnt])

    # Write your solution here.
    # Build k linked lists from the given values (each already sorted),
    # merge them all into one sorted linked list (a min-heap of the
    # current front node of each list works well), and print the
    # resulting list space-separated (or "(empty)" if empty).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const k = parseInt(data[0]);
const lists = [];
for (let i = 0; i < k; i++) {
  const parts = data[1 + i].split(' ').map(Number);
  const cnt = parts[0];
  lists.push(parts.slice(1, 1 + cnt));
}

// Write your solution here.
// Build k linked lists from the given values (each already sorted),
// merge them all into one sorted linked list (a min-heap of the
// current front node of each list works well), and print the
// resulting list space-separated (or "(empty)" if empty).

```

## Sample test cases

**Test 1**

Input:

```
3
3 1 4 5
3 1 3 4
2 2 6
```

Expected output:

```
1 1 2 3 4 4 5 6
```
**Test 2**

Input:

```
1
0
```

Expected output:

```
(empty)
```
**Test 3**

Input:

```
3
1 1
0
0
```

Expected output:

```
1
```

