# Introduction to Greedy Algorithms

Source: https://algorithmxlr8.io/dsa-topic/greedy-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/greedy-introduction-d02470ad3ad6ef90d311.mp4)

[![Video lesson](images/greedy-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/greedy-introduction-d02470ad3ad6ef90d311.mp4)

## Introduction

A **greedy algorithm** builds an answer one step at a time. At every step it takes the choice that looks best right now, and it never goes back to change an earlier choice.

Think of a fair with many short events. You go to the event that finishes first. Then you go to the next one that starts after it ends, and so on. You never sit down and list every possible plan.

Greedy solutions are short and fast. Most are a sort plus one pass, which costs O(n log n). Many interview questions on intervals and scheduling are greedy. The hard part is knowing when greedy is correct, because a choice that looks best now can turn out wrong later.

By the end you will be able to solve a problem greedily and tell when greedy is the wrong tool.

![Four steps: look at the choices and take the one that looks best now. Commit and never undo it. Repeat on the smaller problem that is left](images/greedy-introduction/01-overview-fef84b96.png)

*Greedy: take the best choice now, commit, repeat on what is left.*

## 1. The Problem It Solves

Here is the problem we use through the whole doc. You get 6 activities, each written as (start, end): `(1,3), (2,5), (3,6), (4,7), (5,8), (6,9)`. You can attend only one activity at a time. Find the **largest number of activities** you can attend.

Two activities **overlap** when one starts before the other ends. An activity that starts exactly when another ends does not overlap, so (1,3) and (3,6) fit together.

### The Naive Way

The first idea is to try every group of activities. Each activity is either in the group or out, so 6 activities give 2 × 2 × 2 × 2 × 2 × 2 = 2⁶ = 64 groups. A group picked from a list like this is called a **subset**.

For each subset, check that no two activities overlap, and keep the biggest valid one. Here the biggest valid subset has 3 activities, for example (1,3), (3,6), (6,9).

![6 activities give 64 subsets, each is checked for overlap, and the biggest valid one has 3 activities](images/greedy-introduction/02-brute-force-3aa93f50.png)

*The naive way checks all 64 subsets to find a group of 3.*

### Why the Naive Way Is Slow

n activities give 2ⁿ subsets, and checking one subset takes up to n steps. That is **O(2ⁿ × n)** work.

For n = 30 there are 2³⁰ = 1,073,741,824 subsets, over a billion. Almost all of them are groups that clearly overlap, so the work is wasted.

## 2. The Core Idea

Instead of trying every group, make one smart choice at a time. Start with one question: which activity should come first?

Pick the one that **ends earliest**. Among our 6 activities that is (1,3), which ends at time 3. After it you are free from time 3.

![Picking (1,3) first leaves you free from time 3 with 4 activities still possible, picking (2,5) leaves you free from time 5 with only 2 still possible](images/greedy-introduction/03-core-idea-1b4e2e06.png)

*Ending early keeps more activities possible.*

If you started with (2,5) instead, you would be busy until 5, and only (5,8) and (6,9) could still follow. Ending early keeps the most of the day free, so it keeps the most options open.

> 💡 **Greedy rule: at every step take the choice that looks best right now, and never undo it.** For activities, the best choice is the one that ends earliest.

Why is this choice always safe here? Any plan has to start with some activity. The earliest ending activity finishes no later than that one, so putting it first instead can never create a new overlap.

After the first pick, what is left is the same problem on a smaller set: the activities that start at time 3 or later. So we use the same rule again until nothing fits. Section 6 turns this reasoning into a proof.

## 3. Greedy vs Brute Force and DP

An **optimisation problem** asks for the best answer, such as the most activities or the fewest coins. There are three common ways to solve one.

![Brute force tries every option and is often O(2ⁿ), dynamic programming reuses sub answers and is often O(n²), greedy makes one best choice a step and is often O(n log n) but correct only if proven](images/greedy-introduction/04-approaches-189ff06b.png)

*Three ways to solve an optimisation problem.*

- **Brute force** tries every possible answer and keeps the best. It is always correct but often exponential, like O(2ⁿ).
- **Dynamic programming (DP)** also looks at every option. It stores the answer of each smaller problem, called a **subproblem**, and reuses it. It is always correct and usually polynomial, like O(n²).
- **Greedy** makes one choice per step and never looks at the other options again. It is usually a sort plus one pass, O(n log n).

| Approach | Looks at all options | Typical time | Always correct |
|---|---|---|---|
| Brute force | yes | O(2ⁿ) | yes |
| DP | yes, stores results | O(n²) | yes |
| Greedy | no, one per step | O(n log n) | only when proven |

> **Note:** Greedy is the fastest of the three, but it is only correct for some problems. The next two sections show how to tell.

## 4. When Greedy Works

Greedy gives the best answer when two conditions both hold.

![Greedy choice property and optimal substructure together mean greedy gives the optimal answer](images/greedy-introduction/05-conditions-3dbfd352.png)

*Both conditions are needed for greedy to be correct.*

### Greedy Choice Property

The **greedy choice property** means the choice that looks best now is part of at least one best final answer. Taking it never shuts you out of the best result.

In our example, the earliest ending activity (1,3) is part of the best plan (1,3), (3,6), (6,9).

### Optimal Substructure

**Optimal substructure** means the best answer is built from best answers to smaller parts. After you make a choice, the best answer for what is left plus that choice is the best answer overall.

In our example, after picking (1,3) the rest is the same problem for activities that start at 3 or later. The best plan there is (3,6), (6,9), and adding (1,3) gives the best plan overall.

> 💡 DP needs only optimal substructure. Greedy needs both conditions, because it **never goes back** to change a choice.

## 5. When Greedy Fails

Greedy fails when a choice that looks best now blocks a better answer later. The classic example is making change with coins.

You have coins of value 25, 10 and 1, as many of each as you like. You must make 30 with the **fewest coins**. The greedy rule is: always take the biggest coin that still fits.

![For amount 30 with coins 25, 10 and 1, greedy takes 25 and five 1s for 6 coins, while the best answer is three 10s for 3 coins](images/greedy-introduction/06-coin-fail-8839f1fe.png)

*Biggest coin first uses 6 coins, the best answer uses 3.*

### Greedy Run

| Step | Coin taken | Remaining |
|---|---|---|
| 1 | 25 | 30 − 25 = 5 |
| 2 | 1 | 4 |
| 3 | 1 | 3 |
| 4 | 1 | 2 |
| 5 | 1 | 1 |
| 6 | 1 | 0 |

Greedy uses **6 coins**: 25 + 1 + 1 + 1 + 1 + 1.

### The Best Answer

Three 10s make 30 with only **3 coins**. Taking 25 looked best locally, but it left 5, and only 1s can make 5 here.

With the coins 1, 5, 10 and 25 the same greedy rule does work: 30 = 25 + 5, which is 2 coins and the best possible. Whether greedy works depends on the exact input, not only on the type of problem.

> **Note:** Never trust a greedy rule only because it worked on one example. Test it on small tricky cases or prove it. Coin change with any set of coins is solved with DP.

## 6. How to Prove Greedy Works

In an interview you do not need a formal proof, but you should be able to say why your rule is safe. There are two standard arguments.

### Greedy Stays Ahead

Show that after every step, greedy is at least as good as any other solution after the same number of steps. If greedy is never behind, it cannot lose at the end.

For activities, compare the end time of greedy's k-th pick with the k-th activity of any other valid plan. Greedy ends at 3, then 6, then 9. Another valid plan, (2,5) and (5,8), ends at 5, then 8, so it is behind at every step.

Because greedy is always free at least as early, every activity the other plan can still take, greedy can take too. So greedy picks at least as many.

### Exchange Argument

The **exchange argument** starts from any best answer that differs from greedy. You show that one of its choices can be swapped for the greedy choice without making it worse. Repeat until it matches greedy, so greedy is also a best answer.

![Take any optimal plan whose first activity ends at e and swap it for (1,3). (1,3) ends at 3 ≤ e so nothing new overlaps. The count stays the same and the plan now starts like greedy](images/greedy-introduction/07-exchange-2af2ce50.png)

*The exchange argument for activity selection.*

For activities: say a best plan starts with an activity that ends at time e. (1,3) has the earliest end of all, so 3 ≤ e. Replace that first activity with (1,3). Every other activity in the plan starts at e or later, so nothing new overlaps and the count stays the same.

For coins the exchange fails. The best answer 10 + 10 + 10 has no 25. To bring in a 25 you must replace all three 10s with 25 + 1 + 1 + 1 + 1 + 1, which needs 6 coins instead of 3. The swap makes the answer worse, so greedy is not safe there.

> 💡 If a best answer can always be swapped toward the greedy choice without getting worse, greedy is correct. If a swap makes it worse, greedy fails.

## 7. Step by Step Example

Let us run activity selection on our 6 activities. We keep two variables. `count` is the number of activities picked so far. `lastEnd` is the end time of the last picked activity.

### Sort by End Time

Sort the activities by end time: (1,3), (2,5), (3,6), (4,7), (5,8), (6,9). This list is already in that order. An activity fits when its start is ≥ `lastEnd`.

### Pick the First Activity

(1,3) ends first, so pick it. `count = 1` and `lastEnd = 3`.

![(1,3) at index 0 is picked, the other five are not checked yet, count is 1 and lastEnd is 3](images/greedy-introduction/08-act-step-1-9e42d5aa.png)

*The earliest ending activity is always picked first.*

### Skip (2,5) and Pick (3,6)

(2,5) starts at 2, and 2 is less than 3, so it overlaps (1,3). Skip it. (3,6) starts at 3, and 3 ≥ 3, so pick it. `count = 2` and `lastEnd = 6`.

![(1,3) and (3,6) are picked, (2,5) is skipped because 2 < 3, count is 2 and lastEnd is 6](images/greedy-introduction/09-act-step-2-490f3ffe.png)

*(2,5) overlaps, (3,6) fits exactly at time 3.*

### Skip Two and Pick (6,9)

(4,7) starts at 4 and (5,8) starts at 5. Both are less than 6, so skip them. (6,9) starts at 6, and 6 ≥ 6, so pick it. `count = 3` and `lastEnd = 9`.

![(1,3), (3,6) and (6,9) are picked, (2,5), (4,7) and (5,8) are skipped, count is 3 and lastEnd is 9](images/greedy-introduction/10-act-final-047db830.png)

*The final plan has 3 activities.*

| Step | Activity | start ≥ lastEnd? | Action | count | lastEnd |
|---|---|---|---|---|---|
| 1 | (1,3) | first one | pick | 1 | 3 |
| 2 | (2,5) | 2 ≥ 3? no | skip | 1 | 3 |
| 3 | (3,6) | 3 ≥ 3? yes | pick | 2 | 6 |
| 4 | (4,7) | 4 ≥ 6? no | skip | 2 | 6 |
| 5 | (5,8) | 5 ≥ 6? no | skip | 2 | 6 |
| 6 | (6,9) | 6 ≥ 6? yes | pick | **3** | 9 |

The answer is **3 activities: (1,3), (3,6), (6,9)**. It matches the brute force answer, but after sorting we looked at each activity only once.

## 8. Merging Overlapping Intervals

Greedy also solves another classic, **merge intervals**. Given the intervals `(1,3), (2,6), (8,10), (9,11)`, join every group that overlaps and return the result.

This is a different problem from activity selection. There we chose which intervals to keep. Here we keep all of them and join the ones that overlap.

In this problem intervals that only touch are joined. For example (1,3) and (3,5) share the point 3, so they become (1,5). In general, the next interval overlaps the current one when its start ≤ the current end.

### The Greedy Rule

Sort by start time and keep a current interval `curr`. If the next interval starts at or before `curr` ends, extend `curr` to the larger of the two ends. Otherwise save `curr` and start a new one.

Why it works: after sorting by start, the intervals that overlap `curr` all come right after it in the list. Once one interval starts after `curr` ends, every later interval starts even later. So `curr` is finished.

### Merge (1,3) and (2,6)

The list is already sorted by start. `curr = (1,3)`. (2,6) starts at 2, and 2 ≤ 3, so they overlap. The new end is max(3, 6) = 6, so `curr = (1,6)`.

![curr is (1,3), (2,6) starts at 2 ≤ 3 so it merges, the end becomes max(3, 6) = 6 and curr is (1,6)](images/greedy-introduction/11-merge-first-aeeb0bed.png)

*(2,6) overlaps (1,3), so curr grows to (1,6).*

### Start a New Group

(8,10) starts at 8, and 8 > 6, so there is no overlap. Save (1,6) and set `curr = (8,10)`. (9,11) starts at 9, and 9 ≤ 10, so merge: the end is max(10, 11) = 11 and `curr = (8,11)`. The list ends, so save (8,11).

![(1,3) and (2,6) form group 1, (8,10) and (9,11) form group 2, the answer is (1,6) and (8,11)](images/greedy-introduction/12-merge-final-facc8866.png)

*Two groups remain: (1,6) and (8,11).*

| Interval | Check | Action | curr | result |
|---|---|---|---|---|
| (1,3) | first one | start curr | (1,3) | empty |
| (2,6) | 2 ≤ 3 | merge, end = 6 | (1,6) | empty |
| (8,10) | 8 > 6 | save, start new | (8,10) | (1,6) |
| (9,11) | 9 ≤ 10 | merge, end = 11 | (8,11) | (1,6) |
| end | none | save curr | none | (1,6), (8,11) |

The answer is **(1,6), (8,11)**.

## 9. The Greedy Thinking Process

Every greedy solution comes from the same four questions.

![Four questions in order: the choice at each step, the greedy rule and whether it is safe. If it is safe sort and do one pass. If not use DP or backtracking](images/greedy-introduction/13-thinking-e107cfa8.png)

*Find the rule, prove it, then sort and scan.*

- **What choice is made at each step?** For example which activity comes next, or whether the next interval joins the current one.
- **What is the greedy rule?** The option that looks best right now, such as the earliest end time.
- **Can you prove it is safe?** Use stays ahead or the exchange argument, and try small tricky inputs like the coin example.
- **Apply it fast.** Sort by the key the rule uses, then make one pass.

> **Note:** If you find an input where the rule gives a worse answer, local choices can hurt later ones. Switch to DP or backtracking.

## 10. Code Implementation

`maxActivities` returns the largest number of activities that do not overlap. `mergeIntervals` returns the intervals after joining every overlapping group. Each pair is (start, end).

C# uses PascalCase names and Python uses snake_case names. Both functions sort the list they are given in place, so pass a copy if the original order matters.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int maxActivities(vector<vector<int>>& activities) {
    if (activities.empty()) {
        return 0;
    }
    sort(activities.begin(), activities.end(), [](const vector<int>& a, const vector<int>& b) {
        return a[1] < b[1];
    });
    int count = 1;
    int lastEnd = activities[0][1];
    for (int i = 1; i < (int)activities.size(); i++) {
        if (activities[i][0] >= lastEnd) {
            count++;
            lastEnd = activities[i][1];
        }
    }
    return count;
}

vector<vector<int>> mergeIntervals(vector<vector<int>>& intervals) {
    vector<vector<int>> result;
    if (intervals.empty()) {
        return result;
    }
    sort(intervals.begin(), intervals.end(), [](const vector<int>& a, const vector<int>& b) {
        return a[0] < b[0];
    });
    vector<int> curr = intervals[0];
    for (int i = 1; i < (int)intervals.size(); i++) {
        if (intervals[i][0] <= curr[1]) {
            curr[1] = max(curr[1], intervals[i][1]);
        } else {
            result.push_back(curr);
            curr = intervals[i];
        }
    }
    result.push_back(curr);
    return result;
}

int main() {
    vector<vector<int>> activities = {{1, 3}, {2, 5}, {3, 6}, {4, 7}, {5, 8}, {6, 9}};
    cout << maxActivities(activities) << endl;
    vector<vector<int>> intervals = {{1, 3}, {2, 6}, {8, 10}, {9, 11}};
    for (const vector<int>& interval : mergeIntervals(intervals)) {
        cout << "[" << interval[0] << ", " << interval[1] << "]" << endl;
    }
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int maxActivities(int[][] activities) {
        if (activities.length == 0) {
            return 0;
        }
        Arrays.sort(activities, (a, b) -> Integer.compare(a[1], b[1]));
        int count = 1;
        int lastEnd = activities[0][1];
        for (int i = 1; i < activities.length; i++) {
            if (activities[i][0] >= lastEnd) {
                count++;
                lastEnd = activities[i][1];
            }
        }
        return count;
    }

    static int[][] mergeIntervals(int[][] intervals) {
        if (intervals.length == 0) {
            return new int[0][];
        }
        Arrays.sort(intervals, (a, b) -> Integer.compare(a[0], b[0]));
        List<int[]> result = new ArrayList<>();
        int[] curr = intervals[0].clone();
        for (int i = 1; i < intervals.length; i++) {
            if (intervals[i][0] <= curr[1]) {
                curr[1] = Math.max(curr[1], intervals[i][1]);
            } else {
                result.add(curr);
                curr = intervals[i].clone();
            }
        }
        result.add(curr);
        return result.toArray(new int[0][]);
    }

    public static void main(String[] args) {
        int[][] activities = {{1, 3}, {2, 5}, {3, 6}, {4, 7}, {5, 8}, {6, 9}};
        System.out.println(maxActivities(activities));
        int[][] intervals = {{1, 3}, {2, 6}, {8, 10}, {9, 11}};
        for (int[] interval : mergeIntervals(intervals)) {
            System.out.println("[" + interval[0] + ", " + interval[1] + "]");
        }
    }
}
```

**python**

```python
def max_activities(activities):
    if not activities:
        return 0
    activities.sort(key=lambda a: a[1])
    count = 1
    last_end = activities[0][1]
    for i in range(1, len(activities)):
        if activities[i][0] >= last_end:
            count += 1
            last_end = activities[i][1]
    return count


def merge_intervals(intervals):
    if not intervals:
        return []
    intervals.sort(key=lambda a: a[0])
    result = []
    curr = intervals[0][:]
    for i in range(1, len(intervals)):
        if intervals[i][0] <= curr[1]:
            curr[1] = max(curr[1], intervals[i][1])
        else:
            result.append(curr)
            curr = intervals[i][:]
    result.append(curr)
    return result


if __name__ == "__main__":
    activities = [[1, 3], [2, 5], [3, 6], [4, 7], [5, 8], [6, 9]]
    print(max_activities(activities))
    intervals = [[1, 3], [2, 6], [8, 10], [9, 11]]
    for interval in merge_intervals(intervals):
        print(interval)
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static int MaxActivities(int[][] activities)
    {
        if (activities.Length == 0)
        {
            return 0;
        }
        Array.Sort(activities, (a, b) => a[1].CompareTo(b[1]));
        int count = 1;
        int lastEnd = activities[0][1];
        for (int i = 1; i < activities.Length; i++)
        {
            if (activities[i][0] >= lastEnd)
            {
                count++;
                lastEnd = activities[i][1];
            }
        }
        return count;
    }

    static int[][] MergeIntervals(int[][] intervals)
    {
        if (intervals.Length == 0)
        {
            return new int[0][];
        }
        Array.Sort(intervals, (a, b) => a[0].CompareTo(b[0]));
        List<int[]> result = new List<int[]>();
        int[] curr = (int[])intervals[0].Clone();
        for (int i = 1; i < intervals.Length; i++)
        {
            if (intervals[i][0] <= curr[1])
            {
                curr[1] = Math.Max(curr[1], intervals[i][1]);
            }
            else
            {
                result.Add(curr);
                curr = (int[])intervals[i].Clone();
            }
        }
        result.Add(curr);
        return result.ToArray();
    }

    static void Main()
    {
        int[][] activities = { new[] { 1, 3 }, new[] { 2, 5 }, new[] { 3, 6 }, new[] { 4, 7 }, new[] { 5, 8 }, new[] { 6, 9 } };
        Console.WriteLine(MaxActivities(activities));
        int[][] intervals = { new[] { 1, 3 }, new[] { 2, 6 }, new[] { 8, 10 }, new[] { 9, 11 } };
        foreach (int[] interval in MergeIntervals(intervals))
        {
            Console.WriteLine("[" + interval[0] + ", " + interval[1] + "]");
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

func maxActivities(activities [][]int) int {
	if len(activities) == 0 {
		return 0
	}
	sort.Slice(activities, func(a, b int) bool {
		return activities[a][1] < activities[b][1]
	})
	count := 1
	lastEnd := activities[0][1]
	for i := 1; i < len(activities); i++ {
		if activities[i][0] >= lastEnd {
			count++
			lastEnd = activities[i][1]
		}
	}
	return count
}

func mergeIntervals(intervals [][]int) [][]int {
	result := [][]int{}
	if len(intervals) == 0 {
		return result
	}
	sort.Slice(intervals, func(a, b int) bool {
		return intervals[a][0] < intervals[b][0]
	})
	curr := []int{intervals[0][0], intervals[0][1]}
	for i := 1; i < len(intervals); i++ {
		if intervals[i][0] <= curr[1] {
			curr[1] = max(curr[1], intervals[i][1])
		} else {
			result = append(result, curr)
			curr = []int{intervals[i][0], intervals[i][1]}
		}
	}
	result = append(result, curr)
	return result
}

func main() {
	activities := [][]int{{1, 3}, {2, 5}, {3, 6}, {4, 7}, {5, 8}, {6, 9}}
	fmt.Println(maxActivities(activities))
	intervals := [][]int{{1, 3}, {2, 6}, {8, 10}, {9, 11}}
	for _, interval := range mergeIntervals(intervals) {
		fmt.Printf("[%d, %d]\n", interval[0], interval[1])
	}
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

- Both functions return early on an empty list, because the code after the sort reads the first element.
- `maxActivities` sorts by end time (`a[1]`), picks the first activity, and sets `lastEnd` to its end.
- The check `activities[i][0] >= lastEnd` uses ≥, because an activity that starts exactly when the last one ends does not overlap.
- `mergeIntervals` sorts by start time (`a[0]`) and keeps a copy of the first interval in `curr`, so the input intervals themselves are not changed.
- The check `intervals[i][0] <= curr[1]` uses ≤, so touching intervals are joined. On overlap the end becomes the max of the two ends, because a later interval can sit fully inside `curr`.
- The last `curr` is added after the loop, because no later interval is left to trigger its save.
- `main` runs both dry run inputs. It prints 3 and then the merged intervals [1, 6] and [8, 11].

## 11. Time and Space Complexity

Both greedy solutions sort once and then scan once. The sort is the most expensive part.

| Approach | Time | Space | Why |
|---|---|---|---|
| Brute force activities | O(2ⁿ × n) | O(n) | 2ⁿ subsets, each checked in O(n) |
| Greedy activity selection | O(n log n) | O(1) extra | Sort, then one pass |
| Merge intervals | O(n log n) | O(n) | Sort, one pass, up to n intervals in the result |

Sorting n items costs O(n log n). The pass after it touches each item once, which is O(n). O(n log n) + O(n) = O(n log n), because the sort grows faster.

Activity selection keeps only `count` and `lastEnd`. So its extra space is O(1), not counting the memory the sort itself uses. Merge intervals builds a result that holds all n intervals when none overlap, so it needs O(n).

## 12. Common Mistakes

These are the bugs beginners hit most often with greedy problems.

- **Trusting a greedy rule without checking it.** Biggest coin first fails for coins 25, 10, 1 and amount 30. Fix: test small tricky cases and try an exchange argument before coding.
- **Sorting by the wrong key.** Sorting activities by start time fails on (1,10), (2,3), (4,5): it picks only (1,10), but (2,3) and (4,5) give 2. Fix: for the most non overlapping activities, sort by end time.
- **Mixing up ≥ with > or ≤ with `<`.** In activity selection (1,3) and (3,6) fit together. So use start ≥ `lastEnd`. In merge intervals touching intervals are joined. So use start ≤ `curr` end. Fix: read how the problem treats intervals that only touch.
- **Setting the end instead of taking the max.** Writing `curr[1] = intervals[i][1]` breaks on (1,10), (2,3): the merged end becomes 3 instead of 10. Fix: take the max of the two ends.
- **Forgetting the last interval or an empty list.** The final `curr` must be saved after the loop, and an empty list must return before the first element is read. Fix: add both checks.
- **Using greedy where DP is needed.** In 0/1 knapsack each item is taken whole or not at all. It has no safe greedy rule, and neither does coin change with any coin set. Fix: if you find a counter example, switch to DP.

## 13. When To Use It

Look for these signals in the problem statement.

- It asks for a **maximum or minimum**: the most activities, the fewest coins, the fewest removals.
- The input can be sorted by one key and then handled in one pass. Common keys are end time, start time, deadline and value per weight.
- Each step has a clear best local choice, and after taking it a smaller problem of the same kind is left.
- You can give a short reason why the local choice is never worse, such as an exchange argument.
- n can be 10⁵ or more, so an O(n log n) solution is needed and an O(n²) DP would be too slow.

### Classic Problems

- Activity selection, also called interval scheduling (the example above)
- Merge Intervals, LeetCode 56 (the example above)
- Non-overlapping Intervals, LeetCode 435 (remove the fewest intervals, solved by sorting by end time)
- Jump Game, LeetCode 55 (keep track of the farthest index you can reach)
- Fractional knapsack (take items in order of value per weight, splitting the last one)

## 14. Key Takeaways

- A greedy algorithm takes the choice that looks best right now at every step and never undoes it.
- It is correct only when the greedy choice property and optimal substructure both hold.
- Prove a rule with greedy stays ahead or the exchange argument. One counter example, like coins 25, 10, 1 for amount 30, proves it wrong.
- Activity selection: sort by end time and pick every activity that starts at or after the last picked end. The example gives 3 activities.
- Merge intervals: sort by start time and extend the current interval while the next one starts at or before its end. The example gives (1,6), (8,11).
- Most greedy solutions are a sort plus one pass: O(n log n) time instead of O(2ⁿ) brute force.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Jump Game II](https://leetcode.com/problems/jump-game-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/jump-game-ii.md) |
| 2 | [Minimum Add to Make Parentheses Valid](https://leetcode.com/problems/minimum-add-to-make-parentheses-valid/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Greedy/minimum-add-to-make-parentheses-valid.md) |
| 3 | [Gas Station](https://leetcode.com/problems/gas-station/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Greedy/gas-station.md) |
| 4 | [Task Scheduler](https://leetcode.com/problems/task-scheduler/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/task-scheduler.md) |
| 5 | [Minimum Cost to Hire K Workers](https://leetcode.com/problems/minimum-cost-to-hire-k-workers/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/minimum-cost-to-hire-k-workers.md) |
| 6 | [Candy](https://leetcode.com/problems/candy/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Greedy/candy.md) |
| 7 | [Minimum Number of Refueling Stops](https://leetcode.com/problems/minimum-number-of-refueling-stops/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Greedy/minimum-number-of-refueling-stops.md) |
