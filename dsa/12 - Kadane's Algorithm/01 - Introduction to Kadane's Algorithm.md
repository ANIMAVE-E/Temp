# Introduction to Kadane's Algorithm

> Understand the idea of keeping a running sum and resetting when it becomes negative

Source: https://algorithmxlr8.io/dsa-topic/kadanes-algorithm-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/kadanes-algorithm-introduction-d3a4cadaa06f8a7d778c.mp4)

[![Video lesson](images/kadanes-algorithm-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/kadanes-algorithm-introduction-d3a4cadaa06f8a7d778c.mp4)

## Introduction

**Kadane's Algorithm** finds the largest sum of any group of neighbouring numbers in an array. It does this in one pass from left to right.

Think of a shopkeeper who writes down each day's profit or loss. He wants the best run of days in a row. Kadane's idea is simple. Keep adding the next day to the run. If the days so far add up to a loss, forget them and start counting again from the next day.

The maximum subarray sum is one of the most asked interview questions. The plain way checks every group and takes O(n²) or even O(n³) time. Kadane's Algorithm needs **O(n)** time and O(1) extra space. Its idea also shows up again in circular arrays, stock profit and 2D matrix problems.

By the end of this doc you will be able to run Kadane's Algorithm by hand and write it from memory.

![Array -2, 1, -3, 4, -1, 2, 1, -5, 4 with cells 3 to 6 marked as the best subarray with sum 6](images/kadanes-algorithm-introduction/01-overview-b4e50753.png)

*The best group of neighbours is 4, -1, 2, 1 with sum 6.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `arr = [-2, 1, -3, 4, -1, 2, 1, -5, 4]`, find the **largest sum of any subarray** and return that sum.

A **subarray** is a group of elements that sit next to each other in the array. The word **contiguous** means the same thing: no gaps. So 4, -1, 2 is a subarray, but 4, 2 is not because it skips -1.

The array has both positive and negative numbers. That is what makes the problem hard. If every number were positive, the whole array would be the answer.

### The Naive Way

The first idea is to try every subarray. Pick a start index `i` and an end index `j`. Add up everything from `i` to `j` and remember the biggest total.

Here are the subarrays that start at index 3. Each one is added again from scratch.

![Four subarrays that start at index 3 with sums 4, 3, 5 and 6, each added again from scratch](images/kadanes-algorithm-introduction/02-brute-force-31a05a0b.png)

*The naive way adds every subarray from scratch. Starting at index 3 it reaches 6.*

`maxSubarrayBrute` below does exactly this with three loops. The first two loops choose the start and the end. The third loop adds the numbers in between.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <climits>
#include <algorithm>
using namespace std;

int maxSubarrayBrute(vector<int>& arr) {
    int n = arr.size();
    int maxSum = INT_MIN;
    for (int i = 0; i < n; i++) {
        for (int j = i; j < n; j++) {
            int currentSum = 0;
            for (int k = i; k <= j; k++) {
                currentSum += arr[k];
            }
            maxSum = max(maxSum, currentSum);
        }
    }
    return maxSum;
}

int main() {
    vector<int> arr = {-2, 1, -3, 4, -1, 2, 1, -5, 4};
    cout << "Maximum Subarray Sum = " << maxSubarrayBrute(arr) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    public static int maxSubarrayBrute(int[] arr) {
        int n = arr.length;
        int maxSum = Integer.MIN_VALUE;
        for (int i = 0; i < n; i++) {
            for (int j = i; j < n; j++) {
                int currentSum = 0;
                for (int k = i; k <= j; k++) {
                    currentSum += arr[k];
                }
                maxSum = Math.max(maxSum, currentSum);
            }
        }
        return maxSum;
    }

    public static void main(String[] args) {
        int[] arr = {-2, 1, -3, 4, -1, 2, 1, -5, 4};
        System.out.println("Maximum Subarray Sum = " + maxSubarrayBrute(arr));
    }
}

```

**python**

```python
def max_subarray_brute(arr):
    n = len(arr)
    max_sum = float("-inf")
    for i in range(n):
        for j in range(i, n):
            current_sum = 0
            for k in range(i, j + 1):
                current_sum += arr[k]
            max_sum = max(max_sum, current_sum)
    return max_sum


if __name__ == "__main__":
    arr = [-2, 1, -3, 4, -1, 2, 1, -5, 4]
    print(f"Maximum Subarray Sum = {max_subarray_brute(arr)}")

```

**csharp**

```csharp
using System;

public class Program
{
    public static int MaxSubarrayBrute(int[] arr)
    {
        int n = arr.Length;
        int maxSum = int.MinValue;
        for (int i = 0; i < n; i++)
        {
            for (int j = i; j < n; j++)
            {
                int currentSum = 0;
                for (int k = i; k <= j; k++)
                {
                    currentSum += arr[k];
                }
                maxSum = Math.Max(maxSum, currentSum);
            }
        }
        return maxSum;
    }

    static void Main()
    {
        int[] arr = { -2, 1, -3, 4, -1, 2, 1, -5, 4 };
        Console.WriteLine("Maximum Subarray Sum = " + MaxSubarrayBrute(arr));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
)

func maxSubarrayBrute(arr []int) int {
	n := len(arr)
	maxSum := math.MinInt64
	for i := 0; i < n; i++ {
		for j := i; j < n; j++ {
			currentSum := 0
			for k := i; k <= j; k++ {
				currentSum += arr[k]
			}
			maxSum = max(maxSum, currentSum)
		}
	}
	return maxSum
}

func main() {
	arr := []int{-2, 1, -3, 4, -1, 2, 1, -5, 4}
	fmt.Println("Maximum Subarray Sum =", maxSubarrayBrute(arr))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

It prints 6, which is the right answer. The problem is how much work it does.

### Why the Naive Way Is Slow

An array of n numbers has n × (n + 1) / 2 subarrays. For n = 9 that is 9 × 10 / 2 = 45 subarrays. For n = 10,000 it is already more than 50 million.

The three loops add each subarray again from the start, so the time is **O(n³)**. You can keep a running total inside the second loop to bring it down to O(n²). For n = 100,000 that is still about 5 billion subarrays to look at. That is far too slow for an interview or a real system.

## 2. The Core Idea

Kadane's Algorithm looks at the array one index at a time. At each index it keeps one number: **the best sum of a subarray that ends exactly at this index**. We call it `currentSum`.

Any subarray that ends at index `i` has only two shapes. It is either `arr[i]` alone, or it is a subarray ending at `i − 1` with `arr[i]` added on. So at each index there are only two choices.

- **Extend**: add `arr[i]` to the best subarray that ended at `i − 1`. The new sum is `currentSum + arr[i]`.
- **Restart**: throw the old part away and begin a new subarray at `arr[i]`. The new sum is just `arr[i]`.

We pick whichever choice gives the bigger sum. Here is the choice at index 3 of our array, where `currentSum` is -2 and the next value is 4.

![At index 3 extending gives -2 + 4 = 2 and restarting gives 4, so currentSum becomes 4](images/kadanes-algorithm-introduction/03-core-idea-9b63d707.png)

*Extend gives 2 and restart gives 4. The bigger one wins.*

> 💡 **currentSum = max(arr[i], currentSum + arr[i])**. Then **maxSum = max(maxSum, currentSum)**.

### Why a Negative Sum Is Dropped

The two choices differ only by the old part `currentSum`. If that old part is negative, adding it can only make the sum smaller. So we drop it. If it is zero or positive, it never hurts. So we keep it.

![Cells 1 and 2 form an old part with sum -2. With it, 4 becomes 2. Alone it stays 4](images/kadanes-algorithm-introduction/04-negative-hurts-8a8b7d7d.png)

*An old part with a negative sum only pulls the next number down.*

This is why the rule works. The best subarray ending at `i` is built from the best subarray ending at `i − 1`. We never need to look further back. The answer is the biggest `currentSum` seen at any index, and we keep that in `maxSum`.

This is a small example of **dynamic programming**, which means building each answer from an earlier answer. If `dp[i]` is the best sum ending at index i, then `dp[i] = max(arr[i], dp[i − 1] + arr[i])`. Kadane's Algorithm keeps only the last `dp` value instead of the whole array.

## 3. How It Works

We keep two variables as we walk the array. `currentSum` is the best sum of a subarray that ends at the current index. `maxSum` is the biggest sum found anywhere so far.

### Start With the First Element

Both variables start as `arr[0]`. The only subarray that ends at index 0 is `arr[0]` itself, so it is also the best one so far.

Do not start them at 0. If every number is negative, the answer is the least negative number. Starting at 0 would wrongly return 0, the sum of an empty group.

### One Decision per Index

For every index `i` from 1 to n − 1 we do the same two things. First decide between extend and restart. Then update `maxSum`.

![Flowchart that starts with arr0. A negative currentSum means restart and otherwise extend. Then maxSum is updated](images/kadanes-algorithm-introduction/05-loop-3fbfd9bb.png)

*One loop and one decision per index.*

The flowchart asks "is currentSum below 0?" and the code uses `max(arr[i], currentSum + arr[i])`. They are the same test. `arr[i]` is bigger than `currentSum + arr[i]` exactly when `currentSum` is negative.

- If `currentSum` is below 0, set `currentSum = arr[i]`. This is a **restart**.
- Otherwise add `arr[i]` to `currentSum`. This is an **extend**.
- Set `maxSum` to the bigger of `maxSum` and `currentSum`.
- When the loop ends, `maxSum` is the answer.

> **Note:** `currentSum` can go negative and that is fine. A negative `currentSum` is still the best sum ending at that index. It simply gets dropped at the next step.

## 4. Step by Step Example

Let us run Kadane's Algorithm on `arr = [-2, 1, -3, 4, -1, 2, 1, -5, 4]`. We start with `currentSum = -2` and `maxSum = -2`.

### Restart at Index 1

The value is 1. Extending gives -2 + 1 = -1. Restarting gives 1. So we restart and `currentSum = 1`. That beats -2, so `maxSum = 1`.

![Index 0 is dropped and index 1 starts the current subarray with currentSum 1 and maxSum 1](images/kadanes-algorithm-introduction/06-dry-index-1-b005e97e.png)

*Index 1: the old -2 is dropped and 1 starts a new subarray.*

### Keep a Negative Sum at Index 2

The value is -3. Extending gives 1 + (-3) = -2. Restarting gives -3. Extending is bigger, so `currentSum = -2`. `maxSum` stays 1.

The current subarray is now 1, -3 with sum -2. It is negative, so it will be dropped at the next step.

### Restart at Index 3

The value is 4. Extending gives -2 + 4 = 2. Restarting gives 4. So we restart and `currentSum = 4`. Now `maxSum = 4`.

![Indices 0 to 2 are dropped and index 3 starts a new subarray with currentSum 4 and maxSum 4](images/kadanes-algorithm-introduction/07-dry-index-3-e98aee2f.png)

*Index 3: the old part had sum -2, so 4 starts fresh.*

### Grow to the Best Sum

From here `currentSum` never goes below 0, so every step extends. At index 4 it becomes 4 + (-1) = 3. `maxSum` stays 4.

At index 5 it becomes 3 + 2 = 5, a new best. At index 6 it becomes 5 + 1 = 6, so `maxSum = 6`.

![Cells 3 to 6 form the current subarray with sum 6, which is also the best so far](images/kadanes-algorithm-introduction/08-dry-index-6-64f35105.png)

*Index 6: the subarray 4, -1, 2, 1 reaches 6.*

### Finish the Array

At index 7 the value is -5. Extending gives 6 + (-5) = 1. Restarting gives -5. So we extend and `currentSum = 1`. It is still positive, so we keep it.

At index 8 the value is 4. Extending gives 1 + 4 = 5. Restarting gives 4. So `currentSum = 5`. That is less than 6, so `maxSum` stays 6.

![Cells 3 to 6 are the best subarray with sum 6 and the current subarray runs on to index 8 with sum 5](images/kadanes-algorithm-introduction/09-dry-end-4e9b6804.png)

*The end: the current subarray has sum 5, but the best stays 6.*

| i | arr[i] | Extend | Restart | Choice | currentSum | maxSum |
|---|---|---|---|---|---|---|
| 0 | -2 | none | -2 | start | -2 | -2 |
| 1 | 1 | -2 + 1 = -1 | 1 | restart | 1 | 1 |
| 2 | -3 | 1 + (-3) = -2 | -3 | extend | -2 | 1 |
| 3 | 4 | -2 + 4 = 2 | 4 | restart | 4 | 4 |
| 4 | -1 | 4 + (-1) = 3 | -1 | extend | 3 | 4 |
| 5 | 2 | 3 + 2 = 5 | 2 | extend | 5 | 5 |
| 6 | 1 | 5 + 1 = 6 | 1 | extend | 6 | **6** |
| 7 | -5 | 6 + (-5) = 1 | -5 | extend | 1 | 6 |
| 8 | 4 | 1 + 4 = 5 | 4 | extend | 5 | 6 |

The answer is **6**. It comes from the subarray **[4, -1, 2, 1]** at indices 3 to 6. This matches the naive way, but we touched each element only once.

## 5. Code Implementation

`kadane` returns the largest subarray sum of `arr`. The `main` function runs it on five arrays: the example above and four edge cases.

C# uses the PascalCase name `Kadane`. Python uses snake_case names `current_sum` and `max_sum`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int kadane(vector<int>& arr) {
    if (arr.empty()) {
        return 0;
    }
    int currentSum = arr[0];
    int maxSum = arr[0];
    for (int i = 1; i < (int)arr.size(); i++) {
        currentSum = max(arr[i], currentSum + arr[i]);
        maxSum = max(maxSum, currentSum);
    }
    return maxSum;
}

int main() {
    vector<int> arr1 = {-2, 1, -3, 4, -1, 2, 1, -5, 4};
    vector<int> arr2 = {-3, -1, -4, -2};
    vector<int> arr3 = {1, 2, 3, 4};
    vector<int> arr4 = {5};
    vector<int> arr5 = {-2, -3, 4, -1, -2, 1, 5, -3};
    cout << kadane(arr1) << endl;
    cout << kadane(arr2) << endl;
    cout << kadane(arr3) << endl;
    cout << kadane(arr4) << endl;
    cout << kadane(arr5) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    public static int kadane(int[] arr) {
        if (arr.length == 0) {
            return 0;
        }
        int currentSum = arr[0];
        int maxSum = arr[0];
        for (int i = 1; i < arr.length; i++) {
            currentSum = Math.max(arr[i], currentSum + arr[i]);
            maxSum = Math.max(maxSum, currentSum);
        }
        return maxSum;
    }

    public static void main(String[] args) {
        int[] arr1 = {-2, 1, -3, 4, -1, 2, 1, -5, 4};
        int[] arr2 = {-3, -1, -4, -2};
        int[] arr3 = {1, 2, 3, 4};
        int[] arr4 = {5};
        int[] arr5 = {-2, -3, 4, -1, -2, 1, 5, -3};
        System.out.println(kadane(arr1));
        System.out.println(kadane(arr2));
        System.out.println(kadane(arr3));
        System.out.println(kadane(arr4));
        System.out.println(kadane(arr5));
    }
}

```

**python**

```python
def kadane(arr):
    if not arr:
        return 0
    current_sum = arr[0]
    max_sum = arr[0]
    for i in range(1, len(arr)):
        current_sum = max(arr[i], current_sum + arr[i])
        max_sum = max(max_sum, current_sum)
    return max_sum


if __name__ == "__main__":
    arr1 = [-2, 1, -3, 4, -1, 2, 1, -5, 4]
    arr2 = [-3, -1, -4, -2]
    arr3 = [1, 2, 3, 4]
    arr4 = [5]
    arr5 = [-2, -3, 4, -1, -2, 1, 5, -3]
    print(kadane(arr1))
    print(kadane(arr2))
    print(kadane(arr3))
    print(kadane(arr4))
    print(kadane(arr5))

```

**csharp**

```csharp
using System;

public class Program
{
    public static int Kadane(int[] arr)
    {
        if (arr.Length == 0)
        {
            return 0;
        }
        int currentSum = arr[0];
        int maxSum = arr[0];
        for (int i = 1; i < arr.Length; i++)
        {
            currentSum = Math.Max(arr[i], currentSum + arr[i]);
            maxSum = Math.Max(maxSum, currentSum);
        }
        return maxSum;
    }

    static void Main()
    {
        int[] arr1 = { -2, 1, -3, 4, -1, 2, 1, -5, 4 };
        int[] arr2 = { -3, -1, -4, -2 };
        int[] arr3 = { 1, 2, 3, 4 };
        int[] arr4 = { 5 };
        int[] arr5 = { -2, -3, 4, -1, -2, 1, 5, -3 };
        Console.WriteLine(Kadane(arr1));
        Console.WriteLine(Kadane(arr2));
        Console.WriteLine(Kadane(arr3));
        Console.WriteLine(Kadane(arr4));
        Console.WriteLine(Kadane(arr5));
    }
}

```

**go**

```go
package main

import "fmt"

func kadane(arr []int) int {
	if len(arr) == 0 {
		return 0
	}
	currentSum := arr[0]
	maxSum := arr[0]
	for i := 1; i < len(arr); i++ {
		currentSum = max(arr[i], currentSum+arr[i])
		maxSum = max(maxSum, currentSum)
	}
	return maxSum
}

func main() {
	arr1 := []int{-2, 1, -3, 4, -1, 2, 1, -5, 4}
	arr2 := []int{-3, -1, -4, -2}
	arr3 := []int{1, 2, 3, 4}
	arr4 := []int{5}
	arr5 := []int{-2, -3, 4, -1, -2, 1, 5, -3}
	fmt.Println(kadane(arr1))
	fmt.Println(kadane(arr2))
	fmt.Println(kadane(arr3))
	fmt.Println(kadane(arr4))
	fmt.Println(kadane(arr5))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

- The empty check returns 0 when the array has no elements. An empty array has no subarray, so 0 is just our choice. Most problems promise at least one element.
- `currentSum` and `maxSum` both start as `arr[0]`, so all negative arrays work.
- The loop starts at index 1 because index 0 is already used.
- `currentSum = max(arr[i], currentSum + arr[i])` is the restart or extend choice.
- `maxSum = max(maxSum, currentSum)` keeps the best sum seen at any index.
- The program prints 6, -1, 10, 5 and 7. The first one matches the dry run. The next section explains the others.

## 6. Edge Cases

The four extra arrays in `main` cover the cases that trip people up. The most important one is an array with no positive number.

### All Numbers Negative

Take `[-3, -1, -4, -2]`. Every subarray has a negative sum. The best one is the single element -1, so the answer is **-1**.

`currentSum` starts at -3. At index 1 the choice is max(-1, -3 + (-1)) = -1, a restart, and `maxSum = -1`. Index 2 gives max(-4, -5) = -4 and index 3 gives max(-2, -6) = -2. Both are restarts and neither beats -1.

![Array -3, -1, -4, -2 where -1 is the best and every later step restarts](images/kadanes-algorithm-introduction/10-all-negative-9ff8cb7c.png)

*With all negative numbers the answer is the largest single element.*

### Other Cases

The table lists the four arrays from `main` and two more checks. Each answer was run through the code.

| Array | Answer | Why |
|---|---|---|
| [-3, -1, -4, -2] | -1 | All negative, so the biggest single element |
| [1, 2, 3, 4] | 10 | Never restarts, so the whole array |
| [5] | 5 | One element is its own best subarray |
| [-2, -3, 4, -1, -2, 1, 5, -3] | 7 | 4 + (-1) + (-2) + 1 + 5 = 7 |
| [-2, 0, -1] | 0 | The single 0 is the best subarray |
| [] | 0 | No subarray, 0 by our choice |

> 💡 Start `currentSum` and `maxSum` at `arr[0]`, never at 0. Then an all negative array gives the right answer.

## 7. Finding the Subarray Itself

Sometimes the question wants the subarray, not only its sum. We add three indices to the same loop.

- `tempStart` is where the current subarray began. It changes on every restart.
- `start` and `end` mark the best subarray found so far. They change only when `maxSum` improves.

### Track the Indices

On our array `tempStart` becomes 1 at index 1 and 3 at index 3. `maxSum` improves at indices 1, 3, 5 and 6. The last improvement sets `start = 3` and `end = 6`.

| i | Choice | tempStart | currentSum | maxSum | start | end |
|---|---|---|---|---|---|---|
| 0 | start | 0 | -2 | -2 | 0 | 0 |
| 1 | restart | 1 | 1 | 1 | 1 | 1 |
| 2 | extend | 1 | -2 | 1 | 1 | 1 |
| 3 | restart | 3 | 4 | 4 | 3 | 3 |
| 4 | extend | 3 | 3 | 4 | 3 | 3 |
| 5 | extend | 3 | 5 | 5 | 3 | 5 |
| 6 | extend | 3 | 6 | 6 | 3 | 6 |
| 7 | extend | 3 | 1 | 6 | 3 | 6 |
| 8 | extend | 3 | 5 | 6 | 3 | 6 |

![start points at index 3 and end at index 6, marking 4, -1, 2, 1 with maxSum 6](images/kadanes-algorithm-introduction/11-indices-44154670.png)

*start = 3 and end = 6 give the subarray 4, -1, 2, 1.*

`kadaneWithIndices` returns the sum and the subarray. Here the restart test is written as `arr[i] > currentSum + arr[i]`, which is true only when `currentSum` is negative.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

pair<int, vector<int>> kadaneWithIndices(vector<int>& arr) {
    int maxSum = arr[0];
    int currentSum = arr[0];
    int start = 0;
    int end = 0;
    int tempStart = 0;
    for (int i = 1; i < (int)arr.size(); i++) {
        if (arr[i] > currentSum + arr[i]) {
            currentSum = arr[i];
            tempStart = i;
        } else {
            currentSum += arr[i];
        }
        if (currentSum > maxSum) {
            maxSum = currentSum;
            start = tempStart;
            end = i;
        }
    }
    vector<int> subarray(arr.begin() + start, arr.begin() + end + 1);
    return {maxSum, subarray};
}

int main() {
    vector<int> arr = {-2, 1, -3, 4, -1, 2, 1, -5, 4};
    auto result = kadaneWithIndices(arr);
    cout << "Maximum Sum = " << result.first << endl;
    cout << "Subarray =";
    for (int num : result.second) {
        cout << " " << num;
    }
    cout << endl;
    return 0;
}

```

**java**

```java
import java.util.Arrays;

public class Main {
    public static Object[] kadaneWithIndices(int[] arr) {
        int maxSum = arr[0];
        int currentSum = arr[0];
        int start = 0;
        int end = 0;
        int tempStart = 0;
        for (int i = 1; i < arr.length; i++) {
            if (arr[i] > currentSum + arr[i]) {
                currentSum = arr[i];
                tempStart = i;
            } else {
                currentSum += arr[i];
            }
            if (currentSum > maxSum) {
                maxSum = currentSum;
                start = tempStart;
                end = i;
            }
        }
        int[] subarray = Arrays.copyOfRange(arr, start, end + 1);
        return new Object[]{maxSum, subarray};
    }

    public static void main(String[] args) {
        int[] arr = {-2, 1, -3, 4, -1, 2, 1, -5, 4};
        Object[] result = kadaneWithIndices(arr);
        int maxSum = (int) result[0];
        int[] subarray = (int[]) result[1];
        System.out.println("Maximum Sum = " + maxSum);
        StringBuilder sb = new StringBuilder("Subarray =");
        for (int num : subarray) {
            sb.append(" ").append(num);
        }
        System.out.println(sb);
    }
}

```

**python**

```python
def kadane_with_indices(arr):
    max_sum = arr[0]
    current_sum = arr[0]
    start = 0
    end = 0
    temp_start = 0
    for i in range(1, len(arr)):
        if arr[i] > current_sum + arr[i]:
            current_sum = arr[i]
            temp_start = i
        else:
            current_sum += arr[i]
        if current_sum > max_sum:
            max_sum = current_sum
            start = temp_start
            end = i
    subarray = arr[start:end + 1]
    return max_sum, subarray


if __name__ == "__main__":
    arr = [-2, 1, -3, 4, -1, 2, 1, -5, 4]
    max_sum, subarray = kadane_with_indices(arr)
    print(f"Maximum Sum = {max_sum}")
    print("Subarray =", " ".join(map(str, subarray)))

```

**csharp**

```csharp
using System;

public class Program
{
    public static (int, int[]) KadaneWithIndices(int[] arr)
    {
        int maxSum = arr[0];
        int currentSum = arr[0];
        int start = 0;
        int end = 0;
        int tempStart = 0;
        for (int i = 1; i < arr.Length; i++)
        {
            if (arr[i] > currentSum + arr[i])
            {
                currentSum = arr[i];
                tempStart = i;
            }
            else
            {
                currentSum += arr[i];
            }
            if (currentSum > maxSum)
            {
                maxSum = currentSum;
                start = tempStart;
                end = i;
            }
        }
        int[] subarray = new int[end - start + 1];
        Array.Copy(arr, start, subarray, 0, end - start + 1);
        return (maxSum, subarray);
    }

    static void Main()
    {
        int[] arr = { -2, 1, -3, 4, -1, 2, 1, -5, 4 };
        var (maxSum, subarray) = KadaneWithIndices(arr);
        Console.WriteLine("Maximum Sum = " + maxSum);
        Console.WriteLine("Subarray = " + string.Join(" ", subarray));
    }
}

```

**go**

```go
package main

import "fmt"

func kadaneWithIndices(arr []int) (int, []int) {
	maxSum := arr[0]
	currentSum := arr[0]
	start := 0
	end := 0
	tempStart := 0
	for i := 1; i < len(arr); i++ {
		if arr[i] > currentSum+arr[i] {
			currentSum = arr[i]
			tempStart = i
		} else {
			currentSum += arr[i]
		}
		if currentSum > maxSum {
			maxSum = currentSum
			start = tempStart
			end = i
		}
	}
	subarray := arr[start : end+1]
	return maxSum, subarray
}

func main() {
	arr := []int{-2, 1, -3, 4, -1, 2, 1, -5, 4}
	maxSum, subarray := kadaneWithIndices(arr)
	fmt.Println("Maximum Sum =", maxSum)
	fmt.Print("Subarray =")
	for _, num := range subarray {
		fmt.Print(" ", num)
	}
	fmt.Println()
}

```

It prints `Maximum Sum = 6` and `Subarray = 4 -1 2 1`. Because the update uses `>` and not `≥`, a later subarray with the same sum does not replace the first one.

## 8. Time and Space Complexity

Kadane's Algorithm visits each element once and does a fixed amount of work there. That gives linear time.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive with three loops | O(n³) | O(1) | n × (n + 1) / 2 subarrays, each added from scratch |
| Naive with a running total | O(n²) | O(1) | Still looks at every subarray once |
| Kadane's Algorithm | O(n) | O(1) | One pass with one choice per index |
| Kadane with indices | O(n) | O(1) | Three extra integers (the returned copy of the subarray is output) |

Time is O(n) because the loop runs n − 1 times and each step is one comparison and one addition.

Space is O(1) because we keep only `currentSum` and `maxSum`, plus three indices in the second version. We never store the full `dp` array.

## 9. Common Mistakes

These are the bugs beginners hit most often with Kadane's Algorithm.

- **Starting maxSum at 0.** For `[-3, -1, -4, -2]` this returns 0 instead of -1. Fix: start both variables at `arr[0]`.
- **Resetting to 0 before updating maxSum.** Some versions add `arr[i]` and reset `currentSum` to 0 when it is negative. If that reset happens before `maxSum` is updated, `[-3, -1, -4, -2]` returns 0. Fix: use `max(arr[i], currentSum + arr[i])` and then update `maxSum`.
- **Returning currentSum instead of maxSum.** `currentSum` is only the best sum ending at the last index. In our example it ends at 5, not 6. Fix: always return `maxSum`.
- **Moving tempStart at the wrong time.** Copying `tempStart` into `start` on every restart loses the real best subarray. Fix: copy it only when `maxSum` improves.
- **Using it for a subsequence.** Kadane needs neighbours. If you may skip elements, take every positive number instead. Fix: check that the question says subarray or contiguous.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks for the **maximum** or **minimum sum** of a **subarray** or a contiguous range.
- The array has **negative numbers**, so you cannot simply take everything.
- The window size is **not given**. If it were, a fixed sliding window would fit better.
- The answer at each index depends only on the answer at the index before.

![Decision chart: a contiguous subarray asking for the largest sum points to Kadane's Algorithm](images/kadanes-algorithm-introduction/12-when-to-use-90b9d067.png)

*First check for a contiguous part, then check if it asks for the largest sum.*

### Classic Problems

- Maximum Subarray, LeetCode 53 (the exact problem in this doc)
- Maximum Sum Circular Subarray, LeetCode 918 (Kadane for the max and for the min)
- Maximum Product Subarray, LeetCode 152 (a variant that tracks the max and the min product)
- Best Time to Buy and Sell Stock, LeetCode 121 (Kadane on the daily price changes)
- Maximum sum rectangle in a 2D matrix (Kadane on column sums)

## 11. Key Takeaways

- Kadane's Algorithm finds the largest sum of a contiguous subarray in O(n) time and O(1) space.
- `currentSum` is the best sum of a subarray that ends at the current index.
- At each index choose the bigger of restart and extend: `currentSum = max(arr[i], currentSum + arr[i])`.
- A negative running sum only hurts what comes next, so it is dropped.
- `maxSum` keeps the best `currentSum` seen anywhere, and it is the answer.
- Start both variables at `arr[0]` so that an all negative array returns its largest element.
- Add `tempStart`, `start` and `end` when you also need the subarray itself.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Kadane%20S%20Algorithm/maximum-subarray.md) |
| 2 | [Maximum Sum Circular Subarray](https://leetcode.com/problems/maximum-sum-circular-subarray/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Kadane%20S%20Algorithm/maximum-sum-circular-subarray.md) |
| 3 | [Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/maximum-product-subarray.md) |
| 4 | [Best Sightseeing Pair](https://leetcode.com/problems/best-sightseeing-pair/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Kadanes%20Algorithm/best-sightseeing-pair.md) |
