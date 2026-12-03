# Introduction to Priority Queue Design

*Heaps › Priority Queue Design*

> Learn to design solutions around a priority queue, including the K largest elements and merge K sorted lists patterns using min and max heaps

Source: https://algorithmxlr8.io/dsa-topic/heaps-priority-queue-design

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/heaps-priority-queue-design-94f3e1c13df5f0b876d9.mp4)

[![Video lesson](images/heaps-priority-queue-design/video-poster.webp)](https://media.algorithmxlr8.io/dsa/heaps-priority-queue-design-94f3e1c13df5f0b876d9.mp4)

## Introduction

A **priority queue** is a collection where you can add items in any order, but you always take out the most important item first. "Most important" can mean the smallest, the largest, the earliest deadline or any order you choose.

Think of a hospital emergency room. Patients arrive in any order, but the doctor always sees the most serious case next, not the person who came first.

Priority queues sit inside many famous algorithms: Dijkstra's shortest path, task schedulers, top K questions and merging sorted data. Interviewers love them because the right heap turns an O(n log n) or O(n × k) solution into O(n log k).

By the end you will understand why a **heap** is the standard way to build a priority queue. You will also be able to use one in any of the five languages and solve the two classic patterns: **K largest elements** and **merge K sorted lists**.

![Values 5, 1, 9, 3 are inserted in any order into a max first priority queue, and pops return 9 and then 5](images/heaps-priority-queue-design/01-overview-5cb30443.png)

*Push in any order, pop always returns the most important value first.*

## 1. The Problem It Solves

Here is the problem. We hold the numbers `5, 1, 9, 3` and new numbers keep arriving. Again and again we must take out the **largest** one.

We need three operations: **insert** (add a value), **peek** (look at the top value) and **extract** (remove the top value and return it).

### The Naive Way

An **unsorted array** makes insert easy: put the value at the end in O(1). But to find the largest we must scan all n cells, so every extract costs O(n).

A **sorted array** keeps the largest at the end, so peek and extract are O(1). But every insert must find its place and shift the bigger cells one step right. That costs O(n).

![Unsorted array with insert in O(1) but finding the largest in O(n). Sorted array with finding the largest in O(1) but insert in O(n)](images/heaps-priority-queue-design/02-naive-d815c831.png)

*Each naive array is fast at one job and slow at the other.*

### Why the Naive Way Is Slow

A real program mixes inserts and extracts. One of the two kinds costs O(n) every time it runs. With n operations the total is about **O(n²)**. For 100,000 operations that is billions of steps.

A balanced binary search tree brings every operation down to O(log n). But it needs extra work such as AVL rotations or red black colour rules to stay balanced. We want something simpler.

| Structure | Insert | Peek top | Extract top |
|---|---|---|---|
| Unsorted array | O(1) | O(n) | O(n) |
| Sorted array | O(n) | O(1) | O(1) |
| Balanced BST | O(log n) | O(log n) | O(log n) |
| **Binary heap** | **O(log n)** | **O(1)** | **O(log n)** |

## 2. The Core Idea

A priority queue only promises the top item. It never promises that the rest is sorted. So we do not need full order, only **just enough order** to keep the best item at the front.

A **binary heap** gives exactly that. It is a binary tree that follows two rules.

- **Shape rule**: the tree is a **complete binary tree**. Every level is full except maybe the last one, which fills from left to right.
- **Order rule** (the **heap property**): in a **max heap** every parent is ≥ its children. In a **min heap** every parent is ≤ its children.

![Max heap with root 9, children 3 and 5, and 1 below 3. Every parent is at least as big as its children](images/heaps-priority-queue-design/03-core-idea-747b08fa.png)

*In a max heap every parent beats its children, so the largest value sits at the root.*

> 💡 **Every parent beats its children, so the best value is always at the root.** Peek reads the root in O(1), and insert or extract repairs only one path from the root to a leaf.

Why is the root always the best? Start at any node and keep walking up from parent to parent. By the order rule the value never gets worse on the way up, and every walk ends at the root. So the root beats everything.

Why is it fast? A complete tree with n nodes has height about log₂ n. Insert and extract only move one value along one root to leaf path, so they do at most about log₂ n swaps. A heap of 1,000,000 values has height 19. So each operation needs only about 20 swaps.

## 3. How It Works

A heap is stored in a plain array, not with pointers. Read the tree level by level, left to right, and write the values into the array in that order.

![Array 9, 3, 5, 1 at indices 0 to 3. Index 0 is the root, indices 1 and 2 are its children, index 3 is the child of index 1](images/heaps-priority-queue-design/04-array-view-046f3520.png)

*The max heap 9, 3, 5, 1 as an array: index formulas replace pointers.*

For a value at index `i`, the children sit at `2i + 1` and `2i + 2`. Its parent sits at `(i − 1) / 2` rounded down.

For example, the children of index 1 (value 3) are at indices 3 and 4. Only index 3 exists, and it holds 1. The parent of index 3 is (3 − 1) / 2 = 1.

### The Three Operations

- **Peek**: return `arr[0]`. This is O(1).
- **Insert (push)**: put the new value at the end of the array, then **sift up**: while it beats its parent, swap the two. This is O(log n).
- **Extract (pop)**: save `arr[0]`, move the last value to index 0, then **sift down**: while a child beats it, swap it with the better child. This is O(log n).

### Insert 3 into the Max Heap

Pushing 5, 1 and 9 gives the array `[9, 1, 5]`. Now push 3. It goes to index 3. Its parent is index 1, which holds 1. Since 3 > 1, swap them.

3 is now at index 1. Its parent is index 0, which holds 9. Since 3 < 9, stop. The array is now `[9, 3, 5, 1]`. This is the heap in the picture.

### Extract the Top of the Max Heap

Save the top value 9. Move the last value 1 to index 0, so the array is `[1, 3, 5]`. The children of 1 are 3 and 5. The bigger child is 5 and 1 < 5, so swap them.

The array is now `[5, 3, 1]`. Value 1 sits at index 2 and has no children, so we stop. Extract returned 9 and the new top is 5. This matches the overview picture.

> **Note:** If you already have all n values, you do not need n pushes. Building a heap in one go is called **heapify**. It sifts down from the last parent up to the root and costs only O(n).

## 4. Min Heap vs Max Heap

A **min heap** keeps the smallest value on top. A **max heap** keeps the largest value on top. The same values 5, 1, 9, 3 give two different trees.

![Pushing 5, 1, 9, 3 gives a max heap with top 9 and a min heap with top 1](images/heaps-priority-queue-design/05-min-vs-max-6baa90a1.png)

*The same values give two heaps. The max heap has 9 on top and the min heap has 1.*

Every language gives you a ready heap, but the defaults differ. Learn the default of your language first.

| Language | Heap type | Default | How to get the other one |
|---|---|---|---|
| C++ | `priority_queue<int>` | max heap | `priority_queue<int, vector<int>, greater<int>>` |
| Java | `PriorityQueue<Integer>` | min heap | pass `Collections.reverseOrder()` |
| Python | `heapq` on a list | min heap | push `-x` and read `-heap[0]` |
| C# | `PriorityQueue<TElement, TPriority>` | min heap | pass a reversed `Comparer` |
| Go | `container/heap` | you write `Less` | `Less` returns `h[i] > h[j]` |

The program below pushes 5, 1, 9, 3 into a max heap and a min heap. First it prints 9, the top of the max heap. After one pop it prints the new top 5. Last it prints 1, the top of the min heap.

**cpp**

```cpp
#include <iostream>
#include <queue>
#include <vector>
using namespace std;

int main() {
    priority_queue<int> maxHeap;
    priority_queue<int, vector<int>, greater<int>> minHeap;
    for (int x : {5, 1, 9, 3}) {
        maxHeap.push(x);
        minHeap.push(x);
    }
    cout << maxHeap.top() << endl;
    maxHeap.pop();
    cout << maxHeap.top() << endl;
    cout << minHeap.top() << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        PriorityQueue<Integer> maxHeap = new PriorityQueue<>(Collections.reverseOrder());
        PriorityQueue<Integer> minHeap = new PriorityQueue<>();
        for (int x : new int[]{5, 1, 9, 3}) {
            maxHeap.offer(x);
            minHeap.offer(x);
        }
        System.out.println(maxHeap.peek());
        maxHeap.poll();
        System.out.println(maxHeap.peek());
        System.out.println(minHeap.peek());
    }
}
```

**python**

```python
import heapq


def main():
    max_heap = []
    min_heap = []
    for x in [5, 1, 9, 3]:
        heapq.heappush(max_heap, -x)
        heapq.heappush(min_heap, x)
    print(-max_heap[0])
    heapq.heappop(max_heap)
    print(-max_heap[0])
    print(min_heap[0])


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main()
    {
        var maxHeap = new PriorityQueue<int, int>(Comparer<int>.Create((a, b) => b.CompareTo(a)));
        var minHeap = new PriorityQueue<int, int>();
        foreach (int x in new[] { 5, 1, 9, 3 })
        {
            maxHeap.Enqueue(x, x);
            minHeap.Enqueue(x, x);
        }
        Console.WriteLine(maxHeap.Peek());
        maxHeap.Dequeue();
        Console.WriteLine(maxHeap.Peek());
        Console.WriteLine(minHeap.Peek());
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

type MaxHeap []int

func (h MaxHeap) Len() int           { return len(h) }
func (h MaxHeap) Less(i, j int) bool { return h[i] > h[j] }
func (h MaxHeap) Swap(i, j int)      { h[i], h[j] = h[j], h[i] }
func (h *MaxHeap) Push(x interface{})        { *h = append(*h, x.(int)) }
func (h *MaxHeap) Pop() interface{} {
	old := *h
	n := len(old)
	x := old[n-1]
	*h = old[:n-1]
	return x
}

type MinHeap []int

func (h MinHeap) Len() int           { return len(h) }
func (h MinHeap) Less(i, j int) bool { return h[i] < h[j] }
func (h MinHeap) Swap(i, j int)      { h[i], h[j] = h[j], h[i] }
func (h *MinHeap) Push(x interface{})        { *h = append(*h, x.(int)) }
func (h *MinHeap) Pop() interface{} {
	old := *h
	n := len(old)
	x := old[n-1]
	*h = old[:n-1]
	return x
}

func main() {
	maxHeap := &MaxHeap{}
	minHeap := &MinHeap{}
	for _, x := range []int{5, 1, 9, 3} {
		heap.Push(maxHeap, x)
		heap.Push(minHeap, x)
	}
	fmt.Println((*maxHeap)[0])
	heap.Pop(maxHeap)
	fmt.Println((*maxHeap)[0])
	fmt.Println((*minHeap)[0])
}
```

In C++ the full form is `priority_queue<T, Container, Compare>`: the element type, the container that stores the values (almost always `vector<T>`) and the comparator. The default comparator `less<T>` puts the largest value on top. `greater<T>` flips that, so the smallest value is on top.

The three arguments are in a fixed order, and you cannot skip the middle one. `priority_queue<int, greater<int>>` does not compile, because the second slot must be a container.

Python's `heapq` only has a min heap. To get a max heap, store `-x` instead of `x`. The smallest negative number then belongs to the largest real number. Go's `container/heap` works on any type that has `Len`, `Less`, `Swap`, `Push` and `Pop`. The `Less` method decides which value goes on top.

> 💡 **C++ `priority_queue<int>` is a max heap. Java, Python and C# give a min heap by default.**

## 5. The K Largest Pattern

The most common heap question: given `nums = [5, 2, 8, 1, 9, 3]` and `k = 3`, find the **3 largest values**. The answer is 5, 8 and 9.

Sorting all of `nums` and taking the last k values works, but it costs O(n log n) even when k is tiny. For n = 1,000,000 and k = 10 we would sort a million values to keep ten.

The trick that surprises beginners: to find the K **largest** values we use a **min heap** of size k.

The heap holds our best k candidates so far. When a new value arrives, we should throw out the weakest candidate first. That is the smallest one. A min heap keeps exactly that smallest candidate on top, ready to remove in O(log k).

![Loop that pushes num into the min heap, pops the top when the size is more than k and then moves to the next number](images/heaps-priority-queue-design/06-k-largest-loop-9ff2a04b.png)

*Push every number. Pop the smallest whenever the heap grows past k.*

- Push the next number into the min heap.
- If the heap now holds more than k values, pop the top. That removes the smallest candidate.
- After the last number the heap holds exactly the k largest values. Its top is the k-th largest.

Why is this correct? A value is popped only when k other values in the heap are at least as big as it. So a popped value can never be one of the k largest. The k values that are left are the answer.

The mirror rule works the same way: for the K **smallest** values, keep a **max heap** of size k and pop the largest whenever it grows past k.

> 💡 **K largest → min heap of size k. K smallest → max heap of size k.** The top is always the weakest candidate, the one to kick out.

> **Note:** The heap never holds more than k + 1 values, so this works on a stream that is too big to store. You only need O(k) memory.

## 6. Step by Step Example

Let us run the pattern on `nums = [5, 2, 8, 1, 9, 3]` with `k = 3`. We use a min heap, so its top is always the smallest value inside.

### Fill the heap

Push 5, then 2, then 8. The size never passes 3, so nothing is popped. When 2 arrives it sifts up above 5, because 2 < 5. The heap holds 2, 5, 8 and the top is 2.

![Min heap after pushing 5, 2, 8 with root 2 and children 5 and 8. Size 3 equals k and the top is 2](images/heaps-priority-queue-design/07-trace-full-4a643542.png)

*After three pushes the heap is full at size k = 3 with top 2.*

### Push 1 and Pop It

1 goes to the bottom under 5. It is smaller than 5, so they swap. It is also smaller than 2, so they swap again. Now 1 is the top. The size is 4 > 3, so we pop the top and 1 leaves at once. The heap is 2, 5, 8 again.

![Min heap after pushing 1. Root 1 is in red with children 2 and 8, and 5 sits below 2. Size 4 is more than 3 so 1 is popped](images/heaps-priority-queue-design/08-trace-1-fcda7d8e.png)

*1 rises to the top and is popped straight away.*

### Push 9 and Pop 2

9 goes to the bottom under 5. It is bigger than 5, so it stays there. The size is 4 > 3, so pop the top, which is 2. The value 9 has pushed out the weakest candidate 2. The heap holds 5, 8, 9 and the top is 5.

![Min heap after pushing 9. Root 2 in red is popped and 9 in blue sits under 5. The heap becomes 5, 8, 9](images/heaps-priority-queue-design/09-trace-9-606abb49.png)

*When 9 arrives the smallest candidate 2 is popped and 9 takes its place.*

### Push 3 and Pop It

3 goes to the bottom under 9. It is smaller than 9 and then smaller than 5, so it sifts up to the top. The size is 4 > 3, so we pop the top and 3 leaves at once. The heap still holds 5, 8, 9.

![Final min heap with root 5 and children 9 and 8, all in red as the answer 5, 8, 9](images/heaps-priority-queue-design/10-trace-final-4e2e6f8c.png)

*3 is popped at once, so 5, 8, 9 is the answer.*

| Step | Push | Size after push | Popped | Heap holds | Top |
|---|---|---|---|---|---|
| 1 | 5 | 1 | none | 5 | 5 |
| 2 | 2 | 2 | none | 2, 5 | 2 |
| 3 | 8 | 3 | none | 2, 5, 8 | 2 |
| 4 | 1 | 4 | 1 | 2, 5, 8 | 2 |
| 5 | 9 | 4 | 2 | 5, 8, 9 | 5 |
| 6 | 3 | 4 | 3 | 5, 8, 9 | 5 |

The 3 largest values are **5, 8 and 9**. The top value 5 is the 3rd largest. It is also the answer to "find the k-th largest element".

If we now pop the heap until it is empty, the values come out smallest first: 5, 8, 9. That is the order the code below returns.

## 7. Merge K Sorted Lists

Now the second classic pattern. We have k = 3 sorted lists: `L0 = [1, 4, 7]`, `L1 = [2, 3, 8]` and `L2 = [5, 6]`. We want one sorted list of all n = 8 values.

Joining the lists and sorting costs O(n log n) and ignores that each list is already sorted. Merging them two at a time costs **O(n × k)**, because every merge walks the whole growing result again. Checking all k list heads for every output value costs O(k) per value. That is also O(n × k) in total.

Here is the key idea. The next output value is always the smallest of the k current list heads. If we keep those k heads in a min heap, we can remove the smallest and add the next head in O(log k) each. That beats scanning all k heads in O(k).

- Push the first value of every list that is not empty into a min heap.
- Pop the smallest entry. It is the next value of the output.
- If the list it came from has another value, push that next value.
- Repeat until the heap is empty.

![Push the head of every list into a min heap, pop the smallest into the output, push the next value from the same list back into the heap](images/heaps-priority-queue-design/11-merge-loop-b0c8e642.png)

*Pop the smallest head, then refill the heap from the same list.*

Each heap entry stores three things: the value, `listIndex` (which list it came from) and `index` (its position in that list). Without them we would not know which value to push next.

### Push the head of every list

Push 1 from L0, 2 from L1 and 5 from L2. The top is 1. The output is still empty.

![Min heap with root 1 from L0 and children 2 from L1 and 5 from L2. The output is empty](images/heaps-priority-queue-design/12-merge-start-b0fe78c0.png)

*We start with one head from each list. The top is 1.*

### Pop and refill three times

Pop 1 from L0 and push the next value of L0, which is 4. Pop 2 from L1 and push 3 from L1. Pop 3 from L1 and push 8 from L1. The output is 1, 2, 3 and the heap holds 4, 5, 8.

![After three pops the min heap has root 4 from L0 with children 5 from L2 and 8 from L1. The output is 1, 2, 3](images/heaps-priority-queue-design/13-merge-step3-9128ad37.png)

*After three pops the output is 1, 2, 3. The next value to come out is 4.*

| Step | Pop | Push next | Heap after | Output |
|---|---|---|---|---|
| 1 | 1 from L0 | 4 from L0 | 2, 4, 5 | 1 |
| 2 | 2 from L1 | 3 from L1 | 3, 4, 5 | 1, 2 |
| 3 | 3 from L1 | 8 from L1 | 4, 5, 8 | 1, 2, 3 |
| 4 | 4 from L0 | 7 from L0 | 5, 7, 8 | 1 to 4 |
| 5 | 5 from L2 | 6 from L2 | 6, 7, 8 | 1 to 5 |
| 6 | 6 from L2 | none (L2 is done) | 7, 8 | 1 to 6 |
| 7 | 7 from L0 | none (L0 is done) | 8 | 1 to 7 |
| 8 | 8 from L1 | none (L1 is done) | empty | 1 to 8 |

The output is **1, 2, 3, 4, 5, 6, 7, 8**. The heap never held more than 3 entries, one per list that still had values.

> 💡 **The heap holds at most one entry per list.** Pop the smallest, then push the next value from the same list.

## 8. Code Implementation

`kLargest` returns the k largest values of `nums`, smallest first. `mergeKSorted` takes k sorted lists and returns one sorted list with all their values. Empty lists are skipped. The `main` function runs both on the examples from the dry runs and prints the results.

C# uses PascalCase names and the built in `PriorityQueue` (.NET 6 or newer). It takes each element together with its priority. Python uses snake_case names and calls the loop variables `lst` and `nxt`, because `list` and `next` are built in functions there. Go needs one small heap type per element type, here `IntHeap` and `NodeHeap`.

**cpp**

```cpp
#include <iostream>
#include <queue>
#include <string>
#include <vector>
using namespace std;

struct Node {
    int val;
    int listIndex;
    int index;
};

struct Compare {
    bool operator()(const Node& a, const Node& b) const {
        return a.val > b.val;
    }
};

vector<int> kLargest(const vector<int>& nums, int k) {
    priority_queue<int, vector<int>, greater<int>> minHeap;
    for (int num : nums) {
        minHeap.push(num);
        if ((int)minHeap.size() > k) {
            minHeap.pop();
        }
    }
    vector<int> result;
    while (!minHeap.empty()) {
        result.push_back(minHeap.top());
        minHeap.pop();
    }
    return result;
}

vector<int> mergeKSorted(const vector<vector<int>>& lists) {
    priority_queue<Node, vector<Node>, Compare> minHeap;
    for (int i = 0; i < (int)lists.size(); i++) {
        if (!lists[i].empty()) {
            minHeap.push({lists[i][0], i, 0});
        }
    }
    vector<int> result;
    while (!minHeap.empty()) {
        Node node = minHeap.top();
        minHeap.pop();
        result.push_back(node.val);
        int next = node.index + 1;
        if (next < (int)lists[node.listIndex].size()) {
            minHeap.push({lists[node.listIndex][next], node.listIndex, next});
        }
    }
    return result;
}

int main() {
    auto show = [](const vector<int>& values) {
        string text = "[";
        for (int i = 0; i < (int)values.size(); i++) {
            if (i > 0) {
                text += ", ";
            }
            text += to_string(values[i]);
        }
        cout << text << "]" << endl;
    };
    show(kLargest({5, 2, 8, 1, 9, 3}, 3));
    show(mergeKSorted({{1, 4, 7}, {2, 3, 8}, {5, 6}}));
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static class Node {
        int val;
        int listIndex;
        int index;

        Node(int val, int listIndex, int index) {
            this.val = val;
            this.listIndex = listIndex;
            this.index = index;
        }
    }

    static List<Integer> kLargest(int[] nums, int k) {
        PriorityQueue<Integer> minHeap = new PriorityQueue<>();
        for (int num : nums) {
            minHeap.offer(num);
            if (minHeap.size() > k) {
                minHeap.poll();
            }
        }
        List<Integer> result = new ArrayList<>();
        while (!minHeap.isEmpty()) {
            result.add(minHeap.poll());
        }
        return result;
    }

    static List<Integer> mergeKSorted(int[][] lists) {
        PriorityQueue<Node> minHeap = new PriorityQueue<>((a, b) -> Integer.compare(a.val, b.val));
        for (int i = 0; i < lists.length; i++) {
            if (lists[i].length > 0) {
                minHeap.offer(new Node(lists[i][0], i, 0));
            }
        }
        List<Integer> result = new ArrayList<>();
        while (!minHeap.isEmpty()) {
            Node node = minHeap.poll();
            result.add(node.val);
            int next = node.index + 1;
            if (next < lists[node.listIndex].length) {
                minHeap.offer(new Node(lists[node.listIndex][next], node.listIndex, next));
            }
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println(kLargest(new int[]{5, 2, 8, 1, 9, 3}, 3));
        System.out.println(mergeKSorted(new int[][]{{1, 4, 7}, {2, 3, 8}, {5, 6}}));
    }
}
```

**python**

```python
import heapq


def k_largest(nums, k):
    min_heap = []
    for num in nums:
        heapq.heappush(min_heap, num)
        if len(min_heap) > k:
            heapq.heappop(min_heap)
    result = []
    while min_heap:
        result.append(heapq.heappop(min_heap))
    return result


def merge_k_sorted(lists):
    min_heap = []
    for i, lst in enumerate(lists):
        if lst:
            heapq.heappush(min_heap, (lst[0], i, 0))
    result = []
    while min_heap:
        val, list_index, index = heapq.heappop(min_heap)
        result.append(val)
        nxt = index + 1
        if nxt < len(lists[list_index]):
            heapq.heappush(min_heap, (lists[list_index][nxt], list_index, nxt))
    return result


if __name__ == "__main__":
    print(k_largest([5, 2, 8, 1, 9, 3], 3))
    print(merge_k_sorted([[1, 4, 7], [2, 3, 8], [5, 6]]))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static List<int> KLargest(int[] nums, int k)
    {
        var minHeap = new PriorityQueue<int, int>();
        foreach (int num in nums)
        {
            minHeap.Enqueue(num, num);
            if (minHeap.Count > k)
            {
                minHeap.Dequeue();
            }
        }
        var result = new List<int>();
        while (minHeap.Count > 0)
        {
            result.Add(minHeap.Dequeue());
        }
        return result;
    }

    public static List<int> MergeKSorted(int[][] lists)
    {
        var minHeap = new PriorityQueue<(int val, int listIndex, int index), int>();
        for (int i = 0; i < lists.Length; i++)
        {
            if (lists[i].Length > 0)
            {
                minHeap.Enqueue((lists[i][0], i, 0), lists[i][0]);
            }
        }
        var result = new List<int>();
        while (minHeap.Count > 0)
        {
            var node = minHeap.Dequeue();
            result.Add(node.val);
            int next = node.index + 1;
            if (next < lists[node.listIndex].Length)
            {
                int val = lists[node.listIndex][next];
                minHeap.Enqueue((val, node.listIndex, next), val);
            }
        }
        return result;
    }

    public static void Main()
    {
        var largest = KLargest(new[] { 5, 2, 8, 1, 9, 3 }, 3);
        Console.WriteLine("[" + string.Join(", ", largest) + "]");
        var lists = new int[][]
        {
            new[] { 1, 4, 7 },
            new[] { 2, 3, 8 },
            new[] { 5, 6 }
        };
        var merged = MergeKSorted(lists);
        Console.WriteLine("[" + string.Join(", ", merged) + "]");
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

type IntHeap []int

func (h IntHeap) Len() int           { return len(h) }
func (h IntHeap) Less(i, j int) bool { return h[i] < h[j] }
func (h IntHeap) Swap(i, j int)      { h[i], h[j] = h[j], h[i] }
func (h *IntHeap) Push(x interface{})        { *h = append(*h, x.(int)) }
func (h *IntHeap) Pop() interface{} {
	old := *h
	n := len(old)
	x := old[n-1]
	*h = old[:n-1]
	return x
}

type Node struct {
	val       int
	listIndex int
	index     int
}

type NodeHeap []Node

func (h NodeHeap) Len() int           { return len(h) }
func (h NodeHeap) Less(i, j int) bool { return h[i].val < h[j].val }
func (h NodeHeap) Swap(i, j int)      { h[i], h[j] = h[j], h[i] }
func (h *NodeHeap) Push(x interface{})        { *h = append(*h, x.(Node)) }
func (h *NodeHeap) Pop() interface{} {
	old := *h
	n := len(old)
	x := old[n-1]
	*h = old[:n-1]
	return x
}

func kLargest(nums []int, k int) []int {
	minHeap := &IntHeap{}
	for _, num := range nums {
		heap.Push(minHeap, num)
		if minHeap.Len() > k {
			heap.Pop(minHeap)
		}
	}
	result := []int{}
	for minHeap.Len() > 0 {
		result = append(result, heap.Pop(minHeap).(int))
	}
	return result
}

func mergeKSorted(lists [][]int) []int {
	minHeap := &NodeHeap{}
	for i, list := range lists {
		if len(list) > 0 {
			heap.Push(minHeap, Node{list[0], i, 0})
		}
	}
	result := []int{}
	for minHeap.Len() > 0 {
		node := heap.Pop(minHeap).(Node)
		result = append(result, node.val)
		next := node.index + 1
		if next < len(lists[node.listIndex]) {
			heap.Push(minHeap, Node{lists[node.listIndex][next], node.listIndex, next})
		}
	}
	return result
}

func main() {
	largest := kLargest([]int{5, 2, 8, 1, 9, 3}, 3)
	fmt.Println(strings.ReplaceAll(fmt.Sprint(largest), " ", ", "))
	merged := mergeKSorted([][]int{{1, 4, 7}, {2, 3, 8}, {5, 6}})
	fmt.Println(strings.ReplaceAll(fmt.Sprint(merged), " ", ", "))
}
```

- `minHeap` in `kLargest` is a min heap, because we want the k largest and must remove the smallest candidate fast.
- After each push, `if size > k` pops the top. So the heap never holds more than k + 1 values.
- The final loop pops until the heap is empty, so the result comes out smallest first: 5, 8, 9.
- In `mergeKSorted` each `Node` keeps `val`, `listIndex` and `index`, so after a pop we know the next value is `lists[listIndex][index + 1]`.
- The C++ comparator returns `a.val > b.val`. `priority_queue` puts on top the value that is "largest" by the comparator, so reversing the comparison gives a min heap.
- Java compares with `Integer.compare`. Python compares tuples by their first field `val` and then by list number on a tie. C# passes `val` as the priority.
- `kLargest([5, 2, 8, 1, 9, 3], 3)` returns [5, 8, 9] and `mergeKSorted([[1, 4, 7], [2, 3, 8], [5, 6]])` returns [1, 2, 3, 4, 5, 6, 7, 8]. Both match the dry runs, and `main` prints exactly these two lists.

## 9. Time and Space Complexity

Every heap operation walks at most one path of the tree, and the height of a heap with m values is about log₂ m. In our patterns the heap holds at most about k values. So each operation costs O(log k), not O(log n).

| Operation or approach | Time | Space | Why |
|---|---|---|---|
| Peek | O(1) | O(1) | The top is `arr[0]` |
| Push or pop | O(log n) | O(1) | Sift along one path of height log n |
| Heapify n values | O(n) | O(1) extra | Most nodes are near the bottom and move little |
| K largest by sorting | O(n log n) | O(n) | Sorts every value |
| `kLargest` | O(n log k) | O(k) | n pushes and pops on a heap of at most k + 1 |
| Merge pairwise | O(n × k) | O(n) | Each merge walks the growing result |
| `mergeKSorted` | O(n log k) | O(k) heap | Each value is pushed once and popped once |

Why does O(n log k) matter? For n = 1,000,000 and k = 10, sorting does about n × log₂ n ≈ 20 million steps. The heap does about n × log₂ 10 ≈ 3.3 million steps. That is roughly 6 times fewer, and the gap grows as k gets smaller compared to n.

The final drain in `kLargest` adds k pops. That is O(k log k), small next to O(n log k). In `mergeKSorted` the output list itself also takes O(n) space, but the heap only takes O(k).

## 10. Common Mistakes

These are the bugs beginners hit most often with heaps. Most of them compile and run but return the wrong answer.

- **Wrong heap type for K largest.** A max heap of size k throws out the biggest values and keeps the K smallest. Fix: K largest uses a min heap, K smallest uses a max heap.
- **Thinking C++ `priority_queue<int>` is a min heap.** It is a max heap. Fix: for a min heap write `priority_queue<int, vector<int>, greater<int>>` with all three arguments.
- **Comparing by subtraction.** In Java `(a, b) -> a.val - b.val` overflows when the values are large or far apart, and the order breaks. Fix: use `Integer.compare(a.val, b.val)`.
- **Comparator in the wrong direction.** A C++ comparator for a min heap must return `a.val > b.val`, which feels backwards. Fix: push three known values and print the top before writing the rest.
- **Losing track of the list in a K way merge.** If you push only the value, you cannot find the next one. Pushing the head of an empty list reads past its end. Fix: store `listIndex` and `index`, and skip empty lists.
- **Python tuples that cannot be compared.** With `(val, node)`, two equal values make Python compare the nodes and raise a TypeError. Fix: put a number such as the list index second, like `(val, i, index)`.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for the **k largest** or **k smallest** items. It may also say **k-th largest**, **top k** or **k closest**.
- You need the **smallest or largest again and again** while new items keep arriving, for example from a stream.
- Several **sorted lists or streams** must be merged into one sorted output.
- Items are processed **by priority**: earliest deadline, shortest distance or highest frequency first.

![Decision chart. If you need the smallest or largest again and again, use a heap. For K largest or K smallest use a size K heap of the opposite type, otherwise a full priority queue with a comparator](images/heaps-priority-queue-design/14-when-to-use-02704d9e.png)

*Repeated min or max calls for a heap. A size limit of K calls for the opposite type.*

### Classic problems

- Kth Largest Element in an Array, LeetCode 215 (min heap of size k)
- Kth Largest Element in a Stream, LeetCode 703 (min heap of size k across calls)
- Top K Frequent Elements, LeetCode 347 (count, then a min heap ordered by count)
- Merge k Sorted Lists, LeetCode 23 (the K way merge above, with linked lists)
- Find Median from Data Stream, LeetCode 295 (two heaps: a max heap for the lower half, a min heap for the upper half)

## 12. Key Takeaways

- A priority queue lets you insert in any order and always take out the most important item first.
- A binary heap is a complete binary tree where every parent beats its children, stored in an array with children at 2i + 1 and 2i + 2.
- Peek is O(1). Push and pop are O(log n) because they only repair one root to leaf path. Heapify builds a heap in O(n).
- C++ `priority_queue` is a max heap by default. Java, Python and C# give a min heap. Go lets you choose with `Less`.
- For the K largest keep a min heap of size k, and for the K smallest keep a max heap of size k. Both run in O(n log k) time and O(k) space.
- To merge k sorted lists keep one entry per list in a min heap. Pop the smallest and push the next value from the same list. This runs in O(n log k).
- Spot it by phrases like top k, k-th largest or k closest. Merging sorted lists and always processing the smallest or largest next are signals too.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Kth Largest Element in a Stream](https://leetcode.com/problems/kth-largest-element-in-a-stream/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/kth-largest-element-in-a-stream.md) |
| 2 | [Design Twitter](https://leetcode.com/problems/design-twitter/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Data%20Structure%20Design/design-twitter.md) |
| 3 | [Single-Threaded CPU](https://leetcode.com/problems/single-threaded-cpu/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/single-threaded-cpu.md) |
