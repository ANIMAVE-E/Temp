# Meeting Rooms II

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Sorting, Heap, Intervals · Category: Sorting

> Find the minimum number of rooms needed to host all overlapping meetings, using a min-heap of end times.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/meeting-rooms-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/meeting-rooms-ii

## 1. Problem Statement

Given an array of meeting time intervals, each [start, end], return the minimum number of conference rooms required so that no two overlapping meetings share the same room.

![](../images/meeting-rooms-ii/1785092597289-61433802.png)

*A min-heap of end times tracks which rooms are currently occupied, reused whenever a room frees up in time.*

| Field | Details |
|---|---|
| Input | intervals[][] (each [start, end], can overlap) |
| Output | The minimum number of rooms needed to host all meetings without overlap conflicts |

---

## 2. Pattern Detection

The number of rooms needed at any moment equals the number of meetings currently in progress. Processing meetings in START order and tracking room availability via their END times (a min-heap of end times, or equivalently a sorted event sweep) is the classic technique for "how many things overlap at once."

> 💡 **Connection**
> 
> This is the same overlap-counting idea as the sweep-line technique used for interval problems generally: track a running count as intervals start and stop, and the answer is the maximum count reached at any point.

---

## 3. Understand the Problem

Picture meetings arriving in order of their start time. For each new meeting, check if any currently-occupied room has already finished (its end time is at or before the new meeting's start time). If so, reuse that room. Otherwise, a brand new room must be opened. The total rooms ever open simultaneously is the answer.

![](../images/meeting-rooms-ii/1785092599205-89791910.png)

*A room is reused if it frees up in time; otherwise a new room opens.*

- Sort meetings by start time.
- Maintain a min-heap of end times, representing currently occupied rooms.
- For each meeting, if the earliest-ending room (heap top) has already finished, reuse it (pop it); then push the new meeting's end time. The final heap size is the rooms needed.

---

## 4. Understand with Examples

intervals = [[0,30],[5,10],[15,20]], sorted by start: [0,30], [5,10], [15,20].

| Meeting | Heap top before | Room reused? | Heap after |
|---|---|---|---|
| [0,30] | empty | no (new room) | [30] |
| [5,10] | 30 (30 > 5, still busy) | no (new room) | [10, 30] |
| [15,20] | 10 (10 <= 15, free) | yes, reuse (pop 10) | [20, 30] |

> **Answer**
> 
> The final heap has size 2, matching the expected output. Meetings [0,30] and [15,20] both need active rooms simultaneously at time 15-20, requiring 2 rooms at that peak.

---

## 5. How Should We Think?

An event-sweep approach marks every start as +1 room needed and every end as -1, sorts all these events by time, and tracks the running total, with the answer being the maximum value reached. This is correct and conceptually simple.

The min-heap approach achieves the same result by directly simulating room assignment: process meetings in start order, and reuse the earliest-finishing room whenever possible rather than tracking a separate running counter, which some find a more intuitive direct simulation of the real-world room-booking process.

---

## 6. Brute Force Solution

Create a +1 event at every start time and a -1 event at every end time, sort all events by time, and track the running sum, recording its maximum.

**python**

```python
def min_meeting_rooms(intervals):
    if not intervals:
        return 0

    events = []
    for start, end in intervals:
        events.append((start, 1))
        events.append((end, -1))
    events.sort()

    rooms = 0
    max_rooms = 0
    for time, delta in events:
        rooms += delta
        max_rooms = max(max_rooms, rooms)

    return max_rooms


if __name__ == "__main__":
    print(min_meeting_rooms([[0, 30], [5, 10], [15, 20]]))
    print(min_meeting_rooms([[7, 10], [2, 4]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int minMeetingRooms(int[][] intervals) {
        int n = intervals.length;
        if (n == 0) return 0;

        int[][] events = new int[2 * n][2];
        for (int i = 0; i < n; i++) {
            events[2 * i] = new int[]{intervals[i][0], 1};
            events[2 * i + 1] = new int[]{intervals[i][1], -1};
        }
        Arrays.sort(events, (a, b) -> a[0] != b[0] ? a[0] - b[0] : a[1] - b[1]);

        int rooms = 0, maxRooms = 0;
        for (int[] e : events) {
            rooms += e[1];
            maxRooms = Math.max(maxRooms, rooms);
        }
        return maxRooms;
    }

    public static void main(String[] args) {
        System.out.println(minMeetingRooms(new int[][]{{0, 30}, {5, 10}, {15, 20}}));
        System.out.println(minMeetingRooms(new int[][]{{7, 10}, {2, 4}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minMeetingRooms(vector<vector<int>>& intervals) {
    int n = intervals.size();
    if (n == 0) return 0;

    vector<pair<int,int>> events;
    for (auto& iv : intervals) {
        events.push_back({iv[0], 1});
        events.push_back({iv[1], -1});
    }
    sort(events.begin(), events.end());

    int rooms = 0, maxRooms = 0;
    for (auto& [time, delta] : events) {
        rooms += delta;
        maxRooms = max(maxRooms, rooms);
    }
    return maxRooms;
}

int main() {
    vector<vector<int>> intervals1 = {{0, 30}, {5, 10}, {15, 20}};
    cout << minMeetingRooms(intervals1) << endl;
    vector<vector<int>> intervals2 = {{7, 10}, {2, 4}};
    cout << minMeetingRooms(intervals2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n log n) | Sorting 2n events |
| Space | O(n) | The events array |

> **Note**
> 
> This is already an efficient O(n log n) solution; the heap-based version below is an alternative that more directly models room assignment, useful if the actual room bookings (not just the count) need tracking.

---

## 8. Optimize the Solution

Sort meetings by start time. Maintain a min-heap of currently-occupied rooms' end times. For each meeting, if the room with the earliest end time has already finished (its end <= the new start), reuse that room (pop it from the heap); then push the new meeting's end time onto the heap. The heap's final size is the number of rooms needed.

- Sort meetings by start time, O(n log n).
- For each meeting, check and possibly pop the heap's earliest-finishing room, O(log n).
- Push the current meeting's end time, O(log n).

---

## 9. Optimized Solution

**python**

```python
import heapq


def min_meeting_rooms(intervals):
    if not intervals:
        return 0

    sorted_intervals = sorted(intervals, key=lambda x: x[0])
    heap = []

    for start, end in sorted_intervals:
        if heap and heap[0] <= start:
            heapq.heappop(heap)
        heapq.heappush(heap, end)

    return len(heap)


if __name__ == "__main__":
    print(min_meeting_rooms([[0, 30], [5, 10], [15, 20]]))
    print(min_meeting_rooms([[7, 10], [2, 4]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int minMeetingRooms(int[][] intervals) {
        if (intervals.length == 0) return 0;

        int[][] sorted = intervals.clone();
        Arrays.sort(sorted, (a, b) -> a[0] - b[0]);

        PriorityQueue<Integer> heap = new PriorityQueue<>();
        for (int[] interval : sorted) {
            if (!heap.isEmpty() && heap.peek() <= interval[0]) {
                heap.poll();
            }
            heap.add(interval[1]);
        }
        return heap.size();
    }

    public static void main(String[] args) {
        System.out.println(minMeetingRooms(new int[][]{{0, 30}, {5, 10}, {15, 20}}));
        System.out.println(minMeetingRooms(new int[][]{{7, 10}, {2, 4}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minMeetingRooms(vector<vector<int>>& intervals) {
    if (intervals.empty()) return 0;

    vector<vector<int>> sorted = intervals;
    sort(sorted.begin(), sorted.end());

    priority_queue<int, vector<int>, greater<int>> heap;
    for (auto& interval : sorted) {
        if (!heap.empty() && heap.top() <= interval[0]) {
            heap.pop();
        }
        heap.push(interval[1]);
    }
    return heap.size();
}

int main() {
    vector<vector<int>> intervals1 = {{0, 30}, {5, 10}, {15, 20}};
    cout << minMeetingRooms(intervals1) << endl;
    vector<vector<int>> intervals2 = {{7, 10}, {2, 4}};
    cout << minMeetingRooms(intervals2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, event sweep | O(n log n) | O(n) |
| Optimized, min-heap of end times | O(n log n) | O(n) |

---

## 11. Key Takeaways

- "Minimum resources to cover all overlapping intervals" is answered by tracking the peak simultaneous overlap, either via an event sweep or a min-heap of end times.
- A min-heap of end times directly models "reuse the earliest-available resource," a natural simulation for scheduling problems.
- Both approaches share the same O(n log n) complexity; choose based on whether the actual resource assignments (not just the count) are needed.

---

## 12. Final Summary

Meeting Rooms II is solved by sorting meetings by start time and maintaining a min-heap of currently-occupied rooms' end times, reusing the earliest-finishing room whenever it has already ended by the time a new meeting starts. The heap's final size gives the minimum number of rooms needed, in O(n log n) time.

---

# Practice in the code editor

## Problem

Given an array of meeting time intervals intervals where intervals[i] = [start_i, end_i], return the minimum number of conference rooms required.

Each meeting needs a room for the whole time from start_i to end_i, and a room can host only one meeting at a time. A room becomes free at the moment a meeting ends, so a meeting that starts exactly when another ends (start_j == end_i) can reuse that room.

The intervals are not given in any particular order. Equivalently, the answer is the maximum number of meetings that are running at the same moment.

Input format: the first line contains an integer n, the number of meetings. Each of the next n lines contains two integers start_i and end_i.

Output format: print a single integer, the minimum number of conference rooms required.

## Examples

**Example 1**

```
Input:  intervals = [[0,30],[5,10],[15,20]]
Output: 2
```

The meeting [0,30] occupies one room for the whole time. [5,10] overlaps with it and needs a second room. [15,20] also overlaps with [0,30] but starts after [5,10] has ended, so it can reuse the second room. Two rooms are enough.
**Example 2**

```
Input:  intervals = [[7,10],[2,4]]
Output: 1
```

The meeting [2,4] ends before [7,10] starts, so both can use the same room.

## Constraints

- `1 <= intervals.length <= 10^4`
- `0 <= start_i < end_i <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Sort meetings by start time.

</details>

<details><summary>Hint 2</summary>

Maintain a min-heap of end times, representing currently occupied rooms.

</details>

<details><summary>Hint 3</summary>

For each meeting, if the room with the earliest end time has already finished (its end <= the new start), reuse it; otherwise open a new room by pushing the new end time regardless.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<int,int>> intervals(n);
    for (int i = 0; i < n; i++) cin >> intervals[i].first >> intervals[i].second;

    // Write your solution here.
    // Sort meetings by start time. Maintain a min-heap of end times
    // (occupied rooms). For each meeting, if the earliest-ending room
    // has already finished, reuse it (pop); then push the current
    // meeting's end time. Print the final heap size.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[][] intervals = new int[n][2];
        for (int i = 0; i < n; i++) { intervals[i][0] = sc.nextInt(); intervals[i][1] = sc.nextInt(); }

        // Write your solution here.
        // Sort meetings by start time. Maintain a min-heap of end times
        // (occupied rooms). For each meeting, if the earliest-ending room
        // has already finished, reuse it (pop); then push the current
        // meeting's end time. Print the final heap size.
    }
}

```

**python**

```python
def main():
    n = int(input())
    intervals = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Sort meetings by start time. Maintain a min-heap of end times
    # (occupied rooms). For each meeting, if the earliest-ending room
    # has already finished, reuse it (pop); then push the current
    # meeting's end time. Print the final heap size.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const intervals = [];
for (let i = 0; i < n; i++) intervals.push(data[1 + i].split(' ').map(Number));

// Write your solution here.
// Sort meetings by start time. Maintain a min-heap of end times
// (occupied rooms). For each meeting, if the earliest-ending room
// has already finished, reuse it (pop); then push the current
// meeting's end time. Print the final heap size.

```

## Sample test cases

**Test 1**

Input:

```
3
0 30
5 10
15 20
```

Expected output:

```
2
```
**Test 2**

Input:

```
2
7 10
2 4
```

Expected output:

```
1
```

