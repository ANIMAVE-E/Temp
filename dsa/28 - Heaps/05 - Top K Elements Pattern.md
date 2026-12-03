# Top K Elements Pattern

*Heaps › Top K Elements*

Source: https://algorithmxlr8.io/dsa-topic/heaps-top-k-elements

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/heaps-top-k-elements-06da707ea5a0e3798d16.mp4)

[![Video lesson](images/heaps-top-k-elements/video-poster.webp)](https://media.algorithmxlr8.io/dsa/heaps-top-k-elements-06da707ea5a0e3798d16.mp4)

## Introduction

**Top K elements** is a heap pattern for finding the k largest, the k smallest or the k most frequent items in a collection, without sorting all of it.

Think of a talent show with only k chairs on the stage. Each new singer is compared with the weakest singer on stage. If the new one is better, the weakest one leaves and the new one sits down. At the end the stage holds the best k.

Questions like "kth largest element", "top k frequent words" or "k closest points" are very common in interviews. This pattern answers all of them in **O(n log k)** time with only O(k) extra memory.

By the end you will be able to solve any top k problem with a small heap and spot the pattern in a new question.

![Array 3, 1, 5, 2, 4 goes through a min heap of size 2 in one pass and what is left is 4, 5](images/heaps-top-k-elements/01-overview-064f1d27.png)

*One pass through a min heap of size 2 leaves the 2 largest numbers, 4 and 5.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `arr = [3, 1, 5, 2, 4]` and `k = 2`, find the **k largest numbers**. The answer is 4 and 5.

### The Naive Way

Sort the whole array and then take the last k numbers. Sorting gives `[1, 2, 3, 4, 5]` and the last 2 are `[4, 5]`.

![Array 3, 1, 5, 2, 4 is sorted into 1, 2, 3, 4, 5 and the last 2 numbers 4, 5 are taken](images/heaps-top-k-elements/02-naive-sort-7cca3dad.png)

*The naive way sorts all n numbers to keep only 2 of them.*

### Why the Naive Way Is Slow

Sorting costs **O(n log n)** time. It puts every number in its exact place, even though we only care about k of them.

Take n = 1,000,000 and k = 10. Sorting does about n × 20 steps because log₂ of 1,000,000 is about 20. A heap that never holds more than 11 items needs only about n × 3.5 steps because log₂ of 11 is about 3.5.

Sorting also needs the whole input at once. Sometimes numbers arrive one by one. This is called a **stream**, and we want an answer that updates with each new number.

## 2. The Core Idea

A **heap** is a tree shaped structure that always keeps one special item at the top. In a **min heap** the top is the smallest item. In a **max heap** the top is the largest item. Libraries call it a **priority queue**.

Reading the top costs O(1). **Push** (add an item) and **pop** (remove the top) cost O(log size), where size is the number of items in the heap.

![A min heap with 1 at the top and 3, 5 below, and a max heap with 5 at the top and 3, 1 below](images/heaps-top-k-elements/03-heap-types-291e6b85.png)

*A min heap keeps the smallest on top and a max heap keeps the largest on top.*

Now the key insight. To keep the k largest numbers, store them in a **min heap of size k**. Its top is the smallest of the k we kept. Think of it as the weakest member, like the weakest singer on the stage.

Every new number only has to beat that one weakest member. If it is bigger, the top leaves and the new number joins. If it is not bigger, it cannot be among the k largest. So we skip it.

![Decision chart. If the heap has fewer than k items, push the number. Otherwise, if it is bigger than the top, pop the top and push it. Otherwise skip it.](images/heaps-top-k-elements/04-gatekeeper-9eae064c.png)

*Each new number is compared only with the top of the heap.*

> 💡 **K largest → min heap of size k. K smallest → max heap of size k.** Use the opposite heap, so the item that should leave first is always on top.

Why is this always correct? At every point the heap holds the k largest of the numbers read so far. A popped number is smaller than or equal to k other numbers we have already seen. So it can never be one of the k largest of the whole array.

The heap never holds more than k + 1 items, so each push and pop costs O(log k) instead of O(log n).

## 3. How It Works

The code version of the rule is even simpler. It does not compare first. It always pushes, then pops if the heap grew too big.

- **Push** the new number into the heap.
- If the heap now has more than k items, **pop** the top.
- After the last number, the heap holds the answer.

This gives the same result as comparing with the top. Suppose the new number is smaller than the top of a min heap. Pushing it makes it the new top, and the pop removes it right away. That is the same as skipping it.

| Goal | Heap | Top holds | Popped when size > k |
|---|---|---|---|
| k largest | Min heap | Smallest of the k kept | The smallest, as it cannot win |
| k smallest | Max heap | Largest of the k kept | The largest, as it cannot win |
| k most frequent | Min heap by count | Lowest count kept | The least frequent |

> **Note:** At the end the top of the heap is the kth best item. For k largest the top is the **kth largest** number, which is exactly what Kth Largest Element in an Array asks for.

## 4. Step by Step Example

Let us run the min heap on `arr = [3, 1, 5, 2, 4]` with `k = 2`. We list the heap smallest first, so the first number is always the top.

### Fill the Heap

Read 3 and push it. The heap is 3. Read 1 and push it. The heap is now 1, 3 with top 1. The size is 2, which is not more than k. So nothing is popped.

![Cells 3 and 1 are in the heap and cells 5, 2 and 4 are not read yet. The heap is 1, 3 with top 1.](images/heaps-top-k-elements/05-largest-steps-1-2-0505da75.png)

*The first k numbers go straight into the heap.*

### Read 5

Push 5 and the heap becomes 1, 3, 5. The size is 3 > 2, so we pop the top, which is 1. The heap is now 3, 5 with top 3.

![Cell 1 is popped and cells 3 and 5 stay in the heap. Cells 2 and 4 are not read yet.](images/heaps-top-k-elements/06-largest-step-3-3beb930d.png)

*5 joins and the weakest member 1 leaves.*

### Read 2

Push 2 and the heap becomes 2, 3, 5 with 2 as the new top. The size is 3 > 2, so we pop the top, which is 2 itself. The heap stays 3, 5. This is the "skip" case. 2 is smaller than 3, so it cannot be in the top 2.

![Cell 2 is popped right after it was pushed. Cells 3 and 5 stay in the heap. Cell 1 was dropped earlier and cell 4 is not read yet.](images/heaps-top-k-elements/07-largest-step-4-4d94d34d.png)

*2 is smaller than the top, so it is popped at once.*

### Read 4

Push 4 and the heap becomes 3, 4, 5. The size is 3 > 2, so we pop the top, which is 3. The heap is now 4, 5 with top 4.

![Cell 3 is popped and cells 1 and 2 were dropped earlier. Cells 5 and 4 are the answer.](images/heaps-top-k-elements/08-largest-step-5-5928c94e.png)

*After the last number the heap holds 4 and 5. These are the 2 largest.*

| Step | Read | Heap after push | Size > 2? | Popped | Heap after step |
|---|---|---|---|---|---|
| 1 | 3 | 3 | no | none | 3 |
| 2 | 1 | 1, 3 | no | none | 1, 3 |
| 3 | 5 | 1, 3, 5 | yes | 1 | 3, 5 |
| 4 | 2 | 2, 3, 5 | yes | 2 | 3, 5 |
| 5 | 4 | 3, 4, 5 | yes | 3 | 4, 5 |

The answer is **4, 5**. That is the same as the naive way. The top is 4, which is the 2nd largest number.

The heap never held more than 3 items. So every push and pop was cheap, and we never sorted the whole array.

## 5. K Smallest Elements

Finding the k smallest is the exact mirror. Use a **max heap of size k**. Its top is the largest of the k kept, and that is the one to throw out when a smaller number arrives.

Run it on the same `arr = [3, 1, 5, 2, 4]` with `k = 2`. Now we list the heap largest first, so the first number is again the top.

| Step | Read | Heap after push | Size > 2? | Popped | Heap after step |
|---|---|---|---|---|---|
| 1 | 3 | 3 | no | none | 3 |
| 2 | 1 | 3, 1 | no | none | 3, 1 |
| 3 | 5 | 5, 3, 1 | yes | 5 | 3, 1 |
| 4 | 2 | 3, 2, 1 | yes | 3 | 2, 1 |
| 5 | 4 | 4, 2, 1 | yes | 4 | 2, 1 |

In step 3 the new number 5 is bigger than the top 3. So it becomes the top and is popped at once. In step 4 the new number 2 is smaller than 3, so 3 leaves and 2 stays. In step 5 the new number 4 is popped at once.

![Cells 3, 5 and 4 are popped and cells 1 and 2 are the answer. The max heap is 2, 1 with top 2.](images/heaps-top-k-elements/09-smallest-final-ef0b99f8.png)

*The max heap ends with 2 and 1, the 2 smallest numbers.*

The answer is **1, 2**. The top is 2, which is the 2nd smallest number.

## 6. Top K Frequent Elements

The same idea works when "best" means "appears most often". Given `nums = [1, 1, 1, 2, 2, 3]` and `k = 2`, find the 2 numbers that appear most often. The answer is 1 and 2.

First count how often each number appears. A hash map from number to count does this. Then keep a **min heap of size k ordered by count**. Its top is the least frequent number kept, so that is the one to pop. In the table each heap item is written as number (count) with the lowest count first.

![nums 1, 1, 1, 2, 2, 3 are counted as 1 three times, 2 two times and 3 one time. Then a min heap of size 2 by count gives 1, 2.](images/heaps-top-k-elements/10-frequent-3edf747c.png)

*Count first and then keep the 2 highest counts with a min heap.*

| Step | Push (number, count) | Heap by count | Popped | Heap after step |
|---|---|---|---|---|
| 1 | 1, count 3 | 1 (3) | none | 1 (3) |
| 2 | 2, count 2 | 2 (2), 1 (3) | none | 2 (2), 1 (3) |
| 3 | 3, count 1 | 3 (1), 2 (2), 1 (3) | 3 | 2 (2), 1 (3) |

The heap ends with 2 and 1. Popping them gives the lowest count first. So we fill the result from the back and return **1, 2** with the most frequent first.

> **Note:** The order in which a hash map gives its keys can differ between languages. The final heap holds the same k numbers either way. Only numbers with equal counts can come out in a different order.

## 7. Code Implementation

`kLargest` returns the k largest numbers and `kSmallest` the k smallest, both in increasing order. `topKFrequent` returns the k most frequent numbers, most frequent first. Each program ends with a main that runs the examples from the dry runs and prints the results.

C# uses PascalCase names and Python uses snake_case names. Go has no ready made priority queue, so it uses the `container/heap` package with a small generic `Heap` type whose `less` function decides min or max.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <queue>
#include <unordered_map>
#include <algorithm>
#include <string>
using namespace std;

vector<int> kLargest(const vector<int>& arr, int k) {
    priority_queue<int, vector<int>, greater<int>> minHeap;
    for (int num : arr) {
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

vector<int> kSmallest(const vector<int>& arr, int k) {
    priority_queue<int> maxHeap;
    for (int num : arr) {
        maxHeap.push(num);
        if ((int)maxHeap.size() > k) {
            maxHeap.pop();
        }
    }
    vector<int> result;
    while (!maxHeap.empty()) {
        result.push_back(maxHeap.top());
        maxHeap.pop();
    }
    reverse(result.begin(), result.end());
    return result;
}

vector<int> topKFrequent(const vector<int>& nums, int k) {
    unordered_map<int, int> count;
    for (int num : nums) {
        count[num]++;
    }
    priority_queue<pair<int, int>, vector<pair<int, int>>, greater<pair<int, int>>> minHeap;
    for (auto& [num, freq] : count) {
        minHeap.push({freq, num});
        if ((int)minHeap.size() > k) {
            minHeap.pop();
        }
    }
    vector<int> result;
    while (!minHeap.empty()) {
        result.push_back(minHeap.top().second);
        minHeap.pop();
    }
    reverse(result.begin(), result.end());
    return result;
}

int main() {
    auto show = [](const string& name, const vector<int>& v) {
        cout << name << ": [";
        for (size_t i = 0; i < v.size(); i++) {
            if (i > 0) cout << ", ";
            cout << v[i];
        }
        cout << "]" << endl;
    };
    vector<int> arr = {3, 1, 5, 2, 4};
    vector<int> nums = {1, 1, 1, 2, 2, 3};
    show("kLargest", kLargest(arr, 2));
    show("kSmallest", kSmallest(arr, 2));
    show("topKFrequent", topKFrequent(nums, 2));
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int[] kLargest(int[] arr, int k) {
        PriorityQueue<Integer> minHeap = new PriorityQueue<>();
        for (int num : arr) {
            minHeap.offer(num);
            if (minHeap.size() > k) {
                minHeap.poll();
            }
        }
        int[] result = new int[minHeap.size()];
        for (int i = 0; i < result.length; i++) {
            result[i] = minHeap.poll();
        }
        return result;
    }

    static int[] kSmallest(int[] arr, int k) {
        PriorityQueue<Integer> maxHeap = new PriorityQueue<>(Collections.reverseOrder());
        for (int num : arr) {
            maxHeap.offer(num);
            if (maxHeap.size() > k) {
                maxHeap.poll();
            }
        }
        int[] result = new int[maxHeap.size()];
        for (int i = result.length - 1; i >= 0; i--) {
            result[i] = maxHeap.poll();
        }
        return result;
    }

    static int[] topKFrequent(int[] nums, int k) {
        Map<Integer, Integer> count = new HashMap<>();
        for (int num : nums) {
            count.put(num, count.getOrDefault(num, 0) + 1);
        }
        PriorityQueue<Integer> minHeap = new PriorityQueue<>((a, b) -> Integer.compare(count.get(a), count.get(b)));
        for (int num : count.keySet()) {
            minHeap.offer(num);
            if (minHeap.size() > k) {
                minHeap.poll();
            }
        }
        int[] result = new int[minHeap.size()];
        for (int i = result.length - 1; i >= 0; i--) {
            result[i] = minHeap.poll();
        }
        return result;
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 5, 2, 4};
        int[] nums = {1, 1, 1, 2, 2, 3};
        System.out.println("kLargest: " + Arrays.toString(kLargest(arr, 2)));
        System.out.println("kSmallest: " + Arrays.toString(kSmallest(arr, 2)));
        System.out.println("topKFrequent: " + Arrays.toString(topKFrequent(nums, 2)));
    }
}
```

**python**

```python
import heapq
from collections import Counter


def k_largest(arr, k):
    min_heap = []
    for num in arr:
        heapq.heappush(min_heap, num)
        if len(min_heap) > k:
            heapq.heappop(min_heap)
    result = []
    while min_heap:
        result.append(heapq.heappop(min_heap))
    return result


def k_smallest(arr, k):
    max_heap = []
    for num in arr:
        heapq.heappush(max_heap, -num)
        if len(max_heap) > k:
            heapq.heappop(max_heap)
    result = []
    while max_heap:
        result.append(-heapq.heappop(max_heap))
    result.reverse()
    return result


def top_k_frequent(nums, k):
    count = Counter(nums)
    min_heap = []
    for num, freq in count.items():
        heapq.heappush(min_heap, (freq, num))
        if len(min_heap) > k:
            heapq.heappop(min_heap)
    result = []
    while min_heap:
        result.append(heapq.heappop(min_heap)[1])
    result.reverse()
    return result


if __name__ == "__main__":
    arr = [3, 1, 5, 2, 4]
    nums = [1, 1, 1, 2, 2, 3]
    print("k_largest:", k_largest(arr, 2))
    print("k_smallest:", k_smallest(arr, 2))
    print("top_k_frequent:", top_k_frequent(nums, 2))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static int[] KLargest(int[] arr, int k)
    {
        var minHeap = new PriorityQueue<int, int>();
        foreach (int num in arr)
        {
            minHeap.Enqueue(num, num);
            if (minHeap.Count > k)
            {
                minHeap.Dequeue();
            }
        }
        int[] result = new int[minHeap.Count];
        for (int i = 0; i < result.Length; i++)
        {
            result[i] = minHeap.Dequeue();
        }
        return result;
    }

    static int[] KSmallest(int[] arr, int k)
    {
        var maxHeap = new PriorityQueue<int, int>(Comparer<int>.Create((a, b) => b.CompareTo(a)));
        foreach (int num in arr)
        {
            maxHeap.Enqueue(num, num);
            if (maxHeap.Count > k)
            {
                maxHeap.Dequeue();
            }
        }
        int[] result = new int[maxHeap.Count];
        for (int i = result.Length - 1; i >= 0; i--)
        {
            result[i] = maxHeap.Dequeue();
        }
        return result;
    }

    static int[] TopKFrequent(int[] nums, int k)
    {
        var count = new Dictionary<int, int>();
        foreach (int num in nums)
        {
            count[num] = count.GetValueOrDefault(num) + 1;
        }
        var minHeap = new PriorityQueue<int, int>();
        foreach (var pair in count)
        {
            minHeap.Enqueue(pair.Key, pair.Value);
            if (minHeap.Count > k)
            {
                minHeap.Dequeue();
            }
        }
        int[] result = new int[minHeap.Count];
        for (int i = result.Length - 1; i >= 0; i--)
        {
            result[i] = minHeap.Dequeue();
        }
        return result;
    }

    static void Main()
    {
        int[] arr = { 3, 1, 5, 2, 4 };
        int[] nums = { 1, 1, 1, 2, 2, 3 };
        Console.WriteLine("KLargest: [" + string.Join(", ", KLargest(arr, 2)) + "]");
        Console.WriteLine("KSmallest: [" + string.Join(", ", KSmallest(arr, 2)) + "]");
        Console.WriteLine("TopKFrequent: [" + string.Join(", ", TopKFrequent(nums, 2)) + "]");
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

type IntHeap struct {
	items []int
	less  func(a, b int) bool
}

func (h *IntHeap) Len() int            { return len(h.items) }
func (h *IntHeap) Less(i, j int) bool  { return h.less(h.items[i], h.items[j]) }
func (h *IntHeap) Swap(i, j int)       { h.items[i], h.items[j] = h.items[j], h.items[i] }
func (h *IntHeap) Push(x interface{}) { h.items = append(h.items, x.(int)) }
func (h *IntHeap) Pop() interface{} {
	last := h.items[len(h.items)-1]
	h.items = h.items[:len(h.items)-1]
	return last
}

func kLargest(arr []int, k int) []int {
	minHeap := &IntHeap{less: func(a, b int) bool { return a < b }}
	for _, num := range arr {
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

func kSmallest(arr []int, k int) []int {
	maxHeap := &IntHeap{less: func(a, b int) bool { return a > b }}
	for _, num := range arr {
		heap.Push(maxHeap, num)
		if maxHeap.Len() > k {
			heap.Pop(maxHeap)
		}
	}
	result := make([]int, maxHeap.Len())
	for i := len(result) - 1; i >= 0; i-- {
		result[i] = heap.Pop(maxHeap).(int)
	}
	return result
}

func topKFrequent(nums []int, k int) []int {
	count := map[int]int{}
	for _, num := range nums {
		count[num]++
	}
	minHeap := &IntHeap{less: func(a, b int) bool { return count[a] < count[b] }}
	for num := range count {
		heap.Push(minHeap, num)
		if minHeap.Len() > k {
			heap.Pop(minHeap)
		}
	}
	result := make([]int, minHeap.Len())
	for i := len(result) - 1; i >= 0; i-- {
		result[i] = heap.Pop(minHeap).(int)
	}
	return result
}

func show(name string, v []int) {
	parts := make([]string, len(v))
	for i, x := range v {
		parts[i] = fmt.Sprint(x)
	}
	fmt.Println(name + ": [" + strings.Join(parts, ", ") + "]")
}

func main() {
	arr := []int{3, 1, 5, 2, 4}
	nums := []int{1, 1, 1, 2, 2, 3}
	show("kLargest", kLargest(arr, 2))
	show("kSmallest", kSmallest(arr, 2))
	show("topKFrequent", topKFrequent(nums, 2))
}
```

- Min heap and max heap in each language. In C++ `priority_queue` is a max heap and `greater<int>` turns it into a min heap. Java's `PriorityQueue` and C#'s `PriorityQueue` are min heaps, and a reversed comparer makes a max heap.
- Python's `heapq` is a min heap only. `k_smallest` pushes `-num` so the largest number has the smallest key, and turns values back with another minus when it reads them.
- The loop body is the whole pattern: push, then pop when the size is more than `k`. The heap never holds more than k + 1 items.
- At the end the code pops the heap one item at a time. The order inside a heap is not sorted (it can be 2, 5, 3), so never return the raw heap when order matters.
- A min heap pops in increasing order, which is what `kLargest` returns. A max heap pops in decreasing order, so `kSmallest` fills its result from the back. `topKFrequent` also fills from the back, so the most frequent number comes first.
- In `topKFrequent` the heap is ordered by count. C++ and Python store (count, number) pairs with the count first. Java and Go compare `count` values. C# uses the count as the priority.
- The main prints [4, 5] for `kLargest([3, 1, 5, 2, 4], 2)` and [1, 2] for `kSmallest`. It prints [1, 2] for `topKFrequent([1, 1, 1, 2, 2, 3], 2)`. These match the dry runs. With k ≥ n all numbers are returned, and with k = 0 the result is empty.

## 8. Time and Space Complexity

Let n be the number of items and k the number to keep. The heap never grows past k + 1 items, so each push and pop costs O(log k).

| Approach | Time | Space | Why |
|---|---|---|---|
| Sort, then take k | O(n log n) | O(n) | Sorts all n items to keep k |
| Heap of size k | O(n log k) | O(k) | One push and at most one pop per item |
| Heap of all n, pop k | O(n + k log n) | O(n) | Build the heap in O(n), then k pops |
| Top k frequent | O(n + m log k) | O(m) | Count in O(n), heap over m distinct values |

The heap of size k is the best choice when k is much smaller than n. It is also the only one of these that works on a stream, because it never needs all items at once.

For top k frequent, m is the number of distinct values. The hash map stores m counts, which is why the space is O(m) and not O(k).

There is also **quickselect**. It finds the kth largest in O(n) time on average but takes O(n²) in the worst case. It also needs the whole array in memory.

## 9. Common Mistakes

These are the bugs beginners hit most often with top k problems.

- **Using the same heap as the goal.** A max heap for the k largest pops the largest number. That is the one you wanted to keep. Fix: use the opposite heap. Take a min heap for the largest and a max heap for the smallest.
- **Letting the heap grow to n.** Pushing everything and popping k times at the end works. But it costs O(n log n) time and O(n) space. Fix: pop right after the push whenever the size is more than k.
- **Returning the raw heap as a sorted list.** A heap only promises that the top is the smallest or the largest. Its inside order can be 2, 5, 3. Fix: pop the items one by one when the order matters.
- **Forgetting the minus sign in Python.** `heapq` is a min heap, so a max heap needs `-num` on push and another minus on read. Fix: negate on the way in and on the way out.
- **Ordering frequency pairs by the number.** Storing (number, count) makes the heap compare numbers, not counts. Fix: put the count first in the pair or compare by count in the comparator.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks for the **k largest, k smallest, k closest** or **k most frequent** items.
- It asks for the **kth largest** or **kth smallest** item.
- k is small compared with n, or the items arrive one by one as a stream.
- A full sort would work, but the question only needs part of the order.

![Decision chart. If the problem asks for the k largest, smallest or most frequent items, use a min heap of size k for the largest and a max heap of size k for the smallest.](images/heaps-top-k-elements/11-when-to-use-78ed6029.png)

*Pick the opposite heap of what you want to keep.*

### Classic Problems

- Kth Largest Element in an Array, LeetCode 215 (min heap of size k with the answer on top)
- Top K Frequent Elements, LeetCode 347 (count first and then a min heap by count, as in the example above)
- K Closest Points to Origin, LeetCode 973 (max heap of size k by distance)
- Kth Largest Element in a Stream, LeetCode 703 (min heap of size k kept between calls)
- Top K Frequent Words, LeetCode 692 (min heap by count with ties broken by the word)

## 11. Key Takeaways

- Top K finds the k largest, smallest or most frequent items without sorting everything.
- Use the opposite heap: a min heap of size k for the k largest and a max heap of size k for the k smallest.
- For each item, push it and then pop the top if the size is more than k. At the end the heap holds the answer and its top is the kth best item.
- It works because every popped item is beaten by k items already seen. So it can never be in the answer.
- It runs in O(n log k) time and O(k) space. That beats O(n log n) sorting when k is small, and it also works on streams.
- For most frequent, count with a hash map first and order the heap by count.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/top-k-frequent-elements.md) |
| 2 | [Kth Largest Element in a Stream](https://leetcode.com/problems/kth-largest-element-in-a-stream/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/kth-largest-element-in-a-stream.md) |
| 3 | [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/k-closest-points-to-origin.md) |
| 4 | [Find K Pairs with Smallest Sums](https://leetcode.com/problems/find-k-pairs-with-smallest-sums/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/find-k-pairs-with-smallest-sums.md) |
| 5 | [IPO](https://leetcode.com/problems/ipo/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Greedy/ipo.md) |
| 6 | [Kth Largest Element in an Array (Top K with a Heap)](https://leetcode.com/problems/kth-largest-element-in-an-array/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/kth-largest-element-in-an-array.md) |
