# Introduction to Backtracking

*Recursion & Backtracking › Backtracking*

Source: https://algorithmxlr8.io/dsa-topic/backtracking-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/backtracking-introduction-59cedb523498f84c03a7.mp4)

[![Video lesson](images/backtracking-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/backtracking-introduction-59cedb523498f84c03a7.mp4)

## Introduction

**Backtracking** is a way to solve problems by building an answer one choice at a time. When a choice leads to a dead end, you undo it and try the next choice.

Think of walking through a maze. At every junction you pick a path. If you hit a wall, you walk back to the last junction and try another path. You never restart from the entrance.

Interviews love this idea. Subsets and permutations use it. So do N-Queens, Sudoku and word search. They all share one small pattern, so once you learn it these problems start to look alike.

By the end of this doc you will be able to write a backtracking solution for any "list every way" problem and make it faster with pruning.

![A maze walk. From a junction the left path hits a dead end. You go back to the junction and the right path reaches the exit](images/backtracking-introduction/01-overview-2242194d.png)

*Hit a dead end, go back one step and try the next path.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `nums = [1, 2, 3]`, list every **subset**. A subset is any selection of the numbers. It can be empty or it can hold all of them.

Each number is either in or out. That gives 2 × 2 × 2 = 8 subsets: `[ ]`, `[1]`, `[2]`, `[3]`, `[1, 2]`, `[1, 3]`, `[2, 3]` and `[1, 2, 3]`.

Later we will solve a harder version. List every subset whose sum is exactly 3. The answer is `[1, 2]` and `[3]`.

### The Naive Way

For 3 numbers you could write 3 nested loops. But the array size changes from input to input. You cannot write a new number of loops for every input.

Another naive way is to build all 8 subsets first and then check each one.

| Subset | Sum | Sum is 3? |
|---|---|---|
| [ ] | 0 | no |
| [1] | 1 | no |
| [2] | 2 | no |
| [3] | 3 | **yes** |
| [1, 2] | 3 | **yes** |
| [1, 3] | 4 | no |
| [2, 3] | 5 | no |
| [1, 2, 3] | 6 | no |

![Build all 8 subsets, then sum each one and keep the two with sum 3: 1, 2 and 3](images/backtracking-introduction/02-naive-f1528186.png)

*The naive way builds all 8 subsets and keeps only 2.*

### Why the Naive Way Is Slow

An array of n numbers has 2ⁿ subsets. Building each one costs up to n steps. That is O(n × 2ⁿ) work even when only a few subsets are valid.

It also builds subsets that were hopeless early. Once we hold `[1, 3]` the sum is already 4. Adding more numbers can only make it bigger. The naive way still builds it fully and checks it. With 30 numbers that means more than a billion subsets.

## 2. The Core Idea

Do not build whole answers and then check them. Build one answer **one choice at a time** and check as you go.

The partial answer you are holding is called the **state**. In our code it is a list named `current`. Every step does three moves on it.

- **Choose**: add one option to the state.
- **Explore**: call the same function again to make the next choice.
- **Unchoose**: remove the option you added. The next option then starts from a clean state.

![Choose adds 1. Explore goes deeper. Unchoose removes 1. Then the next choice adds 2](images/backtracking-introduction/03-core-idea-aeef477b.png)

*After exploring with 1, remove it and try 2 from the same state.*

> 💡 **Choose, explore, unchoose.** Undo every change before you try the next option.

Why does this find every answer? All the choices together form a tree. The empty state is the root and each choice leads to a child. Every possible answer is a path from the root. The function tries every child of every node, so it walks every path exactly once.

Why is the undo needed? We use one shared `current` list for the whole search. Without the undo, the old choice would still sit in the list when we try the next branch. The answers would mix.

Sometimes a state already breaks a rule. Going deeper cannot fix it, so we return at once. This step back to the previous choice is the **backtrack** that gives the method its name.

## 3. Backtracking vs Plain Recursion

Backtracking is built on **recursion**, which means a function that calls itself on a smaller problem. But not every recursive function is backtracking.

### Plain Recursion Follows One Path

Take factorial. `factorial(5)` calls `factorial(4)`. That calls `factorial(3)` and the chain goes down to `factorial(0) = 1`.

![A straight chain of calls. f(5) calls f(4) and so on down to f(0), which returns 1](images/backtracking-introduction/04-plain-recursion-e90d21b7.png)

*Plain recursion is one straight chain with no choices.*

Each call makes one call and waits for it. The results multiply on the way back up: 1 × 1 × 2 × 3 × 4 × 5 = 120. There is no choice to make and nothing to undo.

### Backtracking Tries Many Paths

A backtracking call has several options. It loops over them. For each option it changes the shared state, recurses and then undoes the change.

| Point | Plain recursion | Backtracking |
|---|---|---|
| Calls per step | One | One per option |
| Shared state | None | One list that grows and shrinks |
| Undo step | Not needed | After every recursive call |
| Result | One value | All answers or one valid answer |
| Examples | Factorial, binary search | Subsets, N-Queens, Sudoku |

So backtracking is recursion with one extra habit. Change the state before the call and undo it after the call.

## 4. The Backtracking Template

Every backtracking function answers the same four questions. Once you can answer them for a problem, the code almost writes itself.

- **State**: what partial answer are we holding? For subsets it is `current`.
- **Choices**: what can we add next? For subsets it is any number after the last one we picked.
- **Goal**: when is the state a full answer worth saving? For permutations it is when no number is left.
- **Constraint**: which choices break a rule? For the sum problem it is any number that pushes the sum past 3.

![Decision flow. If the state is a full answer, save a copy and return. Otherwise check each choice. Skip an invalid choice. For a valid one choose, explore and unchoose. Then move to the next choice](images/backtracking-introduction/05-template-8258581d.png)

*The same checks run inside every backtracking function.*

### The Template in Order

- If the state is a full answer, save a **copy** of it. Return if nothing more can be added.
- Loop over every choice.
- Skip a choice that breaks a rule. Cutting off a branch like this is called **pruning**.
- Choose: add the choice to the state.
- Explore: call the function again for the next step.
- Unchoose: remove the choice from the state.

> **Note:** Always save a copy of the state, not the state itself. The list keeps changing after you save it. In C++ `push_back(current)` copies for you. In Java, Python, C# and Go you must make the copy yourself.

## 5. Step by Step Example

Let us run the subsets function on `nums = [1, 2, 3]`. Besides `current` it takes a number `start`. This is the first index we are still allowed to pick.

We only move forward from `start`. That stops us from building the same group twice in a new order, such as `[1, 2]` and `[2, 1]`.

Every call first saves a copy of `current`. Then `i` runs from `start` to the end. For each `i` it adds `nums[i]`, calls itself with `i + 1` and removes `nums[i]` again.

Here every state is a valid subset. So there is no separate goal check. We save at every call.

### Go Deep With 1

The first call has `start = 0` and saves `[ ]`. It adds 1 and calls itself with start 1. That call saves `[1]`. It adds 2 and the next call saves `[1, 2]`. That one adds 3 and saves `[1, 2, 3]`.

At `[1, 2, 3]` the start is 3. That is past the end. The loop does nothing and the call returns.

### Undo and Try 3

Back in the call for `[1, 2]` we pop 3. Its loop is done, so it returns and its caller pops 2. Now `current` is `[1]` again.

The loop in that call moves on to 3. It pushes 3 and the new call saves `[1, 3]`.

![current goes from 1, 2, 3 to 1, 2 by popping 3, then to 1 by popping 2, then to 1, 3 by pushing 3, which is saved](images/backtracking-introduction/07-subsets-undo-1985e421.png)

*Two pops take current back to [1]. One push builds [1, 3].*

### Start Again From 2 and 3

After `[1, 3]` returns we pop 3 and then pop 1. `current` is empty again. The first call now pushes 2 and saves `[2]`. Under it we get `[2, 3]`. Last it pushes 3 and saves `[3]`.

| Save order | current | start | Indices the loop tries |
|---|---|---|---|
| 1 | [ ] | 0 | 0, 1, 2 |
| 2 | [1] | 1 | 1, 2 |
| 3 | [1, 2] | 2 | 2 |
| 4 | [1, 2, 3] | 3 | none, returns |
| 5 | [1, 3] | 3 | none, returns |
| 6 | [2] | 2 | 2 |
| 7 | [2, 3] | 3 | none, returns |
| 8 | [3] | 3 | none, returns |

![Tree of subsets with the save order. The empty root comes 1st and 1 2nd. Then 1, 2 is 3rd and 1, 2, 3 is 4th. Then 1, 3 is 5th and 2 is 6th. Last come 2, 3 7th and 3 8th](images/backtracking-introduction/06-subsets-tree-d1bd1303.png)

*Every node of this tree is a subset. The labels give the order in which they are saved.*

All **8** subsets are saved, which matches 2³ = 8. The output order is `[ ]`, `[1]`, `[1, 2]`, `[1, 2, 3]`, `[1, 3]`, `[2]`, `[2, 3]` and `[3]`.

Notice the rhythm. Every push is matched later by exactly one pop. That keeps `current` correct for the next branch.

## 6. Permutations Example

A **permutation** is one ordering of all the numbers. `[1, 2, 3]` has 3! = 3 × 2 × 1 = 6 of them.

This time the state has two parts. `current` holds the numbers placed so far. `remaining` holds the numbers not used yet. The goal is reached when `remaining` is empty.

For each number in `remaining` we push it onto `current`. We recurse with a copy of `remaining` that leaves it out. Then we pop it from `current`.

### Build the First Ordering

Pick 1 and `remaining` becomes `[2, 3]`. Pick 2 and it becomes `[3]`. Pick 3 and it is empty. Save `[1, 2, 3]`.

### Undo and Pick 3 Second

Pop 3. That call has nothing else to try, so it returns. Pop 2 as well. Back at `[1]` the loop moves on to 3.

Now `current` is `[1, 3]` and `remaining` is `[2]`.

![current holds 1 and 3. remaining holds 2. The 2 was taken back and 3 was picked instead](images/backtracking-introduction/09-permutation-state-f21ac590.png)

*After the undo, 3 takes the second place and 2 is left over.*

Pick 2 and save `[1, 3, 2]`. Both orderings that start with 1 are done.

### The Other Starting Numbers

Pop back to the empty list. The same steps run with 2 first and then with 3 first. Each gives two more orderings.

![Permutation tree. From   pick 1, 2 or 3. Under 1 come 1, 2, 3 and 1, 3, 2. Under 2 come 2, 1, 3 and 2, 3, 1. Under 3 come 3, 1, 2 and 3, 2, 1](images/backtracking-introduction/08-permutations-tree-1d6aac07.png)

*Each path from the root to the bottom is one ordering.*

| Saved | First pick | Second pick | Third pick | Ordering |
|---|---|---|---|---|
| 1 | 1 | 2 | 3 | [1, 2, 3] |
| 2 | 1 | 3 | 2 | [1, 3, 2] |
| 3 | 2 | 1 | 3 | [2, 1, 3] |
| 4 | 2 | 3 | 1 | [2, 3, 1] |
| 5 | 3 | 1 | 2 | [3, 1, 2] |
| 6 | 3 | 2 | 1 | [3, 2, 1] |

There are 3 choices at the top, 2 under each and 1 under those. That is 3 × 2 × 1 = **6** orderings.

## 7. Pruning

So far every branch was useful. In most problems many branches can never reach an answer. **Pruning** means stopping a branch the moment you know it is hopeless.

Take the harder problem. List every subset of `[1, 2, 3]` whose sum is exactly `target = 3`. We carry a running `sum` of the numbers in `current`.

### Two Rules

- **Goal**: if `sum == target`, save a copy and return. All numbers are positive. Adding more can only overshoot.
- **Prune**: before adding `nums[i]`, check `sum + nums[i] > target`. If it is true, stop the loop with `break`. The array is sorted, so every later number is bigger and would overshoot too.

### Trace With Target 3

Start at `[ ]` with sum 0. Add 1 to get sum 1. Add 2 to get sum 3. That equals the target, so save `[1, 2]` and return.

Back at `[1]` the next number is 3. 1 + 3 = 4 is more than 3, so break. We never build `[1, 3]` or `[1, 2, 3]`.

Back at the root, add 2 to get sum 2. The next number is 3 and 2 + 3 = 5 is more than 3. Break again.

Finally add 3 at the root to get sum 3. Save `[3]`.

![Pruned tree. 1, 2 and 3 reach sum 3 and are saved. The branches 1 + 3 = 4 and 2 + 3 = 5 are cut](images/backtracking-introduction/10-pruning-tree-b44e429b.png)

*Two branches are cut before they are built.*

| State | sum | What happens |
|---|---|---|
| [ ] | 0 | try 1 |
| [1] | 1 | try 2 |
| [1, 2] | 3 | equals 3, save and return |
| [1] | 1 | 1 + 3 = 4 > 3, break |
| [2] | 2 | 2 + 3 = 5 > 3, break |
| [3] | 3 | equals 3, save and return |

Only **5** states were built: `[ ]`, `[1]`, `[1, 2]`, `[2]` and `[3]`. The naive way built all 8. On bigger inputs pruning often removes most of the tree.

> 💡 **Check before you recurse.** Every branch you cut early saves its whole subtree of work.

> **Note:** `break` is safe here only because the array is sorted and every number is positive. On unsorted input use `continue` to skip just that number. With negative numbers the sum can come down again, so this prune is wrong there.

## 8. Code Implementation

The program has three functions. `subsets` returns every subset. `permutations` returns every ordering. `subsetsWithSum` sorts a copy of the input and returns every subset whose sum equals `target` using pruning.

Each function calls a helper that does the backtracking. `main` runs all three on `[1, 2, 3]` with target 3 and prints the results.

C# uses PascalCase names. Python uses snake_case names and calls the running sum `total`, because `sum` is a built-in function there.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

void backtrackSubsets(vector<int>& nums, int start, vector<int>& current, vector<vector<int>>& result) {
    result.push_back(current);
    for (int i = start; i < (int)nums.size(); i++) {
        current.push_back(nums[i]);
        backtrackSubsets(nums, i + 1, current, result);
        current.pop_back();
    }
}

vector<vector<int>> subsets(vector<int>& nums) {
    vector<vector<int>> result;
    vector<int> current;
    backtrackSubsets(nums, 0, current, result);
    return result;
}

void backtrackPermutations(vector<int>& current, vector<int>& remaining, vector<vector<int>>& result) {
    if (remaining.empty()) {
        result.push_back(current);
        return;
    }
    for (int i = 0; i < (int)remaining.size(); i++) {
        current.push_back(remaining[i]);
        vector<int> nextRemaining = remaining;
        nextRemaining.erase(nextRemaining.begin() + i);
        backtrackPermutations(current, nextRemaining, result);
        current.pop_back();
    }
}

vector<vector<int>> permutations(vector<int>& nums) {
    vector<vector<int>> result;
    vector<int> current;
    backtrackPermutations(current, nums, result);
    return result;
}

void backtrackSum(vector<int>& nums, int target, int start, int sum, vector<int>& current, vector<vector<int>>& result) {
    if (sum == target) {
        result.push_back(current);
        return;
    }
    for (int i = start; i < (int)nums.size(); i++) {
        if (sum + nums[i] > target) break;
        current.push_back(nums[i]);
        backtrackSum(nums, target, i + 1, sum + nums[i], current, result);
        current.pop_back();
    }
}

vector<vector<int>> subsetsWithSum(vector<int> nums, int target) {
    sort(nums.begin(), nums.end());
    vector<vector<int>> result;
    vector<int> current;
    backtrackSum(nums, target, 0, 0, current, result);
    return result;
}

void printAll(const vector<vector<int>>& lists) {
    for (const auto& list : lists) {
        cout << "[";
        for (size_t i = 0; i < list.size(); i++) {
            if (i > 0) cout << ", ";
            cout << list[i];
        }
        cout << "]" << endl;
    }
}

int main() {
    vector<int> nums = {1, 2, 3};
    cout << "Subsets:" << endl;
    printAll(subsets(nums));
    cout << "Permutations:" << endl;
    printAll(permutations(nums));
    cout << "Subsets with sum 3:" << endl;
    printAll(subsetsWithSum(nums, 3));
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static void backtrackSubsets(int[] nums, int start, List<Integer> current, List<List<Integer>> result) {
        result.add(new ArrayList<>(current));
        for (int i = start; i < nums.length; i++) {
            current.add(nums[i]);
            backtrackSubsets(nums, i + 1, current, result);
            current.remove(current.size() - 1);
        }
    }

    static List<List<Integer>> subsets(int[] nums) {
        List<List<Integer>> result = new ArrayList<>();
        backtrackSubsets(nums, 0, new ArrayList<>(), result);
        return result;
    }

    static void backtrackPermutations(List<Integer> current, List<Integer> remaining, List<List<Integer>> result) {
        if (remaining.isEmpty()) {
            result.add(new ArrayList<>(current));
            return;
        }
        for (int i = 0; i < remaining.size(); i++) {
            current.add(remaining.get(i));
            List<Integer> nextRemaining = new ArrayList<>(remaining);
            nextRemaining.remove(i);
            backtrackPermutations(current, nextRemaining, result);
            current.remove(current.size() - 1);
        }
    }

    static List<List<Integer>> permutations(int[] nums) {
        List<Integer> remaining = new ArrayList<>();
        for (int x : nums) remaining.add(x);
        List<List<Integer>> result = new ArrayList<>();
        backtrackPermutations(new ArrayList<>(), remaining, result);
        return result;
    }

    static void backtrackSum(int[] nums, int target, int start, int sum, List<Integer> current, List<List<Integer>> result) {
        if (sum == target) {
            result.add(new ArrayList<>(current));
            return;
        }
        for (int i = start; i < nums.length; i++) {
            if (sum + nums[i] > target) break;
            current.add(nums[i]);
            backtrackSum(nums, target, i + 1, sum + nums[i], current, result);
            current.remove(current.size() - 1);
        }
    }

    static List<List<Integer>> subsetsWithSum(int[] nums, int target) {
        int[] sorted = nums.clone();
        Arrays.sort(sorted);
        List<List<Integer>> result = new ArrayList<>();
        backtrackSum(sorted, target, 0, 0, new ArrayList<>(), result);
        return result;
    }

    static void printAll(List<List<Integer>> lists) {
        for (List<Integer> list : lists) {
            System.out.println(list);
        }
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3};
        System.out.println("Subsets:");
        printAll(subsets(nums));
        System.out.println("Permutations:");
        printAll(permutations(nums));
        System.out.println("Subsets with sum 3:");
        printAll(subsetsWithSum(nums, 3));
    }
}
```

**python**

```python
def backtrack_subsets(nums, start, current, result):
    result.append(current[:])
    for i in range(start, len(nums)):
        current.append(nums[i])
        backtrack_subsets(nums, i + 1, current, result)
        current.pop()


def subsets(nums):
    result = []
    backtrack_subsets(nums, 0, [], result)
    return result


def backtrack_permutations(current, remaining, result):
    if not remaining:
        result.append(current[:])
        return
    for i in range(len(remaining)):
        current.append(remaining[i])
        next_remaining = remaining[:i] + remaining[i + 1:]
        backtrack_permutations(current, next_remaining, result)
        current.pop()


def permutations(nums):
    result = []
    backtrack_permutations([], list(nums), result)
    return result


def backtrack_sum(nums, target, start, total, current, result):
    if total == target:
        result.append(current[:])
        return
    for i in range(start, len(nums)):
        if total + nums[i] > target:
            break
        current.append(nums[i])
        backtrack_sum(nums, target, i + 1, total + nums[i], current, result)
        current.pop()


def subsets_with_sum(nums, target):
    result = []
    backtrack_sum(sorted(nums), target, 0, 0, [], result)
    return result


def print_all(lists):
    for item in lists:
        print(item)


if __name__ == "__main__":
    nums = [1, 2, 3]
    print("Subsets:")
    print_all(subsets(nums))
    print("Permutations:")
    print_all(permutations(nums))
    print("Subsets with sum 3:")
    print_all(subsets_with_sum(nums, 3))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void BacktrackSubsets(int[] nums, int start, List<int> current, List<List<int>> result)
    {
        result.Add(new List<int>(current));
        for (int i = start; i < nums.Length; i++)
        {
            current.Add(nums[i]);
            BacktrackSubsets(nums, i + 1, current, result);
            current.RemoveAt(current.Count - 1);
        }
    }

    static List<List<int>> Subsets(int[] nums)
    {
        var result = new List<List<int>>();
        BacktrackSubsets(nums, 0, new List<int>(), result);
        return result;
    }

    static void BacktrackPermutations(List<int> current, List<int> remaining, List<List<int>> result)
    {
        if (remaining.Count == 0)
        {
            result.Add(new List<int>(current));
            return;
        }
        for (int i = 0; i < remaining.Count; i++)
        {
            current.Add(remaining[i]);
            var nextRemaining = new List<int>(remaining);
            nextRemaining.RemoveAt(i);
            BacktrackPermutations(current, nextRemaining, result);
            current.RemoveAt(current.Count - 1);
        }
    }

    static List<List<int>> Permutations(int[] nums)
    {
        var result = new List<List<int>>();
        BacktrackPermutations(new List<int>(), new List<int>(nums), result);
        return result;
    }

    static void BacktrackSum(int[] nums, int target, int start, int sum, List<int> current, List<List<int>> result)
    {
        if (sum == target)
        {
            result.Add(new List<int>(current));
            return;
        }
        for (int i = start; i < nums.Length; i++)
        {
            if (sum + nums[i] > target) break;
            current.Add(nums[i]);
            BacktrackSum(nums, target, i + 1, sum + nums[i], current, result);
            current.RemoveAt(current.Count - 1);
        }
    }

    static List<List<int>> SubsetsWithSum(int[] nums, int target)
    {
        int[] sorted = (int[])nums.Clone();
        Array.Sort(sorted);
        var result = new List<List<int>>();
        BacktrackSum(sorted, target, 0, 0, new List<int>(), result);
        return result;
    }

    static void PrintAll(List<List<int>> lists)
    {
        foreach (var list in lists)
        {
            Console.WriteLine("[" + string.Join(", ", list) + "]");
        }
    }

    static void Main()
    {
        int[] nums = { 1, 2, 3 };
        Console.WriteLine("Subsets:");
        PrintAll(Subsets(nums));
        Console.WriteLine("Permutations:");
        PrintAll(Permutations(nums));
        Console.WriteLine("Subsets with sum 3:");
        PrintAll(SubsetsWithSum(nums, 3));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strconv"
	"strings"
)

func backtrackSubsets(nums []int, start int, current *[]int, result *[][]int) {
	*result = append(*result, append([]int{}, *current...))
	for i := start; i < len(nums); i++ {
		*current = append(*current, nums[i])
		backtrackSubsets(nums, i+1, current, result)
		*current = (*current)[:len(*current)-1]
	}
}

func subsets(nums []int) [][]int {
	result := [][]int{}
	current := []int{}
	backtrackSubsets(nums, 0, &current, &result)
	return result
}

func backtrackPermutations(current *[]int, remaining []int, result *[][]int) {
	if len(remaining) == 0 {
		*result = append(*result, append([]int{}, *current...))
		return
	}
	for i := 0; i < len(remaining); i++ {
		*current = append(*current, remaining[i])
		nextRemaining := append([]int{}, remaining[:i]...)
		nextRemaining = append(nextRemaining, remaining[i+1:]...)
		backtrackPermutations(current, nextRemaining, result)
		*current = (*current)[:len(*current)-1]
	}
}

func permutations(nums []int) [][]int {
	result := [][]int{}
	current := []int{}
	backtrackPermutations(&current, nums, &result)
	return result
}

func backtrackSum(nums []int, target, start, sum int, current *[]int, result *[][]int) {
	if sum == target {
		*result = append(*result, append([]int{}, *current...))
		return
	}
	for i := start; i < len(nums); i++ {
		if sum+nums[i] > target {
			break
		}
		*current = append(*current, nums[i])
		backtrackSum(nums, target, i+1, sum+nums[i], current, result)
		*current = (*current)[:len(*current)-1]
	}
}

func subsetsWithSum(nums []int, target int) [][]int {
	sorted := append([]int{}, nums...)
	sort.Ints(sorted)
	result := [][]int{}
	current := []int{}
	backtrackSum(sorted, target, 0, 0, &current, &result)
	return result
}

func printAll(lists [][]int) {
	for _, list := range lists {
		parts := make([]string, len(list))
		for i, x := range list {
			parts[i] = strconv.Itoa(x)
		}
		fmt.Println("[" + strings.Join(parts, ", ") + "]")
	}
}

func main() {
	nums := []int{1, 2, 3}
	fmt.Println("Subsets:")
	printAll(subsets(nums))
	fmt.Println("Permutations:")
	printAll(permutations(nums))
	fmt.Println("Subsets with sum 3:")
	printAll(subsetsWithSum(nums, 3))
}
```

- `backtrackSubsets` saves a copy of `current` first. Every state in this tree is a valid subset, so there is no goal check.
- Its loop starts at `start` and recurses with `i + 1`. A number is never picked twice and no group appears in two orders.
- The three lines in each loop body are choose, explore and unchoose. The pop runs after the recursive call returns. So `current` is back to what it was before the push.
- `backtrackPermutations` saves only when `remaining` is empty. It passes `nextRemaining`, a copy without the chosen number. The caller's `remaining` never changes and needs no undo.
- `backtrackSum` passes `sum + nums[i]` as a new argument. The caller still holds its own `sum`, so the sum is undone for free when the call returns.
- Every save makes a copy of `current`. C++ copies inside `push_back`. The other languages build a new list by hand.
- The output is the 8 subsets, then the 6 permutations, then `[1, 2]` and `[3]`. These match the dry runs above.

## 9. Time and Space Complexity

A backtracking run is a walk over the tree of choices. Its cost is the number of nodes in that tree times the work done at each node. Space below does not count the output list.

| Approach | Time | Space | Why |
|---|---|---|---|
| Subsets | O(n × 2ⁿ) | O(n) | 2ⁿ subsets, each copied in up to n steps |
| Permutations | O(n × n!) | O(n²) | n! orderings, and each level copies remaining |
| Subsets with sum, pruned | O(n × 2ⁿ) worst | O(n) | Pruning cuts branches but not the worst case |
| N-Queens | O(n!) | O(n) | n columns in the first row, fewer in each next row |
| Sudoku | O(9ᵐ) | O(m) | m empty cells, up to 9 digits each |

**Subsets.** The tree has 2ⁿ nodes and each one copies `current` into the answer. A copy costs up to n, so time is O(n × 2ⁿ). The recursion is at most n levels deep and `current` holds at most n numbers. So extra space is O(n).

**Permutations.** There are n! leaves and each saved ordering costs n to copy. The inner nodes add less than that, so time is O(n × n!). This version also copies `remaining` at every level. Up to n such copies sit on the stack at once, which is O(n²) space. A boolean `used` array instead of copies brings it down to O(n).

**Pruning.** It does not change the worst case. If nothing can be cut, the whole tree is still walked. In practice it is what makes N-Queens and Sudoku fast. A Sudoku with 50 empty cells has an upper bound of 9⁵⁰ tries, yet a pruned search usually solves it in milliseconds.

## 10. Common Mistakes

These are the bugs beginners hit most often with backtracking.

- **Forgetting to undo.** If you push a number but never pop it, the next branch starts with leftovers. Fix: put the pop right after the recursive call at the same level as the push.
- **Saving the live list instead of a copy.** In Java `result.add(current)` stores the same list object 8 times. At the end all 8 entries show its final state, which is empty. Fix: save a copy such as `current[:]` in Python or a new `ArrayList` in Java.
- **Recursing with the wrong index.** Passing `i` instead of `i + 1` lets the same number be picked again and again. The subsets search then never ends. Fix: pass `i + 1` when each number may be used only once.
- **A wrong goal check.** For permutations, saving before `remaining` is empty stores half built orderings. Fix: decide exactly when a state is complete and save only then.
- **Using break on unsorted input.** On `[2, 3, 1]` with target 3 the branch `[2]` sees 2 + 3 = 5 and breaks. It never tries 1 and misses `[2, 1]`. Fix: sort first, or use `continue` to skip only that number.
- **Checking rules too late.** Building a full answer and only then checking it throws away the gain. Fix: test each choice before you recurse, so dead branches are never built.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for **all** subsets, combinations, permutations or arrangements.
- It asks you to **place** items under rules, like queens on a board or digits in a grid.
- It asks whether **any** valid way exists, such as a path in a grid that spells a word.
- The input is small, often n ≤ 20. That hints that an exponential search is expected.
- The answer is built one piece at a time and a bad piece can be spotted before the answer is complete.

![Decision: if the problem asks for all ways or one valid way, and the answer is built one choice at a time, use backtracking. Otherwise try another pattern](images/backtracking-introduction/11-when-to-use-d346484c.png)

*Two questions decide whether backtracking fits.*

### Classic Problems

- Subsets, LeetCode 78 (the first example above)
- Permutations, LeetCode 46 (the second example above)
- Combination Sum, LeetCode 39 (a sum target with pruning)
- N-Queens, LeetCode 51 (placing items under rules)
- Word Search, LeetCode 79 (finding a path in a grid)

## 12. Key Takeaways

- Backtracking builds an answer one choice at a time. It undoes a choice when that branch is finished or hopeless.
- Every step is choose, explore and unchoose. The undo keeps the shared state correct for the next branch.
- The choices form a tree. Each answer is a path from the root, and the search walks every path that is not cut.
- Always save a copy of the state, never the live list.
- Pruning skips a choice before recursing into it. It keeps the same worst case but makes real searches much faster.
- Subsets cost O(n × 2ⁿ) and permutations cost O(n × n!). Expect exponential time and small inputs.
- Spot it when a question asks for all ways or any valid way to build or place something.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Generate Parentheses](https://leetcode.com/problems/generate-parentheses/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/generate-parentheses.md) |
| 2 | [Permutations](https://leetcode.com/problems/permutations/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/permutations.md) |
| 3 | [Subsets](https://leetcode.com/problems/subsets/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/subsets.md) |
| 4 | [Combination Sum](https://leetcode.com/problems/combination-sum/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/combination-sum.md) |
| 5 | [Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/combination-sum-ii.md) |
| 6 | [Letter Combinations of a Phone Number](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/letter-combinations-of-a-phone-number.md) |
| 7 | [Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/palindrome-partitioning.md) |
| 8 | [N-Queens](https://leetcode.com/problems/n-queens/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/n-queens.md) |
