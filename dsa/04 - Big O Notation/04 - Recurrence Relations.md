# Recurrence Relations

> Learn how to form and solve recurrence relations for recursive algorithms

Source: https://algorithmxlr8.io/dsa-topic/recurrence-relations

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/recurrence-relations-3b3f5fb5ae495228864c.mp4)

[![Video lesson](images/recurrence-relations/video-poster.webp)](https://media.algorithmxlr8.io/dsa/recurrence-relations-3b3f5fb5ae495228864c.mp4)

## Introduction

A **recurrence relation** is a formula that describes a value for size n using the same value for smaller sizes. In DSA we use it to write down how long a recursive function takes.

Think of a stack of 8 plates you need to wash with a friend. You split the stack in half and each of you washes 4. Then you spend a little time putting them back together. The time for 8 plates is twice the time for 4 plates plus the time to combine. That sentence is already a recurrence.

Every recursive algorithm is analysed this way, from binary search to merge sort. Interviewers often ask you to prove why merge sort is O(n log n). Recurrences are the tool that gives that answer.

By the end you will be able to write a recurrence from code and solve it in four ways: expansion, recursion tree, substitution and the Master Theorem. We finish with a full dry run on merge sort and code that computes the values.

![T(8) splits into two calls T(4) for the left and right half plus 8 units of merge work, so T(8) = 2 × T(4) + 8](images/recurrence-relations/01-overview-62ba0543.png)

*Merge sort on 8 numbers: two half size calls plus 8 units of merge work.*

## 1. The Problem It Solves

For a loop you can count the work directly. A loop that runs n times costs O(n). A recursive function is harder because part of its work is hidden inside the calls it makes to itself.

Take **binary search** on a sorted array of 16 numbers. Each call compares the middle element with the target and then searches only one half. So a call on 16 elements makes one call on 8. That call makes one call on 4, and so on.

![Binary search calls on sizes 16, 8, 4, 2 and finally 1](images/recurrence-relations/04-binary-halving-04b6408e.png)

*Binary search on 16 elements makes 5 calls: 16, 8, 4, 2, 1.*

### The Naive Way

The first idea is to trace every call by hand and count them. For n = 16 we count 5 calls. Each call does a constant amount of work, so that is 5 units in total.

This gives one number for one input size. It does not tell you what happens for n = 1,000,000. Merge sort makes two calls each time, so its trace grows to thousands of calls for large inputs.

### What We Really Want

We want a **growth rule**: a formula in n that says how the work grows. A recurrence relation gives us that formula in two steps. First write the cost as an equation, then solve the equation.

## 2. The Core Idea

Let `T(n)` mean the time a function takes on an input of size n. A recursive call works on a smaller input, so its time is the same function T with a smaller number inside.

That means the time of one call can always be split into two parts. One part is the time of the calls it makes. The other part is the work it does itself, such as comparing, splitting or merging.

![T(n) equals the cost of the smaller calls plus the work done in this call](images/recurrence-relations/02-core-idea-29e323d3.png)

*Every recurrence has the same shape: smaller calls plus own work.*

> 💡 **T(n) = cost of the smaller calls + work done in this call.** Add a base case that says what the smallest input costs.

For binary search the call on n elements makes one call on n/2 elements and does one comparison. So **T(n) = T(n/2) + 1**, with `T(1) = 1`.

Why does this work? Each call does its own work exactly once. Every call is also counted once, inside the call that made it. So own work plus the cost of the smaller calls adds up every unit of work in the whole recursion. Nothing is missed and nothing is counted twice.

The **base case** is the smallest input, where the function stops calling itself. Without it the formula never stops expanding, just like recursive code without a base case never returns.

## 3. Writing a Recurrence

A recurrence always has two parts: the **recursive rule** for big inputs and the **base case** for the smallest input. You read both straight from the code or from the problem.

### A Recurrence for a Value

Recurrences do not only describe time. In the climbing stairs problem you climb 1 or 2 steps at a time. Here `ways(n)` is the number of ways to reach step n.

Your last move to step n was either 1 step (from step n − 1) or 2 steps (from step n − 2). Every way to reach step n ends in exactly one of these. So **ways(n) = ways(n − 1) + ways(n − 2)**, with `ways(1) = 1` and `ways(2) = 2`.

![ways(4) splits into ways(3) = 3 when the last move is 1 step and ways(2) = 2 when it is 2 steps, giving 5](images/recurrence-relations/03-stairs-f63e45e3.png)

*The ways to reach step 4 split by the last move: 3 + 2 = 5.*

| n | ways(n − 1) | ways(n − 2) | ways(n) |
|---|---|---|---|
| 1 | base case | base case | 1 |
| 2 | base case | base case | 2 |
| 3 | 2 | 1 | 3 |
| 4 | 3 | 2 | 5 |
| 5 | 5 | 3 | **8** |

### A Recurrence for Time

For time you ask three questions about one call. How many recursive calls does it make? How big is each one? How much work does it do outside those calls?

Many divide and conquer recurrences have this general form:

> 💡 **T(n) = a × T(n/b) + f(n)**

- **a** is the number of recursive calls one call makes.
- **n/b** is the size of each smaller call, so b is how many parts the input is split into.
- **f(n)** is the work done outside the calls, such as splitting or merging.

Not every recurrence fits this form. A function that removes one element at a time gives T(n) = T(n − 1) + f(n) instead. The table shows common recurrences from code you already know.

| Algorithm | Calls and size | Own work | Recurrence |
|---|---|---|---|
| Binary search | 1 call on n/2 | 1 comparison | T(n) = T(n/2) + 1 |
| Recursive factorial | 1 call on n − 1 | 1 multiply | T(n) = T(n − 1) + 1 |
| Recursive selection sort | 1 call on n − 1 | n to find the minimum | T(n) = T(n − 1) + n |
| Merge sort | 2 calls on n/2 | n to merge | T(n) = 2T(n/2) + n |
| Tree traversal (balanced) | 2 calls on n/2 | 1 visit | T(n) = 2T(n/2) + 1 |

> **Note:** Read a carefully from the code. Binary search looks at two halves but calls itself on only one of them. So a = 1, not 2.

## 4. Method 1 Iterative Expansion

**Iterative expansion** means replacing T(...) with its own rule again and again until you reach the base case. Then you add up everything that was left behind. It works best when there is only one recursive call.

Example: **T(n) = T(n − 1) + n** with `T(1) = 1`. This is recursive selection sort. It finds the smallest of n numbers (n work) and then sorts the other n − 1.

### Expand Step by Step

- T(n) = T(n − 1) + n
- T(n) = T(n − 2) + (n − 1) + n
- T(n) = T(n − 3) + (n − 2) + (n − 1) + n
- After n − 1 expansions: T(n) = T(1) + 2 + 3 + ... + n = 1 + 2 + 3 + ... + n

The sum 1 + 2 + ... + n equals **n(n + 1) / 2**. So T(n) = n(n + 1) / 2. This grows like n²/2, and we write **O(n²)**.

Check it with n = 5. The chain of calls goes from T(5) down to T(1). Each call leaves its own work behind.

![Calls T(5) to T(1) leave own work 5, 4, 3, 2 and base case 1, which add to 15](images/recurrence-relations/05-expansion-0e8e93be.png)

*Expanding T(5) leaves 5 + 4 + 3 + 2 + 1 = 15.*

The formula agrees: 5 × 6 / 2 = 15.

### The Same Method on Binary Search

For T(n) = T(n/2) + 1 each expansion halves n and leaves 1 behind. From 16 we reach 1 after 4 halvings (16, 8, 4, 2, 1), and 4 = log₂ 16. With the base case that is 4 + 1 = 5 units. These are the 5 calls we counted before.

In general T(n) = log₂ n + 1, which is **O(log n)**.

> 💡 Expand until you hit the base case, then add up what each step left behind. The count of steps and the sum give the answer.

## 5. Method 2 Recursion Tree

When a call makes several recursive calls, expansion gets messy. A **recursion tree** draws every call as a node. The children of a node are the calls it makes. You then add the work level by level.

Example: **T(n) = 3T(n/3) + n** with `T(1) = 1`. Think of a manager who splits a project of size 9 into 3 parts of size 3. The manager spends 9 units of time handing them out and collecting the results.

![Root 9 splits into three nodes of size 3. Each 3 splits into three 1s, so there are 9 calls of size 1](images/recurrence-relations/06-three-tree-6f068727.png)

*The tree for n = 9 has one call of size 9, three of size 3 and nine of size 1.*

### Add the Work on Each Level

A **level** is all the calls at the same depth. At level 0 there is 1 call of size 9. At level 1 there are 3 calls of size 3. At level 2 there are 9 calls of size 1.

The work of a level is the number of calls times the own work of each call. Each call of size m does m work, so every level does 9 units.

![Level 0 does 1 × 9, level 1 does 3 × 3 and level 2 does 9 × 1. Each level is 9 and the total is 27](images/recurrence-relations/07-three-levels-18c66732.png)

*Every level costs 9 and 3 levels cost 27.*

The size is divided by 3 at each level. So going from 9 to 1 takes log₃ 9 = 2 steps. Counting level 0, there are **log₃ n + 1 levels**. Here that is 3 levels, and the total is 3 × 9 = 27.

In general the total is n × (log₃ n + 1). The base of the log only changes a constant factor, so T(n) = **O(n log n)**.

> 💡 Total work = work per level × number of levels. Find both from the tree.

> **Note:** Levels are not always equal. If the work shrinks as you go down, the top level dominates. If it grows, the bottom level (the leaves) dominates. The Master Theorem turns these three cases into a rule.

## 6. Method 3 Substitution

The **substitution method** is guess and prove. You guess the answer, often from a recursion tree. Then you prove the guess by putting it into the recurrence.

Example: **T(n) = 2T(n/2) + n** with `T(1) = 1`. This is the merge sort recurrence. Here log means log₂.

### Make a Guess

Merge sort looks like the tree above with 2 children instead of 3. So we guess T(n) = O(n log n). In exact terms the guess is **T(n) ≤ c × n log n** for some fixed number c.

### Assume It for the Smaller Size

Assume the guess already holds for n/2, so T(n/2) ≤ c × (n/2) × log(n/2). This works like a chain of dominoes. If each size works whenever the half size works and the first size works, then every size works.

### Put It Into the Recurrence

- T(n) = 2T(n/2) + n
- T(n) ≤ 2 × c × (n/2) × log(n/2) + n
- T(n) ≤ c × n × (log n − 1) + n, because log(n/2) = log n − 1
- T(n) ≤ c × n log n − c × n + n = c × n log n − (c − 1) × n

When c ≥ 1 the part (c − 1) × n is 0 or more. Subtracting it can only make the value smaller. That gives T(n) ≤ c × n log n, which is exactly the guess.

![We guess T(n) ≤ c n log n and assume it for n/2. Substituting into 2T(n/2) + n gives c n log n − (c − 1) n. This is at most c n log n when c ≥ 1](images/recurrence-relations/08-substitution-daa968e0.png)

*The guess goes in, and the same bound comes out.*

### Check the Base Case

At n = 1 the bound is c × 1 × log 1 = 0, but T(1) = 1. So we start the chain at n = 2. Here T(2) = 2T(1) + 2 = 4 and c × 2 × log 2 = 2c, so c = 2 works. With c = 2 every power of 2 from 2 upward satisfies T(n) ≤ 2n log n.

> 💡 **Guess confirmed: T(n) = 2T(n/2) + n is O(n log n).**

> **Note:** The proof must end with exactly the guessed form. Ending with T(n) ≤ c × n log n + n does not prove the guess, because the extra + n is not covered by c.

## 7. Method 4 Master Theorem

The **Master Theorem** is a shortcut for recurrences of the form **T(n) = a × T(n/b) + n^d**, where a ≥ 1, b > 1 and d ≥ 0. It reads the answer off three numbers instead of drawing a tree.

It compares a with b^d. Here a is the number of calls, and b^d is the factor by which the own work shrinks per level. This is the recursion tree idea in one comparison.

- **a < b^d**: the work shrinks level by level, so the top level wins. T(n) = O(n^d).
- **a = b^d**: every level does the same work, so multiply by the number of levels. T(n) = O(n^d × log n).
- **a > b^d**: the work grows level by level, so the leaves win. T(n) = O(n^(log_b a)).

![Decision chart. If the recurrence has the form a T(n/b) + n^d, compare a with b^d to get O(n^d), O(n^d log n) or O(n^(log_b a)). Otherwise use expansion or a recursion tree](images/recurrence-relations/09-master-32915b4c.png)

*Compare a with b^d to pick one of the three cases.*

| Recurrence | a, b, d | Compare | Result |
|---|---|---|---|
| T(n) = T(n/2) + 1 | 1, 2, 0 | 1 = 2^0 | O(log n) |
| T(n) = 2T(n/2) + n | 2, 2, 1 | 2 = 2^1 | O(n log n) |
| T(n) = 3T(n/3) + n | 3, 3, 1 | 3 = 3^1 | O(n log n) |
| T(n) = 2T(n/2) + 1 | 2, 2, 0 | 2 > 2^0 | O(n) |
| T(n) = 2T(n/2) + n² | 2, 2, 2 | 2 < 2^2 | O(n²) |

Take the fourth row. Here a = 2 and b^d = 2^0 = 1, so a > b^d and T(n) = O(n^(log₂ 2)) = O(n). That is why visiting every node of a balanced tree is linear.

> 💡 Compare a with b^d. Smaller means the top wins. Equal means multiply by log n. Bigger means the leaves win.

> **Note:** The Master Theorem does not apply to T(n) = T(n − 1) + n, because the size shrinks by subtraction and not by division. It also does not apply to unequal splits such as T(n) = T(n/3) + T(2n/3) + n. Use expansion or a recursion tree there. The next doc covers the theorem in depth.

## 8. Step by Step Example

Let us solve the merge sort recurrence **T(n) = 2T(n/2) + n** with `T(1) = 1` for n = 8. We go from start to finish and check the answer three ways.

### Write the Recurrence

Merge sort splits 8 numbers into two halves of 4. It sorts each half with one recursive call and merges them with 8 units of work. So T(8) = 2 × T(4) + 8.

### Draw the Tree

Each call of size m makes two calls of size m/2 until the size is 1.

![Root 8 splits into two 4s and each 4 splits into two 2s. Each 2 splits into two 1s, so there are 8 calls of size 1](images/recurrence-relations/10-merge-tree-7692bd23.png)

*The tree for n = 8 has 1, 2, 4 and 8 calls on its four levels.*

### Add Each Level

Level 0 has 1 call doing 8 work. Level 1 has 2 calls doing 4 each. Level 2 has 4 calls doing 2 each. Level 3 has 8 base calls doing 1 each. Every level costs 8.

![Four levels each doing 8 work (1 × 8, 2 × 4, 4 × 2 and 8 × 1) for a total of 32](images/recurrence-relations/11-merge-levels-01311cfa.png)

*4 levels × 8 work = 32.*

There are log₂ 8 + 1 = 4 levels, so T(8) = 4 × 8 = **32**.

### Check Bottom Up

Now compute the same value from the base case upward, using the rule at each size.

| n | T(n/2) | 2 × T(n/2) + n | T(n) | n × (log₂ n + 1) |
|---|---|---|---|---|
| 1 | base case | base case | 1 | 1 × 1 = 1 |
| 2 | 1 | 2 × 1 + 2 | 4 | 2 × 2 = 4 |
| 4 | 4 | 2 × 4 + 4 | 12 | 4 × 3 = 12 |
| 8 | 12 | 2 × 12 + 8 | **32** | 8 × 4 = 32 |
| 16 | 32 | 2 × 32 + 16 | 80 | 16 × 5 = 80 |

Every row matches the closed formula **T(n) = n × (log₂ n + 1) = n log₂ n + n**.

### Read Off the Growth

The n log₂ n part grows faster than the + n part, so **T(n) = O(n log n)**. The Master Theorem agrees. Here a = 2, b = 2, d = 1 and 2 = 2^1, so T(n) = O(n^1 × log n).

## 9. Code Implementation

These functions compute recurrence values directly, so you can check any number in this doc. `ways` counts the ways to climb n stairs. `selectionSortWork` computes T(n) = T(n − 1) + n. `mergeSortWork` computes T(n) = 2T(n/2) + n for n a power of 2. Every base case is 1. The only exception is `ways`, which also returns 2 for n = 2.

C# uses PascalCase names and Python uses snake_case names. The results are 64 bit (`long`) so larger inputs do not overflow. The main function prints the values from the tables above.

**cpp**

```cpp
#include <iostream>
using namespace std;

long long ways(int n) {
    if (n <= 2) {
        return n;
    }
    return ways(n - 1) + ways(n - 2);
}

long long selectionSortWork(int n) {
    if (n == 1) {
        return 1;
    }
    return selectionSortWork(n - 1) + n;
}

long long mergeSortWork(int n) {
    if (n == 1) {
        return 1;
    }
    return 2 * mergeSortWork(n / 2) + n;
}

int main() {
    cout << "ways(5) = " << ways(5) << endl;
    cout << "selectionSortWork(5) = " << selectionSortWork(5) << endl;
    cout << "mergeSortWork(8) = " << mergeSortWork(8) << endl;
    cout << "mergeSortWork(16) = " << mergeSortWork(16) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static long ways(int n) {
        if (n <= 2) {
            return n;
        }
        return ways(n - 1) + ways(n - 2);
    }

    static long selectionSortWork(int n) {
        if (n == 1) {
            return 1;
        }
        return selectionSortWork(n - 1) + n;
    }

    static long mergeSortWork(int n) {
        if (n == 1) {
            return 1;
        }
        return 2 * mergeSortWork(n / 2) + n;
    }

    public static void main(String[] args) {
        System.out.println("ways(5) = " + ways(5));
        System.out.println("selectionSortWork(5) = " + selectionSortWork(5));
        System.out.println("mergeSortWork(8) = " + mergeSortWork(8));
        System.out.println("mergeSortWork(16) = " + mergeSortWork(16));
    }
}
```

**python**

```python
def ways(n):
    if n <= 2:
        return n
    return ways(n - 1) + ways(n - 2)


def selection_sort_work(n):
    if n == 1:
        return 1
    return selection_sort_work(n - 1) + n


def merge_sort_work(n):
    if n == 1:
        return 1
    return 2 * merge_sort_work(n // 2) + n


if __name__ == "__main__":
    print("ways(5) =", ways(5))
    print("selection_sort_work(5) =", selection_sort_work(5))
    print("merge_sort_work(8) =", merge_sort_work(8))
    print("merge_sort_work(16) =", merge_sort_work(16))
```

**csharp**

```csharp
using System;

public class Program
{
    static long Ways(int n)
    {
        if (n <= 2)
        {
            return n;
        }
        return Ways(n - 1) + Ways(n - 2);
    }

    static long SelectionSortWork(int n)
    {
        if (n == 1)
        {
            return 1;
        }
        return SelectionSortWork(n - 1) + n;
    }

    static long MergeSortWork(int n)
    {
        if (n == 1)
        {
            return 1;
        }
        return 2 * MergeSortWork(n / 2) + n;
    }

    static void Main()
    {
        Console.WriteLine("Ways(5) = " + Ways(5));
        Console.WriteLine("SelectionSortWork(5) = " + SelectionSortWork(5));
        Console.WriteLine("MergeSortWork(8) = " + MergeSortWork(8));
        Console.WriteLine("MergeSortWork(16) = " + MergeSortWork(16));
    }
}
```

**go**

```go
package main

import "fmt"

func ways(n int) int {
	if n <= 2 {
		return n
	}
	return ways(n-1) + ways(n-2)
}

func selectionSortWork(n int) int {
	if n == 1 {
		return 1
	}
	return selectionSortWork(n-1) + n
}

func mergeSortWork(n int) int {
	if n == 1 {
		return 1
	}
	return 2*mergeSortWork(n/2) + n
}

func main() {
	fmt.Println("ways(5) =", ways(5))
	fmt.Println("selectionSortWork(5) =", selectionSortWork(5))
	fmt.Println("mergeSortWork(8) =", mergeSortWork(8))
	fmt.Println("mergeSortWork(16) =", mergeSortWork(16))
}
```

- `if (n <= 2) return n` in `ways` covers both base cases at once: ways(1) = 1 and ways(2) = 2.
- `ways(n - 1) + ways(n - 2)` is the recurrence word for word. It adds the ways that end with a 1 step move and the ways that end with a 2 step move.
- `selectionSortWork(n - 1) + n` adds this call's own work n to the cost of the smaller call.
- `2 * mergeSortWork(n / 2) + n` makes one call and doubles it. Both halves have the same size, so they have the same cost.
- Running the program prints ways(5) = 8, selectionSortWork(5) = 15, mergeSortWork(8) = 32 and mergeSortWork(16) = 80. These are the same numbers as in the tables above.

## 10. Time and Space Complexity

The time of a recursive algorithm is the solution of its recurrence. The extra space is mostly the recursion depth plus any buffers the algorithm allocates. The **recursion depth** is the longest chain of calls waiting on the call stack.

| Recurrence | Time | Space | Why |
|---|---|---|---|
| T(n) = T(n/2) + 1 | O(log n) | O(log n) | log n halvings, one call open per halving |
| T(n) = T(n − 1) + 1 | O(n) | O(n) | n calls in one chain |
| T(n) = T(n − 1) + n | O(n²) | O(n) | n + (n − 1) + ... + 1 = n(n + 1)/2 |
| T(n) = 2T(n/2) + n | O(n log n) | O(n) | n work on each of log n + 1 levels plus a merge buffer of size n |
| T(n) = 2T(n/2) + 1 | O(n) | O(log n) | about 2n calls in total and depth log n |
| T(n) = T(n − 1) + T(n − 2) + 1 | O(2^n) | O(n) | the number of calls almost doubles per level |

Iterative binary search needs only O(1) space. The O(log n) in the table is for the recursive version.

The code above follows the same rules. `ways` makes about 1.6^n calls. That is O(2^n), because it computes the same smaller values again and again. `selectionSortWork` makes n calls, so it runs in O(n) time and O(n) stack space.

`mergeSortWork` makes only one call per level, so it runs in O(log n) time and space. It computes the cost of merge sort without doing merge sort, so its own running time is much smaller than the O(n log n) value it returns.

## 11. Common Mistakes

These are the slips beginners make most often when writing and solving recurrences.

- **Forgetting the base case.** A rule without a base case has no value. Fix: always write T(1) (or the smallest size) next to the rule.
- **Counting the wrong number of calls.** Binary search checks the middle and calls itself on one half. So a = 1, not 2. Fix: count the calls the code actually makes, not the parts the input could be split into.
- **Mixing up n − 1 and n/2.** T(n) = T(n − 1) + 1 is O(n), while T(n) = T(n/2) + 1 is O(log n). Fix: check whether the size shrinks by subtraction or by division.
- **Thinking two calls always mean O(2^n).** Merge sort makes two calls but is O(n log n), because the sizes halve. Fix: two calls on n − 1 grow exponentially, but two calls on n/2 do not.
- **Using the Master Theorem on the wrong form.** It only fits a × T(n/b) + n^d. Fix: use expansion for T(n − 1) forms and a recursion tree for unequal splits.
- **A substitution proof that ends with a bigger bound.** Getting c × n log n + n does not prove c × n log n. Fix: simplify until you get exactly the guessed form. Pick c so that the base case holds too.

## 12. When To Use It

Reach for a recurrence whenever you need the running time of something that calls itself.

- The algorithm is **recursive** or **divide and conquer**: it splits the input and solves the parts.
- An interviewer asks you to **prove** a complexity such as O(n log n) for merge sort or O(log n) for binary search.
- A problem defines an answer in terms of smaller answers, such as ways(n) = ways(n − 1) + ways(n − 2). This is also the first step of dynamic programming.
- You need to compare two recursive designs, such as splitting into halves versus removing one element at a time.

![Decision chart. One call on a size like n − 1 means expand it. The form a T(n/b) + n^d means use the Master Theorem. Otherwise draw a recursion tree and then prove it by substitution](images/recurrence-relations/12-when-to-use-4bfbf262.png)

*Pick the method from the shape of the recurrence.*

### Classic Problems

- Analysing merge sort: T(n) = 2T(n/2) + n gives O(n log n)
- Analysing binary search: T(n) = T(n/2) + 1 gives O(log n)
- Climbing Stairs (LeetCode 70) uses ways(n) = ways(n − 1) + ways(n − 2)
- Fibonacci Number (LeetCode 509) uses the same recurrence with F(0) = 0 and F(1) = 1
- Pow(x, n) (LeetCode 50) uses fast power, where T(n) = T(n/2) + 1 gives O(log n)

## 13. Key Takeaways

- A recurrence relation describes a value for size n using the same value for smaller sizes, plus a base case.
- For time: T(n) = cost of the smaller calls + work done in this call. Read the number of calls, their size and the own work from the code.
- Iterative expansion fits one call per step: T(n) = T(n − 1) + n gives n(n + 1)/2, which is O(n²).
- A recursion tree adds the work level by level. Total = work per level × number of levels. So T(n) = 2T(n/2) + n gives n(log₂ n + 1), which is O(n log n).
- Substitution proves a guess. Put it into the recurrence and get exactly the same bound back. Then check the base case.
- The Master Theorem solves a × T(n/b) + n^d by comparing a with b^d. Smaller gives O(n^d), equal gives O(n^d log n) and bigger gives O(n^(log_b a)).
