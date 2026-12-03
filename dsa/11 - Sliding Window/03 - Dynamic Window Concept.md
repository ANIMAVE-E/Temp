# Dynamic Window Concept

*Sliding Window › Dynamic Size Sliding Window*

> Understand problems where window size changes based on constraints

Source: https://algorithmxlr8.io/dsa-topic/dynamic-size-window

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dynamic-size-window-2bbc21344924b8fc7d6c.mp4)

[![Video lesson](images/dynamic-size-window/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dynamic-size-window-2bbc21344924b8fc7d6c.mp4)

## Introduction

A **dynamic size window** is a sliding window whose size is not given to you. It grows and shrinks on its own as you walk through the array, based on a rule such as "the sum must stay at most 9".

Think of a lift with a weight limit. People step in one by one. When the lift gets too heavy, the people who came in first step out until the weight is fine again. The group inside keeps changing size, but it always follows the rule.

Interview questions often ask for the longest or shortest subarray or substring that follows a rule. A dynamic window solves these in **O(n)** instead of the O(n²) way of checking every subarray.

By the end you will be able to spot such a question, run the window by hand and write the code.

![Array 2, 1, 5, 3, 2, 4 with a window over indices 1 to 3 holding 1, 5, 3 and a sum of 9](images/dynamic-size-window/01-overview-b4e2c6b9.png)

*The window covers 1, 5, 3 right now, and the rule decides how wide it gets.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `arr = [2, 1, 5, 3, 2, 4]` and `target = 9`, find the **length of the longest subarray whose sum is at most 9**.

A **subarray** is a block of elements that sit next to each other with no gaps. All the numbers here are positive.

We do not know the size of the answer in advance. It could be 2 cells wide or 5. A fixed window needs a size k from the question, so it cannot help here.

### The Naive Way

The first idea is to try every start index. From each start we keep adding numbers to the right until the sum goes above 9.

| Start | Numbers added | Longest length |
|---|---|---|
| 0 | 2 + 1 + 5 = 8, then + 3 = 11 | 3 |
| 1 | 1 + 5 + 3 = 9, then + 2 = 11 | 3 |
| 2 | 5 + 3 = 8, then + 2 = 10 | 2 |
| 3 | 3 + 2 + 4 = 9, end of array | 3 |
| 4 | 2 + 4 = 6, end of array | 2 |
| 5 | 4, end of array | 1 |

The best is **3**, so the answer is 3. It works, but look at how often the same numbers are added again.

![Starts at index 0, 1 and 2 each add from scratch, so 5 and 3 are added three times](images/dynamic-size-window/02-brute-force-d34b813e.png)

*Every new start throws away the old sum and adds the same numbers again.*

### Why the Naive Way Is Slow

With n numbers there are n starts. Each start can walk up to n cells, so the work grows like n × n. We write this as **O(n²)**.

For n = 100,000 that can be about 5 billion additions. Most of them repeat sums we already had.

## 2. The Core Idea

We keep two indices. **`left`** marks the first cell of the window and **`right`** marks the last cell. Everything between them is the window.

Now look at start 0 again. The sum of 2, 1, 5, 3 is 11, which is above 9. Any window that starts at index 0 and ends at index 3 or later holds these four numbers. Since every number is positive, its sum is also above 9.

So index 0 can never start a valid window from here on. We drop it for good and move `left` to index 1. We also keep the sum of 1, 5 and 3 instead of adding them again.

![Window 2, 1, 5, 3 has sum 11 which is more than 9, so index 0 is dropped and 1, 5, 3 are kept](images/dynamic-size-window/03-core-idea-9deec8c3.png)

*Once a start fails it keeps failing, so we drop it and keep the rest.*

> 💡 **Grow the window with `right` on every step. Shrink it from `left` only while it breaks the rule.** Neither pointer ever moves back.

Why does this find the answer? For each `right`, shrinking stops at the smallest `left` that makes the window valid. That gives the longest valid window ending at `right`.

The best answer must end somewhere. We check the longest valid window for every end, so we cannot miss it.

## 3. Fixed vs Dynamic Window

Both kinds of window use `left` and `right`. The size of the window is `right − left + 1`. The + 1 is there because both ends count.

The difference is who decides the size. In a fixed window the question gives a size `k`. In a dynamic window a rule decides it.

![Sliding window splits into fixed size when k is given and dynamic size when a rule decides the size](images/dynamic-size-window/04-fixed-vs-dynamic-d47b5b00.png)

*Fixed when k is given, dynamic when a rule decides.*

| Point | Fixed window | Dynamic window |
|---|---|---|
| Window size | k, given in the question | Not given, changes as you go |
| right pointer | Moves one step every time | Moves one step every time |
| left pointer | Moves one step every time | Moves only when the rule breaks |
| Typical question | Max or min sum of size k | Longest or shortest window under a rule |

> **Note:** Quick check: if the question gives you a size k, use a fixed window. If it asks for the longest or shortest part that follows a rule, use a dynamic window.

## 4. How It Works

Every dynamic window problem uses the same loop. Start with `left = 0` and a value that describes the window, such as `current_sum = 0`.

- **Expand**: move `right` one step and add `arr[right]` to the window.
- **Shrink**: while the window breaks the rule, remove `arr[left]` and move `left` one step.
- **Record**: the window is valid now, so compare its length with the best so far.

![Loop: move right and add arrright, then while the window is invalid remove arrleft, then record right minus left plus 1](images/dynamic-size-window/05-template-8cd8fd4d.png)

*Expand, shrink while invalid, then record.*

The shrink step is a `while` loop and not an `if`. One removal is sometimes not enough. In the dry run below the window shrinks twice in one step.

### What Valid Means

The rule changes from problem to problem. Here valid means `current_sum ≤ target`. In other problems it can mean no repeated characters or at most k distinct characters.

The pattern needs one property from the rule. If a window is valid, every smaller window inside it must be valid too. Then cutting cells from the left can only bring the window back to valid.

> **Note:** For sum rules the numbers must not be negative. Removing a negative number raises the sum, so shrinking may not fix the window. Such problems need prefix sums instead.

## 5. Step by Step Example

Let us run the loop on `arr = [2, 1, 5, 3, 2, 4]` with `target = 9`. We keep two values. `current_sum` is the sum of the window and `max_length` is the longest valid length so far.

### Grow the First Three Cells

`right = 0` adds 2. The sum is 2 and the window 0 to 0 has length 1, so `max_length = 1`.

`right = 1` adds 1. The sum is 3 and the length is 2. Then `right = 2` adds 5. The sum is 8 and the length is 3, so `max_length = 3`.

![left at 0 and right at 2, window 2, 1, 5 with sum 8 and length 3](images/dynamic-size-window/06-grow-b7444f51.png)

*Nothing breaks the rule yet, so the window just grows to length 3.*

### Add 3 and Shrink Once

`right = 3` adds 3. The sum is 11, which is more than 9, so the window is invalid.

Remove `arr[0] = 2` and move `left` to 1. The sum is 11 − 2 = 9, which is valid again. The window 1 to 3 holds 1, 5, 3 with length 3, so `max_length` stays 3.

![Index 0 removed, left at 1 and right at 3, window 1, 5, 3 with sum 9 and length 3](images/dynamic-size-window/07-shrink-once-50577d3a.png)

*One removal brings the sum back to 9.*

### Add 2 and Shrink Twice

`right = 4` adds 2. The sum is 11 again, so we shrink.

Remove `arr[1] = 1` and the sum is 10, still too big. Remove `arr[2] = 5` and the sum is 5. Now `left` is 3.

The window 3 to 4 holds 3, 2 with length 2. That is shorter than 3, so `max_length` stays 3.

![Indices 1 and 2 removed, left at 3 and right at 4, window 3, 2 with sum 5 and length 2](images/dynamic-size-window/08-shrink-twice-96ff74ea.png)

*This time the window needs two removals before it fits.*

### Add 4 and Finish

`right = 5` adds 4. The sum is 5 + 4 = 9, which is valid. The window 3 to 5 holds 3, 2, 4 with length 3, so `max_length` stays 3.

![left at 3 and right at 5, window 3, 2, 4 with sum 9 and length 3, the answer](images/dynamic-size-window/09-final-3fc37209.png)

*right reaches the end and the answer is 3.*

| right | Adds | Sum | Shrinking | Window | Length | max_length |
|---|---|---|---|---|---|---|
| 0 | 2 | 2 | none | 0 to 0 | 1 | 1 |
| 1 | 1 | 3 | none | 0 to 1 | 2 | 2 |
| 2 | 5 | 8 | none | 0 to 2 | 3 | 3 |
| 3 | 3 | 11 | remove 2 → 9 | 1 to 3 | 3 | 3 |
| 4 | 2 | 11 | remove 1 → 10, remove 5 → 5 | 3 to 4 | 2 | 3 |
| 5 | 4 | 9 | none | 3 to 5 | 3 | 3 |

The answer is **3**, the same as the naive way. Three windows reach length 3: [2, 1, 5], [1, 5, 3] and [3, 2, 4].

Count the work. `right` moved 6 times and `left` moved 3 times. Each number entered the window once and left it at most once.

## 6. Shortest Window Variation

Some questions ask for the shortest window instead. Take the same array with `target = 10`. Find the **length of the shortest subarray whose sum is at least 10**, or return 0 if there is none.

Now the rule flips. A window is valid when its sum is at least 10, and a shorter valid window is better. So we shrink **while the window is valid** and record its length before each removal.

This is safe for the same reason as before. With positive numbers a window that reaches 10 still reaches 10 when it grows. So the shortest valid window ending at each `right` is all we need to check.

| right | Adds | Sum | Shrinking | min_length |
|---|---|---|---|---|
| 0 | 2 | 2 | no, 2 < 10 | none yet |
| 1 | 1 | 3 | no, 3 < 10 | none yet |
| 2 | 5 | 8 | no, 8 < 10 | none yet |
| 3 | 3 | 11 | length 4, remove 2 → 9 | 4 |
| 4 | 2 | 11 | length 4, remove 1 → 10, length 3, remove 5 → 5 | 3 |
| 5 | 4 | 9 | no, 9 < 10 | 3 |

At `right = 4` the window 1 to 4 has sum 11. Removing 1 leaves 5, 3, 2 with sum 10, still valid, so we record length 3. Removing 5 drops the sum to 5 and the shrinking stops.

![Indices 0 and 1 removed, left at 2 and right at 4, window 5, 3, 2 with sum 10 and length 3, the shortest](images/dynamic-size-window/10-shortest-5bb8c261.png)

*The window 5, 3, 2 reaches 10 with length 3.*

The shortest window is **[5, 3, 2] with length 3**. No two neighbours reach 10 because the biggest pair is 5 + 3 = 8.

> 💡 For the **longest** valid window shrink **while invalid** and record after the loop. For the **shortest** valid window shrink **while valid** and record inside the loop.

## 7. Code Implementation

`longestWindow` returns the length of the longest subarray with sum ≤ target. `shortestWindow` returns the length of the shortest subarray with sum ≥ target, or 0 if there is none. Both expect numbers that are not negative.

C# uses PascalCase names. Python uses snake_case names such as `current_sum`, which also keeps clear of the built in `sum`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int longestWindow(vector<int>& arr, int target) {
    int left = 0;
    int current_sum = 0;
    int max_length = 0;

    for (int right = 0; right < (int)arr.size(); right++) {
        current_sum += arr[right];

        while (current_sum > target) {
            current_sum -= arr[left];
            left++;
        }

        max_length = max(max_length, right - left + 1);
    }

    return max_length;
}

int shortestWindow(vector<int>& arr, int target) {
    int n = arr.size();
    int left = 0;
    int current_sum = 0;
    int min_length = n + 1;

    for (int right = 0; right < n; right++) {
        current_sum += arr[right];

        while (current_sum >= target) {
            min_length = min(min_length, right - left + 1);
            current_sum -= arr[left];
            left++;
        }
    }

    return min_length == n + 1 ? 0 : min_length;
}

int main() {
    vector<int> arr = {2, 1, 5, 3, 2, 4};
    cout << longestWindow(arr, 9) << endl;
    cout << shortestWindow(arr, 10) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static int longestWindow(int[] arr, int target) {
        int left = 0;
        int currentSum = 0;
        int maxLength = 0;

        for (int right = 0; right < arr.length; right++) {
            currentSum += arr[right];

            while (currentSum > target) {
                currentSum -= arr[left];
                left++;
            }

            maxLength = Math.max(maxLength, right - left + 1);
        }

        return maxLength;
    }

    static int shortestWindow(int[] arr, int target) {
        int n = arr.length;
        int left = 0;
        int currentSum = 0;
        int minLength = n + 1;

        for (int right = 0; right < n; right++) {
            currentSum += arr[right];

            while (currentSum >= target) {
                minLength = Math.min(minLength, right - left + 1);
                currentSum -= arr[left];
                left++;
            }
        }

        return minLength == n + 1 ? 0 : minLength;
    }

    public static void main(String[] args) {
        int[] arr = {2, 1, 5, 3, 2, 4};
        System.out.println(longestWindow(arr, 9));
        System.out.println(shortestWindow(arr, 10));
    }
}
```

**python**

```python
def longest_window(arr, target):
    left = 0
    current_sum = 0
    max_length = 0

    for right in range(len(arr)):
        current_sum += arr[right]

        while current_sum > target:
            current_sum -= arr[left]
            left += 1

        max_length = max(max_length, right - left + 1)

    return max_length


def shortest_window(arr, target):
    n = len(arr)
    left = 0
    current_sum = 0
    min_length = n + 1

    for right in range(n):
        current_sum += arr[right]

        while current_sum >= target:
            min_length = min(min_length, right - left + 1)
            current_sum -= arr[left]
            left += 1

    return 0 if min_length == n + 1 else min_length


if __name__ == "__main__":
    arr = [2, 1, 5, 3, 2, 4]
    print(longest_window(arr, 9))
    print(shortest_window(arr, 10))
```

**csharp**

```csharp
using System;

class Program
{
    static int LongestWindow(int[] arr, int target)
    {
        int left = 0;
        int currentSum = 0;
        int maxLength = 0;

        for (int right = 0; right < arr.Length; right++)
        {
            currentSum += arr[right];

            while (currentSum > target)
            {
                currentSum -= arr[left];
                left++;
            }

            maxLength = Math.Max(maxLength, right - left + 1);
        }

        return maxLength;
    }

    static int ShortestWindow(int[] arr, int target)
    {
        int n = arr.Length;
        int left = 0;
        int currentSum = 0;
        int minLength = n + 1;

        for (int right = 0; right < n; right++)
        {
            currentSum += arr[right];

            while (currentSum >= target)
            {
                minLength = Math.Min(minLength, right - left + 1);
                currentSum -= arr[left];
                left++;
            }
        }

        return minLength == n + 1 ? 0 : minLength;
    }

    static void Main()
    {
        int[] arr = { 2, 1, 5, 3, 2, 4 };
        Console.WriteLine(LongestWindow(arr, 9));
        Console.WriteLine(ShortestWindow(arr, 10));
    }
}
```

**go**

```go
package main

import "fmt"

func longestWindow(arr []int, target int) int {
	left := 0
	currentSum := 0
	maxLength := 0

	for right := 0; right < len(arr); right++ {
		currentSum += arr[right]

		for currentSum > target {
			currentSum -= arr[left]
			left++
		}

		maxLength = max(maxLength, right-left+1)
	}

	return maxLength
}

func shortestWindow(arr []int, target int) int {
	n := len(arr)
	left := 0
	currentSum := 0
	minLength := n + 1

	for right := 0; right < n; right++ {
		currentSum += arr[right]

		for currentSum >= target {
			minLength = min(minLength, right-left+1)
			currentSum -= arr[left]
			left++
		}
	}

	if minLength == n+1 {
		return 0
	}
	return minLength
}

func main() {
	arr := []int{2, 1, 5, 3, 2, 4}
	fmt.Println(longestWindow(arr, 9))
	fmt.Println(shortestWindow(arr, 10))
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

- The `for` loop moves `right` one step per turn. `current_sum += arr[right]` is the expand step.
- In `longestWindow` the loop `while (current_sum > target)` removes `arr[left]` until the sum fits. When it ends the window is valid.
- `right − left + 1` is the length of the window. If one number alone is bigger than the target, the loop removes it too and the length becomes 0.
- In `shortestWindow` the length is recorded inside the `while` before each removal. Every window seen there is valid.
- `min_length` starts at `n + 1`, a length no real window can have. If it is still n + 1 at the end, no window reached the target and the function returns 0.
- For `[2, 1, 5, 3, 2, 4]` the program prints 3 for `longestWindow(arr, 9)` and 3 for `shortestWindow(arr, 10)`. These match the dry runs.

## 8. Time and Space Complexity

Both pointers only move forward. Every number enters the window once and leaves it at most once, so the total work is linear in n.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive, every start | O(n²) | O(1) | n starts, up to n additions each |
| Longest window | O(n) | O(1) | right moves n times, left at most n times |
| Shortest window | O(n) | O(1) | Same pointer moves, only the rule differs |

The `while` inside the `for` looks like O(n²). It is not, because `left` never moves back. Over the whole run the inner loop runs at most n times in total, so the work is O(n + n) = O(n).

Space is O(1) because we keep only a few numbers. Problems over characters often add a count array or hash map for the characters inside the window.

## 9. Common Mistakes

These are the bugs beginners hit most often with dynamic windows.

- **Using if instead of while to shrink.** At `right = 4` the window needed two removals. Fix: shrink in a `while` loop until the window is valid.
- **Recording at the wrong time.** For the longest window, recording before the shrink counts the invalid window 0 to 3 with sum 11 and length 4. Fix: record after the shrink loop for longest and inside it for shortest.
- **Off by one in the length.** Writing `right − left` gives 2 for the window 1 to 3. Fix: both ends count, so use `right − left + 1`.
- **Moving left before subtracting.** If `left` moves first, the wrong number leaves the sum. Fix: subtract `arr[left]` and then move `left`.
- **Using it with negative numbers.** Removing a negative number raises the sum, so shrinking may not fix the window. Fix: use this pattern only when no number is negative, and use prefix sums otherwise.
- **Returning n + 1 for the shortest window.** If no window reaches the target, `min_length` never changes. Fix: return 0 in that case.

## 10. When To Use It

Look for these signals in the problem statement.

- It is about a **subarray** or **substring**, a part with no gaps.
- It asks for the **longest**, **shortest** or **minimum window**, or for a count of such windows.
- No size k is given. A rule decides the size instead, with words like "at most k", "at least k" or "without repeating characters".
- Adding one element to the window and removing one can each be done quickly, usually in O(1).

![Decision: if the problem is about a contiguous subarray or substring, use a fixed window when k is given and a dynamic window otherwise](images/dynamic-size-window/11-when-to-use-58e69d5d.png)

*First check for a contiguous part, then check whether k is given.*

### Classic Problems

- Longest subarray with sum at most k (the example above)
- Minimum Size Subarray Sum, LeetCode 209 (shortest window)
- Longest Substring Without Repeating Characters, LeetCode 3
- Max Consecutive Ones III, LeetCode 1004
- Minimum Window Substring, LeetCode 76

## 11. Key Takeaways

- A dynamic size window is a sliding window whose size is set by a rule and not given as k.
- `right` moves forward on every step. `left` moves forward only to fix the window.
- For the longest valid window shrink while invalid and record after. For the shortest valid window shrink while valid and record inside.
- It is correct because a start that fails once keeps failing as the window grows. So `left` never has to move back.
- Each element enters once and leaves at most once, so it runs in O(n) time and O(1) extra space instead of O(n²).
- Sum rules only work when no number is negative.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sliding%20Window/longest-substring-without-repeating-characters.md) |
| 2 | [Longest Repeating Character Replacement](https://leetcode.com/problems/longest-repeating-character-replacement/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sliding%20Window/longest-repeating-character-replacement.md) |
| 3 | [Minimum Size Subarray Sum](https://leetcode.com/problems/minimum-size-subarray-sum/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sliding%20Window/minimum-size-subarray-sum.md) |
| 4 | [Max Consecutive Ones III](https://leetcode.com/problems/max-consecutive-ones-iii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sliding%20Window/max-consecutive-ones-iii.md) |
| 5 | [Minimum Window Substring](https://leetcode.com/problems/minimum-window-substring/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/minimum-window-substring.md) |
