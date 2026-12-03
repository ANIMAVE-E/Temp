# K-Way Merge with Heaps

*Heaps › K-Way Merge*

Source: https://algorithmxlr8.io/dsa-topic/heaps-kway-merge

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/heaps-kway-merge-09b4b8f7a1fb2e1a85fe.mp4)

[![Video lesson](images/heaps-kway-merge/video-poster.webp)](https://media.algorithmxlr8.io/dsa/heaps-kway-merge-09b4b8f7a1fb2e1a85fe.mp4)

## Introduction

**K-way merge** is a technique that combines **K sorted lists** into one sorted list. At every step it takes the smallest front element among all the lists. A **min heap** finds that element quickly.

Think of three queues of students at a school gate. Each queue is already lined up from shortest to tallest. To make one line sorted by height, the teacher only compares the students at the front of each queue and calls the shortest one. Nobody further back needs to be checked.

This pattern appears in interviews (Merge k Sorted Lists is a classic) and in real systems that merge sorted files or database results. It turns slow O(N × K) or O(N log N) solutions into **O(N log K)**.

By the end of this doc you will be able to spot a K-way merge question and solve it with a min heap.

![Three sorted lists L1 = 1, 4, 7, L2 = 2, 5, 8 and L3 = 3, 6, 9 feed a min heap that holds one head per list and produces 1 to 9](images/heaps-kway-merge/01-overview-b26239a5.png)

*The min heap holds one front element from each list and hands out the smallest one each time.*

## 1. The Problem It Solves

Here is the example we will use through the whole doc. Merge `L1 = [1, 4, 7]`, `L2 = [2, 5, 8]` and `L3 = [3, 6, 9]` into one sorted list. The answer is **[1, 2, 3, 4, 5, 6, 7, 8, 9]**.

We use **K** for the number of lists and **N** for the total number of elements. Here K = 3 and N = 9.

### Join Everything and Sort

Put all 9 numbers in one array and sort it. This costs O(N log N) time and O(N) extra space.

It works, but it throws away a useful fact: every list is already sorted.

### Merge Two at a Time

You already know how to merge **two** sorted lists. Compare the two fronts and take the smaller one, again and again. So merge L1 with L2 first, and then merge that result with L3.

| Merge | Lists | Elements moved |
|---|---|---|
| 1 | L1 + L2 | 6 |
| 2 | (L1 + L2) + L3 | 9 |
| Total | all 9 elements | **15** |

![L1 and L2 merge into 6 elements, then that result merges with L3 into 9 elements, 15 moves in total](images/heaps-kway-merge/02-merge-two-bee7b9d3.png)

*Merging two at a time moves 15 elements to merge only 9.*

### Why the Naive Way Is Slow

The elements of L1 and L2 are moved in merge 1 and moved again in merge 2. Every new merge copies all the earlier elements once more.

With K lists of n elements each, merge i moves (i + 1) × n elements. So the total is n × (2 + 3 + … + K), which is about n × K² / 2. Since N = n × K, that is **O(N × K)**.

For K = 1,000 lists of 1,000 numbers that is about 500 million moves. The heap method below needs about 10 million basic steps.

## 2. The Core Idea

Each list is sorted, so its smallest unused element is the first one we have not taken yet. We call it the **head** of the list.

So the smallest element left in all the lists must be one of the K heads. We only ever need to compare K numbers, not N.

![The heads 1, 2 and 3 of L1, L2 and L3 are compared and the smallest head 1 is the next output](images/heaps-kway-merge/03-core-idea-7faf678b.png)

*The next output is the smallest of the K heads.*

After we take that head, only one thing changes. The same list gets a new head, which is its next element. The other K − 1 heads stay the same.

> 💡 **The next output is always the smallest current head.** Keep one head per list in a min heap. Pop the top and then push the next element of the same list.

Why is this always correct? Any element that is not a head sits behind the head of its own list, so it is ≥ that head. It can never be smaller than the smallest head. That is why taking the smallest head is always safe.

![In list L2 = 2, 5, 8 the head 2 is at index 0, and 5 and 8 behind it are both at least 2](images/heaps-kway-merge/04-why-heads-c96698e2.png)

*In a sorted list nothing behind the head is smaller than the head.*

A min heap is built for "give me the smallest, then let me add one more". The heap never holds more than K entries, so each pop and push costs only O(log K).

## 3. How It Works

A **min heap** is a tree where every parent is ≤ its children. So the smallest entry always sits at the top, which is called the **root**. Reading the top costs O(1). Adding or removing an entry costs O(log size).

Each heap entry stores three things. They are the **value**, the **list** it came from and its **position** inside that list. The heap is ordered by value.

![List L1 = 1, 4, 7. The 1 at index 0 is already in the output, 4 at index 1 is in the heap as entry (4, L1, 1) and 7 at index 2 is not reached](images/heaps-kway-merge/05-heap-entry-4f61ffcb.png)

*The entry (4, L1, 1) means value 4 from L1 at position 1.*

For example, the entry (4, L1, 1) means value 4 sits at position 1 of L1. When we pop it, the next element of L1 is at position 1 + 1 = 2. That element is 7. Without the list and the position we would not know where to continue.

### The Three Steps

- **Start**: push the first element of every list that is not empty.
- **Pop**: remove the top entry, which is the smallest head. Append its value to the output.
- **Push next**: if the list it came from has a next element, push that element with position + 1.

Repeat pop and push next until the heap is empty. Every element enters the heap once and leaves it once.

At any moment the heap holds at most one entry per list. That entry is the current head of a list that still has elements left. So the heap size is at most K.

> **Note:** Different libraries arrange entries inside the heap in different ways. Only the top matters: it is always the smallest entry.

## 4. Step by Step Example

Let us merge `L1 = [1, 4, 7]`, `L2 = [2, 5, 8]` and `L3 = [3, 6, 9]`. We keep the heap and the `output` list, which starts empty.

### Push Every Head

Push (1, L1, 0), (2, L2, 0) and (3, L3, 0). The heap holds 1, 2, 3 and the top is 1.

![Min heap with root 1 from L1 and children 2 from L2 and 3 from L3](images/heaps-kway-merge/06-initial-heap-21cb9c2a.png)

*After the start, the heap holds one head per list and 1 is on top.*

### Pop 1 and Push 4

Pop 1 from L1, so `output = [1]`. L1 still has 4 at position 1, so push (4, L1, 1). The heap now holds 2, 3, 4 and the top is 2.

![1 from L1 was popped. The heap has root 2 from L2 with children 3 from L3 and the new 4 from L1](images/heaps-kway-merge/07-step-1-405d6b27.png)

*In step 1 the value 1 goes to the output and 4 from L1 takes its place.*

### Pop 2 and Then 3

Pop 2 from L2 and push 5. The heap holds 3, 4, 5. Then pop 3 from L3 and push 6. The heap holds 4, 5, 6 and `output = [1, 2, 3]`.

### Pop 4 and Push 7

Pop 4 from L1, so `output = [1, 2, 3, 4]`. Push the next element of L1, 7 at position 2. The heap holds 5, 6, 7.

![4 from L1 was popped. The heap has root 5 from L2 with children 6 from L3 and the new 7 from L1](images/heaps-kway-merge/08-step-4-aab69059.png)

*After step 4 the heap still holds exactly one head per list.*

### Pop 5 and Then 6

Pop 5 from L2 and push 8. Then pop 6 from L3 and push 9. The heap holds 7, 8, 9 and the output is 1 to 6.

### A List Runs Out

Pop 7 from L1. It was at position 2, which is the last position of L1. There is no next element, so nothing is pushed. The heap holds only 8 and 9.

![7 from L1 was popped. The heap has root 8 from L2 and child 9 from L3. L1 has no entry because it is used up](images/heaps-kway-merge/09-step-7-0eeba6a9.png)

*In step 7 L1 is used up, so the heap shrinks to 2 entries.*

### Empty the Heap

Pop 8 from L2, which is now used up. Pop 9 from L3, which is also used up. The heap is empty, so the loop stops.

![The heap is empty and the loop stops. The output is 1, 2, 3, 4, 5, 6, 7, 8, 9](images/heaps-kway-merge/10-final-67629561.png)

*When the heap is empty every element is in the output, in sorted order.*

| Step | Pop (from) | Push | Heap after | Output |
|---|---|---|---|---|
| 0 | none | 1, 2, 3 | 1, 2, 3 | empty |
| 1 | 1 (L1) | 4 | 2, 3, 4 | 1 |
| 2 | 2 (L2) | 5 | 3, 4, 5 | 1, 2 |
| 3 | 3 (L3) | 6 | 4, 5, 6 | 1 to 3 |
| 4 | 4 (L1) | 7 | 5, 6, 7 | 1 to 4 |
| 5 | 5 (L2) | 8 | 6, 7, 8 | 1 to 5 |
| 6 | 6 (L3) | 9 | 7, 8, 9 | 1 to 6 |
| 7 | 7 (L1) | none (L1 used up) | 8, 9 | 1 to 7 |
| 8 | 8 (L2) | none (L2 used up) | 9 | 1 to 8 |
| 9 | 9 (L3) | none (L3 used up) | empty | **1 to 9** |

The result is **[1, 2, 3, 4, 5, 6, 7, 8, 9]**. We did 9 pushes (3 at the start and 6 later) and 9 pops, and the heap never held more than 3 = K entries.

## 5. Variations

The same loop solves several other problems with small changes. Only what you push and when you stop are different.

### Merge K Sorted Linked Lists

Push the head node of every list. After popping a node, push `node.next` if it is not null. This is LeetCode 23, Merge k Sorted Lists.

In Python store (value, list index, node) in the heap. When two values are equal, the tuples compare the list index next. They never reach the nodes, because nodes cannot be compared.

### Kth Smallest Across Sorted Lists

Run the same loop but stop at the k-th pop. The value of that pop is the answer. Here lowercase k is the rank you want, and K is still the number of lists.

Take our lists with k = 5. The first four pops give 1, 2, 3 and 4, and the 5th pop gives **5**. The cost is O((K + k) log K), and you never touch the rest of the elements.

![Pops 1 to 4 give 1, 2, 3, 4 and the 5th pop gives the answer 5](images/heaps-kway-merge/11-kth-smallest-ac83936d.png)

*For k = 5 the answer is the value of the 5th pop.*

### Smallest Range Covering K Lists

Keep one element per list in the heap and also track the largest value in the heap. The heap top and that largest value form a range that covers every list.

Pop the top and push the next element of the same list. Then update the largest value and remember the smallest range seen so far. Stop when a list runs out. This is LeetCode 632.

## 6. Code Implementation

`mergeKLists` takes K sorted lists and returns one sorted list with all their elements. Each heap entry is `[val, list, idx]`. It holds the value, the list number and the position in that list.

The code numbers lists from 0, so L1 is list 0, L2 is list 1 and L3 is list 2. C# uses the PascalCase name `MergeKLists` and needs .NET 6 or newer for `PriorityQueue`. Python calls the list number `list_idx`, because `list` is a built-in name there.

**cpp**

```cpp
#include <array>
#include <functional>
#include <iostream>
#include <queue>
#include <vector>
using namespace std;

vector<int> mergeKLists(vector<vector<int>>& lists) {
    vector<int> result;
    priority_queue<array<int, 3>, vector<array<int, 3>>, greater<array<int, 3>>> minHeap;
    for (int i = 0; i < (int)lists.size(); i++) {
        if (!lists[i].empty()) {
            minHeap.push({lists[i][0], i, 0});
        }
    }
    while (!minHeap.empty()) {
        array<int, 3> curr = minHeap.top();
        minHeap.pop();
        int val = curr[0];
        int list = curr[1];
        int idx = curr[2];
        result.push_back(val);
        if (idx + 1 < (int)lists[list].size()) {
            minHeap.push({lists[list][idx + 1], list, idx + 1});
        }
    }
    return result;
}

void printList(const vector<int>& values) {
    cout << "[";
    for (int i = 0; i < (int)values.size(); i++) {
        if (i > 0) {
            cout << ", ";
        }
        cout << values[i];
    }
    cout << "]" << endl;
}

int main() {
    vector<vector<int>> lists = {{1, 4, 7}, {2, 5, 8}, {3, 6, 9}};
    printList(mergeKLists(lists));
    vector<vector<int>> other = {{1, 4, 5}, {1, 3, 4}, {2, 6}};
    printList(mergeKLists(other));
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.List;
import java.util.PriorityQueue;

public class Main {
    static List<Integer> mergeKLists(int[][] lists) {
        List<Integer> result = new ArrayList<>();
        PriorityQueue<int[]> minHeap = new PriorityQueue<>((a, b) -> {
            if (a[0] != b[0]) {
                return Integer.compare(a[0], b[0]);
            }
            return Integer.compare(a[1], b[1]);
        });
        for (int i = 0; i < lists.length; i++) {
            if (lists[i].length > 0) {
                minHeap.offer(new int[]{lists[i][0], i, 0});
            }
        }
        while (!minHeap.isEmpty()) {
            int[] curr = minHeap.poll();
            int val = curr[0];
            int list = curr[1];
            int idx = curr[2];
            result.add(val);
            if (idx + 1 < lists[list].length) {
                minHeap.offer(new int[]{lists[list][idx + 1], list, idx + 1});
            }
        }
        return result;
    }

    public static void main(String[] args) {
        int[][] lists = {{1, 4, 7}, {2, 5, 8}, {3, 6, 9}};
        System.out.println(mergeKLists(lists));
        int[][] other = {{1, 4, 5}, {1, 3, 4}, {2, 6}};
        System.out.println(mergeKLists(other));
    }
}
```

**python**

```python
import heapq


def merge_k_lists(lists):
    result = []
    min_heap = []
    for i, lst in enumerate(lists):
        if lst:
            heapq.heappush(min_heap, (lst[0], i, 0))
    while min_heap:
        val, list_idx, idx = heapq.heappop(min_heap)
        result.append(val)
        if idx + 1 < len(lists[list_idx]):
            heapq.heappush(min_heap, (lists[list_idx][idx + 1], list_idx, idx + 1))
    return result


if __name__ == "__main__":
    print(merge_k_lists([[1, 4, 7], [2, 5, 8], [3, 6, 9]]))
    print(merge_k_lists([[1, 4, 5], [1, 3, 4], [2, 6]]))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static List<int> MergeKLists(int[][] lists)
    {
        List<int> result = new List<int>();
        PriorityQueue<int[], (int, int)> minHeap = new PriorityQueue<int[], (int, int)>();
        for (int i = 0; i < lists.Length; i++)
        {
            if (lists[i].Length > 0)
            {
                minHeap.Enqueue(new int[] { lists[i][0], i, 0 }, (lists[i][0], i));
            }
        }
        while (minHeap.Count > 0)
        {
            int[] curr = minHeap.Dequeue();
            int val = curr[0];
            int list = curr[1];
            int idx = curr[2];
            result.Add(val);
            if (idx + 1 < lists[list].Length)
            {
                int next = lists[list][idx + 1];
                minHeap.Enqueue(new int[] { next, list, idx + 1 }, (next, list));
            }
        }
        return result;
    }

    static void Main()
    {
        int[][] lists = { new int[] { 1, 4, 7 }, new int[] { 2, 5, 8 }, new int[] { 3, 6, 9 } };
        Console.WriteLine("[" + string.Join(", ", MergeKLists(lists)) + "]");
        int[][] other = { new int[] { 1, 4, 5 }, new int[] { 1, 3, 4 }, new int[] { 2, 6 } };
        Console.WriteLine("[" + string.Join(", ", MergeKLists(other)) + "]");
    }
}
```

**go**

```go
package main

import (
	"container/heap"
	"fmt"
	"strings"
)

type entryHeap [][3]int

func (h entryHeap) Len() int { return len(h) }
func (h entryHeap) Less(i, j int) bool {
	if h[i][0] != h[j][0] {
		return h[i][0] < h[j][0]
	}
	return h[i][1] < h[j][1]
}
func (h entryHeap) Swap(i, j int) { h[i], h[j] = h[j], h[i] }
func (h *entryHeap) Push(x interface{})   { *h = append(*h, x.([3]int)) }
func (h *entryHeap) Pop() interface{} {
	old := *h
	n := len(old)
	x := old[n-1]
	*h = old[:n-1]
	return x
}

func mergeKLists(lists [][]int) []int {
	result := []int{}
	minHeap := &entryHeap{}
	for i := 0; i < len(lists); i++ {
		if len(lists[i]) > 0 {
			heap.Push(minHeap, [3]int{lists[i][0], i, 0})
		}
	}
	for minHeap.Len() > 0 {
		curr := heap.Pop(minHeap).([3]int)
		val := curr[0]
		list := curr[1]
		idx := curr[2]
		result = append(result, val)
		if idx+1 < len(lists[list]) {
			heap.Push(minHeap, [3]int{lists[list][idx+1], list, idx + 1})
		}
	}
	return result
}

func printList(values []int) {
	parts := make([]string, len(values))
	for i, v := range values {
		parts[i] = fmt.Sprint(v)
	}
	fmt.Println("[" + strings.Join(parts, ", ") + "]")
}

func main() {
	printList(mergeKLists([][]int{{1, 4, 7}, {2, 5, 8}, {3, 6, 9}}))
	printList(mergeKLists([][]int{{1, 4, 5}, {1, 3, 4}, {2, 6}}))
}
```

- The first loop pushes `[lists[i][0], i, 0]` for every list that is not empty. Empty lists are skipped, so we never read an element that does not exist.
- The heap orders entries by value. On equal values it compares the list number, so every language breaks ties the same way.
- Java uses `Integer.compare` instead of `a[0] − b[0]`. The subtraction can overflow for very large or very small values and give the wrong order.
- Each pass of the `while` loop pops the smallest entry and appends `val` to `result`.
- `idx + 1 < length` checks that the same list has a next element. If it does, that element is pushed with position `idx + 1`.
- C++ `priority_queue` is a max heap by default, so `greater` turns it into a min heap. Go needs a small type that implements `heap.Interface`.
- `main` runs `mergeKLists([[1, 4, 7], [2, 5, 8], [3, 6, 9]])` and prints [1, 2, 3, 4, 5, 6, 7, 8, 9], the same as the dry run. It also runs `mergeKLists([[1, 4, 5], [1, 3, 4], [2, 6]])` and prints [1, 1, 2, 3, 4, 4, 5, 6].

## 7. Time and Space Complexity

N is the total number of elements and K is the number of lists. Every element is pushed once and popped once, and the heap never holds more than K entries.

| Approach | Time | Space | Why |
|---|---|---|---|
| Join and sort | O(N log N) | O(N) | Sorts everything again and ignores the sorted lists |
| Merge two at a time | O(N × K) | O(N) | Early elements are copied again in every merge |
| Min heap K-way merge | O(N log K) | O(K) | N pushes and N pops on a heap of at most K entries |
| Merge in pairs, round by round | O(N log K) | O(N) | log K rounds that each move all N elements |

For the heap method the start costs K pushes. Then each of the N elements costs one pop and at most one push, and each of these is O(log K). That is O((K + N) log K). It is the same as O(N log K), because K ≤ N when no list is empty.

The heap uses O(K) extra space. The output list itself holds N elements, which every method needs.

Take K = 1,000 lists of 1,000 numbers. Here log₂ 1,000 is about 10, so the heap method does about 1,000,000 × 10 = 10 million steps. Merging two at a time needs about 500 million.

## 8. Common Mistakes

These are the bugs beginners hit most often with K-way merge.

- **Pushing every element at the start.** The heap grows to N entries and the cost becomes O(N log N). Fix: push only the heads, and push the next element of a list only after popping from it.
- **Storing only the value in the heap.** After the pop you do not know which list to move forward in. Fix: store the value, the list number and the position (or the node for linked lists).
- **Not checking for empty lists or the end of a list.** Reading `lists[i][0]` on an empty list or `idx + 1` past the end crashes. Fix: check the length before every push.
- **Using a max heap by mistake.** C++ `priority_queue` is a max heap by default and gives the largest first. Fix: use `greater`. Java `PriorityQueue` and Python `heapq` are already min heaps.
- **Comparing with subtraction in Java.** `a[0] − b[0]` overflows for values near the int limits and breaks the order. Fix: use `Integer.compare(a[0], b[0])`.
- **Letting ties compare nodes in Python.** When two values are equal, a tuple (value, node) compares the nodes and raises a TypeError. Fix: put the list index second, as in (value, i, node).

## 9. When To Use It

Look for these signals in the problem statement.

- The input is **K sorted** arrays, linked lists, files or streams. The rows of a sorted matrix count too.
- It asks to **merge** them, or for the **smallest**, the **kth smallest** or a **range** across all of them.
- The next answer always comes from the front of one of the lists.
- The data is too big to join and sort at once, so you can only read the front of each source.

![A decision chart. If the input is K sorted lists and you need the smallest across them again and again, use K-way merge with a min heap](images/heaps-kway-merge/12-when-to-use-01054093.png)

*First check for K sorted inputs, then check whether you need the smallest across them again and again.*

### Classic Problems

- Merge K sorted arrays (the example above)
- Merge k Sorted Lists (LeetCode 23)
- Find K Pairs with Smallest Sums (LeetCode 373)
- Kth Smallest Element in a Sorted Matrix (LeetCode 378)
- Smallest Range Covering Elements from K Lists (LeetCode 632)

## 10. Key Takeaways

- K-way merge combines K sorted lists into one sorted list.
- The smallest element left is always one of the K heads, because nothing behind a head is smaller than it.
- Keep one head per list in a min heap. Pop the top, append it and push the next element of the same list.
- Each heap entry stores the value, the list and the position. Together they tell you where to continue after a pop.
- It runs in O(N log K) time and O(K) extra space. That beats O(N log N) for join and sort and O(N × K) for merging two at a time.
- The same loop solves merge k sorted linked lists, kth smallest across lists and smallest range covering K lists.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/merge-k-sorted-lists.md) |
| 2 | [Kth Smallest Element in a Sorted Matrix](https://leetcode.com/problems/kth-smallest-element-in-a-sorted-matrix/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/kth-smallest-element-in-a-sorted-matrix.md) |
| 3 | [Smallest Range Covering Elements from K Lists](https://leetcode.com/problems/smallest-range-covering-elements-from-k-lists/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/smallest-range-covering-elements-from-k-lists.md) |
