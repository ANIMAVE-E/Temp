# Introduction to Sliding Window

> Learn how sliding window avoids repeated work by reusing previous computations

Source: https://algorithmxlr8.io/dsa-topic/sliding-window-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/sliding-window-introduction-a4d29edf8cf46cdc6f1b.mp4)

[![Video lesson](images/sliding-window-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/sliding-window-introduction-a4d29edf8cf46cdc6f1b.mp4)

## Introduction

**Sliding window** is a technique for arrays and strings. You look at a block of neighbouring elements, called a **window**, and move that block from left to right one step at a time.

Think of looking out of a train window. As the train moves, one new tree comes into view on one side and one old tree disappears on the other. You do not look at the whole forest again. You only notice what came in and what went out.

Many interview questions ask about subarrays or substrings. Some ask for the biggest sum of k numbers. Others ask for the longest substring without repeats or the shortest part that reaches a target. Sliding window turns slow O(n × k) or O(n²) solutions for these into **O(n)**.

By the end of this doc you will be able to spot a sliding window problem and solve it in O(n) with a fixed or a variable window.

![Array 2, 1, 5, 1, 3, 2 with a window of size 3 over the first three cells and a window sum of 8](images/sliding-window-introduction/01-overview-7cabca9a.png)

*A window of size 3 covers 2, 1, 5 and slides right one step at a time.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `arr = [2, 1, 5, 1, 3, 2]` and `k = 3`, find the **maximum sum of any 3 numbers that sit next to each other**.

A group of elements that sit next to each other is called a **subarray** (in a string it is a **substring**). The word **contiguous** means the same thing: no gaps.

### The Naive Way

The first idea is to check every group of 3 one by one. Each time we add all 3 numbers again.

| Window | Cells | Sum |
|---|---|---|
| 1 | 2 + 1 + 5 | 8 |
| 2 | 1 + 5 + 1 | 7 |
| 3 | 5 + 1 + 3 | **9** |
| 4 | 1 + 3 + 2 | 6 |

The biggest sum is **9**, so the answer is 9. It works, but look at how much adding we did.

![Four windows summed from scratch to 8, 7, 9 and 6 with 12 additions in total](images/sliding-window-introduction/02-brute-force-24a4b3f5.png)

*The naive way starts again for every window: 4 windows × 3 additions.*

### Why the Naive Way Is Slow

An array of n numbers has n − k + 1 windows. Each one costs k additions. That is about n × k work, written **O(n × k)**.

For n = 100,000 and k = 50,000 that is about 2.5 billion additions. Almost all of them repeat work we already did for the window before.

## 2. The Core Idea

Put two neighbouring windows side by side. The first window is 2, 1, 5. The next window is 1, 5, 1.

The numbers 1 and 5 are in both windows. We have already added them. When the window moves one step, only two things change: **one number leaves** from the left and **one number enters** from the right.

![Window moves from 2, 1, 5 to 1, 5, 1. The 2 leaves while 1 and 5 stay. A new 1 enters and the sum becomes 7](images/sliding-window-introduction/07-fixed-slide-1-30d6c795.png)

*Only the cell that leaves and the cell that enters change the sum.*

So we never add the whole window again. We take the old sum, subtract the number that left and add the number that entered.

![Old sum 8 minus the 2 that leaves gives 6. Adding the 1 that enters gives the new sum 7](images/sliding-window-introduction/03-core-idea-9ae202f6.png)

*8 − 2 + 1 = 7: two operations instead of three additions.*

> 💡 **New sum = old sum − the number that left + the number that entered.** Reuse the last answer instead of starting again.

Why is this always correct? The window always holds neighbours. So moving it one step drops exactly one cell on the left and adds exactly one cell on the right. Every other cell is shared, so its value is already inside the old sum.

This update costs O(1) no matter how big k is. That single fact is what makes sliding window fast.

## 3. How It Works

Every sliding window keeps two positions in the array. **`left`** is the index of the first cell inside the window and **`right`** is the index of the last cell inside the window.

Everything from `left` to `right`, both included, is the window. Its size is `right − left + 1`. The + 1 is there because both ends count.

![left points to index 1 and right to index 3, so the window is 1, 5, 1 with size 3 − 1 + 1 = 3](images/sliding-window-introduction/04-left-right-0a64adcd.png)

*The window is every cell from left to right, both ends included.*

For example, with `left = 1` and `right = 3` the window is 1, 5, 1. Its size is 3 − 1 + 1 = 3.

### The Three Moves

- **Expand**: move `right` one step and add `arr[right]` to the window.
- **Shrink**: remove `arr[left]` from the window and move `left` one step.
- **Record**: when the window is the kind the question wants, compare it with the best answer so far.

Both pointers only move forward, never back. That is why each element enters the window once and leaves it at most once.

> **Note:** Before you code any sliding window, answer three questions. What happens when an element enters? What happens when an element leaves? When should the window shrink?

## 4. Types of Sliding Window

There are two kinds of window. They differ in one thing: who decides the size.

![Sliding window splits into two types. Fixed size is used when k is given and variable size when a rule decides the size](images/sliding-window-introduction/05-two-types-e6608ae6.png)

*Use a fixed size when k is given and a variable size when a rule decides.*

### Fixed Size Window

The size `k` is given in the question. The window always has exactly k cells. On every step one cell enters and one cell leaves, so `left` and `right` move together.

Use it when the question says **subarray or substring of size k**. The maximum sum of 3 neighbours is one example.

### Variable Size Window

The size is not given. A rule decides it, such as "the sum must be at least 7" or "no character may repeat". The `right` pointer grows the window and `left` shrinks it, so the size changes as you go.

Use it when the question asks for the **longest** or **shortest** subarray or substring that follows a rule.

| Type | Size | Pointers | Example question |
|---|---|---|---|
| Fixed | k, never changes | Both move one step together | Max sum of 3 neighbours |
| Variable | Grows and shrinks | right expands, left shrinks by the rule | Shortest window with sum ≥ 7 |

> 💡 In a variable window, for the **shortest** valid window shrink **while the window is valid**. For the **longest** valid window shrink **while it is invalid**.

## 5. Step by Step Example

Let us run the fixed window on `arr = [2, 1, 5, 1, 3, 2]` with `k = 3`. We keep two variables. `sum` is the sum of the current window and `best` is the biggest sum seen so far.

### Build the First Window

Add the first 3 numbers: 2 + 1 + 5 = 8. So `sum = 8` and `best = 8`.

![First window 2, 1, 5 at indices 0 to 2 with sum 8 and best 8](images/sliding-window-introduction/06-fixed-start-a952207a.png)

*The first window is built once with k additions.*

### Slide Once

2 leaves and 1 enters. `sum` = 8 − 2 + 1 = 7. 7 is not bigger than 8, so `best` stays 8.

![Window 1, 5, 1 at indices 1 to 3. The 2 leaves and 1 enters, so sum is 7 and best is 8](images/sliding-window-introduction/07-fixed-slide-1-30d6c795.png)

*Slide 1: sum drops to 7 and best stays 8.*

### Slide Again

1 at index 1 leaves and 3 enters. `sum` = 7 − 1 + 3 = 9. 9 is bigger than 8, so `best` becomes 9.

![Window 5, 1, 3 at indices 2 to 4. The 1 leaves and 3 enters, so sum is 9 and best is 9](images/sliding-window-introduction/08-fixed-slide-2-f2d6779c.png)

*Slide 2: sum rises to 9, which is a new best.*

### The Last Slide

5 leaves and 2 enters. `sum` = 9 − 5 + 2 = 6. `best` stays 9.

![Window 1, 3, 2 at indices 3 to 5. The 5 leaves and 2 enters, so sum is 6 and best stays 9](images/sliding-window-introduction/09-fixed-slide-3-813bd827.png)

*Slide 3: the window reaches the end and best stays 9.*

| Step | Window (indices) | Leaves | Enters | sum | best |
|---|---|---|---|---|---|
| 0 | 0 to 2: 2, 1, 5 | none | 2, 1, 5 | 8 | 8 |
| 1 | 1 to 3: 1, 5, 1 | 2 | 1 | 8 − 2 + 1 = 7 | 8 |
| 2 | 2 to 4: 5, 1, 3 | 1 | 3 | 7 − 1 + 3 = 9 | 9 |
| 3 | 3 to 5: 1, 3, 2 | 5 | 2 | 9 − 5 + 2 = 6 | 9 |

The window reached the end. The answer is **9**, the same as the naive way.

This time we did 3 additions for the first window. After that each slide needed only one add and one subtract. That is 3 + 3 × 2 = 9 operations instead of 12. The saving grows fast as k grows, because a slide always costs 2 operations.

## 6. Variable Window Example

Now a question where the size is not given. Given `arr = [2, 3, 1, 2, 4, 3]` and `target = 7`, find the **length of the shortest subarray whose sum is at least 7**. If there is none, return 0.

All numbers here are positive, and that matters. Adding a number can only make the sum bigger. Removing one can only make it smaller. So we always know which pointer to move.

### The Rule

- Move `right` one step and add `arr[right]` to `sum`.
- While `sum >= target` the window is valid. Record its length. Then remove `arr[left]` and move `left` to try a shorter window.
- When `sum` drops below the target, stop shrinking and expand again.

### Grow Until the Sum Reaches 7

Add 2, 3 and 1. The sum is 6, which is still below 7. Now add 2 at index 3 and the sum becomes 8. The window 0 to 3 is valid with length 4, so `best = 4`.

![left at index 0 and right at index 3. The window 2, 3, 1, 2 has sum 8 and length 4](images/sliding-window-introduction/10-variable-first-valid-364be8dc.png)

*The first valid window has sum 8 and length 4.*

Now shrink. Remove 2 and the sum drops to 6. That is below 7, so stop. `left` is now 1.

### Add 4 and Shrink

Add 4 at index 4 and the sum becomes 10. The window 1 to 4 has length 4, which is no better. Remove 3 and the sum is 7, so the window is still valid. It covers 2 to 4 with length 3, so `best = 3`.

![Indices 0 and 1 are removed with left at 2 and right at 4. The window 1, 2, 4 has sum 7 and length 3](images/sliding-window-introduction/11-variable-length-3-33ba3d9d.png)

*After shrinking, the window 1, 2, 4 still reaches 7 with length 3.*

Remove 1 and the sum drops to 6, so stop. `left` is now 3.

### Add 3 and Shrink

Add 3 at index 5 and the sum becomes 9. The window 3 to 5 has length 3, which is no better. Remove 2 and the sum is 7. The window 4 to 5 has length 2, so `best = 2`.

![left at 4 and right at 5. The window 4, 3 has sum 7 and length 2, which is the answer](images/sliding-window-introduction/12-variable-answer-82ef41d2.png)

*The window 4, 3 reaches 7 with length 2. It is the shortest one.*

Remove 4 and the sum drops to 3, so stop. `right` has reached the end.

| Step | right adds | sum | Shrinking | best |
|---|---|---|---|---|
| 1 | 2 | 2 | no, 2 < 7 | none yet |
| 2 | 3 | 5 | no, 5 < 7 | none yet |
| 3 | 1 | 6 | no, 6 < 7 | none yet |
| 4 | 2 | 8 | length 4, remove 2 → 6 | 4 |
| 5 | 4 | 10 | length 4, remove 3 → 7   length 3, remove 1 → 6 | 3 |
| 6 | 3 | 9 | length 3, remove 2 → 7   length 2, remove 4 → 3 | 2 |

The shortest window is **[4, 3] with length 2**. Each number entered once and left at most once.

> **Note:** This shrink rule needs numbers that are not negative. With negative numbers, removing an element can make the sum bigger and the window logic breaks. Such problems use prefix sums with a deque instead.

## 7. Code Implementation

`maxSumOfSizeK` returns the biggest sum of any k neighbours. This is the fixed window. `minLengthWithSumAtLeast` returns the length of the shortest subarray with sum ≥ target, or 0 if there is none. This is the variable window and it needs numbers that are not negative. The `main` function runs both examples from the dry runs and prints the answers.

C# uses PascalCase names. Python uses snake_case names and calls the running sum `total`, because `sum` is a built-in function there.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int maxSumOfSizeK(const vector<int>& arr, int k) {
    int sum = 0;
    for (int i = 0; i < k; i++) {
        sum += arr[i];
    }
    int best = sum;
    for (int i = k; i < (int)arr.size(); i++) {
        sum += arr[i];
        sum -= arr[i - k];
        best = max(best, sum);
    }
    return best;
}

int minLengthWithSumAtLeast(const vector<int>& arr, int target) {
    int n = arr.size();
    int best = n + 1;
    int sum = 0;
    int left = 0;
    for (int right = 0; right < n; right++) {
        sum += arr[right];
        while (sum >= target) {
            best = min(best, right - left + 1);
            sum -= arr[left];
            left++;
        }
    }
    return best == n + 1 ? 0 : best;
}

int main() {
    vector<int> arr = {2, 1, 5, 1, 3, 2};
    cout << maxSumOfSizeK(arr, 3) << endl;
    vector<int> nums = {2, 3, 1, 2, 4, 3};
    cout << minLengthWithSumAtLeast(nums, 7) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static int maxSumOfSizeK(int[] arr, int k) {
        int sum = 0;
        for (int i = 0; i < k; i++) {
            sum += arr[i];
        }
        int best = sum;
        for (int i = k; i < arr.length; i++) {
            sum += arr[i];
            sum -= arr[i - k];
            best = Math.max(best, sum);
        }
        return best;
    }

    static int minLengthWithSumAtLeast(int[] arr, int target) {
        int n = arr.length;
        int best = n + 1;
        int sum = 0;
        int left = 0;
        for (int right = 0; right < n; right++) {
            sum += arr[right];
            while (sum >= target) {
                best = Math.min(best, right - left + 1);
                sum -= arr[left];
                left++;
            }
        }
        return best == n + 1 ? 0 : best;
    }

    public static void main(String[] args) {
        int[] arr = {2, 1, 5, 1, 3, 2};
        System.out.println(maxSumOfSizeK(arr, 3));
        int[] nums = {2, 3, 1, 2, 4, 3};
        System.out.println(minLengthWithSumAtLeast(nums, 7));
    }
}

```

**python**

```python
def max_sum_of_size_k(arr, k):
    total = sum(arr[:k])
    best = total
    for i in range(k, len(arr)):
        total += arr[i]
        total -= arr[i - k]
        best = max(best, total)
    return best


def min_length_with_sum_at_least(arr, target):
    n = len(arr)
    best = n + 1
    total = 0
    left = 0
    for right in range(n):
        total += arr[right]
        while total >= target:
            best = min(best, right - left + 1)
            total -= arr[left]
            left += 1
    return 0 if best == n + 1 else best


if __name__ == "__main__":
    print(max_sum_of_size_k([2, 1, 5, 1, 3, 2], 3))
    print(min_length_with_sum_at_least([2, 3, 1, 2, 4, 3], 7))

```

**csharp**

```csharp
using System;

class Program
{
    static int MaxSumOfSizeK(int[] arr, int k)
    {
        int sum = 0;
        for (int i = 0; i < k; i++)
        {
            sum += arr[i];
        }
        int best = sum;
        for (int i = k; i < arr.Length; i++)
        {
            sum += arr[i];
            sum -= arr[i - k];
            best = Math.Max(best, sum);
        }
        return best;
    }

    static int MinLengthWithSumAtLeast(int[] arr, int target)
    {
        int n = arr.Length;
        int best = n + 1;
        int sum = 0;
        int left = 0;
        for (int right = 0; right < n; right++)
        {
            sum += arr[right];
            while (sum >= target)
            {
                best = Math.Min(best, right - left + 1);
                sum -= arr[left];
                left++;
            }
        }
        return best == n + 1 ? 0 : best;
    }

    static void Main()
    {
        int[] arr = { 2, 1, 5, 1, 3, 2 };
        Console.WriteLine(MaxSumOfSizeK(arr, 3));
        int[] nums = { 2, 3, 1, 2, 4, 3 };
        Console.WriteLine(MinLengthWithSumAtLeast(nums, 7));
    }
}

```

**go**

```go
package main

import "fmt"

func maxSumOfSizeK(arr []int, k int) int {
	sum := 0
	for i := 0; i < k; i++ {
		sum += arr[i]
	}
	best := sum
	for i := k; i < len(arr); i++ {
		sum += arr[i]
		sum -= arr[i-k]
		best = max(best, sum)
	}
	return best
}

func minLengthWithSumAtLeast(arr []int, target int) int {
	n := len(arr)
	best := n + 1
	sum := 0
	left := 0
	for right := 0; right < n; right++ {
		sum += arr[right]
		for sum >= target {
			best = min(best, right-left+1)
			sum -= arr[left]
			left++
		}
	}
	if best == n+1 {
		return 0
	}
	return best
}

func main() {
	arr := []int{2, 1, 5, 1, 3, 2}
	fmt.Println(maxSumOfSizeK(arr, 3))
	nums := []int{2, 3, 1, 2, 4, 3}
	fmt.Println(minLengthWithSumAtLeast(nums, 7))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

```

- The first loop adds `arr[0]` to `arr[k − 1]`. That is the first window, and `best` starts as its sum.
- In the second loop `i` is the index of the cell that enters. The cell that leaves is `arr[i − k]`, exactly k steps behind it.
- `best = max(best, sum)` records every window after each slide.
- In the variable version `best` starts at `n + 1`. No real window can have that length. So at the end we can tell whether any valid window was found.
- The inner `while` keeps shrinking as long as the window is still valid and records `right − left + 1` each time.
- In `main`, `maxSumOfSizeK([2, 1, 5, 1, 3, 2], 3)` prints 9 and `minLengthWithSumAtLeast([2, 3, 1, 2, 4, 3], 7)` prints 2. These match the dry runs. The fixed version assumes 1 ≤ k ≤ n.

## 8. Time and Space Complexity

Both pointers only move forward. Every element enters the window once and leaves at most once, so the total work is linear in n.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive (every window) | O(n × k) | O(1) | n − k + 1 windows, k additions each |
| Fixed window | O(n) | O(1) | One add and one subtract per slide |
| Variable window | O(n) | O(1) | right moves n times, left at most n times in total |

The variable version has a `while` inside a `for`, which looks like O(n²). It is not, because `left` never moves back. Across the whole run the inner loop runs at most n times in total, so the work is O(n + n) = O(n).

Space is O(1) because we only keep a few numbers: `sum`, `best`, `left` and `right`. Windows over characters often add a count array or hash map, which costs extra space for the distinct characters.

## 9. Common Mistakes

These are the bugs beginners hit most often with sliding windows.

- **Recomputing the window every step.** Adding all k numbers again brings back O(n × k). Fix: update with one add and one subtract.
- **Off by one in the window size.** Writing `right − left` instead of `right − left + 1`. Fix: both ends are inside the window, so add 1.
- **Removing the wrong element.** In a fixed window the cell that leaves is `arr[i − k]`, not `arr[i − k + 1]`. Fix: test the first slide by hand. With i = 3 and k = 3 it must remove `arr[0]`.
- **Using if instead of while to shrink.** One removal may not be enough. After adding 4 in the dry run the window shrank twice. Fix: shrink in a `while` loop until the rule changes.
- **Using the shrink rule with negative numbers.** With negatives a smaller window can have a bigger sum, so moving `left` can skip the answer. Fix: use this window only for values that are not negative. Otherwise use prefix sums.
- **Forgetting edge cases.** A common slip is returning `n + 1` when no window reaches the target. Another is running with k > n. Fix: return 0 when nothing was found and check k first. Use a 64 bit type when sums can pass about 2 billion.

## 10. When To Use It

Look for these signals in the problem statement.

- It talks about a **subarray** or **substring**, which means a contiguous part.
- It asks for the **maximum** or **minimum** value, the **longest** or **shortest** window, or the **count** of such windows.
- A size k is given (fixed window), or a rule such as "sum at least target" or "at most k distinct characters" decides the size (variable window).
- Adding one element to the window and removing one element can each be done quickly, usually in O(1).

![Decision: if the problem is about a contiguous subarray or substring, use a fixed window when k is given and a variable window otherwise](images/sliding-window-introduction/13-when-to-use-25e37b60.png)

*First check for a contiguous part, then check whether k is given.*

### Classic Problems

- Maximum sum subarray of size k (fixed window, the example above)
- Maximum Average Subarray I, LeetCode 643 (fixed window)
- Minimum Size Subarray Sum, LeetCode 209 (variable window, the example above)
- Longest Substring Without Repeating Characters, LeetCode 3 (variable window)
- Permutation in String, LeetCode 567 (fixed window with character counts)

## 11. Key Takeaways

- A sliding window is a block of neighbouring elements that moves forward through an array or string.
- When it moves one step, one element leaves and one enters. So new answer = old answer − what left + what entered.
- Fixed window: the size k is given and both pointers move together. Variable window: a rule decides the size. `right` expands it and `left` shrinks it.
- For the shortest valid window shrink while valid. For the longest valid window shrink while invalid.
- Each element enters once and leaves at most once, so it runs in O(n) time and O(1) extra space instead of O(n × k).
- Spot it when a question asks for the longest or shortest subarray or substring. A maximum, minimum or count over such parts is another sign.
