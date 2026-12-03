# Introduction to Permutations (Backtracking)

*Recursion & Backtracking › Permutations*

> Learn the choose explore unchoose backtracking template for generating all permutations, using both the used array and in place swap strategies

Source: https://algorithmxlr8.io/dsa-topic/recursion-backtracking-permutations

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/recursion-backtracking-permutations-6a73ec3eaeb181fa3438.mp4)

[![Video lesson](images/recursion-backtracking-permutations/video-poster.webp)](https://media.algorithmxlr8.io/dsa/recursion-backtracking-permutations-6a73ec3eaeb181fa3438.mp4)

## Introduction

A **permutation** is one arrangement of all the items of a collection in some order. The numbers 1, 2 and 3 have six of them: 1 2 3, 1 3 2, 2 1 3, 2 3 1, 3 1 2 and 3 2 1.

Think of three friends who must sit in a row of three cinema seats. Any of the three can take the first seat. Two friends are then left for the second seat and the last friend takes the last seat. Every different seating is one permutation.

Listing all permutations is the classic first problem for **backtracking**. Backtracking builds an answer one piece at a time and takes the last piece back out when it is done with it. The same pattern later solves subsets, combinations, N Queens and Sudoku.

By the end of this doc you will be able to write the permutation recursion from memory and adapt it when the input has duplicate values.

![nums 1, 2, 3 splits into three branches by the first value. Each branch gives two permutations, six in total](images/recursion-backtracking-permutations/01-overview-9c696ad0.png)

*Pick the first value in 3 ways, and each choice leads to 2 orders of the rest.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `nums = [1, 2, 3]`, return **every possible order** of its numbers.

Order matters here. `[1, 2, 3]` and `[1, 3, 2]` hold the same numbers but count as two different permutations. That is the big difference from a **combination**, where only the chosen items matter and not their order.

### How Many Are There

Fill the answer one slot at a time. Slot 0 can take any of the 3 numbers. Slot 1 can take any of the 2 numbers that are left. Slot 2 gets the last one.

![Three empty slots. Slot 0 has 3 choices, slot 1 has 2 choices left and slot 2 has 1 choice left, giving 3 × 2 × 1 = 6](images/recursion-backtracking-permutations/02-slots-e6b730dd.png)

*Each slot has one choice fewer than the slot before it.*

So the count is 3 × 2 × 1 = 6. For n distinct numbers the count is n × (n − 1) × ... × 1. This product is called **n factorial** and is written **n!**.

| n | n! |
|---|---|
| 3 | 6 |
| 5 | 120 |
| 10 | 3,628,800 |
| 15 | 1,307,674,368,000 |

### The Naive Way

For exactly 3 numbers you could write three nested loops. The outer loop picks slot 0 and the inner loops pick slots 1 and 2. Each inner loop skips a value that an outer loop already took.

This breaks down fast. The number of loops must equal n, and n is only known when the program runs. You cannot write a different number of loops for every input.

Another naive idea is to build every sequence of length n with repeats allowed and throw away the ones that repeat a value. For n = 3 that is 3 × 3 × 3 = 27 sequences to keep only 6. For n = 10 it is 10 billion sequences to keep about 3.6 million.

We need something that acts like n nested loops for any n and never builds a sequence with a repeated value. Recursion gives us exactly that.

## 2. The Core Idea

Each recursive call fills **one slot**. It tries every value that is still free for that slot. For each one it asks a deeper call to fill the remaining slots.

A **candidate** is a value that may go into the current slot. The list we are building is the **partial permutation**. Every call runs the same three moves for each candidate.

- **Choose**: put the candidate into the partial permutation and mark it as used.
- **Explore**: call the function again to fill the next slot.
- **Unchoose**: take the candidate out again and mark it as free.

![A loop of three boxes. Choose adds x and marks it used. Explore recurses deeper. Unchoose removes x and unmarks it, then the loop goes back to Choose with the next x](images/recursion-backtracking-permutations/03-core-idea-cd4a640a.png)

*Choose, explore and unchoose repeat for every candidate in the slot.*

> 💡 **Choose, explore, unchoose.** Whatever you change before the recursive call, you undo right after it.

Why is the undo needed? All calls share one partial permutation and one record of used values. When a deeper call returns, its caller is about to try the next candidate in the same slot. That caller needs the data to look exactly as it did before its own choice.

Why does this find every permutation exactly once? The first call tries each value once in slot 0. Under each of those the next call tries each free value once in slot 1, and so on. So every path from the first slot to the last is a different order. Every order sits on exactly one path.

Going back up one level and trying the next option is what the word **backtracking** means.

### The Template

- If the partial permutation already has n values, save a copy of it and return.
- Otherwise loop over every value that is not used yet.
- For each one choose it, call the function again and then unchoose it.

Other backtracking problems keep this same shape. Only three things change: what a candidate is, when an answer is complete and which branches to skip early.

## 3. The Used Array Method

The most direct way to know which values are free is a **used array**. `used[i]` is true when `nums[i]` is already in the partial permutation. It is false when that value is still free.

The partial permutation lives in a list called `current`. Each finished permutation is copied into the list `result`.

![Cells 1, 2, 3. Index 0 is marked used and indices 1 and 2 are free. current holds 1 and the candidates are 2 or 3](images/recursion-backtracking-permutations/04-state-fbe99378.png)

*With 1 placed, only 2 and 3 are candidates for the next slot.*

In the picture 1 is already placed and `used[0]` is true. The loop skips index 0. So the candidates for the next slot are 2 and 3.

### One Call in Plain Words

- If `current` has as many values as `nums`, push a copy into `result` and return.
- Loop `i` from 0 to n − 1. Skip it when `used[i]` is true.
- Choose: set `used[i] = true` and append `nums[i]` to `current`.
- Explore: call `backtrack` again.
- Unchoose: remove the last value of `current` and set `used[i] = false`.

> **Note:** Always save a **copy** of `current`. In Java, Python, C# and Go the list is shared by reference. Saving it directly stores that same list. Every saved entry then changes along with it. C++ copies a vector when you push it, so it is safe there.

## 4. Step by Step Example

Let us run the used array method on `nums = [1, 2, 3]`. We follow every choose and unchoose in order. T means true and F means false in `used`.

### The First Level

The first call starts with an empty `current`. Its loop tries 1, 2 and 3 in turn. Each of them starts its own branch of deeper calls.

![Root with an empty current at depth 0 and three children 1, 2 and 3 at depth 1](images/recursion-backtracking-permutations/05-tree-top-7d283667.png)

*The first call splits the work into three branches, one per first value.*

### Go Down With 1

Choose 1. Now `current = [1]` and `used = [T, F, F]`.

One level deeper index 0 is skipped. Choose 2, so `current = [1, 2]`. One more level down only index 2 is free. Choose 3, so `current = [1, 2, 3]`.

![All three cells are marked used. current is 1, 2, 3 with size 3 equal to n, so a copy is recorded](images/recursion-backtracking-permutations/07-record-db099901.png)

*All three values are placed, so the call saves a copy of 1, 2, 3.*

`current` now has 3 values, which equals n. Save a copy of `[1, 2, 3]` and return.

### Undo and Try 3

Unchoose 3. The call that holds `[1, 2]` has no candidates left, so it returns. One level up we unchoose 2 and `current = [1]` again.

That loop now moves on to index 2. Choose 3, so `current = [1, 3]` and `used = [T, F, T]`.

![Index 0 still used, index 1 unchosen and index 2 chosen now. After pop 3 and pop 2 then push 3, current is 1, 3](images/recursion-backtracking-permutations/08-undo-cacdc166.png)

*After two undo steps the value 3 takes slot 1.*

One level deeper only index 1 is free. Choose 2 and `current = [1, 3, 2]` has 3 values. Save it.

![From current 1 the tree goes to 1, 2 and to 1, 3. They end in the recorded leaves 1, 2, 3 and 1, 3, 2](images/recursion-backtracking-permutations/06-branch-1-e47f57aa.png)

*The branch that starts with 1 saves two permutations.*

### The Other Two Branches

Unchoose 2, 3 and 1 in that order. Everything is empty again and the first loop moves on to 2. The same steps save `[2, 1, 3]` and `[2, 3, 1]`. Then the branch for 3 saves `[3, 1, 2]` and `[3, 2, 1]`.

| Step | Action | current | used | Saved |
|---|---|---|---|---|
| 1 | Choose 1 | 1 | T F F | none |
| 2 | Choose 2 | 1, 2 | T T F | none |
| 3 | Choose 3 | 1, 2, 3 | T T T | **1 2 3** |
| 4 | Unchoose 3 | 1, 2 | T T F | none |
| 5 | Unchoose 2 | 1 | T F F | none |
| 6 | Choose 3 | 1, 3 | T F T | none |
| 7 | Choose 2 | 1, 3, 2 | T T T | **1 3 2** |
| 8 | Unchoose 2 | 1, 3 | T F T | none |
| 9 | Unchoose 3 | 1 | T F F | none |
| 10 | Unchoose 1 | empty | F F F | none |
| 11 to 20 | Same for 2 | starts with 2 | same pattern | **2 1 3**, **2 3 1** |
| 21 to 30 | Same for 3 | starts with 3 | same pattern | **3 1 2**, **3 2 1** |

The final answer is `[1, 2, 3]`, `[1, 3, 2]`, `[2, 1, 3]`, `[2, 3, 1]`, `[3, 1, 2]` and `[3, 2, 1]`. That is **6 = 3! permutations**. They come out in sorted order because the input was sorted.

Now count the calls. There is 1 call at depth 0, 3 at depth 1, 3 × 2 = 6 at depth 2 and 6 at depth 3. That is 16 calls in total. Only the 6 at the bottom save an answer.

## 5. In Place Swapping

A second method needs no `used` array and no `current` list. It rearranges `nums` itself. The variable `index` is the slot we are filling now.

Every cell left of `index` is already fixed. Every cell from `index` to the end is still free. So the candidates for the slot are exactly `nums[index]` to `nums[n - 1]`.

![Array 2, 1, 3. Cell 0 is fixed, index points at cell 1 and cell 2 is still to arrange. A value from i ≥ 1 is swapped into position 1](images/recursion-backtracking-permutations/09-swap-split-7e3e7554.png)

*Cells before index are fixed. The slot at index takes one of the free cells.*

In the picture slot 0 is fixed to 2 and `index = 1`. The candidates for slot 1 are 1 and 3.

To choose a candidate we swap it into position `index`. Then we recurse with `index + 1`. To unchoose we swap the same two cells back.

### Trace the First Level

With `index = 0` the loop swaps cell 0 with cells 0, 1 and 2 in turn. Swapping 0 with 0 changes nothing, so the first branch starts with 1. Swapping 0 with 1 gives 2 1 3. Swapping 0 with 2 gives 3 2 1.

![Array 1 2 3 at index 0 branches by swap 0, 0 into 1 | 2 3, by swap 0, 1 into 2 | 1 3 and by swap 0, 2 into 3 | 2 1](images/recursion-backtracking-permutations/10-swap-level0-0676de9d.png)

*Each swap puts a different value in slot 0, and the swap back restores 1 2 3.*

When `index` reaches n every slot is fixed. The whole array is then one permutation and we save a copy of it.

This method saves the permutations in the order 1 2 3, 1 3 2, 2 1 3, 2 3 1, 3 2 1, 3 1 2. The last two are not in sorted order. The swap 0 with 2 changed the order of the free cells to 2 1.

| Point | Used array | In place swap |
|---|---|---|
| Extra arrays | `used` and `current`, O(n) | None |
| Recursion stack | O(n) | O(n) |
| Cells checked per call | All n | Only index to n − 1 |
| Output order | Sorted if input is sorted | Not always sorted |
| Input array | Never changed | Changed during the run, restored at the end |

Pick the used array when you need sorted output or must not touch the input. Pick the swap method when you want less extra memory.

## 6. Handling Duplicates

Now take `nums = [1, 1, 2]`. The two 1s sit in different cells but have the same value. The plain method treats them as different items. It saves `[1, 1, 2]`, `[1, 2, 1]` and `[2, 1, 1]` twice each.

That is 6 answers but only 3 different permutations. In general the number of different permutations is n! divided by the factorial of how often each value repeats. Here it is 3! / 2! = 3.

### The Skip Rule

First sort the array so equal values sit next to each other. Then add one more check in the loop, right after the used check: `if (i > 0 && nums[i] == nums[i - 1] && !used[i - 1]) continue;`

In words, skip `nums[i]` when it equals the value just before it and that earlier copy is **not** in the partial permutation right now.

Why does this work? Equal values may now enter `current` only from left to right. The second 1 can be placed only after the first 1 is already placed. So the two copies can never swap roles and each different order is built exactly once.

![nums 1, 1, 2 at the first slot. 1 at i=0 is explored and gives 1 1 2 and 1 2 1. 1 at i=1 is skipped. 2 at i=2 is explored and gives 2 1 1](images/recursion-backtracking-permutations/11-duplicates-c18e0e2a.png)

*The second 1 is skipped at the first slot, so no order repeats.*

### Trace the First Slot

At slot 0 the loop tries index 0 first. The first 1 goes in and that branch saves `[1, 1, 2]` and `[1, 2, 1]`. Inside that branch the second 1 is allowed because `used[0]` is true.

After we unchoose the first 1, `used[0]` is false again. The loop reaches index 1. Its value equals `nums[0]` and `used[0]` is false, so it is skipped. Putting it first would only rebuild the same two permutations.

Index 2 puts 2 first and saves `[2, 1, 1]`. The result is 3 permutations with no repeats.

> **Note:** The check without the `!`, that is `used[i - 1]`, also gives the correct answer. It makes equal copies enter from right to left instead. It cuts branches much later though. On `[1, 1, 2]` it makes 12 calls against 9 for the `!used[i - 1]` version.

## 7. Heap's Algorithm

**Heap's algorithm** is another way to list all permutations. B. R. Heap published it in 1963. Each new permutation comes from the previous one by **exactly one swap**.

It works on the first `k` cells of the array. First it lists every order of the first k − 1 cells. Then it swaps one cell into the last position and does that again, k − 1 times in all. If k is even it swaps cell `i` with the last cell. If k is odd it always swaps cell 0 with the last cell.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

void heapPermute(vector<int>& nums, int k, vector<vector<int>>& result) {
    if (k == 1) {
        result.push_back(nums);
        return;
    }
    heapPermute(nums, k - 1, result);
    for (int i = 0; i < k - 1; i++) {
        int j = (k % 2 == 0) ? i : 0;
        swap(nums[j], nums[k - 1]);
        heapPermute(nums, k - 1, result);
    }
}

int main() {
    vector<int> nums = {1, 2, 3};
    vector<vector<int>> result;
    heapPermute(nums, (int)nums.size(), result);
    for (const auto& p : result) {
        cout << p[0] << " " << p[1] << " " << p[2] << "\n";
    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static void heapPermute(int[] nums, int k, List<List<Integer>> result) {
        if (k == 1) {
            List<Integer> copy = new ArrayList<>();
            for (int x : nums) copy.add(x);
            result.add(copy);
            return;
        }
        heapPermute(nums, k - 1, result);
        for (int i = 0; i < k - 1; i++) {
            int j = (k % 2 == 0) ? i : 0;
            int t = nums[j]; nums[j] = nums[k - 1]; nums[k - 1] = t;
            heapPermute(nums, k - 1, result);
        }
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3};
        List<List<Integer>> result = new ArrayList<>();
        heapPermute(nums, nums.length, result);
        for (List<Integer> p : result) {
            System.out.println(p.get(0) + " " + p.get(1) + " " + p.get(2));
        }
    }
}

```

**python**

```python
def heap_permute(nums, k, result):
    if k == 1:
        result.append(nums[:])
        return
    heap_permute(nums, k - 1, result)
    for i in range(k - 1):
        j = i if k % 2 == 0 else 0
        nums[j], nums[k - 1] = nums[k - 1], nums[j]
        heap_permute(nums, k - 1, result)


if __name__ == "__main__":
    nums = [1, 2, 3]
    result = []
    heap_permute(nums, len(nums), result)
    for p in result:
        print(" ".join(str(x) for x in p))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void HeapPermute(int[] nums, int k, List<List<int>> result)
    {
        if (k == 1)
        {
            result.Add(new List<int>(nums));
            return;
        }
        HeapPermute(nums, k - 1, result);
        for (int i = 0; i < k - 1; i++)
        {
            int j = (k % 2 == 0) ? i : 0;
            (nums[j], nums[k - 1]) = (nums[k - 1], nums[j]);
            HeapPermute(nums, k - 1, result);
        }
    }

    static void Main()
    {
        int[] nums = { 1, 2, 3 };
        var result = new List<List<int>>();
        HeapPermute(nums, nums.Length, result);
        foreach (var p in result)
        {
            Console.WriteLine(string.Join(" ", p));
        }
    }
}

```

**go**

```go
package main

import "fmt"

func heapPermute(nums []int, k int, result *[][]int) {
	if k == 1 {
		*result = append(*result, append([]int(nil), nums...))
		return
	}
	heapPermute(nums, k-1, result)
	for i := 0; i < k-1; i++ {
		j := 0
		if k%2 == 0 {
			j = i
		}
		nums[j], nums[k-1] = nums[k-1], nums[j]
		heapPermute(nums, k-1, result)
	}
}

func main() {
	nums := []int{1, 2, 3}
	result := [][]int{}
	heapPermute(nums, len(nums), &result)
	for _, p := range result {
		fmt.Println(p[0], p[1], p[2])
	}
}

```

On `[1, 2, 3]` it prints 1 2 3, 2 1 3, 3 1 2, 1 3 2, 2 3 1 and 3 2 1. Each line differs from the line before it in exactly two cells. It uses only 5 swaps for 6 permutations.

It is not faster in big O terms, since saving each permutation still costs O(n). Interviewers expect the backtracking template from this doc. That template also works for subsets and N Queens, while Heap's algorithm only lists permutations.

## 8. Code Implementation

`permute` returns all permutations with the used array method. `permuteSwap` does the same with in place swaps. `permuteUnique` sorts the input and skips duplicates. `main` runs all three on the examples from this doc and prints the count followed by each permutation.

C# uses PascalCase names such as `PermuteUnique`. Python uses snake_case names such as `permute_unique`. Go passes `result` as a pointer so the recursive calls can append to it.

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

void backtrack(vector<int>& nums, vector<int>& current, vector<bool>& used, vector<vector<int>>& result) {
    if (current.size() == nums.size()) {
        result.push_back(current);
        return;
    }
    for (int i = 0; i < (int)nums.size(); i++) {
        if (used[i]) continue;
        used[i] = true;
        current.push_back(nums[i]);
        backtrack(nums, current, used, result);
        current.pop_back();
        used[i] = false;
    }
}

vector<vector<int>> permute(vector<int>& nums) {
    vector<vector<int>> result;
    vector<int> current;
    vector<bool> used(nums.size(), false);
    backtrack(nums, current, used, result);
    return result;
}

void backtrackSwap(vector<int>& nums, int index, vector<vector<int>>& result) {
    if (index == (int)nums.size()) {
        result.push_back(nums);
        return;
    }
    for (int i = index; i < (int)nums.size(); i++) {
        swap(nums[index], nums[i]);
        backtrackSwap(nums, index + 1, result);
        swap(nums[index], nums[i]);
    }
}

vector<vector<int>> permuteSwap(vector<int>& nums) {
    vector<vector<int>> result;
    backtrackSwap(nums, 0, result);
    return result;
}

void backtrackUnique(vector<int>& nums, vector<int>& current, vector<bool>& used, vector<vector<int>>& result) {
    if (current.size() == nums.size()) {
        result.push_back(current);
        return;
    }
    for (int i = 0; i < (int)nums.size(); i++) {
        if (used[i]) continue;
        if (i > 0 && nums[i] == nums[i - 1] && !used[i - 1]) continue;
        used[i] = true;
        current.push_back(nums[i]);
        backtrackUnique(nums, current, used, result);
        current.pop_back();
        used[i] = false;
    }
}

vector<vector<int>> permuteUnique(vector<int>& nums) {
    sort(nums.begin(), nums.end());
    vector<vector<int>> result;
    vector<int> current;
    vector<bool> used(nums.size(), false);
    backtrackUnique(nums, current, used, result);
    return result;
}

void printAll(const string& name, const vector<vector<int>>& result) {
    cout << name << ": " << result.size() << "\n";
    for (const auto& p : result) {
        for (int i = 0; i < (int)p.size(); i++) {
            cout << p[i] << (i + 1 < (int)p.size() ? " " : "\n");
        }
    }
}

int main() {
    vector<int> nums = {1, 2, 3};
    printAll("used array", permute(nums));
    printAll("swap", permuteSwap(nums));
    vector<int> dup = {1, 1, 2};
    printAll("unique", permuteUnique(dup));
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static void backtrack(int[] nums, List<Integer> current, boolean[] used, List<List<Integer>> result) {
        if (current.size() == nums.length) {
            result.add(new ArrayList<>(current));
            return;
        }
        for (int i = 0; i < nums.length; i++) {
            if (used[i]) continue;
            used[i] = true;
            current.add(nums[i]);
            backtrack(nums, current, used, result);
            current.remove(current.size() - 1);
            used[i] = false;
        }
    }

    static List<List<Integer>> permute(int[] nums) {
        List<List<Integer>> result = new ArrayList<>();
        List<Integer> current = new ArrayList<>();
        boolean[] used = new boolean[nums.length];
        backtrack(nums, current, used, result);
        return result;
    }

    static void backtrackSwap(int[] nums, int index, List<List<Integer>> result) {
        if (index == nums.length) {
            List<Integer> copy = new ArrayList<>();
            for (int x : nums) copy.add(x);
            result.add(copy);
            return;
        }
        for (int i = index; i < nums.length; i++) {
            int temp = nums[index]; nums[index] = nums[i]; nums[i] = temp;
            backtrackSwap(nums, index + 1, result);
            temp = nums[index]; nums[index] = nums[i]; nums[i] = temp;
        }
    }

    static List<List<Integer>> permuteSwap(int[] nums) {
        List<List<Integer>> result = new ArrayList<>();
        backtrackSwap(nums, 0, result);
        return result;
    }

    static void backtrackUnique(int[] nums, List<Integer> current, boolean[] used, List<List<Integer>> result) {
        if (current.size() == nums.length) {
            result.add(new ArrayList<>(current));
            return;
        }
        for (int i = 0; i < nums.length; i++) {
            if (used[i]) continue;
            if (i > 0 && nums[i] == nums[i - 1] && !used[i - 1]) continue;
            used[i] = true;
            current.add(nums[i]);
            backtrackUnique(nums, current, used, result);
            current.remove(current.size() - 1);
            used[i] = false;
        }
    }

    static List<List<Integer>> permuteUnique(int[] nums) {
        Arrays.sort(nums);
        List<List<Integer>> result = new ArrayList<>();
        List<Integer> current = new ArrayList<>();
        boolean[] used = new boolean[nums.length];
        backtrackUnique(nums, current, used, result);
        return result;
    }

    static void printAll(String name, List<List<Integer>> result) {
        System.out.println(name + ": " + result.size());
        for (List<Integer> p : result) {
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < p.size(); i++) {
                if (i > 0) sb.append(' ');
                sb.append(p.get(i));
            }
            System.out.println(sb);
        }
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3};
        printAll("used array", permute(nums));
        printAll("swap", permuteSwap(nums));
        int[] dup = {1, 1, 2};
        printAll("unique", permuteUnique(dup));
    }
}

```

**python**

```python
def backtrack(nums, current, used, result):
    if len(current) == len(nums):
        result.append(current[:])
        return
    for i in range(len(nums)):
        if used[i]:
            continue
        used[i] = True
        current.append(nums[i])
        backtrack(nums, current, used, result)
        current.pop()
        used[i] = False


def permute(nums):
    result = []
    current = []
    used = [False] * len(nums)
    backtrack(nums, current, used, result)
    return result


def backtrack_swap(nums, index, result):
    if index == len(nums):
        result.append(nums[:])
        return
    for i in range(index, len(nums)):
        nums[index], nums[i] = nums[i], nums[index]
        backtrack_swap(nums, index + 1, result)
        nums[index], nums[i] = nums[i], nums[index]


def permute_swap(nums):
    result = []
    backtrack_swap(nums, 0, result)
    return result


def backtrack_unique(nums, current, used, result):
    if len(current) == len(nums):
        result.append(current[:])
        return
    for i in range(len(nums)):
        if used[i]:
            continue
        if i > 0 and nums[i] == nums[i - 1] and not used[i - 1]:
            continue
        used[i] = True
        current.append(nums[i])
        backtrack_unique(nums, current, used, result)
        current.pop()
        used[i] = False


def permute_unique(nums):
    nums.sort()
    result = []
    current = []
    used = [False] * len(nums)
    backtrack_unique(nums, current, used, result)
    return result


def print_all(name, result):
    print(name + ": " + str(len(result)))
    for p in result:
        print(" ".join(str(x) for x in p))


if __name__ == "__main__":
    nums = [1, 2, 3]
    print_all("used array", permute(nums))
    print_all("swap", permute_swap(nums))
    dup = [1, 1, 2]
    print_all("unique", permute_unique(dup))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Backtrack(int[] nums, List<int> current, bool[] used, List<List<int>> result)
    {
        if (current.Count == nums.Length)
        {
            result.Add(new List<int>(current));
            return;
        }
        for (int i = 0; i < nums.Length; i++)
        {
            if (used[i]) continue;
            used[i] = true;
            current.Add(nums[i]);
            Backtrack(nums, current, used, result);
            current.RemoveAt(current.Count - 1);
            used[i] = false;
        }
    }

    static List<List<int>> Permute(int[] nums)
    {
        var result = new List<List<int>>();
        var current = new List<int>();
        var used = new bool[nums.Length];
        Backtrack(nums, current, used, result);
        return result;
    }

    static void BacktrackSwap(int[] nums, int index, List<List<int>> result)
    {
        if (index == nums.Length)
        {
            result.Add(new List<int>(nums));
            return;
        }
        for (int i = index; i < nums.Length; i++)
        {
            (nums[index], nums[i]) = (nums[i], nums[index]);
            BacktrackSwap(nums, index + 1, result);
            (nums[index], nums[i]) = (nums[i], nums[index]);
        }
    }

    static List<List<int>> PermuteSwap(int[] nums)
    {
        var result = new List<List<int>>();
        BacktrackSwap(nums, 0, result);
        return result;
    }

    static void BacktrackUnique(int[] nums, List<int> current, bool[] used, List<List<int>> result)
    {
        if (current.Count == nums.Length)
        {
            result.Add(new List<int>(current));
            return;
        }
        for (int i = 0; i < nums.Length; i++)
        {
            if (used[i]) continue;
            if (i > 0 && nums[i] == nums[i - 1] && !used[i - 1]) continue;
            used[i] = true;
            current.Add(nums[i]);
            BacktrackUnique(nums, current, used, result);
            current.RemoveAt(current.Count - 1);
            used[i] = false;
        }
    }

    static List<List<int>> PermuteUnique(int[] nums)
    {
        Array.Sort(nums);
        var result = new List<List<int>>();
        var current = new List<int>();
        var used = new bool[nums.Length];
        BacktrackUnique(nums, current, used, result);
        return result;
    }

    static void PrintAll(string name, List<List<int>> result)
    {
        Console.WriteLine(name + ": " + result.Count);
        foreach (var p in result)
        {
            Console.WriteLine(string.Join(" ", p));
        }
    }

    static void Main()
    {
        int[] nums = { 1, 2, 3 };
        PrintAll("used array", Permute(nums));
        PrintAll("swap", PermuteSwap(nums));
        int[] dup = { 1, 1, 2 };
        PrintAll("unique", PermuteUnique(dup));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strings"
)

func backtrack(nums []int, current []int, used []bool, result *[][]int) {
	if len(current) == len(nums) {
		*result = append(*result, append([]int(nil), current...))
		return
	}
	for i := 0; i < len(nums); i++ {
		if used[i] {
			continue
		}
		used[i] = true
		current = append(current, nums[i])
		backtrack(nums, current, used, result)
		current = current[:len(current)-1]
		used[i] = false
	}
}

func permute(nums []int) [][]int {
	result := [][]int{}
	current := []int{}
	used := make([]bool, len(nums))
	backtrack(nums, current, used, &result)
	return result
}

func backtrackSwap(nums []int, index int, result *[][]int) {
	if index == len(nums) {
		*result = append(*result, append([]int(nil), nums...))
		return
	}
	for i := index; i < len(nums); i++ {
		nums[index], nums[i] = nums[i], nums[index]
		backtrackSwap(nums, index+1, result)
		nums[index], nums[i] = nums[i], nums[index]
	}
}

func permuteSwap(nums []int) [][]int {
	result := [][]int{}
	backtrackSwap(nums, 0, &result)
	return result
}

func backtrackUnique(nums []int, current []int, used []bool, result *[][]int) {
	if len(current) == len(nums) {
		*result = append(*result, append([]int(nil), current...))
		return
	}
	for i := 0; i < len(nums); i++ {
		if used[i] {
			continue
		}
		if i > 0 && nums[i] == nums[i-1] && !used[i-1] {
			continue
		}
		used[i] = true
		current = append(current, nums[i])
		backtrackUnique(nums, current, used, result)
		current = current[:len(current)-1]
		used[i] = false
	}
}

func permuteUnique(nums []int) [][]int {
	sort.Ints(nums)
	result := [][]int{}
	current := []int{}
	used := make([]bool, len(nums))
	backtrackUnique(nums, current, used, &result)
	return result
}

func printAll(name string, result [][]int) {
	fmt.Printf("%s: %d\n", name, len(result))
	for _, p := range result {
		parts := make([]string, len(p))
		for i, x := range p {
			parts[i] = fmt.Sprint(x)
		}
		fmt.Println(strings.Join(parts, " "))
	}
}

func main() {
	nums := []int{1, 2, 3}
	printAll("used array", permute(nums))
	printAll("swap", permuteSwap(nums))
	dup := []int{1, 1, 2}
	printAll("unique", permuteUnique(dup))
}

```

- The base case checks whether `current` is as long as `nums`. It saves a copy because `current` keeps changing afterwards.
- `if (used[i]) continue;` skips values that are already placed in the partial permutation.
- The lines around the recursive call are choose, explore and unchoose. The undo lines reverse the choose lines.
- In `backtrackSwap` the loop starts at `index` and not at 0. Cells before `index` are fixed and must not move.
- The second swap is the unchoose step. It puts the array back so the next candidate starts from the same order.
- `backtrackUnique` adds just the skip rule. It only works because `permuteUnique` sorts `nums` first.

The program prints 6 permutations for `permute` and for `permuteSwap`. It prints 3 for `[1, 1, 2]`, which matches the dry runs above.

## 9. Time and Space Complexity

There are n! permutations and each one has n values. Just writing out the answer takes n × n! steps. So no method can beat O(n × n!) when it must list them all.

| Approach | Time | Space | Why |
|---|---|---|---|
| Used array | O(n × n!) | O(n) | Fewer than e × n! calls and each one loops over n cells |
| In place swap | O(n × n!) | O(n) | n! leaves and each one copies n values |
| Duplicates with skip rule | O(n × n!) | O(n) | Worst case is when all values differ |
| Heap's algorithm | O(n × n!) | O(n) | n! − 1 swaps, but each copy costs O(n) |

Where does the extra n come from? Count the calls first. Depth k of the tree has n × (n − 1) × ... × (n − k + 1) calls. For n = 3 that is 1, 3, 6 and 6 calls, or 16 in total. In general the total stays below e × n! where e ≈ 2.718.

Each leaf copies n values into the result. Each call of the used array method also loops over all n cells. Both give O(n) work per call and O(n × n!) overall.

If you only need to count permutations, the swap method does O(n!) work because its loop shrinks as `index` grows. The used array method still costs O(n × n!) since every call scans all n cells.

The space column leaves out the output. The recursion goes n levels deep and `current` and `used` hold at most n values. So the extra space is O(n). The output itself needs O(n × n!).

n! grows very fast. At n = 10 there are already 3,628,800 permutations. That is why these problems keep n small. LeetCode 46 allows at most 6 numbers.

## 10. Common Mistakes

These are the bugs beginners hit most often with permutations.

- **Forgetting to unchoose.** Values stay marked as used and later branches find nothing free. On `[1, 2, 3]` you get only `[1, 2, 3]`. Fix: undo every change right after the recursive call.
- **Saving the list instead of a copy.** In Java, Python, C# and Go every saved entry points to the same list. At the end they all show the same contents. Fix: save `new ArrayList<>(current)`, `current[:]` or a fresh copy.
- **Using a start index like in combinations.** A start index never looks back at earlier values. On `[1, 2, 3]` it builds only `[1, 2, 3]` and misses the other five. Fix: loop over all n values and skip the used ones.
- **Skipping duplicates without sorting.** The skip rule only compares neighbours. On `[1, 2, 1]` the two 1s are not neighbours and every answer appears twice. Fix: sort first.
- **Forgetting to swap back.** The next candidate then starts from a changed array. On `[1, 2, 3]` you get 6 answers but only 4 different ones. Fix: repeat the same swap right after the recursive call.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for **all orders**, all arrangements or all ways to line up every item.
- Order matters, so `[1, 2]` and `[2, 1]` are different answers.
- Every item is used exactly once in each answer.
- The input is small, usually 10 items or fewer. The answer itself has n! entries.

![Decision chart. If order does not matter use subsets or combinations. If you do not need every arrangement use next permutation or sliding window. Otherwise use the used array or swap, or the sort and skip rule when values repeat](images/recursion-backtracking-permutations/12-when-to-use-110b3ec6.png)

*First ask whether order matters, then whether you need every arrangement.*

### Classic Problems

- Permutations, LeetCode 46 (used array or swap, the example above)
- Permutations II, LeetCode 47 (sort and skip rule, the duplicate example above)
- Beautiful Arrangement, LeetCode 526 (permutations with a rule checked at each slot)
- N Queens, LeetCode 51 (one queen per row, with used columns marked like the used array)

Two problems sound similar but need a different tool. **Next Permutation**, LeetCode 31, asks only for the next order and an O(n) scan from the right solves it. **Permutation in String**, LeetCode 567, asks only whether some order appears. A sliding window with letter counts solves it.

## 12. Key Takeaways

- A permutation is one ordering of all the items. n distinct items have n! permutations.
- Backtracking fills one slot per call. For each candidate it chooses, explores deeper and then unchooses.
- The used array method marks placed values. It never changes the input and gives sorted output for sorted input.
- The swap method moves candidates into place inside the array. It needs no extra arrays besides the O(n) recursion stack.
- For duplicate values sort first. Then skip `nums[i]` when it equals `nums[i - 1]` and `used[i - 1]` is false.
- Listing all permutations costs O(n × n!) time and O(n) extra space. No method can do better because the output alone is that big.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Permutations](https://leetcode.com/problems/permutations/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/permutations.md) |
| 2 | [Permutations II](https://leetcode.com/problems/permutations-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/permutations-ii.md) |
| 3 | [Letter Case Permutation](https://leetcode.com/problems/letter-case-permutation/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/letter-case-permutation.md) |
