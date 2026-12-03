# Introduction to Sorting

> Understand why sorting is important and how it helps reduce problem complexity

Source: https://algorithmxlr8.io/dsa-topic/sorting-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/sorting-introduction-3f20051e84f060e34d4a.mp4)

[![Video lesson](images/sorting-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/sorting-introduction-3f20051e84f060e34d4a.mp4)

## Introduction

**Sorting** means putting items in order. For numbers this is usually smallest to largest, called **ascending** order. Largest to smallest is **descending** order.

Think of a teacher arranging answer sheets by roll number before she enters marks. Once the pile is in order she finds any sheet in a moment. She also spots a missing or repeated roll number at a glance.

Sorting is one of the most used steps in DSA. Many interview problems become easy once the input is sorted. Binary search, two pointers, merging intervals and finding duplicates all start with a sort.

By the end of this doc you will know what makes one sorting algorithm different from another and how to pick the right one for a problem.

![Unsorted array 5, 2, 8, 1, 9 goes through a sorting algorithm and comes out as 1, 2, 5, 8, 9](images/sorting-introduction/01-overview-8a25b03b.png)

*Sorting keeps the same values and only changes their order.*

## 1. The Problem It Solves

Here is the small question we will use. Given `arr = [3, 5, 1, 5, 2]`, does any value appear twice?

### The Naive Way

Without sorting, a repeated value can sit anywhere. So we compare every element with every element after it. Each such check looks at one **pair** of positions.

With n elements there are n × (n − 1) / 2 pairs. For our 5 elements that is 5 × 4 / 2 = 10 pairs. Here the two 5s at indices 1 and 3 show up at the sixth pair. When nothing repeats, all 10 pairs must be checked.

![Unsorted 3, 5, 1, 5, 2 needs 10 pair checks. Sorted 1, 2, 3, 5, 5 needs only 4 neighbour checks](images/sorting-introduction/02-naive-duplicates-12bcd66e.png)

*Sorting first turns a check of every pair into a check of neighbours.*

### Why the Naive Way Is Slow

The number of pairs grows like n². This is written **O(n²)**. For n = 100,000 that is about 5 billion comparisons.

Search has the same trouble. To find one value in an unsorted array you may have to look at all n cells. That is **O(n)** for every single search.

## 2. The Core Idea

Sorting does not add or remove anything. It only changes the positions of the same values. What we gain is one simple promise about the result.

In a sorted array every element is less than or equal to the next one. We write it as `arr[i] ≤ arr[i + 1]` for every index i. The smallest value sits at index 0 and the largest at the end.

![Sorted array 1, 2, 5, 8, 9 with the smallest value at index 0 and the largest at index 4](images/sorting-introduction/03-sorted-order-d79a04b9.png)

*After sorting each value is at most the value to its right.*

This promise is what makes later work fast. Equal values can no longer hide far apart. They must sit next to each other, because any value between them would have to be equal too.

So the duplicate question needs only neighbour checks. Sort `[3, 5, 1, 5, 2]` into `[1, 2, 3, 5, 5]`. Then compare index 0 with 1, 1 with 2, 2 with 3 and 3 with 4. The fourth check finds 5 and 5.

![Sorted array 1, 2, 3, 5, 5 where the two 5s sit next to each other at indices 3 and 4](images/sorting-introduction/04-duplicates-adjacent-8db8b055.png)

*Equal values always end up as neighbours after sorting.*

Search gets faster too. In a sorted array we can look at the middle cell and throw away half of the array in one step. This is **binary search**. It finds a value among 1,000,000 sorted numbers in at most 20 checks.

> 💡 **Pay for one sort, then answer many questions fast.** A good sort costs O(n log n) once. After it, the duplicate check takes O(n) and each search takes O(log n).

Why is this a good deal? O(n log n) grows much slower than O(n²). For n = 100,000 the value of n log₂ n is about 1.7 million. Checking every pair needs about 5 billion steps.

## 3. Key Properties of Sorting Algorithms

Many algorithms sort correctly. They differ in four properties, and knowing them helps you pick the right one.

### Stability

A sort is **stable** if equal elements keep their original order. Take `3, 5a, 1, 5b, 2`. Both 5a and 5b have the value 5. The letters only show which one came first.

A stable sort must give `1, 2, 3, 5a, 5b`. An **unstable** sort may give `1, 2, 3, 5b, 5a`. The values are still in order, but 5b has jumped ahead of 5a.

![The records 3, 5a, 1, 5b, 2 sorted two ways. The stable result keeps 5a before 5b and the unstable result puts 5b first](images/sorting-introduction/05-stability-ab424adc.png)

*A stable sort never swaps the order of equal items.*

Stability matters when items carry more data than the value we sort by. That value is called the **sort key**. Say a class list is already in order of name and you sort it by marks with a stable sort. Students with equal marks stay in name order.

### In Place or Extra Space

An **in place** sort rearranges the array itself and needs very little extra memory, usually O(1). Bubble Sort and Selection Sort are in place. So are Insertion Sort, Heap Sort and Quick Sort.

Quick Sort is a small exception to O(1). Its only extra cost is a recursion stack of about O(log n).

Merge Sort needs a second array of size n, so its extra space is O(n). Counting Sort and Radix Sort also build extra arrays.

### Adaptive or Not

An **adaptive** sort runs faster when the input is already nearly sorted. Insertion Sort takes only O(n) on a sorted array. Python's built in sort finds runs that are already sorted and merges them.

A non adaptive sort does the same work whatever the input looks like. Selection Sort always makes n × (n − 1) / 2 comparisons. That is 10 comparisons for 5 elements even if they are already sorted.

### Comparison or Non Comparison

A **comparison sort** learns about the data only by asking whether one element is smaller than another. Insertion Sort and Merge Sort are two examples.

A **non comparison sort** uses the values themselves. Counting Sort counts how many times each value appears. Radix Sort sorts numbers digit by digit. These can beat O(n log n), but they only work on suitable data such as small integers.

> **Note:** Bubble Sort is O(n) on sorted input only when it stops after a pass with no swaps. Without that early stop it always takes O(n²).

## 4. The Sorting Algorithm Family

All the common sorts fit into one family tree. The first split is how they learn the order. Some compare pairs and some use the values directly.

![Sorting algorithms split into comparison based sorts such as Merge and Quick Sort and non comparison sorts such as Counting, Radix and Bucket Sort](images/sorting-introduction/06-family-b64043e7.png)

*Comparison sorts ask if a ≤ b. Non comparison sorts read the values.*

Comparison sorts split further by the main move they make. This grouping makes each new algorithm easier to remember.

![Comparison sorts grouped into the Exchange, Selection, Insertion and Merging families](images/sorting-introduction/07-comparison-families-8672ced4.png)

*Each family is named after the move it repeats.*

### What Each Algorithm Does

- **Bubble Sort** compares neighbours and swaps them when they are in the wrong order. After each pass the largest unsorted value has moved to the end.
- **Selection Sort** finds the smallest value in the unsorted part and swaps it to the front of that part.
- **Insertion Sort** takes the next value and slides it left into its place in the sorted part. It works like arranging playing cards in your hand.
- **Merge Sort** splits the array into halves until each piece has one element. Then it merges sorted pieces back together. This style is called **divide and conquer**.
- **Quick Sort** picks one value as the **pivot**. It moves smaller values to the left of the pivot and bigger values to its right. Then it sorts both sides the same way.
- **Heap Sort** builds a **max heap**, a tree where every parent is at least as big as its children. It keeps moving the largest value from the top to the end of the array.
- **Counting Sort**, **Radix Sort** and **Bucket Sort** place values by counting them, by their digits or by value ranges.

## 5. The Comparison Sort Lower Bound

Merge Sort and Heap Sort take O(n log n). Can a smarter comparison sort do better? The answer is no, and here is why.

Picture every possible run of a comparison sort as a tree. Each box asks one question, such as whether a ≤ b. The yes and no branches lead to the next question. Each leaf at the bottom is one final order. This picture is called a **decision tree**.

![Decision tree for three values a, b and c. It has 6 leaves and its deepest path asks 3 questions](images/sorting-introduction/08-decision-tree-e6458c1a.png)

*Three values have 3! = 6 possible orders. So the tree needs 6 leaves.*

Three values can be arranged in 3! = 3 × 2 × 1 = 6 orders. The sort must be able to give any of them, so the tree needs at least 6 leaves.

Each question has only two answers. So a tree that asks at most d questions on any path has at most 2ᵈ leaves. Two questions give at most 4 leaves, which is less than 6. So some input of 3 values needs 3 comparisons, and the tree above shows that 3 are enough.

For n values there are n! orders. The worst case therefore needs at least log₂(n!) comparisons, rounded up. A known estimate for n! called **Stirling's formula** shows that log₂(n!) grows like n log₂ n.

| n | n! | log₂(n!) | Fewest worst case comparisons |
|---|---|---|---|
| 3 | 6 | 2.58 | 3 |
| 4 | 24 | 4.58 | 5 |
| 5 | 120 | 6.91 | 7 |
| 10 | 3,628,800 | 21.79 | 22 |

For n = 10 the value of n log₂ n is about 33.2. The bound of 22 is a little smaller, but both grow at the same rate as n gets large.

> 💡 **No comparison sort can beat n log n comparisons in the worst case.** Merge Sort and Heap Sort already reach this limit.

Counting Sort and Radix Sort escape this limit. They never ask a ≤ b questions, so the decision tree argument does not apply to them.

## 6. Step by Step Example

Now let us sort `arr = [5, 2, 8, 1, 9]` by hand with **Insertion Sort**. It is the easiest sort to follow. Every comparison sort works the same basic way: compare two values and then move one.

The array keeps a **sorted part** on the left. At the start it is only `[5]`. In each round we take the next value, called the **key**. Bigger values in the sorted part shift one step right and the key drops into the gap.

### Insert 2

The key is 2 at index 1. We check 5 > 2. It is true, so 5 shifts right to index 1. No value is left to check, so 2 goes to index 0. The array is now `[2, 5, 8, 1, 9]`.

![Array 2, 5, 8, 1, 9 after the first round. Key 2 is placed at index 0 and 5 has shifted to index 1](images/sorting-introduction/09-insert-2-6a8da316.png)

*Round 1: one comparison and one shift.*

### Insert 8

The key is 8 at index 2. We check 5 > 8. It is false, so 8 stays where it is. That round took one comparison and no shifts.

![Array 2, 5, 8, 1, 9 after the second round. Key 8 stays at index 2 behind the sorted part 2, 5](images/sorting-introduction/10-insert-8-47adef80.png)

*Round 2: 8 is already bigger than 5, so nothing moves.*

### Insert 1

The key is 1 at index 3. The checks 8 > 1, 5 > 1 and 2 > 1 are all true. So 8, 5 and 2 each shift one step right. The key reaches the front and goes to index 0.

The array is now `[1, 2, 5, 8, 9]`. This round took 3 comparisons and 3 shifts.

![Array 1, 2, 5, 8, 9 after the third round. Key 1 is placed at index 0 and 2, 5 and 8 have shifted right](images/sorting-introduction/11-insert-1-bedac658.png)

*Round 3: the key 1 travels all the way to the front.*

### Insert 9

The key is 9 at index 4. We check 8 > 9. It is false, so 9 stays. Every value has been placed and the array is sorted.

![Final array 1, 2, 5, 8, 9. Key 9 stays at index 4 and the whole array is sorted](images/sorting-introduction/12-insert-9-50204ddb.png)

*Round 4: 9 stays and the sort is complete.*

| Round | key | Checks made | Shifts | Array after |
|---|---|---|---|---|
| 1 | 2 | 5 > 2 true | 1 | 2, 5, 8, 1, 9 |
| 2 | 8 | 5 > 8 false | 0 | 2, 5, 8, 1, 9 |
| 3 | 1 | 8 > 1, 5 > 1, 2 > 1 all true | 3 | 1, 2, 5, 8, 9 |
| 4 | 9 | 8 > 9 false | 0 | 1, 2, 5, 8, 9 |

In total we made 6 comparisons and 4 shifts. The result is **1, 2, 5, 8, 9**.

Each shift fixes exactly one pair of values that was out of order. Such a pair is called an **inversion**. The input had 4 of them: (5, 2), (5, 1), (2, 1) and (8, 1).

The key moves left only past values that are strictly bigger. Equal values are never jumped over, so Insertion Sort is stable.

## 7. Code Implementation

`insertionSort` sorts the array in place exactly like the dry run. `hasDuplicate` solves the problem from section 1. It sorts a copy with the language's built in sort and then checks neighbours.

C# uses PascalCase names and Python uses snake_case names. The `main` function runs both examples and prints the results.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

void insertionSort(vector<int>& arr) {
    for (int i = 1; i < (int)arr.size(); i++) {
        int key = arr[i];
        int j = i - 1;
        while (j >= 0 && arr[j] > key) {
            arr[j + 1] = arr[j];
            j--;
        }
        arr[j + 1] = key;
    }
}

bool hasDuplicate(vector<int> arr) {
    sort(arr.begin(), arr.end());
    for (int i = 0; i + 1 < (int)arr.size(); i++) {
        if (arr[i] == arr[i + 1]) {
            return true;
        }
    }
    return false;
}

int main() {
    vector<int> arr = {5, 2, 8, 1, 9};
    insertionSort(arr);
    for (int x : arr) {
        cout << x << " ";
    }
    cout << endl;
    vector<int> nums = {3, 5, 1, 5, 2};
    cout << (hasDuplicate(nums) ? "true" : "false") << endl;
    return 0;
}
```

**java**

```java
import java.util.Arrays;

public class Main {
    static void insertionSort(int[] arr) {
        for (int i = 1; i < arr.length; i++) {
            int key = arr[i];
            int j = i - 1;
            while (j >= 0 && arr[j] > key) {
                arr[j + 1] = arr[j];
                j--;
            }
            arr[j + 1] = key;
        }
    }

    static boolean hasDuplicate(int[] arr) {
        int[] copy = arr.clone();
        Arrays.sort(copy);
        for (int i = 0; i + 1 < copy.length; i++) {
            if (copy[i] == copy[i + 1]) {
                return true;
            }
        }
        return false;
    }

    public static void main(String[] args) {
        int[] arr = {5, 2, 8, 1, 9};
        insertionSort(arr);
        StringBuilder sb = new StringBuilder();
        for (int x : arr) {
            sb.append(x).append(" ");
        }
        System.out.println(sb.toString());
        int[] nums = {3, 5, 1, 5, 2};
        System.out.println(hasDuplicate(nums));
    }
}
```

**python**

```python
def insertion_sort(arr):
    for i in range(1, len(arr)):
        key = arr[i]
        j = i - 1
        while j >= 0 and arr[j] > key:
            arr[j + 1] = arr[j]
            j -= 1
        arr[j + 1] = key


def has_duplicate(arr):
    copy = sorted(arr)
    for i in range(len(copy) - 1):
        if copy[i] == copy[i + 1]:
            return True
    return False


if __name__ == "__main__":
    arr = [5, 2, 8, 1, 9]
    insertion_sort(arr)
    print(" ".join(str(x) for x in arr))
    nums = [3, 5, 1, 5, 2]
    print("true" if has_duplicate(nums) else "false")
```

**csharp**

```csharp
using System;

class Program
{
    static void InsertionSort(int[] arr)
    {
        for (int i = 1; i < arr.Length; i++)
        {
            int key = arr[i];
            int j = i - 1;
            while (j >= 0 && arr[j] > key)
            {
                arr[j + 1] = arr[j];
                j--;
            }
            arr[j + 1] = key;
        }
    }

    static bool HasDuplicate(int[] arr)
    {
        int[] copy = (int[])arr.Clone();
        Array.Sort(copy);
        for (int i = 0; i + 1 < copy.Length; i++)
        {
            if (copy[i] == copy[i + 1])
            {
                return true;
            }
        }
        return false;
    }

    static void Main()
    {
        int[] arr = { 5, 2, 8, 1, 9 };
        InsertionSort(arr);
        Console.WriteLine(string.Join(" ", arr));
        int[] nums = { 3, 5, 1, 5, 2 };
        Console.WriteLine(HasDuplicate(nums) ? "true" : "false");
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

func insertionSort(arr []int) {
	for i := 1; i < len(arr); i++ {
		key := arr[i]
		j := i - 1
		for j >= 0 && arr[j] > key {
			arr[j+1] = arr[j]
			j--
		}
		arr[j+1] = key
	}
}

func hasDuplicate(arr []int) bool {
	copied := append([]int(nil), arr...)
	sort.Ints(copied)
	for i := 0; i+1 < len(copied); i++ {
		if copied[i] == copied[i+1] {
			return true
		}
	}
	return false
}

func main() {
	arr := []int{5, 2, 8, 1, 9}
	insertionSort(arr)
	for _, x := range arr {
		fmt.Print(x, " ")
	}
	fmt.Println()
	nums := []int{3, 5, 1, 5, 2}
	fmt.Println(hasDuplicate(nums))
}
```

- `key = arr[i]` saves the value we are inserting. A shift will overwrite its cell.
- The `while` loop runs while `j >= 0` and `arr[j] > key`. Each pass copies `arr[j]` one step right. That is one shift.
- When the loop stops, `j + 1` is the gap. The key goes there with `arr[j + 1] = key`.
- The test is `arr[j] > key` and not `arr[j] >= key`. So equal values never pass each other and the sort stays stable.
- `hasDuplicate` sorts a copy, so the caller's array is not changed. After sorting, equal values are neighbours. One pass that compares each cell with the next one is enough.
- In `main` the first line printed is `1 2 5 8 9` and the second is `true`. These match the dry run and section 1.

## 8. Sorting in Real Languages

In real code you rarely write a sort yourself. Every language ships a fast built in sort. You should still know which algorithm it uses and whether it is stable.

| Language | Built in sort | Algorithm | Stable |
|---|---|---|---|
| C++ | `sort` | Introsort | No |
| C++ | `stable_sort` | Merge Sort | Yes |
| Java | `Arrays.sort` on `int[]` | Dual pivot Quick Sort | No |
| Java | `Arrays.sort` on objects, `Collections.sort` | Timsort | Yes |
| Python | `list.sort`, `sorted` | Timsort | Yes |
| C# | `Array.Sort`, `List.Sort` | Introsort | No |
| C# | LINQ `OrderBy` | Stable by design | Yes |
| Go | `sort.Ints`, `slices.Sort` | Pattern defeating Quick Sort | No |
| Go | `sort.SliceStable` | Insertion Sort plus merging | Yes |

**Introsort** is a mix of three sorts. It starts with Quick Sort and switches to Heap Sort if the recursion gets too deep. That keeps the worst case at O(n log n). Very small parts are finished with Insertion Sort.

**Timsort** finds runs that are already sorted and merges them. It is stable and adaptive. Its worst case is O(n log n).

`std::stable_sort` is a Merge Sort. It runs in O(n log n) when it can get extra memory. Without that memory it slows down to O(n log² n).

The program below sorts the doc's array with the default sort. It then sorts the records 3, 5a, 1, 5b, 2 by their number with a stable sort.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
using namespace std;

int main() {
    vector<int> arr = {5, 2, 8, 1, 9};
    sort(arr.begin(), arr.end());
    for (int x : arr) {
        cout << x << " ";
    }
    cout << endl;

    vector<pair<int, string>> items = {{3, "3"}, {5, "5a"}, {1, "1"}, {5, "5b"}, {2, "2"}};
    stable_sort(items.begin(), items.end(), [](const pair<int, string>& a, const pair<int, string>& b) {
        return a.first < b.first;
    });
    for (const auto& item : items) {
        cout << item.second << " ";
    }
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.Arrays;
import java.util.Comparator;

public class Main {
    static class Item {
        int key;
        String label;

        Item(int key, String label) {
            this.key = key;
            this.label = label;
        }
    }

    public static void main(String[] args) {
        int[] arr = {5, 2, 8, 1, 9};
        Arrays.sort(arr);
        StringBuilder sb = new StringBuilder();
        for (int x : arr) {
            sb.append(x).append(" ");
        }
        System.out.println(sb.toString());

        Item[] items = {new Item(3, "3"), new Item(5, "5a"), new Item(1, "1"), new Item(5, "5b"), new Item(2, "2")};
        Arrays.sort(items, Comparator.comparingInt(item -> item.key));
        StringBuilder out = new StringBuilder();
        for (Item item : items) {
            out.append(item.label).append(" ");
        }
        System.out.println(out.toString());
    }
}
```

**python**

```python
if __name__ == "__main__":
    arr = [5, 2, 8, 1, 9]
    arr.sort()
    print(" ".join(str(x) for x in arr))

    items = [(3, "3"), (5, "5a"), (1, "1"), (5, "5b"), (2, "2")]
    items.sort(key=lambda item: item[0])
    print(" ".join(label for key, label in items))
```

**csharp**

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] arr = { 5, 2, 8, 1, 9 };
        Array.Sort(arr);
        Console.WriteLine(string.Join(" ", arr));

        var items = new (int Key, string Label)[] { (3, "3"), (5, "5a"), (1, "1"), (5, "5b"), (2, "2") };
        var sorted = items.OrderBy(item => item.Key).ToArray();
        Console.WriteLine(string.Join(" ", sorted.Select(item => item.Label)));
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

type Item struct {
	Key   int
	Label string
}

func main() {
	arr := []int{5, 2, 8, 1, 9}
	sort.Ints(arr)
	for _, x := range arr {
		fmt.Print(x, " ")
	}
	fmt.Println()

	items := []Item{{3, "3"}, {5, "5a"}, {1, "1"}, {5, "5b"}, {2, "2"}}
	sort.SliceStable(items, func(i, j int) bool {
		return items[i].Key < items[j].Key
	})
	for _, item := range items {
		fmt.Print(item.Label, " ")
	}
	fmt.Println()
}
```

- C++ uses `sort` for plain numbers. The records use `stable_sort` with a compare function that looks only at the number.
- Java's `Arrays.sort` on an object array is Timsort, so it is stable.
- Python's `list.sort` is always stable. The `key` function tells it to compare only the number.
- C# `Array.Sort` is not stable. So the records use LINQ `OrderBy`, which is.
- Go uses `sort.Ints` for numbers and `sort.SliceStable` for the records.
- Every version prints `1 2 5 8 9` and then `1 2 3 5a 5b`. 5a stays before 5b.

> **Note:** For descending order flip the comparison. In Python you can simply write `arr.sort(reverse=True)`.

## 9. Time and Space Complexity

Here is the cost of the two functions in this doc and of the naive duplicate check.

| Approach | Time | Space | Why |
|---|---|---|---|
| Insertion Sort, worst case | O(n²) | O(1) | Reversed input shifts every pair |
| Insertion Sort, best case | O(n) | O(1) | Sorted input needs one check per key |
| Built in sort | O(n log n) | O(log n) to O(n) | Introsort or Timsort |
| hasDuplicate | O(n log n) | O(n) | Sort a copy, then one O(n) pass |
| Naive duplicate check | O(n²) | O(1) | n × (n − 1) / 2 pairs |

Insertion Sort does one shift per inversion. A reversed array of n values has n × (n − 1) / 2 inversions, so the worst case is O(n²). A sorted array has none. Each key then costs one comparison and the total is O(n).

`hasDuplicate` copies the array, which takes O(n) extra space. The sort costs O(n log n) and the neighbour pass adds only O(n).

### All Common Sorting Algorithms

Use this table as a quick reference. Each algorithm has its own doc with a full dry run.

| Algorithm | Best | Average | Worst | Space | Stable |
|---|---|---|---|---|---|
| Bubble Sort | O(n) | O(n²) | O(n²) | O(1) | Yes |
| Selection Sort | O(n²) | O(n²) | O(n²) | O(1) | No |
| Insertion Sort | O(n) | O(n²) | O(n²) | O(1) | Yes |
| Merge Sort | O(n log n) | O(n log n) | O(n log n) | O(n) | Yes |
| Quick Sort | O(n log n) | O(n log n) | O(n²) | O(log n) | No |
| Heap Sort | O(n log n) | O(n log n) | O(n log n) | O(1) | No |
| Counting Sort | O(n + k) | O(n + k) | O(n + k) | O(n + k) | Yes |
| Radix Sort | O(d × (n + b)) | O(d × (n + b)) | O(d × (n + b)) | O(n + b) | Yes |
| Bucket Sort | O(n + k) | O(n + k) | O(n²) | O(n + k) | Yes |

For Counting Sort k is the range of values. For Bucket Sort k is the number of buckets. For Radix Sort d is the number of digits and b is the base, such as 10.

Quick Sort's O(log n) space is its recursion stack in the usual case. If the pivot is bad every time, the stack can grow to O(n) unless the code recurses on the smaller side first.

## 10. Common Mistakes

These are the slips beginners make most often with sorting.

- **Assuming every sort is stable.** C++ `sort` and C# `Array.Sort` can reorder equal items. Fix: use `stable_sort`, `OrderBy` or another stable sort when the order of ties matters.
- **Sorting when the original positions are needed.** Sorting moves elements, so their old indices are lost. Fix: sort a copy, or sort pairs of value and index.
- **Writing a wrong comparator.** A compare function must say whether a comes strictly before b. Returning true for equal values breaks C++ `sort` and can even crash it. Fix: use `<` and never `<=` in a C++ comparator.
- **Sorting again inside a loop.** Sorting the same data for every query costs O(n log n) each time. Fix: sort once before the loop and reuse the sorted array.
- **Forgetting the cost of the sort.** Sort plus two pointers is O(n log n), not O(n). Fix: always add the sort to your complexity answer.
- **Overflow in a subtraction comparator.** Writing `a - b` to compare two ints can overflow for very large or very small values. Fix: use `Integer.compare(a, b)` in Java or a plain `<` check elsewhere.

## 11. When To Use It

Look for these signals in the problem statement.

- The order of the input does not matter and you are allowed to rearrange it.
- The question asks about **duplicates**, **pairs** with a target sum, or the **closest** values.
- You need the **kth smallest** value or the **median**.
- Intervals or meetings must be **merged** or checked for overlap.
- You will search the same data many times. One sort then makes each search O(log n).

![Decision chart. Small integers in a small range use Counting or Radix Sort. Otherwise use a stable sort if ties must keep their order, else the built in sort](images/sorting-introduction/13-choose-195b5a36.png)

*Pick the sort from the data and from whether ties must keep their order.*

### Picking the Right Algorithm

- **General use.** Use the built in sort. It is O(n log n) and well tested.
- **Tiny arrays of about 20 values or fewer.** Insertion Sort is simple and fast here. Built in sorts use it for small parts too.
- **Nearly sorted data.** Insertion Sort or Timsort. Both are adaptive.
- **Integers in a small range.** Counting Sort runs in O(n + k).
- **Ties must keep their order.** Merge Sort, Insertion Sort or Timsort. Avoid Quick Sort and Heap Sort.
- **Very little memory.** Heap Sort needs O(1) extra space and still guarantees O(n log n).

### Classic Problems

- Contains Duplicate, LeetCode 217 (sort, then check neighbours)
- Merge Intervals, LeetCode 56 (sort by start time)
- Kth Largest Element in an Array, LeetCode 215
- Sort Colors, LeetCode 75 (counting idea)
- Meeting Rooms II, LeetCode 253 (sort start and end times)

## 12. Key Takeaways

- Sorting puts the same values in order. Nothing is added or removed.
- After sorting `arr[i] ≤ arr[i + 1]` for every i. Equal values become neighbours and binary search becomes possible.
- A stable sort keeps equal items in their original order. An in place sort uses O(1) extra memory. An adaptive sort is faster on nearly sorted input.
- Comparison sorts need about n log n comparisons in the worst case. Merge Sort and Heap Sort reach this limit.
- Counting Sort and Radix Sort avoid comparisons and can run in linear time on small integer keys.
- In practice use the built in sort and know whether it is stable. Always count the O(n log n) sort in your final complexity.
