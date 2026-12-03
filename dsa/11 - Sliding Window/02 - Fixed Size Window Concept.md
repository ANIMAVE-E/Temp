# Fixed Size Window Concept

*Sliding Window › Fixed Size Sliding Window*

> Understand problems where the window size does not change

Source: https://algorithmxlr8.io/dsa-topic/fixed-size-window

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/fixed-size-window-29304fe9ef29201e5652.mp4)

[![Video lesson](images/fixed-size-window/video-poster.webp)](https://media.algorithmxlr8.io/dsa/fixed-size-window-29304fe9ef29201e5652.mp4)

## Introduction

A **fixed size window** is a block of exactly `k` neighbouring elements that slides through an array or string one step at a time. Its size never changes.

Think of the 3 day average temperature on the evening news. Each new day the oldest day drops out and today comes in. The reporter does not add all three days again from scratch.

Questions like "maximum sum of k consecutive elements" or "most vowels in a substring of length k" come up often in interviews. A fixed window solves them in **O(n)** time instead of O(n × k).

By the end you will be able to spot a fixed window problem and solve it with one short template.

![Array 2, 5, 3, 8, 6, 1, 4 with a window of size 3 over the first three cells and a window sum of 10](images/fixed-size-window/01-overview-ab93ead5.png)

*A window of size 3 covers 2, 5, 3 and slides right one step at a time.*

## 1. The Problem It Solves

Here is the problem we use through the whole doc. Given `arr = [2, 5, 3, 8, 6, 1, 4]` and `k = 3`, find the **maximum sum of any 3 consecutive elements**.

**Consecutive** means the elements sit next to each other with no gap. Such a group is called a **subarray**. In a string the same thing is called a **substring**.

### The Naive Way

The first idea is to take every group of 3 and add its numbers from scratch.

| Window | Indices | Cells | Sum |
|---|---|---|---|
| 1 | 0 to 2 | 2 + 5 + 3 | 10 |
| 2 | 1 to 3 | 5 + 3 + 8 | 16 |
| 3 | 2 to 4 | 3 + 8 + 6 | **17** |
| 4 | 3 to 5 | 8 + 6 + 1 | 15 |
| 5 | 4 to 6 | 6 + 1 + 4 | 11 |

The biggest sum is **17**. The answer is right, but look at how much adding we did.

![Five windows each summed from scratch: 10, 16, 17, 15 and 11, for 15 additions in total](images/fixed-size-window/02-brute-force-745ad300.png)

*The naive way starts again for every window: 5 windows × 3 additions.*

### Why the Naive Way Is Slow

An array of n numbers has n − k + 1 windows of size k. Here that is 7 − 3 + 1 = 5 windows.

Each window costs k additions, so the total work is about n × k. We write that as **O(n × k)**.

If n = 100000 and k = 50000 that is about 2.5 billion additions. Almost all of them repeat sums we already did for the window before.

## 2. The Core Idea

Put two neighbouring windows side by side. The first window is 2, 5, 3. The next window is 5, 3, 8.

The numbers 5 and 3 are in both windows, and we already added them. When the window moves one step, only two things change. **One number leaves** from the left and **one number enters** from the right.

![Window moves from 2, 5, 3 to 5, 3, 8: 2 leaves, 5 and 3 stay, 8 enters, window sum becomes 16](images/fixed-size-window/07-slide-1-454581f6.png)

*Only the cell that leaves and the cell that enters change the sum.*

So we never add the whole window again. We take the old sum, subtract the number that left and add the number that entered.

![Old sum 10, minus 2 that leaves gives 8, plus 8 that enters gives the new sum 16](images/fixed-size-window/03-core-idea-c9fc1a1e.png)

*10 − 2 + 8 = 16: two operations instead of three additions.*

> 💡 **New sum = old sum − the number that leaves + the number that enters.** Reuse the last sum instead of starting again.

Why is this always correct? The window always holds k neighbours. Moving it one step drops exactly one cell on the left and adds exactly one cell on the right.

Every other cell is shared by both windows, so its value is already inside the old sum.

This update costs O(1) no matter how big k is. That single fact is what makes a fixed window fast.

## 3. How It Works

We walk through the array with one index `i`. While sliding, `i` is the index of the cell that **enters** the window.

The window holds k cells and ends at `i`, so it starts at `i − k + 1`. The cell just before that start is `arr[i − k]`. That is the cell that **leaves**.

![With k = 3 and i = 3, arr0 = 2 leaves, the window covers index 1 to 3 and arr3 = 8 enters](images/fixed-size-window/04-indices-b61b19e6.png)

*When i = 3 enters, arr[i − k] = arr[0] leaves and the window is index 1 to 3.*

Check it with k = 3. When i = 3 the cell `arr[3] = 8` enters. The cell `arr[3 − 3] = arr[0] = 2` leaves. The new window covers index 1 to 3.

### Build Then Slide

- **Build**: add `arr[0]` to `arr[k − 1]` once. This gives the first window.
- **Slide**: for every `i` from k to n − 1, add `arr[i]` and subtract `arr[i − k]`. Then compare the new sum with the best so far.

The window slides n − k times. With n = 7 and k = 3 that is 4 slides. Together with the first window we see 1 + 4 = 5 windows, the same 5 as the naive way.

> **Note:** In a fixed window the left end and the right end always move together by one step. You never need a loop to shrink it. That is the main difference from a variable size window.

## 4. The Template

Every fixed size window problem follows the same three moves. Only the thing you keep about the window changes from problem to problem.

- **Build the first window**: loop from index 0 to k − 1 and fill your window state, such as a sum or a count.
- **Slide the window**: loop from index k to n − 1. Add the element that enters and remove the element that leaves.
- **Track the answer**: check the first window and every window after a slide against the best result.

![Flow chart of the template. Build the first window and set maxSum. While i is less than n add arri and subtract arri − k, then keep the bigger sum. When i reaches n return maxSum](images/fixed-size-window/05-template-410de5ca.png)

*Build once, then slide and record until i reaches n.*

The **window state** is whatever you need to know about the current window. For the maximum sum it is one number, `windowSum`.

> **Note:** Set the best answer from the first window before the loop starts. When k = n the loop never runs, and that first window is the only answer.

## 5. Step by Step Example

Let us run the template on `arr = [2, 5, 3, 8, 6, 1, 4]` with `k = 3`. We keep two variables.

`windowSum` is the sum of the current window. `maxSum` is the biggest window sum seen so far.

### Build the First Window

Add the first 3 numbers: 2 + 5 + 3 = 10. So `windowSum = 10` and `maxSum = 10`.

![First window 2, 5, 3 at indices 0 to 2 with windowSum 10 and maxSum 10](images/fixed-size-window/06-first-window-ad9ed1ac.png)

*The first window is built once with k additions.*

### First Slide

Now i = 3. The 8 at index 3 enters and the 2 at index 0 leaves. `windowSum` = 10 − 2 + 8 = 16.

16 is bigger than 10, so `maxSum` becomes 16.

![Window 5, 3, 8 at indices 1 to 3: 2 leaves, 8 enters, windowSum 16, maxSum 16](images/fixed-size-window/07-slide-1-454581f6.png)

*Slide 1: the sum rises to 16, a new best.*

### Second Slide

Now i = 4. The 6 at index 4 enters and the 5 at index 1 leaves. `windowSum` = 16 − 5 + 6 = 17.

17 is bigger than 16, so `maxSum` becomes 17.

![Window 3, 8, 6 at indices 2 to 4: 5 leaves, 6 enters, windowSum 17, maxSum 17](images/fixed-size-window/08-slide-2-9ddc3843.png)

*Slide 2: the sum rises to 17, the best of all.*

### Third Slide

Now i = 5. The 1 at index 5 enters and the 3 at index 2 leaves. `windowSum` = 17 − 3 + 1 = 15.

15 is smaller than 17, so `maxSum` stays 17.

![Window 8, 6, 1 at indices 3 to 5: 3 leaves, 1 enters, windowSum 15, maxSum stays 17](images/fixed-size-window/09-slide-3-2bd159f8.png)

*Slide 3: the sum drops to 15 and the best stays 17.*

### Last Slide

Now i = 6. The 4 at index 6 enters and the 8 at index 3 leaves. `windowSum` = 15 − 8 + 4 = 11.

`maxSum` stays 17. Index 6 is the last index, so the loop ends here.

![Window 6, 1, 4 at indices 4 to 6: 8 leaves, 4 enters, windowSum 11, maxSum stays 17](images/fixed-size-window/10-slide-4-2f535de6.png)

*Slide 4: the window reaches the end and the best stays 17.*

| Step | Window (indices) | Leaves | Enters | windowSum | maxSum |
|---|---|---|---|---|---|
| Build | 0 to 2: 2, 5, 3 | none | 2, 5, 3 | 2 + 5 + 3 = 10 | 10 |
| i = 3 | 1 to 3: 5, 3, 8 | 2 | 8 | 10 − 2 + 8 = 16 | 16 |
| i = 4 | 2 to 4: 3, 8, 6 | 5 | 6 | 16 − 5 + 6 = 17 | 17 |
| i = 5 | 3 to 5: 8, 6, 1 | 3 | 1 | 17 − 3 + 1 = 15 | 17 |
| i = 6 | 4 to 6: 6, 1, 4 | 8 | 4 | 15 − 8 + 4 = 11 | 17 |

The answer is **17** from the window 3, 8, 6 at index 2 to 4. It matches the naive way.

![The best window 3, 8, 6 at indices 2 to 4 highlighted, with answer 3 + 8 + 6 = 17](images/fixed-size-window/11-answer-952addf1.png)

*The window 3, 8, 6 gives the maximum sum 17.*

We did 3 additions for the first window and then 2 operations per slide. That is 3 + 4 × 2 = 11 operations instead of 15.

The saving grows as k grows, because a slide always costs 2 operations.

## 6. Code Implementation

`maxSumWindow` takes the array and k. It returns the biggest sum of any k consecutive elements and assumes 1 ≤ k ≤ n.

C# uses the PascalCase name `MaxSumWindow`. Python uses snake_case names such as `max_sum_window` and `window_sum`, so the built in `sum` is never hidden.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int maxSumWindow(const vector<int>& arr, int k) {
    int n = arr.size();
    int windowSum = 0;
    for (int i = 0; i < k; i++) {
        windowSum += arr[i];
    }
    int maxSum = windowSum;
    for (int i = k; i < n; i++) {
        windowSum += arr[i];
        windowSum -= arr[i - k];
        maxSum = max(maxSum, windowSum);
    }
    return maxSum;
}

int main() {
    vector<int> arr = {2, 5, 3, 8, 6, 1, 4};
    int k = 3;
    cout << maxSumWindow(arr, k) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static int maxSumWindow(int[] arr, int k) {
        int n = arr.length;
        int windowSum = 0;
        for (int i = 0; i < k; i++) {
            windowSum += arr[i];
        }
        int maxSum = windowSum;
        for (int i = k; i < n; i++) {
            windowSum += arr[i];
            windowSum -= arr[i - k];
            maxSum = Math.max(maxSum, windowSum);
        }
        return maxSum;
    }

    public static void main(String[] args) {
        int[] arr = {2, 5, 3, 8, 6, 1, 4};
        int k = 3;
        System.out.println(maxSumWindow(arr, k));
    }
}
```

**python**

```python
def max_sum_window(arr, k):
    n = len(arr)
    window_sum = 0
    for i in range(k):
        window_sum += arr[i]
    max_sum = window_sum
    for i in range(k, n):
        window_sum += arr[i]
        window_sum -= arr[i - k]
        max_sum = max(max_sum, window_sum)
    return max_sum


if __name__ == "__main__":
    arr = [2, 5, 3, 8, 6, 1, 4]
    k = 3
    print(max_sum_window(arr, k))
```

**csharp**

```csharp
using System;

public class Program
{
    static int MaxSumWindow(int[] arr, int k)
    {
        int n = arr.Length;
        int windowSum = 0;
        for (int i = 0; i < k; i++)
        {
            windowSum += arr[i];
        }
        int maxSum = windowSum;
        for (int i = k; i < n; i++)
        {
            windowSum += arr[i];
            windowSum -= arr[i - k];
            maxSum = Math.Max(maxSum, windowSum);
        }
        return maxSum;
    }

    static void Main()
    {
        int[] arr = { 2, 5, 3, 8, 6, 1, 4 };
        int k = 3;
        Console.WriteLine(MaxSumWindow(arr, k));
    }
}
```

**go**

```go
package main

import "fmt"

func maxSumWindow(arr []int, k int) int {
	n := len(arr)
	windowSum := 0
	for i := 0; i < k; i++ {
		windowSum += arr[i]
	}
	maxSum := windowSum
	for i := k; i < n; i++ {
		windowSum += arr[i]
		windowSum -= arr[i-k]
		maxSum = max(maxSum, windowSum)
	}
	return maxSum
}

func main() {
	arr := []int{2, 5, 3, 8, 6, 1, 4}
	k := 3
	fmt.Println(maxSumWindow(arr, k))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

- The first loop adds `arr[0]` to `arr[k − 1]`. That is the first window, and `maxSum` starts as its sum.
- In the second loop `i` is the index of the cell that enters. The cell that leaves is `arr[i − k]`, exactly k steps behind it.
- `windowSum += arr[i]` and `windowSum -= arr[i - k]` are the whole slide. They cost two operations whatever the value of k.
- `maxSum = max(maxSum, windowSum)` checks each new window right after it is formed.
- For `[2, 5, 3, 8, 6, 1, 4]` and k = 3 the program prints 17, the same as the dry run.

## 7. Other Fixed Window Problems

The template stays the same for every fixed window problem. You only change the window state and how one element entering or leaving updates it.

| Problem | Window state | Element enters | Element leaves | Record |
|---|---|---|---|---|
| Max sum of k elements | sum | add it | subtract it | biggest sum |
| Max average of k elements | sum | add it | subtract it | biggest sum ÷ k |
| Most vowels in length k | vowel count | +1 if vowel | −1 if vowel | biggest count |
| Anagram of a pattern | letter counts | count goes up | count goes down | counts match |

For the average question you do not divide on every slide. Track the biggest sum and divide by k once at the end. Here that is 17 ÷ 3 ≈ 5.67.

### Vowels in a Window

Take `s = "abciiidef"` and `k = 3`. We want the most vowels in any substring of length 3.

The window state is `count`, the number of vowels inside the window. A letter changes the count only when it is a vowel.

| Step | Window | Leaves | Enters | count | best |
|---|---|---|---|---|---|
| Build | abc | none | a, b, c | 1 | 1 |
| i = 3 | bci | a | i | 1 − 1 + 1 = 1 | 1 |
| i = 4 | cii | b | i | 1 + 1 = 2 | 2 |
| i = 5 | iii | c | i | 2 + 1 = 3 | 3 |
| i = 6 | iid | i | d | 3 − 1 = 2 | 3 |
| i = 7 | ide | i | e | 2 − 1 + 1 = 2 | 3 |
| i = 8 | def | i | f | 2 − 1 = 1 | 3 |

The answer is **3** from the window "iii". The code is the maximum sum code with one change. An element adds 1 only when it is a vowel.

## 8. Time and Space Complexity

Every element enters the window once and leaves at most once. So the total work grows in a straight line with n.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive, every window | O(n × k) | O(1) | n − k + 1 windows, k additions each |
| Fixed window | O(n) | O(1) | k additions, then 2 operations per slide |
| Fixed window with counts | O(n) | O(d) | d = number of different values counted |

The fixed window does k additions to build the first window. Then it does 2 operations for each of the n − k slides.

That is k + 2(n − k) operations in total, which is O(n). For our example it is 3 + 2 × 4 = 11.

Space is O(1) because we only keep `windowSum`, `maxSum` and the index `i`. Problems that count letters also keep a count array, and its size depends on the alphabet and not on n.

## 9. Common Mistakes

These are the bugs beginners hit most often with a fixed window.

- **Recomputing the window every step.** Adding all k numbers again brings back O(n × k). Fix: update with one add and one subtract.
- **Removing the wrong element.** The cell that leaves is `arr[i − k]`, not `arr[i − k + 1]`. Fix: test the first slide by hand. With i = 3 and k = 3 you must remove `arr[0]`.
- **Not recording the first window.** If `maxSum` starts at 0 and only the loop updates it, the answer is wrong when k = n or when every number is negative. Fix: set `maxSum` to the first window sum before the loop.
- **Starting the slide loop at k − 1.** Then `arr[k − 1]` is added twice and `arr[−1]` is read. Fix: the build loop ends at k − 1 and the slide loop starts at k.
- **Forgetting the case k > n.** No window of size k exists and the build loop reads past the end. Fix: compare k with n first and return what the problem asks for.
- **Overflow on big sums.** Many large values can push a sum past about 2 billion in a 32 bit `int`. Fix: use `long` (or `long long` in C++) when sums can get that big.

## 10. When To Use It

Look for these signals in the problem statement.

- A size is given in words like **size k** or **length k** or **exactly k**.
- The elements must sit together. The question says **consecutive** or **contiguous** or uses the word **subarray** or **substring**.
- It asks about **every window** of that size, such as the maximum or minimum or average or count.
- Adding one element and removing one element can each be done quickly, usually in O(1).

![Decision: if the problem is about a contiguous subarray or substring, use a fixed window when k is given and a variable window otherwise](images/fixed-size-window/12-when-to-use-25e37b60.png)

*First check for a contiguous part, then check whether k is given.*

> **Note:** Quick rule: **k** together with **consecutive** or **subarray** or **substring** usually means a fixed size window. If a rule makes the size grow or shrink, it is a variable size window instead.

### Classic Problems

- Maximum sum subarray of size k (the example above)
- Maximum Average Subarray I, LeetCode 643
- Maximum Number of Vowels in a Substring of Given Length, LeetCode 1456
- Find All Anagrams in a String, LeetCode 438
- First negative number in every window of size k

## 11. Key Takeaways

- A fixed size window is a block of exactly k neighbouring elements that slides one step at a time.
- On each slide one element leaves and one enters, so new sum = old sum − what left + what entered.
- When `arr[i]` enters, `arr[i − k]` leaves. The window covers index i − k + 1 to i.
- Build the first window once and record it. Then slide from i = k to n − 1 and record after every slide.
- It runs in O(n) time and O(1) extra space instead of O(n × k).
- Spot it when a size k is given together with words like consecutive or subarray or substring.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Maximum Average Subarray I](https://leetcode.com/problems/maximum-average-subarray-i/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sliding%20Window/maximum-average-subarray-i.md) |
| 2 | [Find All Anagrams in a String](https://leetcode.com/problems/find-all-anagrams-in-a-string/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/find-all-anagrams-in-a-string.md) |
| 3 | [Permutation in String](https://leetcode.com/problems/permutation-in-string/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sliding%20Window/permutation-in-string.md) |
| 4 | [Maximum Sum of Distinct Subarrays With Length K](https://leetcode.com/problems/maximum-sum-of-distinct-subarrays-with-length-k/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sliding%20Window/maximum-sum-of-distinct-subarrays-with-length-k.md) |
| 5 | [Substring with Concatenation of All Words](https://leetcode.com/problems/substring-with-concatenation-of-all-words/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sliding%20Window/substring-with-concatenation-of-all-words.md) |
