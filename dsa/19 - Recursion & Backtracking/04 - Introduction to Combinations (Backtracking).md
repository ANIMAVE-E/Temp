# Introduction to Combinations (Backtracking)

*Recursion & Backtracking › Combinations*

> Learn how a forward only start index generates all combinations without duplicates, and how to prune branches that cannot reach the target size

Source: https://algorithmxlr8.io/dsa-topic/recursion-backtracking-combinations

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/recursion-backtracking-combinations-1882f8bc799147424747.mp4)

[![Video lesson](images/recursion-backtracking-combinations/video-poster.webp)](https://media.algorithmxlr8.io/dsa/recursion-backtracking-combinations-1882f8bc799147424747.mp4)

## Introduction

A **combination** is a group of items picked from a bigger set where **order does not matter**. Picking 1 and then 2 gives the same group as picking 2 and then 1. So {1, 2} is counted only once.

Think of ordering a pizza with 2 toppings out of paneer, onion, capsicum and corn. Paneer with onion is the same pizza as onion with paneer. The shop does not care which topping you said first.

Interviews ask for combinations all the time. You may need every group of size k, every set of numbers that adds up to a target, or every subset. All of them use the same small trick called the **start index**. By the end of this doc you will be able to write the backtracking code that lists every combination exactly once and cut away branches that can never finish.

![Array 1, 2, 3, 4 where 1 and 3 are picked and 2 and 4 are skipped, giving the combination 1, 3 out of 6 pairs](images/recursion-backtracking-combinations/01-overview-ea0e5d4d.png)

*Picking 1 and 3 from 1, 2, 3, 4 gives one of the 6 pairs.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `n = 4` and `k = 2`, list **every group of 2 numbers** taken from 1, 2, 3, 4. Order does not matter.

The answer is 6 groups: `[1, 2]`, `[1, 3]`, `[1, 4]`, `[2, 3]`, `[2, 4]` and `[3, 4]`. The number of ways to choose k items from n is written **C(n, k)** and read as "n choose k". Its formula is n! / (k! × (n − k)!). For our example C(4, 2) = 24 / (2 × 2) = 6.

### The Naive Way

A first idea is to build every **ordered** pair and then throw away the repeats. An ordered selection is called a **permutation**. From 4 numbers there are 4 × 3 = 12 ordered pairs.

But [1, 2] and [2, 1] are the same group. Every group of 2 shows up twice. So 6 of the 12 pairs are wasted and we also need a set to catch them.

![The ordered pairs 1, 2 and 2, 1 both point to the same group {1, 2}, which is counted once](images/recursion-backtracking-combinations/02-same-set-2a0554bc.png)

*Two orders of the same pick land on one group, so one of them is wasted work.*

|  | Permutations | Combinations |
|---|---|---|
| Does order matter | Yes. [1, 2] and [2, 1] differ | No. {1, 2} and {2, 1} are the same |
| Count for n = 4, k = 2 | 12 | 6 |
| What the search tracks | Which items are already used | How far into the array we have gone |
| Usual technique | Used array or swaps | Start index that only moves forward |

### Why the Naive Way Is Slow

Every group of size k can be written in k! orders. So the number of ordered picks is C(n, k) × k!. For k = 2 the waste is 2 times. For k = 10 each group is built 3,628,800 times and all but one copy is thrown away.

We want a search that builds each group **once** and never makes a repeat in the first place.

## 2. The Core Idea

Every group has exactly one way to be written with its indices in increasing order. The group {1, 2} has two orders. Only [1, 2] goes from left to right.

So we make one promise. After we pick the item at index `i`, the next item must come from index `i + 1` or later. We never look back. The first index we are allowed to look at is called the **start index**, or `start`.

![After picking 2 at index 1, index 0 is behind start and only 3 and 4 at indices 2 and 3 can follow](images/recursion-backtracking-combinations/03-core-idea-4e444cce.png)

*Once 2 is picked, the search can only move right. 1 can never come after 2.*

Why does this kill every duplicate? A repeat like [2, 1] needs 1 to come after 2. But 1 sits at index 0, which is behind `start` once 2 is picked. So [2, 1] can never be built. Only [1, 2] can.

Why do we not lose any group? Any group can be sorted by index. The search can always pick its items in that sorted order. So every group is built once and only once.

> 💡 **After picking index i, the next pick starts from i + 1.** Moving only forward builds each combination exactly once.

## 3. How It Works

We build the answer with **backtracking**. Backtracking builds an answer one choice at a time. After it has explored a choice fully, it undoes that choice and tries the next one.

The group we are building right now is a list called `current`. Finished groups go into a list called `result`. The numbers we pick from are in `nums`, which holds 1 to n.

### Choose Explore Unchoose

Inside the function a loop runs `i` from `start` to the last index. For each `i` it does three moves.

- **Choose**: add `nums[i]` to the end of `current`.
- **Explore**: call the same function with `start = i + 1`. That call fills the rest of the group.
- **Unchoose**: remove the last item from `current`. Now the next `i` starts from a clean list.

![Choose adds numsi, explore calls with i + 1, and unchoose removes the last item when the call returns](images/recursion-backtracking-combinations/04-choose-explore-unchoose-9d30d6d1.png)

*Every pick is undone after its call returns.*

### When to Stop

The **base case** is the check that ends a call. Here it is `current.size() == k`. The group is full, so we save a **copy** of `current` into `result` and return.

We must save a copy. The list `current` keeps changing as we unchoose. In Java, Python and C# saving the list itself makes every saved entry the same list. That list is empty when the search ends.

### The Recursion Tree

Every call is a node and every pick is an edge. This picture is called the **recursion tree**. The root is the first call with an empty list and `start = 0`. A **leaf** is a call that hits the base case.

> **Note:** Pass `i + 1` to the next call, not `start + 1`. The next pick must come after the item you just picked, not after where this loop began.

## 4. Step by Step Example

Let us run the search for `n = 4` and `k = 2`. So `nums = [1, 2, 3, 4]` at indices 0 to 3. This first run has no pruning yet. Pruning comes in the next section.

### The First Level

The first call has `current = []` and `start = 0`. Its loop tries `i` = 0, 1, 2 and 3. Each pick makes one child call with `start = i + 1`.

![Root call with empty list and start 0 has four children: 1 with start 1, 2 with start 2, 3 with start 3 and 4 with start 4](images/recursion-backtracking-combinations/05-tree-top-9a831ad6.png)

*The root tries each number as the first pick. The [4] branch has nothing left after it.*

### Pairs That Start With 1

The call with `current = [1]` has `start = 1`. It tries 2, 3 and 4. Each one fills the group to size 2, so each child records a pair and returns. After each return we unchoose and try the next.

![The call 1 with start 1 picks index 1, 2 and 3 and records 1, 2, 1, 3 and 1, 4](images/recursion-backtracking-combinations/06-branch-1-78f10324.png)

*Three pairs start with 1.*

### The Remaining Branches

Back at the root we unchoose 1 and pick 2. The call with `current = [2]` has `start = 2`. It can only try 3 and 4. So it records [2, 3] and [2, 4]. It never tries 1, so [2, 1] is never built.

Then [3] with `start = 3` records only [3, 4]. Last comes [4] with `start = 4`. There is no index 4 in the array. So its loop does not run and it records nothing.

![2 records 2, 3 and 2, 4, 3 records 3, 4, and 4 with start 4 has no index left](images/recursion-backtracking-combinations/07-branch-rest-f407d927.png)

*Later branches have fewer choices because start keeps moving right.*

### The Full Trace

| Step | Call | current | Loop picks | What happens | Pairs found |
|---|---|---|---|---|---|
| 1 | start = 0 | [ ] | i = 0 → 1 | choose 1, call with start = 1 | 0 |
| 2 | start = 1 | [1] | i = 1 → 2 | record [1, 2], unchoose 2 | 1 |
| 3 | start = 1 | [1] | i = 2 → 3 | record [1, 3], unchoose 3 | 2 |
| 4 | start = 1 | [1] | i = 3 → 4 | record [1, 4], unchoose 4 | 3 |
| 5 | start = 0 | [ ] | i = 1 → 2 | unchoose 1, choose 2, call with start = 2 | 3 |
| 6 | start = 2 | [2] | i = 2 → 3 | record [2, 3], unchoose 3 | 4 |
| 7 | start = 2 | [2] | i = 3 → 4 | record [2, 4], unchoose 4 | 5 |
| 8 | start = 0 | [ ] | i = 2 → 3 | unchoose 2, choose 3, call with start = 3 | 5 |
| 9 | start = 3 | [3] | i = 3 → 4 | record [3, 4], unchoose 4 | 6 |
| 10 | start = 0 | [ ] | i = 3 → 4 | unchoose 3, choose 4, call with start = 4 | 6 |
| 11 | start = 4 | [4] | none | loop is empty, return | 6 |

After step 11 we unchoose 4 and the root loop ends. The result is **`[1, 2]`, `[1, 3]`, `[1, 4]`, `[2, 3]`, `[2, 4]`, `[3, 4]`**. That is exactly C(4, 2) = 6 pairs with no repeats.

Count the calls. There is 1 root, 4 calls with one item and 6 leaves. That makes 11 calls. One of them, the [4] branch, did no useful work.

## 5. Pruning

**Pruning** means cutting off a branch of the recursion tree before we walk into it. We only cut a branch when we are sure it can never reach a full group.

The [4] branch is such a case. After picking 4 we still need 1 more number. But no number is left after 4. We can see this before making the call.

### The Check

Say `current` already has some items. We still need `remainingNeeded = k − current.size()` more. If we pick index `i`, the items from `i` to the end are `n − i` in number. The branch can only finish if `n − i ≥ remainingNeeded`.

Move the terms around and you get `i ≤ n − remainingNeeded`. So we simply stop the loop at that index. There is no extra `if` inside the loop.

![Decision: are the candidates left from i at least the number still needed? Yes means try numsi and recurse. No means stop the loop](images/recursion-backtracking-combinations/08-prune-check-4fa3afea.png)

*The loop goes on only while enough items remain to finish the group.*

### Pruning on Our Example

At the root `current` is empty, so `remainingNeeded = 2`. The loop runs while `i ≤ 4 − 2 = 2`. So it tries 1, 2 and 3 and never starts the [4] branch.

One level down `remainingNeeded = 1`. The bound is `i ≤ 4 − 1 = 3`, which is the last index anyway. So nothing more is cut there.

![At the root indices 0 to 2 can start a pair and index 3 with value 4 is pruned. The bound is 4 − 2 = 2 and calls drop from 11 to 10](images/recursion-backtracking-combinations/09-prune-top-6967c2ea.png)

*At the root only indices 0 to 2 can start a pair.*

Here the calls drop from 11 to 10. The saving is small because k is small. It grows huge when k is close to n. For n = 20 and k = 18 the plain search makes 1,048,555 calls. The pruned search makes only 1,330.

> 💡 **Loop only while i ≤ n − remainingNeeded.** A branch that cannot collect enough items is never entered.

The cut is safe. It only skips branches where fewer items remain than we need. Such a branch can never record a group, so the result stays the same.

## 6. Code Implementation

`combine(n, k)` returns every group of k numbers from 1 to n. It fills `nums` with 1 to n and calls `backtrack` with `start = 0`. `backtrack` is the choose, explore and unchoose loop from section 3 with the pruning bound from section 5. The `main` function runs our example and prints the 6 pairs and the total.

C# uses PascalCase names. Python uses snake_case and calls the bound variable `remaining_needed`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <numeric>
using namespace std;

void backtrack(vector<int>& nums, int start, int k, vector<int>& current, vector<vector<int>>& result) {
    if ((int)current.size() == k) {
        result.push_back(current);
        return;
    }
    int remainingNeeded = k - (int)current.size();
    for (int i = start; i <= (int)nums.size() - remainingNeeded; i++) {
        current.push_back(nums[i]);
        backtrack(nums, i + 1, k, current, result);
        current.pop_back();
    }
}

vector<vector<int>> combine(int n, int k) {
    vector<int> nums(n);
    iota(nums.begin(), nums.end(), 1);
    vector<vector<int>> result;
    vector<int> current;
    backtrack(nums, 0, k, current, result);
    return result;
}

int main() {
    vector<vector<int>> result = combine(4, 2);
    for (const vector<int>& combo : result) {
        cout << "[";
        for (int j = 0; j < (int)combo.size(); j++) {
            if (j > 0) cout << ", ";
            cout << combo[j];
        }
        cout << "]" << endl;
    }
    cout << "Total: " << result.size() << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static void backtrack(int[] nums, int start, int k, List<Integer> current, List<List<Integer>> result) {
        if (current.size() == k) {
            result.add(new ArrayList<>(current));
            return;
        }
        int remainingNeeded = k - current.size();
        for (int i = start; i <= nums.length - remainingNeeded; i++) {
            current.add(nums[i]);
            backtrack(nums, i + 1, k, current, result);
            current.remove(current.size() - 1);
        }
    }

    static List<List<Integer>> combine(int n, int k) {
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) {
            nums[i] = i + 1;
        }
        List<List<Integer>> result = new ArrayList<>();
        List<Integer> current = new ArrayList<>();
        backtrack(nums, 0, k, current, result);
        return result;
    }

    public static void main(String[] args) {
        List<List<Integer>> result = combine(4, 2);
        for (List<Integer> combo : result) {
            System.out.println(combo);
        }
        System.out.println("Total: " + result.size());
    }
}

```

**python**

```python
def backtrack(nums, start, k, current, result):
    if len(current) == k:
        result.append(current[:])
        return
    remaining_needed = k - len(current)
    for i in range(start, len(nums) - remaining_needed + 1):
        current.append(nums[i])
        backtrack(nums, i + 1, k, current, result)
        current.pop()


def combine(n, k):
    nums = list(range(1, n + 1))
    result = []
    current = []
    backtrack(nums, 0, k, current, result)
    return result


if __name__ == "__main__":
    result = combine(4, 2)
    for combo in result:
        print(combo)
    print("Total:", len(result))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Backtrack(int[] nums, int start, int k, List<int> current, List<List<int>> result)
    {
        if (current.Count == k)
        {
            result.Add(new List<int>(current));
            return;
        }
        int remainingNeeded = k - current.Count;
        for (int i = start; i <= nums.Length - remainingNeeded; i++)
        {
            current.Add(nums[i]);
            Backtrack(nums, i + 1, k, current, result);
            current.RemoveAt(current.Count - 1);
        }
    }

    static List<List<int>> Combine(int n, int k)
    {
        int[] nums = new int[n];
        for (int i = 0; i < n; i++)
        {
            nums[i] = i + 1;
        }
        List<List<int>> result = new List<List<int>>();
        List<int> current = new List<int>();
        Backtrack(nums, 0, k, current, result);
        return result;
    }

    static void Main()
    {
        List<List<int>> result = Combine(4, 2);
        foreach (List<int> combo in result)
        {
            Console.WriteLine("[" + string.Join(", ", combo) + "]");
        }
        Console.WriteLine("Total: " + result.Count);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func backtrack(nums []int, start int, k int, current []int, result *[][]int) {
	if len(current) == k {
		combo := make([]int, k)
		copy(combo, current)
		*result = append(*result, combo)
		return
	}
	remainingNeeded := k - len(current)
	for i := start; i <= len(nums)-remainingNeeded; i++ {
		current = append(current, nums[i])
		backtrack(nums, i+1, k, current, result)
		current = current[:len(current)-1]
	}
}

func combine(n int, k int) [][]int {
	nums := make([]int, n)
	for i := 0; i < n; i++ {
		nums[i] = i + 1
	}
	result := [][]int{}
	current := []int{}
	backtrack(nums, 0, k, current, &result)
	return result
}

func main() {
	result := combine(4, 2)
	for _, combo := range result {
		parts := make([]string, len(combo))
		for j, v := range combo {
			parts[j] = strconv.Itoa(v)
		}
		fmt.Println("[" + strings.Join(parts, ", ") + "]")
	}
	fmt.Println("Total:", len(result))
}

```

- The base case checks `current.size() == k` and saves a copy. C++ copies on `push_back`, Java and C# build a new list and Python uses `current[:]`. Go uses `copy` into a fresh slice.
- `remainingNeeded` is how many items the group still needs. The loop bound `i ≤ nums.length − remainingNeeded` is the pruning.
- In C++ the bound uses `(int)nums.size()`. `size()` is unsigned. Without the cast a k bigger than n would wrap around to a huge number and read past the array.
- `current.add(nums[i])` is the choose step. The recursive call passes `i + 1`, so the next pick always comes after this one.
- The line after the call removes the last item. That is the unchoose step. It puts `current` back the way it was before this pick.
- In `main`, `combine(4, 2)` prints `[1, 2]`, `[1, 3]`, `[1, 4]`, `[2, 3]`, `[2, 4]`, `[3, 4]` and then `Total: 6`. This matches the dry run. Remove the pruning bound and the output stays the same. Only the number of calls changes.

## 7. Combination Sum Variation

A close cousin swaps the fixed size k for a **target sum**. The task is to find every group of numbers that adds up to the target. The start index trick stays the same. Two things change.

|  | Plain Combinations | Combination Sum |
|---|---|---|
| When to record | current has k items | The sum left is exactly 0 |
| Can an item repeat | No. The call gets i + 1 | Often yes. The call gets i |
| When to prune | Too few items left to reach k | A candidate is bigger than the sum left (sorted input) |

Take `candidates = [2, 3, 6, 7]` and `target = 7`. Say we have picked 2 at index 0, so 5 is still needed. If the next call gets `i`, then 2 can be picked again. The search then finds [2, 2, 3] as well as [7].

If the next call gets `i + 1`, each number is used at most once. No group of different numbers here adds up to 7 except [7] alone.

![After picking 2 at index 0 with 5 left. Passing i lets 2 repeat and finds 2, 2, 3. Passing i + 1 finds only 7](images/recursion-backtracking-combinations/10-combination-sum-57c1aef7.png)

*Passing i or i + 1 decides whether a number may be reused.*

> **Note:** If the input has duplicate values and each may be used once, sort it first. Then skip `nums[i]` when `i > start` and it equals `nums[i − 1]`. This stops the same group from being built twice.

## 8. Bitmask Alternative

When n is small, about 20 or less, there is a way to list combinations without recursion. Every whole number from 0 to 2ⁿ − 1 can stand for one subset. This number is called a **mask**. If bit `i` of the mask is 1, the item at index `i` is in the subset.

For example mask 5 is 0101 in binary. Bits 0 and 2 are 1. So it picks the items at index 0 and 2, which are 1 and 3. We keep a mask only when it has exactly k bits set.

![Mask 5 is binary 0101. Bits 0 and 2 are 1, so 1 and 3 are taken while 2 and 4 are skipped, giving 1, 3](images/recursion-backtracking-combinations/11-bitmask-a58836cf.png)

*Each set bit picks one item.*

`combineBitmask(n, k)` goes through all masks and keeps the ones with k set bits. The `main` function runs it for n = 4 and k = 2.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<vector<int>> combineBitmask(int n, int k) {
    vector<vector<int>> result;
    for (int mask = 0; mask < (1 << n); mask++) {
        if (__builtin_popcount(mask) != k) {
            continue;
        }
        vector<int> current;
        for (int i = 0; i < n; i++) {
            if (mask & (1 << i)) {
                current.push_back(i + 1);
            }
        }
        result.push_back(current);
    }
    return result;
}

int main() {
    vector<vector<int>> result = combineBitmask(4, 2);
    for (const vector<int>& combo : result) {
        cout << "[";
        for (int j = 0; j < (int)combo.size(); j++) {
            if (j > 0) cout << ", ";
            cout << combo[j];
        }
        cout << "]" << endl;
    }
    cout << "Total: " << result.size() << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static List<List<Integer>> combineBitmask(int n, int k) {
        List<List<Integer>> result = new ArrayList<>();
        for (int mask = 0; mask < (1 << n); mask++) {
            if (Integer.bitCount(mask) != k) {
                continue;
            }
            List<Integer> current = new ArrayList<>();
            for (int i = 0; i < n; i++) {
                if ((mask & (1 << i)) != 0) {
                    current.add(i + 1);
                }
            }
            result.add(current);
        }
        return result;
    }

    public static void main(String[] args) {
        List<List<Integer>> result = combineBitmask(4, 2);
        for (List<Integer> combo : result) {
            System.out.println(combo);
        }
        System.out.println("Total: " + result.size());
    }
}

```

**python**

```python
def combine_bitmask(n, k):
    result = []
    for mask in range(1 << n):
        if bin(mask).count("1") != k:
            continue
        current = []
        for i in range(n):
            if mask & (1 << i):
                current.append(i + 1)
        result.append(current)
    return result


if __name__ == "__main__":
    result = combine_bitmask(4, 2)
    for combo in result:
        print(combo)
    print("Total:", len(result))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int CountBits(int mask)
    {
        int count = 0;
        while (mask != 0)
        {
            count += mask & 1;
            mask >>= 1;
        }
        return count;
    }

    static List<List<int>> CombineBitmask(int n, int k)
    {
        List<List<int>> result = new List<List<int>>();
        for (int mask = 0; mask < (1 << n); mask++)
        {
            if (CountBits(mask) != k)
            {
                continue;
            }
            List<int> current = new List<int>();
            for (int i = 0; i < n; i++)
            {
                if ((mask & (1 << i)) != 0)
                {
                    current.Add(i + 1);
                }
            }
            result.Add(current);
        }
        return result;
    }

    static void Main()
    {
        List<List<int>> result = CombineBitmask(4, 2);
        foreach (List<int> combo in result)
        {
            Console.WriteLine("[" + string.Join(", ", combo) + "]");
        }
        Console.WriteLine("Total: " + result.Count);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math/bits"
	"strconv"
	"strings"
)

func combineBitmask(n int, k int) [][]int {
	result := [][]int{}
	for mask := 0; mask < (1 << n); mask++ {
		if bits.OnesCount(uint(mask)) != k {
			continue
		}
		current := []int{}
		for i := 0; i < n; i++ {
			if mask&(1<<i) != 0 {
				current = append(current, i+1)
			}
		}
		result = append(result, current)
	}
	return result
}

func main() {
	result := combineBitmask(4, 2)
	for _, combo := range result {
		parts := make([]string, len(combo))
		for j, v := range combo {
			parts[j] = strconv.Itoa(v)
		}
		fmt.Println("[" + strings.Join(parts, ", ") + "]")
	}
	fmt.Println("Total:", len(result))
}

```

It prints the same 6 pairs but in a different order: `[1, 2]`, `[1, 3]`, `[2, 3]`, `[1, 4]`, `[2, 4]`, `[3, 4]`. They come from masks 3, 5, 6, 9, 10 and 12. Out of 16 masks only 6 are kept.

This scan always looks at all 2ⁿ masks and spends O(n) on each. Backtracking with pruning only visits branches that lead to an answer. So use the bitmask version for small n or to check your backtracking output on tiny inputs.

## 9. Time and Space Complexity

There are C(n, k) groups in the answer and copying one costs O(k). So any method needs at least O(k × C(n, k)) time just to write the output.

| Approach | Time | Space | Why |
|---|---|---|---|
| Ordered picks, then remove repeats | O(k × C(n, k) × k!) | O(k × C(n, k)) | Each group is built k! times. A set holds the unique ones |
| Start index, no pruning | O(2ⁿ + k × C(n, k)) | O(k) | Dead branches are still entered. Calls near 2ⁿ when k is close to n |
| Start index with pruning | O(k × C(n, k)) | O(k) | Every call lies on a path to a recorded group |
| Bitmask scan | O(2ⁿ × n) | O(k) | All 2ⁿ masks are checked bit by bit |

With pruning every call we make ends in at least one recorded group. Each group has a path of k + 1 calls from the root. So the number of calls is at most about k × C(n, k).

The extra space is O(k). The recursion is never deeper than k calls and `current` never holds more than k items. The output itself takes O(k × C(n, k)) space.

C(n, k) is largest when k is about n / 2. For example C(20, 10) = 184,756. So combination problems are only practical for small n.

## 10. Common Mistakes

These are the bugs beginners hit most often when they write combinations.

- **Passing start + 1 instead of i + 1.** For n = 4 and k = 2 this gives 12 groups such as [2, 2] and [3, 2]. Items repeat and reorders come back. Fix: the next call always gets the index you just picked plus 1.
- **Saving current instead of a copy.** In Java, Python and C# all saved groups then point to one list. It is empty when the search ends. In Go the saved slices share memory and get overwritten. Fix: save a new list made from `current`.
- **Forgetting to unchoose.** Without removing the last item, `current` keeps growing and later groups are wrong. Fix: remove the last item right after the recursive call returns.
- **Using a used array like in permutations.** A used array only stops one item from being picked twice. It still lets 2 come before 1. So [1, 2] and [2, 1] both appear. Fix: use a start index instead.
- **Off by one in the pruning bound.** Writing `i < n − remainingNeeded` drops valid groups. For n = 4 and k = 2 it returns only [1, 2], [1, 3] and [2, 3]. Fix: use ≤ and test on C(4, 2) to get all 6.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks you to **list all** groups, selections or sets. It does not ask for only a count.
- The **order does not matter**. [1, 2] and [2, 1] are the same answer.
- There is a fixed size k, a target sum or a rule that each item is used at most once.
- n is small, often 20 or less. The answer itself can be very large.

![Decision chart: if order matters use permutations. If not and size k is fixed use combinations. If there is a target sum use Combination Sum, otherwise use subsets](images/recursion-backtracking-combinations/12-when-to-use-f3051bf8.png)

*Ask these questions to pick the right backtracking pattern.*

### Classic Problems

- Combinations, LeetCode 77 (the example in this doc)
- Combination Sum, LeetCode 39 (items can repeat, so pass i)
- Combination Sum II, LeetCode 40 (each item once, skip equal neighbours)
- Combination Sum III, LeetCode 216 (k numbers from 1 to 9 with a target sum)
- Subsets, LeetCode 78 (record at every node, not only at size k)

## 12. Key Takeaways

- A combination is a group where order does not matter. There are C(n, k) = n! / (k! × (n − k)!) of them.
- Building ordered picks and removing repeats wastes k! copies of every group.
- The start index fixes this. After picking index i the next call starts at i + 1, so each group is built once in increasing order.
- Each step is choose, explore and unchoose. Save a copy of `current` when it reaches size k.
- Prune with the loop bound `i ≤ n − remainingNeeded`. For n = 20 and k = 18 it cuts the calls from 1,048,555 to 1,330.
- Passing `i` instead of `i + 1` lets an item repeat. That is the Combination Sum pattern.
- Time is O(k × C(n, k)) with pruning and the extra space is O(k).

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Combinations](https://leetcode.com/problems/combinations/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/combinations.md) |
| 2 | [Combination Sum](https://leetcode.com/problems/combination-sum/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/combination-sum.md) |
| 3 | [Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/combination-sum-ii.md) |
| 4 | [Subsets](https://leetcode.com/problems/subsets/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/subsets.md) |
