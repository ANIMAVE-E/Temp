# Introduction to Two Pointers

> Understand how using two pointers can reduce time complexity and simplify array and string problems

Source: https://algorithmxlr8.io/dsa-topic/two-pointers-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/two-pointers-introduction-8dfbea1870ef2ba64939.mp4)

[![Video lesson](images/two-pointers-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/two-pointers-introduction-8dfbea1870ef2ba64939.mp4)

## Introduction

**Two pointers** is a technique where you keep two index variables on one array or string and move them by a simple rule. One pass with two pointers replaces a pair of nested loops.

Picture a shop shelf where items are arranged by price, cheapest on the left. You want two items that cost exactly ₹12 together. Take the cheapest and the costliest. If the total is too low, swap the cheap one for the next one up. If it is too high, swap the costly one for the next one down.

Many interview questions on arrays and strings ask about pairs, about the two ends of something or about changing an array in place. Two pointers turns the slow O(n²) answer for these into **O(n)** with O(1) extra space.

By the end you will be able to spot a two pointer problem and write both kinds of two pointer code yourself.

![Sorted array 1, 3, 5, 7, 9, 11 with left at index 0 and right at index 5, and 1 + 11 = 12 matching the target](images/two-pointers-introduction/01-overview-dfedf424.png)

*left starts at the first cell and right at the last. Here 1 + 11 already makes 12.*

## 1. The Problem It Solves

Here is the problem we will use through most of the doc. Given the sorted array `arr = [1, 3, 5, 7, 9, 11]` and a number `target`, find the indices of two different elements whose sum is the target.

**Sorted** means the values go from small to big. That one fact is what makes the trick work.

For `target = 12` the answer comes at once. 1 + 11 = 12, so the answer is `[0, 5]`. To see real work we will mostly use `target = 16`.

### The Naive Way

The first idea is to try every pair. An outer loop fixes `i` and an inner loop tries every `j` after it.

![Brute force for target 16: 5 checks at i = 0, 4 checks at i = 1, then 5 + 11 = 16 found at i = 2 after 12 checks](images/two-pointers-introduction/02-brute-force-c23976de.png)

*The naive way needs 12 checks before it finds 5 + 11 = 16.*

With `i = 0` it tries 1 + 3, 1 + 5 and so on up to 1 + 11. None of them is 16. The same happens with `i = 1`. Only at `i = 2` does 5 + 11 give 16. By then it has done 5 + 4 + 3 = 12 checks.

### Why the Naive Way Is Slow

An array of n elements has n × (n − 1) / 2 pairs. For 6 elements that is 15 pairs. In the worst case the nested loops check all of them, which is **O(n²)**.

For n = 10⁵ that is about 5 × 10⁹ checks. The naive way also ignores the fact that the array is sorted. It never uses what one check tells it about the next.

## 2. The Core Idea

Put `left` on the smallest value and `right` on the biggest value. Add the two values and compare the sum with the target.

With `target = 16` we get 1 + 11 = 12. That is too small. Now ask one question: can 1 be part of any answer?

No. 11 is the biggest value in the array, so 1 + 11 is the biggest sum that 1 can ever make. If even that is below 16, every other sum with 1 is lower still. So we drop 1 for good and move `left` one step forward.

![1 at index 0 is ruled out because 1 + 11 = 12 is below 16 and 1 plus any other value is at most 12](images/two-pointers-introduction/04-rule-out-405eef98.png)

*1 + 11 = 12 is below 16, so 1 cannot be in any pair.*

The other case works the same way from the right. If the sum is too big, then `arr[right]` is too big even with the smallest value left. It can never be in the answer, so `right` moves one step back.

![Decision: if the sum equals the target the pair is found, if it is smaller move left forward, otherwise move right back](images/two-pointers-introduction/03-core-idea-22f97a4c.png)

*One comparison tells you which pointer to move.*

> 💡 **Sum too small → move left forward. Sum too big → move right back. Equal → done.** Each check rules out one element for good.

Why does this never miss the answer? We only drop an element after proving it cannot pair with anything still in range. So the correct pair always stays between `left` and `right`.

Each check also removes one cell from the range. With n cells there can be at most n − 1 checks before the pointers meet. That is **O(n)** instead of O(n²).

![The search range shrinks from 6 cells to 5 to 4 with one check each, until left equals right and the loop stops](images/two-pointers-introduction/05-shrink-fabd3e37.png)

*Every check makes the range one cell smaller until left meets right.*

## 3. How It Works

A **pointer** here is just an integer variable that holds an index of the array. It is not a memory pointer as in C. We name the two of them `left` and `right`, or `slow` and `fast`.

Every two pointer solution answers the same four questions. Answer them before you write any code.

- **Where do they start?** At the two ends of the array, or both near the start.
- **When does the loop stop?** When the pointers meet, or when the faster one reaches the end.
- **What do we check at each step?** For pair sum it is `arr[left] + arr[right]` against the target.
- **Which pointer moves?** The rule must move at least one pointer on every step. This is what keeps the loop at O(n).

> **Note:** If some branch of your loop neither moves a pointer nor returns, the loop never ends. Check every branch before you run the code.

## 4. Types of Two Pointers

Two pointer problems come in two kinds. They differ in the direction the pointers move.

![Two pointers has two kinds. In opposite ends left and right move towards each other. In same direction slow and fast both move right](images/two-pointers-introduction/06-two-types-a3968a8e.png)

*Opposite ends for pairs and ends. Same direction for filtering in place.*

### Opposite Ends

`left` starts at index 0 and `right` at index n − 1. They walk towards each other and the loop stops when they meet.

Use it for a pair with a given sum in a sorted array. Palindrome checks and reversing an array also use it.

### Same Direction

Both pointers start near the beginning and only move right. `fast` reads every element once. `slow` marks the place where the next element we keep will go.

Use it to remove duplicates or to move all zeros to the end. The work happens **in place**, which means inside the same array without a second array.

| Type | Start | Movement | Example question |
|---|---|---|---|
| Opposite ends | `left = 0`, `right = n − 1` | Towards each other | Pair with sum 16 in a sorted array |
| Same direction | `slow = 0`, `fast = 1` | Both move right | Remove duplicates from a sorted array |

> **Note:** Only the **pair sum** rule needs a sorted array. Reversing an array or checking a palindrome with opposite ends works on any array, because there we only swap or compare the two ends.

## 5. Step by Step Example

Let us run opposite ends on `arr = [1, 3, 5, 7, 9, 11]` with `target = 16`. At each step we compute `current = arr[left] + arr[right]` and follow the rule.

### First Check

`left = 0` and `right = 5`. current = 1 + 11 = 12. 12 is less than 16, so the sum is too small and `left` moves to 1.

![left at index 0 with value 1 and right at index 5 with value 11, sum 12 is below 16 so left moves](images/two-pointers-introduction/07-pair-step-1-e63c4250.png)

*1 + 11 = 12 is too small, so left moves forward.*

### Second Check

`left = 1` and `right = 5`. current = 3 + 11 = 14. It is still less than 16, so `left` moves to 2. The value 1 is already out of play.

![Index 0 ruled out, left at index 1 with value 3 and right at index 5 with value 11, sum 14 is below 16](images/two-pointers-introduction/08-pair-step-2-073ab046.png)

*3 + 11 = 14 is still too small, so left moves again.*

### Third Check

`left = 2` and `right = 5`. current = 5 + 11 = 16. That equals the target, so we return **[2, 5]**.

![Indices 0 and 1 ruled out, left at index 2 with value 5 and right at index 5 with value 11, sum 16 equals the target](images/two-pointers-introduction/09-pair-found-9966c6db.png)

*5 + 11 = 16, so the answer is [2, 5].*

| Step | left | right | current | Action |
|---|---|---|---|---|
| 1 | 0 | 5 | 1 + 11 = 12 | 12 < 16, `left++` |
| 2 | 1 | 5 | 3 + 11 = 14 | 14 < 16, `left++` |
| 3 | 2 | 5 | 5 + 11 = 16 | Equal, return [2, 5] |

Two pointers needed 3 checks. The naive way needed 12 checks for the same answer.

### When the Sum Is Too Big

Now try `target = 8` on the same array. 1 + 11 = 12 is too big, so `right` moves to 4. 1 + 9 = 10 is still too big, so `right` moves to 3. 1 + 7 = 8 matches and the answer is **[0, 3]**.

![For target 8, 9 and 11 are ruled out, left at index 0 and right at index 3, and 1 + 7 = 8 is the answer](images/two-pointers-introduction/10-pair-too-big-6a9acddd.png)

*For target 8 the right pointer moves back twice before 1 + 7 = 8.*

### When No Pair Exists

Try `target = 15`. Every value here is odd. The sum of two odd numbers is always even, so no pair can make 15. The pointers still stop on their own.

| Step | left | right | current | Action |
|---|---|---|---|---|
| 1 | 0 | 5 | 1 + 11 = 12 | 12 < 15, `left++` |
| 2 | 1 | 5 | 3 + 11 = 14 | 14 < 15, `left++` |
| 3 | 2 | 5 | 5 + 11 = 16 | 16 > 15, `right--` |
| 4 | 2 | 4 | 5 + 9 = 14 | 14 < 15, `left++` |
| 5 | 3 | 4 | 7 + 9 = 16 | 16 > 15, `right--` |

Now `left = 3` and `right = 3`. The condition `left < right` is false, so the loop ends and the function returns an empty result. That took 5 checks, which is n − 1 for n = 6.

## 6. Same Direction Example

Now the second kind. Given the sorted array `arr = [1, 1, 2, 3, 3, 4]`, remove the duplicates **in place** so that each value appears once at the front. Return `k`, the number of unique values.

Because the array is sorted, equal values always sit next to each other. So to know if a value is new, we only compare it with the last value we kept.

### The Two Roles

- `slow` is the index of the last unique value kept so far. Cells 0 to `slow` form the clean unique part.
- `fast` reads the array from index 1 to the end, one cell per step.
- If `arr[fast] ≠ arr[slow]` the value is new. Move `slow` one step and copy `arr[fast]` into `arr[slow]`. If they are equal it is a duplicate and only `fast` moves.

### Skip the First Duplicate

We start with `slow = 0` and `fast = 1`. The first value is always unique, so it stays where it is.

`arr[1]` is 1 and `arr[0]` is 1. They are equal, so this is a duplicate and only `fast` moves on.

![slow at index 0 and fast at index 1, both hold 1, so the duplicate is skipped](images/two-pointers-introduction/11-dedup-start-6c696e4c.png)

*arr[1] equals arr[0], so fast moves on and nothing is written.*

### Copy New Values Forward

At `fast = 2` the value 2 is not equal to `arr[0] = 1`. So `slow` becomes 1 and 2 is copied into `arr[1]`. The array is now [1, 2, 2, 3, 3, 4].

At `fast = 3` the value 3 is not equal to `arr[1] = 2`. So `slow` becomes 2 and 3 is copied into `arr[2]`. The array is now [1, 2, 3, 3, 3, 4].

![Cells 0 and 1 hold 1 and 2, slow at index 2 now holds the copied 3, fast at index 3](images/two-pointers-introduction/12-dedup-write-48d53794.png)

*At fast = 3 the new value 3 is copied into arr[2].*

### Finish the Scan

At `fast = 4` the value 3 equals `arr[2] = 3`, so it is skipped. At `fast = 5` the value 4 is new. `slow` becomes 3 and 4 is copied into `arr[3]`.

![Final array 1, 2, 3, 4, 3, 4 where the first 4 cells are the unique part and the last 2 cells are leftovers, k = 4](images/two-pointers-introduction/13-dedup-final-b8acd6a8.png)

*The first 4 cells hold 1, 2, 3, 4. The last two cells are leftovers.*

| fast | arr[fast] | arr[slow] before | Action | slow after | Array after |
|---|---|---|---|---|---|
| 1 | 1 | 1 | Equal, skip | 0 | [1, 1, 2, 3, 3, 4] |
| 2 | 2 | 1 | New, copy | 1 | [1, 2, 2, 3, 3, 4] |
| 3 | 3 | 2 | New, copy | 2 | [1, 2, 3, 3, 3, 4] |
| 4 | 3 | 3 | Equal, skip | 2 | [1, 2, 3, 3, 3, 4] |
| 5 | 4 | 3 | New, copy | 3 | [1, 2, 3, 4, 3, 4] |

The loop ends and the function returns `slow + 1 = 4`. The first 4 cells are **[1, 2, 3, 4]**. The values after index 3 do not matter, because the caller reads only the first k cells.

> **Note:** Order matters inside the if. First move `slow`, then copy. If you copy first you overwrite the last unique value you kept.

## 7. Code Implementation

`pairSum` returns the two indices whose values add up to the target in a sorted array, or an empty result if there is no such pair. `removeDuplicates` removes duplicates from a sorted array in place and returns k, the count of unique values.

C# uses PascalCase names (`PairSum` and `RemoveDuplicates`). Python uses snake_case names (`pair_sum` and `remove_duplicates`).

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<int> pairSum(const vector<int>& arr, int target) {
    int left = 0;
    int right = (int)arr.size() - 1;
    while (left < right) {
        int current = arr[left] + arr[right];
        if (current == target) {
            return {left, right};
        } else if (current < target) {
            left++;
        } else {
            right--;
        }
    }
    return {};
}

int removeDuplicates(vector<int>& arr) {
    if (arr.empty()) {
        return 0;
    }
    int slow = 0;
    for (int fast = 1; fast < (int)arr.size(); fast++) {
        if (arr[fast] != arr[slow]) {
            slow++;
            arr[slow] = arr[fast];
        }
    }
    return slow + 1;
}

int main() {
    vector<int> arr = {1, 3, 5, 7, 9, 11};
    vector<int> targets = {12, 16, 8, 15};
    for (int target : targets) {
        vector<int> result = pairSum(arr, target);
        if (result.empty()) {
            cout << "target " << target << ": no pair" << endl;
        } else {
            cout << "target " << target << ": [" << result[0] << ", " << result[1] << "]" << endl;
        }
    }

    vector<int> nums = {1, 1, 2, 3, 3, 4};
    int k = removeDuplicates(nums);
    cout << "k = " << k << ":";
    for (int i = 0; i < k; i++) {
        cout << " " << nums[i];
    }
    cout << endl;
    return 0;
}

```

**java**

```java
public class Main {
    public static int[] pairSum(int[] arr, int target) {
        int left = 0;
        int right = arr.length - 1;
        while (left < right) {
            int current = arr[left] + arr[right];
            if (current == target) {
                return new int[]{left, right};
            } else if (current < target) {
                left++;
            } else {
                right--;
            }
        }
        return new int[]{};
    }

    public static int removeDuplicates(int[] arr) {
        if (arr.length == 0) {
            return 0;
        }
        int slow = 0;
        for (int fast = 1; fast < arr.length; fast++) {
            if (arr[fast] != arr[slow]) {
                slow++;
                arr[slow] = arr[fast];
            }
        }
        return slow + 1;
    }

    public static void main(String[] args) {
        int[] arr = {1, 3, 5, 7, 9, 11};
        int[] targets = {12, 16, 8, 15};
        for (int target : targets) {
            int[] result = pairSum(arr, target);
            if (result.length == 0) {
                System.out.println("target " + target + ": no pair");
            } else {
                System.out.println("target " + target + ": [" + result[0] + ", " + result[1] + "]");
            }
        }

        int[] nums = {1, 1, 2, 3, 3, 4};
        int k = removeDuplicates(nums);
        StringBuilder sb = new StringBuilder("k = " + k + ":");
        for (int i = 0; i < k; i++) {
            sb.append(" ").append(nums[i]);
        }
        System.out.println(sb);
    }
}

```

**python**

```python
def pair_sum(arr, target):
    left = 0
    right = len(arr) - 1
    while left < right:
        current = arr[left] + arr[right]
        if current == target:
            return [left, right]
        elif current < target:
            left += 1
        else:
            right -= 1
    return []


def remove_duplicates(arr):
    if not arr:
        return 0
    slow = 0
    for fast in range(1, len(arr)):
        if arr[fast] != arr[slow]:
            slow += 1
            arr[slow] = arr[fast]
    return slow + 1


if __name__ == "__main__":
    arr = [1, 3, 5, 7, 9, 11]
    for target in [12, 16, 8, 15]:
        result = pair_sum(arr, target)
        if not result:
            print(f"target {target}: no pair")
        else:
            print(f"target {target}: [{result[0]}, {result[1]}]")

    nums = [1, 1, 2, 3, 3, 4]
    k = remove_duplicates(nums)
    print(f"k = {k}:", " ".join(str(x) for x in nums[:k]))

```

**csharp**

```csharp
using System;
using System.Text;

public class Program
{
    public static int[] PairSum(int[] arr, int target)
    {
        int left = 0;
        int right = arr.Length - 1;
        while (left < right)
        {
            int current = arr[left] + arr[right];
            if (current == target)
            {
                return new int[] { left, right };
            }
            else if (current < target)
            {
                left++;
            }
            else
            {
                right--;
            }
        }
        return new int[] { };
    }

    public static int RemoveDuplicates(int[] arr)
    {
        if (arr.Length == 0)
        {
            return 0;
        }
        int slow = 0;
        for (int fast = 1; fast < arr.Length; fast++)
        {
            if (arr[fast] != arr[slow])
            {
                slow++;
                arr[slow] = arr[fast];
            }
        }
        return slow + 1;
    }

    public static void Main()
    {
        int[] arr = { 1, 3, 5, 7, 9, 11 };
        int[] targets = { 12, 16, 8, 15 };
        foreach (int target in targets)
        {
            int[] result = PairSum(arr, target);
            if (result.Length == 0)
            {
                Console.WriteLine("target " + target + ": no pair");
            }
            else
            {
                Console.WriteLine("target " + target + ": [" + result[0] + ", " + result[1] + "]");
            }
        }

        int[] nums = { 1, 1, 2, 3, 3, 4 };
        int k = RemoveDuplicates(nums);
        StringBuilder sb = new StringBuilder("k = " + k + ":");
        for (int i = 0; i < k; i++)
        {
            sb.Append(" ").Append(nums[i]);
        }
        Console.WriteLine(sb.ToString());
    }
}

```

**go**

```go
package main

import "fmt"

func pairSum(arr []int, target int) []int {
	left := 0
	right := len(arr) - 1
	for left < right {
		current := arr[left] + arr[right]
		if current == target {
			return []int{left, right}
		} else if current < target {
			left++
		} else {
			right--
		}
	}
	return []int{}
}

func removeDuplicates(arr []int) int {
	if len(arr) == 0 {
		return 0
	}
	slow := 0
	for fast := 1; fast < len(arr); fast++ {
		if arr[fast] != arr[slow] {
			slow++
			arr[slow] = arr[fast]
		}
	}
	return slow + 1
}

func main() {
	arr := []int{1, 3, 5, 7, 9, 11}
	targets := []int{12, 16, 8, 15}
	for _, target := range targets {
		result := pairSum(arr, target)
		if len(result) == 0 {
			fmt.Printf("target %d: no pair\n", target)
		} else {
			fmt.Printf("target %d: [%d, %d]\n", target, result[0], result[1])
		}
	}

	nums := []int{1, 1, 2, 3, 3, 4}
	k := removeDuplicates(nums)
	fmt.Printf("k = %d:", k)
	for i := 0; i < k; i++ {
		fmt.Printf(" %d", nums[i])
	}
	fmt.Println()
}

```

For the targets 12, 16, 8 and 15 the program prints [0, 5], [2, 5], [0, 3] and no pair. These match the dry runs above. For the duplicates it prints k = 4 followed by 1 2 3 4.

- `right` starts at `n − 1`, the last valid index. Starting at n would read past the end of the array.
- The loop runs while `left < right`. With `<=` both pointers could sit on the same cell and use one element twice.
- Each branch of the if either returns or moves exactly one pointer. So the loop runs at most n − 1 times.
- In `removeDuplicates` an empty array returns 0 straight away. Without that check the function would return 1.
- `fast` starts at 1 because index 0 is always kept. Inside the if `slow` moves first and then the value is copied.
- The C++ code casts `arr.size()` to `int`. The size is unsigned, so `arr.size() - 1` on an empty vector would wrap around to a huge number.

## 8. Time and Space Complexity

Both kinds of two pointers touch each element only a fixed number of times. That is where the speed comes from.

| Approach | Time | Space | Why |
|---|---|---|---|
| Brute force pair sum | O(n²) | O(1) | Checks every pair |
| Opposite ends pair sum | O(n) | O(1) | Each check rules out one element |
| Same direction remove duplicates | O(n) | O(1) | `fast` reads each cell once |
| Unsorted input, sort then two pointers | O(n log n) | Depends on the sort | Sorting costs more than the scan |
| Unsorted input, hash map | O(n) | O(n) | One pass with a lookup table |

Opposite ends is O(n) because every step moves `left` forward or `right` back. The gap between them starts at n − 1 and shrinks by one each time. So there are at most n − 1 steps.

Same direction is O(n) because `fast` moves once per loop and never goes back. The loop runs n − 1 times. `slow` never passes `fast`, so it adds no extra loops.

Space is O(1) for both. We keep only two indices and one sum, whatever the size of the array.

If the array is not sorted, sorting first costs O(n log n). Sorting also moves the elements, so the original indices are lost. When a question wants the original indices of an unsorted array, a hash map is the better tool. It takes O(n) time but needs O(n) extra space.

## 9. Common Mistakes

These are the bugs beginners hit most often with two pointers.

- **Using the sum rule on an unsorted array.** Moving `left` only helps when the next value is bigger. On [9, 1, 5] with target 6 the code checks 9 + 5 and 9 + 1 and then stops. It misses 1 + 5 = 6. Fix: sort first, or use a hash map when you need the original indices.
- **Writing `left <= right`.** When both pointers sit on the same cell the code adds an element to itself. On [1, 3, 4] with target 6 it returns [1, 1] for 3 + 3, but there is no such pair. Fix: loop while `left < right`.
- **Moving the wrong pointer.** If the sum is too small and you move `right` back, the sum only gets smaller. Fix: too small means move `left` forward and too big means move `right` back.
- **Copying before moving slow.** Writing `arr[slow] = arr[fast]` before `slow++` overwrites the last kept value. On [1, 1, 2] the front becomes [2, 1] instead of [1, 2]. Fix: move `slow` first and then copy.
- **Forgetting the empty array.** For an empty input the loop never runs and `slow + 1` returns 1. Fix: return 0 straight away when the array is empty.

## 10. When To Use It

Look for these signals in the problem statement.

- The input is an **array or a string**, very often a **sorted** one.
- It asks for a **pair** or a triple of elements with a given sum.
- It compares the **two ends** of something, as in palindromes or reversing.
- It says **in place** or **O(1) extra space** and asks you to remove or move elements.
- A nested loop over all pairs would work but is too slow for the input size.

![Decision: for an array or string, use opposite ends to compare two ends or find a pair, and same direction to filter or rewrite in place](images/two-pointers-introduction/14-when-to-use-3e30d230.png)

*First check for an array or string, then pick the kind by what the question asks.*

### Classic Problems

- Two Sum II (Input Array Is Sorted), LeetCode 167 (opposite ends, the pair sum above)
- Valid Palindrome, LeetCode 125 (opposite ends)
- Remove Duplicates from Sorted Array, LeetCode 26 (same direction, the example above)
- Move Zeroes, LeetCode 283 (same direction)
- Container With Most Water, LeetCode 11 (opposite ends)
- 3Sum, LeetCode 15 (sort, then opposite ends inside a loop)

## 11. Key Takeaways

- Two pointers keeps two indices on one array or string and moves them by a rule. One pass then does the work of a nested loop.
- Opposite ends: `left = 0` and `right = n − 1` walk towards each other. Use it for pair sums in a sorted array, palindromes and reversals.
- In a sorted pair sum a sum that is too small means move `left` forward. A sum that is too big means move `right` back.
- Each move drops one element that can never be in the answer. That is why the method never misses a pair.
- Same direction: `fast` reads every element and `slow` marks where the next kept value goes. Use it to remove or move elements in place.
- Both kinds run in O(n) time and O(1) extra space, compared with O(n²) for checking every pair.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Two%20Pointers/merge-sorted-array.md) |
| 2 | [Two Sum II - Input Array Is Sorted](https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Two%20Pointers/two-sum-ii-input-array-is-sorted.md) |
| 3 | [Container With Most Water](https://leetcode.com/problems/container-with-most-water/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Two%20Pointers/container-with-most-water.md) |
| 4 | [3Sum](https://leetcode.com/problems/3sum/) | Medium | — |
| 5 | [Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/trapping-rain-water.md) |
