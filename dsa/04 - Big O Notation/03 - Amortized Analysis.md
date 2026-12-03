# Amortized Analysis

> Understand amortized analysis for operations that have occasional high costs

Source: https://algorithmxlr8.io/dsa-topic/amortized-analysis

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/amortized-analysis-d0da015ee3785d54d3d3.mp4)

[![Video lesson](images/amortized-analysis/video-poster.webp)](https://media.algorithmxlr8.io/dsa/amortized-analysis-d0da015ee3785d54d3d3.mp4)

## Introduction

**Amortized analysis** finds the average cost of one operation over a long sequence of operations, when most operations are cheap and only a few are expensive.

Think of a cricket season pass. One match ticket costs ₹500, but a season pass costs ₹5000 once and covers all 20 matches. The day you buy it feels costly. Every match after that feels free. The fair cost of one match is ₹5000 ÷ 20 = **₹250**. That fair share is the amortized cost.

Plain worst case analysis can make a fast data structure look slow. Dynamic arrays (`vector`, `ArrayList`, Python `list`), hash tables and stacks all have a rare slow step, yet they are fast overall. Interviewers expect you to say "push is O(1) amortized" and explain why.

By the end you will be able to prove that push on a growing stack costs O(1) amortized and write the code for it.

![Seven cheap pushes cost 1 each and one costly push costs 5. The total of 12 divided by 8 pushes gives 1.5 per push](images/amortized-analysis/01-overview-405deac8.png)

*Add up every cost, then share it across all the operations.*

## 1. The Problem It Solves

Take a **stack** stored in an array: you **push** items on top and **pop** them off the top. The array has a fixed number of slots. When it is full, the stack must **resize**: make a bigger array and copy every item into it.

So what does one push cost? Usually it is 1 step for one write. But a push that triggers a resize copies every item first. With n items it costs about n steps.

### The Naive Way

**Worst case analysis** asks: what is the most work one single operation can ever do? For push the answer is O(n), because one push may copy n items.

The naive bound for n pushes then multiplies: n pushes × up to n steps each = **O(n²)**.

![For n pushes the naive bound takes the worst cost n for every push and gets O(n squared). The real total is less than 3n](images/amortized-analysis/02-naive-bound-7db3ed4d.png)

*The naive bound assumes every push is the worst push. It never is.*

### Why the Naive Way Is Wrong

The bound O(n²) is true but far too loose. A resize happens only when the array is full, and right after a resize the array has lots of free slots. Expensive pushes cannot happen back to back.

Run 1,000,000 pushes on the stack from this doc and count every write and every copy. The real total is 2,048,572 steps. That is about 2 per push. The naive bound says up to 1,000,000 × 1,000,000 = 10¹² steps. We need a tool that sees the real total.

## 2. The Core Idea

Do not judge one operation alone. Look at the **total cost of a whole sequence** of operations, then divide by the number of operations. The result is the **amortized cost** per operation.

Take a stack that starts with 4 slots and **doubles** its size when full. Resizes happen only at push 5, push 9, push 17 and so on. Many cheap pushes come between two resizes, and the gap doubles each time.

![Pushes 1 to 4 cost 1 each and push 5 copies 4. Pushes 6 to 8 cost 1 each and push 9 copies 8. Pushes 10 to 16 cost 1 each and push 17 copies 16](images/amortized-analysis/03-core-idea-acb60c07.png)

*Each resize copies k items, and it comes only after enough cheap pushes to pay for it.*

> 💡 **Amortized cost = total cost of n operations ÷ n.** It is a guarantee for every sequence, not a guess about random inputs.

Why does this work? A resize that copies k items can only happen after the array has filled up again. With doubling, about k ÷ 2 cheap pushes have happened since the last resize. Before the first resize there were k pushes. So each cheap push only has to carry a small fixed share of the next copy.

That share does not grow with n. So the amortized cost of push is a constant, **O(1) amortized**. This holds even though one single push can cost O(n).

## 3. Size and Capacity

Our stack keeps two numbers. **`size`** is how many items are stored now. **`capacity`** is how many slots the array has. Items sit at indices 0 to `size − 1`, and the next push writes at index `size`.

![An array of 4 slots. A, B and C use indices 0 to 2 and index 3 is empty. Size is 3 and capacity is 4](images/amortized-analysis/04-size-capacity-08a9a95d.png)

*size counts the used slots and capacity counts all slots.*

For example, push A, B and C into 4 slots. Then `size = 3` and `capacity = 4`. One slot is still free.

### The Push Rule

- If `size < capacity`: write the item at index `size` and add 1 to `size`. Cost 1.
- If `size == capacity`: make a new array with `capacity × 2` slots, copy all `size` items into it, then write the new item. Cost `size + 1`.

We measure **cost** as the number of item writes: 1 for each copied item and 1 for the new item. Making the new array is counted as free here. That is the usual model.

> **Note:** Pop never resizes in our stack. It only lowers `size` by 1 and returns the top item, so it is always O(1).

## 4. Step by Step Example

Start with an empty stack that has `capacity = 4`. Push the eight letters A to H one by one in that order. We track `size` and `capacity`, the cost of each push and the running total.

### Fill the First Array

Push A, B, C and D. Each one has a free slot, so each costs 1. After D we have `size = 4` and `capacity = 4`. The total is 4 and the array is now full.

![A, B and C were pushed before. D is pushed at index 3 for cost 1. Now size is 4 and capacity is 4, so the array is full. Total cost is 4](images/amortized-analysis/05-full-228c84ce.png)

*Four cheap pushes fill the array. Total so far is 4.*

### Push E and Resize

Push E. Now `size == capacity`, so the stack makes a new array of 8 slots. It copies A, B, C and D (4 writes). Then it writes E at index 4 (1 write). This push costs **4 + 1 = 5**. The total becomes 4 + 5 = 9.

![A to D are copied into a new array of 8 for cost 4. E is written at index 4 for cost 1. Indices 5 to 7 are empty and the push costs 5](images/amortized-analysis/06-resize-99834ae1.png)

*The one expensive push grows capacity 4 → 8 and costs 5.*

### Cheap Pushes Again

Push F, G and H. Indices 5 to 7 are free, so each of these pushes costs 1. The total becomes 9 + 3 = **12**. Now `size = 8` and `capacity = 8`.

![A to E are already in the array. F, G and H are pushed at indices 5 to 7 for cost 1 each. Size is 8 and capacity is 8. Total cost is 12](images/amortized-analysis/07-after-eight-cdbc959e.png)

*After 8 pushes the array is full again and the total is 12.*

| Push | size before | capacity | Copies | Cost | Total |
|---|---|---|---|---|---|
| A | 0 | 4 | 0 | 1 | 1 |
| B | 1 | 4 | 0 | 1 | 2 |
| C | 2 | 4 | 0 | 1 | 3 |
| D | 3 | 4 | 0 | 1 | 4 |
| E | 4 | 4 → 8 | 4 | **5** | 9 |
| F | 5 | 8 | 0 | 1 | 10 |
| G | 6 | 8 | 0 | 1 | 11 |
| H | 7 | 8 | 0 | 1 | 12 |

Seven cheap pushes cost 7 × 1 = 7 and one expensive push costs 5. The total is 7 + 5 = 12 for 8 pushes. So the amortized cost is 12 ÷ 8 = **1.5 per push**.

The worst single push here cost 5, yet the average stayed small. A ninth push of I would resize again. It would copy 8 items and cost 9. After that, pushes 10 to 16 would be cheap for longer.

## 5. Three Ways to Calculate It

There are three standard methods. All three give the same answer for the stack: O(1) amortized per push. They only differ in how you do the bookkeeping.

### Aggregate Method

The **aggregate method** adds up the total cost of n operations and divides by n. It is the simplest method.

For n pushes the writes of new items cost exactly n. The copies happen at the resizes and cost 4 + 8 + 16 + ... up to the last resize. Each term is double the one before and the last one is less than n. So the whole sum is less than 2n.

![The n writes cost n. The copies 4 plus 8 and so on cost less than 2n. The total is less than 3n, so dividing by n pushes gives less than 3 per push](images/amortized-analysis/08-aggregate-8c461ae0.png)

*Total cost below 3n means less than 3 per push, which is O(1).*

So the total is less than n + 2n = 3n. The amortized cost is less than 3n ÷ n = 3 per push, which is O(1). Take 1,000,000 pushes as an example. The writes cost 1,000,000 and the copies cost 4 + 8 + ... + 524,288 = 1,048,572. The total is 2,048,572, which is below 3,000,000.

### Accounting Method

The **accounting method** charges every operation a fixed price, called its amortized cost, in **credits**. When the price is more than the real cost, the extra credits go into a bank. Expensive operations pay with credits from the bank.

Charge every push 3 credits. One credit pays for its own write and 2 credits go to the bank. When a resize copies items, each copy takes 1 credit from the bank.

![Each push pays 3 credits. One credit is for its own write and 2 credits go to the bank. The bank pays for the copies at the next resize](images/amortized-analysis/09-accounting-089751e8.png)

*Cheap pushes save 2 credits each and the next resize spends them.*

| Push | Real cost | Paid | Bank after |
|---|---|---|---|
| 1 (A) | 1 | 3 | 2 |
| 2 (B) | 1 | 3 | 4 |
| 3 (C) | 1 | 3 | 6 |
| 4 (D) | 1 | 3 | 8 |
| 5 (E) | 5 | 3 | 8 + 3 − 5 = 6 |
| 6 (F) | 1 | 3 | 8 |
| 7 (G) | 1 | 3 | 10 |
| 8 (H) | 1 | 3 | 12 |
| 9 (I) | 9 | 3 | 12 + 3 − 9 = 6 |

The bank never goes below 0, so 3 credits per push always cover the real cost. Why do 2 saved credits per push suffice? Between two resizes, items c + 1 to 2c are pushed. Those c pushes save 2 credits each. That makes 2c credits, which is exactly enough to copy all 2c items at the next resize.

### Potential Method

The **potential method** stores the savings inside the data structure itself as a number **Φ** (phi) called the **potential**. Think of it as energy that cheap operations build up and expensive operations release.

> 💡 **Amortized cost = actual cost + (Φ after − Φ before).**

For the stack, use Φ = 2 × `size` − `capacity`. A cheap push raises `size` by 1, so Φ rises by 2. The amortized cost is 1 + 2 = 3.

A push into a full array with c slots has actual cost c + 1. Before it `size = c`, so Φ = 2c − c = c. After it `size = c + 1` and `capacity = 2c`, so Φ = 2c + 2 − 2c = 2. The amortized cost is (c + 1) + (2 − c) = 3.

![A push into a stack with potential 2 times size minus capacity. If the array is not full, actual cost 1 plus a rise of 2 gives 3. If it is full, actual cost c plus 1 and a fall in potential from c to 2 also give 3](images/amortized-analysis/10-potential-7d76fd26.png)

*Either way the amortized cost of a push is exactly 3.*

| Push | Actual | Φ before | Φ after | Amortized |
|---|---|---|---|---|
| D (into 3 of 4) | 1 | 2 | 4 | 1 + 2 = 3 |
| E (full, c = 4) | 5 | 4 | 2 | 5 − 2 = 3 |
| F (into 5 of 8) | 1 | 2 | 4 | 1 + 2 = 3 |

For a sequence of n pushes, add up the amortized costs. That sum equals the total actual cost + (Φ at the end − Φ at the start). Φ starts at 2 × 0 − 4 = −4 and never goes lower. So the total actual cost is at most 3n.

> **Note:** The potential method is the most formal of the three. You will meet it again in the analysis of union find, splay trees and Fibonacci heaps.

## 6. Amortized vs Average vs Worst Case

These three words are easy to mix up. They answer different questions.

| Type | What it asks | Depends on | Example |
|---|---|---|---|
| Worst case | Max cost of one operation? | The hardest input | Searching for a value that is not there |
| Average case | Expected cost over random inputs? | Probability of inputs | Searching in a randomly ordered list |
| Amortized | Average cost per operation in any sequence? | How costs balance over time | Push into a doubling stack |

Average case uses probability, so an unlucky input can be slower than the average. Amortized analysis uses no probability: **every** sequence of n pushes costs at most 3n.

> 💡 Amortized is a guarantee on the total, not on each single operation. One push can still take O(n) time.

## 7. Why Doubling Matters

The O(1) result depends on how the stack grows. Growing by a fixed number of slots looks similar but is much slower.

![When the array is full there are two choices. Doubling copies less than 2n in total and gives O(1) amortized per push. Adding 4 slots copies about n squared over 8 and gives O(n) amortized](images/amortized-analysis/11-growth-b9d4d041.png)

*Grow by a factor, never by a fixed amount.*

With "add 4 slots" a resize happens every 4 pushes. It copies 4 items, then 8, then 12 and so on. For n pushes the copies add up to about n² ÷ 8. So the total is O(n²) and the amortized cost per push is **O(n)**.

With doubling the gaps between resizes grow as fast as the copies, so the total stays below 3n. Any growth factor bigger than 1 works, for example 1.5. It only changes the constant.

## 8. Code Implementation

`DynamicStack` is a stack on an array that starts with 4 slots and doubles when full. `push` returns the cost of that push (copies plus the new write), so the program can print the costs from the dry run and the total. `pop` removes and returns the top item.

C# uses PascalCase names (`Push`, `Pop`, `GetSize`, `GetCapacity`). Go stores the items as bytes and uses the constructor `newDynamicStack`.

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;

class DynamicStack {
    vector<char> items;
    int size = 0;
    int capacity = 4;

public:
    DynamicStack() : items(4) {}

    int push(char value) {
        int cost = 0;
        if (size == capacity) {
            vector<char> bigger(capacity * 2);
            for (int i = 0; i < size; i++) {
                bigger[i] = items[i];
                cost++;
            }
            items = bigger;
            capacity *= 2;
        }
        items[size] = value;
        size++;
        cost++;
        return cost;
    }

    char pop() {
        if (size == 0) {
            throw runtime_error("stack is empty");
        }
        size--;
        return items[size];
    }

    int getSize() const { return size; }
    int getCapacity() const { return capacity; }
};

int main() {
    DynamicStack stack;
    long long total = 0;
    for (char c = 'A'; c <= 'H'; c++) {
        int cost = stack.push(c);
        total += cost;
        cout << c << " " << cost << "\n";
    }
    cout << "total " << total << " avg " << total / 8.0 << " size " << stack.getSize() << " cap " << stack.getCapacity() << "\n";
    cout << "pop " << stack.pop() << "\n";
    DynamicStack big;
    long long t2 = 0;
    for (int i = 0; i < 1000000; i++) t2 += big.push('x');
    cout << "million " << t2 << " cap " << big.getCapacity() << "\n";
}
```

**java**

```java
public class Main {
    static class DynamicStack {
        private char[] items = new char[4];
        private int size = 0;
        private int capacity = 4;

        int push(char value) {
            int cost = 0;
            if (size == capacity) {
                char[] bigger = new char[capacity * 2];
                for (int i = 0; i < size; i++) {
                    bigger[i] = items[i];
                    cost++;
                }
                items = bigger;
                capacity *= 2;
            }
            items[size] = value;
            size++;
            cost++;
            return cost;
        }

        char pop() {
            if (size == 0) {
                throw new RuntimeException("stack is empty");
            }
            size--;
            return items[size];
        }

        int getSize() { return size; }
        int getCapacity() { return capacity; }
    }

    public static void main(String[] args) {
        DynamicStack stack = new DynamicStack();
        long total = 0;
        for (char c = 'A'; c <= 'H'; c++) {
            int cost = stack.push(c);
            total += cost;
            System.out.println(c + " " + cost);
        }
        System.out.println("total " + total + " avg " + total / 8.0 + " size " + stack.getSize() + " cap " + stack.getCapacity());
        System.out.println("pop " + stack.pop());
        DynamicStack big = new DynamicStack();
        long t2 = 0;
        for (int i = 0; i < 1000000; i++) t2 += big.push('x');
        System.out.println("million " + t2 + " cap " + big.getCapacity());
    }
}
```

**python**

```python
class DynamicStack:
    def __init__(self):
        self.items = [None] * 4
        self.size = 0
        self.capacity = 4

    def push(self, value):
        cost = 0
        if self.size == self.capacity:
            bigger = [None] * (self.capacity * 2)
            for i in range(self.size):
                bigger[i] = self.items[i]
                cost += 1
            self.items = bigger
            self.capacity *= 2
        self.items[self.size] = value
        self.size += 1
        cost += 1
        return cost

    def pop(self):
        if self.size == 0:
            raise IndexError("stack is empty")
        self.size -= 1
        return self.items[self.size]


def main():
    stack = DynamicStack()
    total = 0
    for c in "ABCDEFGH":
        cost = stack.push(c)
        total += cost
        print(c, cost)
    print("total", total, "avg", total / 8, "size", stack.size, "cap", stack.capacity)
    print("pop", stack.pop())
    big = DynamicStack()
    t2 = sum(big.push("x") for _ in range(1000000))
    print("million", t2, "cap", big.capacity)


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;

public class DynamicStack
{
    private char[] items = new char[4];
    private int size = 0;
    private int capacity = 4;

    public int Push(char value)
    {
        int cost = 0;
        if (size == capacity)
        {
            char[] bigger = new char[capacity * 2];
            for (int i = 0; i < size; i++)
            {
                bigger[i] = items[i];
                cost++;
            }
            items = bigger;
            capacity *= 2;
        }
        items[size] = value;
        size++;
        cost++;
        return cost;
    }

    public char Pop()
    {
        if (size == 0)
        {
            throw new InvalidOperationException("stack is empty");
        }
        size--;
        return items[size];
    }

    public int GetSize() { return size; }
    public int GetCapacity() { return capacity; }
}

public class Program
{
    public static void Main()
    {
        DynamicStack stack = new DynamicStack();
        long total = 0;
        for (char c = 'A'; c <= 'H'; c++)
        {
            int cost = stack.Push(c);
            total += cost;
            Console.WriteLine(c + " " + cost);
        }
        Console.WriteLine("total " + total + " avg " + (total / 8.0) + " size " + stack.GetSize() + " cap " + stack.GetCapacity());
        Console.WriteLine("pop " + stack.Pop());
        DynamicStack big = new DynamicStack();
        long t2 = 0;
        for (int i = 0; i < 1000000; i++) t2 += big.Push('x');
        Console.WriteLine("million " + t2 + " cap " + big.GetCapacity());
    }
}
```

**go**

```go
package main

import "fmt"

type DynamicStack struct {
	items    []byte
	size     int
	capacity int
}

func newDynamicStack() *DynamicStack {
	return &DynamicStack{items: make([]byte, 4), size: 0, capacity: 4}
}

func (s *DynamicStack) push(value byte) int {
	cost := 0
	if s.size == s.capacity {
		bigger := make([]byte, s.capacity*2)
		for i := 0; i < s.size; i++ {
			bigger[i] = s.items[i]
			cost++
		}
		s.items = bigger
		s.capacity *= 2
	}
	s.items[s.size] = value
	s.size++
	cost++
	return cost
}

func (s *DynamicStack) pop() byte {
	if s.size == 0 {
		panic("stack is empty")
	}
	s.size--
	return s.items[s.size]
}

func main() {
	stack := newDynamicStack()
	total := 0
	for c := byte('A'); c <= 'H'; c++ {
		cost := stack.push(c)
		total += cost
		fmt.Println(string(c), cost)
	}
	fmt.Println("total", total, "avg", float64(total)/8, "size", stack.size, "cap", stack.capacity)
	fmt.Println("pop", string(stack.pop()))
	big := newDynamicStack()
	t2 := 0
	for i := 0; i < 1000000; i++ {
		t2 += big.push('x')
	}
	fmt.Println("million", t2, "cap", big.capacity)
}
```

- `if (size == capacity)` is the only expensive path. It builds an array of `capacity × 2` slots and the loop copies every item. Each copy adds 1 to `cost`.
- `items[size] = value` then `size++` writes the new item on top. This is the cheap part of every push and it costs 1.
- `pop` checks for an empty stack, lowers `size` and returns `items[size]`. It never copies, so it is O(1).
- The program prints the costs 1, 1, 1, 1, 5, 1, 1, 1. Then it prints `total 12 avg 1.5 size 8 cap 8`, which is exactly the table in the dry run. After that it prints `pop H`.
- The last test pushes 1,000,000 items and prints `million 2048572 cap 1048576`. That is about 2 steps per push, which is below the bound of 3.

## 9. Time and Space Complexity

Amortized analysis gives a second time column: the cost of one operation shared over a long sequence.

| Operation | Time | Space | Why |
|---|---|---|---|
| push, worst single call | O(n) | O(n) | A resize copies all n items into a new array |
| push, amortized | O(1) | O(1) | n pushes cost less than 3n in total |
| pop | O(1) | O(1) | Only lowers size, never copies |
| n pushes in total | O(n) | O(n) | Writes n plus copies less than 2n |

A resize needs a new array of 2 × capacity slots, so for a moment both arrays exist. The stack itself uses O(n) space because the capacity is never more than 2n once it has grown.

Growing by a fixed amount instead of doubling makes n pushes O(n²) in total, which is O(n) amortized per push.

## 10. Common Mistakes

These are the mistakes beginners make most often.

- **Calling push O(n) and stopping there.** That is the worst single call. Fix: say "O(n) worst case, O(1) amortized" and give the total cost argument.
- **Mixing up amortized and average case.** Average case uses random inputs. Fix: remember amortized holds for every sequence, with no probability.
- **Thinking amortized means every call is fast.** One push can still copy n items. Fix: in real time systems with a deadline on each call, use worst case per operation.
- **Growing by a fixed amount.** Adding 4 or 10 slots each time gives O(n) amortized per push. Fix: multiply the capacity by 2 (or 1.5).
- **Shrinking at half full.** If the array halves as soon as it is half full, a push and pop at that edge resize every time. Each of them then costs O(n). Fix: shrink to half only when it is a quarter full.
- **Letting the bank go negative.** In the accounting method the saved credits must never drop below 0. Fix: check the bank after every expensive operation, as in the credit table.

## 11. When To Use It

Look for these signals in a problem or a code review.

- Most operations are cheap but some rare operation is very expensive, such as a resize, a rebuild or a big cleanup.
- The expensive operation can only happen after many cheap ones. For example, the array must fill up first.
- You care about the total running time of many operations, not the delay of one call.
- A loop inside a loop where the inner work is limited overall. For example, each element is pushed and popped at most once.

![A decision chart. If most operations are cheap and a few are costly and you care about the total over many operations, use amortized analysis. Otherwise use worst case](images/amortized-analysis/12-when-to-use-e293bdc1.png)

*First check for rare costly operations, then check whether the total is what matters.*

### Classic Examples

- Dynamic arrays: C++ `vector`, Java `ArrayList`, Python `list` append in O(1) amortized
- Hash tables that rehash into a bigger table when they get too full
- Monotonic stack problems such as Next Greater Element, where each element is pushed and popped once
- Queue built from two stacks (LeetCode 232), where each element moves between the stacks at most once
- Union find with path compression, analysed with the potential method

## 12. Key Takeaways

- Amortized cost = total cost of a sequence of n operations ÷ n. It is a guarantee for every sequence, with no probability.
- Worst case per call can be much larger: one push into a full doubling stack costs O(n), yet push is O(1) amortized.
- Dry run: 8 pushes into a stack of 4 slots cost 12 in total, which is 1.5 per push. A run of 1,000,000 pushes costs 2,048,572.
- Aggregate method: add up everything and divide. Accounting method: charge 3 credits per push and bank the extra 2. Potential method: amortized = actual + change in Φ.
- Doubling (any growth factor) gives O(1) amortized. Growing by a fixed amount gives O(n) amortized.
- Use it when rare expensive steps are paid for by many cheap ones and the total running time is what matters.
