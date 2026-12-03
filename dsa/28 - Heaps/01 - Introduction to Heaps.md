# Introduction to Heaps

> Understand min heap, max heap, and how priority queues work

Source: https://algorithmxlr8.io/dsa-topic/heaps-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/heaps-introduction-13a39b8f00f948207b68.mp4)

[![Video lesson](images/heaps-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/heaps-introduction-13a39b8f00f948207b68.mp4)

## Introduction

A **heap** is a tree shaped data structure that always keeps the smallest value (or the largest value) at the top, so you can read it instantly.

Think of a hospital emergency room. Patients arrive all day, and the doctor always sees the most urgent one next. Nobody lines everyone up in perfect order. The staff only make sure the most urgent patient is at the front.

Heaps power **priority queues**. A priority queue is the structure that always gives you the most important item next. In interviews heaps show up in problems like the k largest elements, merging k sorted lists, task scheduling and the running median. Algorithms such as Dijkstra and heap sort use them too.

By the end of this doc you will understand how a heap works and be able to write one yourself.

![Min heap tree with 1 at the root, 3 and 2 below it, and 8, 5, 4 on the last level. Peek gives 1](images/heaps-introduction/01-overview-c0289da5.png)

*In a min heap the smallest value always sits at the top. Here it is 1.*

## 1. The Problem It Solves

Numbers keep arriving one by one. For example 5 comes first, then 1, then 8. At any moment you may be asked to **take out the smallest number**. After that you may be asked for the next smallest, and so on.

If numbers only arrive, one variable that holds the minimum so far is enough. You compare each new number with it in O(1). The trouble starts when the minimum is taken out. The variable now has no idea which number is the next smallest.

### The Naive Ways

**Unsorted list.** Adding is O(1) because you just append. But taking out the smallest needs a scan of the whole list, which is O(n).

**Sorted list.** Keep it sorted from largest to smallest. Then the smallest sits at the end and taking it out is O(1). But every new number must be slid into its correct place, and the elements after it must shift. That costs O(n).

![Unsorted list: add O(1), take min O(n). Sorted list: take min O(1), add O(n). Heap: both O(log n)](images/heaps-introduction/02-naive-53086a95.png)

*Each list makes one of the two operations slow. A heap makes both fast.*

### Why the Naive Ways Are Slow

Suppose there are 100,000 operations and each one costs up to O(n). The total is about 100,000 × 100,000 = 10 billion steps. We write this as **O(n²)**.

A heap does each add and each take min in **O(log n)**. For 100,000 items log₂ n is about 17, so the same work needs only about 1.7 million steps.

## 2. The Core Idea

A sorted list does too much work. It keeps every number in order, but we only ever ask for the smallest one.

A heap keeps a much weaker order that is cheap to repair. **Every parent is smaller than or equal to its children.** Two children of the same parent are called **siblings**. The rule says nothing about the order between siblings, or about the left side versus the right side.

![Min heap tree with the path 1, 2, 4 highlighted. Values never get smaller going down a path](images/heaps-introduction/03-core-idea-2a2e6bf2.png)

*Follow any path down and the values never get smaller, so the root is the smallest.*

> 💡 **Every parent ≤ its children, so the root is the minimum.** Keep that one rule true and you never search for the smallest value.

Why is the root always the smallest? Pick any value in the tree and walk up from it to the root. At every step you move to a parent, which is smaller than or equal to the child. So the root is smaller than or equal to every value in the tree.

Why is fixing it cheap? The tree is kept short and balanced. It is only about log₂ n levels tall. When one value is added or removed, only the values on one path from the root to the bottom can be out of place. So the repair costs O(log n).

## 3. What Is a Heap

A **binary tree** is a tree where every node has at most two children, called the **left child** and the **right child**. The node at the top is the **root**, and nodes with no children are **leaves**.

A heap is a binary tree that follows two rules at the same time.

### The Shape Property

The first rule is about shape. The tree must be a **complete binary tree**. You fill it level by level from top to bottom, and each level from left to right. You never leave a gap.

Only the last level may be partly filled, and its nodes are packed to the left. So there is always exactly one place where the next value goes.

![Complete tree with positions i=0 to i=5 holding 1, 3, 2, 8, 5, 4 and a dashed empty slot i=6 marked next](images/heaps-introduction/04-shape-d2c34cbe.png)

*Positions are filled in order 0, 1, 2, 3 and so on. The next value goes to i=6.*

### The Heap Property

The second rule is about order. In a **min heap** every parent is smaller than or equal to each of its children. This is the rule from the core idea.

Check the tree above. It has no gaps, and every parent passes the test.

- 1 ≤ 3 and 1 ≤ 2 (children of the root)
- 3 ≤ 8 and 3 ≤ 5 (children of 3)
- 2 ≤ 4 (the only child of 2)

Both rules hold, so this is a valid min heap.

> **Note:** A heap is **not sorted**. 3 sits to the left of 2 and 8 sits to the left of 5, even though 3 > 2 and 8 > 5. Only the top value is guaranteed. The others are ordered only along each path from top to bottom.

## 4. Min Heap and Max Heap

Heaps come in two mirror versions. They have the same shape rule and only flip the direction of the heap property.

In a **min heap** every parent ≤ its children, so the **smallest** value is at the root. Our example 1, 3, 2, 8, 5, 4 is a min heap with 1 on top.

In a **max heap** every parent ≥ its children, so the **largest** value is at the root. Take 9, 7, 6, 3, 5 as an example. Here 9 ≥ 7 and 9 ≥ 6. Also 7 ≥ 3 and 7 ≥ 5.

![Max heap with 9 at the root, 7 and 6 below it, and 3 and 5 as children of 7. Peek gives 9](images/heaps-introduction/05-max-heap-3cac6024.png)

*In a max heap the largest value, 9, sits at the top.*

| Type | Rule | Root holds | Default in |
|---|---|---|---|
| Min heap | parent ≤ children | smallest value | Java PriorityQueue, Python heapq |
| Max heap | parent ≥ children | largest value | C++ priority_queue |

> 💡 Same shape, opposite order. **Min heap → smallest on top. Max heap → largest on top.**

Everything in this doc is shown for a min heap. For a max heap, flip every  and every "smaller child" into "larger child".

## 5. How a Heap Is Stored

A heap looks like a tree, but it is stored in a **plain array**. There are no node objects and no pointers.

You write the values in level order. The root comes first. Then comes the second level from left to right, then the third level and so on. This is exactly the i=0, i=1, i=2 order from the shape picture. So our tree becomes `[1, 3, 2, 8, 5, 4]`.

### Index Formulas

Because the tree has no gaps, the position of every parent and child follows from simple arithmetic. For the element at index `i` the formulas are below. Indices start at 0.

- Parent → `(i − 1) / 2`, using integer division that drops the remainder
- Left child → `2i + 1`
- Right child → `2i + 2`

![Array 1, 3, 2, 8, 5, 4. Index 1 holds 3. Its parent is index 0 and its children are indices 3 and 4](images/heaps-introduction/06-array-index-8499c9d8.png)

*For index 1 the parent is index 0 and the children are indices 3 and 4.*

Check it on index 1, which holds 3. The parent is (1 − 1) / 2 = 0, which holds 1. The left child is 2 × 1 + 1 = 3, which holds 8. The right child is 2 × 1 + 2 = 4, which holds 5. This matches the tree.

Now one more check that uses integer division. Index 5 holds 4. Its parent is (5 − 1) / 2 = 2, and index 2 holds 2. That is correct. Index 2 has a left child at 5 but no right child, because 2 × 2 + 2 = 6 is not inside an array of size 6.

A child index that is not less than the array size means "no child". So index `i` is a leaf when `2i + 1 ≥ n`.

> 💡 **Parent = (i − 1) / 2, left = 2i + 1, right = 2i + 2.** The array plus these formulas is the whole tree.

Since the tree is complete, its **height** (the number of levels below the root) is log₂ n rounded down. 6 or 7 values give height 2, and a million values give height 19. This short height is what keeps every operation fast.

## 6. Insert With Sift Up

To add a value, keep both rules true. Fix the shape first and then the heap property.

- Put the new value at the end of the array. This is the next free spot in the tree, so the shape stays complete.
- Compare it with its parent. If it is smaller, swap them.
- Repeat from the new position until the value is not smaller than its parent, or it reaches the root.

Moving a value up like this is called **sift up** (also bubble up or heapify up).

Let us insert 0 into our heap `[1, 3, 2, 8, 5, 4]`.

### Place at the End

0 goes to the end at index 6, so the array is `[1, 3, 2, 8, 5, 4, 0]`. Its parent is (6 − 1) / 2 = 2, which holds 2. Since 0 < 2 the heap property is broken here, so we swap.

![0 added as the right child of 2 at index 6. 0 is smaller than its parent 2, so they swap](images/heaps-introduction/07-insert-place-422365d4.png)

*0 starts at index 6 below 2 and is smaller than its parent.*

### Swap With the Parent

After the swap 0 is at index 2. Its new parent is (2 − 1) / 2 = 0, which holds 1. Since 0 < 1 we swap again.

![0 now at index 2 under the root 1 with 4 and 2 as its children. 0 is smaller than 1, so they swap](images/heaps-introduction/08-insert-swap-1-f9cd2adf.png)

*After one swap 0 is at index 2 and is still smaller than its parent 1.*

### Reach the Root

0 is now at index 0, which is the root. It has no parent, so we stop.

![Final heap with 0 at the root and 3 and 1 below it. The last level holds 8, 5, 4, 2](images/heaps-introduction/09-insert-swap-2-4b166831.png)

*0 reached the root after 2 swaps. The heap is valid again.*

| Step | Index of 0 | Parent (index → value) | Compare | Array after the step |
|---|---|---|---|---|
| 1 | 6 | 2 → 2 | 0 < 2 so swap | 1, 3, 0, 8, 5, 4, 2 |
| 2 | 2 | 0 → 1 | 0 < 1 so swap | 0, 3, 1, 8, 5, 4, 2 |
| 3 | 0 | none | At the root so stop | 0, 3, 1, 8, 5, 4, 2 |

Why does this keep the heap valid? A swap only happens when the new value is smaller than its parent. The old parent moves down. It is still ≤ everything under it because it was already above those values.

The new value is smaller than the old parent, so it is also smaller than the old parent's other child. Every edge it touches stays correct.

The value can climb at most the height of the tree. Here that is 2 levels. So insert is **O(log n)**.

## 7. Remove the Minimum With Sift Down

The minimum is always at index 0. Taking it out leaves a hole at the top, and we fill it without breaking the shape.

- Save the root value. It is the answer.
- Move the last element of the array to the root and remove the last slot. The shape stays complete.
- Compare the moved value with its children. If the **smaller child** is smaller than it, swap with that child.
- Repeat from the new position until no child is smaller, or the value is a leaf.

Moving a value down like this is called **sift down** (also bubble down or heapify down). Reading the root without removing it is called **peek** and costs O(1).

Let us remove the minimum from the heap we just built, `[0, 3, 1, 8, 5, 4, 2]`.

### Move the Last Value to the Root

Save 0 as the answer. The last value is 2, so it moves to index 0 and the array becomes `[2, 3, 1, 8, 5, 4]`. The children of index 0 are index 1 (value 3) and index 2 (value 1). The smaller child is 1. Since 2 > 1 we swap them.

![After taking out 0 the last value 2 sits at the root with children 3 and 1. 2 is bigger than the smaller child 1, so they swap](images/heaps-introduction/10-remove-move-last-b5d0f3dc.png)

*The last value 2 moves to the root and is bigger than its smaller child 1.*

### Swap With the Smaller Child

2 is now at index 2. Its left child is index 2 × 2 + 1 = 5, which holds 4. The right child index 6 is outside the array. Since 2 < 4 we stop.

![Heap 1, 3, 2, 8, 5, 4 restored after the removal. 2 sits at index 2 with its only child 4](images/heaps-introduction/11-remove-swap-410170b9.png)

*2 stops above 4 and the heap is valid again.*

| Step | Index of 2 | Children (values) | Smaller child | Action | Array after the step |
|---|---|---|---|---|---|
| 1 | 0 | 3 and 1 | 1 | 2 > 1 so swap | 1, 3, 2, 8, 5, 4 |
| 2 | 2 | 4 only | 4 | 2 < 4 so stop | 1, 3, 2, 8, 5, 4 |

The removal returned **0**, and the heap is back to `[1, 3, 2, 8, 5, 4]` with 1 on top, ready for the next removal.

> **Note:** Always swap with the **smaller** child. If 2 had swapped with 3 instead, 3 would become the parent of 1. Since 3 > 1 that breaks the heap property.

The value can sink at most the height of the tree, so removing the minimum is **O(log n)**.

## 8. Code Implementation

`MinHeap` stores the values in a growing array called `data`. `push` adds a value with sift up. `pop` removes and returns the smallest value with sift down. `peek` returns the smallest value without removing it, and `size` returns the count.

C# uses PascalCase method names and Python uses snake_case. `pop` and `peek` assume the heap is not empty, so check `size` first. The `main` function at the bottom pushes the example values and prints what the heap gives back.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

class MinHeap {
public:
    void push(int value) {
        data.push_back(value);
        siftUp(data.size() - 1);
    }

    int pop() {
        int top = data[0];
        data[0] = data.back();
        data.pop_back();
        if (!data.empty()) {
            siftDown(0);
        }
        return top;
    }

    int peek() const {
        return data[0];
    }

    int size() const {
        return data.size();
    }

private:
    vector<int> data;

    void siftUp(int i) {
        while (i > 0) {
            int parent = (i - 1) / 2;
            if (data[i] >= data[parent]) {
                break;
            }
            swap(data[i], data[parent]);
            i = parent;
        }
    }

    void siftDown(int i) {
        int n = data.size();
        while (true) {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int smallest = i;
            if (left < n && data[left] < data[smallest]) {
                smallest = left;
            }
            if (right < n && data[right] < data[smallest]) {
                smallest = right;
            }
            if (smallest == i) {
                break;
            }
            swap(data[i], data[smallest]);
            i = smallest;
        }
    }
};

int main() {
    MinHeap heap;
    int values[] = {1, 3, 2, 8, 5, 4, 0};
    for (int value : values) {
        heap.push(value);
    }
    cout << "peek = " << heap.peek() << endl;
    cout << "pop = " << heap.pop() << endl;
    cout << "peek = " << heap.peek() << ", size = " << heap.size() << endl;
    cout << "rest:";
    while (heap.size() > 0) {
        cout << " " << heap.pop();
    }
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        MinHeap heap = new MinHeap();
        int[] values = {1, 3, 2, 8, 5, 4, 0};
        for (int value : values) {
            heap.push(value);
        }
        System.out.println("peek = " + heap.peek());
        System.out.println("pop = " + heap.pop());
        System.out.println("peek = " + heap.peek() + ", size = " + heap.size());
        StringBuilder rest = new StringBuilder("rest:");
        while (heap.size() > 0) {
            rest.append(" ").append(heap.pop());
        }
        System.out.println(rest);
    }
}

class MinHeap {
    private final List<Integer> data = new ArrayList<>();

    void push(int value) {
        data.add(value);
        siftUp(data.size() - 1);
    }

    int pop() {
        int top = data.get(0);
        data.set(0, data.get(data.size() - 1));
        data.remove(data.size() - 1);
        if (!data.isEmpty()) {
            siftDown(0);
        }
        return top;
    }

    int peek() {
        return data.get(0);
    }

    int size() {
        return data.size();
    }

    private void siftUp(int i) {
        while (i > 0) {
            int parent = (i - 1) / 2;
            if (data.get(i) >= data.get(parent)) {
                break;
            }
            Collections.swap(data, i, parent);
            i = parent;
        }
    }

    private void siftDown(int i) {
        int n = data.size();
        while (true) {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int smallest = i;
            if (left < n && data.get(left) < data.get(smallest)) {
                smallest = left;
            }
            if (right < n && data.get(right) < data.get(smallest)) {
                smallest = right;
            }
            if (smallest == i) {
                break;
            }
            Collections.swap(data, i, smallest);
            i = smallest;
        }
    }
}
```

**python**

```python
class MinHeap:
    def __init__(self):
        self.data = []

    def push(self, value):
        self.data.append(value)
        self.sift_up(len(self.data) - 1)

    def pop(self):
        top = self.data[0]
        self.data[0] = self.data[-1]
        self.data.pop()
        if self.data:
            self.sift_down(0)
        return top

    def peek(self):
        return self.data[0]

    def size(self):
        return len(self.data)

    def sift_up(self, i):
        while i > 0:
            parent = (i - 1) // 2
            if self.data[i] >= self.data[parent]:
                break
            self.data[i], self.data[parent] = self.data[parent], self.data[i]
            i = parent

    def sift_down(self, i):
        n = len(self.data)
        while True:
            left = 2 * i + 1
            right = 2 * i + 2
            smallest = i
            if left < n and self.data[left] < self.data[smallest]:
                smallest = left
            if right < n and self.data[right] < self.data[smallest]:
                smallest = right
            if smallest == i:
                break
            self.data[i], self.data[smallest] = self.data[smallest], self.data[i]
            i = smallest


if __name__ == "__main__":
    heap = MinHeap()
    for value in [1, 3, 2, 8, 5, 4, 0]:
        heap.push(value)
    print("peek =", heap.peek())
    print("pop =", heap.pop())
    print("peek = " + str(heap.peek()) + ", size = " + str(heap.size()))
    rest = []
    while heap.size() > 0:
        rest.append(str(heap.pop()))
    print("rest: " + " ".join(rest))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class MinHeap
{
    private readonly List<int> data = new List<int>();

    public void Push(int value)
    {
        data.Add(value);
        SiftUp(data.Count - 1);
    }

    public int Pop()
    {
        int top = data[0];
        data[0] = data[data.Count - 1];
        data.RemoveAt(data.Count - 1);
        if (data.Count > 0)
        {
            SiftDown(0);
        }
        return top;
    }

    public int Peek()
    {
        return data[0];
    }

    public int Size()
    {
        return data.Count;
    }

    private void SiftUp(int i)
    {
        while (i > 0)
        {
            int parent = (i - 1) / 2;
            if (data[i] >= data[parent])
            {
                break;
            }
            Swap(i, parent);
            i = parent;
        }
    }

    private void SiftDown(int i)
    {
        int n = data.Count;
        while (true)
        {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int smallest = i;
            if (left < n && data[left] < data[smallest])
            {
                smallest = left;
            }
            if (right < n && data[right] < data[smallest])
            {
                smallest = right;
            }
            if (smallest == i)
            {
                break;
            }
            Swap(i, smallest);
            i = smallest;
        }
    }

    private void Swap(int a, int b)
    {
        int temp = data[a];
        data[a] = data[b];
        data[b] = temp;
    }
}

class Program
{
    static void Main()
    {
        MinHeap heap = new MinHeap();
        int[] values = { 1, 3, 2, 8, 5, 4, 0 };
        foreach (int value in values)
        {
            heap.Push(value);
        }
        Console.WriteLine("peek = " + heap.Peek());
        Console.WriteLine("pop = " + heap.Pop());
        Console.WriteLine("peek = " + heap.Peek() + ", size = " + heap.Size());
        List<string> rest = new List<string>();
        while (heap.Size() > 0)
        {
            rest.Add(heap.Pop().ToString());
        }
        Console.WriteLine("rest: " + string.Join(" ", rest));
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

type MinHeap struct {
	data []int
}

func (h *MinHeap) push(value int) {
	h.data = append(h.data, value)
	h.siftUp(len(h.data) - 1)
}

func (h *MinHeap) pop() int {
	top := h.data[0]
	last := len(h.data) - 1
	h.data[0] = h.data[last]
	h.data = h.data[:last]
	if len(h.data) > 0 {
		h.siftDown(0)
	}
	return top
}

func (h *MinHeap) peek() int {
	return h.data[0]
}

func (h *MinHeap) size() int {
	return len(h.data)
}

func (h *MinHeap) siftUp(i int) {
	for i > 0 {
		parent := (i - 1) / 2
		if h.data[i] >= h.data[parent] {
			break
		}
		h.data[i], h.data[parent] = h.data[parent], h.data[i]
		i = parent
	}
}

func (h *MinHeap) siftDown(i int) {
	n := len(h.data)
	for {
		left := 2*i + 1
		right := 2*i + 2
		smallest := i
		if left < n && h.data[left] < h.data[smallest] {
			smallest = left
		}
		if right < n && h.data[right] < h.data[smallest] {
			smallest = right
		}
		if smallest == i {
			break
		}
		h.data[i], h.data[smallest] = h.data[smallest], h.data[i]
		i = smallest
	}
}

func main() {
	heap := &MinHeap{}
	for _, value := range []int{1, 3, 2, 8, 5, 4, 0} {
		heap.push(value)
	}
	fmt.Println("peek =", heap.peek())
	fmt.Println("pop =", heap.pop())
	fmt.Printf("peek = %d, size = %d\n", heap.peek(), heap.size())
	rest := []string{}
	for heap.size() > 0 {
		rest = append(rest, fmt.Sprint(heap.pop()))
	}
	fmt.Println("rest: " + strings.Join(rest, " "))
}
```

- `push` appends the value to fill the next free spot in the tree. Then it calls `siftUp` on the last index.
- `siftUp` computes `parent = (i − 1) / 2`. It stops as soon as the value is not smaller than its parent. Otherwise it swaps and moves `i` up.
- `pop` saves `data[0]` and copies the last element into index 0. It shrinks the array by one and calls `siftDown(0)` if anything is left.
- `siftDown` finds `smallest` among the node and its two children. It checks `left < n` and `right < n` so it never reads past the end. If the node itself is the smallest it stops. Otherwise it swaps and moves down.
- Pushing 1, 3, 2, 8, 5, 4 and then 0 gives `data = [0, 3, 1, 8, 5, 4, 2]`. `pop()` returns 0 and leaves `[1, 3, 2, 8, 5, 4]`, which is the same as the dry runs. Popping the rest gives 1, 2, 3, 4, 5, 8 in sorted order.

### Using the Built In Heap

In real code and in interviews you usually use the heap that comes with the language. This program adds 5, 1 and 8 to a min heap and prints 1. It removes that 1 and prints 5. Then it does the same with a max heap and prints 8.

**cpp**

```cpp
#include <iostream>
#include <queue>
#include <vector>
#include <functional>
using namespace std;

int main() {
    priority_queue<int, vector<int>, greater<int>> minHeap;
    minHeap.push(5);
    minHeap.push(1);
    minHeap.push(8);
    cout << minHeap.top() << endl;
    minHeap.pop();
    cout << minHeap.top() << endl;

    priority_queue<int> maxHeap;
    maxHeap.push(5);
    maxHeap.push(1);
    maxHeap.push(8);
    cout << maxHeap.top() << endl;
    return 0;
}
```

**java**

```java
import java.util.Collections;
import java.util.PriorityQueue;

public class Main {
    public static void main(String[] args) {
        PriorityQueue<Integer> minHeap = new PriorityQueue<>();
        minHeap.offer(5);
        minHeap.offer(1);
        minHeap.offer(8);
        System.out.println(minHeap.peek());
        minHeap.poll();
        System.out.println(minHeap.peek());

        PriorityQueue<Integer> maxHeap = new PriorityQueue<>(Collections.reverseOrder());
        maxHeap.offer(5);
        maxHeap.offer(1);
        maxHeap.offer(8);
        System.out.println(maxHeap.peek());
    }
}
```

**python**

```python
import heapq


def main():
    min_heap = []
    heapq.heappush(min_heap, 5)
    heapq.heappush(min_heap, 1)
    heapq.heappush(min_heap, 8)
    print(min_heap[0])
    heapq.heappop(min_heap)
    print(min_heap[0])

    max_heap = []
    heapq.heappush(max_heap, -5)
    heapq.heappush(max_heap, -1)
    heapq.heappush(max_heap, -8)
    print(-max_heap[0])


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        var minHeap = new PriorityQueue<int, int>();
        minHeap.Enqueue(5, 5);
        minHeap.Enqueue(1, 1);
        minHeap.Enqueue(8, 8);
        Console.WriteLine(minHeap.Peek());
        minHeap.Dequeue();
        Console.WriteLine(minHeap.Peek());

        var maxHeap = new PriorityQueue<int, int>(Comparer<int>.Create((a, b) => b.CompareTo(a)));
        maxHeap.Enqueue(5, 5);
        maxHeap.Enqueue(1, 1);
        maxHeap.Enqueue(8, 8);
        Console.WriteLine(maxHeap.Peek());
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

func (h *IntHeap) Push(x interface{}) {
	*h = append(*h, x.(int))
}

func (h *IntHeap) Pop() interface{} {
	old := *h
	n := len(old)
	x := old[n-1]
	*h = old[:n-1]
	return x
}

func main() {
	minHeap := &IntHeap{}
	heap.Push(minHeap, 5)
	heap.Push(minHeap, 1)
	heap.Push(minHeap, 8)
	fmt.Println((*minHeap)[0])
	heap.Pop(minHeap)
	fmt.Println((*minHeap)[0])

	maxHeap := &IntHeap{}
	heap.Push(maxHeap, -5)
	heap.Push(maxHeap, -1)
	heap.Push(maxHeap, -8)
	fmt.Println(-(*maxHeap)[0])
}
```

- C++ `priority_queue` is a **max heap** by default. Pass `greater<int>` to make it a min heap. `top()` reads the root and `pop()` removes it.
- Java `PriorityQueue` is a min heap. `offer` adds, `peek` reads and `poll` removes. `Collections.reverseOrder()` turns it into a max heap.
- Python `heapq` works on a normal list and is a min heap. `min_heap[0]` is the smallest. For a max heap, push negated values and negate again when you read.
- C# `PriorityQueue<TElement, TPriority>` (.NET 6 and later) is a min heap on the priority. A reversed comparer makes it a max heap.
- Go uses `container/heap` on any type that has `Len`, `Less`, `Swap`, `Push` and `Pop`. Always call `heap.Push` and `heap.Pop`, not the methods directly.

## 9. Time and Space Complexity

Every heap operation walks along at most one path from the root to a leaf, and the complete tree is only about log₂ n levels tall.

| Operation | Time | Space | Why |
|---|---|---|---|
| Peek (read min) | O(1) | O(1) | The minimum is always data[0] |
| Push (insert) | O(log n) | O(1) | Sift up climbs at most the height |
| Pop (remove min) | O(log n) | O(1) | Sift down sinks at most the height |
| Search any value | O(n) | O(1) | Only the root is ordered, so scan all |
| Build with n pushes | O(n log n) | O(n) | n inserts of O(log n) each |

Push and pop are O(log n) because the shape rule keeps the tree complete. A complete tree with n nodes has height log₂ n rounded down, so a path never needs more than that many swaps.

Search is O(n) because the heap only orders parents against children. A value could be in either subtree, so you may have to look at all of them.

A heap can also be built from an existing array in O(n) with a method called **heapify**. It runs sift down on every non leaf node, starting from the last one and moving back to the root. Building by n separate pushes costs O(n log n).

The heap needs O(n) space for its array. Each operation itself only uses a few index variables, so the extra space per operation is O(1).

## 10. Common Mistakes

These are the bugs beginners hit most often with heaps.

- **Thinking the array is sorted.** `[1, 3, 2, 8, 5, 4]` is a valid heap but not sorted. Fix: only `data[0]` is guaranteed, so pop repeatedly to get sorted order.
- **Using 1 based formulas on a 0 based array.** Children `2i` and `2i + 1` are for arrays that start at index 1. Fix: with index 0 at the root use `2i + 1`, `2i + 2` and `(i − 1) / 2`.
- **Swapping with the wrong child in sift down.** Swapping with the larger child puts a bigger value above a smaller one. Fix: in a min heap always swap with the smaller child.
- **Forgetting the default heap type.** C++ `priority_queue` is a max heap, while Java `PriorityQueue` and Python `heapq` are min heaps. Fix: check which one you have before you code.
- **Calling pop or peek on an empty heap.** It reads index 0 that does not exist and crashes. Fix: check `size() > 0` first.
- **Reading past the end in sift down.** Not every node has two children. Fix: check `left < n` and `right < n` before comparing.

## 11. When To Use It

Look for these signals in the problem statement.

- You need the **smallest or largest** item again and again, not just once.
- Items keep **arriving or leaving** between those questions, so sorting once is not enough.
- The question says **k largest, k smallest, kth largest** or **top k**.
- It talks about **priority**, the next task to run, the earliest deadline or the closest point.
- It asks to **merge k sorted** lists or arrays, or for a **running median**.

![Decision chart. If you need the smallest or largest again and again and items keep arriving or leaving, use a heap. If not, sort once or try another pattern](images/heaps-introduction/12-when-to-use-c82750bc.png)

*Repeated min or max on a changing set means a heap.*

### Classic Problems

- Kth Largest Element in an Array, LeetCode 215 (min heap of size k)
- Last Stone Weight, LeetCode 1046 (max heap)
- Top K Frequent Elements, LeetCode 347 (heap on counts)
- Merge k Sorted Lists, LeetCode 23 (min heap of list heads)
- Find Median from Data Stream, LeetCode 295 (one max heap and one min heap)

## 12. Key Takeaways

- A heap is a complete binary tree where every parent ≤ its children (min heap) or ≥ its children (max heap).
- Because of that rule the root is always the smallest (or largest) value, so peek is O(1).
- It is stored in a plain array: parent = (i − 1) / 2, left = 2i + 1, right = 2i + 2.
- Insert puts the value at the end and sifts it up. Remove moves the last value to the root and sifts it down, always swapping with the smaller child.
- The tree is about log₂ n levels tall, so push and pop are O(log n). The whole heap takes O(n) space.
- A heap is not sorted and searching it is O(n). Use it when you need the min or max of a changing set again and again.
