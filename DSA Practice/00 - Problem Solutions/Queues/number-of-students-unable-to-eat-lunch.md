# Number of Students Unable to Eat Lunch

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Queue, Simulation, Array · Category: Queues

> Simulate a cafeteria queue where students only take a sandwich matching their preference, reduced to a two-counter counting problem.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-students-unable-to-eat-lunch  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-students-unable-to-eat-lunch

## 1. Problem Statement

The school cafeteria offers circular and square sandwiches, represented by 0 and 1. Students stand in a queue, each with a preference (0 or 1) given in students, and sandwiches are stacked with the top sandwich at sandwiches[0]. Each turn, the student at the front of the queue looks at the top sandwich: if it matches their preference, they take it and leave; otherwise, they go to the back of the queue without eating. This repeats until no remaining student wants the top sandwich. Return the number of students left unable to eat.

![](../images/number-of-students-unable-to-eat-lunch/1785057794064-586310811.png)

*Count preferences, then consume the sandwich stack while a matching student remains.*

| Field | Details |
|---|---|
| Input | students[] (0/1 preferences, front is students[0]), sandwiches[] (0/1, top is sandwiches[0]) |
| students.length == sandwiches.length | Same number of students as sandwiches |
| Stop condition | A full pass through the current queue with no one taking the top sandwich |
| Output | Number of students still in the queue when the process stops |

---

## 2. Pattern Detection

The queue-and-cycle simulation is the literal description, but the key insight is that a student's identity and original position never matter, only their preference type (0 or 1). Since the queue only ever cycles students who do not match, once neither remaining preference type matches the top sandwich, the process is stuck forever. This turns a positional queue simulation into a simple counting problem.

> 💡 **Connection**
> 
> Similar to problems like Design Circular Queue in that a queue is the surface-level structure, but the real state that matters collapses down to just two counters.

---

## 3. Understand the Problem

Picture a cafeteria line. The server holds up the next sandwich. Whoever is at the front either grabs it (if it matches what they want) or steps to the back of the line. If everyone remaining in line has already refused the current sandwich once (a full lap with no match), no one will ever take it, and service stops there.

![](../images/number-of-students-unable-to-eat-lunch/1785057795972-330153784.png)

*Service halts as soon as everyone left in line has refused the current sandwich.*

- Only two preference values exist, 0 and 1, so track counts of each rather than tracking individual students.
- The sandwich stack is consumed strictly from the top, in order.
- The process stops the moment the count of students wanting the current top sandwich type reaches zero.

---

## 4. Understand with Examples

students = [1,1,1,0,0,1], sandwiches = [1,0,0,0,1,1]. Initial counts: 2 students want 0, 4 want 1.

| Top sandwich | Matching count before | Action | Counts after |
|---|---|---|---|
| 1 | want1 = 4 | Matched, served | want0 = 2, want1 = 3 |
| 0 | want0 = 2 | Matched, served | want0 = 1, want1 = 3 |
| 0 | want0 = 1 | Matched, served | want0 = 0, want1 = 3 |
| 0 | want0 = 0 | No one wants it, STOP | want0 = 0, want1 = 3 |

> **Answer**
> 
> The stack still has 3 more sandwiches (0, 1, 1) after service stops, but they are irrelevant since no one left in line wants a 0. The answer is want0 + want1 = 0 + 3 = 3, matching the expected output.

---

## 5. How Should We Think?

The direct simulation literally moves a queue and a stack: pop the front student, compare to the top sandwich, either serve or requeue, and detect a stall by counting consecutive non-matching rotations equal to the queue size.

Since student identity is irrelevant, replace the queue with two counters, one per preference type. Walk the sandwich stack top to bottom; while the current sandwich type still has a waiting student (counter > 0), decrement that counter. The instant a sandwich type has zero waiting students, the process is permanently stuck, since every remaining student wants the other type and it never appears again until deeper in the stack, if at all, and even then would face the same problem in reverse.

---

## 6. Brute Force Solution

Simulate directly with a queue of students and a stack of sandwiches. Track how many consecutive rotations happened without a match; if that count ever reaches the current queue size, everyone left has refused, so stop.

**python**

```python
from collections import deque


def count_students(students, sandwiches):
    queue = deque(students)
    stack = list(sandwiches)
    rotations_without_match = 0

    while queue and rotations_without_match < len(queue):
        if queue[0] == stack[0]:
            queue.popleft()
            stack.pop(0)
            rotations_without_match = 0
        else:
            queue.append(queue.popleft())
            rotations_without_match += 1

    return len(queue)


if __name__ == "__main__":
    print(count_students([1, 1, 1, 0, 0, 1], [1, 0, 0, 0, 1, 1]))
    print(count_students([1, 1, 0, 0], [0, 1, 0, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    static int countStudents(int[] students, int[] sandwiches) {
        Deque<Integer> queue = new ArrayDeque<>();
        for (int s : students) queue.addLast(s);
        List<Integer> stack = new ArrayList<>();
        for (int sw : sandwiches) stack.add(sw);

        int rotationsWithoutMatch = 0;
        while (!queue.isEmpty() && rotationsWithoutMatch < queue.size()) {
            if (queue.peekFirst().equals(stack.get(0))) {
                queue.pollFirst();
                stack.remove(0);
                rotationsWithoutMatch = 0;
            } else {
                queue.addLast(queue.pollFirst());
                rotationsWithoutMatch++;
            }
        }
        return queue.size();
    }

    public static void main(String[] args) {
        System.out.println(countStudents(new int[]{1, 1, 1, 0, 0, 1}, new int[]{1, 0, 0, 0, 1, 1}));
        System.out.println(countStudents(new int[]{1, 1, 0, 0}, new int[]{0, 1, 0, 1}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countStudents(vector<int>& students, vector<int>& sandwiches) {
    deque<int> queue(students.begin(), students.end());
    deque<int> stack(sandwiches.begin(), sandwiches.end());

    int rotationsWithoutMatch = 0;
    while (!queue.empty() && rotationsWithoutMatch < (int)queue.size()) {
        if (queue.front() == stack.front()) {
            queue.pop_front();
            stack.pop_front();
            rotationsWithoutMatch = 0;
        } else {
            queue.push_back(queue.front());
            queue.pop_front();
            rotationsWithoutMatch++;
        }
    }
    return queue.size();
}

int main() {
    vector<int> s1 = {1, 1, 1, 0, 0, 1};
    vector<int> w1 = {1, 0, 0, 0, 1, 1};
    cout << countStudents(s1, w1) << endl;
    vector<int> s2 = {1, 1, 0, 0};
    vector<int> w2 = {0, 1, 0, 1};
    cout << countStudents(s2, w2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) worst case | Each rotation is O(1), but up to n rotations can happen before every stall detection, and removing from the middle of the sandwich list is O(n) |
| Space | O(n) | Queue and stack copies of the input |

> **Bottleneck**
> 
> Explicitly rotating a queue of students to detect a stall does unnecessary work: the stall condition only depends on the two preference counts, never on the order students were requeued in.

---

## 8. Optimize the Solution

Count how many students want 0 and how many want 1. Then walk the sandwich stack from top to bottom: for each sandwich type, if the matching count is already 0, stop immediately since the process is stuck; otherwise decrement that count. The final answer is the sum of both remaining counts, since every student left is unable to ever be served.

- Build want[0] and want[1] by counting students, O(n).
- Walk sandwiches once, decrementing the matching counter or breaking out, O(n).
- No actual queue rotation is needed since order among same-preference students never matters.

---

## 9. Optimized Solution

**python**

```python
def count_students(students, sandwiches):
    want = [0, 0]
    for s in students:
        want[s] += 1

    for sw in sandwiches:
        if want[sw] == 0:
            break
        want[sw] -= 1

    return want[0] + want[1]


if __name__ == "__main__":
    print(count_students([1, 1, 1, 0, 0, 1], [1, 0, 0, 0, 1, 1]))
    print(count_students([1, 1, 0, 0], [0, 1, 0, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    static int countStudents(int[] students, int[] sandwiches) {
        int[] want = new int[2];
        for (int s : students) want[s]++;

        for (int sw : sandwiches) {
            if (want[sw] == 0) break;
            want[sw]--;
        }
        return want[0] + want[1];
    }

    public static void main(String[] args) {
        System.out.println(countStudents(new int[]{1, 1, 1, 0, 0, 1}, new int[]{1, 0, 0, 0, 1, 1}));
        System.out.println(countStudents(new int[]{1, 1, 0, 0}, new int[]{0, 1, 0, 1}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countStudents(vector<int>& students, vector<int>& sandwiches) {
    int want[2] = {0, 0};
    for (int s : students) want[s]++;

    for (int sw : sandwiches) {
        if (want[sw] == 0) break;
        want[sw]--;
    }
    return want[0] + want[1];
}

int main() {
    vector<int> s1 = {1, 1, 1, 0, 0, 1};
    vector<int> w1 = {1, 0, 0, 0, 1, 1};
    cout << countStudents(s1, w1) << endl;
    vector<int> s2 = {1, 1, 0, 0};
    vector<int> w2 = {0, 1, 0, 1};
    cout << countStudents(s2, w2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, queue and stack simulation | O(n^2) | O(n) |
| Optimized, two counters | O(n) | O(1) |

---

## 11. Key Takeaways

- When only a small, fixed set of values matter, replace a queue simulation with counters over those values.
- A stall condition based on "no one left wants this" is naturally detected by a counter hitting zero, no rotation tracking needed.
- This is a good example of recognizing that a problem's literal description (queue, stack) is not the same as its minimal necessary state.

---

## 12. Final Summary

Number of Students Unable to Eat Lunch collapses a queue-and-stack simulation into two counters, one per preference type. Walking the sandwich stack once and decrementing the matching counter (or stopping the moment it hits zero) finds the answer in O(n) time and O(1) extra space, since a stalled preference type can never recover once the other students exhaust that type from the front of the queue.

---

# Practice in the code editor

## Problem

The school cafeteria offers circular and square sandwiches at lunch break, referred to by numbers 0 and 1 respectively. All students stand in a queue. Each student either prefers square or circular sandwiches.

The number of sandwiches in the cafeteria is equal to the number of students. The sandwiches are placed in a stack. At each step:
- If the student at the front of the queue prefers the sandwich on the top of the stack, they will take it and leave the queue.
- Otherwise, they will leave it and go to the queue's end.

This continues until none of the queue students want to take the top sandwich and are thus unable to eat.

You are given two integer arrays students and sandwiches where sandwiches[i] is the type of the i-th sandwich in the stack (i = 0 is the top of the stack) and students[j] is the preference of the j-th student in the initial queue (j = 0 is the front of the queue). Return the number of students that are unable to eat.

Input format: The first line contains an integer n, the number of students (equal to the number of sandwiches). The second line contains n space-separated values students[0..n-1], front of the queue first. The third line contains n space-separated values sandwiches[0..n-1], top of the stack first. Every value is 0 or 1.

Output format: Print a single integer, the number of students that are unable to eat.

## Examples

**Example 1**

```
Input:  students = [1,1,0,0], sandwiches = [0,1,0,1]
Output: 0
```

Front student leaves the top sandwich and returns to the end of the line making students = [1,0,0,1]. Front student leaves the top sandwich and returns to the end of the line making students = [0,0,1,1]. Front student takes the top sandwich and leaves the line making students = [0,1,1] and sandwiches = [1,0,1]. Front student leaves the top sandwich and returns to the end of the line making students = [1,1,0]. Front student takes the top sandwich and leaves the line making students = [1,0] and sandwiches = [0,1]. Front student leaves the top sandwich and returns to the end of the line making students = [0,1]. Front student takes the top sandwich and leaves the line making students = [1] and sandwiches = [1]. Front student takes the top sandwich and leaves the line making students = [] and sandwiches = []. Hence all students are able to eat.
**Example 2**

```
Input:  students = [1,1,1,0,0,1], sandwiches = [1,0,0,0,1,1]
Output: 3
```

Four students prefer square (1) and two prefer circular (0). The top sandwich 1 is taken by a student who wants 1, then the next two sandwiches (both 0) are taken by the two students who want 0. The next top sandwich is 0, but the three remaining students all want 1, so they keep going to the end of the queue and nobody takes it. 3 students are unable to eat.

## Constraints

- `1 <= students.length, sandwiches.length <= 100`
- `students.length == sandwiches.length`
- `sandwiches[i] is 0 or 1`
- `students[i] is 0 or 1`

## Hints

<details><summary>Hint 1</summary>

A student's original position never matters, only their preference type.

</details>

<details><summary>Hint 2</summary>

Track how many students want 0 and how many want 1 as two counters.

</details>

<details><summary>Hint 3</summary>

Walk the sandwich stack top to bottom, decrementing the matching counter; stop the instant the matching counter is already 0, since that preference type can never be served again.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> students(n);
    for (int i = 0; i < n; i++) cin >> students[i];
    vector<int> sandwiches(n);
    for (int i = 0; i < n; i++) cin >> sandwiches[i];

    // Write your solution here.
    // Count how many students want 0 and how many want 1. Walk the
    // sandwich stack from top (index 0) to bottom, decrementing the
    // matching count, or stopping the moment that count is 0. Print
    // the sum of the two remaining counts.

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
        int[] students = new int[n];
        for (int i = 0; i < n; i++) students[i] = sc.nextInt();
        int[] sandwiches = new int[n];
        for (int i = 0; i < n; i++) sandwiches[i] = sc.nextInt();

        // Write your solution here.
        // Count how many students want 0 and how many want 1. Walk the
        // sandwich stack from top (index 0) to bottom, decrementing the
        // matching count, or stopping the moment that count is 0. Print
        // the sum of the two remaining counts.
    }
}

```

**python**

```python
def main():
    n = int(input())
    students = list(map(int, input().split()))
    sandwiches = list(map(int, input().split()))

    # Write your solution here.
    # Count how many students want 0 and how many want 1. Walk the
    # sandwich stack from top (index 0) to bottom, decrementing the
    # matching count, or stopping the moment that count is 0. Print
    # the sum of the two remaining counts.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const students = data[1].split(' ').map(Number);
const sandwiches = data[2].split(' ').map(Number);

// Write your solution here.
// Count how many students want 0 and how many want 1. Walk the
// sandwich stack from top (index 0) to bottom, decrementing the
// matching count, or stopping the moment that count is 0. Print
// the sum of the two remaining counts.

```

## Sample test cases

**Test 1**

Input:

```
6
1 1 1 0 0 1
1 0 0 0 1 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
4
1 1 0 0
0 1 0 1
```

Expected output:

```
0
```

