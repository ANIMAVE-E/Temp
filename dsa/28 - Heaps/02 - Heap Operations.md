# Heap Operations

*Heaps › Basic Heap Usage*

Source: https://algorithmxlr8.io/dsa-topic/heaps-basic-usage

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/heaps-basic-usage-8e546efa9f5a4999f38b.mp4)

[![Video lesson](images/heaps-basic-usage/video-poster.webp)](https://media.algorithmxlr8.io/dsa/heaps-basic-usage-8e546efa9f5a4999f38b.mp4)

## Introduction

A **heap** is a tree stored inside an array. It always keeps the smallest value (or the largest) at the top, so you can read it instantly. This doc teaches the four operations you run on it: **insert**, **extract min**, **peek** and **build heap**.

Think of a hospital emergency room. New patients keep arriving. The doctor always treats the most serious case next, not the one who came first. A heap is that waiting list, and it always knows who is next.

Heaps power priority queues, Dijkstra's shortest path, top k questions and running medians. In interviews you are expected to know how each operation works and what it costs.

By the end you will be able to run every heap operation by hand, write it in code and spot a heap problem in an interview.

![Min heap 1, 3, 2, 8, 5 drawn as a tree with indices 0 to 4. The root 1 at index 0 is the minimum](images/heaps-basic-usage/01-overview-aafed93c.png)

*In a min heap the smallest value 1 sits at the root, at index 0.*

## 1. The Problem It Solves

Suppose numbers keep arriving, for example 8, 3, 5, 1, 7, 2. Again and again you must **take out the smallest one**. New numbers can also arrive between removals.

### The Naive Ways

With an **unsorted array**, adding is cheap. You put the number at the end in O(1). But to find the smallest you must look at every element each time, which is O(n). For `[8, 3, 5, 1, 7, 2]` that is 5 comparisons just to find 1.

A **sorted array** makes the smallest easy to find, but adding is slow. Inserting 0 into `[1, 2, 3, 5, 8]` shifts all 5 elements one place to the right. That is O(n).

Removing the minimum can still be O(1). Keep the array from largest to smallest. Then the minimum sits at the end and is popped without any shifting.

| Structure | Get min | Remove min | Insert |
|---|---|---|---|
| Unsorted array | O(n) | O(n) | O(1) |
| Sorted array | O(1) | O(1) | O(n) |
| Min heap | **O(1)** | **O(log n)** | **O(log n)** |

### Why the Naive Ways Are Slow

Either way, one of the two operations costs O(n). With n = 1,000,000 numbers and n operations that is about 10¹² steps.

A heap makes both operations O(log n). For a million numbers log n is about 20, so the same work takes about 20 million steps instead of a trillion.

## 2. The Core Idea

A heap does not keep everything sorted. It keeps only one rule, called the **heap property**. In a **min heap** every parent is ≤ its children. In a **max heap** every parent is ≥ its children.

This rule is enough to put the minimum at the root. Every node is ≤ its children. So as you follow parents upward, the values never grow. That makes the root the smallest of all.

The tree is also always **complete**. Every level is full except maybe the last one, and the last level fills from left to right. A complete tree with n nodes has a height of about log n. So any path from the root to a leaf is only about log n steps long.

When we add or remove one value, only the nodes on one root to leaf path can end up out of order. Every other parent and child pair was fine before and has not changed.

In the picture a new 0 has been added at index 5. Only the blue nodes on its path up to the root can be out of order.

![Heap 1, 3, 2, 8, 5 with a new 0 at index 5. The path from index 5 to index 2 to index 0 is highlighted](images/heaps-basic-usage/02-core-idea-d4762cfd.png)

*A new value can only break the rule along its path to the root.*

> 💡 **Change one spot, then repair one path by swapping.** A path is at most the tree height long, so every repair costs O(log n).

Two repairs cover every operation. **Sift up** moves a value toward the root while it is smaller than its parent. **Sift down** moves a value toward the leaves while it is bigger than its smaller child.

## 3. How a Heap Is Stored

A heap has no node objects or pointers. We read the tree level by level from left to right and store it in a plain array. The root is `arr[0]`.

Take the heap `[1, 3, 2, 8, 5]`. Index 0 holds the root 1. Indices 1 and 2 hold the next level (3 and 2). Indices 3 and 4 hold the last level (8 and 5).

![Min heap 1, 3, 2, 8, 5 as a tree with each node labelled by its array index 0 to 4](images/heaps-basic-usage/01-overview-aafed93c.png)

*Reading the tree level by level gives the array [1, 3, 2, 8, 5].*

### Moving Between Parent and Children

Because the tree is complete, simple formulas find any relative of index `i`:

- Left child: `2 × i + 1`
- Right child: `2 × i + 2`
- Parent: `(i − 1) / 2`, rounded down

| Index i | Value | Children at | Parent at |
|---|---|---|---|
| 0 | 1 | 1 and 2 (values 3, 2) | none (it is the root) |
| 1 | 3 | 3 and 4 (values 8, 5) | 0 (value 1) |
| 2 | 2 | 5 and 6 (do not exist) | 0 (value 1) |
| 3 | 8 | 7 and 8 (do not exist) | 1 (value 3) |
| 4 | 5 | 9 and 10 (do not exist) | 1 (value 3) |

A child index ≥ n means the child does not exist. A node with no children is a **leaf**.

### Peek Reads the Root

**Peek** returns the minimum without removing it. The minimum is always at the root, so peek just returns `arr[0]` in O(1) and changes nothing. For `[1, 3, 2, 8, 5]` peek returns 1.

> **Note:** These formulas are for arrays that start at index 0. Some books start the heap at index 1, where the children are `2i` and `2i + 1` and the parent is `i / 2`. Never mix the two.

## 4. Insert and Sift Up

To **insert** a value, put it at the end of the array. That keeps the tree complete. Then **sift up**: while the value is smaller than its parent, swap them.

Let us insert 0 into the heap `[1, 3, 2, 8, 5]`. In the pictures blue is the value that moves and red is the node it is compared with when they are out of order.

### Add at the End

0 goes to index 5, so the array is `[1, 3, 2, 8, 5, 0]`. Its parent is at index (5 − 1) / 2 = 2 and holds the value 2. Since 0 < 2, swap them.

![0 added at index 5 under its parent 2 at index 2. 0 is smaller, so they swap](images/heaps-basic-usage/03-insert-add-fd91fe9d.png)

*0 lands at index 5 and is smaller than its parent 2.*

### Compare With the New Parent

After the swap the array is `[1, 3, 0, 8, 5, 2]` and 0 is at index 2. Its parent is at index (2 − 1) / 2 = 0 and holds the value 1. Since 0 < 1, swap again.

![Heap 1, 3, 0, 8, 5, 2 with 0 at index 2 and its parent 1 at the root](images/heaps-basic-usage/04-insert-swap-1-86320533.png)

*0 moved up to index 2 and is still smaller than the root 1.*

### Reach the Root

Now the array is `[0, 3, 1, 8, 5, 2]` and 0 is at index 0. The root has no parent, so we stop.

![Final heap 0, 3, 1, 8, 5, 2 with 0 at the root](images/heaps-basic-usage/05-insert-swap-2-5f41c572.png)

*0 is the new root and the new minimum.*

| Step | Array | Compare | Action |
|---|---|---|---|
| 1 | [1, 3, 2, 8, 5, 0] | 0 at i=5 with parent 2 at i=2 | 0 < 2, swap |
| 2 | [1, 3, 0, 8, 5, 2] | 0 at i=2 with parent 1 at i=0 | 0 < 1, swap |
| 3 | [0, 3, 1, 8, 5, 2] | 0 at i=0, no parent | stop |

Sift up also stops early as soon as the value is ≥ its parent. Inserting 9 instead of 0 would stop at once, because 9 ≥ its parent 2.

The value climbed 2 levels, which is the height of this 6 node tree. In the worst case insert swaps once per level, so it costs **O(log n)**.

## 5. Extract Min and Sift Down

**Extract min** removes the root and returns it. We cannot simply delete `arr[0]`, because that leaves a hole at the top and the tree falls apart.

The trick has three steps:

- Swap the root with the last element.
- Remove the last element, which now holds the old root. Keep it as the answer.
- **Sift down** the new root: while it is bigger than its smaller child, swap it with that child.

Let us run it on a different min heap, `[1, 3, 2, 8, 5, 4]`.

### Swap the Root With the Last

Swap the root 1 with the last element 4. The array becomes `[4, 3, 2, 8, 5, 1]`. In the picture red marks 1, the value that will be removed.

![Heap 4, 3, 2, 8, 5, 1 after the swap. 4 is at the root and 1 is at the last index 5](images/heaps-basic-usage/06-extract-swap-bd8fe468.png)

*The minimum 1 moves to the end where removing it is easy.*

### Remove the Last and Sift Down

Remove the last element. The array is `[4, 3, 2, 8, 5]` and the extracted value is **1**.

Now 4 at the root breaks the rule. Its children are 3 at index 1 and 2 at index 2. The smaller child is 2. Since 4 > 2, swap them.

![Heap 4, 3, 2, 8, 5 with 4 at the root and its smaller child 2 at index 2 highlighted](images/heaps-basic-usage/07-extract-remove-3c07c7a8.png)

*4 is bigger than its smaller child 2, so they swap.*

### Reach a Leaf

The array is `[2, 3, 4, 8, 5]` and 4 is at index 2. Its children would be at indices 5 and 6. But n = 5, so 4 is a leaf and we stop.

![Final heap 2, 3, 4, 8, 5 with 4 at index 2 as a leaf](images/heaps-basic-usage/08-extract-sift-036a27d0.png)

*4 reached a leaf. The new minimum 2 is at the root.*

| Step | Array | Compare | Action |
|---|---|---|---|
| 1 | [4, 3, 2, 8, 5, 1] | root 1 and last 4 | swap them |
| 2 | [4, 3, 2, 8, 5] | 4 at i=0 with children 3 and 2 | remove 1, then 4 > 2 so swap |
| 3 | [2, 3, 4, 8, 5] | 4 at i=2, no children | stop |

Extract min returned **1** and left the heap `[2, 3, 4, 8, 5]`, whose root 2 is the new minimum.

> 💡 **Always swap with the smaller child.** The smaller child becomes the parent of the other one, so it must be ≤ it. Swapping 4 with 3 instead would put 3 above 2 and break the heap.

Sift down moves at most one level per swap, so extract min costs **O(log n)**.

## 6. Build Heap From an Array

Sometimes all the values are given at once as an unsorted array. We want to turn that array into a heap.

The naive way inserts the values one by one. That is n inserts of O(log n) each, so O(n log n) in total. There is a faster way that works in place: **heapify bottom up**.

### The Idea

Every leaf is already a valid heap of size 1. So we only sift down the nodes that have children, starting from the last one and moving back to the root.

When we sift down node `i`, both of its subtrees are already heaps. They come later in the array, so they were handled first. One sift down then makes the whole subtree at `i` a heap.

The last node with children is the parent of the last element: (n − 2) / 2, which equals **`n / 2 − 1`** rounded down.

Let us build a min heap from `[8, 3, 5, 1, 7, 2]`. Here n = 6, so we start at index 6 / 2 − 1 = 2. In the pictures grey nodes are already valid heaps.

### Index 2

Index 2 holds 5. Its only child is 2 at index 5. Since 5 > 2, swap.

![Array 8, 3, 5, 1, 7, 2 as a tree with leaves at indices 3 to 5. Index 2 holds 5 and its child 2 is smaller](images/heaps-basic-usage/09-build-start-da114594.png)

*Leaves are already heaps, so we start at index 2.*

The array is now `[8, 3, 2, 1, 7, 5]`. The subtree at index 2 is a heap.

### Index 1

Index 1 holds 3. Its children are 1 and 7, and the smaller one is 1. Since 3 > 1, swap.

![Tree 8, 3, 2, 1, 7, 5 with 3 at index 1 and its smaller child 1 at index 3](images/heaps-basic-usage/10-build-index-1-ab80b86c.png)

*3 is bigger than its smaller child 1, so they swap.*

The array is now `[8, 1, 2, 3, 7, 5]`. 3 landed on a leaf, so this step is done.

### Index 0

Index 0 holds 8. Its children are 1 and 2, and the smaller one is 1. Since 8 > 1, swap.

![Tree 8, 1, 2, 3, 7, 5 with 8 at the root and its smaller child 1 at index 1](images/heaps-basic-usage/11-build-index-0-f6085396.png)

*8 at the root is bigger than its smaller child 1.*

The array is now `[1, 8, 2, 3, 7, 5]`. But 8 at index 1 is still too big. Its children are 3 and 7, and the smaller one is 3. Since 8 > 3, swap again.

![Tree 1, 8, 2, 3, 7, 5 with 8 at index 1 and its smaller child 3 at index 3](images/heaps-basic-usage/12-build-sift-again-f75b6b72.png)

*Sift down keeps going, because 8 is still bigger than 3.*

The array is now `[1, 3, 2, 8, 7, 5]`. 8 is at index 3 with no children, so it stops. Index 0 was the last node to process, so the build is done.

![Final min heap 1, 3, 2, 8, 7, 5 with 8 at index 3 as a leaf](images/heaps-basic-usage/13-build-done-18bbf5b7.png)

*The finished min heap [1, 3, 2, 8, 7, 5].*

| Step | Index | Node and children | Action | Array after |
|---|---|---|---|---|
| 1 | 2 | 5 with child 2 | 5 > 2, swap | [8, 3, 2, 1, 7, 5] |
| 2 | 1 | 3 with children 1, 7 | 3 > 1, swap | [8, 1, 2, 3, 7, 5] |
| 3a | 0 | 8 with children 1, 2 | 8 > 1, swap | [1, 8, 2, 3, 7, 5] |
| 3b | 1 | 8 with children 3, 7 | 8 > 3, swap | [1, 3, 2, 8, 7, 5] |

### Why It Is Only O(n)

About half of the nodes are leaves and never move. About a quarter can move down at most 1 level. An eighth can move at most 2 levels, and so on. Only the root can move the full log n levels.

If you add it up, n/4 × 1 + n/8 × 2 + n/16 × 3 + ... stays below n. So bottom up build heap is **O(n)**, which is faster than n inserts.

> **Note:** Go from the last parent down to index 0, never from 0 upward. Sift down only works when both subtrees below are already heaps.

## 7. Code Implementation

The code below keeps a min heap in a growable array. `insert` adds a value with sift up. `peek` reads the minimum. `extractMin` removes it with sift down. `buildHeap` turns any array into a heap. `peek` and `extractMin` assume the heap is not empty.

C# uses PascalCase names and Python uses snake_case names. In Go, `insert` and `extractMin` return the new slice, because the slice length changes.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
using namespace std;

void siftUp(vector<int>& heap, int i) {
    while (i > 0) {
        int parent = (i - 1) / 2;
        if (heap[i] >= heap[parent]) {
            break;
        }
        swap(heap[i], heap[parent]);
        i = parent;
    }
}

void siftDown(vector<int>& arr, int i, int n) {
    int smallest = i;
    int left = 2 * i + 1;
    int right = 2 * i + 2;
    if (left < n && arr[left] < arr[smallest]) smallest = left;
    if (right < n && arr[right] < arr[smallest]) smallest = right;
    if (smallest != i) {
        swap(arr[i], arr[smallest]);
        siftDown(arr, smallest, n);
    }
}

void insert(vector<int>& heap, int value) {
    heap.push_back(value);
    siftUp(heap, heap.size() - 1);
}

int peek(const vector<int>& heap) {
    return heap[0];
}

int extractMin(vector<int>& heap) {
    int minValue = heap[0];
    swap(heap[0], heap[heap.size() - 1]);
    heap.pop_back();
    siftDown(heap, 0, heap.size());
    return minValue;
}

void buildHeap(vector<int>& arr) {
    int n = arr.size();
    for (int i = n / 2 - 1; i >= 0; i--) {
        siftDown(arr, i, n);
    }
}

int main() {
    auto show = [](const vector<int>& v) {
        string s = "[";
        for (size_t k = 0; k < v.size(); k++) {
            if (k > 0) s += ", ";
            s += to_string(v[k]);
        }
        return s + "]";
    };

    vector<int> heap = {1, 3, 2, 8, 5};
    insert(heap, 0);
    cout << "After insert 0: " << show(heap) << endl;
    cout << "Peek: " << peek(heap) << endl;

    vector<int> other = {1, 3, 2, 8, 5, 4};
    int minValue = extractMin(other);
    cout << "Extract min: " << minValue << endl;
    cout << "Heap after extract: " << show(other) << endl;

    vector<int> arr = {8, 3, 5, 1, 7, 2};
    buildHeap(arr);
    cout << "Build heap: " << show(arr) << endl;
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static void siftUp(List<Integer> heap, int i) {
        while (i > 0) {
            int parent = (i - 1) / 2;
            if (heap.get(i) >= heap.get(parent)) {
                break;
            }
            Collections.swap(heap, i, parent);
            i = parent;
        }
    }

    static void siftDown(List<Integer> arr, int i, int n) {
        int smallest = i;
        int left = 2 * i + 1;
        int right = 2 * i + 2;
        if (left < n && arr.get(left) < arr.get(smallest)) smallest = left;
        if (right < n && arr.get(right) < arr.get(smallest)) smallest = right;
        if (smallest != i) {
            Collections.swap(arr, i, smallest);
            siftDown(arr, smallest, n);
        }
    }

    static void insert(List<Integer> heap, int value) {
        heap.add(value);
        siftUp(heap, heap.size() - 1);
    }

    static int peek(List<Integer> heap) {
        return heap.get(0);
    }

    static int extractMin(List<Integer> heap) {
        int minValue = heap.get(0);
        Collections.swap(heap, 0, heap.size() - 1);
        heap.remove(heap.size() - 1);
        siftDown(heap, 0, heap.size());
        return minValue;
    }

    static void buildHeap(List<Integer> arr) {
        int n = arr.size();
        for (int i = n / 2 - 1; i >= 0; i--) {
            siftDown(arr, i, n);
        }
    }

    public static void main(String[] args) {
        List<Integer> heap = new ArrayList<>(Arrays.asList(1, 3, 2, 8, 5));
        insert(heap, 0);
        System.out.println("After insert 0: " + heap);
        System.out.println("Peek: " + peek(heap));

        List<Integer> other = new ArrayList<>(Arrays.asList(1, 3, 2, 8, 5, 4));
        int minValue = extractMin(other);
        System.out.println("Extract min: " + minValue);
        System.out.println("Heap after extract: " + other);

        List<Integer> arr = new ArrayList<>(Arrays.asList(8, 3, 5, 1, 7, 2));
        buildHeap(arr);
        System.out.println("Build heap: " + arr);
    }
}

```

**python**

```python
def sift_up(heap, i):
    while i > 0:
        parent = (i - 1) // 2
        if heap[i] >= heap[parent]:
            break
        heap[i], heap[parent] = heap[parent], heap[i]
        i = parent


def sift_down(arr, i, n):
    smallest = i
    left = 2 * i + 1
    right = 2 * i + 2
    if left < n and arr[left] < arr[smallest]:
        smallest = left
    if right < n and arr[right] < arr[smallest]:
        smallest = right
    if smallest != i:
        arr[i], arr[smallest] = arr[smallest], arr[i]
        sift_down(arr, smallest, n)


def insert(heap, value):
    heap.append(value)
    sift_up(heap, len(heap) - 1)


def peek(heap):
    return heap[0]


def extract_min(heap):
    min_value = heap[0]
    heap[0], heap[-1] = heap[-1], heap[0]
    heap.pop()
    sift_down(heap, 0, len(heap))
    return min_value


def build_heap(arr):
    n = len(arr)
    for i in range(n // 2 - 1, -1, -1):
        sift_down(arr, i, n)


if __name__ == "__main__":
    heap = [1, 3, 2, 8, 5]
    insert(heap, 0)
    print("After insert 0:", heap)
    print("Peek:", peek(heap))

    other = [1, 3, 2, 8, 5, 4]
    min_value = extract_min(other)
    print("Extract min:", min_value)
    print("Heap after extract:", other)

    arr = [8, 3, 5, 1, 7, 2]
    build_heap(arr)
    print("Build heap:", arr)

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void SiftUp(List<int> heap, int i)
    {
        while (i > 0)
        {
            int parent = (i - 1) / 2;
            if (heap[i] >= heap[parent])
            {
                break;
            }
            (heap[i], heap[parent]) = (heap[parent], heap[i]);
            i = parent;
        }
    }

    static void SiftDown(List<int> arr, int i, int n)
    {
        int smallest = i;
        int left = 2 * i + 1;
        int right = 2 * i + 2;
        if (left < n && arr[left] < arr[smallest]) smallest = left;
        if (right < n && arr[right] < arr[smallest]) smallest = right;
        if (smallest != i)
        {
            (arr[i], arr[smallest]) = (arr[smallest], arr[i]);
            SiftDown(arr, smallest, n);
        }
    }

    static void Insert(List<int> heap, int value)
    {
        heap.Add(value);
        SiftUp(heap, heap.Count - 1);
    }

    static int Peek(List<int> heap)
    {
        return heap[0];
    }

    static int ExtractMin(List<int> heap)
    {
        int minValue = heap[0];
        int last = heap.Count - 1;
        (heap[0], heap[last]) = (heap[last], heap[0]);
        heap.RemoveAt(last);
        SiftDown(heap, 0, heap.Count);
        return minValue;
    }

    static void BuildHeap(List<int> arr)
    {
        int n = arr.Count;
        for (int i = n / 2 - 1; i >= 0; i--)
        {
            SiftDown(arr, i, n);
        }
    }

    static void Main()
    {
        List<int> heap = new List<int> { 1, 3, 2, 8, 5 };
        Insert(heap, 0);
        Console.WriteLine("After insert 0: [" + string.Join(", ", heap) + "]");
        Console.WriteLine("Peek: " + Peek(heap));

        List<int> other = new List<int> { 1, 3, 2, 8, 5, 4 };
        int minValue = ExtractMin(other);
        Console.WriteLine("Extract min: " + minValue);
        Console.WriteLine("Heap after extract: [" + string.Join(", ", other) + "]");

        List<int> arr = new List<int> { 8, 3, 5, 1, 7, 2 };
        BuildHeap(arr);
        Console.WriteLine("Build heap: [" + string.Join(", ", arr) + "]");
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

func siftUp(heap []int, i int) {
	for i > 0 {
		parent := (i - 1) / 2
		if heap[i] >= heap[parent] {
			break
		}
		heap[i], heap[parent] = heap[parent], heap[i]
		i = parent
	}
}

func siftDown(arr []int, i int, n int) {
	smallest := i
	left := 2*i + 1
	right := 2*i + 2
	if left < n && arr[left] < arr[smallest] {
		smallest = left
	}
	if right < n && arr[right] < arr[smallest] {
		smallest = right
	}
	if smallest != i {
		arr[i], arr[smallest] = arr[smallest], arr[i]
		siftDown(arr, smallest, n)
	}
}

func insert(heap []int, value int) []int {
	heap = append(heap, value)
	siftUp(heap, len(heap)-1)
	return heap
}

func peek(heap []int) int {
	return heap[0]
}

func extractMin(heap []int) (int, []int) {
	minValue := heap[0]
	last := len(heap) - 1
	heap[0], heap[last] = heap[last], heap[0]
	heap = heap[:last]
	siftDown(heap, 0, len(heap))
	return minValue, heap
}

func buildHeap(arr []int) {
	n := len(arr)
	for i := n/2 - 1; i >= 0; i-- {
		siftDown(arr, i, n)
	}
}

func main() {
	show := func(s []int) string {
		return strings.Join(strings.Fields(fmt.Sprint(s)), ", ")
	}

	heap := []int{1, 3, 2, 8, 5}
	heap = insert(heap, 0)
	fmt.Println("After insert 0:", show(heap))
	fmt.Println("Peek:", peek(heap))

	other := []int{1, 3, 2, 8, 5, 4}
	minValue, other := extractMin(other)
	fmt.Println("Extract min:", minValue)
	fmt.Println("Heap after extract:", show(other))

	arr := []int{8, 3, 5, 1, 7, 2}
	buildHeap(arr)
	fmt.Println("Build heap:", show(arr))
}

```

- `siftUp` loops while `i > 0`. It finds the parent with `(i − 1) / 2` and stops as soon as the value is ≥ its parent.
- `siftDown` sets `smallest` to the smallest of the node and its children. The checks `left < n` and `right < n` skip children that do not exist.
- If a child is smaller, `siftDown` swaps with it and calls itself on that child, which moves down one level per call.
- `insert` appends the value at the end, which keeps the tree complete. Then it sifts the value up from the last index.
- `extractMin` saves `heap[0]` and swaps it with the last element. Then it removes the last element and sifts the new root down over the smaller size.
- `buildHeap` runs `siftDown` from `n / 2 − 1` down to 0.
- `main` runs the three dry runs and prints the results. Inserting 0 into [1, 3, 2, 8, 5] gives [0, 3, 1, 8, 5, 2]. Extract min on [1, 3, 2, 8, 5, 4] returns 1 and leaves [2, 3, 4, 8, 5]. Build heap on [8, 3, 5, 1, 7, 2] gives [1, 3, 2, 8, 7, 5]. These match the dry runs.

## 8. Built In Heaps

In interviews you rarely write a heap by hand. Every language has one, usually called a **priority queue**. A priority queue is a collection that always hands out the highest priority item next. Inside, it is built as a heap.

The demo below inserts 8, 3 and 5. It peeks at the minimum (3), extracts it (3) and then prints the size (2).

**cpp**

```cpp
#include <iostream>
#include <queue>
#include <vector>
#include <functional>
using namespace std;

void builtInHeapDemo() {
    priority_queue<int, vector<int>, greater<int>> minHeap;
    minHeap.push(8);
    minHeap.push(3);
    minHeap.push(5);
    cout << minHeap.top() << endl;
    int extracted = minHeap.top();
    minHeap.pop();
    cout << extracted << endl;
    cout << minHeap.size() << endl;
}

int main() {
    builtInHeapDemo();
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static void builtInHeapDemo() {
        PriorityQueue<Integer> minHeap = new PriorityQueue<>();
        minHeap.offer(8);
        minHeap.offer(3);
        minHeap.offer(5);
        System.out.println(minHeap.peek());
        System.out.println(minHeap.poll());
        System.out.println(minHeap.size());
    }

    public static void main(String[] args) {
        builtInHeapDemo();
    }
}

```

**python**

```python
import heapq


def built_in_heap_demo():
    min_heap = []
    heapq.heappush(min_heap, 8)
    heapq.heappush(min_heap, 3)
    heapq.heappush(min_heap, 5)
    print(min_heap[0])
    print(heapq.heappop(min_heap))
    print(len(min_heap))


if __name__ == "__main__":
    built_in_heap_demo()

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void BuiltInHeapDemo()
    {
        PriorityQueue<int, int> minHeap = new PriorityQueue<int, int>();
        minHeap.Enqueue(8, 8);
        minHeap.Enqueue(3, 3);
        minHeap.Enqueue(5, 5);
        Console.WriteLine(minHeap.Peek());
        Console.WriteLine(minHeap.Dequeue());
        Console.WriteLine(minHeap.Count);
    }

    static void Main()
    {
        BuiltInHeapDemo();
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

func builtInHeapDemo() {
	minHeap := &IntHeap{}
	heap.Push(minHeap, 8)
	heap.Push(minHeap, 3)
	heap.Push(minHeap, 5)
	fmt.Println((*minHeap)[0])
	fmt.Println(heap.Pop(minHeap))
	fmt.Println(minHeap.Len())
}

func main() {
	builtInHeapDemo()
}

```

- **C++**: `priority_queue` is a **max heap** by default. Pass `greater<int>` to get a min heap. `pop()` returns nothing, so read `top()` first.
- **Java**: `PriorityQueue` is a min heap. `offer` inserts, `peek` reads the minimum and `poll` removes it. Use `new PriorityQueue<>(Collections.reverseOrder())` for a max heap.
- **Python**: `heapq` works on a plain list as a min heap. `heap[0]` is the minimum. `heapq.heapify(list)` is the O(n) build heap. For a max heap push `-x` and negate when you pop.
- **C#**: `PriorityQueue<TElement, TPriority>` (.NET 6 and later) hands out the smallest priority first. Here the value is its own priority.
- **Go**: `container/heap` needs a type with `Len`, `Less`, `Swap`, `Push` and `Pop`. Then call `heap.Push` and `heap.Pop`, never the methods directly. `Less` with `>` gives a max heap.

Python's `heapq.heapify([8, 3, 5, 1, 7, 2])` gives `[1, 3, 2, 8, 7, 5]`, exactly the array from our build heap dry run.

## 9. Time and Space Complexity

Every operation that changes the heap repairs one path. A path is at most the height of the tree, which is about log n.

| Operation | Time | Space | Why |
|---|---|---|---|
| Peek | O(1) | O(1) | The minimum is always arr[0] |
| Insert | O(log n) | O(1) | Sift up climbs at most the height |
| Extract min | O(log n) | O(1) | Sift down falls at most the height |
| Build heap | O(n) | O(1) | Most nodes sit low and move little |
| n inserts | O(n log n) | O(1) | n × O(log n), slower than build heap |
| Search any value | O(n) | O(1) | The heap is not sorted, check all |

The heap itself needs O(n) space for the array. The operations add only a few variables.

The recursive `siftDown` above uses up to O(log n) call stack space, one call per level. Writing it as a loop like `siftUp` makes it O(1) extra space.

## 10. Common Mistakes

These are the bugs beginners hit most often with heaps.

- **Forgetting that C++ priority_queue is a max heap.** `top()` then returns the largest value. Fix: use `priority_queue<int, vector<int>, greater<int>>` for a min heap.
- **Thinking the heap array is sorted.** `[1, 3, 2, 8, 5]` is a valid min heap, but it is not sorted. Printing or looping over a Java `PriorityQueue` does not give sorted order either. Fix: only the root is guaranteed, so extract again and again to get sorted order.
- **Swapping with the wrong child in sift down.** Swapping 4 with its left child 3 in `[4, 3, 2, 8, 5]` puts 3 above 2. Fix: always swap with the smaller child (the larger child in a max heap).
- **Mixing index formulas.** Using `2i` and `2i + 1` on an array that starts at 0 makes index 0 its own child. Fix: with index 0 as root use `2i + 1`, `2i + 2` and `(i − 1) / 2`.
- **Peeking or extracting from an empty heap.** `arr[0]` does not exist and the program crashes. Fix: check the size first.
- **Building a heap with n inserts or in the wrong order.** n inserts cost O(n log n). Sifting down from index 0 upward can leave the heap broken. On `[8, 3, 5, 1, 7, 2]` it ends as `[3, 1, 2, 8, 7, 5]` with 3 above 1. Fix: sift down from `n / 2 − 1` down to 0, or call the library heapify.

## 11. When To Use It

Look for these signals in the problem statement.

- You need the **smallest or largest** item again and again, not just once.
- Items keep **arriving or changing** while you take them out, so sorting once is not enough.
- The question says **k largest, k smallest, kth largest** or **top k**.
- You must always process the next item by **priority**, such as the closest node, the earliest deadline or the cheapest edge.
- You must merge several sorted lists or keep a running median.

![Decision chart. If you need the smallest or largest item again and again while items keep arriving, use a heap. Otherwise sort once or try another pattern](images/heaps-basic-usage/14-when-to-use-7168fa65.png)

*Repeated min or max on changing data points to a heap.*

### Classic Problems

- Kth Largest Element in an Array, LeetCode 215 (min heap of size k)
- Last Stone Weight, LeetCode 1046 (max heap)
- Top K Frequent Elements, LeetCode 347 (heap of counts)
- Merge k Sorted Lists, LeetCode 23 (min heap of list heads)
- Find Median from Data Stream, LeetCode 295 (two heaps)

## 12. Key Takeaways

- A heap is a complete binary tree stored in an array. In a min heap every parent is ≤ its children, so the minimum is always at `arr[0]`.
- For index i the children are `2i + 1` and `2i + 2` and the parent is `(i − 1) / 2`.
- Insert: add at the end, then sift up while smaller than the parent. O(log n).
- Extract min: swap the root with the last element and remove it. Then sift down by swapping with the smaller child. O(log n).
- Peek is O(1). Build heap sifts down from `n / 2 − 1` to 0 in O(n), faster than n inserts.
- In practice use the built in priority queue. Remember that C++ `priority_queue` is a max heap by default.
- Reach for a heap when a problem needs the smallest or largest item again and again while the data changes.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Furthest Building You Can Reach](https://leetcode.com/problems/furthest-building-you-can-reach/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/furthest-building-you-can-reach.md) |
| 2 | [Single-Threaded CPU](https://leetcode.com/problems/single-threaded-cpu/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/single-threaded-cpu.md) |
| 3 | [Process Tasks Using Servers](https://leetcode.com/problems/process-tasks-using-servers/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/process-tasks-using-servers.md) |
