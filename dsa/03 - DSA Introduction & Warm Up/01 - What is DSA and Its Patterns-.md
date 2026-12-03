# What is DSA and Its Patterns?

> Learn what Data Structures and Algorithms are and understand common problem-solving patterns

Source: https://algorithmxlr8.io/dsa-topic/what-is-dsa-and-patterns

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/what-is-dsa-and-patterns-44c5f80a85da9d1f0464.mp4)

[![Video lesson](images/what-is-dsa-and-patterns/video-poster.webp)](https://media.algorithmxlr8.io/dsa/what-is-dsa-and-patterns-44c5f80a85da9d1f0464.mp4)

## Introduction

**DSA** stands for **Data Structures and Algorithms**. A **data structure** is a way to store and organise data. An **algorithm** is the list of steps you follow to solve a problem with that data.

Think of a library. The shelves, sections and catalogue are the data structures. The librarian finds your book in a minute without checking every shelf. That method is the algorithm.

Without DSA your code still works, but it can be very slow. With millions of users a bad approach can take hours while a good one takes milliseconds. That is why almost every coding interview tests DSA.

Most DSA problems are not new. They repeat the same few ideas, called **patterns**. By the end of this doc you will know all 27 patterns by name and be able to pick the right one for a question.

![A data structure and an algorithm combine into a pattern. The pattern leads to a fast and correct solution](images/what-is-dsa-and-patterns/01-overview-1aae1ee0.png)

*A pattern is a known pairing of a data structure and an algorithm.*

## 1. The Problem It Solves

Here is a small problem we will use throughout the doc. We are given the sorted array `nums = [1, 2, 3, 4, 6]` and `target = 6`. Find two positions whose values add up to 6.

### The Naive Way

A beginner with no pattern in mind checks **every pair** with two nested loops. The first number is tried with every later number. Then the second number is tried with every later number, and so on.

| Check | Pair (indices) | Sum | Equal to 6 |
|---|---|---|---|
| 1 | 0 and 1: 1 + 2 | 3 | no |
| 2 | 0 and 2: 1 + 3 | 4 | no |
| 3 | 0 and 3: 1 + 4 | 5 | no |
| 4 | 0 and 4: 1 + 6 | 7 | no |
| 5 | 1 and 2: 2 + 3 | 5 | no |
| 6 | 1 and 3: 2 + 4 | **6** | **yes** |

It finds indices 1 and 3 on the 6th check. In the worst case it checks every pair. 5 numbers have 5 × 4 ÷ 2 = 10 pairs.

### Why the Naive Way Is Slow

An array of n numbers has n × (n − 1) ÷ 2 pairs. So the work grows like **O(n²)**. For n = 100,000 that is about 5 billion checks. That is far too slow for any test.

The naive way also ignores a free clue. The array is **sorted**. Solving every new problem from scratch is also slow for you, because there are thousands of problems to practise.

## 2. The Core Idea

The key idea is simple: **do not solve every problem from zero**. Read the problem and spot its clues. Then match the clues to a known pattern and reuse its template.

A **pattern** is a reusable approach that solves a whole family of problems. Our pair problem has three clues: a sorted array, a pair and a target sum. Those clues point to the **Two Pointers** pattern.

![Read the problem and spot the signal sorted plus pair plus target. That picks Two Pointers. It answers in O(n) instead of O(n squared)](images/what-is-dsa-and-patterns/02-core-idea-0dbb8247.png)

*Clues in the question lead to a pattern. The pattern gives a fast answer.*

Why does a pattern work? Because it uses a fact about the input that the naive way ignores. Take a sorted array where the smallest plus the largest is already too big. The largest number can then never be part of the answer. So we drop it in one step instead of testing it against every other number.

Each pattern has a fact like this behind it. Learn the fact once and it works for every problem in that family.

> 💡 **Do not ask "how do I solve this problem?" Ask "which pattern is this problem?"**

## 3. How To Start With DSA

Before DSA you should be comfortable with one programming language. Any of the five languages in this course works well. You need its basics such as loops, functions, arrays and classes.

- Pick **one language** and stay with it while you learn DSA.
- Begin with **arrays and strings**. They are the base for most other patterns.
- Follow a fixed order instead of jumping between topics. For example: arrays → hash map → two pointers → sliding window → stack → binary search.
- Focus on **understanding the pattern**, not on memorising solutions. Solve about 5 problems per pattern to see it in different forms.
- After every 5 or 6 patterns, go back and solve the older problems again. This builds pattern recognition.

This course groups DSA into **27 core patterns** in 7 parts. Each part builds on the one before it.

![Seven parts in order from Foundation and Core Techniques through Linear Structures, Sorting and Searching, Recursion and Trees to Advanced](images/what-is-dsa-and-patterns/03-seven-parts-e5a33716.png)

*The 27 patterns are learned in 7 parts, from foundation to advanced.*

The next seven sections give a short tour of every pattern. Each one explains the idea and shows a tiny program you can run. It also says why the pattern appears in problems. Every pattern also has its own full doc later in the course.

> **Note:** All examples below are small programs that you can run in all five languages. C# uses PascalCase names. In Python a few names change because they would hide a built in function. So `sum` becomes `total`, `window_sum` or `total_sum`. And `max` becomes `max_val` or `max_sum`.

## 4. Part 1 Foundation

Part 1 builds the base: how data sits in memory and how to walk through it. Every later pattern uses these three.

### Arrays

An **array** stores elements in one **contiguous** block of memory. This means each element sits right next to the next one. Because of this you can reach any element by its **index** (its position, starting at 0) in O(1) time.

Most array problems walk through the array once. They keep a few useful variables updated on the way, such as `max`, `sum` or `count`. The goal is to avoid scanning the same elements again and again.

This example finds the largest value in `[3, 7, 2, 9, 5]` in one pass.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> nums = {3, 7, 2, 9, 5};
    int maxVal = nums[0];

    for (int i = 1; i < (int)nums.size(); i++) {
        if (nums[i] > maxVal) {
            maxVal = nums[i];
        }
    }

    cout << maxVal << endl;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] nums = {3, 7, 2, 9, 5};
        int max = nums[0];

        for (int i = 1; i < nums.length; i++) {
            if (nums[i] > max) {
                max = nums[i];
            }
        }

        System.out.println(max);
    }
}
```

**python**

```python
if __name__ == "__main__":
    nums = [3, 7, 2, 9, 5]
    max_val = nums[0]

    for i in range(1, len(nums)):
        if nums[i] > max_val:
            max_val = nums[i]

    print(max_val)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] nums = { 3, 7, 2, 9, 5 };
        int max = nums[0];

        for (int i = 1; i < nums.Length; i++)
        {
            if (nums[i] > max)
            {
                max = nums[i];
            }
        }

        Console.WriteLine(max);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	nums := []int{3, 7, 2, 9, 5}
	maxVal := nums[0]

	for i := 1; i < len(nums); i++ {
		if nums[i] > maxVal {
			maxVal = nums[i]
		}
	}

	fmt.Println(maxVal)
}
```

It starts with `nums[0] = 3` as the best so far. The best then becomes 7 and later 9. It prints **9**.

> 💡 An array is like a row of **numbered lockers**. You walk straight to locker number i without any searching.

### Strings

A **string** is a sequence of characters. So most string problems are really array problems on characters. You walk through it and count or compare.

Strings in Java, Python, C# and Go are **immutable**. Once created they cannot change, and every change makes a new string. That is why building a string with `+` inside a loop can cost O(n²).

Use a builder instead. Java and C# have `StringBuilder` and Go has `strings.Builder`. In Python collect the parts in a list and call `"".join`. In C++ `std::string` can be changed in place.

This example counts how many times `'l'` appears in `"hello"`.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string s = "hello";
    int count = 0;

    for (char c : s) {
        if (c == 'l') {
            count++;
        }
    }

    cout << count << endl;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String s = "hello";
        int count = 0;

        for (char c : s.toCharArray()) {
            if (c == 'l') {
                count++;
            }
        }

        System.out.println(count);
    }
}
```

**python**

```python
if __name__ == "__main__":
    s = "hello"
    count = 0

    for c in s:
        if c == 'l':
            count += 1

    print(count)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        string s = "hello";
        int count = 0;

        foreach (char c in s)
        {
            if (c == 'l')
            {
                count++;
            }
        }

        Console.WriteLine(count);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	s := "hello"
	count := 0

	for _, c := range s {
		if c == 'l' {
			count++
		}
	}

	fmt.Println(count)
}
```

It checks the 5 characters one by one and prints **2**.

### Bit Manipulation

Every integer is stored in memory as **bits**, a sequence of 0s and 1s. Bit manipulation works on those bits directly with operators such as AND (`&`), OR (`|`), XOR (`^`), NOT (`~`) and shifts (`<<`, `>>`). Each one takes O(1) time.

XOR has two rules that solve many problems: `a ^ a = 0` and `a ^ 0 = a`. XOR also gives the same result in any order, so equal numbers cancel each other wherever they sit.

In `[2, 3, 2, 4, 3]` every number appears twice except one. This example finds that one number.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> nums = {2, 3, 2, 4, 3};

    int result = 0;
    for (int num : nums) {
        result ^= num;
    }

    cout << result << endl;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] nums = {2, 3, 2, 4, 3};

        int result = 0;
        for (int num : nums) {
            result ^= num;
        }

        System.out.println(result);
    }
}
```

**python**

```python
if __name__ == "__main__":
    nums = [2, 3, 2, 4, 3]

    result = 0
    for num in nums:
        result ^= num

    print(result)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] nums = { 2, 3, 2, 4, 3 };

        int result = 0;
        foreach (int num in nums)
        {
            result ^= num;
        }

        Console.WriteLine(result);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	nums := []int{2, 3, 2, 4, 3}

	result := 0
	for _, num := range nums {
		result ^= num
	}

	fmt.Println(result)
}
```

The pairs cancel because 2 ^ 2 = 0 and 3 ^ 3 = 0. So the result is 0 ^ 4 = **4**.

> **Note:** XOR is like a light switch. Flip it once and it is on. Flip it again with the same value and it is off. Pairs cancel and only the unpaired value is left.

## 5. Part 2 Core Techniques

Part 2 covers the techniques that solve the largest share of interview problems. Most of them turn an O(n²) idea into O(n).

### Hash Tables

A **hash table** stores key and value pairs. A **hash function** turns each key into an array position. So the table knows exactly where to store or find the value without scanning. Lookup, insert and update take **O(1) on average**.

Use it to count frequencies, find duplicates or remember values you have already seen. It is called `unordered_map` in C++, `HashMap` in Java, `dict` in Python, `Dictionary` in C# and `map` in Go.

This example counts how often each number appears in `[1, 2, 3, 2, 1, 4]`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <unordered_map>
using namespace std;

int main() {
    vector<int> nums = {1, 2, 3, 2, 1, 4};

    unordered_map<int, int> freq;

    for (int num : nums) {
        freq[num]++;
    }

    for (auto& [k, v] : freq) {
        cout << k << ":" << v << " ";
    }
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        int[] nums = {1, 2, 3, 2, 1, 4};

        HashMap<Integer, Integer> freq = new HashMap<>();

        for (int num : nums) {
            freq.put(num, freq.getOrDefault(num, 0) + 1);
        }

        System.out.println(freq);
    }
}
```

**python**

```python
if __name__ == "__main__":
    nums = [1, 2, 3, 2, 1, 4]

    freq = {}
    for num in nums:
        freq[num] = freq.get(num, 0) + 1

    print(freq)
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int[] nums = { 1, 2, 3, 2, 1, 4 };

        var freq = new Dictionary<int, int>();

        foreach (int num in nums)
        {
            freq[num] = freq.ContainsKey(num) ? freq[num] + 1 : 1;
        }

        foreach (var pair in freq)
        {
            Console.Write(pair.Key + ":" + pair.Value + " ");
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	nums := []int{1, 2, 3, 2, 1, 4}

	freq := map[int]int{}

	for _, num := range nums {
		freq[num]++
	}

	fmt.Println(freq)
}
```

The counts are 1 → 2, 2 → 2, 3 → 1 and 4 → 1. The print order can differ between languages because a hash table does not keep its keys in sorted order.

> 💡 If your first idea has **two nested loops** (O(n²)), there is often a **hash table** solution in O(n).

### Two Pointers

**Two pointers** means two index variables that move through an array or string. Usually one starts at the beginning (`left`) and one starts at the end (`right`).

In a sorted array we look at `nums[left] + nums[right]`. If the sum is too small, move `left` right to get a bigger number. If it is too big, move `right` left to get a smaller number. Stop when the sum matches or the pointers meet.

This is the pair problem from section 1: `[1, 2, 3, 4, 6]` with target 6.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> nums = {1, 2, 3, 4, 6};
    int target = 6;

    int left = 0, right = nums.size() - 1;

    while (left < right) {
        int sum = nums[left] + nums[right];

        if (sum == target) {
            cout << left << " " << right << endl;
            break;
        } else if (sum < target) {
            left++;
        } else {
            right--;
        }
    }
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] nums = {1, 2, 3, 4, 6};
        int target = 6;

        int left = 0, right = nums.length - 1;

        while (left < right) {
            int sum = nums[left] + nums[right];

            if (sum == target) {
                System.out.println(left + " " + right);
                break;
            } else if (sum < target) {
                left++;
            } else {
                right--;
            }
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    nums = [1, 2, 3, 4, 6]
    target = 6

    left, right = 0, len(nums) - 1

    while left < right:
        total = nums[left] + nums[right]

        if total == target:
            print(left, right)
            break
        elif total < target:
            left += 1
        else:
            right -= 1
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] nums = { 1, 2, 3, 4, 6 };
        int target = 6;

        int left = 0, right = nums.Length - 1;

        while (left < right)
        {
            int sum = nums[left] + nums[right];

            if (sum == target)
            {
                Console.WriteLine(left + " " + right);
                break;
            }
            else if (sum < target)
            {
                left++;
            }
            else
            {
                right--;
            }
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	nums := []int{1, 2, 3, 4, 6}
	target := 6

	left, right := 0, len(nums)-1

	for left < right {
		sum := nums[left] + nums[right]

		if sum == target {
			fmt.Println(left, right)
			break
		} else if sum < target {
			left++
		} else {
			right--
		}
	}
}
```

It prints **1 3** because 2 + 4 = 6. Section 11 walks through it step by step.

### Prefix Sum

A **prefix sum** array stores the sum of all elements from index 0 to i at each index i. You pay O(n) once to build it. After that the sum of any range takes O(1).

The sum from index i to j is `prefix[j] − prefix[i − 1]`. When i = 0 there is nothing to subtract, so the range sum is just `prefix[j]`.

For `nums = [2, 4, 1, 5, 3]` the prefix array is `[2, 6, 7, 12, 15]`.

![Array 2, 4, 1, 5, 3 with prefix sums 2, 6, 7, 12, 15. The range 1 to 3 is prefix3 minus prefix0, so 12 minus 2 equals 10](images/what-is-dsa-and-patterns/04-prefix-sum-b2568d8a.png)

*Sum of indices 1 to 3 = prefix[3] − prefix[0] = 12 − 2 = 10.*

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> nums = {2, 4, 1, 5, 3};

    vector<int> prefix(nums.size());
    prefix[0] = nums[0];

    for (int i = 1; i < (int)nums.size(); i++) {
        prefix[i] = prefix[i - 1] + nums[i];
    }

    int sum = prefix[3] - prefix[0];
    cout << sum << endl;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] nums = {2, 4, 1, 5, 3};

        int[] prefix = new int[nums.length];
        prefix[0] = nums[0];

        for (int i = 1; i < nums.length; i++) {
            prefix[i] = prefix[i - 1] + nums[i];
        }

        int sum = prefix[3] - prefix[0];
        System.out.println(sum);
    }
}
```

**python**

```python
if __name__ == "__main__":
    nums = [2, 4, 1, 5, 3]

    prefix = [0] * len(nums)
    prefix[0] = nums[0]

    for i in range(1, len(nums)):
        prefix[i] = prefix[i - 1] + nums[i]

    total = prefix[3] - prefix[0]
    print(total)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] nums = { 2, 4, 1, 5, 3 };

        int[] prefix = new int[nums.Length];
        prefix[0] = nums[0];

        for (int i = 1; i < nums.Length; i++)
        {
            prefix[i] = prefix[i - 1] + nums[i];
        }

        int sum = prefix[3] - prefix[0];
        Console.WriteLine(sum);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	nums := []int{2, 4, 1, 5, 3}

	prefix := make([]int, len(nums))
	prefix[0] = nums[0]

	for i := 1; i < len(nums); i++ {
		prefix[i] = prefix[i-1] + nums[i]
	}

	sum := prefix[3] - prefix[0]
	fmt.Println(sum)
}
```

It prints **10**. That is the same as adding 4 + 1 + 5 by hand.

### Sliding Window

A **sliding window** is a block of neighbouring elements (a **subarray** or **substring**) that moves through the array. When it moves one step, one element enters on the right and one leaves on the left. You update the answer with just those two instead of recomputing it.

A **fixed window** has a given size k, such as "the maximum sum of 3 neighbours". A **variable window** grows with a `right` pointer and shrinks with a `left` pointer by a rule, such as "the longest substring without repeating characters".

This example finds the maximum sum of 3 neighbours in `[2, 1, 5, 1, 3]`. The window sums are 8, 7 and 9.

![Array 2, 1, 5, 1, 3 with the best window 5, 1, 3 at indices 2 to 4. The window sums are 8, 7 and 9 and the max is 9](images/what-is-dsa-and-patterns/05-sliding-window-4c4fa923.png)

*The window of size 3 slides twice. The best window is 5, 1, 3 with sum 9.*

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int main() {
    vector<int> nums = {2, 1, 5, 1, 3};
    int k = 3;

    int sum = 0;
    for (int i = 0; i < k; i++) {
        sum += nums[i];
    }
    int maxSum = sum;

    for (int i = k; i < (int)nums.size(); i++) {
        sum += nums[i];
        sum -= nums[i - k];
        maxSum = max(maxSum, sum);
    }

    cout << maxSum << endl;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] nums = {2, 1, 5, 1, 3};
        int k = 3;

        int sum = 0;
        for (int i = 0; i < k; i++) {
            sum += nums[i];
        }
        int max = sum;

        for (int i = k; i < nums.length; i++) {
            sum += nums[i];
            sum -= nums[i - k];
            max = Math.max(max, sum);
        }

        System.out.println(max);
    }
}
```

**python**

```python
if __name__ == "__main__":
    nums = [2, 1, 5, 1, 3]
    k = 3

    window_sum = sum(nums[:k])
    max_sum = window_sum

    for i in range(k, len(nums)):
        window_sum += nums[i]
        window_sum -= nums[i - k]
        max_sum = max(max_sum, window_sum)

    print(max_sum)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] nums = { 2, 1, 5, 1, 3 };
        int k = 3;

        int sum = 0;
        for (int i = 0; i < k; i++)
        {
            sum += nums[i];
        }
        int max = sum;

        for (int i = k; i < nums.Length; i++)
        {
            sum += nums[i];
            sum -= nums[i - k];
            max = Math.Max(max, sum);
        }

        Console.WriteLine(max);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	nums := []int{2, 1, 5, 1, 3}
	k := 3

	sum := 0
	for i := 0; i < k; i++ {
		sum += nums[i]
	}
	maxSum := sum

	for i := k; i < len(nums); i++ {
		sum += nums[i]
		sum -= nums[i-k]
		if sum > maxSum {
			maxSum = sum
		}
	}

	fmt.Println(maxSum)
}
```

Each slide adds `nums[i]`. It also subtracts `nums[i − k]` because that element leaves the window. It prints **9**.

### Kadane's Algorithm

**Kadane's algorithm** finds the largest sum of any contiguous subarray in one O(n) pass. It does not need to check all O(n²) subarrays.

Keep a running sum `currentSum`. Add each element and record the best sum seen. If `currentSum` drops below 0, reset it to 0. A negative running sum can only make any later subarray smaller.

This example uses `[-2, 1, -3, 4, -1, 2, 1]`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
#include <climits>
using namespace std;

int main() {
    vector<int> nums = {-2, 1, -3, 4, -1, 2, 1};

    int currentSum = 0;
    int maxSum = INT_MIN;

    for (int num : nums) {
        currentSum += num;
        maxSum = max(maxSum, currentSum);

        if (currentSum < 0) {
            currentSum = 0;
        }
    }

    cout << maxSum << endl;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] nums = {-2, 1, -3, 4, -1, 2, 1};

        int currentSum = 0;
        int maxSum = Integer.MIN_VALUE;

        for (int num : nums) {
            currentSum += num;
            maxSum = Math.max(maxSum, currentSum);

            if (currentSum < 0) {
                currentSum = 0;
            }
        }

        System.out.println(maxSum);
    }
}
```

**python**

```python
if __name__ == "__main__":
    nums = [-2, 1, -3, 4, -1, 2, 1]

    current_sum = 0
    max_sum = float('-inf')

    for num in nums:
        current_sum += num
        max_sum = max(max_sum, current_sum)

        if current_sum < 0:
            current_sum = 0

    print(max_sum)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] nums = { -2, 1, -3, 4, -1, 2, 1 };

        int currentSum = 0;
        int maxSum = int.MinValue;

        foreach (int num in nums)
        {
            currentSum += num;
            maxSum = Math.Max(maxSum, currentSum);

            if (currentSum < 0)
            {
                currentSum = 0;
            }
        }

        Console.WriteLine(maxSum);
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

func main() {
	nums := []int{-2, 1, -3, 4, -1, 2, 1}

	currentSum := 0
	maxSum := math.MinInt64

	for _, num := range nums {
		currentSum += num
		if currentSum > maxSum {
			maxSum = currentSum
		}

		if currentSum < 0 {
			currentSum = 0
		}
	}

	fmt.Println(maxSum)
}
```

The best subarray is 4, −1, 2, 1. Its sum is 6, so it prints **6**. The best sum is recorded before the reset. So an array of only negative numbers still returns its largest element.

### Matrix

A **matrix** (or grid) is a 2D array of rows and columns. Each cell is found by its row index `r` and column index `c`.

From cell (r, c) the four neighbours are up (r − 1, c), down (r + 1, c), left (r, c − 1) and right (r, c + 1). Use BFS for shortest paths in a grid and DFS for connected areas, such as counting islands. Both appear in Part 7.

This example visits every cell of a 2 × 3 grid row by row.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<vector<int>> grid = {
        {1, 2, 3},
        {4, 5, 6}
    };

    for (int r = 0; r < (int)grid.size(); r++) {
        for (int c = 0; c < (int)grid[0].size(); c++) {
            cout << grid[r][c] << " ";
        }
    }
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[][] grid = {
            {1, 2, 3},
            {4, 5, 6}
        };

        for (int r = 0; r < grid.length; r++) {
            for (int c = 0; c < grid[0].length; c++) {
                System.out.print(grid[r][c] + " ");
            }
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    grid = [
        [1, 2, 3],
        [4, 5, 6]
    ]

    for r in range(len(grid)):
        for c in range(len(grid[0])):
            print(grid[r][c], end=" ")
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[][] grid =
        {
            new[] { 1, 2, 3 },
            new[] { 4, 5, 6 }
        };

        for (int r = 0; r < grid.Length; r++)
        {
            for (int c = 0; c < grid[0].Length; c++)
            {
                Console.Write(grid[r][c] + " ");
            }
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	grid := [][]int{
		{1, 2, 3},
		{4, 5, 6},
	}

	for r := 0; r < len(grid); r++ {
		for c := 0; c < len(grid[0]); c++ {
			fmt.Print(grid[r][c], " ")
		}
	}
}
```

It prints **1 2 3 4 5 6**.

### Linked List

A **linked list** is a chain of **nodes**. Each node holds a value and a pointer to the next node, called `next`. The first node is the **head** and the last one points to null.

There is no index access. To reach the 10th node you follow 9 pointers from the head. That is O(n). But once you hold the node just before a position, inserting or deleting there is O(1). You only change pointers and nothing shifts.

Many problems use several pointers at once. With them you can reverse a list, find the middle or detect a cycle with a slow and a fast pointer (Floyd's algorithm).

This example builds the list 1 → 2 → 3 and walks it.

**cpp**

```cpp
#include <iostream>
using namespace std;

struct ListNode {
    int val;
    ListNode* next;
    ListNode(int val) : val(val), next(nullptr) {}
};

int main() {
    ListNode* head = new ListNode(1);
    head->next = new ListNode(2);
    head->next->next = new ListNode(3);

    ListNode* curr = head;
    while (curr != nullptr) {
        cout << curr->val << " ";
        curr = curr->next;
    }
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ListNode head = new ListNode(1);
        head.next = new ListNode(2);
        head.next.next = new ListNode(3);

        ListNode curr = head;
        while (curr != null) {
            System.out.print(curr.val + " ");
            curr = curr.next;
        }
    }
}

class ListNode {
    int val;
    ListNode next;
    ListNode(int val) { this.val = val; }
}

```

**python**

```python
class ListNode:
    def __init__(self, val):
        self.val = val
        self.next = None

if __name__ == "__main__":
    head = ListNode(1)
    head.next = ListNode(2)
    head.next.next = ListNode(3)

    curr = head
    while curr is not None:
        print(curr.val, end=" ")
        curr = curr.next
```

**csharp**

```csharp
using System;

class ListNode
{
    public int Val;
    public ListNode Next;
    public ListNode(int val) { Val = val; }
}

class Program
{
    static void Main()
    {
        ListNode head = new ListNode(1);
        head.Next = new ListNode(2);
        head.Next.Next = new ListNode(3);

        ListNode curr = head;
        while (curr != null)
        {
            Console.Write(curr.Val + " ");
            curr = curr.Next;
        }
    }
}
```

**go**

```go
package main

import "fmt"

type ListNode struct {
	val  int
	next *ListNode
}

func main() {
	head := &ListNode{val: 1}
	head.next = &ListNode{val: 2}
	head.next.next = &ListNode{val: 3}

	curr := head
	for curr != nil {
		fmt.Print(curr.val, " ")
		curr = curr.next
	}
}
```

It prints **1 2 3**.

> **Note:** A linked list is like a treasure hunt. Each clue tells you where the next clue is. Adding a clue in the middle only needs the clue before it to point somewhere new.

## 6. Part 3 Linear Structures

Part 3 covers two structures that keep elements in a line and only allow adding and removing at the ends.

![Stack with 10, 20, 30 where pop gives 30; queue with 10, 20, 30 where dequeue gives 10](images/what-is-dsa-and-patterns/06-stack-queue-938dcb34.png)

*A stack removes the newest element. A queue removes the oldest.*

### Stacks

A **stack** follows **LIFO** (last in first out), like a pile of plates. Its operations are push (add on top), pop (remove the top) and peek (look at the top). Each takes O(1).

Use a stack when the most recent unfinished item must be handled first. Matching brackets and the undo button both work this way. Computers also run function calls on a stack. Each call pushes a frame and pops it when it returns.

**cpp**

```cpp
#include <iostream>
#include <stack>
using namespace std;

int main() {
    stack<int> st;

    st.push(10);
    st.push(20);
    st.push(30);

    cout << st.top() << endl;
    st.pop();
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Stack<Integer> stack = new Stack<>();

        stack.push(10);
        stack.push(20);
        stack.push(30);

        System.out.println(stack.pop());
    }
}
```

**python**

```python
if __name__ == "__main__":
    stack = []

    stack.append(10)
    stack.append(20)
    stack.append(30)

    print(stack.pop())
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Stack<int> stack = new Stack<int>();

        stack.Push(10);
        stack.Push(20);
        stack.Push(30);

        Console.WriteLine(stack.Pop());
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	stack := []int{}

	stack = append(stack, 10)
	stack = append(stack, 20)
	stack = append(stack, 30)

	top := stack[len(stack)-1]
	stack = stack[:len(stack)-1]
	fmt.Println(top)
}
```

10, 20 and 30 are pushed in order, so pop returns **30**.

### Queues

A **queue** follows **FIFO** (first in first out), like a line at a coffee shop. Elements join at the rear and leave from the front. Adding, removing and peeking at the front each take O(1).

Queues drive **BFS** (breadth first search). All nodes at distance d are processed before any node at distance d + 1. That is why BFS finds the shortest path in an unweighted graph.

**cpp**

```cpp
#include <iostream>
#include <queue>
using namespace std;

int main() {
    queue<int> q;

    q.push(10);
    q.push(20);
    q.push(30);

    cout << q.front() << endl;
    q.pop();
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Queue<Integer> queue = new LinkedList<>();

        queue.offer(10);
        queue.offer(20);
        queue.offer(30);

        System.out.println(queue.poll());
    }
}
```

**python**

```python
from collections import deque

if __name__ == "__main__":
    queue = deque()

    queue.append(10)
    queue.append(20)
    queue.append(30)

    print(queue.popleft())
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Queue<int> queue = new Queue<int>();

        queue.Enqueue(10);
        queue.Enqueue(20);
        queue.Enqueue(30);

        Console.WriteLine(queue.Dequeue());
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	queue := []int{}

	queue = append(queue, 10)
	queue = append(queue, 20)
	queue = append(queue, 30)

	front := queue[0]
	queue = queue[1:]
	fmt.Println(front)
}
```

10 joined first, so dequeue returns **10**.

> **Note:** A **deque** (double ended queue) allows adding and removing at both ends in O(1). It solves problems such as Sliding Window Maximum.

## 7. Part 4 Sorting and Searching

Part 4 covers putting data in order and then finding things in it fast.

### Sorting

**Sorting** arranges elements in order, usually ascending. Many problems become easy once the data is sorted because order reveals structure. Equal values sit together, and the smallest and largest are at the ends.

There are two classic sorts. **Merge sort** takes O(n log n) time and needs O(n) extra space. It is also **stable**, which means equal values keep their order. **Quick sort** takes O(n log n) on average and O(n²) in the worst case. It sorts in place.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int main() {
    vector<int> nums = {5, 2, 8, 1, 3};

    sort(nums.begin(), nums.end());

    for (int n : nums) {
        cout << n << " ";
    }
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        int[] nums = {5, 2, 8, 1, 3};

        Arrays.sort(nums);

        System.out.println(Arrays.toString(nums));
    }
}
```

**python**

```python
if __name__ == "__main__":
    nums = [5, 2, 8, 1, 3]

    nums.sort()

    print(nums)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] nums = { 5, 2, 8, 1, 3 };

        Array.Sort(nums);

        Console.WriteLine(string.Join(", ", nums));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

func main() {
	nums := []int{5, 2, 8, 1, 3}

	sort.Ints(nums)

	fmt.Println(nums)
}
```

It prints the sorted numbers 1, 2, 3, 5 and 8. Each language formats the list in its own way. The built in sorts in all five languages run in O(n log n).

Before using Two Pointers, Intervals or Greedy, always ask: "Would sorting first make this easier?" Very often it does.

### Binary Search

**Binary search** finds a value in a sorted range by checking the middle and throwing away the half that cannot hold the answer. Each step halves the range, so it takes **O(log n)**.

Keep `left` and `right` as the ends of the range and `mid = left + (right − left) / 2`. If `nums[mid]` is the target you are done. If it is smaller, the answer must be on the right side. Then set `left = mid + 1`. If it is bigger, set `right = mid − 1`.

Here we search for 7 in `[1, 3, 5, 7, 9]`. In the first step mid = 2 and 5 < 7, so `left = 3`. In the second step mid = 3 + (4 − 3) / 2 = 3. Since `nums[3] = 7`, the target is found.

![Array 1, 3, 5, 7, 9. Indices 0 to 2 are dropped in step 1. In step 2 mid lands on index 3, which holds 7](images/what-is-dsa-and-patterns/07-binary-search-6f42c495.png)

*It takes two steps. 5 is too small, and then mid lands on 7 at index 3.*

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> nums = {1, 3, 5, 7, 9};
    int target = 7;

    int left = 0, right = nums.size() - 1;

    while (left <= right) {
        int mid = left + (right - left) / 2;

        if (nums[mid] == target) {
            cout << mid << endl;
            break;
        } else if (nums[mid] < target) {
            left = mid + 1;
        } else {
            right = mid - 1;
        }
    }
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] nums = {1, 3, 5, 7, 9};
        int target = 7;

        int left = 0, right = nums.length - 1;

        while (left <= right) {
            int mid = left + (right - left) / 2;

            if (nums[mid] == target) {
                System.out.println(mid);
                break;
            } else if (nums[mid] < target) {
                left = mid + 1;
            } else {
                right = mid - 1;
            }
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    nums = [1, 3, 5, 7, 9]
    target = 7

    left, right = 0, len(nums) - 1

    while left <= right:
        mid = left + (right - left) // 2

        if nums[mid] == target:
            print(mid)
            break
        elif nums[mid] < target:
            left = mid + 1
        else:
            right = mid - 1
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] nums = { 1, 3, 5, 7, 9 };
        int target = 7;

        int left = 0, right = nums.Length - 1;

        while (left <= right)
        {
            int mid = left + (right - left) / 2;

            if (nums[mid] == target)
            {
                Console.WriteLine(mid);
                break;
            }
            else if (nums[mid] < target)
            {
                left = mid + 1;
            }
            else
            {
                right = mid - 1;
            }
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	nums := []int{1, 3, 5, 7, 9}
	target := 7

	left, right := 0, len(nums)-1

	for left <= right {
		mid := left + (right-left)/2

		if nums[mid] == target {
			fmt.Println(mid)
			break
		} else if nums[mid] < target {
			left = mid + 1
		} else {
			right = mid - 1
		}
	}
}
```

It prints **3**, the index of 7.

Binary search is more than finding a number. It works whenever a condition tells you "the answer is in the left half" or "in the right half". For example, it can find the first or last position of a value. It can also find the smallest value that satisfies a rule.

> 💡 Guessing a number from 1 to 1000? Ask "above or below 500?" and keep halving. At most 10 questions are needed because 2¹⁰ = 1024 ≥ 1000. That is binary search.

## 8. Part 5 Recursion

Part 5 covers solving a problem by breaking it into smaller versions of the same problem.

### Recursion and Backtracking

**Recursion** is when a function calls itself on a smaller input until it reaches a **base case**. The base case is an input small enough to answer directly.

**Backtracking** adds an undo step to recursion. You **choose** an option and **recurse** to explore everything after it. Then you **undo** the choice and try the next option. It is used to list all permutations, combinations or paths.

This example prints the numbers 1 to n. `printNumbers(3)` calls `printNumbers(2)`. That call goes on down to `printNumbers(0)`, which is the base case. Each call prints its own n after the smaller call returns.

**cpp**

```cpp
#include <iostream>
using namespace std;

void printNumbers(int n) {
    if (n == 0) {
        return;
    }

    printNumbers(n - 1);
    cout << n << endl;
}

int main() {
    printNumbers(3);
}
```

**java**

```java
public class Main {
    static void printNumbers(int n) {
        if (n == 0) {
            return;
        }

        printNumbers(n - 1);
        System.out.println(n);
    }

    public static void main(String[] args) {
        printNumbers(3);
    }
}
```

**python**

```python
def print_numbers(n):
    if n == 0:
        return

    print_numbers(n - 1)
    print(n)

if __name__ == "__main__":
    print_numbers(3)
```

**csharp**

```csharp
using System;

class Program
{
    static void PrintNumbers(int n)
    {
        if (n == 0)
        {
            return;
        }

        PrintNumbers(n - 1);
        Console.WriteLine(n);
    }

    static void Main()
    {
        PrintNumbers(3);
    }
}
```

**go**

```go
package main

import "fmt"

func printNumbers(n int) {
	if n == 0 {
		return
	}

	printNumbers(n - 1)
	fmt.Println(n)
}

func main() {
	printNumbers(3)
}
```

`printNumbers(3)` prints **1, 2 and 3** on separate lines.

> **Note:** Backtracking is like a GPS that tries a road and hits a dead end. It goes back to the last crossing and tries another road.

### Divide and Conquer

**Divide and conquer** splits a problem into smaller **independent** parts. It solves each part and then combines the answers. Its three steps are divide, conquer (solve each part with recursion) and combine.

Merge sort is the classic example. It splits the array in half and sorts each half. Then it merges the two sorted halves.

This example adds an array by splitting it. For `[2, 4, 1, 5]` it adds 2 + 4 = 6 on the left half and 1 + 5 = 6 on the right half. Then it combines 6 + 6 = 12.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int sum(vector<int>& arr, int left, int right) {
    if (left == right) {
        return arr[left];
    }

    int mid = (left + right) / 2;

    return sum(arr, left, mid) + sum(arr, mid + 1, right);
}

int main() {
    vector<int> arr = {2, 4, 1, 5};
    cout << sum(arr, 0, 3) << endl;
}
```

**java**

```java
public class Main {
    static int sum(int[] arr, int left, int right) {
        if (left == right) {
            return arr[left];
        }

        int mid = (left + right) / 2;

        return sum(arr, left, mid) + sum(arr, mid + 1, right);
    }

    public static void main(String[] args) {
        int[] arr = {2, 4, 1, 5};
        System.out.println(sum(arr, 0, 3));
    }
}
```

**python**

```python
def total_sum(arr, left, right):
    if left == right:
        return arr[left]

    mid = (left + right) // 2

    return total_sum(arr, left, mid) + total_sum(arr, mid + 1, right)

if __name__ == "__main__":
    arr = [2, 4, 1, 5]
    print(total_sum(arr, 0, 3))
```

**csharp**

```csharp
using System;

class Program
{
    static int Sum(int[] arr, int left, int right)
    {
        if (left == right)
        {
            return arr[left];
        }

        int mid = (left + right) / 2;

        return Sum(arr, left, mid) + Sum(arr, mid + 1, right);
    }

    static void Main()
    {
        int[] arr = { 2, 4, 1, 5 };
        Console.WriteLine(Sum(arr, 0, 3));
    }
}
```

**go**

```go
package main

import "fmt"

func sum(arr []int, left, right int) int {
	if left == right {
		return arr[left]
	}

	mid := (left + right) / 2

	return sum(arr, left, mid) + sum(arr, mid+1, right)
}

func main() {
	arr := []int{2, 4, 1, 5}
	fmt.Println(sum(arr, 0, 3))
}
```

`sum(arr, 0, 3)` returns **12**. In Python the function is called `total_sum`.

> 💡 **Independent** subproblems → divide and conquer. **Overlapping** subproblems that repeat → dynamic programming.

## 9. Part 6 Trees

Part 6 covers **hierarchical** structures, where data branches out from one top node like a family tree.

### Binary Tree

A **binary tree** is made of nodes. Each node has at most two children, a left child and a right child. The top node is the **root** and nodes with no children are **leaves**.

Most tree problems are solved by **traversal**, visiting every node in some order. **DFS** (depth first search) goes deep before wide, usually with recursion. **BFS** goes level by level with a queue.

DFS has three orders. **Inorder** visits left subtree → root → right subtree. **Preorder** visits root → left → right. **Postorder** visits left → right → root.

This example builds a root 5 with left child 2 and right child 8. Then it prints the tree inorder.

**cpp**

```cpp
#include <iostream>
using namespace std;

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;
    TreeNode(int val) : val(val), left(nullptr), right(nullptr) {}
};

void inorder(TreeNode* root) {
    if (root == nullptr) {
        return;
    }

    inorder(root->left);
    cout << root->val << " ";
    inorder(root->right);
}

int main() {
    TreeNode* root = new TreeNode(5);
    root->left = new TreeNode(2);
    root->right = new TreeNode(8);

    inorder(root);
    cout << endl;
}
```

**java**

```java
public class Main {
    static void inorder(TreeNode root) {
        if (root == null) {
            return;
        }

        inorder(root.left);
        System.out.print(root.val + " ");
        inorder(root.right);
    }

    public static void main(String[] args) {
        TreeNode root = new TreeNode(5);
        root.left = new TreeNode(2);
        root.right = new TreeNode(8);

        inorder(root);
        System.out.println();
    }
}

class TreeNode {
    int val;
    TreeNode left, right;

    TreeNode(int val) { this.val = val; }
}

```

**python**

```python
class TreeNode:
    def __init__(self, val):
        self.val = val
        self.left = None
        self.right = None

def inorder(root):
    if root is None:
        return

    inorder(root.left)
    print(root.val, end=" ")
    inorder(root.right)

if __name__ == "__main__":
    root = TreeNode(5)
    root.left = TreeNode(2)
    root.right = TreeNode(8)

    inorder(root)
    print()
```

**csharp**

```csharp
using System;

class TreeNode
{
    public int Val;
    public TreeNode Left, Right;

    public TreeNode(int val) { Val = val; }
}

class Program
{
    static void Inorder(TreeNode root)
    {
        if (root == null)
        {
            return;
        }

        Inorder(root.Left);
        Console.Write(root.Val + " ");
        Inorder(root.Right);
    }

    static void Main()
    {
        TreeNode root = new TreeNode(5);
        root.Left = new TreeNode(2);
        root.Right = new TreeNode(8);

        Inorder(root);
        Console.WriteLine();
    }
}
```

**go**

```go
package main

import "fmt"

type TreeNode struct {
	val   int
	left  *TreeNode
	right *TreeNode
}

func inorder(root *TreeNode) {
	if root == nil {
		return
	}

	inorder(root.left)
	fmt.Print(root.val, " ")
	inorder(root.right)
}

func main() {
	root := &TreeNode{val: 5}
	root.left = &TreeNode{val: 2}
	root.right = &TreeNode{val: 8}

	inorder(root)
	fmt.Println()
}
```

Inorder visits the left child first, then the root and then the right child. It prints **2 5 8**.

### BST and Ordered Set

A **binary search tree** (BST) is a binary tree with one rule at every node. Values in the left subtree are smaller and values in the right subtree are larger. To search or insert, compare with the node. Go left if the value is smaller and right if it is larger.

In a **balanced** BST the search, insert and delete operations take O(log n). An inorder traversal gives the values in sorted order.

![BST with root 5, left child 2 and right child 8. Inorder gives 2, 5, 8 and the smallest value is 2](images/what-is-dsa-and-patterns/08-bst-fec827df.png)

*Smaller values go left and larger go right. So inorder comes out sorted.*

Languages provide balanced BSTs as **ordered sets**. C++ has `std::set`, Java has `TreeSet` and `TreeMap` and C# has `SortedSet`. All of them are red black trees. Python and Go have no built in one. Their examples keep a sorted list with binary search (`bisect.insort`, `sort.SearchInts`). Each insert there costs O(n) because elements shift.

**cpp**

```cpp
#include <iostream>
#include <set>
using namespace std;

int main() {
    set<int> s;

    s.insert(5);
    s.insert(2);
    s.insert(8);

    cout << *s.begin() << endl;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        TreeSet<Integer> set = new TreeSet<>();

        set.add(5);
        set.add(2);
        set.add(8);

        System.out.println(set.first());
    }
}
```

**python**

```python
import bisect

if __name__ == "__main__":
    s = []

    bisect.insort(s, 5)
    bisect.insort(s, 2)
    bisect.insort(s, 8)

    print(s[0])
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        SortedSet<int> set = new SortedSet<int>();

        set.Add(5);
        set.Add(2);
        set.Add(8);

        Console.WriteLine(set.Min);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

func main() {
	s := []int{}

	for _, x := range []int{5, 2, 8} {
		i := sort.SearchInts(s, x)
		s = append(s, 0)
		copy(s[i+1:], s[i:])
		s[i] = x
	}

	fmt.Println(s[0])
}
```

After inserting 5, 2 and 8 the smallest value is **2**.

### Tries

A **trie** (prefix tree) stores strings one character per node. A path from the root spells a **prefix**, and a node marked as a word end completes a word. Words that start the same share the same path.

To insert a word, walk it character by character and create any missing node. Then mark the last node as a word end. To check a prefix, follow the same path. If the path breaks, the prefix is not there.

Both take O(L) time for a word of length L. The number of stored words does not matter.

This example inserts "cat" and "car". Then it checks the prefixes "ca" and "do". The C++, Java, C# and Go versions keep 26 child slots for the lowercase letters. Python uses a dictionary instead.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

struct TrieNode {
    TrieNode* children[26] = {};
    bool isWord = false;
};

TrieNode* root = new TrieNode();

void insert(const string& word) {
    TrieNode* node = root;

    for (char c : word) {
        int i = c - 'a';
        if (node->children[i] == nullptr) {
            node->children[i] = new TrieNode();
        }
        node = node->children[i];
    }

    node->isWord = true;
}

bool startsWith(const string& prefix) {
    TrieNode* node = root;

    for (char c : prefix) {
        int i = c - 'a';
        if (node->children[i] == nullptr) {
            return false;
        }
        node = node->children[i];
    }

    return true;
}

int main() {
    insert("cat");
    insert("car");

    cout << boolalpha << startsWith("ca") << " " << startsWith("do") << endl;
}
```

**java**

```java
public class Main {
    static TrieNode root = new TrieNode();

    static void insert(String word) {
        TrieNode node = root;

        for (char c : word.toCharArray()) {
            int i = c - 'a';
            if (node.children[i] == null) {
                node.children[i] = new TrieNode();
            }
            node = node.children[i];
        }

        node.isWord = true;
    }

    static boolean startsWith(String prefix) {
        TrieNode node = root;

        for (char c : prefix.toCharArray()) {
            int i = c - 'a';
            if (node.children[i] == null) {
                return false;
            }
            node = node.children[i];
        }

        return true;
    }

    public static void main(String[] args) {
        insert("cat");
        insert("car");

        System.out.println(startsWith("ca") + " " + startsWith("do"));
    }
}

class TrieNode {
    TrieNode[] children = new TrieNode[26];
    boolean isWord;
}

```

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.is_word = False

root = TrieNode()

def insert(word):
    node = root

    for c in word:
        if c not in node.children:
            node.children[c] = TrieNode()
        node = node.children[c]

    node.is_word = True

def starts_with(prefix):
    node = root

    for c in prefix:
        if c not in node.children:
            return False
        node = node.children[c]

    return True

if __name__ == "__main__":
    insert("cat")
    insert("car")

    print(starts_with("ca"), starts_with("do"))
```

**csharp**

```csharp
using System;

class TrieNode
{
    public TrieNode[] Children = new TrieNode[26];
    public bool IsWord;
}

class Program
{
    static TrieNode root = new TrieNode();

    static void Insert(string word)
    {
        TrieNode node = root;

        foreach (char c in word)
        {
            int i = c - 'a';
            if (node.Children[i] == null)
            {
                node.Children[i] = new TrieNode();
            }
            node = node.Children[i];
        }

        node.IsWord = true;
    }

    static bool StartsWith(string prefix)
    {
        TrieNode node = root;

        foreach (char c in prefix)
        {
            int i = c - 'a';
            if (node.Children[i] == null)
            {
                return false;
            }
            node = node.Children[i];
        }

        return true;
    }

    static void Main()
    {
        Insert("cat");
        Insert("car");

        Console.WriteLine(StartsWith("ca") + " " + StartsWith("do"));
    }
}
```

**go**

```go
package main

import "fmt"

type TrieNode struct {
	children [26]*TrieNode
	isWord   bool
}

var root = &TrieNode{}

func insert(word string) {
	node := root

	for _, c := range word {
		i := c - 'a'
		if node.children[i] == nil {
			node.children[i] = &TrieNode{}
		}
		node = node.children[i]
	}

	node.isWord = true
}

func startsWith(prefix string) bool {
	node := root

	for _, c := range prefix {
		i := c - 'a'
		if node.children[i] == nil {
			return false
		}
		node = node.children[i]
	}

	return true
}

func main() {
	insert("cat")
	insert("car")

	fmt.Println(startsWith("ca"), startsWith("do"))
}
```

"cat" and "car" share the path c → a, so "ca" is found and "do" is not. It prints **true false**. Python and C# print the same values with capital letters, as True False.

### Heaps

A **heap** is a tree that always keeps the smallest element (**min heap**) or the largest (**max heap**) at the root. Peeking at the root takes O(1), and inserting or removing takes O(log n).

A common use is **top K** problems. Keep a heap of size K and remove the worst element whenever the size goes above K. That costs O(n log K) instead of O(n log n) for a full sort.

Java's `PriorityQueue`, Python's `heapq` and C#'s `PriorityQueue` are min heaps. C++ `priority_queue` is a max heap by default, so the example passes `greater<int>` to make it a min heap. Go builds one with `container/heap`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <queue>
#include <functional>
using namespace std;

int main() {
    priority_queue<int, vector<int>, greater<int>> heap;

    heap.push(5);
    heap.push(2);
    heap.push(8);

    cout << heap.top() << endl;
    heap.pop();
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        PriorityQueue<Integer> heap = new PriorityQueue<>();

        heap.offer(5);
        heap.offer(2);
        heap.offer(8);

        System.out.println(heap.poll());
    }
}
```

**python**

```python
import heapq

if __name__ == "__main__":
    heap = []

    heapq.heappush(heap, 5)
    heapq.heappush(heap, 2)
    heapq.heappush(heap, 8)

    print(heapq.heappop(heap))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        PriorityQueue<int, int> heap = new PriorityQueue<int, int>();

        heap.Enqueue(5, 5);
        heap.Enqueue(2, 2);
        heap.Enqueue(8, 8);

        Console.WriteLine(heap.Dequeue());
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

func (h IntHeap) Len() int            { return len(h) }
func (h IntHeap) Less(i, j int) bool  { return h[i] < h[j] }
func (h IntHeap) Swap(i, j int)       { h[i], h[j] = h[j], h[i] }
func (h *IntHeap) Push(x interface{}) { *h = append(*h, x.(int)) }
func (h *IntHeap) Pop() interface{} {
	old := *h
	x := old[len(old)-1]
	*h = old[:len(old)-1]
	return x
}

func main() {
	h := &IntHeap{}

	heap.Push(h, 5)
	heap.Push(h, 2)
	heap.Push(h, 8)

	fmt.Println(heap.Pop(h))
}
```

After pushing 5, 2 and 8 the root is the smallest, so it prints **2**.

> 💡 A heap answers one question fast: **what is the smallest (or largest) element right now?**

## 10. Part 7 Advanced

Part 7 covers the patterns that solve harder problems. They build on everything before.

### Intervals

An **interval** is a range with a start and an end, such as a meeting from 2 to 6. Problems ask you to merge overlaps, find conflicts or find gaps.

First **sort by start**. Two intervals [a, b] and [c, d] overlap when a ≤ d and c ≤ b. After sorting, compare each interval with the last merged one. If they overlap, stretch the merged end to the larger end. If not, start a new merged interval.

This example merges `[[1, 3], [2, 6], [8, 10]]`. [1, 3] and [2, 6] overlap because 2 ≤ 3, so they become [1, 6]. [8, 10] starts after 6, so it stays separate.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int main() {
    vector<vector<int>> intervals = {{1, 3}, {2, 6}, {8, 10}};

    sort(intervals.begin(), intervals.end(), [](const vector<int>& a, const vector<int>& b) {
        return a[0] < b[0];
    });

    vector<vector<int>> merged;
    for (auto& cur : intervals) {
        if (merged.empty() || merged.back()[1] < cur[0]) {
            merged.push_back(cur);
        } else {
            merged.back()[1] = max(merged.back()[1], cur[1]);
        }
    }

    for (auto& m : merged) {
        cout << m[0] << " " << m[1] << endl;
    }
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        int[][] intervals = {{1, 3}, {2, 6}, {8, 10}};

        Arrays.sort(intervals, (a, b) -> Integer.compare(a[0], b[0]));

        List<int[]> merged = new ArrayList<>();
        for (int[] cur : intervals) {
            if (merged.isEmpty() || merged.get(merged.size() - 1)[1] < cur[0]) {
                merged.add(cur);
            } else {
                int[] last = merged.get(merged.size() - 1);
                last[1] = Math.max(last[1], cur[1]);
            }
        }

        for (int[] m : merged) {
            System.out.println(m[0] + " " + m[1]);
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    intervals = [[1, 3], [2, 6], [8, 10]]

    intervals.sort(key=lambda x: x[0])

    merged = []
    for cur in intervals:
        if not merged or merged[-1][1] < cur[0]:
            merged.append(cur)
        else:
            merged[-1][1] = max(merged[-1][1], cur[1])

    for m in merged:
        print(m[0], m[1])
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int[][] intervals = { new[] { 1, 3 }, new[] { 2, 6 }, new[] { 8, 10 } };

        Array.Sort(intervals, (a, b) => a[0].CompareTo(b[0]));

        List<int[]> merged = new List<int[]>();
        foreach (int[] cur in intervals)
        {
            if (merged.Count == 0 || merged[merged.Count - 1][1] < cur[0])
            {
                merged.Add(cur);
            }
            else
            {
                int[] last = merged[merged.Count - 1];
                last[1] = Math.Max(last[1], cur[1]);
            }
        }

        foreach (int[] m in merged)
        {
            Console.WriteLine(m[0] + " " + m[1]);
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

func main() {
	intervals := [][]int{{1, 3}, {2, 6}, {8, 10}}

	sort.Slice(intervals, func(a, b int) bool {
		return intervals[a][0] < intervals[b][0]
	})

	merged := [][]int{}
	for _, cur := range intervals {
		n := len(merged)
		if n == 0 || merged[n-1][1] < cur[0] {
			merged = append(merged, cur)
		} else if cur[1] > merged[n-1][1] {
			merged[n-1][1] = cur[1]
		}
	}

	for _, m := range merged {
		fmt.Println(m[0], m[1])
	}
}
```

It prints **1 6** and **8 10**.

### Data Structure Design

These problems ask you to build a structure where several operations are fast at the same time. For example, push, pop and get minimum must all run in O(1). One basic structure cannot do it alone, so you combine two.

Start by listing the operations and their target time. Then combine structures whose strengths fit. A hash map and a doubly linked list make an **LRU cache**. Two stacks make a queue with O(1) amortised operations (O(1) on average over many calls). Two stacks also make a **min stack**.

This min stack keeps a second stack called `minStack`. Its top is always the current minimum. A value is pushed there only if it is ≤ the current minimum. It is popped from there when it leaves the main stack.

**cpp**

```cpp
#include <iostream>
#include <stack>
using namespace std;

class MinStack {
public:
    stack<int> st;
    stack<int> minStack;

    void push(int x) {
        st.push(x);
        if (minStack.empty() || x <= minStack.top()) {
            minStack.push(x);
        }
    }

    void pop() {
        int x = st.top();
        st.pop();
        if (x == minStack.top()) {
            minStack.pop();
        }
    }

    int getMin() {
        return minStack.top();
    }
};

int main() {
    MinStack s;

    s.push(5);
    s.push(3);
    s.push(7);

    cout << s.getMin() << " ";
    s.pop();
    cout << s.getMin() << " ";
    s.pop();
    cout << s.getMin() << endl;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        MinStack s = new MinStack();

        s.push(5);
        s.push(3);
        s.push(7);

        System.out.print(s.getMin() + " ");
        s.pop();
        System.out.print(s.getMin() + " ");
        s.pop();
        System.out.println(s.getMin());
    }
}

class MinStack {
    Stack<Integer> stack = new Stack<>();
    Stack<Integer> minStack = new Stack<>();

    void push(int x) {
        stack.push(x);
        if (minStack.isEmpty() || x <= minStack.peek()) {
            minStack.push(x);
        }
    }

    void pop() {
        int x = stack.pop();
        if (x == minStack.peek()) {
            minStack.pop();
        }
    }

    int getMin() {
        return minStack.peek();
    }
}

```

**python**

```python
class MinStack:
    def __init__(self):
        self.stack = []
        self.min_stack = []

    def push(self, x):
        self.stack.append(x)
        if not self.min_stack or x <= self.min_stack[-1]:
            self.min_stack.append(x)

    def pop(self):
        x = self.stack.pop()
        if x == self.min_stack[-1]:
            self.min_stack.pop()

    def get_min(self):
        return self.min_stack[-1]

if __name__ == "__main__":
    s = MinStack()

    s.push(5)
    s.push(3)
    s.push(7)

    print(s.get_min(), end=" ")
    s.pop()
    print(s.get_min(), end=" ")
    s.pop()
    print(s.get_min())
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class MinStack
{
    Stack<int> stack = new Stack<int>();
    Stack<int> minStack = new Stack<int>();

    public void Push(int x)
    {
        stack.Push(x);
        if (minStack.Count == 0 || x <= minStack.Peek())
        {
            minStack.Push(x);
        }
    }

    public void Pop()
    {
        int x = stack.Pop();
        if (x == minStack.Peek())
        {
            minStack.Pop();
        }
    }

    public int GetMin()
    {
        return minStack.Peek();
    }
}

class Program
{
    static void Main()
    {
        MinStack s = new MinStack();

        s.Push(5);
        s.Push(3);
        s.Push(7);

        Console.Write(s.GetMin() + " ");
        s.Pop();
        Console.Write(s.GetMin() + " ");
        s.Pop();
        Console.WriteLine(s.GetMin());
    }
}
```

**go**

```go
package main

import "fmt"

type MinStack struct {
	stack    []int
	minStack []int
}

func (s *MinStack) push(x int) {
	s.stack = append(s.stack, x)
	if len(s.minStack) == 0 || x <= s.minStack[len(s.minStack)-1] {
		s.minStack = append(s.minStack, x)
	}
}

func (s *MinStack) pop() {
	x := s.stack[len(s.stack)-1]
	s.stack = s.stack[:len(s.stack)-1]
	if x == s.minStack[len(s.minStack)-1] {
		s.minStack = s.minStack[:len(s.minStack)-1]
	}
}

func (s *MinStack) getMin() int {
	return s.minStack[len(s.minStack)-1]
}

func main() {
	s := &MinStack{}

	s.push(5)
	s.push(3)
	s.push(7)

	fmt.Print(s.getMin(), " ")
	s.pop()
	fmt.Print(s.getMin(), " ")
	s.pop()
	fmt.Println(s.getMin())
}
```

After pushing 5, 3 and 7 the minimum is 3. Popping 7 leaves it at 3. Popping 3 brings the minimum back to 5. So the three `getMin` calls print **3 3 5**.

### Greedy

A **greedy** algorithm takes the best looking option at every step and never goes back to change an earlier choice.

Greedy is correct only when local best choices always lead to the global best. You need to check this (or prove it) before you trust it.

This example pays 37 with coins 25, 10, 5 and 1 using as few coins as possible. Each time it takes the largest coin that fits.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> coins = {25, 10, 5, 1};
    int amount = 37;

    int count = 0;

    for (int coin : coins) {
        count += amount / coin;
        amount %= coin;
    }

    cout << count << endl;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] coins = {25, 10, 5, 1};
        int amount = 37;

        int count = 0;

        for (int coin : coins) {
            count += amount / coin;
            amount %= coin;
        }

        System.out.println(count);
    }
}
```

**python**

```python
if __name__ == "__main__":
    coins = [25, 10, 5, 1]
    amount = 37

    count = 0

    for coin in coins:
        count += amount // coin
        amount %= coin

    print(count)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] coins = { 25, 10, 5, 1 };
        int amount = 37;

        int count = 0;

        foreach (int coin in coins)
        {
            count += amount / coin;
            amount %= coin;
        }

        Console.WriteLine(count);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	coins := []int{25, 10, 5, 1}
	amount := 37

	count := 0

	for _, coin := range coins {
		count += amount / coin
		amount %= coin
	}

	fmt.Println(count)
}
```

37 = 25 + 10 + 1 + 1, so it prints **4**.

> **Note:** Greedy fails for some coin sets. Take coins 1, 3 and 4 with amount 6. Greedy takes 4 + 1 + 1, which is 3 coins. But 3 + 3 needs only 2 coins. When greedy keeps failing, the problem usually needs dynamic programming.

### Graphs

A **graph** is a set of **nodes** (vertices) joined by **edges** (connections). Unlike a tree it has no root. It can also contain **cycles**, which are paths that come back to where they started. Social networks, city maps and flight routes are graphs.

Store it as an **adjacency list**, which keeps the list of neighbours for each node. Then traverse with DFS (connectivity, cycles, components) or BFS (shortest path when every edge counts as one step). Always keep a **visited** array so a cycle cannot loop forever.

This example runs DFS from node 0 on a graph of 4 nodes. Node 0 is joined to 1 and 2, and node 3 has no edges.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

void dfs(int node, vector<bool>& visited, vector<vector<int>>& graph) {
    visited[node] = true;

    for (int nei : graph[node]) {
        if (!visited[nei]) {
            dfs(nei, visited, graph);
        }
    }
}

int main() {
    vector<vector<int>> graph = {{1, 2}, {0}, {0}, {}};
    vector<bool> visited(4, false);

    dfs(0, visited, graph);

    cout << boolalpha;
    for (bool v : visited) {
        cout << v << " ";
    }
    cout << endl;
}
```

**java**

```java
import java.util.*;

public class Main {
    static void dfs(int node, boolean[] visited, List<List<Integer>> graph) {
        visited[node] = true;

        for (int nei : graph.get(node)) {
            if (!visited[nei]) {
                dfs(nei, visited, graph);
            }
        }
    }

    public static void main(String[] args) {
        List<List<Integer>> graph = List.of(List.of(1, 2), List.of(0), List.of(0), List.of());
        boolean[] visited = new boolean[4];

        dfs(0, visited, graph);

        System.out.println(Arrays.toString(visited));
    }
}
```

**python**

```python
def dfs(node, visited, graph):
    visited[node] = True

    for nei in graph[node]:
        if not visited[nei]:
            dfs(nei, visited, graph)

if __name__ == "__main__":
    graph = [[1, 2], [0], [0], []]
    visited = [False] * 4

    dfs(0, visited, graph)

    print(visited)
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Dfs(int node, bool[] visited, List<List<int>> graph)
    {
        visited[node] = true;

        foreach (int nei in graph[node])
        {
            if (!visited[nei])
            {
                Dfs(nei, visited, graph);
            }
        }
    }

    static void Main()
    {
        List<List<int>> graph = new List<List<int>>
        {
            new List<int> { 1, 2 },
            new List<int> { 0 },
            new List<int> { 0 },
            new List<int>()
        };
        bool[] visited = new bool[4];

        Dfs(0, visited, graph);

        Console.WriteLine(string.Join(" ", visited));
    }
}
```

**go**

```go
package main

import "fmt"

func dfs(node int, visited []bool, graph [][]int) {
	visited[node] = true

	for _, nei := range graph[node] {
		if !visited[nei] {
			dfs(nei, visited, graph)
		}
	}
}

func main() {
	graph := [][]int{{1, 2}, {0}, {0}, {}}
	visited := make([]bool, 4)

	dfs(0, visited, graph)

	fmt.Println(visited)
}
```

Nodes 0, 1 and 2 are reached but node 3 is not. So `visited` ends as `[true, true, true, false]` and the program prints it. Python and C# show the values as True and False.

### Dynamic Programming

**Dynamic programming** (DP) is for problems where the same smaller subproblems appear again and again. Solve each subproblem once, store its answer and reuse it. This often turns exponential time into polynomial time.

There are two styles. **Top down** (memoization) uses recursion and caches each result. **Bottom up** (tabulation) fills a table starting from the base cases. Both give the same answer. Bottom up avoids the recursion overhead.

This example computes Fibonacci numbers bottom up. Here `fib(n) = fib(n − 1) + fib(n − 2)` with `fib(0) = 0` and `fib(1) = 1`. The table fills as 0, 1, 1, 2, 3, 5, 8.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int fib(int n) {
    if (n <= 1) {
        return n;
    }

    vector<int> dp(n + 1);
    dp[0] = 0;
    dp[1] = 1;

    for (int i = 2; i <= n; i++) {
        dp[i] = dp[i - 1] + dp[i - 2];
    }

    return dp[n];
}

int main() {
    cout << fib(6) << endl;
}
```

**java**

```java
public class Main {
    static int fib(int n) {
        if (n <= 1) {
            return n;
        }

        int[] dp = new int[n + 1];
        dp[0] = 0;
        dp[1] = 1;

        for (int i = 2; i <= n; i++) {
            dp[i] = dp[i - 1] + dp[i - 2];
        }

        return dp[n];
    }

    public static void main(String[] args) {
        System.out.println(fib(6));
    }
}
```

**python**

```python
def fib(n):
    if n <= 1:
        return n

    dp = [0] * (n + 1)
    dp[0] = 0
    dp[1] = 1

    for i in range(2, n + 1):
        dp[i] = dp[i - 1] + dp[i - 2]

    return dp[n]

if __name__ == "__main__":
    print(fib(6))
```

**csharp**

```csharp
using System;

class Program
{
    static int Fib(int n)
    {
        if (n <= 1)
        {
            return n;
        }

        int[] dp = new int[n + 1];
        dp[0] = 0;
        dp[1] = 1;

        for (int i = 2; i <= n; i++)
        {
            dp[i] = dp[i - 1] + dp[i - 2];
        }

        return dp[n];
    }

    static void Main()
    {
        Console.WriteLine(Fib(6));
    }
}
```

**go**

```go
package main

import "fmt"

func fib(n int) int {
	if n <= 1 {
		return n
	}

	dp := make([]int, n+1)
	dp[0] = 0
	dp[1] = 1

	for i := 2; i <= n; i++ {
		dp[i] = dp[i-1] + dp[i-2]
	}

	return dp[n]
}

func main() {
	fmt.Println(fib(6))
}
```

`fib(6)` returns **8** in O(n) time, while plain recursion would take about O(2ⁿ).

> 💡 DP is like filling a spreadsheet. You start with the known cells and compute each new cell from earlier ones. The final cell is the answer.

### Maths and Geometry

Many problems hide a simple maths fact that replaces a slow algorithm with a formula. Common areas are prime numbers, GCD and LCM, modular arithmetic and geometric orientation.

A few tools come up again and again. The **Sieve of Eratosthenes** finds all primes up to n in O(n log log n). The **Euclidean algorithm** finds the GCD (greatest common divisor) in O(log(min(a, b))). **Modular arithmetic** keeps huge numbers small with rules such as (a + b) % m = ((a % m) + (b % m)) % m.

This example finds the GCD of 48 and 18 with the rule gcd(a, b) = gcd(b, a % b).

**cpp**

```cpp
#include <iostream>
using namespace std;

int gcd(int a, int b) {
    while (b != 0) {
        int temp = b;
        b = a % b;
        a = temp;
    }
    return a;
}

int main() {
    cout << gcd(48, 18) << endl;
}
```

**java**

```java
public class Main {
    static int gcd(int a, int b) {
        while (b != 0) {
            int temp = b;
            b = a % b;
            a = temp;
        }
        return a;
    }

    public static void main(String[] args) {
        System.out.println(gcd(48, 18));
    }
}
```

**python**

```python
def gcd(a, b):
    while b != 0:
        a, b = b, a % b
    return a

if __name__ == "__main__":
    print(gcd(48, 18))
```

**csharp**

```csharp
using System;

class Program
{
    static int Gcd(int a, int b)
    {
        while (b != 0)
        {
            int temp = b;
            b = a % b;
            a = temp;
        }
        return a;
    }

    static void Main()
    {
        Console.WriteLine(Gcd(48, 18));
    }
}
```

**go**

```go
package main

import "fmt"

func gcd(a, b int) int {
	for b != 0 {
		a, b = b, a%b
	}
	return a
}

func main() {
	fmt.Println(gcd(48, 18))
}
```

The pairs go (48, 18) → (18, 12) → (12, 6) → (6, 0), so it prints **6**.

### Advanced Graph Topics

Three specialist tools solve problems the basic patterns cannot.

- **Union Find** (disjoint set) tracks which nodes are in the same group. With path compression and union by rank each operation is almost O(1).
- **Topological sort** orders the nodes of a directed graph with no cycles (a **DAG**) so that every node comes after the nodes it depends on. For example, courses come after their prerequisites.
- **Dijkstra's algorithm** finds the shortest paths in a graph with non negative edge weights. It uses a min heap and runs in O((V + E) log V) for V nodes and E edges.

This example is the `find` step of Union Find with **path compression**. Each node stores a parent, and the root of a group is its own parent. `find` walks up to the root and then points every node on the way straight at it.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int find(int x, vector<int>& parent) {
    if (parent[x] != x) {
        parent[x] = find(parent[x], parent);
    }
    return parent[x];
}

int main() {
    vector<int> parent = {0, 0, 1, 2};

    cout << find(3, parent) << endl;

    for (int p : parent) {
        cout << p << " ";
    }
    cout << endl;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int find(int x, int[] parent) {
        if (parent[x] != x) {
            parent[x] = find(parent[x], parent);
        }
        return parent[x];
    }

    public static void main(String[] args) {
        int[] parent = {0, 0, 1, 2};

        System.out.println(find(3, parent));
        System.out.println(Arrays.toString(parent));
    }
}
```

**python**

```python
def find(x, parent):
    if parent[x] != x:
        parent[x] = find(parent[x], parent)
    return parent[x]

if __name__ == "__main__":
    parent = [0, 0, 1, 2]

    print(find(3, parent))
    print(parent)
```

**csharp**

```csharp
using System;

class Program
{
    static int Find(int x, int[] parent)
    {
        if (parent[x] != x)
        {
            parent[x] = Find(parent[x], parent);
        }
        return parent[x];
    }

    static void Main()
    {
        int[] parent = { 0, 0, 1, 2 };

        Console.WriteLine(Find(3, parent));
        Console.WriteLine(string.Join(" ", parent));
    }
}
```

**go**

```go
package main

import "fmt"

func find(x int, parent []int) int {
	if parent[x] != x {
		parent[x] = find(parent[x], parent)
	}
	return parent[x]
}

func main() {
	parent := []int{0, 0, 1, 2}

	fmt.Println(find(3, parent))
	fmt.Println(parent)
}
```

With `parent = [0, 0, 1, 2]`, `find(3)` walks 3 → 2 → 1 → 0 and returns **0**. After path compression `parent` becomes [0, 0, 0, 0], so the next find is one step. The program prints 0 and then the new `parent` array.

## 11. Step by Step Example

Let us run the Two Pointers code on the problem from section 1: `nums = [1, 2, 3, 4, 6]` and `target = 6`. `left` starts at index 0 and `right` at index 4.

### Sum Too Big

`nums[0] + nums[4]` = 1 + 6 = 7, which is bigger than 6. Even the smallest number plus 6 is too big, so 6 can never be in the answer. Move `right` to 3.

![left at index 0 holding 1 and right at index 4 holding 6. The sum 7 is more than 6 so right moves to 3](images/what-is-dsa-and-patterns/09-two-pointers-step-1-4cc85cf5.png)

*Step 1: 1 + 6 = 7 is too big, so right moves left.*

### Sum Too Small

`nums[0] + nums[3]` = 1 + 4 = 5, which is smaller than 6. Even the largest remaining number plus 1 is too small, so 1 can never be in the answer. Move `left` to 1.

![left at index 0 holding 1 and right at index 3 holding 4. Index 4 is dropped. The sum 5 is less than 6 so left moves to 1](images/what-is-dsa-and-patterns/10-two-pointers-step-2-69f07f4a.png)

*Step 2: 1 + 4 = 5 is too small, so left moves right.*

### Match Found

`nums[1] + nums[3]` = 2 + 4 = 6. This equals the target. The answer is indices **1 and 3**.

![left at index 1 holding 2 and right at index 3 holding 4. Indices 0 and 4 are dropped. The sum 6 equals the target](images/what-is-dsa-and-patterns/11-two-pointers-step-3-192369b5.png)

*Step 3: 2 + 4 = 6. The pair is found at indices 1 and 3.*

| Step | left | right | Sum | Action |
|---|---|---|---|---|
| 1 | 0 | 4 | 1 + 6 = 7 | 7 > 6, right moves to 3 |
| 2 | 0 | 3 | 1 + 4 = 5 | 5 < 6, left moves to 1 |
| 3 | 1 | 3 | 2 + 4 = 6 | equal, answer 1 and 3 |

Two pointers needed 3 checks where the naive way needed 6. Each check drops one number for good. So on n numbers it needs at most n − 1 checks. That is **O(n)** instead of O(n²).

## 12. Company Wise DSA Levels

Companies test DSA at different depths. The table below is a rough guide to what each tier usually expects. Real interviews vary by team and role.

| Company | Level | Topics |
|---|---|---|
| FAANG | Expert | All 27 patterns, hard DP, graph algorithms, bit tricks |
| Microsoft | Advanced | Trees, graphs, DP, sliding window, binary search, design problems |
| Flipkart, Zomato | Advanced | Arrays, strings, hash map, trees, basic DP, sorting, greedy |
| Swiggy, Razorpay | Mid | Arrays, hash map, two pointers, linked list, stacks, basic trees |
| Mid level startups | Beginner | Arrays, strings, hash map, sorting, basic recursion, output questions |

Use it to set your target. Then learn the parts in order. Every tier starts with the same foundation: arrays, strings and hash maps.

> **Note:** System design is a separate interview round, not part of DSA. Senior roles at large companies usually have both.

## 13. Time and Space Complexity

Here is the cost of the main operation of each pattern from the tour. In the table n is the number of elements and L is a word length. V and E are the nodes and edges of a graph.

| Pattern | Time | Space | Why |
|---|---|---|---|
| Array scan | O(n) | O(1) | Each element is visited once |
| Hash table lookup | O(1) average | O(n) | The hash gives the position directly |
| Two pointers | O(n) | O(1) | Each step drops one element |
| Prefix sum | O(n) build, O(1) query | O(n) | One subtraction per range |
| Sliding window, Kadane | O(n) | O(1) | One update per element |
| Stack, queue | O(1) per operation | O(n) | Work only at the ends |
| Sorting | O(n log n) | O(n) merge sort | Divide in halves, merge each level |
| Binary search | O(log n) | O(1) | The range halves each step |
| Balanced BST, heap | O(log n) per operation | O(n) | Height of the tree is log n |
| Trie | O(L) per word | O(total characters) | One node per character |
| Graph DFS or BFS | O(V + E) | O(V) | Each node and edge once |
| DP Fibonacci | O(n) | O(n) | Each subproblem solved once |

A useful rule for interviews: about 10⁸ simple steps run in roughly one second. So with n = 100,000 an O(n²) idea (10¹⁰ steps) is too slow, while O(n log n) or O(n) is fine.

In the worst case a hash table can fall to O(n) per operation. This happens when many keys land in the same position. In practice it is rare, so we use the O(1) average.

## 14. Common Mistakes

These are the mistakes beginners make most often when learning DSA.

- **Memorising solutions.** A new problem looks different and the memorised code does not fit. Fix: learn the fact behind each pattern and why it works.
- **Jumping between random topics.** Later patterns use earlier ones, so gaps pile up. Fix: follow the 7 parts in order.
- **Using a pattern without its condition.** Two pointers and binary search need sorted data. The shrinking sliding window needs non negative numbers. Greedy needs a proof. Fix: check the condition before you code.
- **Ignoring the constraints.** An O(n²) loop fails when n is 100,000. Fix: read the input size first and pick a pattern whose time fits.
- **Skipping the dry run.** Off by one errors and wrong pointer moves hide until you trace by hand. Fix: trace a small example and the edge cases (empty input, one element, all equal).
- **Forgetting the stop conditions.** Recursion without a base case or a graph walk without a visited array never ends. Fix: write the base case and the visited check first.

## 15. When To Use It

Read the problem for these signals. Each one points to a pattern.

- **Sorted array** with a pair or a target → two pointers or binary search.
- **Contiguous subarray or substring** with longest, shortest or maximum → sliding window, prefix sum or Kadane.
- **Seen before, count, duplicate** → hash table.
- **Most recent unmatched item**, such as brackets → stack. **Level by level** or fewest steps → queue and BFS.
- **Top K, smallest or largest so far** → heap.
- **All combinations or permutations** → backtracking. **Count ways or best value with repeated subproblems** → dynamic programming.
- **Connections, networks or grids of cells** → graphs with DFS or BFS.

![Decision chart with four yes or no questions. Sorted with a pair leads to two pointers or binary search. Contiguous leads to sliding window or prefix sum. Fast lookups lead to a hash table. All choices or repeated subproblems lead to backtracking or DP. Anything else means checking trees, graphs, heaps and greedy](images/what-is-dsa-and-patterns/12-when-to-use-cee4ce14.png)

*Ask a few questions in order to find the pattern.*

### Classic Problems

- Two Sum, LeetCode 1 (hash table)
- Two Sum II, LeetCode 167 (two pointers, the example above)
- Maximum Subarray, LeetCode 53 (Kadane's algorithm)
- Merge Intervals, LeetCode 56 (intervals)
- Number of Islands, LeetCode 200 (matrix and graph DFS)

## 16. Key Takeaways

- A data structure stores data. An algorithm is the steps that solve a problem with it. DSA is the skill of choosing both well.
- A pattern is a reusable approach for a family of problems. Ask "which pattern is this?" before writing code.
- Each pattern uses a fact about the input to skip work that the naive way repeats. Two pointers, for example, uses sorted order.
- This course groups DSA into 27 patterns in 7 parts, from arrays to advanced graphs. Learn them in order.
- Clues in the question point to the pattern. Sorted data, a contiguous part, top K and connections are the common ones.
- Check the time limit. About 10⁸ steps run per second, so pick a pattern whose complexity fits the input size.
- Solve about 5 problems per pattern and dry run each one by hand.
