# Introduction to Monotonic Stack

*Stacks › Monotonic Stack*

> Understand how monotonic stacks help track next greater or smaller elements

Source: https://algorithmxlr8.io/dsa-topic/monotonic-stack-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/monotonic-stack-introduction-e6300198c44038ff1ba9.mp4)

[![Video lesson](images/monotonic-stack-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/monotonic-stack-introduction-e6300198c44038ff1ba9.mp4)

## Introduction

A **monotonic stack** is a normal stack with one extra rule. The values inside it always stay in sorted order from bottom to top.

You already know a stack. Elements go in and come out from the top. This order is called **LIFO** (last in, first out). The monotonic stack keeps that and adds the sorted order.

Picture students standing in a line for a photo. Each student wants to know the first taller student standing to their right. When a tall student joins the line, that one student answers the question for every shorter student still waiting.

Interview questions like next greater element, daily temperatures, stock span and largest rectangle in a histogram all use this idea. It turns their slow O(n²) solutions into **O(n)**.

By the end of this doc you will be able to build a monotonic stack by hand and use it to find the next greater or smaller element of every item in one pass.

![The array 4, 2, 6, 3, 5 goes through a monotonic stack in one pass and gives the next greater elements 6, 6, -1, 5, -1](images/monotonic-stack-introduction/01-overview-7f687f04.png)

*One pass with a monotonic stack gives the next greater element of every item.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `arr = [4, 2, 6, 3, 5]`, find the **next greater element** of every item.

The next greater element of `arr[i]` is the first value to its right that is strictly bigger than `arr[i]`. If no such value exists, the answer is -1.

### The Naive Way

For each element, scan to the right until you find a bigger value.

| Element | Values checked | Next greater |
|---|---|---|
| 4 | 2, 6 | 6 |
| 2 | 6 | 6 |
| 6 | 3, 5 | -1 |
| 3 | 5 | 5 |
| 5 | none | -1 |

The answer is **[6, 6, -1, 5, -1]**. Here it took 2 + 1 + 2 + 1 + 0 = 6 comparisons.

![Each element scans to its right from scratch. 4 checks 2 and 6, 2 checks 6, 6 checks 3 and 5, 3 checks 5 and 5 has nothing to check](images/monotonic-stack-introduction/02-brute-force-ce4f6718.png)

*The naive way starts a fresh scan for every element.*

### Why the Naive Way Is Slow

In the worst case every scan runs to the end. Take a falling array like 5, 4, 3, 2, 1. The first element checks 4 values and the next checks 3. The count keeps dropping by one.

That is n(n − 1) / 2 comparisons in total, which is **O(n²)**. For n = 100,000 it is about 5 billion comparisons.

The waste is easy to see. When 4 scans to the right it walks over 2 and then meets 6. That 6 is also the answer for 2. The naive way throws this away and scans again for 2.

## 2. The Core Idea

Flip the question around. Do not let each element search for its answer. Let each new element answer the older elements that are still waiting.

Walk the array from left to right. Keep every element that has not found its next greater element yet in a stack. We call these the **waiting** elements.

When a new value arrives, compare it with the top of the stack. If the new value is bigger, it is the next greater element of the top. Pop the top, record the answer and check the new top.

Stop when the top is bigger or the stack is empty. Then push the new value. It now waits for its own answer.

![4 and 2 are waiting. 6 arrives, pops 2 and 4 and becomes the answer for both. Then 6 is pushed and waits](images/monotonic-stack-introduction/03-core-idea-9290d54d.png)

*6 answers both waiting elements in one go, then waits itself.*

> 💡 **A new element pops every smaller element from the top and becomes their next greater element. Then it is pushed and waits for its own answer.**

Why is the recorded answer always right? An element stays in the stack only while nothing to its right has been bigger. So the first bigger value that reaches it is exactly its next greater element.

Why is it enough to look only at the top? Every element below the top is bigger than or equal to the top. If the new value cannot beat the top, it cannot beat anything below it either.

So the waiting elements always sit in falling order from bottom to top. A stack that stays sorted like this is a **monotonic stack**.

## 3. What Monotonic Means

**Monotonic** means always moving in one direction. A monotonic stack keeps its values sorted from bottom to top at every moment. There are two kinds.

In the pictures below the stack lies on its side. The bottom is on the left and the top is on the right.

### Decreasing Stack

In a **decreasing stack** values get smaller from bottom to top. The largest value sits at the bottom and the smallest at the top.

Take 7, 5, 3, 1 from bottom to top. To push a new value, first pop every top value that is smaller than it. Then push it.

![Decreasing stack 7, 5, 3, 1. Pushing 4 pops 1 and 3, keeps 7 and 5 and gives 7, 5, 4](images/monotonic-stack-introduction/04-decreasing-push-d1daacc2.png)

*Pushing 4 pops 1 and 3. The stack becomes 7, 5, 4.*

A decreasing stack answers **next greater** and **previous greater** questions. The stack in the core idea was this kind.

### Increasing Stack

In an **increasing stack** values get bigger from bottom to top. The smallest value sits at the bottom and the largest at the top.

Take 1, 3, 5, 7 from bottom to top. To push a new value, first pop every top value that is bigger than it. Then push it.

![Increasing stack 1, 3, 5, 7. Pushing 4 pops 7 and 5, keeps 1 and 3 and gives 1, 3, 4](images/monotonic-stack-introduction/05-increasing-push-6a848e72.png)

*Pushing 4 pops 7 and 5. The stack becomes 1, 3, 4.*

An increasing stack answers **next smaller** and **previous smaller** questions. Histogram problems use it too.

### Regular Stack

A regular stack has no order rule. Values sit in the order they came, such as 3, 7, 1, 5 from bottom to top. It is used for undo, matching brackets and recursion.

| Stack | Bottom to top | Pop before pushing x | Used for |
|---|---|---|---|
| Decreasing | 7, 5, 3, 1 | top < x | Next or previous greater |
| Increasing | 1, 3, 5, 7 | top > x | Next or previous smaller |
| Regular | 3, 7, 1, 5 | nothing | Undo and brackets |

> **Note:** Some books name a stack by its order from top to bottom, so the two names swap. Do not memorise the name. Remember what you pop: to find bigger values you pop the smaller ones.

## 4. How It Works

Every monotonic stack loop has the same shape. You visit the elements one by one and do three things for each.

- **Pop**: while the stack is not empty and the top breaks the order with the current element, pop the top.
- **Answer**: in the next greater version each popped element has just found its answer. In other versions the top left after popping is the answer for the current element.
- **Push**: push the current element. The order still holds because everything that broke it is gone.

### Store Indices Not Values

We push the **index** `i` and not the value `arr[i]`. When we pop an index we know which cell of `result` to fill. The value is still easy to read as `arr[i]`.

For example, say the stack holds index 1 and 6 arrives. We pop 1 and set `result[1] = 6`. With only the value 2 in the stack we would not know where to write the answer if 2 appeared twice.

### Elements Left at the End

When the loop ends some elements may still wait in the stack. Nothing to their right was bigger, so their answer is -1.

We fill `result` with -1 at the start. Then these elements are already correct and no extra step is needed.

## 5. Step by Step Example

Let us run the decreasing stack on `arr = [4, 2, 6, 3, 5]` from left to right. `result` starts as [-1, -1, -1, -1, -1] and the stack starts empty. The stack holds indices.

### Push 4 and 2

i = 0: the stack is empty. Push index 0, so the value 4 now waits.

i = 1: the top is 4 and 2 is not bigger than 4. Nothing pops. Push index 1, so 4 and 2 both wait.

![Indices 0 and 1 with values 4 and 2 wait in the stack. Indices 2 to 4 are not reached. result is still all -1](images/monotonic-stack-introduction/06-first-two-b3a888a6.png)

*4 and 2 wait in the stack in falling order.*

### Six Answers Two Elements

i = 2: the top is 2 and 6 > 2. Pop index 1 and set `result[1] = 6`. The new top is 4 and 6 > 4. Pop index 0 and set `result[0] = 6`.

The stack is now empty, so stop popping. Push index 2.

![6 at index 2 pops index 1 and index 0. result1 and result0 become 6 and the stack holds only index 2](images/monotonic-stack-introduction/07-six-pops-e567f567.png)

*One new value answers two waiting elements.*

### Push 3

i = 3: the top is 6 and 3 is not bigger. Nothing pops. Push index 3, so 6 and 3 wait.

![Indices 0 and 1 are answered. Indices 2 and 3 with values 6 and 3 wait. Index 4 is not reached](images/monotonic-stack-introduction/08-three-waits-8c585862.png)

*3 is smaller than 6, so it joins the stack.*

### Five Answers Three

i = 4: the top is 3 and 5 > 3. Pop index 3 and set `result[3] = 5`. The new top is 6 and 5 is not bigger, so stop. Push index 4.

![5 at index 4 pops index 3 and sets result3 to 5. 6 at index 2 stays. The stack holds indices 2 and 4](images/monotonic-stack-introduction/09-five-pops-efc6cc44.png)

*5 answers 3 but stops at 6.*

### Read the Result

The loop is over. Indices 2 and 4 are still in the stack. Nothing to the right of 6 or 5 was bigger, so their answers stay -1.

![Final answers 4 to 6, 2 to 6, 6 to -1, 3 to 5 and 5 to -1. Indices 2 and 4 were left in the stack](images/monotonic-stack-introduction/10-final-bf1639c9.png)

*The elements left in the stack keep -1.*

| Step | Current | Pops | Stack values after | result |
|---|---|---|---|---|
| i = 0 | 4 | none | 4 | -1, -1, -1, -1, -1 |
| i = 1 | 2 | none | 4, 2 | -1, -1, -1, -1, -1 |
| i = 2 | 6 | 2 then 4 | 6 | 6, 6, -1, -1, -1 |
| i = 3 | 3 | none | 6, 3 | 6, 6, -1, -1, -1 |
| i = 4 | 5 | 3 | 6, 5 | 6, 6, -1, 5, -1 |

The answer is **[6, 6, -1, 5, -1]**, the same as the naive way. There were 5 pushes and 3 pops.

Look at the stack column. After every step the values fall from bottom to top. The rule held the whole time.

## 6. Right to Left Version

The same answer can also be found by walking from right to left. Now the stack holds values to the right of the current element that could still be an answer for someone.

For each element, pop every top value that is smaller than or equal to it. Those values can never be the answer for anything further left. The current element is at least as big and it is closer.

Whatever is left on top is the answer. If the stack is empty the answer is -1. Then push the current element.

| Step | Current | Pops | Answer | Stack values after |
|---|---|---|---|---|
| i = 4 | 5 | none | -1, empty | 5 |
| i = 3 | 3 | none | 5 | 5, 3 |
| i = 2 | 6 | 3 then 5 | -1, empty | 6 |
| i = 1 | 2 | none | 6 | 6, 2 |
| i = 0 | 4 | 2 | 6 | 6, 4 |

![At i = 2 the stack holds 5 and 3. Both are not bigger than 6, so both pop, the stack is empty and result2 is -1](images/monotonic-stack-introduction/11-right-to-left-eb5b0305.png)

*At i = 2 the value 6 clears the stack, so it has no next greater element.*

The result is again **[6, 6, -1, 5, -1]**. Here the answer is read from the top after popping, not at the moment of a pop.

> **Note:** Both directions run in O(n). Left to right fills the answer when an element is popped. Right to left reads it from the top after popping. Pick the one that feels natural for the problem.

## 7. Which Stack for Which Question

The four classic questions are next greater, next smaller, previous greater and previous smaller. **Next** means the nearest one on the right. **Previous** means the nearest one on the left.

All four can be done in one left to right pass. For a next question the answer is set when an element is popped. For a previous question the answer is the top left after popping, read just before the push.

| Question | Stack | Pop while | Result on [4, 2, 6, 3, 5] |
|---|---|---|---|
| Next greater | Decreasing | top < current | 6, 6, -1, 5, -1 |
| Next smaller | Increasing | top > current | 2, -1, 3, -1, -1 |
| Previous greater | Decreasing | top ≤ current | -1, 4, -1, 6, 6 |
| Previous smaller | Increasing | top ≥ current | -1, -1, 2, 2, 3 |

Check one by hand. For previous greater of 3 at index 3 the stack holds only 6 just before it. 6 is not ≤ 3, so nothing pops and the answer is 6.

> 💡 **Looking for a bigger value? Use a decreasing stack. Looking for a smaller value? Use an increasing stack.**

Bigger problems are built from these four. Largest rectangle in a histogram uses previous smaller and next smaller together.

## 8. Code Implementation

`nextGreaterElement` walks left to right with a stack of indices. It fills the answer when an index is popped. `nextGreaterFromRight` walks right to left with a stack of values and reads the answer from the top.

Both return the next greater element of every item, or -1 when there is none. The `main` function runs both on the example and prints the results. C# uses PascalCase names and Python uses snake_case names.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <stack>
using namespace std;

vector<int> nextGreaterElement(const vector<int>& arr) {
    int n = arr.size();
    vector<int> result(n, -1);
    stack<int> st;
    for (int i = 0; i < n; i++) {
        while (!st.empty() && arr[st.top()] < arr[i]) {
            result[st.top()] = arr[i];
            st.pop();
        }
        st.push(i);
    }
    return result;
}

vector<int> nextGreaterFromRight(const vector<int>& arr) {
    int n = arr.size();
    vector<int> result(n, -1);
    stack<int> st;
    for (int i = n - 1; i >= 0; i--) {
        while (!st.empty() && st.top() <= arr[i]) {
            st.pop();
        }
        if (!st.empty()) {
            result[i] = st.top();
        }
        st.push(arr[i]);
    }
    return result;
}

void printAll(const vector<int>& v) {
    cout << "[";
    for (int i = 0; i < (int)v.size(); i++) {
        cout << (i > 0 ? ", " : "") << v[i];
    }
    cout << "]" << endl;
}

int main() {
    vector<int> arr = {4, 2, 6, 3, 5};
    printAll(nextGreaterElement(arr));
    printAll(nextGreaterFromRight(arr));
    return 0;
}

```

**java**

```java
import java.util.ArrayDeque;
import java.util.Arrays;
import java.util.Deque;

public class Main {
    static int[] nextGreaterElement(int[] arr) {
        int n = arr.length;
        int[] result = new int[n];
        Arrays.fill(result, -1);
        Deque<Integer> stack = new ArrayDeque<>();
        for (int i = 0; i < n; i++) {
            while (!stack.isEmpty() && arr[stack.peek()] < arr[i]) {
                result[stack.pop()] = arr[i];
            }
            stack.push(i);
        }
        return result;
    }

    static int[] nextGreaterFromRight(int[] arr) {
        int n = arr.length;
        int[] result = new int[n];
        Arrays.fill(result, -1);
        Deque<Integer> stack = new ArrayDeque<>();
        for (int i = n - 1; i >= 0; i--) {
            while (!stack.isEmpty() && stack.peek() <= arr[i]) {
                stack.pop();
            }
            if (!stack.isEmpty()) {
                result[i] = stack.peek();
            }
            stack.push(arr[i]);
        }
        return result;
    }

    public static void main(String[] args) {
        int[] arr = {4, 2, 6, 3, 5};
        System.out.println(Arrays.toString(nextGreaterElement(arr)));
        System.out.println(Arrays.toString(nextGreaterFromRight(arr)));
    }
}

```

**python**

```python
def next_greater_element(arr):
    n = len(arr)
    result = [-1] * n
    stack = []
    for i in range(n):
        while stack and arr[stack[-1]] < arr[i]:
            result[stack.pop()] = arr[i]
        stack.append(i)
    return result


def next_greater_from_right(arr):
    n = len(arr)
    result = [-1] * n
    stack = []
    for i in range(n - 1, -1, -1):
        while stack and stack[-1] <= arr[i]:
            stack.pop()
        if stack:
            result[i] = stack[-1]
        stack.append(arr[i])
    return result


if __name__ == "__main__":
    arr = [4, 2, 6, 3, 5]
    print(next_greater_element(arr))
    print(next_greater_from_right(arr))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static int[] NextGreaterElement(int[] arr)
    {
        int n = arr.Length;
        int[] result = new int[n];
        Array.Fill(result, -1);
        Stack<int> stack = new Stack<int>();
        for (int i = 0; i < n; i++)
        {
            while (stack.Count > 0 && arr[stack.Peek()] < arr[i])
            {
                result[stack.Pop()] = arr[i];
            }
            stack.Push(i);
        }
        return result;
    }

    static int[] NextGreaterFromRight(int[] arr)
    {
        int n = arr.Length;
        int[] result = new int[n];
        Array.Fill(result, -1);
        Stack<int> stack = new Stack<int>();
        for (int i = n - 1; i >= 0; i--)
        {
            while (stack.Count > 0 && stack.Peek() <= arr[i])
            {
                stack.Pop();
            }
            if (stack.Count > 0)
            {
                result[i] = stack.Peek();
            }
            stack.Push(arr[i]);
        }
        return result;
    }

    static void Main()
    {
        int[] arr = { 4, 2, 6, 3, 5 };
        Console.WriteLine("[" + string.Join(", ", NextGreaterElement(arr)) + "]");
        Console.WriteLine("[" + string.Join(", ", NextGreaterFromRight(arr)) + "]");
    }
}

```

**go**

```go
package main

import "fmt"

func nextGreaterElement(arr []int) []int {
	n := len(arr)
	result := make([]int, n)
	for i := range result {
		result[i] = -1
	}
	stack := []int{}
	for i := 0; i < n; i++ {
		for len(stack) > 0 && arr[stack[len(stack)-1]] < arr[i] {
			top := stack[len(stack)-1]
			stack = stack[:len(stack)-1]
			result[top] = arr[i]
		}
		stack = append(stack, i)
	}
	return result
}

func nextGreaterFromRight(arr []int) []int {
	n := len(arr)
	result := make([]int, n)
	for i := range result {
		result[i] = -1
	}
	stack := []int{}
	for i := n - 1; i >= 0; i-- {
		for len(stack) > 0 && stack[len(stack)-1] <= arr[i] {
			stack = stack[:len(stack)-1]
		}
		if len(stack) > 0 {
			result[i] = stack[len(stack)-1]
		}
		stack = append(stack, arr[i])
	}
	return result
}

func main() {
	arr := []int{4, 2, 6, 3, 5}
	fmt.Println(nextGreaterElement(arr))
	fmt.Println(nextGreaterFromRight(arr))
}

```

- `result` starts full of -1. Elements that are never popped keep this value, so no extra pass is needed.
- In `nextGreaterElement` the stack holds indices. So the condition compares `arr[top]` with `arr[i]`, the values behind the indices.
- The `while` loop pops every smaller value. Each pop writes `arr[i]` into the popped index, because `arr[i]` is the first bigger value to its right.
- In `nextGreaterFromRight` the stack holds values and the condition is `top <= arr[i]`. Equal values are popped because they are not strictly greater.
- After popping, a stack that is not empty has the nearest bigger value to the right on top.
- Both lines in `main` print [6, 6, -1, 5, -1], which matches the dry run. Go prints a slice without commas as [6 6 -1 5 -1].

## 9. Time and Space Complexity

The loop has a `while` inside a `for`, so it looks like O(n²). It is not. Each element is pushed exactly once and popped at most once.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive scan | O(n²) | O(1) extra | Each element may scan everything to its right |
| Stack, left to right | O(n) | O(n) | n pushes and at most n pops |
| Stack, right to left | O(n) | O(n) | n pushes and at most n pops |

Across the whole run there are n pushes and at most n pops. So the total work is at most 2n steps, which is O(n). In the dry run it was 5 pushes and 3 pops.

Space is O(n) because the stack can hold every element. A falling array like 5, 4, 3, 2, 1 never pops in the left to right version, so all n elements wait together. The `result` array also needs n cells.

## 10. Common Mistakes

These are the bugs beginners hit most often with a monotonic stack.

- **Pushing values when you need positions.** In the left to right version you must know which cell of `result` to fill. Fix: push the index and read the value as `arr[index]`.
- **Using if instead of while.** One new value can answer many waiting ones. In the dry run 6 answered both 2 and 4. Fix: pop in a `while` loop until the order holds again.
- **Mixing up < and ≤.** Duplicates like [2, 2, 3] show the problem. The right answer is [3, 3, -1]. Right to left with `top < current` the second 2 is never popped and wrongly becomes the answer of the first 2. Fix: test a case with equal values by hand.
- **Picking the wrong stack.** A decreasing stack finds bigger values and an increasing stack finds smaller ones. Fix: ask what you pop. To find a bigger value you pop the smaller ones.
- **Reading the top of an empty stack.** Calling top or peek on an empty stack crashes or throws. Fix: always check that the stack is not empty first, as both loops do.
- **Forgetting the leftovers.** Elements still in the stack at the end never found an answer. Fix: start `result` filled with -1 so they are already correct.

## 11. When To Use It

Look for these signals in the problem statement.

- For every element it asks for the **nearest** element on the left or right that is **bigger** or **smaller**.
- It asks how many days you wait for a warmer day or a higher price.
- It asks how far a bar or value can stretch before something smaller or bigger blocks it.
- The naive answer scans left or right from every element and takes O(n²).

![Decision: if the problem asks for the nearest bigger or smaller element, use a decreasing stack for bigger values and an increasing stack for smaller values](images/monotonic-stack-introduction/12-when-to-use-d6e57531.png)

*First check for a nearest bigger or smaller question, then pick the stack.*

### Classic Problems

- Next Greater Element I, LeetCode 496 (decreasing stack, the example above)
- Daily Temperatures, LeetCode 739 (decreasing stack of indices)
- Online Stock Span, LeetCode 901 (previous greater)
- Largest Rectangle in Histogram, LeetCode 84 (increasing stack)
- Sum of Subarray Minimums, LeetCode 907 (previous and next smaller)

## 12. Key Takeaways

- A monotonic stack is a stack whose values stay sorted from bottom to top at every moment.
- Before pushing, pop every top value that breaks the order. In the next greater version each pop is where an answer is found.
- Use a decreasing stack to find bigger values and an increasing stack to find smaller ones.
- Push indices when you need to write answers by position, and start `result` filled with -1.
- Each element is pushed once and popped at most once. So one pass takes O(n) time and O(n) extra space instead of O(n²).
- Spot it when a question asks for the nearest bigger or smaller element for every item.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Next Greater Element I](https://leetcode.com/problems/next-greater-element-i/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/next-greater-element-i.md) |
| 2 | [Daily Temperatures](https://leetcode.com/problems/daily-temperatures/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/daily-temperatures.md) |
| 3 | [Online Stock Span](https://leetcode.com/problems/online-stock-span/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/online-stock-span.md) |
| 4 | [132 Pattern](https://leetcode.com/problems/132-pattern/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/132-pattern.md) |
| 5 | [Number of Visible People in a Queue](https://leetcode.com/problems/number-of-visible-people-in-a-queue/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/number-of-visible-people-in-a-queue.md) |
| 6 | [Largest Rectangle in Histogram](https://leetcode.com/problems/largest-rectangle-in-histogram/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/largest-rectangle-in-histogram.md) |
