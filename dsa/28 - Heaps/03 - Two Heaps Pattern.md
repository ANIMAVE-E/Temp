# Two Heaps Pattern

*Heaps › Two Heaps Pattern*

Source: https://algorithmxlr8.io/dsa-topic/heaps-two-heaps

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/heaps-two-heaps-15c9efe9e1749a2054a0.mp4)

[![Video lesson](images/heaps-two-heaps/video-poster.webp)](https://media.algorithmxlr8.io/dsa/heaps-two-heaps-15c9efe9e1749a2054a0.mp4)

## Introduction

The **two heaps pattern** splits a changing set of numbers into a smaller half and a larger half. Each half lives in its own heap, so the numbers at the boundary between the halves can be read instantly.

Think of a class lining up by height while new students keep arriving. You do not sort the whole line again. You only need to know the tallest student of the short group and the shortest student of the tall group, because the middle of the class stands right between them.

A **heap** is a structure that always keeps one extreme value on top. A **max heap** keeps the largest value on top and a **min heap** keeps the smallest. Reading the top costs O(1), and adding or removing a value costs O(log n).

This pattern is the standard answer to "find the median of a stream". It is one of the most asked heap questions in interviews. By the end you will be able to find a running median by hand and in code, and spot other problems that need two heaps.

![A stream 5, 2, 8, 1, 9 feeds a max heap with the smaller half and a min heap with the larger half, and the median comes from the two tops](images/heaps-two-heaps/01-overview-98fb50e7.png)

*Two heaps split the numbers in half and the median comes from their tops.*

## 1. The Problem It Solves

Numbers arrive one by one, for example `5, 2, 8, 1, 9`. After each new number we must report the **median** of all numbers seen so far.

The median is the middle value once the numbers are sorted. It depends on how many numbers there are.

- If the count is **odd**, the median is the single middle element. For 1, 2, 5, 8, 9 it is 5.
- If the count is **even**, the median is the average of the two middle elements. For 1, 2, 5, 8 it is (2 + 5) / 2 = 3.5.

### The Naive Way

Keep all numbers in a list. After each insert, sort the list again and pick the middle.

![Five inserts, each followed by a full sort, giving medians 5, 3.5, 5, 3.5 and 5](images/heaps-two-heaps/02-naive-d4a89cde.png)

*The naive way sorts everything again after every new number.*

The answers are right: 5, 3.5, 5, 3.5, 5. The problem is the cost.

### Why the Naive Way Is Slow

Sorting n numbers costs O(n log n), and we sort after every one of the n inserts. That adds up to **O(n² log n)**.

A smarter list could insert each number straight into its sorted place. It still has to shift elements to make room, which costs O(n) per insert and O(n²) in total. For a stream of 100,000 numbers that is billions of steps. Yet we only ever need the one or two numbers in the middle.

## 2. The Core Idea

Split the numbers into two halves. The smaller half goes into a **max heap**, so its top is the largest of the small numbers. The larger half goes into a **min heap**, so its top is the smallest of the large numbers.

For the numbers 1, 2, 5, 8, 9 the max heap holds 1 and 2, and its top is 2. The min heap holds 5, 8 and 9, and its top is 5.

![Sorted numbers 1, 2 in the max heap with top 2 and 5, 8, 9 in the min heap with top 5, which is the median](images/heaps-two-heaps/03-core-idea-cd5e3d3f.png)

*The two tops sit right next to each other in sorted order.*

Why does this find the median? In sorted order the two tops are neighbours. 2 is the last number of the small half and 5 is the first number of the large half. The middle of the whole list is always one of these two numbers or the average of both.

Here the min heap has one extra number, so 5 is the exact middle and the median is **5**.

> 💡 **Smaller half in a max heap, larger half in a min heap.** The median always lives at the two tops, so we never need to sort.

## 3. The Balancing Rule

The tops only give the median if two rules always hold. We call them the order rule and the size rule.

- **Order rule**: every number in the max heap is ≤ every number in the min heap. This makes the max heap truly the smaller half.
- **Size rule**: the two sizes differ by at most 1. We then call the heaps **balanced**, and the middle sits at the tops.

Suppose the size rule breaks and the left has 5 numbers while the right has only 1. The true middle is then buried inside the max heap where we cannot see it.

With both rules in place there are only three possible cases. Each one tells us where the median is.

![Decision chart. Equal sizes give the average of both tops. A bigger max heap gives its own top. Otherwise the min heap top is the median.](images/heaps-two-heaps/04-balance-rule-1021b2b6.png)

*Three allowed size cases, three ways to read the median.*

| Sizes (max, min) | Median | Example heaps | Result |
|---|---|---|---|
| Equal (2 and 2) | (max top + min top) / 2 | max 2, 1 and min 5, 8 | (2 + 5) / 2 = 3.5 |
| Max heap has 1 more | max heap top | max 5, 2, 1 and min 8, 9 | 5 |
| Min heap has 1 more | min heap top | max 2, 1 and min 5, 8, 9 | 5 |

Heaps in the table are listed top first. A difference of 2 or more is never allowed, so it is fixed straight away after each insert.

## 4. How Insertion Works

Every new number goes through two steps. The first step keeps the order rule and the second step keeps the size rule.

![Flow chart. Push into the max heap if it is empty or num is at most its top. Otherwise push into the min heap. Then move a top across if the sizes differ by 2.](images/heaps-two-heaps/05-insertion-af6c7f2b.png)

*Push into the right half, then rebalance if needed.*

### Put the Number in the Correct Half

- If the max heap is empty or the number is ≤ the max heap top, push it into the max heap.
- Otherwise push it into the min heap.

This keeps the order rule. A number ≤ the max top belongs with the small numbers. A number bigger than the max top is bigger than every small number, so it may join the large half.

### Rebalance When Needed

- If one heap now has 2 more numbers than the other, pop its top and push it into the other heap.

Moving a top keeps the order rule too. The max top is the largest small number, so it can join the large half safely. In the same way the min top is the smallest large number, so it can join the small half.

One insert changes a size by only 1, so a single move is always enough to bring the difference back to at most 1.

> **Note:** The very first number has no top to compare with, so it goes into the max heap by default. Always check for an empty heap before reading its top.

## 5. Step by Step Example

Let us insert `5, 2, 8, 1, 9` one by one and read the median after each insert. Heaps are written top first.

### Insert 5

The max heap is empty, so 5 goes into it. The sizes are 1 and 0. They differ by only 1, so nothing moves. The max heap has one more number, so the median is its top: **5**.

![Max heap holds 5, min heap is empty, sizes 1 and 0, median 5](images/heaps-two-heaps/06-insert-5-43cbaf99.png)

*5 goes into the empty max heap.*

### Insert 2

2 ≤ max top 5, so 2 goes into the max heap. The max heap is now 5, 2. The sizes are 2 and 0. They differ by 2, so the size rule is broken.

![Max heap holds 2 and 5 with top 5, min heap is empty, sizes differ by 2](images/heaps-two-heaps/07-insert-2-push-ad8d7a1a.png)

*After the push the heaps are out of balance.*

To rebalance, pop the max top 5 and push it into the min heap. Now the max heap is 2 and the min heap is 5. The sizes are equal, so the median is (2 + 5) / 2 = **3.5**.

![Max heap holds 2, min heap holds 5, sizes 1 and 1, median 3.5](images/heaps-two-heaps/08-insert-2-move-f8c398a5.png)

*Moving 5 across restores balance.*

### Insert 8

8 > max top 2, so 8 goes into the min heap. The min heap is now 5, 8. The sizes are 1 and 2. They differ by only 1, so nothing moves. The min heap has one more number, so the median is its top: **5**.

![Max heap holds 2, min heap holds 5 and 8, sizes 1 and 2, median 5](images/heaps-two-heaps/09-insert-8-81ba189a.png)

*8 joins the larger half.*

### Insert 1

1 ≤ max top 2, so 1 goes into the max heap. The max heap is now 2, 1. The sizes are 2 and 2, so nothing moves. The median is (2 + 5) / 2 = **3.5**.

![Max heap holds 1 and 2 with top 2, min heap holds 5 and 8, sizes 2 and 2, median 3.5](images/heaps-two-heaps/10-insert-1-e72c98ca.png)

*1 joins the smaller half and the sizes are equal.*

### Insert 9

9 > max top 2, so 9 goes into the min heap. The min heap is now 5, 8, 9. The sizes are 2 and 3, so nothing moves. The median is the min top: **5**.

![Max heap holds 1 and 2, min heap holds 5, 8 and 9, sizes 2 and 3, median 5](images/heaps-two-heaps/11-insert-9-745659f3.png)

*The median is the top of the bigger min heap.*

| Insert | Goes to | Rebalance | Max heap | Min heap | Median |
|---|---|---|---|---|---|
| 5 | max (empty) | No (sizes 1 and 0) | 5 | empty | 5 |
| 2 | max (2 ≤ 5) | Yes (5 moves to min) | 2 | 5 | (2 + 5) / 2 = 3.5 |
| 8 | min (8 > 2) | No (sizes 1 and 2) | 2 | 5, 8 | 5 |
| 1 | max (1 ≤ 2) | No (sizes 2 and 2) | 2, 1 | 5, 8 | (2 + 5) / 2 = 3.5 |
| 9 | min (9 > 2) | No (sizes 2 and 3) | 2, 1 | 5, 8, 9 | **5** |

The medians are 5, 3.5, 5, 3.5, 5. That is exactly what the naive way found by sorting. Only one number ever moved between the heaps.

## 6. Code Implementation

`MedianFinder` holds the two heaps. `addNum` inserts one number and rebalances. `getMedian` reads the median from the tops. Call `getMedian` only after at least one number has been added.

C# uses PascalCase names. Python uses snake_case names. Python's `heapq` and Go's `container/heap` only give a min heap. So in those two languages the max heap stores negated numbers. Pushing -5 makes 5 come out on top.

**cpp**

```cpp
#include <iostream>
#include <queue>
#include <vector>
using namespace std;

class MedianFinder {
public:
    priority_queue<int> maxHeap;
    priority_queue<int, vector<int>, greater<int>> minHeap;

    void addNum(int num) {
        if (maxHeap.empty() || num <= maxHeap.top()) {
            maxHeap.push(num);
        } else {
            minHeap.push(num);
        }
        if (maxHeap.size() > minHeap.size() + 1) {
            minHeap.push(maxHeap.top());
            maxHeap.pop();
        } else if (minHeap.size() > maxHeap.size() + 1) {
            maxHeap.push(minHeap.top());
            minHeap.pop();
        }
    }

    double getMedian() {
        if (maxHeap.size() == minHeap.size()) {
            return ((double)maxHeap.top() + minHeap.top()) / 2.0;
        } else if (maxHeap.size() > minHeap.size()) {
            return maxHeap.top();
        } else {
            return minHeap.top();
        }
    }
};

int main() {
    MedianFinder finder;
    vector<int> nums = {5, 2, 8, 1, 9};
    for (int num : nums) {
        finder.addNum(num);
        cout << finder.getMedian() << endl;
    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static String show(double value) {
        if (value == Math.floor(value)) {
            return String.valueOf((long) value);
        }
        return String.valueOf(value);
    }

    public static void main(String[] args) {
        MedianFinder finder = new MedianFinder();
        int[] nums = {5, 2, 8, 1, 9};
        for (int num : nums) {
            finder.addNum(num);
            System.out.println(show(finder.getMedian()));
        }
    }
}

class MedianFinder {
    PriorityQueue<Integer> maxHeap;
    PriorityQueue<Integer> minHeap;

    MedianFinder() {
        maxHeap = new PriorityQueue<>(Collections.reverseOrder());
        minHeap = new PriorityQueue<>();
    }

    void addNum(int num) {
        if (maxHeap.isEmpty() || num <= maxHeap.peek()) {
            maxHeap.offer(num);
        } else {
            minHeap.offer(num);
        }
        if (maxHeap.size() > minHeap.size() + 1) {
            minHeap.offer(maxHeap.poll());
        } else if (minHeap.size() > maxHeap.size() + 1) {
            maxHeap.offer(minHeap.poll());
        }
    }

    double getMedian() {
        if (maxHeap.size() == minHeap.size()) {
            return ((double) maxHeap.peek() + minHeap.peek()) / 2.0;
        } else if (maxHeap.size() > minHeap.size()) {
            return maxHeap.peek();
        } else {
            return minHeap.peek();
        }
    }
}

```

**python**

```python
import heapq


class MedianFinder:
    def __init__(self):
        self.max_heap = []
        self.min_heap = []

    def add_num(self, num):
        if not self.max_heap or num <= -self.max_heap[0]:
            heapq.heappush(self.max_heap, -num)
        else:
            heapq.heappush(self.min_heap, num)
        if len(self.max_heap) > len(self.min_heap) + 1:
            heapq.heappush(self.min_heap, -heapq.heappop(self.max_heap))
        elif len(self.min_heap) > len(self.max_heap) + 1:
            heapq.heappush(self.max_heap, -heapq.heappop(self.min_heap))

    def get_median(self):
        if len(self.max_heap) == len(self.min_heap):
            return (-self.max_heap[0] + self.min_heap[0]) / 2.0
        elif len(self.max_heap) > len(self.min_heap):
            return -self.max_heap[0]
        else:
            return self.min_heap[0]


if __name__ == "__main__":
    finder = MedianFinder()
    for num in [5, 2, 8, 1, 9]:
        finder.add_num(num)
        print(finder.get_median())

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class MedianFinder
{
    PriorityQueue<int, int> maxHeap = new PriorityQueue<int, int>(Comparer<int>.Create((a, b) => b.CompareTo(a)));
    PriorityQueue<int, int> minHeap = new PriorityQueue<int, int>();

    public void AddNum(int num)
    {
        if (maxHeap.Count == 0 || num <= maxHeap.Peek())
        {
            maxHeap.Enqueue(num, num);
        }
        else
        {
            minHeap.Enqueue(num, num);
        }
        if (maxHeap.Count > minHeap.Count + 1)
        {
            int top = maxHeap.Dequeue();
            minHeap.Enqueue(top, top);
        }
        else if (minHeap.Count > maxHeap.Count + 1)
        {
            int top = minHeap.Dequeue();
            maxHeap.Enqueue(top, top);
        }
    }

    public double GetMedian()
    {
        if (maxHeap.Count == minHeap.Count)
        {
            return ((double)maxHeap.Peek() + minHeap.Peek()) / 2.0;
        }
        else if (maxHeap.Count > minHeap.Count)
        {
            return maxHeap.Peek();
        }
        else
        {
            return minHeap.Peek();
        }
    }
}

class Program
{
    static void Main()
    {
        MedianFinder finder = new MedianFinder();
        int[] nums = { 5, 2, 8, 1, 9 };
        foreach (int num in nums)
        {
            finder.AddNum(num);
            Console.WriteLine(finder.GetMedian());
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
	n := len(old)
	x := old[n-1]
	*h = old[:n-1]
	return x
}

type MedianFinder struct {
	maxHeap *IntHeap
	minHeap *IntHeap
}

func NewMedianFinder() *MedianFinder {
	return &MedianFinder{maxHeap: &IntHeap{}, minHeap: &IntHeap{}}
}

func (m *MedianFinder) addNum(num int) {
	if m.maxHeap.Len() == 0 || num <= -(*m.maxHeap)[0] {
		heap.Push(m.maxHeap, -num)
	} else {
		heap.Push(m.minHeap, num)
	}
	if m.maxHeap.Len() > m.minHeap.Len()+1 {
		heap.Push(m.minHeap, -heap.Pop(m.maxHeap).(int))
	} else if m.minHeap.Len() > m.maxHeap.Len()+1 {
		heap.Push(m.maxHeap, -heap.Pop(m.minHeap).(int))
	}
}

func (m *MedianFinder) getMedian() float64 {
	if m.maxHeap.Len() == m.minHeap.Len() {
		return (float64(-(*m.maxHeap)[0]) + float64((*m.minHeap)[0])) / 2.0
	}
	if m.maxHeap.Len() > m.minHeap.Len() {
		return float64(-(*m.maxHeap)[0])
	}
	return float64((*m.minHeap)[0])
}

func main() {
	finder := NewMedianFinder()
	for _, num := range []int{5, 2, 8, 1, 9} {
		finder.addNum(num)
		fmt.Println(finder.getMedian())
	}
}

```

- `maxHeap` holds the smaller half and `minHeap` holds the larger half. In Java and C# the max heap is a priority queue with a reversed comparer.
- The first `if` in `addNum` puts the number in the correct half. An empty max heap or `num ≤` its top sends the number left. Anything else goes right.
- The second `if` and its `else if` do the rebalancing. When one heap has 2 more numbers, its top moves to the other heap.
- In `getMedian` equal sizes return the average of both tops. The tops are turned into `double` before adding. This stops two large ints from overflowing, and it makes 2 and 5 give 3.5 instead of 3.
- Otherwise the bigger heap holds the extra number, and its top is the median.
- In Go, `IntHeap` is the small type that `container/heap` needs, and `NewMedianFinder` creates the two empty heaps.
- In `main` we add 5, 2, 8, 1, 9 and print the median after each one. The output is 5, 3.5, 5, 3.5, 5. That matches the dry run.

## 7. Beyond the Median

The same two heap idea works whenever you must keep two groups and quickly read the edge values of each. Here are the two most common examples.

### Sliding window median

You are given an array and a size k. Find the median of every **window**, which means every block of k neighbouring elements. Take `[3, 1, 5, 2, 4]` with `k = 3`.

| Window | Sorted | Median |
|---|---|---|
| 3, 1, 5 | 1, 3, 5 | 3 |
| 1, 5, 2 | 1, 2, 5 | 2 |
| 5, 2, 4 | 2, 4, 5 | 4 |

Use the same two heaps. When the window slides, add the new number with the usual two steps and remove the number that leaves.

A heap cannot delete a value from its middle cheaply. So we use **lazy deletion**. We note the leaving number in a hash map of numbers to delete and pop it only when it reaches a top. The sizes used for balancing count only the numbers still inside the window.

### IPO to Maximise Capital

Each project has a **capital**. This is the money you must already have to start it. It also has a **profit**, which is added to your money when the project is done. Capital is not spent. Start with `W = 0` and finish at most `k = 2` projects. Each project is written as (profit, capital). The projects are (1, 0), (3, 1) and (5, 2).

- A **min heap by capital** holds the projects we cannot afford yet, cheapest first.
- A **max heap by profit** holds the projects we can afford now, most profitable first.
- Each round, move every project with capital ≤ W from the min heap to the max heap. Then take the top of the max heap and add its profit to W. Repeat this k times.

![With W = 0 only project (1, 0) is affordable and W becomes 1. Then (3, 1) is affordable and W becomes 4. Project (5, 2) is never picked.](images/heaps-two-heaps/12-ipo-5a7dcb36.png)

*Two heaps pick the best affordable project each round.*

Round 1: with W = 0 only (1, 0) is affordable, so W = 0 + 1 = 1. Round 2: with W = 1, (3, 1) becomes affordable. It is the only project in the max heap, so W = 1 + 3 = 4. (5, 2) needs capital 2, which W did not have in either round. So it is never picked. The answer is **4**.

## 8. Time and Space Complexity

Each insert does at most three heap operations. There is one push to place the number, then one pop and one push to rebalance. Reading the median only looks at the tops.

| Operation or Approach | Time | Space | Why |
|---|---|---|---|
| Naive (sort after every insert) | O(n log n) per insert, O(n² log n) total | O(n) | A full sort each time |
| Sorted list (insert in place) | O(n) per insert, O(n²) total | O(n) | Shifting elements to make room |
| Two heaps addNum | O(log n) | O(1) extra | At most 3 heap operations |
| Two heaps getMedian | O(1) | O(1) | Only reads the two tops |
| Two heaps over n inserts | O(n log n) | O(n) | n inserts of O(log n) each |

Space is O(n) because every number is stored in exactly one of the two heaps. The two heaps together never hold more numbers than the stream gave us.

For the sliding window median the cost is O(n log n) in the worst case, because lazy deletion may keep old numbers inside the heaps for a while.

## 9. Common Mistakes

These are the bugs beginners hit most often with two heaps.

- **Swapping the heap types.** Putting the smaller half in a min heap hides its largest value. That is the very value next to the median. Fix: keep the smaller half in a max heap and the larger half in a min heap.
- **Reading the top of an empty heap.** The first insert has nothing to compare with and crashes. Fix: check whether the max heap is empty before reading its top.
- **Forgetting to rebalance.** Without the rebalance step every small number piles into the max heap. The tops then stop being the middle. Fix: after every insert, check both directions of the size rule.
- **Integer division in the even case.** With ints (2 + 5) / 2 gives 3 instead of 3.5. Adding two huge ints can also overflow. Fix: convert to double first and divide by 2.0.
- **Forgetting the minus sign in Python or Go.** The max heap stores negated numbers. Its real top is `-max_heap[0]` and not `max_heap[0]`. Fix: negate on every push, pop and peek of the max heap.
- **Comparing with the wrong top when placing a number.** Comparing with the min top alone breaks when the min heap is empty. Fix: always compare with the max heap top, as the code does.

## 10. When To Use It

Look for these signals in the problem statement.

- Numbers **arrive one by one** or change over time, and an answer is needed after each change.
- The question asks for the **median** or the middle of the data.
- The data splits into a **smaller group and a larger group**, and you need the edge value of each.
- You must keep picking the **best option among the ones allowed right now**, and more options open up over time.

![Decision chart. If numbers keep arriving and you need the boundary of two groups, use two heaps. Otherwise sort once or use one heap.](images/heaps-two-heaps/13-when-to-use-6a8175a9.png)

*Changing data plus a boundary between two groups points to two heaps.*

### Classic Problems

- Find Median from Data Stream, LeetCode 295 (the example above)
- Sliding Window Median, LeetCode 480 (two heaps with lazy deletion)
- IPO, LeetCode 502 (min heap by capital, max heap by profit)
- Find Right Interval, LeetCode 436 (one heap by end, one by start)

## 11. Key Takeaways

- The two heaps pattern keeps the smaller half of the numbers in a max heap and the larger half in a min heap.
- Two rules make it work. Every number on the left is ≤ every number on the right. The sizes differ by at most 1.
- Insert in two steps. Push into the correct half, then move one top across if the sizes differ by 2.
- Equal sizes give median = (max top + min top) / 2. Otherwise the median is the top of the bigger heap.
- Each insert costs O(log n) and reading the median costs O(1). Space is O(n). That is far better than a full sort after every number.
- The same idea solves sliding window median (with lazy deletion). It also solves IPO with one heap of locked options and one heap of open ones.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/find-median-from-data-stream.md) |
| 2 | [Sliding Window Median](https://leetcode.com/problems/sliding-window-median/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Deque/sliding-window-median.md) |
