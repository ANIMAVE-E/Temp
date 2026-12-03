# Introduction to Monotonic Queue

*Queues › Monotonic Queue*

> Understand how monotonic queues help keep track of maximum or minimum values efficiently

Source: https://algorithmxlr8.io/dsa-topic/monotonic-queue-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/monotonic-queue-introduction-ba3b671395b98f20d410.mp4)

[![Video lesson](images/monotonic-queue-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/monotonic-queue-introduction-ba3b671395b98f20d410.mp4)

## Introduction

A **monotonic queue** is a queue that keeps its values in sorted order at all times. It is built on a **deque**, a queue you can add to or remove from at both ends. It gives you the biggest or smallest value of a moving window in O(1).

Think of a cricket selector at a trial where every player stays for only three days. A new player arrives who is better than an older one still in the trial. The selector stops watching the older player. He is weaker and he will leave sooner, so he can never be the best pick.

Interview questions like Sliding Window Maximum ask for the largest value in every window of size k. The simple way costs O(n × k). A monotonic queue answers every window in **O(n)**. It also shows up inside harder problems on prefix sums and dynamic programming.

By the end of this doc you will be able to build a monotonic queue by hand and code it to find window maximums and minimums in O(n).

![The array 4, 3, 8, 2, 6, 5 with k = 3 goes through a monotonic queue in one pass and gives the window maxima 8, 8, 8, 6](images/monotonic-queue-introduction/01-overview-bdc6fba3.png)

*One pass through the queue gives the maximum of every window.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `arr = [4, 3, 8, 2, 6, 5]` and `k = 3`, find the **maximum of every window of size 3** as it slides from left to right.

A **window** is a block of k neighbouring cells. It moves one step to the right each time. An array of n cells has n − k + 1 windows, so here we have 6 − 3 + 1 = 4 windows.

### The Naive Way

The first idea is to read every cell of every window and keep the biggest one.

| Window | Cells | Max |
|---|---|---|
| 1 | 4, 3, 8 | 8 |
| 2 | 3, 8, 2 | 8 |
| 3 | 8, 2, 6 | 8 |
| 4 | 2, 6, 5 | 6 |

The answer is **[8, 8, 8, 6]**. It works, but we read 3 cells for each of the 4 windows.

![Four windows scanned from scratch with maxima 8, 8, 8 and 6, which is 12 cells read in total](images/monotonic-queue-introduction/02-brute-force-c6859742.png)

*The naive way scans every window again: 4 windows × 3 cells.*

### Why the Naive Way Is Slow

Each window costs k steps and there are n − k + 1 windows. That is about n × k work, written **O(n × k)**.

For n = 100,000 and k = 50,000 that is about 2.5 billion steps. Most of it is wasted because two neighbouring windows share k − 1 cells.

The running sum trick of sliding window does not help here. When the biggest value leaves the window you cannot subtract it out. You need to know the next biggest value at once. A monotonic queue keeps exactly that ready.

## 2. The Core Idea

Look at the first window 4, 3, 8. The value 8 came after 4 and 3. It is also bigger than both.

Windows only move to the right. So 4 and 3 will leave the window before 8 does. As long as they are inside, 8 is inside too and beats them. That means 4 and 3 can **never** be the maximum again.

![Cells 4 and 3 at indices 0 and 1 are marked useless because the newer and bigger 8 at index 2 arrived](images/monotonic-queue-introduction/03-core-idea-f1f3f57a.png)

*Older and smaller values become useless the moment a bigger value arrives.*

So we keep only the values that still have a chance to be the maximum. We call them **candidates**. When a new value arrives, every older candidate that is smaller than it is thrown out.

After this rule the candidates are always in **decreasing order** from oldest to newest. Each one survived only because it is not smaller than anything that came after it. The oldest candidate is the biggest, so the window maximum always sits at the front.

> 💡 **When a new value arrives, remove every older value that is smaller than it.** Those values can never be the maximum again.

Why is this safe? A removed value is older, so it leaves the window first. It is also smaller, so it loses to the new value in every window they share. Throwing it out never changes any answer.

## 3. What Monotonic Means

**Monotonic** means the values move in only one direction. They either never go down or never go up.

![1, 3, 5, 7 is always up and monotonic. 9, 6, 4, 2 is always down and monotonic. 3, 7, 2, 8 goes up and down and is not monotonic](images/monotonic-queue-introduction/04-monotonic-9393b899.png)

*A monotonic sequence moves in one direction only.*

- In a **monotonic increasing** sequence each value is greater than or equal to the one before it. An example is 1, 3, 5, 7.
- In a **monotonic decreasing** sequence each value is smaller than or equal to the one before it. An example is 9, 6, 4, 2.
- A sequence that goes up and down like 3, 7, 2, 8 is not monotonic.

A **monotonic queue** is a queue whose values always form one of these sequences when read from front to back. For the window maximum we use a decreasing one.

> **Note:** Our queue keeps equal values. Strictly speaking that makes it *non increasing*, but most books still call it decreasing and so does this doc.

## 4. How It Works

A plain queue only lets you remove from the front. We also need to remove from the back. So we use a deque, short for double ended queue. A deque lets you add or remove at both ends in O(1).

![A deque with 9 at the front, 7 in the middle and 4 at the back. Values go down from front to back and the front is the window max](images/monotonic-queue-introduction/05-deque-ends-4c0313ca.png)

*In a decreasing deque the front always holds the biggest value.*

### Store Indices Not Values

The deque stores the **index** of each candidate, not its value. We read the value as `arr[index]`.

The index tells us when a candidate has left the window. A bare value cannot tell us that.

### The Three Moves

For each new index `i` we make three moves in this order.

- **Drop the expired front**: the current window covers indices `i − k + 1` to `i`. If the front index is smaller than `i − k + 1` it has left the window. Pop it from the front.
- **Pop smaller values from the back**: while the value at the back is smaller than `arr[i]`, pop it. Then push `i` at the back.
- **Read the answer**: once `i ≥ k − 1` the window is full. Its maximum is the value at the front index.

Here is the back move on its own. The deque holds 9, 7, 4 and the value 8 arrives.

![8 arrives at a deque holding 9, 7, 4. It pops 4 and 7 because they are smaller and stops at 9. The deque becomes 9, 8](images/monotonic-queue-introduction/06-push-rule-bc0a6593.png)

*8 pops the smaller values 4 and 7 and stops at the bigger 9.*

8 pops 4 and then 7. It stops at 9 because 9 is bigger. The deque is now 9, 8 and it is still decreasing.

> **Note:** The front check is an `if` and the back check is a `while`. The window moves one cell per step, so at most one index can expire. Many smaller values can sit at the back, so they may all need popping.

## 5. Step by Step Example

Let us run the decreasing queue on `arr = [4, 3, 8, 2, 6, 5]` with `k = 3`. `dq` is the deque of indices. `result` collects one maximum for each full window.

### The First Two Values

At i = 0 the deque is empty, so we push 0. At i = 1 the value 3 is not bigger than 4 at the back. Nothing is popped and we push 1.

Now `dq = [0, 1]` with values 4, 3. The window is not full yet because 1 is less than k − 1 = 2. So we record nothing.

![Indices 0 and 1 with values 4 and 3 are in the deque. Indices 2 to 5 are not reached yet](images/monotonic-queue-introduction/07-first-two-4ca8d58f.png)

*After two steps the deque holds 4, 3 and no window is full yet.*

### 8 Clears the Deque

At i = 2 the window is 0 to 2. Front index 0 is still inside. The 3 at the back is smaller than 8, so pop it. The 4 is also smaller, so pop it too. Then push 2.

Now `dq = [2]` with value 8. The window is full, so `result[0] = arr[2] = 8`.

![8 at index 2 pops 4 and 3. The deque is 2 with value 8 and the max of window 0 to 2 is 8](images/monotonic-queue-introduction/08-eight-pops-c63c135b.png)

*8 pops both older values. The first window maximum is 8.*

### 2 Joins Behind 8

At i = 3 the window is 1 to 3. Front index 2 is inside. 8 is bigger than 2, so nothing is popped. Push 3.

Now `dq = [2, 3]` with values 8, 2. So `result[1] = 8`.

![The deque holds indices 2 and 3 with values 8 and 2. The max of window 1 to 3 is 8](images/monotonic-queue-introduction/09-two-joins-d45ee6b1.png)

*2 is smaller than 8, so it simply joins at the back.*

### 6 Pops 2

At i = 4 the window is 2 to 4. Front index 2 is still inside because 2 is not less than 2. The 2 at the back is smaller than 6, so pop it. 8 is bigger, so stop. Push 4.

Now `dq = [2, 4]` with values 8, 6. So `result[2] = 8`.

![6 at index 4 pops 2 at index 3 while 8 at index 2 stays. The deque is 2, 4 and the max of window 2 to 4 is 8](images/monotonic-queue-introduction/10-six-pops-2655f73a.png)

*6 pops the smaller 2 but stops at 8.*

### The Front Expires

At i = 5 the window is 3 to 5. Front index 2 is less than 3, so 8 has left the window. Pop it from the front.

Next the 6 at the back is bigger than 5, so nothing is popped. Push 5. Now `dq = [4, 5]` with values 6, 5. So `result[3] = arr[4] = 6`.

![Index 2 with value 8 has expired and is popped from the front. The deque is 4, 5 with values 6 and 5 and the max is 6](images/monotonic-queue-introduction/11-front-expires-7e900635.png)

*8 leaves from the front. The new front 6 is the last window maximum.*

| i | arr[i] | Window | Removed | dq (values) | Max |
|---|---|---|---|---|---|
| 0 | 4 | not full | none | [0] (4) | none |
| 1 | 3 | not full | none | [0, 1] (4, 3) | none |
| 2 | 8 | 0 to 2 | back: 3, 4 | [2] (8) | 8 |
| 3 | 2 | 1 to 3 | none | [2, 3] (8, 2) | 8 |
| 4 | 6 | 2 to 4 | back: 2 | [2, 4] (8, 6) | 8 |
| 5 | 5 | 3 to 5 | front: 8 | [4, 5] (6, 5) | 6 |

The answer is **[8, 8, 8, 6]**, the same as the naive way.

Count the work. Each of the 6 indices was pushed once. Only 4 were ever removed. No index was pushed twice or popped twice. That is the whole reason the method is fast.

## 6. Two Types of Monotonic Queue

The same idea works for the minimum. Only the comparison at the back changes.

![A decreasing queue has the max at the front and gives window maxima 8, 8, 8, 6. An increasing queue has the min at the front and gives window minima 3, 2, 2, 2](images/monotonic-queue-introduction/12-two-types-553c85de.png)

*Decreasing gives the maximum and increasing gives the minimum.*

### Decreasing Queue for the Maximum

Values go down from front to back, so the front is the biggest. A new value pops every smaller value from the back. This is the queue we just traced.

### Increasing Queue for the Minimum

Values go up from front to back, so the front is the smallest. A new value pops every **bigger** value from the back.

Here it is on the same array with k = 3. No front index expires in this run.

| i | arr[i] | Popped from back | dq (values) | Min |
|---|---|---|---|---|
| 0 | 4 | none | [0] (4) | none |
| 1 | 3 | 4 | [1] (3) | none |
| 2 | 8 | none | [1, 2] (3, 8) | 3 |
| 3 | 2 | 8, 3 | [3] (2) | 2 |
| 4 | 6 | none | [3, 4] (2, 6) | 2 |
| 5 | 5 | 6 | [3, 5] (2, 5) | 2 |

The window minimums are **[3, 2, 2, 2]**. Check them against the windows 4, 3, 8 and 3, 8, 2 and 8, 2, 6 and 2, 6, 5.

> 💡 **For the maximum keep a decreasing queue and pop smaller values. For the minimum keep an increasing queue and pop bigger values.**

## 7. Code Implementation

`slidingWindowMax` returns the maximum of every window of size k using a decreasing deque. `slidingWindowMin` is the same code with one comparison flipped. It keeps an increasing deque and returns the minimums. The `main` function runs both on the example and prints the answers.

C# uses PascalCase names and a `LinkedList` as the deque. Go uses a slice where `dq[1:]` drops the front and `dq[:len(dq)-1]` drops the back. Python uses snake_case names and `collections.deque`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <deque>
using namespace std;

vector<int> slidingWindowMax(const vector<int>& arr, int k) {
    int n = arr.size();
    vector<int> result(n - k + 1);
    deque<int> dq;
    for (int i = 0; i < n; i++) {
        if (!dq.empty() && dq.front() < i - k + 1) {
            dq.pop_front();
        }
        while (!dq.empty() && arr[dq.back()] < arr[i]) {
            dq.pop_back();
        }
        dq.push_back(i);
        if (i >= k - 1) {
            result[i - k + 1] = arr[dq.front()];
        }
    }
    return result;
}

vector<int> slidingWindowMin(const vector<int>& arr, int k) {
    int n = arr.size();
    vector<int> result(n - k + 1);
    deque<int> dq;
    for (int i = 0; i < n; i++) {
        if (!dq.empty() && dq.front() < i - k + 1) {
            dq.pop_front();
        }
        while (!dq.empty() && arr[dq.back()] > arr[i]) {
            dq.pop_back();
        }
        dq.push_back(i);
        if (i >= k - 1) {
            result[i - k + 1] = arr[dq.front()];
        }
    }
    return result;
}

void printAll(const vector<int>& values) {
    for (int i = 0; i < (int)values.size(); i++) {
        cout << values[i] << (i + 1 < (int)values.size() ? " " : "\n");
    }
}

int main() {
    vector<int> arr = {4, 3, 8, 2, 6, 5};
    printAll(slidingWindowMax(arr, 3));
    printAll(slidingWindowMin(arr, 3));
    return 0;
}

```

**java**

```java
import java.util.ArrayDeque;
import java.util.Deque;

public class Main {
    static int[] slidingWindowMax(int[] arr, int k) {
        int n = arr.length;
        int[] result = new int[n - k + 1];
        Deque<Integer> dq = new ArrayDeque<>();
        for (int i = 0; i < n; i++) {
            if (!dq.isEmpty() && dq.peekFirst() < i - k + 1) {
                dq.pollFirst();
            }
            while (!dq.isEmpty() && arr[dq.peekLast()] < arr[i]) {
                dq.pollLast();
            }
            dq.offerLast(i);
            if (i >= k - 1) {
                result[i - k + 1] = arr[dq.peekFirst()];
            }
        }
        return result;
    }

    static int[] slidingWindowMin(int[] arr, int k) {
        int n = arr.length;
        int[] result = new int[n - k + 1];
        Deque<Integer> dq = new ArrayDeque<>();
        for (int i = 0; i < n; i++) {
            if (!dq.isEmpty() && dq.peekFirst() < i - k + 1) {
                dq.pollFirst();
            }
            while (!dq.isEmpty() && arr[dq.peekLast()] > arr[i]) {
                dq.pollLast();
            }
            dq.offerLast(i);
            if (i >= k - 1) {
                result[i - k + 1] = arr[dq.peekFirst()];
            }
        }
        return result;
    }

    static void printAll(int[] values) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < values.length; i++) {
            if (i > 0) {
                sb.append(" ");
            }
            sb.append(values[i]);
        }
        System.out.println(sb);
    }

    public static void main(String[] args) {
        int[] arr = {4, 3, 8, 2, 6, 5};
        printAll(slidingWindowMax(arr, 3));
        printAll(slidingWindowMin(arr, 3));
    }
}

```

**python**

```python
from collections import deque


def sliding_window_max(arr, k):
    n = len(arr)
    result = [0] * (n - k + 1)
    dq = deque()
    for i in range(n):
        if dq and dq[0] < i - k + 1:
            dq.popleft()
        while dq and arr[dq[-1]] < arr[i]:
            dq.pop()
        dq.append(i)
        if i >= k - 1:
            result[i - k + 1] = arr[dq[0]]
    return result


def sliding_window_min(arr, k):
    n = len(arr)
    result = [0] * (n - k + 1)
    dq = deque()
    for i in range(n):
        if dq and dq[0] < i - k + 1:
            dq.popleft()
        while dq and arr[dq[-1]] > arr[i]:
            dq.pop()
        dq.append(i)
        if i >= k - 1:
            result[i - k + 1] = arr[dq[0]]
    return result


if __name__ == "__main__":
    arr = [4, 3, 8, 2, 6, 5]
    print(*sliding_window_max(arr, 3))
    print(*sliding_window_min(arr, 3))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int[] SlidingWindowMax(int[] arr, int k)
    {
        int n = arr.Length;
        int[] result = new int[n - k + 1];
        LinkedList<int> dq = new LinkedList<int>();
        for (int i = 0; i < n; i++)
        {
            if (dq.Count > 0 && dq.First.Value < i - k + 1)
            {
                dq.RemoveFirst();
            }
            while (dq.Count > 0 && arr[dq.Last.Value] < arr[i])
            {
                dq.RemoveLast();
            }
            dq.AddLast(i);
            if (i >= k - 1)
            {
                result[i - k + 1] = arr[dq.First.Value];
            }
        }
        return result;
    }

    static int[] SlidingWindowMin(int[] arr, int k)
    {
        int n = arr.Length;
        int[] result = new int[n - k + 1];
        LinkedList<int> dq = new LinkedList<int>();
        for (int i = 0; i < n; i++)
        {
            if (dq.Count > 0 && dq.First.Value < i - k + 1)
            {
                dq.RemoveFirst();
            }
            while (dq.Count > 0 && arr[dq.Last.Value] > arr[i])
            {
                dq.RemoveLast();
            }
            dq.AddLast(i);
            if (i >= k - 1)
            {
                result[i - k + 1] = arr[dq.First.Value];
            }
        }
        return result;
    }

    static void PrintAll(int[] values)
    {
        Console.WriteLine(string.Join(" ", values));
    }

    static void Main()
    {
        int[] arr = { 4, 3, 8, 2, 6, 5 };
        PrintAll(SlidingWindowMax(arr, 3));
        PrintAll(SlidingWindowMin(arr, 3));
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

func slidingWindowMax(arr []int, k int) []int {
	n := len(arr)
	result := make([]int, n-k+1)
	dq := []int{}
	for i := 0; i < n; i++ {
		if len(dq) > 0 && dq[0] < i-k+1 {
			dq = dq[1:]
		}
		for len(dq) > 0 && arr[dq[len(dq)-1]] < arr[i] {
			dq = dq[:len(dq)-1]
		}
		dq = append(dq, i)
		if i >= k-1 {
			result[i-k+1] = arr[dq[0]]
		}
	}
	return result
}

func slidingWindowMin(arr []int, k int) []int {
	n := len(arr)
	result := make([]int, n-k+1)
	dq := []int{}
	for i := 0; i < n; i++ {
		if len(dq) > 0 && dq[0] < i-k+1 {
			dq = dq[1:]
		}
		for len(dq) > 0 && arr[dq[len(dq)-1]] > arr[i] {
			dq = dq[:len(dq)-1]
		}
		dq = append(dq, i)
		if i >= k-1 {
			result[i-k+1] = arr[dq[0]]
		}
	}
	return result
}

func printAll(values []int) {
	fmt.Println(strings.Trim(fmt.Sprint(values), "[]"))
}

func main() {
	arr := []int{4, 3, 8, 2, 6, 5}
	printAll(slidingWindowMax(arr, 3))
	printAll(slidingWindowMin(arr, 3))
}

```

- `dq` holds indices. Their values go down from front to back, so the value at the front index is the window maximum.
- `i - k + 1` is the first index of the current window. A front index below it has left the window and is popped. One `if` is enough because only one index can leave per step.
- The `while` loop pops every back index whose value is smaller than `arr[i]`. Those values can never be the maximum again.
- Pushing `i` after the pops keeps the deque in order.
- `i >= k - 1` means the window is full. The answer goes to `result[i - k + 1]`, the slot for the window that starts at that index.
- In `slidingWindowMin` the `while` pops values that are bigger instead of smaller. For the example `main` prints 8 8 8 6 and then 3 2 2 2. These match the dry runs. The code assumes 1 ≤ k ≤ n.

## 8. Time and Space Complexity

Each index is pushed into the deque once and popped at most once. So over the whole run the deque does at most 2n operations.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive (scan every window) | O(n × k) | O(1) | n − k + 1 windows, k cells each |
| Monotonic queue | O(n) | O(k) | Each index pushed once and popped at most once |

The `while` inside the `for` looks like O(n × k). It is not. Every pop removes an index that was pushed earlier, and an index can be popped only once. So all the `while` loops together run at most n times.

Counting the total work over the whole run like this is called **amortised analysis**. One step can be slow, but the average cost per step is still O(1).

Space is O(k) for the deque because it only holds indices from the current window. The result array needs n − k + 1 more cells, but that is the output.

## 9. Common Mistakes

These are the bugs beginners hit most often with a monotonic queue.

- **Storing values instead of indices.** With only values you cannot tell when the front has left the window. Fix: store indices and read values through `arr[index]`.
- **Popping from the wrong end.** Smaller values leave from the back. Expired indices leave from the front. Fix: new arrivals work at the back and the answer is read at the front.
- **An off by one expiry check.** The window starts at `i - k + 1`, so the test is `front < i - k + 1`. Writing `front < i - k` keeps one extra cell. Fix: test it by hand. At i = 5 with k = 3 the index 2 must go.
- **Reading the answer too early.** Before i reaches k − 1 the window is not full. Fix: record only when `i >= k - 1`.
- **Reading before pushing the new value.** If you read the front before pushing `i`, a new biggest value is missed. Fix: drop the expired front, pop the back, push `i` and only then read the front.
- **Mixing up the two types.** A decreasing queue gives the maximum and an increasing queue gives the minimum. Fix: for the maximum pop values smaller than the new one. For the minimum pop values that are bigger.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks for the **maximum** or **minimum** of every window of size k.
- A window moves forward and you need its best value after every move.
- A window must stay valid while its largest minus its smallest value stays within a limit.
- A dynamic programming formula needs the best value among the last k states.

![Decision: if the problem asks for the max or min of every sliding window, use a decreasing queue for the maximum and an increasing queue for the minimum](images/monotonic-queue-introduction/13-when-to-use-a0577fd6.png)

*First check for a sliding max or min, then pick the queue type.*

### Classic Problems

- Sliding Window Maximum, LeetCode 239 (decreasing queue, the example above)
- Longest Continuous Subarray With Absolute Diff Less Than or Equal to Limit, LeetCode 1438 (one decreasing and one increasing queue)
- Shortest Subarray with Sum at Least K, LeetCode 862 (increasing queue of prefix sums)
- Constrained Subsequence Sum, LeetCode 1425 (decreasing queue over DP values)
- Jump Game VI, LeetCode 1696 (decreasing queue over DP values)

> **Note:** If a problem asks for the next greater or next smaller element instead, use a monotonic stack. It removes useless values in the same way but works from one end only.

## 11. Key Takeaways

- A monotonic queue is a deque whose values stay in decreasing or increasing order from front to back.
- When a newer value beats an older one, the older one can never be the answer again. So it is popped from the back.
- The front holds the answer. It is the maximum in a decreasing queue and the minimum in an increasing one.
- Store indices so you can drop the front once it leaves the window, using the check `front < i - k + 1`.
- Each index is pushed once and popped at most once. So all windows are answered in O(n) time and O(k) space.
- Reach for it when a problem asks for the max or min of every sliding window.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Jump Game VI](https://leetcode.com/problems/jump-game-vi/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/jump-game-vi.md) |
| 2 | [Longest Continuous Subarray With Absolute Diff Less Than or Equal to Limit](https://leetcode.com/problems/longest-continuous-subarray-with-absolute-diff-less-than-or-equal-to-limit/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/longest-continuous-subarray-with-absolute-diff-less-than-or-equal-to-limit.md) |
| 3 | [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/sliding-window-maximum.md) |
| 4 | [Max Value of Equation](https://leetcode.com/problems/max-value-of-equation/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/max-value-of-equation.md) |
