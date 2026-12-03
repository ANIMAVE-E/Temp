# Introduction to Intervals

> An interval is just a range with a start and an end, like a meeting from 2pm to 3pm, or the numbers from 5 to 9. Simple as that sounds, inte

Source: https://algorithmxlr8.io/dsa-topic/intervals-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/intervals-introduction-d8d12b996f8ce240a1dc.mp4)

[![Video lesson](images/intervals-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/intervals-introduction-d8d12b996f8ce240a1dc.mp4)

## Introduction

An **interval** is a range of values with a **start** and an **end**, written `[start, end]`. A meeting from 2 pm to 3 pm is an interval. So are the numbers from 5 to 9.

Think of a shared calendar. Before you book a room, you check whether your slot clashes with the others. If two bookings run into each other, you see them as one busy block. Interval problems ask a program to do exactly this.

Merging time ranges, booking rooms, finding clashes and finding common free time come up again and again in interviews. All of them rest on a few small ideas. You test for overlap, sort by start and walk once from left to right.

By the end of this doc you will be able to spot an interval problem, solve it by hand and code it in five languages.

![Intervals 1, 3 and 2, 6 overlap while 8, 10 stands apart. Merging gives 1, 6 and 8, 10.](images/intervals-introduction/01-overview-332fede8.png)

*Overlapping intervals join into one. Separate ones stay as they are.*

## 1. The Problem It Solves

We will use one problem all through this doc. Given `intervals = [[1, 3], [8, 10], [2, 6]]`, **merge every group of overlapping intervals** into one interval and return the result.

[1, 3] and [2, 6] share the points 2 and 3, so they become one block [1, 6]. [8, 10] touches nothing, so it stays alone. The answer is **[[1, 6], [8, 10]]**.

### The Naive Way

Without any order, the only safe plan is to compare every interval with every other one. You merge any pair that overlaps and repeat until no pair overlaps.

| Pair | Overlap? | Action |
|---|---|---|
| [1, 3] and [8, 10] | no | nothing |
| [1, 3] and [2, 6] | yes | merge into [1, 6] |
| [1, 6] and [8, 10] | no | nothing, done |

### Why the Naive Way Is Slow

With n intervals there are n × (n − 1) / 2 pairs. So one round of checks is already **O(n²)**. A merge can create a bigger interval that now overlaps something it did not touch before, so you may need several rounds.

For n = 100,000 intervals, one round is about 5 billion comparisons. The real trouble is that the input has no order. The program cannot tell which intervals could possibly meet.

## 2. The Core Idea

**Sort the intervals by their start.** After sorting, intervals that overlap sit next to each other. Now you can walk through the list once from left to right.

![The input order is 1, 3 then 8, 10 then 2, 6. Sorting by start gives 1, 3, 2, 6 and 8, 10.](images/intervals-introduction/02-sort-first-ed899b6b.png)

*Sorting by start puts [2, 6] right next to [1, 3].*

During the walk you keep a result list. For each interval you look only at the **last merged interval**. That is the one at the end of the result list.

![Decision chart. If the next start is at most the end of the last merged interval, extend it. Otherwise start a new merged interval.](images/intervals-introduction/03-core-idea-8899608c.png)

*Each interval either extends the last merged one or starts a new one.*

> 💡 **Sort by start. Then compare each interval only with the last merged one. If start ≤ last end, extend it to max(last end, end). Otherwise start a new one.**

Why is one comparison enough? Say the current interval starts after the last merged one ends. Every later interval starts at least as late, so it also starts after that end. Nothing can reach back to the last merged interval any more, so it is finished.

Why take the max of the two ends? A sorted start tells you nothing about the end. In [[1, 10], [2, 4]] the second interval sits fully inside the first. The merged end must stay 10 and not drop to 4.

## 3. What Is an Interval

An interval `[start, end]` holds every value from start to end, with **both ends included**. Such ranges are called **closed intervals**. Almost all interview problems use them.

![The interval 2, 5 with start 2, end 5 and the inside points 3 and 4.](images/intervals-introduction/04-interval-parts-0ac2ae76.png)

*[2, 5] covers 2, 3, 4 and 5.*

For example, [2, 5] covers 2, 3, 4 and 5. A meeting [9, 10] fills the whole hour from 9 to 10. Two numbers are all you need to describe the range.

### How Intervals Look in Code

One interval is a small array of two numbers, such as `[2, 5]`. Index 0 holds the start and index 1 holds the end. So `interval[0]` is the start and `interval[1]` is the end.

A list of intervals is an array of these pairs, such as `[[1, 3], [8, 10], [2, 6]]`. Most interval problems give you exactly this shape. A valid interval always has start ≤ end.

## 4. When Do Two Intervals Overlap

Two intervals **overlap** when they share at least one point. Every interval problem is built on this one test, so it is worth getting it exactly right.

![Three cases. 1, 5 and 4, 8 overlap from 4 to 5. 1, 3 and 6, 9 are apart. 1, 5 and 5, 8 touch at 5.](images/intervals-introduction/05-overlap-cases-5c6e1e38.png)

*Two intervals can overlap, sit apart or only touch at one point.*

### Think About When They Do Not Overlap

It is easier to describe the opposite. Two intervals are **apart** only when one ends before the other starts. That means `a[1] < b[0]` or `b[1] < a[0]`. In every other case they share a point.

![Decision chart. If a ends before b starts, they are apart. If b ends before a starts, they are apart too. Otherwise they overlap.](images/intervals-introduction/06-overlap-test-2ee7a535.png)

*Rule out the two apart cases and what is left is an overlap.*

Flip both conditions and join them with "and". That gives the overlap test: **`a[0] ≤ b[1]` and `b[0] ≤ a[1]`**. Check it on the three cases above.

| a | b | a[0] ≤ b[1] | b[0] ≤ a[1] | Result |
|---|---|---|---|---|
| [1, 5] | [4, 8] | 1 ≤ 8 yes | 4 ≤ 5 yes | overlap |
| [1, 3] | [6, 9] | 1 ≤ 9 yes | 6 ≤ 3 no | apart |
| [1, 5] | [5, 8] | 1 ≤ 8 yes | 5 ≤ 5 yes | overlap, they touch |

> **Note:** Intervals that only **touch**, like [1, 5] and [5, 8], count as overlapping with ≤. Some problems say touching intervals do not clash. A meeting that ends at 10 and one that starts at 10 is the usual example. In such problems use < instead of ≤. Always read which rule the problem wants.

## 5. Step by Step Example

Let us merge `intervals = [[1, 3], [8, 10], [2, 6]]`. First sort by start to get `[[1, 3], [2, 6], [8, 10]]`. The `result` list starts empty. "Last" always means the last interval inside `result`.

### The First Interval

The current interval is [1, 3]. `result` is empty, so there is nothing to compare with. We add it, so `result = [[1, 3]]`.

![The sorted list with 1, 3 at i=0 as the current interval. The result becomes 1, 3.](images/intervals-introduction/07-merge-step-1-c70a0e01.png)

*The first interval always starts the result.*

### An Overlap

The current interval is [2, 6] and the last merged interval is [1, 3]. Its end is 3 and 2 ≤ 3, so they overlap. Extend the end to max(3, 6) = 6. The last interval becomes [1, 6].

![The current 2, 6 overlaps the last merged 1, 3 because 2 ≤ 3. The end grows to 6 and the result is 1, 6.](images/intervals-introduction/08-merge-step-2-9f65fe89.png)

*2 ≤ 3, so [1, 3] grows to [1, 6].*

### No Overlap

The current interval is [8, 10] and the last merged interval is [1, 6]. Since 8 > 6, they do not overlap. [1, 6] is now final, and [8, 10] is added as a new interval.

![The current 8, 10 starts after the last merged 1, 6 ends. It is added, and the result becomes 1, 6 and 8, 10.](images/intervals-introduction/09-merge-step-3-686d7749.png)

*8 > 6, so [8, 10] starts a new merged interval.*

| Step | Current | Last merged | Check | Action | result |
|---|---|---|---|---|---|
| 1 | [1, 3] | none | result empty | add | [1, 3] |
| 2 | [2, 6] | [1, 3] | 2 ≤ 3, overlap | end = max(3, 6) = 6 | [1, 6] |
| 3 | [8, 10] | [1, 6] | 8 > 6, apart | add | [1, 6], [8, 10] |

The walk is over and the answer is **[[1, 6], [8, 10]]**. It matches the naive way, but it needs only one sort and one pass.

## 6. Related Interval Problems

Three more classic problems use the same overlap test and the same left to right pass over sorted input.

### Insert a new interval

You get a list that is **already sorted and has no overlaps**, plus one new interval. Add the new interval and merge whatever it overlaps. The list is already sorted, so no sort is needed.

- **Before**: copy every interval that ends before the new one starts (`end < start`).
- **Merge**: while an interval starts at or before the new end (`start ≤ end`), grow the new interval to the smaller start and the bigger end.
- **After**: add the grown new interval, then copy everything that is left.

Let us insert [4, 8] into `[[1, 2], [3, 5], [6, 7], [8, 10], [12, 16]]`. [1, 2] ends at 2  10, so merging stops.

![Inserting 4, 8. 1, 2 comes before it. 3, 5, 6, 7 and 8, 10 merge into 3, 10. 12, 16 comes after.](images/intervals-introduction/10-insert-9992f45d.png)

*The result is [1, 2], [3, 10] and [12, 16].*

### Can one person attend all meetings

Given meeting times, decide whether any two clash. Sort by start, then compare each meeting with the one just before it. If a meeting starts before the previous one ends, there is a clash.

Take `[[0, 30], [5, 10], [15, 20]]`. It is already sorted. The meeting [5, 10] starts at 5, before [0, 30] ends at 30. So the answer is **false**. For `[[7, 10], [2, 4]]` the sorted order is [2, 4] then [7, 10]. 7 is not less than 4, so the answer is **true**.

![Meetings 0, 30, 5, 10 and 15, 20. Since 5 is less than 30 there is a clash, so the answer is false.](images/intervals-introduction/11-attend-all-689c4507.png)

*[5, 10] starts before [0, 30] ends.*

This check uses < and not ≤. A meeting that ends at 10 does not clash with one that starts at 10, so here touching is allowed.

### Intersection of two lists

You get two lists `a` and `b`. Each one is sorted and has no overlaps inside it. Find every range that is covered by both lists. Walk both lists with two pointers, `i` in `a` and `j` in `b`.

- The shared part of `a[i]` and `b[j]` runs from `lo = max(starts)` to `hi = min(ends)`.
- If `lo ≤ hi`, add `[lo, hi]`. Otherwise the two do not overlap.
- Move the pointer of the interval that **ends first**. It cannot meet any later interval of the other list. Those all start after the other current interval ends, and that is later than this one ends.

| a[i] | b[j] | lo | hi | Add | Move |
|---|---|---|---|---|---|
| [0, 2] | [1, 5] | 1 | 2 | [1, 2] | i, 2 < 5 |
| [5, 10] | [1, 5] | 5 | 5 | [5, 5] | j, 5 < 10 |
| [5, 10] | [8, 12] | 8 | 10 | [8, 10] | i, 10 < 12 |

![For 5, 10 and 8, 12 we get lo = max(5, 8) = 8 and hi = min(10, 12) = 10. So 8, 10 is added.](images/intervals-introduction/12-intersection-f5f9f60d.png)

*The shared part runs from the bigger start to the smaller end.*

For `a = [[0, 2], [5, 10]]` and `b = [[1, 5], [8, 12]]` the answer is **[[1, 2], [5, 5], [8, 10]]**. [5, 5] is a single point. It is kept because the intervals are closed.

> **Note:** A fourth question asks how many intervals overlap at the busiest moment, for example how many meeting rooms you need. It is solved with **line sweep**. Turn every start into +1 and every end into −1, then scan them in time order. Line sweep has its own lesson next.

## 7. Code Implementation

`overlaps` tests two intervals. `merge` merges a list (it sorts the input in place). `insert` adds a new interval to a sorted list without overlaps. `canAttendAll` checks for clashing meetings. `intersect` returns the shared ranges of two sorted lists.

C# uses PascalCase names. Python uses snake_case names such as `can_attend_all` and `new_interval`. Go needs version 1.21 or newer for the built in `min` and `max`. In every language `main` runs the examples from this doc and prints the results.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

bool overlaps(const vector<int>& a, const vector<int>& b) {
    return a[0] <= b[1] && b[0] <= a[1];
}

vector<vector<int>> merge(vector<vector<int>>& intervals) {
    sort(intervals.begin(), intervals.end(), [](const vector<int>& a, const vector<int>& b) {
        return a[0] < b[0];
    });
    vector<vector<int>> result;
    for (const auto& interval : intervals) {
        int start = interval[0], end = interval[1];
        if (!result.empty() && start <= result.back()[1]) {
            result.back()[1] = max(result.back()[1], end);
        } else {
            result.push_back({start, end});
        }
    }
    return result;
}

vector<vector<int>> insert(const vector<vector<int>>& intervals, const vector<int>& newInterval) {
    vector<vector<int>> result;
    int i = 0, n = intervals.size();
    int start = newInterval[0], end = newInterval[1];
    while (i < n && intervals[i][1] < start) {
        result.push_back(intervals[i]);
        i++;
    }
    while (i < n && intervals[i][0] <= end) {
        start = min(start, intervals[i][0]);
        end = max(end, intervals[i][1]);
        i++;
    }
    result.push_back({start, end});
    while (i < n) {
        result.push_back(intervals[i]);
        i++;
    }
    return result;
}

bool canAttendAll(vector<vector<int>>& intervals) {
    sort(intervals.begin(), intervals.end(), [](const vector<int>& a, const vector<int>& b) {
        return a[0] < b[0];
    });
    for (int i = 1; i < (int)intervals.size(); i++) {
        if (intervals[i][0] < intervals[i - 1][1]) {
            return false;
        }
    }
    return true;
}

vector<vector<int>> intersect(const vector<vector<int>>& a, const vector<vector<int>>& b) {
    int i = 0, j = 0;
    vector<vector<int>> result;
    while (i < (int)a.size() && j < (int)b.size()) {
        int lo = max(a[i][0], b[j][0]);
        int hi = min(a[i][1], b[j][1]);
        if (lo <= hi) {
            result.push_back({lo, hi});
        }
        if (a[i][1] < b[j][1]) {
            i++;
        } else {
            j++;
        }
    }
    return result;
}

void printList(const vector<vector<int>>& list) {
    cout << "[";
    for (size_t k = 0; k < list.size(); k++) {
        if (k > 0) cout << ", ";
        cout << "[" << list[k][0] << ", " << list[k][1] << "]";
    }
    cout << "]" << endl;
}

int main() {
    cout << boolalpha;
    cout << overlaps({1, 5}, {4, 8}) << " " << overlaps({1, 3}, {6, 9}) << " " << overlaps({1, 5}, {5, 8}) << endl;
    vector<vector<int>> intervals = {{1, 3}, {8, 10}, {2, 6}};
    printList(merge(intervals));
    printList(insert({{1, 2}, {3, 5}, {6, 7}, {8, 10}, {12, 16}}, {4, 8}));
    vector<vector<int>> meetings = {{0, 30}, {5, 10}, {15, 20}};
    vector<vector<int>> other = {{7, 10}, {2, 4}};
    cout << canAttendAll(meetings) << " " << canAttendAll(other) << endl;
    printList(intersect({{0, 2}, {5, 10}}, {{1, 5}, {8, 12}}));
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static boolean overlaps(int[] a, int[] b) {
        return a[0] <= b[1] && b[0] <= a[1];
    }

    static int[][] merge(int[][] intervals) {
        Arrays.sort(intervals, (a, b) -> Integer.compare(a[0], b[0]));
        List<int[]> result = new ArrayList<>();
        for (int[] interval : intervals) {
            int start = interval[0], end = interval[1];
            if (!result.isEmpty() && start <= result.get(result.size() - 1)[1]) {
                int[] last = result.get(result.size() - 1);
                last[1] = Math.max(last[1], end);
            } else {
                result.add(new int[]{start, end});
            }
        }
        return result.toArray(new int[0][]);
    }

    static int[][] insert(int[][] intervals, int[] newInterval) {
        List<int[]> result = new ArrayList<>();
        int i = 0, n = intervals.length;
        int start = newInterval[0], end = newInterval[1];
        while (i < n && intervals[i][1] < start) {
            result.add(intervals[i]);
            i++;
        }
        while (i < n && intervals[i][0] <= end) {
            start = Math.min(start, intervals[i][0]);
            end = Math.max(end, intervals[i][1]);
            i++;
        }
        result.add(new int[]{start, end});
        while (i < n) {
            result.add(intervals[i]);
            i++;
        }
        return result.toArray(new int[0][]);
    }

    static boolean canAttendAll(int[][] intervals) {
        Arrays.sort(intervals, (a, b) -> Integer.compare(a[0], b[0]));
        for (int i = 1; i < intervals.length; i++) {
            if (intervals[i][0] < intervals[i - 1][1]) {
                return false;
            }
        }
        return true;
    }

    static int[][] intersect(int[][] a, int[][] b) {
        int i = 0, j = 0;
        List<int[]> result = new ArrayList<>();
        while (i < a.length && j < b.length) {
            int lo = Math.max(a[i][0], b[j][0]);
            int hi = Math.min(a[i][1], b[j][1]);
            if (lo <= hi) {
                result.add(new int[]{lo, hi});
            }
            if (a[i][1] < b[j][1]) {
                i++;
            } else {
                j++;
            }
        }
        return result.toArray(new int[0][]);
    }

    static String show(int[][] list) {
        StringBuilder sb = new StringBuilder("[");
        for (int k = 0; k < list.length; k++) {
            if (k > 0) sb.append(", ");
            sb.append("[").append(list[k][0]).append(", ").append(list[k][1]).append("]");
        }
        return sb.append("]").toString();
    }

    public static void main(String[] args) {
        System.out.println(overlaps(new int[]{1, 5}, new int[]{4, 8}) + " " + overlaps(new int[]{1, 3}, new int[]{6, 9}) + " " + overlaps(new int[]{1, 5}, new int[]{5, 8}));
        System.out.println(show(merge(new int[][]{{1, 3}, {8, 10}, {2, 6}})));
        System.out.println(show(insert(new int[][]{{1, 2}, {3, 5}, {6, 7}, {8, 10}, {12, 16}}, new int[]{4, 8})));
        System.out.println(canAttendAll(new int[][]{{0, 30}, {5, 10}, {15, 20}}) + " " + canAttendAll(new int[][]{{7, 10}, {2, 4}}));
        System.out.println(show(intersect(new int[][]{{0, 2}, {5, 10}}, new int[][]{{1, 5}, {8, 12}})));
    }
}
```

**python**

```python
def overlaps(a, b):
    return a[0] <= b[1] and b[0] <= a[1]

def merge(intervals):
    intervals.sort(key=lambda x: x[0])
    result = []
    for start, end in intervals:
        if result and start <= result[-1][1]:
            result[-1][1] = max(result[-1][1], end)
        else:
            result.append([start, end])
    return result

def insert(intervals, new_interval):
    result = []
    i, n = 0, len(intervals)
    start, end = new_interval
    while i < n and intervals[i][1] < start:
        result.append(intervals[i])
        i += 1
    while i < n and intervals[i][0] <= end:
        start = min(start, intervals[i][0])
        end = max(end, intervals[i][1])
        i += 1
    result.append([start, end])
    while i < n:
        result.append(intervals[i])
        i += 1
    return result

def can_attend_all(intervals):
    intervals.sort(key=lambda x: x[0])
    for i in range(1, len(intervals)):
        if intervals[i][0] < intervals[i - 1][1]:
            return False
    return True

def intersect(a, b):
    i = j = 0
    result = []
    while i < len(a) and j < len(b):
        lo = max(a[i][0], b[j][0])
        hi = min(a[i][1], b[j][1])
        if lo <= hi:
            result.append([lo, hi])
        if a[i][1] < b[j][1]:
            i += 1
        else:
            j += 1
    return result


if __name__ == "__main__":
    print(overlaps([1, 5], [4, 8]), overlaps([1, 3], [6, 9]), overlaps([1, 5], [5, 8]))
    print(merge([[1, 3], [8, 10], [2, 6]]))
    print(insert([[1, 2], [3, 5], [6, 7], [8, 10], [12, 16]], [4, 8]))
    print(can_attend_all([[0, 30], [5, 10], [15, 20]]), can_attend_all([[7, 10], [2, 4]]))
    print(intersect([[0, 2], [5, 10]], [[1, 5], [8, 12]]))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Program
{
    static bool Overlaps(int[] a, int[] b)
    {
        return a[0] <= b[1] && b[0] <= a[1];
    }

    static int[][] Merge(int[][] intervals)
    {
        Array.Sort(intervals, (a, b) => a[0].CompareTo(b[0]));
        var result = new List<int[]>();
        foreach (int[] interval in intervals)
        {
            int start = interval[0], end = interval[1];
            if (result.Count > 0 && start <= result[result.Count - 1][1])
            {
                int[] last = result[result.Count - 1];
                last[1] = Math.Max(last[1], end);
            }
            else
            {
                result.Add(new int[] { start, end });
            }
        }
        return result.ToArray();
    }

    static int[][] Insert(int[][] intervals, int[] newInterval)
    {
        var result = new List<int[]>();
        int i = 0, n = intervals.Length;
        int start = newInterval[0], end = newInterval[1];
        while (i < n && intervals[i][1] < start)
        {
            result.Add(intervals[i]);
            i++;
        }
        while (i < n && intervals[i][0] <= end)
        {
            start = Math.Min(start, intervals[i][0]);
            end = Math.Max(end, intervals[i][1]);
            i++;
        }
        result.Add(new int[] { start, end });
        while (i < n)
        {
            result.Add(intervals[i]);
            i++;
        }
        return result.ToArray();
    }

    static bool CanAttendAll(int[][] intervals)
    {
        Array.Sort(intervals, (a, b) => a[0].CompareTo(b[0]));
        for (int i = 1; i < intervals.Length; i++)
        {
            if (intervals[i][0] < intervals[i - 1][1])
            {
                return false;
            }
        }
        return true;
    }

    static int[][] Intersect(int[][] a, int[][] b)
    {
        int i = 0, j = 0;
        var result = new List<int[]>();
        while (i < a.Length && j < b.Length)
        {
            int lo = Math.Max(a[i][0], b[j][0]);
            int hi = Math.Min(a[i][1], b[j][1]);
            if (lo <= hi)
            {
                result.Add(new int[] { lo, hi });
            }
            if (a[i][1] < b[j][1])
            {
                i++;
            }
            else
            {
                j++;
            }
        }
        return result.ToArray();
    }

    static string Show(int[][] list)
    {
        return "[" + string.Join(", ", list.Select(p => "[" + p[0] + ", " + p[1] + "]")) + "]";
    }

    static string Lower(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main()
    {
        Console.WriteLine(Lower(Overlaps(new[] { 1, 5 }, new[] { 4, 8 })) + " " + Lower(Overlaps(new[] { 1, 3 }, new[] { 6, 9 })) + " " + Lower(Overlaps(new[] { 1, 5 }, new[] { 5, 8 })));
        Console.WriteLine(Show(Merge(new int[][] { new[] { 1, 3 }, new[] { 8, 10 }, new[] { 2, 6 } })));
        Console.WriteLine(Show(Insert(new int[][] { new[] { 1, 2 }, new[] { 3, 5 }, new[] { 6, 7 }, new[] { 8, 10 }, new[] { 12, 16 } }, new[] { 4, 8 })));
        Console.WriteLine(Lower(CanAttendAll(new int[][] { new[] { 0, 30 }, new[] { 5, 10 }, new[] { 15, 20 } })) + " " + Lower(CanAttendAll(new int[][] { new[] { 7, 10 }, new[] { 2, 4 } })));
        Console.WriteLine(Show(Intersect(new int[][] { new[] { 0, 2 }, new[] { 5, 10 } }, new int[][] { new[] { 1, 5 }, new[] { 8, 12 } })));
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

func overlaps(a, b []int) bool {
	return a[0] <= b[1] && b[0] <= a[1]
}

func merge(intervals [][]int) [][]int {
	sort.Slice(intervals, func(x, y int) bool {
		return intervals[x][0] < intervals[y][0]
	})
	result := [][]int{}
	for _, interval := range intervals {
		start, end := interval[0], interval[1]
		if len(result) > 0 && start <= result[len(result)-1][1] {
			last := result[len(result)-1]
			last[1] = max(last[1], end)
		} else {
			result = append(result, []int{start, end})
		}
	}
	return result
}

func insert(intervals [][]int, newInterval []int) [][]int {
	result := [][]int{}
	i, n := 0, len(intervals)
	start, end := newInterval[0], newInterval[1]
	for i < n && intervals[i][1] < start {
		result = append(result, intervals[i])
		i++
	}
	for i < n && intervals[i][0] <= end {
		start = min(start, intervals[i][0])
		end = max(end, intervals[i][1])
		i++
	}
	result = append(result, []int{start, end})
	for i < n {
		result = append(result, intervals[i])
		i++
	}
	return result
}

func canAttendAll(intervals [][]int) bool {
	sort.Slice(intervals, func(x, y int) bool {
		return intervals[x][0] < intervals[y][0]
	})
	for i := 1; i < len(intervals); i++ {
		if intervals[i][0] < intervals[i-1][1] {
			return false
		}
	}
	return true
}

func intersect(a, b [][]int) [][]int {
	i, j := 0, 0
	result := [][]int{}
	for i < len(a) && j < len(b) {
		lo := max(a[i][0], b[j][0])
		hi := min(a[i][1], b[j][1])
		if lo <= hi {
			result = append(result, []int{lo, hi})
		}
		if a[i][1] < b[j][1] {
			i++
		} else {
			j++
		}
	}
	return result
}

func show(list [][]int) string {
	s := "["
	for k, p := range list {
		if k > 0 {
			s += ", "
		}
		s += fmt.Sprintf("[%d, %d]", p[0], p[1])
	}
	return s + "]"
}

func main() {
	fmt.Println(overlaps([]int{1, 5}, []int{4, 8}), overlaps([]int{1, 3}, []int{6, 9}), overlaps([]int{1, 5}, []int{5, 8}))
	fmt.Println(show(merge([][]int{{1, 3}, {8, 10}, {2, 6}})))
	fmt.Println(show(insert([][]int{{1, 2}, {3, 5}, {6, 7}, {8, 10}, {12, 16}}, []int{4, 8})))
	fmt.Println(canAttendAll([][]int{{0, 30}, {5, 10}, {15, 20}}), canAttendAll([][]int{{7, 10}, {2, 4}}))
	fmt.Println(show(intersect([][]int{{0, 2}, {5, 10}}, [][]int{{1, 5}, {8, 12}})))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

```

- `overlaps` is the rule from section 4: `a[0] ≤ b[1]` and `b[0] ≤ a[1]`.
- `merge` sorts by start. Then for each interval it either stretches the last result to `max(last end, end)` or appends a new pair. It writes into a new result pair, so it never changes the input pairs.
- Java compares starts with `Integer.compare` instead of `a[0] - b[0]`. The subtraction can overflow for very large or negative values and then sort in the wrong order.
- `insert` keeps the new interval in two local variables `start` and `end`, so the caller's array is not changed. Its three loops are the before, merge and after phases.
- `canAttendAll` returns false on the first meeting that starts before the previous one ends.
- `intersect` adds `[lo, hi]` only when `lo ≤ hi`. Then it moves the pointer whose interval ends first.
- The output matches the dry runs. `overlaps` prints true, false and true for the three cases in section 4. `merge` prints `[[1, 6], [8, 10]]` and `insert` prints `[[1, 2], [3, 10], [12, 16]]`. `canAttendAll` prints false for the first meetings and true for the second. `intersect` prints `[[1, 2], [5, 5], [8, 10]]`. Python shows True and False with a capital letter.

## 8. Time and Space Complexity

For problems that start with a sort, the sort is the most expensive step. The walk after it touches each interval once.

| Operation | Time | Space | Why |
|---|---|---|---|
| Overlap test | O(1) | O(1) | Two comparisons |
| Naive merge | O(n²) or more | O(n) | Every pair per round, maybe many rounds |
| Merge | O(n log n) | O(n) | Sort, then one pass; output holds up to n intervals |
| Insert | O(n) | O(n) | Input already sorted, one pass, new list |
| Can attend all | O(n log n) | O(1) extra | Sort, then one pass over neighbours |
| Intersection | O(n + m) | O(n + m) | Each step moves i or j forward |

For merge, sorting costs O(n log n) and the walk costs O(n). So the total is O(n log n). The result list can hold all n intervals when none of them overlap.

Insert has no sort. Its three loops together move `i` from 0 to n only once, so it is O(n).

In intersection, every step moves `i` or `j` forward by one. So there are at most n + m steps, where n and m are the two list lengths.

The sort itself also needs some memory, and that depends on the language. C++ `std::sort` uses O(log n) stack. The sorts in Java for objects and in Python can use up to O(n) extra memory.

## 9. Common Mistakes

These are the bugs beginners hit most often with intervals.

- **Forgetting to sort.** Comparing neighbours in unsorted input misses overlaps such as [1, 3] and [2, 6] in [[1, 3], [8, 10], [2, 6]]. Fix: sort by start first, unless the problem says the list is already sorted.
- **Setting the merged end to the current end.** Writing `last end = end` turns [[1, 10], [2, 4]] into [1, 4]. Fix: use `max(last end, end)`.
- **Wrong touching rule.** Using < where the problem wants ≤ (or the other way) changes the answer for [1, 5] and [5, 8]. Fix: decide whether touching counts before you write the comparison.
- **Comparing with the previous input interval instead of the last merged one.** In [[1, 10], [2, 3], [4, 5]] the interval [4, 5] does not overlap [2, 3] but does overlap the merged [1, 10]. Fix: always compare with the last interval in the result.
- **Overflow in the Java comparator.** `(a, b) -> a[0] - b[0]` can overflow for values near the int limits. Fix: use `Integer.compare(a[0], b[0])`.
- **Changing input the caller still needs.** Sorting in place or editing the new interval array changes the caller's data. Fix: copy first when the input must stay the same, and keep the new interval in local variables.

## 10. When To Use It

Look for these signals in the problem statement.

- The input is a list of **ranges, pairs or time slots** with a start and an end.
- It asks you to **merge** or **insert** ranges. It may also ask you to find **clashes**, **common** time or **free** gaps.
- The story talks about meetings, bookings, schedules or calendars. It may also mention tasks with start and end times.
- It asks how many ranges overlap at once or how many rooms are needed. That points to line sweep.

![Decision chart. First check that the input is a list of ranges. If you need the busiest moment, use line sweep. Otherwise sort by start and compare with the last result.](images/intervals-introduction/13-when-to-use-c924b799.png)

*First check for ranges, then check whether you need a count of overlaps.*

### Classic Problems

- Merge Intervals, LeetCode 56 (the dry run above)
- Insert Interval, LeetCode 57
- Meeting Rooms, LeetCode 252 (can attend all)
- Interval List Intersections, LeetCode 986
- Meeting Rooms II, LeetCode 253 (rooms needed, line sweep)

## 11. Key Takeaways

- An interval `[start, end]` is a range with both ends included.
- Two intervals overlap when `a[0] ≤ b[1]` and `b[0] ≤ a[1]`. Decide whether touching counts before coding.
- Sort by start first. Then overlapping intervals sit next to each other and one pass is enough.
- Merge compares each interval with the last merged one. It either extends it to the max end or starts a new one.
- Insert works in three phases (before, merge, after) in O(n). Intersection walks two lists with two pointers in O(n + m).
- Merge and clash checks cost O(n log n) because of the sort. Counting overlaps at once uses line sweep.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Merge Intervals](https://leetcode.com/problems/merge-intervals/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Intervals/merge-intervals.md) |
| 2 | [Insert Interval](https://leetcode.com/problems/insert-interval/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Intervals/insert-interval.md) |
| 3 | [Minimum Number of Arrows to Burst Balloons](https://leetcode.com/problems/minimum-number-of-arrows-to-burst-balloons/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/minimum-number-of-arrows-to-burst-balloons.md) |
| 4 | [Maximum Number of Events That Can Be Attended](https://leetcode.com/problems/maximum-number-of-events-that-can-be-attended/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Intervals/maximum-number-of-events-that-can-be-attended.md) |
| 5 | [Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Intervals/non-overlapping-intervals.md) |
