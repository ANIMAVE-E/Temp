# Introduction to Data Structure Design

> Learn how to combine familiar data structures to satisfy unusual, multi-constraint requirements asked in design style interview problems

Source: https://algorithmxlr8.io/dsa-topic/data-structure-design-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/data-structure-design-introduction-f4361c2ff8467a23545f.mp4)

[![Video lesson](images/data-structure-design-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/data-structure-design-introduction-f4361c2ff8467a23545f.mp4)

## Introduction

In a **data structure design** problem you build your own class that supports a set of operations. Each operation must run within a given time, and you meet those times by combining structures you already know.

Think of a restaurant ticket rail. Order tickets hang in a line with the newest at the front, so the cook always knows which order is the oldest. A notebook next to it says where each table's ticket hangs, so a waiter can find any ticket at once. The rail alone is slow to search. The notebook alone has no order. Used together, both jobs become instant.

LRU Cache, Insert Delete GetRandom O(1), Min Stack and Find Median from Data Stream are among the most asked interview questions. None of them can be solved fast with one structure. They test how well you understand the trade offs of the structures you already know.

By the end of this doc you will be able to look at any design problem and pick the structures it needs, with a dry run to prove the choice.

![Required operations get, put and evict in O(1) lead to a hash map and a doubly linked list. Together they form an LRU Cache](images/data-structure-design-introduction/01-overview-5afc08bb.png)

*A hash map finds keys fast and a linked list keeps the order. Together they make an LRU Cache.*

## 1. The Problem It Solves

A design problem does not name a structure. It names **operations** and a time target for each one, and asks you to build a class that meets all of them at once.

Here is the problem we will use most. Build an **LRU cache** with a fixed `capacity` that supports `get(key)` and `put(key, value)`, both in O(1).

**LRU** stands for **least recently used**. It is the key that has gone the longest without a `get` or `put`. When the cache is full, a `put` of a new key must first remove the LRU key. This removal is called **eviction**, and we say the key is **evicted**. `get` returns the value, or -1 if the key is missing.

### The Naive Way

The first idea is to pick one structure you know and check every operation against it.

| Single structure | get(key) | Mark as recently used | Evict LRU key |
|---|---|---|---|
| Hash map with a last used time | O(1) | O(1) | O(n), scan every key |
| Array in order of use | O(n), search | O(n), shift cells | O(1), last cell |
| Linked list in order of use | O(n), search | O(1) once found | O(1), last node |

![A hash map alone gets a key in O(1) but needs O(n) to find the oldest key. A linked list alone moves a node in O(1) but needs O(n) to find a key](images/data-structure-design-introduction/02-one-structure-59e17a03.png)

*Each single structure is fast at one job and slow at another.*

### Why the Naive Way Is Slow

Each single structure leaves at least one operation at O(n). Here n is the number of keys stored. With 100,000 keys and 100,000 calls, that can reach 100,000 × 100,000 = 10 billion steps.

The fix is not a new structure. It is a smart combination of the ones you already know.

## 2. The Core Idea

Every structure is fast at some jobs and slow at others. This table is the toolbox you pick from.

| Structure | Fast at | Slow at |
|---|---|---|
| Array | Read index i in O(1), add or remove at the end in O(1) | Remove from the middle, O(n) |
| Hash map | Find, add or remove a key in O(1) on average | Keeps no order |
| Doubly linked list | Unlink or insert a node you hold in O(1) | Find a node by value, O(n) |
| Heap | Peek the smallest or largest in O(1), add or remove it in O(log n) | Reach any other element |
| Stack | Push, pop and read the top in O(1) | Anything below the top |

Here is the key insight. Pair up structures whose fast jobs cover each other's slow jobs. Store the same items in both so that they always agree.

![Structure A is fast at task 1 and slow at task 2. Structure B is the opposite. Kept in sync, together they are fast at both](images/data-structure-design-introduction/03-core-idea-c099be19.png)

*Two structures that cover each other's weak spot are fast at both tasks.*

> 💡 **Combine structures so each one covers the other's slow operation, and update every structure in every operation.**

Why does this work? An operation now does a fixed number of steps in each structure. If every step is O(1), the whole operation is O(1).

The glue is a **link** between the structures. One of them stores a pointer or an index into the other. In the LRU cache the hash map stores a pointer to each key's list node. So `get` jumps straight to the node in O(1) without searching. Then the list moves the node in O(1).

## 3. A General Problem Solving Approach

You can attack every design problem with the same five steps.

- **Step 1**: write down every operation and its target time. This is the real specification.
- **Step 2**: for each operation, list the structures that can do it within that time on their own.
- **Step 3**: if one structure appears in every list, use it alone and you are done.
- **Step 4**: if not, pick two or three structures that together cover every operation. Then decide how they link to each other.
- **Step 5**: dry run the hardest operation by hand and check that every structure is updated.

![Five steps. Write the operations and targets. List the structures for each. Check if one structure meets all. If not, combine and keep in sync. Then dry run the hardest operation](images/data-structure-design-introduction/04-approach-0ce0cc0d.png)

*Work from the required operations to the structures, not the other way round.*

Here is the method applied to the LRU cache.

| Operation | Target | Structures that meet it alone |
|---|---|---|
| get(key) | O(1) | Hash map |
| Mark a key as most recent | O(1) | Doubly linked list, if you already hold the node |
| Evict the LRU key | O(1) | Doubly linked list, the node at the back |

No structure is in every row, so step 4 combines a hash map with a doubly linked list. The link is the map value, which is a pointer to the key's node. Step 5 is the dry run in section 10.

> **Note:** In an interview, always say the operations and their targets out loud before you name any structure. It shows the interviewer how you think. It also stops you from picking a structure that fails one operation.

## 4. The Recurring Toolkit at a Glance

Five combinations solve most design problems asked in interviews. Learn their shapes and you will spot the right one within a minute.

| Requirement | Structures combined | Classic problem |
|---|---|---|
| O(1) lookup by key and O(1) reordering | Hash map + doubly linked list | LRU Cache |
| O(1) insert, delete by value and uniform random pick | Hash map + array with swap and pop | Insert Delete GetRandom O(1) |
| O(log n) insert and O(1) running median | Max heap + min heap | Find Median from Data Stream |
| O(1) push, pop and running minimum | Main stack + auxiliary stack | Min Stack |
| Maximum of every window in O(n) total | Sliding window + monotonic deque | Sliding Window Maximum |

Each of the next five sections takes one combination. It shows why one structure fails and how the pair fixes it. Then it works through a tiny example.

## 5. Hash Map and Doubly Linked List

Use this pair when you need O(1) lookup by key and O(1) reordering by use. It is the heart of the **LRU Cache**.

A **doubly linked list** is a chain of nodes where each node points to the next node and to the previous one. Because a node knows both neighbours, you can unlink it or insert it in O(1) without walking the list.

We also add two **sentinel** nodes called `head` and `tail`. They are dummy nodes that hold no real key. Real nodes always sit between them, so inserting at the front or removing from the back never needs a null check.

![Map entries for keys 3 and 1 point into a doubly linked list head, key 3, key 1, tail, with the most recent node next to head](images/data-structure-design-introduction/05-lru-structure-368bcaef.png)

*The map points to nodes. The list keeps them in order of use with the most recent first.*

- The hash map `cache` maps each key to its node, so finding a node is O(1).
- The list keeps nodes in order of use. The most recently used node sits next to `head` and the least recently used one next to `tail`.
- On every `get` or `put` of an existing key, unlink its node and insert it right after `head`.
- To evict, take `tail.prev`. Unlink it and erase its key from the map.

Each node also stores its own key. When the LRU node is evicted, that key tells us which map entry to erase.

> 💡 **Map from key to node for O(1) lookup, doubly linked list for O(1) reordering.** The list position itself is the record of recency, so no timestamps are needed.

## 6. Hash Map and Array With Swap and Pop

Use this pair when you need O(1) insert, O(1) delete by value and O(1) uniform random pick. It solves **Insert Delete GetRandom O(1)**.

A dynamic array `values` gives O(1) append and O(1) read at a random index. But deleting a value from the middle shifts every later cell. That is O(n). A hash map `indexOf` stores the current index of each value in the array.

Example: `values = [5, 8, 3, 9]` and we remove 8.

![Array 5, 8, 3, 9 with 8 at index 1 marked for removal and 9 at index 3 marked as the last element. indexOf maps 5 to 0, 8 to 1, 3 to 2, 9 to 3](images/data-structure-design-introduction/06-swap-pop-before-ca0f6533.png)

*indexOf finds 8 at index 1 in O(1). 9 is the last element.*

### The Swap and Pop Trick

- Look up the index of 8 with `idx = indexOf[8] = 1`.
- Read the last value, `lastVal = 9`.
- Copy it into the hole with `values[1] = 9`. Then fix its index with `indexOf[9] = 1`.
- Pop the last cell and erase 8 from the map.

![Array is now 5, 9, 3 with 9 moved to index 1 and index 3 empty. indexOf maps 5 to 0, 9 to 1, 3 to 2](images/data-structure-design-introduction/07-swap-pop-after-34b68ff9.png)

*After swap and pop, 8 is gone and 9 has filled its hole. Nothing shifted.*

Every step is one map access or one array access, so remove is O(1). Insert is an append plus one map entry. `getRandom` picks a random index from 0 to size − 1. The array never has gaps, so every stored value has the same chance of 1 out of the size.

> 💡 Swap and pop changes the order of the array. **Use it only when the order does not matter.**

> **Note:** Update `indexOf[lastVal]` before you erase `val`. If the removed value is itself the last one, the other order puts it back into the map with a stale index.

## 7. Two Heaps for a Running Median

Use this pair when numbers arrive one at a time and you must report the **median** after each one. The median is the middle value of the numbers in sorted order. This pair solves **Find Median from Data Stream**.

A sorted array gives the median in O(1), but inserting into the right place costs O(n). A single heap only shows its smallest or largest value, never the middle.

A **max heap** always has its largest value on top and a **min heap** its smallest. We keep the smaller half of the numbers in a max heap `maxHeapLower` and the larger half in a min heap `minHeapUpper`. Their two tops sit right next to the middle.

### The Rules

- If `maxHeapLower` is empty or the new number is ≤ its top, add the number there. Otherwise add it to `minHeapUpper`.
- Then rebalance. If `maxHeapLower` has more than one extra item, move its top across. If `minHeapUpper` is bigger, move its top back.
- For the median, read the tops. If the sizes differ, the median is the top of `maxHeapLower`. If they are equal, it is the average of both tops.

**cpp**

```cpp
#include <iostream>
#include <queue>
#include <vector>
using namespace std;

class MedianFinder {
private:
    priority_queue<int> maxHeapLower;
    priority_queue<int, vector<int>, greater<int>> minHeapUpper;

public:
    void addNum(int num) {
        if (maxHeapLower.empty() || num <= maxHeapLower.top()) {
            maxHeapLower.push(num);
        } else {
            minHeapUpper.push(num);
        }
        if (maxHeapLower.size() > minHeapUpper.size() + 1) {
            minHeapUpper.push(maxHeapLower.top());
            maxHeapLower.pop();
        } else if (minHeapUpper.size() > maxHeapLower.size()) {
            maxHeapLower.push(minHeapUpper.top());
            minHeapUpper.pop();
        }
    }

    double findMedian() {
        if (maxHeapLower.size() > minHeapUpper.size()) {
            return maxHeapLower.top();
        }
        return ((double)maxHeapLower.top() + minHeapUpper.top()) / 2.0;
    }
};

int main() {
    MedianFinder finder;
    vector<int> nums = {5, 15, 1, 3};
    for (int num : nums) {
        finder.addNum(num);
        cout << "Add " << num << ", median " << finder.findMedian() << endl;
    }
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        MedianFinder finder = new MedianFinder();
        int[] nums = {5, 15, 1, 3};
        for (int num : nums) {
            finder.addNum(num);
            double median = finder.findMedian();
            String shown = median % 1 == 0 ? String.valueOf((long) median) : String.valueOf(median);
            System.out.println("Add " + num + ", median " + shown);
        }
    }
}

class MedianFinder {
    private PriorityQueue<Integer> maxHeapLower = new PriorityQueue<>(Collections.reverseOrder());
    private PriorityQueue<Integer> minHeapUpper = new PriorityQueue<>();

    void addNum(int num) {
        if (maxHeapLower.isEmpty() || num <= maxHeapLower.peek()) {
            maxHeapLower.offer(num);
        } else {
            minHeapUpper.offer(num);
        }
        if (maxHeapLower.size() > minHeapUpper.size() + 1) {
            minHeapUpper.offer(maxHeapLower.poll());
        } else if (minHeapUpper.size() > maxHeapLower.size()) {
            maxHeapLower.offer(minHeapUpper.poll());
        }
    }

    double findMedian() {
        if (maxHeapLower.size() > minHeapUpper.size()) {
            return maxHeapLower.peek();
        }
        return ((double) maxHeapLower.peek() + minHeapUpper.peek()) / 2.0;
    }
}

```

**python**

```python
import heapq


class MedianFinder:
    def __init__(self):
        self.max_heap_lower = []
        self.min_heap_upper = []

    def add_num(self, num):
        if not self.max_heap_lower or num <= -self.max_heap_lower[0]:
            heapq.heappush(self.max_heap_lower, -num)
        else:
            heapq.heappush(self.min_heap_upper, num)
        if len(self.max_heap_lower) > len(self.min_heap_upper) + 1:
            heapq.heappush(self.min_heap_upper, -heapq.heappop(self.max_heap_lower))
        elif len(self.min_heap_upper) > len(self.max_heap_lower):
            heapq.heappush(self.max_heap_lower, -heapq.heappop(self.min_heap_upper))

    def find_median(self):
        if len(self.max_heap_lower) > len(self.min_heap_upper):
            return -self.max_heap_lower[0]
        return (-self.max_heap_lower[0] + self.min_heap_upper[0]) / 2.0


if __name__ == "__main__":
    finder = MedianFinder()
    for num in [5, 15, 1, 3]:
        finder.add_num(num)
        print(f"Add {num}, median {finder.find_median():g}")
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class MedianFinder
{
    private PriorityQueue<int, int> maxHeapLower = new PriorityQueue<int, int>(Comparer<int>.Create((a, b) => b.CompareTo(a)));
    private PriorityQueue<int, int> minHeapUpper = new PriorityQueue<int, int>();

    public void AddNum(int num)
    {
        if (maxHeapLower.Count == 0 || num <= maxHeapLower.Peek())
        {
            maxHeapLower.Enqueue(num, num);
        }
        else
        {
            minHeapUpper.Enqueue(num, num);
        }
        if (maxHeapLower.Count > minHeapUpper.Count + 1)
        {
            int moved = maxHeapLower.Dequeue();
            minHeapUpper.Enqueue(moved, moved);
        }
        else if (minHeapUpper.Count > maxHeapLower.Count)
        {
            int moved = minHeapUpper.Dequeue();
            maxHeapLower.Enqueue(moved, moved);
        }
    }

    public double FindMedian()
    {
        if (maxHeapLower.Count > minHeapUpper.Count)
        {
            return maxHeapLower.Peek();
        }
        return ((double)maxHeapLower.Peek() + minHeapUpper.Peek()) / 2.0;
    }
}

public class Program
{
    static void Main()
    {
        MedianFinder finder = new MedianFinder();
        int[] nums = { 5, 15, 1, 3 };
        foreach (int num in nums)
        {
            finder.AddNum(num);
            Console.WriteLine("Add " + num + ", median " + finder.FindMedian().ToString(System.Globalization.CultureInfo.InvariantCulture));
        }
    }
}
```

**go**

```go
package main

import (
	"container/heap"
	"fmt"
)

type IntHeap []int

func (h IntHeap) Len() int           { return len(h) }
func (h IntHeap) Less(i, j int) bool { return h[i] < h[j] }
func (h IntHeap) Swap(i, j int)      { h[i], h[j] = h[j], h[i] }
func (h *IntHeap) Push(x interface{})        { *h = append(*h, x.(int)) }
func (h *IntHeap) Pop() interface{} {
	old := *h
	x := old[len(old)-1]
	*h = old[:len(old)-1]
	return x
}

type MedianFinder struct {
	maxHeapLower IntHeap
	minHeapUpper IntHeap
}

func (m *MedianFinder) AddNum(num int) {
	if m.maxHeapLower.Len() == 0 || num <= -m.maxHeapLower[0] {
		heap.Push(&m.maxHeapLower, -num)
	} else {
		heap.Push(&m.minHeapUpper, num)
	}
	if m.maxHeapLower.Len() > m.minHeapUpper.Len()+1 {
		heap.Push(&m.minHeapUpper, -heap.Pop(&m.maxHeapLower).(int))
	} else if m.minHeapUpper.Len() > m.maxHeapLower.Len() {
		heap.Push(&m.maxHeapLower, -heap.Pop(&m.minHeapUpper).(int))
	}
}

func (m *MedianFinder) FindMedian() float64 {
	if m.maxHeapLower.Len() > m.minHeapUpper.Len() {
		return float64(-m.maxHeapLower[0])
	}
	return (float64(-m.maxHeapLower[0]) + float64(m.minHeapUpper[0])) / 2.0
}

func main() {
	finder := &MedianFinder{}
	for _, num := range []int{5, 15, 1, 3} {
		finder.AddNum(num)
		fmt.Printf("Add %d, median %v\n", num, finder.FindMedian())
	}
}
```

### A Tiny Example

Add 5, 15, 1 and 3 one by one.

| Add | Goes to | Rebalance | Lower half | Upper half | Median |
|---|---|---|---|---|---|
| 5 | lower (empty) | none | 5 | empty | 5 |
| 15 | upper, 15 > 5 | none | 5 | 15 | (5 + 15) / 2 = 10 |
| 1 | lower, 1 ≤ 5 | none | 5, 1 | 15 | 5 |
| 3 | lower, 3 ≤ 5 | sizes 3 and 1, move 5 up | 3, 1 | 5, 15 | (3 + 5) / 2 = 4 |

![The smaller half 1 and 3 sits in a max heap with 3 on top. The larger half 5 and 15 sits in a min heap with 5 on top. The sizes are equal, so the median is (3 + 5) / 2 = 4](images/data-structure-design-introduction/08-two-heaps-c349107d.png)

*After 5, 15, 1, 3 the tops are 3 and 5, so the median is 4.*

In sorted order the numbers are 1, 3, 5, 15. The middle two are 3 and 5, so 4 is right. `addNum` costs O(log n) for a few heap pushes and pops. `findMedian` costs O(1) because it only reads the tops.

## 8. Auxiliary Stack for a Running Minimum

Use this pair when a stack must report its current minimum in O(1) at any moment. It solves **Min Stack**.

A plain stack forgets old minimums. If the minimum is popped, finding the new one means scanning the whole stack. That is O(n).

The fix is an **auxiliary stack**. This is a helper stack `minStack` that sits next to the main stack `mainStack`. Its top is always the current minimum.

- `push(val)`: push onto `mainStack`. Also push onto `minStack` if it is empty or `val` ≤ its top.
- `pop()`: if the main top equals the `minStack` top, pop `minStack` too. Then pop `mainStack`.
- `getMin()`: return the top of `minStack`.

**cpp**

```cpp
#include <iostream>
#include <stack>
using namespace std;

class MinStack {
private:
    stack<int> mainStack;
    stack<int> minStack;

public:
    void push(int val) {
        mainStack.push(val);
        if (minStack.empty() || val <= minStack.top()) {
            minStack.push(val);
        }
    }

    void pop() {
        if (mainStack.top() == minStack.top()) {
            minStack.pop();
        }
        mainStack.pop();
    }

    int top() {
        return mainStack.top();
    }

    int getMin() {
        return minStack.top();
    }
};

int main() {
    MinStack s;
    s.push(5);
    s.push(2);
    s.push(2);
    s.push(7);
    cout << "After push 5, 2, 2, 7: getMin = " << s.getMin() << endl;
    for (int i = 0; i < 3; i++) {
        int removed = s.top();
        s.pop();
        cout << "pop() removes " << removed << ": getMin = " << s.getMin() << endl;
    }
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        MinStack s = new MinStack();
        s.push(5);
        s.push(2);
        s.push(2);
        s.push(7);
        System.out.println("After push 5, 2, 2, 7: getMin = " + s.getMin());
        for (int i = 0; i < 3; i++) {
            int removed = s.top();
            s.pop();
            System.out.println("pop() removes " + removed + ": getMin = " + s.getMin());
        }
    }
}

class MinStack {
    private Deque<Integer> mainStack = new ArrayDeque<>();
    private Deque<Integer> minStack = new ArrayDeque<>();

    void push(int val) {
        mainStack.push(val);
        if (minStack.isEmpty() || val <= minStack.peek()) {
            minStack.push(val);
        }
    }

    void pop() {
        if (mainStack.peek().equals(minStack.peek())) {
            minStack.pop();
        }
        mainStack.pop();
    }

    int top() {
        return mainStack.peek();
    }

    int getMin() {
        return minStack.peek();
    }
}

```

**python**

```python
class MinStack:
    def __init__(self):
        self.main_stack = []
        self.min_stack = []

    def push(self, val):
        self.main_stack.append(val)
        if not self.min_stack or val <= self.min_stack[-1]:
            self.min_stack.append(val)

    def pop(self):
        if self.main_stack[-1] == self.min_stack[-1]:
            self.min_stack.pop()
        self.main_stack.pop()

    def top(self):
        return self.main_stack[-1]

    def get_min(self):
        return self.min_stack[-1]


if __name__ == "__main__":
    s = MinStack()
    s.push(5)
    s.push(2)
    s.push(2)
    s.push(7)
    print("After push 5, 2, 2, 7: getMin =", s.get_min())
    for _ in range(3):
        removed = s.top()
        s.pop()
        print(f"pop() removes {removed}: getMin = {s.get_min()}")
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class MinStack
{
    private Stack<int> mainStack = new Stack<int>();
    private Stack<int> minStack = new Stack<int>();

    public void Push(int val)
    {
        mainStack.Push(val);
        if (minStack.Count == 0 || val <= minStack.Peek())
        {
            minStack.Push(val);
        }
    }

    public void Pop()
    {
        if (mainStack.Peek() == minStack.Peek())
        {
            minStack.Pop();
        }
        mainStack.Pop();
    }

    public int Top()
    {
        return mainStack.Peek();
    }

    public int GetMin()
    {
        return minStack.Peek();
    }
}

public class Program
{
    static void Main()
    {
        MinStack s = new MinStack();
        s.Push(5);
        s.Push(2);
        s.Push(2);
        s.Push(7);
        Console.WriteLine("After push 5, 2, 2, 7: getMin = " + s.GetMin());
        for (int i = 0; i < 3; i++)
        {
            int removed = s.Top();
            s.Pop();
            Console.WriteLine("pop() removes " + removed + ": getMin = " + s.GetMin());
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
)

type MinStack struct {
	mainStack []int
	minStack  []int
}

func (s *MinStack) Push(val int) {
	s.mainStack = append(s.mainStack, val)
	if len(s.minStack) == 0 || val <= s.minStack[len(s.minStack)-1] {
		s.minStack = append(s.minStack, val)
	}
}

func (s *MinStack) Pop() {
	if s.mainStack[len(s.mainStack)-1] == s.minStack[len(s.minStack)-1] {
		s.minStack = s.minStack[:len(s.minStack)-1]
	}
	s.mainStack = s.mainStack[:len(s.mainStack)-1]
}

func (s *MinStack) Top() int {
	return s.mainStack[len(s.mainStack)-1]
}

func (s *MinStack) GetMin() int {
	return s.minStack[len(s.minStack)-1]
}

func main() {
	s := &MinStack{}
	s.Push(5)
	s.Push(2)
	s.Push(2)
	s.Push(7)
	fmt.Println("After push 5, 2, 2, 7: getMin =", s.GetMin())
	for i := 0; i < 3; i++ {
		removed := s.Top()
		s.Pop()
		fmt.Printf("pop() removes %d: getMin = %d\n", removed, s.GetMin())
	}
}
```

### A Tiny Example

Push 5, 2, 2 and 7. `minStack` receives 5 because it was empty. It receives 2 because 2 ≤ 5, and the second 2 because 2 ≤ 2. It does not receive 7.

![The main stack holds 7, 2, 2, 5 from the top. The min stack holds 2, 2, 5 from the top. getMin returns 2](images/data-structure-design-introduction/09-min-stack-76163afe.png)

*The top of the min stack is always the current minimum.*

| Operation | mainStack (top last) | minStack (top last) | getMin() |
|---|---|---|---|
| push 5, 2, 2, 7 | 5, 2, 2, 7 | 5, 2, 2 | 2 |
| pop() removes 7 | 5, 2, 2 | 5, 2, 2 | 2 |
| pop() removes 2 | 5, 2 | 5, 2 | 2 |
| pop() removes 2 | 5 | 5 | 5 |

Why ≤ and not <? With < the second 2 is never pushed onto `minStack`. The first pop of a 2 would then remove the only 2 from `minStack`. `getMin` would report 5 while a 2 is still in the stack.

## 9. Sliding Window and Deque for a Running Maximum

Use this pair when a window of fixed size `k` slides across an array and you need the maximum of every window. It solves **Sliding Window Maximum**.

Scanning each window again costs O(n × k). A plain queue of the window cannot drop useless values without scanning.

A **deque** (double ended queue) adds and removes at both ends in O(1). We keep a **monotonic deque** `idx` of indices whose values go down from front to back. The front is always the index of the window maximum.

- Before adding index `i`, pop from the back every index whose value is smaller than `nums[i]`. They can never be a maximum again while the bigger `nums[i]` is in the window.
- Push `i` at the back.
- If the front index is out of the window (`idx.front() ≤ i − k`), pop it from the front.
- Once the first window is complete (`i ≥ k − 1`), record `nums[idx.front()]`.

**cpp**

```cpp
#include <deque>
#include <iostream>
#include <vector>
using namespace std;

vector<int> maxSlidingWindow(const vector<int>& nums, int k) {
    deque<int> idx;
    vector<int> result;
    for (int i = 0; i < (int)nums.size(); i++) {
        while (!idx.empty() && nums[idx.back()] < nums[i]) {
            idx.pop_back();
        }
        idx.push_back(i);
        if (idx.front() <= i - k) {
            idx.pop_front();
        }
        if (i >= k - 1) {
            result.push_back(nums[idx.front()]);
        }
    }
    return result;
}

int main() {
    vector<int> nums = {1, 3, -1, -3, 5, 3, 6, 7};
    vector<int> result = maxSlidingWindow(nums, 3);
    cout << "[";
    for (int i = 0; i < (int)result.size(); i++) {
        if (i > 0) {
            cout << ", ";
        }
        cout << result[i];
    }
    cout << "]" << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int[] maxSlidingWindow(int[] nums, int k) {
        Deque<Integer> idx = new ArrayDeque<>();
        List<Integer> result = new ArrayList<>();
        for (int i = 0; i < nums.length; i++) {
            while (!idx.isEmpty() && nums[idx.peekLast()] < nums[i]) {
                idx.pollLast();
            }
            idx.offerLast(i);
            if (idx.peekFirst() <= i - k) {
                idx.pollFirst();
            }
            if (i >= k - 1) {
                result.add(nums[idx.peekFirst()]);
            }
        }
        return result.stream().mapToInt(x -> x).toArray();
    }

    public static void main(String[] args) {
        int[] nums = {1, 3, -1, -3, 5, 3, 6, 7};
        System.out.println(Arrays.toString(maxSlidingWindow(nums, 3)));
    }
}
```

**python**

```python
from collections import deque


def max_sliding_window(nums, k):
    idx = deque()
    result = []
    for i in range(len(nums)):
        while idx and nums[idx[-1]] < nums[i]:
            idx.pop()
        idx.append(i)
        if idx[0] <= i - k:
            idx.popleft()
        if i >= k - 1:
            result.append(nums[idx[0]])
    return result


if __name__ == "__main__":
    print(max_sliding_window([1, 3, -1, -3, 5, 3, 6, 7], 3))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static int[] MaxSlidingWindow(int[] nums, int k)
    {
        LinkedList<int> idx = new LinkedList<int>();
        List<int> result = new List<int>();
        for (int i = 0; i < nums.Length; i++)
        {
            while (idx.Count > 0 && nums[idx.Last.Value] < nums[i])
            {
                idx.RemoveLast();
            }
            idx.AddLast(i);
            if (idx.First.Value <= i - k)
            {
                idx.RemoveFirst();
            }
            if (i >= k - 1)
            {
                result.Add(nums[idx.First.Value]);
            }
        }
        return result.ToArray();
    }

    static void Main()
    {
        int[] nums = { 1, 3, -1, -3, 5, 3, 6, 7 };
        Console.WriteLine("[" + string.Join(", ", MaxSlidingWindow(nums, 3)) + "]");
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func maxSlidingWindow(nums []int, k int) []int {
	idx := []int{}
	result := []int{}
	for i := 0; i < len(nums); i++ {
		for len(idx) > 0 && nums[idx[len(idx)-1]] < nums[i] {
			idx = idx[:len(idx)-1]
		}
		idx = append(idx, i)
		if idx[0] <= i-k {
			idx = idx[1:]
		}
		if i >= k-1 {
			result = append(result, nums[idx[0]])
		}
	}
	return result
}

func main() {
	nums := []int{1, 3, -1, -3, 5, 3, 6, 7}
	parts := []string{}
	for _, v := range maxSlidingWindow(nums, 3) {
		parts = append(parts, fmt.Sprint(v))
	}
	fmt.Println("[" + strings.Join(parts, ", ") + "]")
}
```

### A Tiny Example

Take `nums = [1, 3, -1, -3, 5, 3, 6, 7]` and `k = 3`. The table shows the deque as values, front first.

| i | nums[i] | Popped from back | Deque values | Window max |
|---|---|---|---|---|
| 0 | 1 | none | 1 | window not full |
| 1 | 3 | 1 | 3 | window not full |
| 2 | −1 | none | 3, −1 | 3 |
| 3 | −3 | none | 3, −1, −3 | 3 |
| 4 | 5 | −3, −1, 3 | 5 | 5 |
| 5 | 3 | none | 5, 3 | 5 |
| 6 | 6 | 3, 5 | 6 | 6 |
| 7 | 7 | 6 | 7 | 7 |

![The deque holds values 3, −1, −3. Then 5 arrives and pops all three because they are smaller. The deque now holds only 5](images/data-structure-design-introduction/10-deque-pop-d362fc78.png)

*At i = 4 the value 5 pops every smaller value from the back.*

The result is `[3, 3, 5, 5, 6, 7]`. Each index is pushed once and popped at most once, so the whole run is O(n). In this input the front check never fires, because each old maximum is popped from the back before it leaves the window.

## 10. Step by Step Example

Let us run the LRU cache from section 5 with `capacity = 2` on these calls: `put(1, 1)`, `put(2, 2)`, `get(1)`, `put(3, 3)`, `get(2)`, `put(4, 4)`, `get(1)`, `get(3)`, `get(4)`.

### Two Puts Fill the Cache

`put(1, 1)` makes a node for key 1, inserts it after `head` and stores it in the map. `put(2, 2)` does the same, so key 2 is now in front of key 1. The cache is full.

![List head, key 2, key 1, tail with map entries for keys 2 and 1](images/data-structure-design-introduction/11-lru-two-puts-03904347.png)

*After two puts, key 2 is the most recent and key 1 the least recent.*

### Read Key 1

The map finds the node for key 1 in O(1). We unlink it and insert it after `head`, then return 1. Now key 2 is the least recently used.

![List head, key 1, key 2, tail after get(1) returns 1](images/data-structure-design-introduction/12-lru-get-1-e12f7266.png)

*Reading key 1 moves it to the front.*

### Add Key 3 and Evict Key 2

Key 3 is new and the cache is full. The LRU node is `tail.prev`, key 2. We unlink it and erase key 2 from the map. Then key 3 goes after `head`.

![List head, key 3, key 1, tail. Key 2 was evicted from the list and the map](images/data-structure-design-introduction/13-lru-evict-2-1bd7f338.png)

*put(3, 3) evicts key 2 because it is the least recently used.*

### Key 2 Is a Miss

Key 2 is not in the map, so `get(2)` returns -1. The list does not change.

### Add Key 4 and Evict Key 1

The cache is full again. `tail.prev` is now key 1, so key 1 is evicted. Key 4 goes after `head`.

![List head, key 4, key 3, tail. Key 1 was evicted from the list and the map](images/data-structure-design-introduction/14-lru-evict-1-d8ec55dd.png)

*put(4, 4) evicts key 1.*

### The Last Three Reads

`get(1)` returns -1 because key 1 was evicted. `get(3)` returns 3 and moves key 3 to the front. `get(4)` returns 4 and moves key 4 back to the front.

| Call | Returns | List, most recent first | Evicted |
|---|---|---|---|
| put(1, 1) | nothing | 1 | none |
| put(2, 2) | nothing | 2, 1 | none |
| get(1) | 1 | 1, 2 | none |
| put(3, 3) | nothing | 3, 1 | key 2 |
| get(2) | -1 | 3, 1 | none |
| put(4, 4) | nothing | 4, 3 | key 1 |
| get(1) | -1 | 4, 3 | none |
| get(3) | 3 | 3, 4 | none |
| get(4) | 4 | 4, 3 | none |

The five `get` calls return **1, -1, -1, 3, 4**. Every call touched only a fixed number of pointers and one map entry, so each one was O(1).

## 11. Insert Delete GetRandom Example

Now let us run the swap and pop design from section 6. `insert(val)` returns true if the value was new. `remove(val)` returns true if the value was present. `getRandom()` returns a stored value, and every value has an equal chance.

Calls: `insert(5)`, `insert(8)`, `insert(3)`, `insert(9)`, `insert(8)`, `remove(8)`, `remove(3)`, `remove(7)`, `getRandom()`.

| Call | Returns | values | indexOf |
|---|---|---|---|
| insert 5, 8, 3, 9 | true each time | [5, 8, 3, 9] | 5→0, 8→1, 3→2, 9→3 |
| insert(8) | false, already there | [5, 8, 3, 9] | no change |
| remove(8) | true | [5, 9, 3] | 5→0, 9→1, 3→2 |
| remove(3) | true | [5, 9] | 5→0, 9→1 |
| remove(7) | false, not there | [5, 9] | no change |
| getRandom() | 5 or 9, each 1/2 | [5, 9] | no change |

### Remove the Last Element

`remove(3)` is the special case. 3 is at index 2, which is also the last index, so `lastVal` is 3 itself. Copying 3 onto itself and setting `indexOf[3] = 2` changes nothing. Then the pop removes it and the erase deletes key 3.

![Array 5, 9, 3 where 3 at index 2 is both the target and the last element. After the swap with itself and the pop, values are 5, 9 and indexOf maps 5 to 0 and 9 to 1](images/data-structure-design-introduction/15-rset-remove-last-262c79ec.png)

*When the target is the last element, swap and pop still works with no extra check.*

`insert(8)` and `remove(7)` return false after one O(1) map check. Every call in this run did a constant amount of work.

## 12. Code Implementation

`LRUCache` is the full hash map and doubly linked list design from sections 5 and 10. `RandomizedSet` is the hash map and array design with swap and pop from sections 6 and 11.

C# and Go use PascalCase for the public methods, and Go builds the objects with `NewLRUCache` and `NewRandomizedSet`. Python uses snake_case names such as `move_to_front` and `get_random`.

**cpp**

```cpp
#include <iostream>
#include <random>
#include <unordered_map>
#include <vector>
using namespace std;

class LRUCache {
private:
    struct Node {
        int key, value;
        Node* prev;
        Node* next;
        Node(int k, int v) : key(k), value(v), prev(nullptr), next(nullptr) {}
    };

    int capacity;
    unordered_map<int, Node*> cache;
    Node* head;
    Node* tail;

    void insertAtFront(Node* node) {
        node->next = head->next;
        node->prev = head;
        head->next->prev = node;
        head->next = node;
    }

    void removeNode(Node* node) {
        node->prev->next = node->next;
        node->next->prev = node->prev;
    }

    void moveToFront(Node* node) {
        removeNode(node);
        insertAtFront(node);
    }

public:
    LRUCache(int cap) : capacity(cap) {
        head = new Node(-1, -1);
        tail = new Node(-1, -1);
        head->next = tail;
        tail->prev = head;
    }

    int get(int key) {
        if (cache.find(key) == cache.end()) {
            return -1;
        }
        Node* node = cache[key];
        moveToFront(node);
        return node->value;
    }

    void put(int key, int value) {
        if (cache.find(key) != cache.end()) {
            Node* existing = cache[key];
            existing->value = value;
            moveToFront(existing);
            return;
        }
        if ((int)cache.size() == capacity) {
            Node* lru = tail->prev;
            removeNode(lru);
            cache.erase(lru->key);
            delete lru;
        }
        Node* node = new Node(key, value);
        cache[key] = node;
        insertAtFront(node);
    }
};

class RandomizedSet {
private:
    vector<int> values;
    unordered_map<int, int> indexOf;
    mt19937 rng{random_device{}()};

public:
    bool insert(int val) {
        if (indexOf.count(val)) {
            return false;
        }
        indexOf[val] = values.size();
        values.push_back(val);
        return true;
    }

    bool remove(int val) {
        if (!indexOf.count(val)) {
            return false;
        }
        int idx = indexOf[val];
        int lastVal = values.back();
        values[idx] = lastVal;
        indexOf[lastVal] = idx;
        values.pop_back();
        indexOf.erase(val);
        return true;
    }

    int getRandom() {
        uniform_int_distribution<int> pick(0, (int)values.size() - 1);
        int idx = pick(rng);
        return values[idx];
    }
};

int main() {
    LRUCache lru(2);
    lru.put(1, 1);
    lru.put(2, 2);
    cout << "get(1) = " << lru.get(1) << endl;
    lru.put(3, 3);
    cout << "get(2) = " << lru.get(2) << endl;
    lru.put(4, 4);
    cout << "get(1) = " << lru.get(1) << endl;
    cout << "get(3) = " << lru.get(3) << endl;
    cout << "get(4) = " << lru.get(4) << endl;

    RandomizedSet rs;
    cout << boolalpha;
    cout << "insert(5) = " << rs.insert(5) << endl;
    cout << "insert(8) = " << rs.insert(8) << endl;
    cout << "insert(3) = " << rs.insert(3) << endl;
    cout << "insert(9) = " << rs.insert(9) << endl;
    cout << "insert(8) = " << rs.insert(8) << endl;
    cout << "remove(8) = " << rs.remove(8) << endl;
    cout << "remove(3) = " << rs.remove(3) << endl;
    cout << "remove(7) = " << rs.remove(7) << endl;
    cout << "getRandom() = " << rs.getRandom() << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        LRUCache lru = new LRUCache(2);
        lru.put(1, 1);
        lru.put(2, 2);
        System.out.println("get(1) = " + lru.get(1));
        lru.put(3, 3);
        System.out.println("get(2) = " + lru.get(2));
        lru.put(4, 4);
        System.out.println("get(1) = " + lru.get(1));
        System.out.println("get(3) = " + lru.get(3));
        System.out.println("get(4) = " + lru.get(4));

        RandomizedSet rs = new RandomizedSet();
        System.out.println("insert(5) = " + rs.insert(5));
        System.out.println("insert(8) = " + rs.insert(8));
        System.out.println("insert(3) = " + rs.insert(3));
        System.out.println("insert(9) = " + rs.insert(9));
        System.out.println("insert(8) = " + rs.insert(8));
        System.out.println("remove(8) = " + rs.remove(8));
        System.out.println("remove(3) = " + rs.remove(3));
        System.out.println("remove(7) = " + rs.remove(7));
        System.out.println("getRandom() = " + rs.getRandom());
    }
}

class LRUCache {
    private static class Node {
        int key, value;
        Node prev;
        Node next;

        Node(int k, int v) {
            key = k;
            value = v;
        }
    }

    private int capacity;
    private Map<Integer, Node> cache = new HashMap<>();
    private Node head;
    private Node tail;

    private void insertAtFront(Node node) {
        node.next = head.next;
        node.prev = head;
        head.next.prev = node;
        head.next = node;
    }

    private void removeNode(Node node) {
        node.prev.next = node.next;
        node.next.prev = node.prev;
    }

    private void moveToFront(Node node) {
        removeNode(node);
        insertAtFront(node);
    }

    LRUCache(int cap) {
        capacity = cap;
        head = new Node(-1, -1);
        tail = new Node(-1, -1);
        head.next = tail;
        tail.prev = head;
    }

    int get(int key) {
        if (!cache.containsKey(key)) {
            return -1;
        }
        Node node = cache.get(key);
        moveToFront(node);
        return node.value;
    }

    void put(int key, int value) {
        if (cache.containsKey(key)) {
            Node existing = cache.get(key);
            existing.value = value;
            moveToFront(existing);
            return;
        }
        if (cache.size() == capacity) {
            Node lru = tail.prev;
            removeNode(lru);
            cache.remove(lru.key);
        }
        Node node = new Node(key, value);
        cache.put(key, node);
        insertAtFront(node);
    }
}

class RandomizedSet {
    private List<Integer> values = new ArrayList<>();
    private Map<Integer, Integer> indexOf = new HashMap<>();
    private Random random = new Random();

    boolean insert(int val) {
        if (indexOf.containsKey(val)) {
            return false;
        }
        indexOf.put(val, values.size());
        values.add(val);
        return true;
    }

    boolean remove(int val) {
        if (!indexOf.containsKey(val)) {
            return false;
        }
        int idx = indexOf.get(val);
        int lastVal = values.get(values.size() - 1);
        values.set(idx, lastVal);
        indexOf.put(lastVal, idx);
        values.remove(values.size() - 1);
        indexOf.remove(val);
        return true;
    }

    int getRandom() {
        int idx = random.nextInt(values.size());
        return values.get(idx);
    }
}

```

**python**

```python
import random


class Node:
    def __init__(self, key, value):
        self.key = key
        self.value = value
        self.prev = None
        self.next = None


class LRUCache:
    def __init__(self, capacity):
        self.capacity = capacity
        self.cache = {}
        self.head = Node(-1, -1)
        self.tail = Node(-1, -1)
        self.head.next = self.tail
        self.tail.prev = self.head

    def insert_at_front(self, node):
        node.next = self.head.next
        node.prev = self.head
        self.head.next.prev = node
        self.head.next = node

    def remove_node(self, node):
        node.prev.next = node.next
        node.next.prev = node.prev

    def move_to_front(self, node):
        self.remove_node(node)
        self.insert_at_front(node)

    def get(self, key):
        if key not in self.cache:
            return -1
        node = self.cache[key]
        self.move_to_front(node)
        return node.value

    def put(self, key, value):
        if key in self.cache:
            existing = self.cache[key]
            existing.value = value
            self.move_to_front(existing)
            return
        if len(self.cache) == self.capacity:
            lru = self.tail.prev
            self.remove_node(lru)
            del self.cache[lru.key]
        node = Node(key, value)
        self.cache[key] = node
        self.insert_at_front(node)


class RandomizedSet:
    def __init__(self):
        self.values = []
        self.index_of = {}

    def insert(self, val):
        if val in self.index_of:
            return False
        self.index_of[val] = len(self.values)
        self.values.append(val)
        return True

    def remove(self, val):
        if val not in self.index_of:
            return False
        idx = self.index_of[val]
        last_val = self.values[-1]
        self.values[idx] = last_val
        self.index_of[last_val] = idx
        self.values.pop()
        del self.index_of[val]
        return True

    def get_random(self):
        idx = random.randrange(len(self.values))
        return self.values[idx]


if __name__ == "__main__":
    lru = LRUCache(2)
    lru.put(1, 1)
    lru.put(2, 2)
    print("get(1) =", lru.get(1))
    lru.put(3, 3)
    print("get(2) =", lru.get(2))
    lru.put(4, 4)
    print("get(1) =", lru.get(1))
    print("get(3) =", lru.get(3))
    print("get(4) =", lru.get(4))

    rs = RandomizedSet()
    print("insert(5) =", str(rs.insert(5)).lower())
    print("insert(8) =", str(rs.insert(8)).lower())
    print("insert(3) =", str(rs.insert(3)).lower())
    print("insert(9) =", str(rs.insert(9)).lower())
    print("insert(8) =", str(rs.insert(8)).lower())
    print("remove(8) =", str(rs.remove(8)).lower())
    print("remove(3) =", str(rs.remove(3)).lower())
    print("remove(7) =", str(rs.remove(7)).lower())
    print("getRandom() =", rs.get_random())
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class LRUCache
{
    private class Node
    {
        public int Key;
        public int Value;
        public Node Prev;
        public Node Next;

        public Node(int key, int value)
        {
            Key = key;
            Value = value;
        }
    }

    private int capacity;
    private Dictionary<int, Node> cache = new Dictionary<int, Node>();
    private Node head;
    private Node tail;

    private void InsertAtFront(Node node)
    {
        node.Next = head.Next;
        node.Prev = head;
        head.Next.Prev = node;
        head.Next = node;
    }

    private void RemoveNode(Node node)
    {
        node.Prev.Next = node.Next;
        node.Next.Prev = node.Prev;
    }

    private void MoveToFront(Node node)
    {
        RemoveNode(node);
        InsertAtFront(node);
    }

    public LRUCache(int cap)
    {
        capacity = cap;
        head = new Node(-1, -1);
        tail = new Node(-1, -1);
        head.Next = tail;
        tail.Prev = head;
    }

    public int Get(int key)
    {
        if (!cache.ContainsKey(key))
        {
            return -1;
        }
        Node node = cache[key];
        MoveToFront(node);
        return node.Value;
    }

    public void Put(int key, int value)
    {
        if (cache.ContainsKey(key))
        {
            Node existing = cache[key];
            existing.Value = value;
            MoveToFront(existing);
            return;
        }
        if (cache.Count == capacity)
        {
            Node lru = tail.Prev;
            RemoveNode(lru);
            cache.Remove(lru.Key);
        }
        Node node = new Node(key, value);
        cache[key] = node;
        InsertAtFront(node);
    }
}

public class RandomizedSet
{
    private List<int> values = new List<int>();
    private Dictionary<int, int> indexOf = new Dictionary<int, int>();
    private Random random = new Random();

    public bool Insert(int val)
    {
        if (indexOf.ContainsKey(val))
        {
            return false;
        }
        indexOf[val] = values.Count;
        values.Add(val);
        return true;
    }

    public bool Remove(int val)
    {
        if (!indexOf.ContainsKey(val))
        {
            return false;
        }
        int idx = indexOf[val];
        int lastVal = values[values.Count - 1];
        values[idx] = lastVal;
        indexOf[lastVal] = idx;
        values.RemoveAt(values.Count - 1);
        indexOf.Remove(val);
        return true;
    }

    public int GetRandom()
    {
        int idx = random.Next(values.Count);
        return values[idx];
    }
}

public class Program
{
    static void Main()
    {
        LRUCache lru = new LRUCache(2);
        lru.Put(1, 1);
        lru.Put(2, 2);
        Console.WriteLine("get(1) = " + lru.Get(1));
        lru.Put(3, 3);
        Console.WriteLine("get(2) = " + lru.Get(2));
        lru.Put(4, 4);
        Console.WriteLine("get(1) = " + lru.Get(1));
        Console.WriteLine("get(3) = " + lru.Get(3));
        Console.WriteLine("get(4) = " + lru.Get(4));

        RandomizedSet rs = new RandomizedSet();
        Console.WriteLine("insert(5) = " + rs.Insert(5).ToString().ToLower());
        Console.WriteLine("insert(8) = " + rs.Insert(8).ToString().ToLower());
        Console.WriteLine("insert(3) = " + rs.Insert(3).ToString().ToLower());
        Console.WriteLine("insert(9) = " + rs.Insert(9).ToString().ToLower());
        Console.WriteLine("insert(8) = " + rs.Insert(8).ToString().ToLower());
        Console.WriteLine("remove(8) = " + rs.Remove(8).ToString().ToLower());
        Console.WriteLine("remove(3) = " + rs.Remove(3).ToString().ToLower());
        Console.WriteLine("remove(7) = " + rs.Remove(7).ToString().ToLower());
        Console.WriteLine("getRandom() = " + rs.GetRandom());
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math/rand"
)

type Node struct {
	key, value int
	prev, next *Node
}

type LRUCache struct {
	capacity int
	cache    map[int]*Node
	head     *Node
	tail     *Node
}

func NewLRUCache(capacity int) *LRUCache {
	head := &Node{key: -1, value: -1}
	tail := &Node{key: -1, value: -1}
	head.next = tail
	tail.prev = head
	return &LRUCache{capacity: capacity, cache: map[int]*Node{}, head: head, tail: tail}
}

func (c *LRUCache) insertAtFront(node *Node) {
	node.next = c.head.next
	node.prev = c.head
	c.head.next.prev = node
	c.head.next = node
}

func (c *LRUCache) removeNode(node *Node) {
	node.prev.next = node.next
	node.next.prev = node.prev
}

func (c *LRUCache) moveToFront(node *Node) {
	c.removeNode(node)
	c.insertAtFront(node)
}

func (c *LRUCache) Get(key int) int {
	node, ok := c.cache[key]
	if !ok {
		return -1
	}
	c.moveToFront(node)
	return node.value
}

func (c *LRUCache) Put(key, value int) {
	if existing, ok := c.cache[key]; ok {
		existing.value = value
		c.moveToFront(existing)
		return
	}
	if len(c.cache) == c.capacity {
		lru := c.tail.prev
		c.removeNode(lru)
		delete(c.cache, lru.key)
	}
	node := &Node{key: key, value: value}
	c.cache[key] = node
	c.insertAtFront(node)
}

type RandomizedSet struct {
	values  []int
	indexOf map[int]int
}

func NewRandomizedSet() *RandomizedSet {
	return &RandomizedSet{indexOf: map[int]int{}}
}

func (s *RandomizedSet) Insert(val int) bool {
	if _, ok := s.indexOf[val]; ok {
		return false
	}
	s.indexOf[val] = len(s.values)
	s.values = append(s.values, val)
	return true
}

func (s *RandomizedSet) Remove(val int) bool {
	idx, ok := s.indexOf[val]
	if !ok {
		return false
	}
	lastVal := s.values[len(s.values)-1]
	s.values[idx] = lastVal
	s.indexOf[lastVal] = idx
	s.values = s.values[:len(s.values)-1]
	delete(s.indexOf, val)
	return true
}

func (s *RandomizedSet) GetRandom() int {
	idx := rand.Intn(len(s.values))
	return s.values[idx]
}

func main() {
	lru := NewLRUCache(2)
	lru.Put(1, 1)
	lru.Put(2, 2)
	fmt.Println("get(1) =", lru.Get(1))
	lru.Put(3, 3)
	fmt.Println("get(2) =", lru.Get(2))
	lru.Put(4, 4)
	fmt.Println("get(1) =", lru.Get(1))
	fmt.Println("get(3) =", lru.Get(3))
	fmt.Println("get(4) =", lru.Get(4))

	rs := NewRandomizedSet()
	fmt.Println("insert(5) =", rs.Insert(5))
	fmt.Println("insert(8) =", rs.Insert(8))
	fmt.Println("insert(3) =", rs.Insert(3))
	fmt.Println("insert(9) =", rs.Insert(9))
	fmt.Println("insert(8) =", rs.Insert(8))
	fmt.Println("remove(8) =", rs.Remove(8))
	fmt.Println("remove(3) =", rs.Remove(3))
	fmt.Println("remove(7) =", rs.Remove(7))
	fmt.Println("getRandom() =", rs.GetRandom())
}
```

- `Node` stores its `key` as well as its `value`, so eviction knows which map entry to erase.
- The constructor links `head` and `tail` to each other. Real nodes always live between them.
- `insertAtFront` changes four pointers and `removeNode` changes two, so both are O(1). `moveToFront` is just the two together.
- In `put`, an existing key only gets its value updated and moved to the front. A new key first evicts `tail.prev` when the map size equals `capacity`.
- In `remove`, `values[idx] = lastVal` and `indexOf[lastVal] = idx` fill the hole before the last cell is popped and `val` is erased.
- `getRandom` draws a uniform index from 0 to size − 1. The C++ version uses `mt19937` with `uniform_int_distribution` instead of `rand() % size`, because that older way is slightly biased.
- `main` replays the calls from sections 10 and 11. The LRU reads print 1, -1, -1, 3, 4, the same as the dry run.

## 13. Time and Space Complexity

Each design does a fixed number of steps per operation in each of its structures.

| Design | Time per operation | Space | Why |
|---|---|---|---|
| LRU Cache | get and put O(1) | O(capacity) | One map access and a few pointer changes |
| Insert Delete GetRandom | insert, remove, getRandom O(1) | O(n) | One map access and one array access at the end |
| Two heaps median | addNum O(log n), findMedian O(1) | O(n) | A few heap pushes and pops. The median reads the tops |
| Min Stack | push, pop, getMin O(1) | O(n) | Each call touches only the two tops |
| Sliding window maximum | O(n) total, O(1) amortized per index | O(k) | Each index enters and leaves the deque at most once |

Hash map operations are O(1) **on average**. In the rare worst case many keys collide in the same bucket, and then a single lookup can take O(n). So LRU Cache and Insert Delete GetRandom are O(1) on average. That is what interviewers expect.

**Amortized** O(1) means some steps do more work, but the total over the whole run is O(n). The deque can pop several values at once, as it did at i = 4. Yet each index is popped at most once over the whole run.

The Min Stack helper can hold up to n values. This happens when every push is a new minimum. So its extra space is O(n).

## 14. Common Mistakes

Most bugs in design problems live in the gaps between the structures, not inside one structure.

- **Updating one structure but not its partner.** Evicting the LRU node from the list but forgetting to erase its key leaves the map pointing at a dead node. Fix: for every operation, list every structure it must change and check each one.
- **Not storing the key inside the node.** At eviction you hold only the node, so you cannot find its map entry. Fix: keep `key` and `value` in every node.
- **Using a singly linked list.** Without a `prev` pointer, unlinking a node needs an O(n) walk to find the node before it. Fix: use a doubly linked list with `head` and `tail` sentinels.
- **Erasing before fixing the moved value in swap and pop.** If the removed value is the last one, erasing first and then writing `indexOf[lastVal]` puts it back. Fix: update `indexOf[lastVal]` first, then erase `val`.
- **Pushing only strictly smaller values onto the min stack.** Duplicates of the minimum then break `getMin` after a pop. Fix: push when `val` ≤ the top.
- **Letting the two heaps drift apart.** Without rebalancing after every add, the tops are no longer next to the middle and the median is wrong. Fix: rebalance after every add. Also add the two tops as a double so that large values do not overflow.

## 15. When To Use It

Look for these signals in the problem statement.

- The title starts with **Design** or **Implement** and you must write a class with several methods.
- Each method comes with its own time target, often O(1) or O(log n).
- The story sounds real, such as a cache or a leaderboard. Underneath, the task is about operations on data.
- When you check each structure alone, at least one operation is too slow.

![Decision: if the problem asks for a class with several operations and no single structure meets every time target, combine structures and keep them in sync](images/data-structure-design-introduction/16-when-to-use-fe89f27c.png)

*First check for a class with several operations, then check whether one structure is enough.*

### Classic Problems

- LRU Cache, LeetCode 146 (hash map + doubly linked list, the example above)
- Insert Delete GetRandom O(1), LeetCode 380 (hash map + array, the example above)
- Min Stack, LeetCode 155 (main stack + auxiliary stack)
- Find Median from Data Stream, LeetCode 295 (two heaps)
- Sliding Window Maximum, LeetCode 239 (monotonic deque)

### Common Variations

- **LFU Cache** (LeetCode 460) evicts the least frequently used key. It needs a map from key to node and a map from each count to a doubly linked list of keys with that count. It also tracks the current minimum count.
- **Insert Delete GetRandom O(1) with duplicates** (LeetCode 381) uses the same idea. The only change is that each value maps to a set of indices.
- **All O(1) Data Structure** (LeetCode 432) uses a map from key to count plus a doubly linked list of count buckets. It gives O(1) increment, decrement, max key and min key.
- **Design Twitter** (LeetCode 355) keeps maps from user to tweets and from user to followees. A heap merges the newest tweets.
- **Design Circular Queue** (LeetCode 622) uses an array with head and tail indices that wrap around with modulo.

## 16. Key Takeaways

- A design problem gives operations and time targets, not a structure. Write them all down first.
- When no single structure meets every target, combine two or three of them. Each one covers the other's slow operation, and a pointer or an index links them.
- Hash map + doubly linked list gives O(1) lookup and O(1) reordering. This is the LRU Cache.
- Hash map + array with swap and pop gives O(1) insert, delete and random pick. Use it only when the order does not matter.
- Two heaps give a running median. An auxiliary stack gives a running minimum. A monotonic deque gives the sliding window maximum.
- Every operation must update every structure. Most bugs come from a partner structure left out of date.
- Hash map designs are O(1) on average. Heap designs cost O(log n) per insert.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Design Browser History](https://leetcode.com/problems/design-browser-history/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Data%20Structure%20Design/design-browser-history.md) |
| 2 | [Time Based Key-Value Store](https://leetcode.com/problems/time-based-key-value-store/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/time-based-key-value-store.md) |
| 3 | [Snapshot Array](https://leetcode.com/problems/snapshot-array/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Data%20Structure%20Design/snapshot-array.md) |
| 4 | [Design Twitter](https://leetcode.com/problems/design-twitter/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Data%20Structure%20Design/design-twitter.md) |
| 5 | [LRU Cache](https://leetcode.com/problems/lru-cache/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Data%20Structure%20Design/lru-cache.md) |
| 6 | [Insert Delete GetRandom O(1)](https://leetcode.com/problems/insert-delete-getrandom-o1/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Data%20Structure%20Design/insert-delete-getrandom-o1.md) |
| 7 | [Design a Food Rating System](https://leetcode.com/problems/design-a-food-rating-system/) | Medium | — |
| 8 | [Maximum Frequency Stack](https://leetcode.com/problems/maximum-frequency-stack/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/maximum-frequency-stack.md) |
