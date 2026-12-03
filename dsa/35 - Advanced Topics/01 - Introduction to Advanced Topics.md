# Introduction to Advanced Topics

> A map of the advanced techniques and data structures, and how to approach them

Source: https://algorithmxlr8.io/dsa-topic/advanced-topics-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/advanced-topics-introduction-2086f2ecce0e7cfed3ec.mp4)

[![Video lesson](images/advanced-topics-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/advanced-topics-introduction-2086f2ecce0e7cfed3ec.mp4)

## Introduction

**Advanced topics** are a small set of techniques and data structures for problems where the usual tools give the right answer but are too slow or too rigid. This module has five of them.

Think of a cycle and a truck. A cycle is perfect for a trip to the market. To move a whole house you need a truck. The truck is not a better cycle. It is built for a load the cycle was never meant to carry.

Coding rounds sometimes ask for meet in the middle or a treap. System design rounds expect you to explain how a database index or a cache cluster works. That is where B+ trees and consistent hashing come in.

By the end of this doc you will know which advanced tool fits a problem and why it beats the basic way. You will also code meet in the middle from scratch.

![Advanced topics split into searching smarter with meet in the middle and structures for scale with consistent hashing, B-tree and B+ tree and treap](images/advanced-topics-introduction/01-overview-2dd96099.png)

*The five topics fall into two groups: one beats a time limit and one organises data.*

## 1. The Problem It Solves

Every topic in this module starts from a problem where the basic solution is correct but cannot keep up. Here are four of them with small numbers.

### Too Many Subsets

Given `nums = [3, 34, 4, 12, 5, 2]` and `target = 9`, is there a **subset** whose sum is exactly 9? A subset is any group of the numbers. It can hold none of them or all of them.

The naive way tries every subset. Each number is either in or out, so 6 numbers give 2⁶ = 64 subsets. That is fine here. With 40 numbers it becomes 2⁴⁰ subsets. That is about 1.1 trillion, far too many to check in time.

### Too Many Disk Reads

A database keeps 1,000,000 rows on disk and must find one row by its id. A balanced binary search tree over the ids is about 20 levels deep, because 2²⁰ is just over a million.

Reading one tree node from disk is slow. It is often thousands of times slower than reading memory. So 20 levels means 20 slow reads for every lookup.

### Too Many Moved Keys

A cache spreads keys over 3 servers with `server = key % 3`. When traffic grows we add a fourth server and the rule becomes `key % 4`.

Take six keys: 6, 25, 50, 64, 81 and 95. With % 3 they go to servers 0, 1, 2, 1, 0 and 2. With % 4 they go to 2, 1, 2, 0, 1 and 3. Four of the six keys change server, so their cached copies are lost.

### A Tree That Turns Into a Chain

Insert 20, 30, 50 and 70 in that order into a plain binary search tree. Each key is bigger than the one before, so each goes to the right. The tree becomes a chain of 4 levels and search costs O(n).

AVL and red black trees fix this with rotation rules. They work, but they are long and easy to get wrong in an interview.

| Problem | Naive way | Cost | Advanced fix |
|---|---|---|---|
| Subset sum with n = 40 | Try every subset | 2⁴⁰ ≈ 1.1 trillion | Meet in the middle |
| Find a row on disk | Balanced binary search tree | About 20 disk reads | B-tree or B+ tree |
| Add a cache server | `key % N` | Most keys move | Consistent hashing |
| Sorted inserts into a BST | Plain BST | A chain with O(n) search | Treap |

![Subset sum with 40 numbers. Brute force checks 2 to the power 40, about 1.1 trillion subsets. Meet in the middle uses two halves of 20 and builds about 2.1 million sums](images/advanced-topics-introduction/02-naive-wall-593a7f73.png)

*Same problem, same answer: brute force is far too slow and meet in the middle is fast.*

In every case the basic way gives the right answer. It just cannot meet the limit on time, disk reads or moved data.

## 2. The Core Idea

Look at the four fixes again. None of them is a brand new idea. Each one takes a tool you already know and adds **one twist** that removes the exact bottleneck.

| Topic | Built on | The one twist | What it saves |
|---|---|---|---|
| Meet in the middle | Brute force | Split the input into two halves | 2ⁿ becomes about 2 × 2^(n/2) |
| B-tree | Binary search tree | Many keys in each node | Far fewer levels and disk reads |
| B+ tree | B-tree | All keys in linked leaves | Fast range scans |
| Consistent hashing | Hashing | Keys and servers on a ring | Only nearby keys move |
| Treap | BST and heap | A random priority in each node | Balanced on average |

![A basic tool you know hits a limit. Adding one twist removes the limit and gives the advanced topic](images/advanced-topics-introduction/03-core-idea-052498a7.png)

*An advanced topic is a basic tool plus one twist.*

> 💡 **Every advanced topic is a basic idea you know plus one twist that removes the bottleneck.** Learn the twist and the rest follows.

Why does one twist give such a big gain? The bottleneck is usually one number: how many subsets, how many levels or how many moved keys. The twist attacks that number directly.

Halving an exponent or turning 20 levels into 3 is a far bigger win than any small speed up of the code. That is why these topics feel like magic the first time you see them.

So when you meet a new advanced topic, ask two questions. Which basic tool is it built on? What is the one twist?

## 3. The Five Topics at a Glance

The five topics fall into two groups. One group beats a time limit. The other decides how data is stored or spread so that each operation touches very little of it.

| Group | Topics | The pressure it handles |
|---|---|---|
| Searching smarter | Meet in the middle | Exponential time with n around 40 |
| Structures for scale | B-tree and B+ tree | Sorted data on disk |
| Structures for scale | Consistent hashing | Keys on servers that join and leave |
| Structures for scale | Treap | A balanced BST that is short to code |

When a problem feels stuck, first ask which group it belongs to. Is the pain about time, or about how data is stored and spread?

The next four sections take one topic each. You will see the twist on a tiny example, so the full topic later feels familiar.

## 4. Meet in the Middle

**Meet in the middle** is for exponential problems that are a little too big for brute force. It splits the input into two halves and lists every partial answer for each half. Then it joins the two lists.

Take the subset sum problem from section 1. Split `nums` into a left half 3, 34, 4 and a right half 12, 5, 2.

![Array 3, 34, 4, 12, 5, 2. Indices 0 to 2 form the left half and indices 3 to 5 form the right half. 8 plus 8 gives 16 sums instead of 64 subsets](images/advanced-topics-introduction/04-mitm-split-878fd5e4.png)

*Split the six numbers into two halves of three.*

Any subset of all six numbers is a subset of the left half joined with a subset of the right half. So its sum is a left sum plus a right sum. We need a left sum `s` and a right sum equal to `target − s`.

### Why It Is So Much Faster

Each half has 3 numbers, so each half has 2³ = 8 subset sums. That is 16 sums in total instead of 64 subsets.

The gain grows fast. For n = 40 each half has 20 numbers and 2²⁰ = 1,048,576 sums. Two halves give about 2.1 million sums instead of 1.1 trillion subsets.

To join the halves quickly, sort the right sums once. Then binary search the sorted list for `target − s` for every left sum. **Binary search** finds a value in a sorted list in O(log n) steps by halving the search range each time.

> 💡 **Split the input and list the sums of both halves. Sort one list and binary search it for each partner.** The exponent drops from n to n/2.

> **Note:** Meet in the middle trades memory for time. It stores 2^(n/2) sums for one half. For n = 40 that is about a million numbers in memory.

## 5. Consistent Hashing

**Consistent hashing** spreads keys over servers so that adding or removing a server moves only a few keys. Distributed caches and databases use it.

Picture a **ring** of positions from 0 to 99 that wraps around. After 99 comes 0 again. Each server gets a position on the ring by hashing its name. Each key gets a position the same way.

A key belongs to the first server you reach when you walk clockwise from the key. In our example server A sits at 10, B at 40 and C at 70. To keep it simple, each key number is its own position.

| Key | Walk clockwise to | Server |
|---|---|---|
| 6 | 10 | A |
| 25 | 40 | B |
| 50 | 70 | C |
| 64 | 70 | C |
| 81 | past 99, then 10 | A |
| 95 | past 99, then 10 | A |

![Ring with server A at 10, B at 40 and C at 70 linked clockwise. A owns keys 81, 95 and 6. B owns key 25. C owns keys 50 and 64](images/advanced-topics-introduction/05-ring-11d6be61.png)

*Each key goes to the next server clockwise. Keys after 70 wrap round to A.*

### Adding a Server

Now add server D at position 55. Only keys between 40 and 55 reach D first. Key 50 is the only such key, so it moves from C to D. The other five keys keep their server.

![Server D is added at 55 between B at 40 and C at 70. Key 50 moves from C to D. Key 64 stays on C and key 25 stays on B](images/advanced-topics-introduction/06-ring-add-0a730dc0.png)

*Adding D moves only key 50. Every other key stays where it was.*

That is 1 key moved out of 6. With `key % N` it was 4 out of 6. In general, adding one server to S servers moves only about 1/(S + 1) of the keys. The modulo rule moves most of them.

> 💡 **A key moves only if the new server lands between it and its old server.** Everything else on the ring stays put.

> **Note:** With only a few servers the gaps on the ring can be very uneven. Real systems give each server many **virtual nodes**. These are extra positions on the ring for the same server, and they even out the load.

## 6. B-Tree and B+ Tree

A **B-tree** is a self balancing search tree where each node holds many sorted keys and has many children. A node with k keys has k + 1 children. Each child holds the keys that fall between two neighbouring keys of its parent.

Here is a small B-tree with 8 keys. The root holds 20 and 40. Keys below 20 go left. Keys between 20 and 40 go to the middle. Keys above 40 go right.

![B-tree root 20 and 40 with three children 5 and 10, 25 and 30, 45 and 50. The search for 30 goes to the middle child in 2 node reads](images/advanced-topics-introduction/07-btree-b43fd809.png)

*Search 30: read the root, then the middle child. Two node reads.*

To search 30, read the root. 30 is between 20 and 40, so go to the middle child. Read it and find 30. That took 2 node reads. A balanced binary search tree with 8 keys has 4 levels and can need 4 reads.

### Why Wide Nodes Win on Disk

A disk reads data in blocks of a few kilobytes. One block can hold a node with hundreds of keys. Reading it costs about the same as reading one key, so a wide node gives many comparisons for the price of one slow read.

Suppose each node has up to 101 children and so up to 100 keys. Three levels can then hold up to 101 × 101 × 101 − 1 = 1,030,300 keys. Real nodes are not always full, so an index over a million rows is 3 or 4 levels deep. Compare that with about 20 levels in a balanced binary search tree.

When a node gets too full it **splits** into two and pushes its middle key up to the parent. When it gets too empty it **merges** with a neighbour. This keeps every leaf at the same depth, so the tree stays balanced.

### The B+ Tree Twist

A **B+ tree** is a B-tree with two changes. All keys and records live in the leaves, and the upper nodes only hold copies of keys as signposts. Also each leaf links to the next leaf in sorted order.

![B+ tree index node 20, 30, 45 above four linked leaves 5 and 10, 20 and 25, 30 and 40, 45 and 50. The range query visits leaves 20 and 25 and 30 and 40, then stops at 45 and 50](images/advanced-topics-introduction/08-bplus-21c7b475.png)

*Range 22 to 42: go down once, then walk the linked leaves until a key passes 42.*

Take the range query *all keys from 22 to 42*. Go down once to the leaf 20 | 25, where 22 would sit. Walk right along the links and collect 25, then 30 and 40. The next leaf starts with 45. That is past 42, so we stop.

The answer is 25, 30 and 40. It took one descent and then a short walk along the leaves. This is why most relational databases use B+ trees for their indexes.

> 💡 **Wide nodes mean few levels, and few levels mean few slow disk reads.** Linked leaves then make range queries a simple walk.

## 7. Treap

A **treap** is a binary search tree where each node also gets a random number called its **priority**. The name joins the words tree and heap.

It follows two rules at once. By key it is a binary search tree, with smaller keys on the left and bigger keys on the right. By priority it is a **max heap**, so every parent has a higher priority than its children.

Insert 20, 30, 50 and 70 again, the same order that made a plain BST a chain. Say the random priorities come out as 2, 7, 9 and 4.

Key 50 has the highest priority, 9, so it must be the root. Keys 20 and 30 are smaller than 50, so they go to its left. Key 70 goes to its right.

Between 20 and 30, key 30 has the higher priority. So 30 is the left child of 50 and 20 sits below 30 on its left.

![Treap with root key 50 priority 9. Left child key 30 priority 7 with left child key 20 priority 2. Right child key 70 priority 4](images/advanced-topics-introduction/09-treap-762760fb.png)

*Keys follow BST order and priorities follow max heap order. The tree has 3 levels, not 4.*

The tree has 3 levels instead of 4. Its shape depends only on the random priorities and not on the insert order. So the expected height is O(log n) for any input.

Search, insert and delete all take O(log n) expected time. Treaps are popular in contests because they are short to code.

Two helper functions do most of the work. **Split** cuts a treap into one treap of smaller keys and one of the rest. **Merge** joins two treaps back when every key in the first is smaller than every key in the second.

> 💡 **Random priorities give the tree a random shape, and a random shape is balanced on average.**

## 8. A Suggested Learning Path

You can learn these in any order, but this path builds from what you know best to the most specialised.

![Learning path in five steps. Meet in the middle comes first and treap second. Then B-tree and B+ tree, and consistent hashing last](images/advanced-topics-introduction/10-learning-path-a88eda30.png)

*Start with the topic closest to what you know and move to the most specialised.*

- Meet in the middle first. It only needs brute force and binary search.
- Treap next. It mixes a binary search tree with a heap.
- B-tree and then B+ tree. They widen search trees for data on disk.
- Consistent hashing last. It takes hashing into systems with many servers.

Each step leans on the one before. Feel free to jump ahead when a problem needs a topic right away.

## 9. Step by Step Example

Let us run meet in the middle on `nums = [3, 34, 4, 12, 5, 2]` with `target = 9`. Then we run it again with `target = 30`, where the answer is no.

### Split the Array

`mid = 6 / 2 = 3`. The left half is 3, 34, 4 and the right half is 12, 5, 2.

### List All Left Sums

`allSubsetSums` starts with the list [0], which is the sum of the empty subset. For each number x it copies every sum already in the list and adds x to the copy.

| Number added | New sums | sumsLeft |
|---|---|---|
| start | none | 0 |
| 3 | 0 + 3 | 0, 3 |
| 34 | 0 + 34, 3 + 34 | 0, 3, 34, 37 |
| 4 | 0 + 4, 3 + 4, 34 + 4, 37 + 4 | 0, 3, 34, 37, 4, 7, 38, 41 |

### List and Sort the Right Sums

The same steps on 12, 5, 2 give 0, 12, 5, 17, 2, 14, 7, 19. Sorting them gives `sumsRight = [0, 2, 5, 7, 12, 14, 17, 19]`.

![Left half 3, 34, 4 gives sumsLeft 0, 3, 34, 37, 4, 7, 38, 41. Right half 12, 5, 2 gives sumsRight sorted 0, 2, 5, 7, 12, 14, 17, 19](images/advanced-topics-introduction/11-mitm-sums-b2af3d24.png)

*Eight sums for each half. Only the right list is sorted.*

### Search for Each Partner

Now walk through `sumsLeft` in order. For each left sum `s` compute `need = target − s` and binary search for it in `sumsRight`.

| Left sum s | need = 9 − s | In sumsRight? |
|---|---|---|
| 0 | 9 | no |
| 3 | 6 | no |
| 34 | −25 | no |
| 37 | −28 | no |
| 4 | 5 | **yes** |

![Left sum 4 needs 9 minus 4 which is 5. Binary search finds 5 in the right list, so 4 plus 5 equals 9](images/advanced-topics-introduction/12-mitm-match-c6a226a7.png)

*At s = 4 the partner 5 is found and the search stops.*

At `s = 4` we need 5, and 5 is in the right list. Left sum 4 comes from the subset {4} and right sum 5 from the subset {5}. So 4 + 5 = 9 and the function returns **true**.

### A Target With No Answer

With `target = 30` the needs are 30, 27, −4, −7, 26, 23, −8 and −11. None of them is in `sumsRight`, so the function returns **false**.

We built 16 sums and did at most 8 binary searches of about 3 steps each. Brute force would look at all 64 subsets.

## 10. Code Implementation

`allSubsetSums` returns every subset sum of one half. `subsetSumExists` splits `nums` and builds both lists. Then it sorts the right list and binary searches a partner for each left sum. `main` runs the two targets from the dry run and prints true and false.

C# uses PascalCase names. Python uses snake_case names such as `all_subset_sums` and `sums_left`. Sums are 64 bit integers because the sum of many large numbers can pass the 32 bit limit.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

vector<long long> allSubsetSums(const vector<long long>& half) {
    vector<long long> sums = {0};
    for (long long x : half) {
        int size = sums.size();
        for (int i = 0; i < size; i++) {
            sums.push_back(sums[i] + x);
        }
    }
    return sums;
}

bool subsetSumExists(const vector<long long>& nums, long long target) {
    int mid = nums.size() / 2;
    vector<long long> left(nums.begin(), nums.begin() + mid);
    vector<long long> right(nums.begin() + mid, nums.end());
    vector<long long> sumsLeft = allSubsetSums(left);
    vector<long long> sumsRight = allSubsetSums(right);
    sort(sumsRight.begin(), sumsRight.end());
    for (long long s : sumsLeft) {
        long long need = target - s;
        if (binary_search(sumsRight.begin(), sumsRight.end(), need)) {
            return true;
        }
    }
    return false;
}

int main() {
    vector<long long> nums = {3, 34, 4, 12, 5, 2};
    cout << "target 9: " << (subsetSumExists(nums, 9) ? "true" : "false") << endl;
    cout << "target 30: " << (subsetSumExists(nums, 30) ? "true" : "false") << endl;
    return 0;
}

```

**java**

```java
import java.util.Arrays;

public class Main {
    static long[] allSubsetSums(long[] half) {
        long[] sums = new long[1 << half.length];
        int size = 1;
        for (long x : half) {
            for (int i = 0; i < size; i++) {
                sums[size + i] = sums[i] + x;
            }
            size *= 2;
        }
        return sums;
    }

    static boolean subsetSumExists(long[] nums, long target) {
        int mid = nums.length / 2;
        long[] left = Arrays.copyOfRange(nums, 0, mid);
        long[] right = Arrays.copyOfRange(nums, mid, nums.length);
        long[] sumsLeft = allSubsetSums(left);
        long[] sumsRight = allSubsetSums(right);
        Arrays.sort(sumsRight);
        for (long s : sumsLeft) {
            long need = target - s;
            if (Arrays.binarySearch(sumsRight, need) >= 0) {
                return true;
            }
        }
        return false;
    }

    public static void main(String[] args) {
        long[] nums = {3, 34, 4, 12, 5, 2};
        System.out.println("target 9: " + subsetSumExists(nums, 9));
        System.out.println("target 30: " + subsetSumExists(nums, 30));
    }
}

```

**python**

```python
import bisect


def all_subset_sums(half):
    sums = [0]
    for x in half:
        sums += [s + x for s in sums]
    return sums


def subset_sum_exists(nums, target):
    mid = len(nums) // 2
    left = nums[:mid]
    right = nums[mid:]
    sums_left = all_subset_sums(left)
    sums_right = sorted(all_subset_sums(right))
    for s in sums_left:
        need = target - s
        idx = bisect.bisect_left(sums_right, need)
        if idx < len(sums_right) and sums_right[idx] == need:
            return True
    return False


if __name__ == "__main__":
    nums = [3, 34, 4, 12, 5, 2]
    print("target 9:", "true" if subset_sum_exists(nums, 9) else "false")
    print("target 30:", "true" if subset_sum_exists(nums, 30) else "false")

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static List<long> AllSubsetSums(long[] half)
    {
        List<long> sums = new List<long> { 0 };
        foreach (long x in half)
        {
            int size = sums.Count;
            for (int i = 0; i < size; i++)
            {
                sums.Add(sums[i] + x);
            }
        }
        return sums;
    }

    static bool SubsetSumExists(long[] nums, long target)
    {
        int mid = nums.Length / 2;
        long[] left = nums[..mid];
        long[] right = nums[mid..];
        List<long> sumsLeft = AllSubsetSums(left);
        List<long> sumsRight = AllSubsetSums(right);
        sumsRight.Sort();
        foreach (long s in sumsLeft)
        {
            long need = target - s;
            if (sumsRight.BinarySearch(need) >= 0)
            {
                return true;
            }
        }
        return false;
    }

    static void Main()
    {
        long[] nums = { 3, 34, 4, 12, 5, 2 };
        Console.WriteLine("target 9: " + (SubsetSumExists(nums, 9) ? "true" : "false"));
        Console.WriteLine("target 30: " + (SubsetSumExists(nums, 30) ? "true" : "false"));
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

func allSubsetSums(half []int64) []int64 {
	sums := []int64{0}
	for _, x := range half {
		size := len(sums)
		for i := 0; i < size; i++ {
			sums = append(sums, sums[i]+x)
		}
	}
	return sums
}

func subsetSumExists(nums []int64, target int64) bool {
	mid := len(nums) / 2
	left := nums[:mid]
	right := nums[mid:]
	sumsLeft := allSubsetSums(left)
	sumsRight := allSubsetSums(right)
	sort.Slice(sumsRight, func(a, b int) bool { return sumsRight[a] < sumsRight[b] })
	for _, s := range sumsLeft {
		need := target - s
		idx := sort.Search(len(sumsRight), func(k int) bool { return sumsRight[k] >= need })
		if idx < len(sumsRight) && sumsRight[idx] == need {
			return true
		}
	}
	return false
}

func main() {
	nums := []int64{3, 34, 4, 12, 5, 2}
	fmt.Println("target 9:", subsetSumExists(nums, 9))
	fmt.Println("target 30:", subsetSumExists(nums, 30))
}

```

- `allSubsetSums` saves the list size before the inner loop. So it only copies the sums that existed before x, and each number is used at most once in a subset.
- For a half of k numbers the list ends with 2^k sums. Their order matches the dry run table.
- `mid = n / 2` puts the first half on the left. For an odd n the right half gets one extra number.
- Only `sumsRight` is sorted. `sumsLeft` is walked in its own order, so it needs no sort.
- Each language uses its library binary search: `binary_search` in C++, `Arrays.binarySearch` in Java, `bisect_left` in Python, `BinarySearch` in C# and `sort.Search` in Go.
- The function returns as soon as one pair matches. In the worst case it checks every left sum.

## 11. Time and Space Complexity

Here n is the number of items. For consistent hashing S is the number of servers and K is the number of keys. In a range query r is the number of keys returned.

| Approach | Time | Space | Why |
|---|---|---|---|
| Brute force subset sum | O(2ⁿ) | O(n) | Every subset, recursion depth n |
| Meet in the middle subset sum | O(2^(n/2) × n) | O(2^(n/2)) | Build and sort the sums, then binary search |
| Consistent hashing lookup | O(log S) | O(S) | Binary search on sorted server positions |
| B-tree or B+ tree search | O(log n) | O(n) | Few levels, one node read per level |
| B+ tree range query | O(log n + r) | O(n) | One descent, then r keys along the leaves |
| Treap search, insert, delete | O(log n) expected | O(n) | Random priorities keep the height low |

Meet in the middle: building the sums costs O(2^(n/2)). Sorting them costs O(2^(n/2) × log 2^(n/2)), which is O(2^(n/2) × n/2). The binary searches cost the same. So the total is O(2^(n/2) × n).

B-tree: with up to m children per node the height is about log n / log m. What really matters is the number of disk reads. With m in the hundreds that stays at 3 or 4.

Treap: O(log n) is the expected cost over the random priorities. With very bad luck the tree can still become a chain and cost O(n). For large n that chance is tiny.

Consistent hashing moves only about K/(S + 1) keys when one server joins. Plain modulo hashing moves most of the K keys.

## 12. Common Mistakes

These are the slips students make most often in this module.

- **Using meet in the middle at the wrong size.** For n ≤ 20 plain brute force is already fast. For n = 100 even 2^50 sums are too many. Fix: use it when n is about 30 to 45.
- **Binary searching an unsorted list.** Binary search on unsorted sums gives wrong answers. Fix: sort `sumsRight` once before the loop.
- **Leaving 0 out of the sums.** Each list must hold 0, the sum of taking nothing from that half. For target 38 the only answer is 34 + 4 from the left half and nothing from the right. Fix: start every sums list with [0].
- **Using key % N for servers that change.** Adding one server then moves most keys. Fix: use consistent hashing with virtual nodes.
- **Thinking a B-tree is a binary tree.** The B does not stand for binary. Fix: remember that each node holds many keys and has many children.
- **Picking treap priorities that are not random.** If the priority simply follows the key, sorted inserts give a chain again. Fix: draw every priority from a random number generator.

## 13. When To Use It

Look for these signals in the problem statement.

- An exponential search over subsets or choices with n around 30 to 45. Think **meet in the middle**.
- Sorted data too large for memory, stored on disk, or range queries on an index. Think **B-tree** or **B+ tree**.
- Keys spread over servers that join and leave. Think **consistent hashing**.
- A balanced binary search tree that is short to code or that must split and merge. Think **treap**.

![Decision chart. If the basic way is fine use it. If the search is exponential with n about 40 use meet in the middle. If sorted data is on disk use a B-tree or B+ tree. If keys are spread over changing servers use consistent hashing. Otherwise use a treap](images/advanced-topics-introduction/13-when-to-use-25eb4d6a.png)

*Read the constraint first. It points to the right advanced tool.*

### Classic Problems

- Subset sum with n up to 40, the example above (meet in the middle)
- Closest Subsequence Sum, LeetCode 1755 (meet in the middle)
- Partition Array Into Two Arrays to Minimize Sum Difference, LeetCode 2035 (meet in the middle)
- Design a distributed cache that can add servers (consistent hashing)
- Design a database index that supports range queries (B+ tree)

## 14. Key Takeaways

- Advanced topics are for problems where the basic way is correct but too slow or too rigid.
- Each one is a basic idea you know plus one twist that removes the bottleneck.
- Meet in the middle splits the input in two and turns O(2ⁿ) into O(2^(n/2) × n). Use it when n is around 40.
- B-trees keep data on disk only 3 or 4 levels deep. B+ trees also link their leaves for fast range queries.
- Consistent hashing moves only about 1/(S + 1) of the keys when a server joins, while `key % S` moves most of them.
- A treap stays balanced on average thanks to random priorities, and it is short to code.
- Read the constraints first. The size of n and where the data lives point to the right tool.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Repeated String Match](https://leetcode.com/problems/repeated-string-match/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/repeated-string-match.md) |
| 2 | [Shortest Palindrome](https://leetcode.com/problems/shortest-palindrome/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/shortest-palindrome.md) |
| 3 | [Range Sum Query - Mutable](https://leetcode.com/problems/range-sum-query-mutable/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Fenwick%20Tree%20Binary%20Indexed%20Tree/range-sum-query-mutable.md) |
| 4 | [Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/count-of-smaller-numbers-after-self.md) |
| 5 | [Minimum Interval to Include Each Query](https://leetcode.com/problems/minimum-interval-to-include-each-query/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Intervals/minimum-interval-to-include-each-query.md) |
| 6 | [The Skyline Problem](https://leetcode.com/problems/the-skyline-problem/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Divide%20And%20Conquer/the-skyline-problem.md) |
| 7 | [Longest Duplicate Substring](https://leetcode.com/problems/longest-duplicate-substring/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Advanced%20Topics/longest-duplicate-substring.md) |
