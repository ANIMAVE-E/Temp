# Course Schedule III

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: Sorting, Heap, Greedy · Category: Sorting

> Maximize the number of courses completed by their deadlines, using a deadline-sorted greedy sweep with a max-heap swap-out.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/course-schedule-iii  
Code editor: https://algorithmxlr8.io/solve-dsa/course-schedule-iii

## 1. Problem Statement

Given courses[i] = [duration, lastDay], meaning a course takes duration consecutive days and must finish on or before lastDay, return the maximum number of courses that can be completed, taken one at a time in some order.

![](../images/course-schedule-iii/1785093276326-888634444.png)

*A max-heap of taken durations lets the single longest course be dropped whenever a deadline is missed.*

| Field | Details |
|---|---|
| Input | courses[][] (each [duration, lastDay]) |
| Rule | Courses are taken one at a time (no overlap); each must finish by its lastDay |
| Output | Maximum number of courses that can be completed |

---

## 2. Pattern Detection

Processing courses in order of increasing DEADLINE, and greedily trying to take every one, is the standard approach for deadline-scheduling problems. When a deadline is missed, the greedy fix is to drop the SINGLE LONGEST course taken so far (not necessarily the current one), since that frees up the most time while keeping the same course count.

> 💡 **Connection**
> 
> This "greedily take everything, then swap out the worst choice if something breaks" pattern is common in deadline and budget-constrained scheduling problems, and a max-heap is the natural way to track "the worst choice so far" efficiently.

---

## 3. Understand the Problem

Picture courses arriving in order of their deadlines. Take every course tentatively, tracking total elapsed time. If the running total ever exceeds the CURRENT course's deadline, something has to go: dropping the single LONGEST course taken so far (not necessarily the one that just broke the deadline) frees the most time while keeping the same total count of courses taken.

![](../images/course-schedule-iii/1785093278332-772055061.png)

*Dropping the longest course taken so far frees the most time for the same course count.*

- Sort courses by deadline (lastDay) ascending.
- Maintain a max-heap of durations of courses currently "kept," plus a running total time.
- For each course: add its duration to the running time and push it to the heap; if the running time now exceeds this course's deadline, pop and discard the LARGEST duration in the heap, subtracting it from the running time.

---

## 4. Understand with Examples

courses = [[100,200],[200,1300],[1000,1250],[2000,3200]], sorted by deadline (already in this order).

| Course | time before | time after adding | Deadline check | Heap after |
|---|---|---|---|---|
| [100,200] | 0 | 100 | 100 <= 200, ok | [100] |
| [200,1300] | 100 | 300 | 300 <= 1300, ok | [100, 200] |
| [1000,1250] | 300 | 1300 | 1300 > 1250, drop longest (1000) | [100, 200] (time reverts to 300) |
| [2000,3200] | 300 | 2300 | 2300 <= 3200, ok | [100, 200, 2000] |

> **Answer**
> 
> The final heap has 3 courses, matching the expected output. Course [1000,1250] was tentatively taken but dropped when it broke its own deadline, since it happened to be the longest course at that point.

---

## 5. How Should We Think?

A brute-force approach tries every subset (or every ordering) of courses, checking which combination fits all deadlines while maximizing count. This is correct but exponential.

Sorting by deadline first ensures each course is only ever compared against its own deadline using the total time accumulated by courses no later than it. When a deadline is missed, dropping the LONGEST course seen so far (via a max-heap) is provably optimal: it frees the maximum possible time while keeping the course count unchanged, always leaving room to potentially fit a future course.

---

## 6. Brute Force Solution

After sorting by deadline, recursively try including or excluding each course, tracking the maximum count of courses that fit within their deadlines.

**python**

```python
def schedule_course(courses):
    best = 0
    n = len(courses)

    def backtrack(index, time, count):
        nonlocal best
        best = max(best, count)
        if index == n:
            return
        duration, last_day = courses[index]
        if time + duration <= last_day:
            backtrack(index + 1, time + duration, count + 1)
        backtrack(index + 1, time, count)

    sorted_courses = sorted(courses, key=lambda c: c[1])
    courses[:] = sorted_courses
    backtrack(0, 0, 0)
    return best


if __name__ == "__main__":
    print(schedule_course([[100, 200], [200, 1300], [1000, 1250], [2000, 3200]]))
    print(schedule_course([[1, 2]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int best;
    static int[][] sortedCourses;
    static int n;

    static void backtrack(int index, int time, int count) {
        best = Math.max(best, count);
        if (index == n) return;
        int duration = sortedCourses[index][0], lastDay = sortedCourses[index][1];
        if (time + duration <= lastDay) {
            backtrack(index + 1, time + duration, count + 1);
        }
        backtrack(index + 1, time, count);
    }

    static int scheduleCourse(int[][] courses) {
        n = courses.length;
        sortedCourses = courses.clone();
        Arrays.sort(sortedCourses, (a, b) -> a[1] - b[1]);
        best = 0;
        backtrack(0, 0, 0);
        return best;
    }

    public static void main(String[] args) {
        System.out.println(scheduleCourse(new int[][]{{100, 200}, {200, 1300}, {1000, 1250}, {2000, 3200}}));
        System.out.println(scheduleCourse(new int[][]{{1, 2}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int best;
vector<vector<int>> sortedCourses;
int n;

void backtrack(int index, int time, int count) {
    best = max(best, count);
    if (index == n) return;
    int duration = sortedCourses[index][0], lastDay = sortedCourses[index][1];
    if (time + duration <= lastDay) {
        backtrack(index + 1, time + duration, count + 1);
    }
    backtrack(index + 1, time, count);
}

int scheduleCourse(vector<vector<int>>& courses) {
    n = courses.size();
    sortedCourses = courses;
    sort(sortedCourses.begin(), sortedCourses.end(), [](const vector<int>& a, const vector<int>& b) {
        return a[1] < b[1];
    });
    best = 0;
    backtrack(0, 0, 0);
    return best;
}

int main() {
    vector<vector<int>> courses1 = {{100, 200}, {200, 1300}, {1000, 1250}, {2000, 3200}};
    cout << scheduleCourse(courses1) << endl;
    vector<vector<int>> courses2 = {{1, 2}};
    cout << scheduleCourse(courses2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(2^n) | Every course is either included or excluded, explored recursively |
| Space | O(n) | Recursion depth |

> **Bottleneck**
> 
> Exponential exploration is infeasible beyond small inputs; the greedy max-heap approach achieves the same optimal result in far less time.

---

## 8. Optimize the Solution

Sort by deadline. Maintain a max-heap of taken durations and a running total time. For each course, add its duration and push it to the heap; if the running time now exceeds this course's deadline, pop the largest duration from the heap and subtract it from the running time, effectively swapping out the worst previous choice.

- Sort by lastDay, O(n log n).
- For each course, push its duration and update the running time, O(log n).
- If the deadline is missed, pop the largest duration (the heap top) and adjust the running time, O(log n).

---

## 9. Optimized Solution

**python**

```python
import heapq


def schedule_course(courses):
    sorted_courses = sorted(courses, key=lambda c: c[1])
    heap = []
    time = 0

    for duration, last_day in sorted_courses:
        time += duration
        heapq.heappush(heap, -duration)
        if time > last_day:
            time += heapq.heappop(heap)

    return len(heap)


if __name__ == "__main__":
    print(schedule_course([[100, 200], [200, 1300], [1000, 1250], [2000, 3200]]))
    print(schedule_course([[1, 2]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int scheduleCourse(int[][] courses) {
        int[][] sorted = courses.clone();
        Arrays.sort(sorted, (a, b) -> a[1] - b[1]);

        PriorityQueue<Integer> maxHeap = new PriorityQueue<>(Collections.reverseOrder());
        long time = 0;

        for (int[] course : sorted) {
            int duration = course[0], lastDay = course[1];
            time += duration;
            maxHeap.add(duration);
            if (time > lastDay) {
                time -= maxHeap.poll();
            }
        }
        return maxHeap.size();
    }

    public static void main(String[] args) {
        System.out.println(scheduleCourse(new int[][]{{100, 200}, {200, 1300}, {1000, 1250}, {2000, 3200}}));
        System.out.println(scheduleCourse(new int[][]{{1, 2}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int scheduleCourse(vector<vector<int>>& courses) {
    vector<vector<int>> sorted = courses;
    sort(sorted.begin(), sorted.end(), [](const vector<int>& a, const vector<int>& b) {
        return a[1] < b[1];
    });

    priority_queue<int> maxHeap;
    long long time = 0;

    for (auto& course : sorted) {
        int duration = course[0], lastDay = course[1];
        time += duration;
        maxHeap.push(duration);
        if (time > lastDay) {
            time -= maxHeap.top();
            maxHeap.pop();
        }
    }
    return maxHeap.size();
}

int main() {
    vector<vector<int>> courses1 = {{100, 200}, {200, 1300}, {1000, 1250}, {2000, 3200}};
    cout << scheduleCourse(courses1) << endl;
    vector<vector<int>> courses2 = {{1, 2}};
    cout << scheduleCourse(courses2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, include/exclude recursion | O(2^n) | O(n) |
| Optimized, sort + max-heap swap | O(n log n) | O(n) |

---

## 11. Key Takeaways

- Sorting by deadline is the standard first step for deadline-constrained scheduling problems.
- When a greedy "take everything" approach breaks a constraint, swapping out the single worst previous choice (tracked via a max-heap) is a common, provably-safe fix.
- This "greedy take, then heap-based swap-out" pattern applies broadly to budget or deadline-constrained selection problems.

---

## 12. Final Summary

Course Schedule III is solved by sorting courses by deadline and greedily taking each one, tracked with a max-heap of durations. Whenever the running time exceeds a course's deadline, dropping the single longest course taken so far frees the maximum possible time, keeping the course count as large as possible, all in O(n log n) time.

---

# Practice in the code editor

## Problem

There are n different online courses numbered from 1 to n. You are given an array courses where courses[i] = [durationi, lastDayi] indicate that the ith course should be taken continuously for durationi days and must be finished before or on lastDayi.

You will start on the 1st day and you cannot take two or more courses simultaneously.

Return the maximum number of courses that you can take.

You may take the courses in any order and you may skip any of them. A course started right after the previous one ends; if the courses taken so far use t days in total, a course of length d taken next finishes on day t + d, and that day must not be later than its lastDay. A course whose duration is larger than its own lastDay can never be taken. If no course fits, the answer is 0.

Input format: the first line contains n, the number of courses. Each of the next n lines contains two integers duration and lastDay for one course.

Output format: print a single integer, the maximum number of courses that can be taken.

## Examples

**Example 1**

```
Input:  courses = [[100,200],[200,1300],[1000,1250],[2000,3200]]
Output: 3
```

There are 4 courses, but you can take 3 courses at most. First, take the 1st course, it costs 100 days so you will finish it on the 100th day, and ready to take the next course on the 101st day. Second, take the 3rd course, it costs 1000 days so you will finish it on the 1100th day, and ready to take the next course on the 1101st day. Third, take the 2nd course, it costs 200 days so you will finish it on the 1300th day. The 4th course cannot be taken now, since you would finish it on the 3300th day, which exceeds the closed date.
**Example 2**

```
Input:  courses = [[1,2]]
Output: 1
```

The only course takes 1 day and finishes on day 1, which is before its last day 2.
**Example 3**

```
Input:  courses = [[3,2],[4,3]]
Output: 0
```

The first course needs 3 days but must finish by day 2, and the second needs 4 days but must finish by day 3. Neither can be taken even on its own.

## Constraints

- `1 <= courses.length <= 10^4`
- `1 <= durationi, lastDayi <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Sort courses by their deadline (lastDay) ascending.

</details>

<details><summary>Hint 2</summary>

Maintain a max-heap of durations of courses currently kept, plus a running total time.

</details>

<details><summary>Hint 3</summary>

For each course, add its duration and push it onto the heap; if the running time exceeds this course's deadline, pop and discard the largest duration in the heap, subtracting it from the running time.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<int,int>> courses(n);
    for (int i = 0; i < n; i++) cin >> courses[i].first >> courses[i].second;

    // Write your solution here.
    // Sort courses by deadline (second value). Maintain a max-heap of
    // taken durations and a running total time. For each course, add
    // its duration and push it; if the running time now exceeds this
    // course's deadline, pop the largest duration and subtract it.
    // Print the final heap size.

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
        int[][] courses = new int[n][2];
        for (int i = 0; i < n; i++) { courses[i][0] = sc.nextInt(); courses[i][1] = sc.nextInt(); }

        // Write your solution here.
        // Sort courses by deadline (second value). Maintain a max-heap of
        // taken durations and a running total time. For each course, add
        // its duration and push it; if the running time now exceeds this
        // course's deadline, pop the largest duration and subtract it.
        // Print the final heap size.
    }
}

```

**python**

```python
def main():
    n = int(input())
    courses = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Sort courses by deadline (second value). Maintain a max-heap of
    # taken durations and a running total time. For each course, add
    # its duration and push it; if the running time now exceeds this
    # course's deadline, pop the largest duration and subtract it.
    # Print the final heap size.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const courses = [];
for (let i = 0; i < n; i++) courses.push(data[1 + i].split(' ').map(Number));

// Write your solution here.
// Sort courses by deadline (second value). Maintain a max-heap of
// taken durations and a running total time. For each course, add
// its duration and push it; if the running time now exceeds this
// course's deadline, pop the largest duration and subtract it.
// Print the final heap size.

```

## Sample test cases

**Test 1**

Input:

```
4
100 200
200 1300
1000 1250
2000 3200
```

Expected output:

```
3
```
**Test 2**

Input:

```
1
1 2
```

Expected output:

```
1
```
**Test 3**

Input:

```
2
3 2
4 3
```

Expected output:

```
0
```

