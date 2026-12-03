# Introduction to Line Sweep

*Intervals › Line Sweep*

> Line sweep is a beautiful technique for problems about overlapping ranges. Imagine a vertical line sweeping across a timeline from left to right,

Source: https://algorithmxlr8.io/dsa-topic/intervals-line-sweep

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/intervals-line-sweep-7bc6d11438581b6fcdf5.mp4)

[![Video lesson](images/intervals-line-sweep/video-poster.webp)](https://media.algorithmxlr8.io/dsa/intervals-line-sweep-7bc6d11438581b6fcdf5.mp4)

## Introduction

**Line sweep** is a technique for problems about overlapping ranges. You turn every interval into a start moment and an end moment. Then you walk through those moments in time order and keep a running count.

Think of a guard at the door of a hall. He does not watch every person all the time. He adds one when someone walks in and subtracts one when someone walks out. His counter always tells him how many people are inside.

Interview favourites like Meeting Rooms II, Car Pooling and The Skyline Problem are line sweep in disguise. It replaces a slow O(n²) check of every start against every interval with **O(n log n)** work, and sometimes even O(n).

By the end you will be able to spot a line sweep question and solve it with one sort and one simple loop.

![Three intervals from 1 to 4, 2 to 5 and 7 to 9 become 6 events sorted by time. The sweep adds 1 at each start and subtracts 1 at each end, and the peak count is 2.](images/intervals-line-sweep/01-overview-71119b99.png)

*The running count peaks at 2, so at most 2 intervals are active at once.*

## 1. The Problem It Solves

We will use one problem throughout this doc. Given `intervals = [[1, 4], [2, 5], [7, 9]]`, find the **largest number of intervals that are active at the same moment**.

An **interval** `[start, end]` is a range of time, like a meeting. In this doc an interval is active from `start` up to `end`, but not at `end` itself. So a meeting that ends at 5 has already left when another one starts at 5.

### The Naive Way

The count can only go up when an interval starts. So the busiest moment is always at some start time. The naive way checks every start time and counts how many intervals contain it.

| Start time | Intervals active there | Count |
|---|---|---|
| 1 | [1, 4] | 1 |
| 2 | [1, 4] and [2, 5] | **2** |
| 7 | [7, 9] | 1 |

The biggest count is **2**, so the answer is 2. This works, but every start time has to look at every interval again.

![The naive way checks times 1, 2 and 7 against all 3 intervals. It counts 1, 2 and 1 and makes 3 × 3 = 9 checks.](images/intervals-line-sweep/02-naive-3f7dd2e7.png)

*The naive way compares every start time with every interval and needs 9 checks.*

### Why the Naive Way Is Slow

With n intervals there are n start times. Each one checks all n intervals. That is n × n work, which we write as **O(n²)**.

For n = 100,000 meetings that is 10 billion checks. Most of that work is repeated. The count at time 2 is almost the same as the count at time 1.

## 2. The Core Idea

Stop thinking about whole intervals. Split each interval into two **events**: a start event that adds 1 and an end event that subtracts 1.

An event is a pair `(time, change)`. The interval [2, 5] becomes `(2, +1)` and `(5, −1)`.

![Interval 2, 5 splits into a start event (2, +1) and an end event (5, −1). The active count at time t is the starts seen so far minus the ends seen so far.](images/intervals-line-sweep/03-core-idea-6cedb066.png)

*One interval becomes two events and the running count is starts minus ends.*

Now imagine a vertical line that moves from left to right over the time axis. Whenever it reaches an event, it adds that event's change to a running count called `active`.

> 💡 **active = number of starts passed − number of ends passed.** The biggest value of `active` is the most intervals that overlap at once.

Why is this always correct? An interval is active at time t when it has started and has not ended yet. Every interval that has ended must have started earlier. So starts passed minus ends passed is exactly the number still running.

The count changes only at the 2n event times and never between them. So we do not check every moment. We visit just the 2n events in time order.

## 3. How It Works

Every line sweep follows the same three steps.

- **Build events**: for each interval add `(start, +1)` and `(end, −1)`. n intervals give 2n events.
- **Sort** the events by time. Events at the same time need a tie rule, explained in the next section.
- **Sweep**: walk the sorted events and add each change to `active`. After each event record `best = max(best, active)`.

For our three intervals the 6 events after sorting are (1, +1), (2, +1), (4, −1), (5, −1), (7, +1), (9, −1). We call them e0 to e5.

![Six sorted events. e0 (1, +1) and e1 (2, +1) are starts. e2 (4, −1) and e3 (5, −1) are ends. e4 (7, +1) is a start and e5 (9, −1) is an end.](images/intervals-line-sweep/04-events-sorted-d875838f.png)

*The 6 events sorted by time with starts in blue and ends in red.*

C++ and Python compare pairs by the first value and then by the second. The Java, C# and Go code below sorts the same way. That one detail decides how ties are broken.

> **Note:** After the last event `active` is always 0, because every start has a matching end. So the answer is the peak `best` and not the final count.

## 4. Ties at the Same Time

What happens when one interval ends at the exact moment another begins? Take [1, 5] and [5, 8]. Both have an event at time 5. The order in which we process them changes the answer.

![Intervals 1, 5 and 5, 8 meet at 5. End first gives counts 1, 0, 1 and a peak of 1. Start first gives 1, 2, 1 and a peak of 2.](images/intervals-line-sweep/05-tie-ea7ba78f.png)

*End first needs 1 room, but start first shows a clash that is not real.*

**End first**: the count goes 1 → 0 → 1 and the peak is 1. One meeting room is enough, because the first meeting has left when the second one starts.

**Start first**: the count goes 1 → 2 → 1 and the peak is 2. That reports a clash that never happened.

In the pair `(time, change)` the value −1 is smaller than +1. So a plain sort already puts the end before the start at the same time. That is exactly the rule we want for meetings, because the end time is not included.

> 💡 Decide first whether touching at one point counts as an overlap. If it does not, process ends before starts at the same time. If it does, process starts before ends.

Some problems count both ends as included. There, two meetings that touch at time 5 are both present at 5. In that case sort +1 before −1 at the same time. With whole numbers you can instead put the end event at `end + 1`.

## 5. Step by Step Example

Let us sweep the 6 sorted events of `[[1, 4], [2, 5], [7, 9]]`. We keep two variables. `active` is the number of intervals running now. `best` is the biggest `active` seen so far. Both start at 0.

### Two Intervals Start

e0 = (1, +1): [1, 4] starts. `active` = 0 + 1 = 1 and `best` = 1.

e1 = (2, +1): [2, 5] starts. `active` = 1 + 1 = 2. 2 is bigger than 1, so `best` = 2.

![e0 is done and e1 (2, +1) is the current event. e2 to e5 are not reached yet. active = 1 + 1 = 2 and best = 2.](images/intervals-line-sweep/06-sweep-step-2-6c2aa228.png)

*At time 2 two intervals run together and this is the peak.*

### Both Intervals End

e2 = (4, −1): [1, 4] ends. `active` = 2 − 1 = 1. `best` stays 2.

e3 = (5, −1): [2, 5] ends. `active` = 1 − 1 = 0. `best` stays 2.

![e0 to e2 are done and e3 (5, −1) is the current event. e4 and e5 are not reached yet. active = 1 − 1 = 0 and best stays 2.](images/intervals-line-sweep/07-sweep-step-4-018d18f0.png)

*At time 5 nothing is running and best stays 2.*

### The Last Interval

e4 = (7, +1): [7, 9] starts. `active` = 0 + 1 = 1. This is not bigger than 2, so `best` stays 2.

e5 = (9, −1): [7, 9] ends. `active` = 1 − 1 = 0. The sweep is over.

![e0 to e4 are done and e5 (9, −1) is the current event. active = 1 − 1 = 0 and the answer is best = 2.](images/intervals-line-sweep/08-sweep-end-6c7e49c3.png)

*The sweep ends with active 0 and the answer best = 2.*

| Step | Event | Meaning | active | best |
|---|---|---|---|---|
| 1 | (1, +1) | [1, 4] starts | 0 + 1 = 1 | 1 |
| 2 | (2, +1) | [2, 5] starts | 1 + 1 = 2 | 2 |
| 3 | (4, −1) | [1, 4] ends | 2 − 1 = 1 | 2 |
| 4 | (5, −1) | [2, 5] ends | 1 − 1 = 0 | 2 |
| 5 | (7, +1) | [7, 9] starts | 0 + 1 = 1 | 2 |
| 6 | (9, −1) | [7, 9] ends | 1 − 1 = 0 | 2 |

The answer is **2**, the same as the naive way gave. But we did only one sort and 6 cheap updates. We never compared every start with every interval.

This same sweep solves **Meeting Rooms II**, which asks for the fewest rooms needed so that no meeting has to wait. At the busiest moment every running meeting needs its own room. So the number of rooms is the peak `best`.

## 6. Two Flavours of Sweep

Line sweep comes in two practical flavours. They use the same +1 and −1 idea and differ only in how the events are stored.

![Line sweep has two flavours. Sorted events work for any values and solve Meeting Rooms II. A timeline array works for small whole positions and solves Car Pooling.](images/intervals-line-sweep/09-two-flavours-fb3db88c.png)

*Sorted events suit any values and a timeline array suits small whole positions.*

### Sorted Events

Build the list of `(time, change)` pairs and sort it, just as in the dry run. This works for any values, even huge or decimal times. We only look at the moments where something happens.

### A timeline array

When positions are small whole numbers, make an array with one cell per position. Add each change straight into the cell of its position. Then walk the array from left to right with a running total. No sort is needed. This array of changes is also called a **difference array**.

### Car Pooling Example

A car with `capacity = 4` seats drives east. The trips are `trips = [[2, 1, 5], [3, 3, 7]]`, and each trip is written as `[passengers, from, to]`. Can the car serve every trip without going over capacity?

Trip 1 adds +2 at position 1 and −2 at position 5. Trip 2 adds +3 at position 3 and −3 at position 7. Positions in this problem are at most 1000, so an array of 1001 cells is enough.

![Timeline cells pos 0 to pos 5 hold +2 at pos 1, +3 at pos 3 and −2 at pos 5, with 0 elsewhere. At pos 3 current = 2 + 3 = 5. That is more than 4, so the answer is false.](images/intervals-line-sweep/10-car-timeline-4ad848e6.png)

*At position 3 the car would carry 5 people but it has only 4 seats.*

| Position | Change | current | Over 4? |
|---|---|---|---|
| 0 | 0 | 0 | no |
| 1 | +2 | 2 | no |
| 2 | 0 | 2 | no |
| 3 | +3 | **5** | **yes, return false** |

With `capacity = 5` the walk carries on. The car holds 5 people at position 3, then 3 at position 5 and 0 at position 7. It never goes over 5, so the answer is true.

Passengers get off at `to`. So a drop off and a pickup at the same position land in the same cell and cancel out before the walk reads it. The tie rule from section 4 comes for free.

> 💡 Use sorted events when values can be large, negative or decimal. Use a timeline array when positions are small whole numbers with a known limit.

## 7. Harder Variations

Some well known problems change what the sweep keeps track of. The sweep itself stays the same. Only the state it keeps is different.

### The Skyline Problem

Each building is given as `[left, right, height]`. We must draw the outline the buildings make against the sky. Each building edge is an event, but now we need the **tallest** active building instead of a count.

A count cannot tell us the tallest height. So we keep the heights of active buildings in a **max heap** (or a sorted multiset). Whenever the top height changes at an event, the outline gets a new key point.

### My Calendar

Bookings arrive one at a time. Each one must be accepted or rejected straight away. My Calendar I keeps accepted bookings in a sorted structure such as a TreeMap and checks only the neighbours of the new one.

My Calendar III asks for the largest number of overlapping bookings after each new one. It stores +1 and −1 for each time in a sorted map. After every booking it sweeps the map, and that is exactly the count from this doc.

| Problem | Event | State kept | Answer |
|---|---|---|---|
| Meeting Rooms II | start +1, end −1 | count | peak count |
| Car Pooling | from +p, to −p | running total | total never > capacity |
| The Skyline Problem | left edge, right edge | max heap of heights | points where the max changes |
| My Calendar III | start +1, end −1 | sorted map of changes | peak count after each booking |

## 8. Code Implementation

`maxOverlap` returns the largest number of intervals active at once, with end times not included. `minMeetingRooms` is the same answer under the Meeting Rooms II name. `carPooling` uses a timeline array for positions 0 to 1000. It returns true when no position needs more seats than `capacity`. Each program runs the examples from this doc and prints the results.

C# uses PascalCase names and Python uses snake_case names. In C# the loop variable is called `ev`, because `event` is a keyword there.

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <utility>
#include <vector>
using namespace std;

int maxOverlap(const vector<vector<int>>& intervals) {
    vector<pair<int, int>> events;
    for (const auto& interval : intervals) {
        events.push_back({interval[0], 1});
        events.push_back({interval[1], -1});
    }
    sort(events.begin(), events.end());
    int active = 0;
    int best = 0;
    for (const auto& [time, change] : events) {
        active += change;
        best = max(best, active);
    }
    return best;
}

int minMeetingRooms(const vector<vector<int>>& intervals) {
    return maxOverlap(intervals);
}

bool carPooling(const vector<vector<int>>& trips, int capacity) {
    vector<int> timeline(1001, 0);
    for (const auto& trip : trips) {
        int passengers = trip[0], start = trip[1], end = trip[2];
        timeline[start] += passengers;
        timeline[end] -= passengers;
    }
    int current = 0;
    for (int change : timeline) {
        current += change;
        if (current > capacity) {
            return false;
        }
    }
    return true;
}

int main() {
    cout << maxOverlap({{1, 4}, {2, 5}, {7, 9}}) << "\n";
    cout << maxOverlap({{1, 5}, {5, 8}}) << "\n";
    cout << minMeetingRooms({{0, 30}, {5, 10}, {15, 20}}) << "\n";
    cout << (carPooling({{2, 1, 5}, {3, 3, 7}}, 4) ? "true" : "false") << "\n";
    cout << (carPooling({{2, 1, 5}, {3, 3, 7}}, 5) ? "true" : "false") << "\n";
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static int maxOverlap(int[][] intervals) {
        List<int[]> events = new ArrayList<>();
        for (int[] interval : intervals) {
            events.add(new int[]{interval[0], 1});
            events.add(new int[]{interval[1], -1});
        }
        events.sort((a, b) -> a[0] != b[0] ? Integer.compare(a[0], b[0]) : Integer.compare(a[1], b[1]));
        int active = 0;
        int best = 0;
        for (int[] event : events) {
            active += event[1];
            best = Math.max(best, active);
        }
        return best;
    }

    static int minMeetingRooms(int[][] intervals) {
        return maxOverlap(intervals);
    }

    static boolean carPooling(int[][] trips, int capacity) {
        int[] timeline = new int[1001];
        for (int[] trip : trips) {
            int passengers = trip[0], start = trip[1], end = trip[2];
            timeline[start] += passengers;
            timeline[end] -= passengers;
        }
        int current = 0;
        for (int change : timeline) {
            current += change;
            if (current > capacity) {
                return false;
            }
        }
        return true;
    }

    public static void main(String[] args) {
        System.out.println(maxOverlap(new int[][]{{1, 4}, {2, 5}, {7, 9}}));
        System.out.println(maxOverlap(new int[][]{{1, 5}, {5, 8}}));
        System.out.println(minMeetingRooms(new int[][]{{0, 30}, {5, 10}, {15, 20}}));
        System.out.println(carPooling(new int[][]{{2, 1, 5}, {3, 3, 7}}, 4));
        System.out.println(carPooling(new int[][]{{2, 1, 5}, {3, 3, 7}}, 5));
    }
}
```

**python**

```python
def max_overlap(intervals):
    events = []
    for start, end in intervals:
        events.append((start, 1))
        events.append((end, -1))
    events.sort()
    active = 0
    best = 0
    for time, change in events:
        active += change
        best = max(best, active)
    return best


def min_meeting_rooms(intervals):
    return max_overlap(intervals)


def car_pooling(trips, capacity):
    timeline = [0] * 1001
    for passengers, start, end in trips:
        timeline[start] += passengers
        timeline[end] -= passengers
    current = 0
    for change in timeline:
        current += change
        if current > capacity:
            return False
    return True


if __name__ == "__main__":
    print(max_overlap([[1, 4], [2, 5], [7, 9]]))
    print(max_overlap([[1, 5], [5, 8]]))
    print(min_meeting_rooms([[0, 30], [5, 10], [15, 20]]))
    print(str(car_pooling([[2, 1, 5], [3, 3, 7]], 4)).lower())
    print(str(car_pooling([[2, 1, 5], [3, 3, 7]], 5)).lower())
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int MaxOverlap(int[][] intervals)
    {
        var events = new List<int[]>();
        foreach (int[] interval in intervals)
        {
            events.Add(new int[] { interval[0], 1 });
            events.Add(new int[] { interval[1], -1 });
        }
        events.Sort((a, b) => a[0] != b[0] ? a[0].CompareTo(b[0]) : a[1].CompareTo(b[1]));
        int active = 0;
        int best = 0;
        foreach (int[] ev in events)
        {
            active += ev[1];
            best = Math.Max(best, active);
        }
        return best;
    }

    static int MinMeetingRooms(int[][] intervals)
    {
        return MaxOverlap(intervals);
    }

    static bool CarPooling(int[][] trips, int capacity)
    {
        int[] timeline = new int[1001];
        foreach (int[] trip in trips)
        {
            int passengers = trip[0], start = trip[1], end = trip[2];
            timeline[start] += passengers;
            timeline[end] -= passengers;
        }
        int current = 0;
        foreach (int change in timeline)
        {
            current += change;
            if (current > capacity)
            {
                return false;
            }
        }
        return true;
    }

    static void Main()
    {
        Console.WriteLine(MaxOverlap(new int[][] { new[] { 1, 4 }, new[] { 2, 5 }, new[] { 7, 9 } }));
        Console.WriteLine(MaxOverlap(new int[][] { new[] { 1, 5 }, new[] { 5, 8 } }));
        Console.WriteLine(MinMeetingRooms(new int[][] { new[] { 0, 30 }, new[] { 5, 10 }, new[] { 15, 20 } }));
        int[][] trips = { new[] { 2, 1, 5 }, new[] { 3, 3, 7 } };
        Console.WriteLine(CarPooling(trips, 4) ? "true" : "false");
        Console.WriteLine(CarPooling(trips, 5) ? "true" : "false");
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

func maxOverlap(intervals [][]int) int {
	events := make([][2]int, 0, 2*len(intervals))
	for _, interval := range intervals {
		events = append(events, [2]int{interval[0], 1})
		events = append(events, [2]int{interval[1], -1})
	}
	sort.Slice(events, func(i, j int) bool {
		if events[i][0] != events[j][0] {
			return events[i][0] < events[j][0]
		}
		return events[i][1] < events[j][1]
	})
	active := 0
	best := 0
	for _, event := range events {
		active += event[1]
		best = max(best, active)
	}
	return best
}

func minMeetingRooms(intervals [][]int) int {
	return maxOverlap(intervals)
}

func carPooling(trips [][]int, capacity int) bool {
	timeline := make([]int, 1001)
	for _, trip := range trips {
		passengers, start, end := trip[0], trip[1], trip[2]
		timeline[start] += passengers
		timeline[end] -= passengers
	}
	current := 0
	for _, change := range timeline {
		current += change
		if current > capacity {
			return false
		}
	}
	return true
}

func main() {
	fmt.Println(maxOverlap([][]int{{1, 4}, {2, 5}, {7, 9}}))
	fmt.Println(maxOverlap([][]int{{1, 5}, {5, 8}}))
	fmt.Println(minMeetingRooms([][]int{{0, 30}, {5, 10}, {15, 20}}))
	trips := [][]int{{2, 1, 5}, {3, 3, 7}}
	fmt.Println(carPooling(trips, 4))
	fmt.Println(carPooling(trips, 5))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

- Each interval pushes two events: `(start, 1)` and `(end, −1)`.
- The sort orders events by time. At equal times it puts −1 before +1, so an end is handled before a start. Java and C# compare with `Integer.compare` and `CompareTo` instead of subtracting, which can overflow for large values.
- `active += change` moves the running count, and `best = max(best, active)` records the peak after every event.
- In `carPooling`, `timeline[start] += passengers` and `timeline[end] -= passengers` mark the changes. One left to right walk rebuilds the number of people in the car at each position.
- The walk returns false as soon as `current` goes over `capacity`. If that never happens, the function returns true.
- The main function prints one result per line. `maxOverlap([[1, 4], [2, 5], [7, 9]])` gives 2 and `maxOverlap([[1, 5], [5, 8]])` gives 1. `minMeetingRooms([[0, 30], [5, 10], [15, 20]])` gives 2. `carPooling([[2, 1, 5], [3, 3, 7]], 4)` gives false, while capacity 5 gives true.

## 9. Time and Space Complexity

With sorted events the sort decides the cost. Building the events and sweeping them are both a single pass.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive check of each start | O(n²) | O(1) | n start times × n intervals |
| Sorted events | O(n log n) | O(n) | sort 2n events, then one O(n) sweep |
| Timeline array | O(n + M) | O(M) | M cells, no sort; M = 1001 in Car Pooling |
| Skyline with a heap | O(n log n) | O(n) | each heap push or removal is O(log n) |

For sorted events, building the list is O(n) and sorting 2n items is O(n log n). The sweep is O(n), so the total is O(n log n). The event list holds 2n pairs, which is O(n) space.

For a timeline array, marking the trips is O(n) and walking the array is O(M). Here M is the number of positions. It beats sorting when M is small. But an array of size 10⁹ would not even fit in memory.

## 10. Common Mistakes

These are the bugs beginners hit most often with line sweep.

- **The wrong tie rule.** Processing a start before an end at the same time reports [1, 5] and [5, 8] as a clash. Fix: first decide whether touching counts. Then order −1 before +1 when it does not count, or +1 before −1 when it does.
- **Sweeping unsorted events.** The running count only means something in time order. Fix: always sort the events before the sweep.
- **Returning the final count.** After the last event `active` is always 0. Fix: keep `best` and update it after every event.
- **A timeline array that is too big or has negative positions.** Times as large as 10⁹ or below 0 cannot be array indexes. Fix: use sorted events, or shift and compress the positions.
- **Subtracting in the comparator.** `a[0] - b[0]` can overflow when times are large or negative and gives a wrong order. Fix: use `Integer.compare` in Java and `CompareTo` in C#.
- **Forgetting the −1.** Adding at the start but never subtracting at the end makes the count only grow. Fix: every interval creates exactly two events.

## 11. When To Use It

Look for these signals in the problem statement.

- The input is a list of **intervals**, trips, bookings or buildings with a start and an end.
- It asks **how many at once**, such as the most overlapping intervals or the fewest rooms, machines or platforms needed.
- It asks whether a running total ever goes **over a limit**, such as seats in a car.
- It asks for a shape that changes only at start and end points, such as an outline or a coverage count.

![A decision chart. If the problem asks how many are active at the same time, use a timeline array for small whole positions and sorted events otherwise. If it does not, try sorting or merge intervals.](images/intervals-line-sweep/11-when-to-use-73f4a3cc.png)

*First ask how many are active at once, then check whether positions are small.*

### Classic Problems

- Meeting Rooms II, LeetCode 253 (sorted events, the example above)
- Car Pooling, LeetCode 1094 (timeline array, the example above)
- Corporate Flight Bookings, LeetCode 1109 (timeline array)
- My Calendar III, LeetCode 732 (sorted map of events)
- The Skyline Problem, LeetCode 218 (sweep with a max heap)

## 12. Key Takeaways

- Line sweep splits every interval into a start event (+1) and an end event (−1) and walks them in time order.
- The running count is starts passed minus ends passed. That is exactly the number of intervals active right now.
- The answer is usually the peak of that count, such as the fewest meeting rooms.
- At equal times, process ends first when touching does not count as overlap, and starts first when it does.
- Sorted events run in O(n log n) time and O(n) space for any values. A timeline array runs in O(n + M) for small whole positions.
- Spot it by words such as "at once", "at the same time", "overlapping", "rooms", "capacity" and "outline".

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/meeting-rooms-ii.md) |
| 2 | [The Skyline Problem](https://leetcode.com/problems/the-skyline-problem/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Divide%20And%20Conquer/the-skyline-problem.md) |
| 3 | [Car Pooling](https://leetcode.com/problems/car-pooling/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Intervals/car-pooling.md) |
| 4 | [My Calendar I](https://leetcode.com/problems/my-calendar-i/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/my-calendar-i.md) |
