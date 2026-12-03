# Exclusive Time of Functions

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: per-call adjusted start times versus a single shared "previous timestamp" that credits every gap to whoever was actually running.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/exclusive-time-of-functions  
Code editor: https://algorithmxlr8.io/solve-dsa/exclusive-time-of-functions

## 1. Problem Statement

On a single-threaded CPU, n functions (IDs 0 to n-1) execute, tracked via a call stack: a "start" log pushes a function's ID, an "end" log pops it. Given the logs (each formatted as "id:start_or_end:timestamp"), return the EXCLUSIVE time of each function: the total time it spent running, NOT counting time spent inside any nested (child) function calls.

![](../images/exclusive-time-of-functions/1785053717718-124170748.png)

*A call stack of function IDs directly tracks who is currently executing; time gaps between events are credited to whoever was on top of the stack*

| Aspect | Detail |
|---|---|
| Input | n (number of functions) and a list of logs, each "id:start_or_end:timestamp" |
| Output | An array where entry i is function i's total exclusive execution time |
| Goal | Correctly attribute time to the RUNNING function only, excluding time spent in nested calls |
| Constraints | 1 <= n <= 100; 1 <= logs.length <= 500; logs are sorted by timestamp for the same function, and correctly nested (well-formed start/end pairs) |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A LITERAL call stack is described in the problem itself | A stack of function IDs directly models "who is currently executing" at any point in time |
| Time must be attributed EXCLUSIVELY (excluding nested calls) | Track the gap between consecutive log events, crediting it to whichever function was on TOP of the stack during that gap |

---

## 3. Understand the Problem

Function calls nest like a real call stack: the currently-running function is always whichever ID is on TOP of the stack. Between any two consecutive log events, exactly one function was continuously running (the one on top), so the ELAPSED TIME between those events should be credited entirely to that function, never to whichever function called it.

> **Analogy: A Relay Race Baton, Timed Precisely**
> 
> Imagine a relay race where only ONE runner ever holds the baton at a time, and passing it (a nested function call starting) or receiving it back (a nested call finishing) are the only moments that matter. The time between any two such baton-passing moments should be credited entirely to whoever was actually HOLDING the baton during that stretch, never to a runner who had already passed it off.

![](../images/exclusive-time-of-functions/1785053719424-841600468.png)

*A "start" event first credits the time since the last event to whoever was running before pushing the new function; an "end" event credits the final stretch (inclusive) to the function that just finished*

---

## 4. Understand with Examples

### Example: n=2, logs = ["0:start:0","1:start:2","1:end:5","0:end:6"]

| Log | Action | Credited | result after |
|---|---|---|---|
| 0:start:0 | Stack empty, no credit yet; push 0; prevTime=0 | - | [0,0] |
| 1:start:2 | Credit (2-0)=2 to function 0 (was running); push 1; prevTime=2 | 0 gets 2 | [2,0] |
| 1:end:5 | Credit (5-2+1)=4 to function 1 (ending); pop 1; prevTime=6 | 1 gets 4 | [2,4] |
| 0:end:6 | Credit (6-6+1)=1 to function 0 (ending); pop 0; prevTime=7 | 0 gets 1 more (total 3) | [3,4] |

> **Answer**
> 
> [3,4], matching the expected result

---

## 5. How Should We Think?

Before trying to track each function's total elapsed time and then separately subtracting out nested call durations, notice that tracking the GAP between consecutive log events, and crediting it to whoever was executing during that gap, directly and simply computes exclusive time in a single pass.

> 💡 **Building the Intuition**
> 
> Observation 1: Between any two consecutive log timestamps, exactly ONE function is continuously executing: whichever ID is currently on TOP of the call stack.  
>   
> Observation 2: When a "start" event occurs, the time elapsed SINCE the previous event was spent by whoever was on top of the stack BEFORE this new function was pushed; that gap should be credited to THEM, not the newly starting function.  
>   
> Observation 3: When an "end" event occurs, the function being popped was running for the gap since the previous event, PLUS this exact tick itself (since timestamps are INCLUSIVE on both ends); that combined duration is credited to the function now ending.  
>   
> Observation 4: After crediting an "end" event, the NEXT tracked time should start from immediately AFTER this timestamp (ts + 1), since this exact tick has already been fully accounted for.  
>   
> Recognizing that credit is always assigned based on WHO WAS ON TOP during a given gap (not based on which function the current log line refers to) is the key insight.

This is a stack-based simulation tracking a "previous timestamp": each log event credits the elapsed gap to whoever was running during that gap (the stack's top before a start, or the function itself on an end), then advances the tracking timestamp accordingly.

---

## 6. Brute Force Solution

Track, for each currently active call, its own running start time; when a call ends, compute its full duration and credit it, then explicitly SUBTRACT that same duration from its caller's running total (since that time was spent nested inside the child, not the caller itself).

### Step by step algorithm

- Maintain a stack of (function ID, adjusted start time) pairs for currently active calls.
- When a call ends, compute its full duration (end - start + 1), credit it to that function, and then ADD that same duration to the new top of the stack's tracked start time (effectively shrinking how much time the caller will be credited for, since this nested duration should not count toward it).

**python**

```python
def exclusive_time(n, logs):
    result = [0] * n
    running = []                                                            # (function_id, start_timestamp) for every currently-active call
    for log in logs:
        id_str, kind, ts_str = log.split(':')
        fid, ts = int(id_str), int(ts_str)
        if kind == 'start':
            running.append([fid, ts])
        else:
            start_id, start_ts = running.pop()
            duration = ts - start_ts + 1
            result[start_id] += duration
            if running:                                                     # this duration was spent NESTED inside the caller: subtract it back out
                running[-1][1] += duration
    return result


if __name__ == "__main__":
    print(exclusive_time(2, ["0:start:0", "1:start:2", "1:end:5", "0:end:6"]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] exclusiveTime(int n, List<String> logs) {
        int[] result = new int[n];
        Deque<int[]> running = new ArrayDeque<>();                                  // [function_id, start_timestamp] for every currently-active call
        for (String log : logs) {
            String[] parts = log.split(":");
            int fid = Integer.parseInt(parts[0]);
            int ts = Integer.parseInt(parts[2]);
            if (parts[1].equals("start")) {
                running.push(new int[]{fid, ts});
            } else {
                int[] top = running.pop();
                int duration = ts - top[1] + 1;
                result[top[0]] += duration;
                if (!running.isEmpty()) {                                                // this duration was spent NESTED inside the caller: subtract it back out
                    running.peek()[1] += duration;
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        List<String> logs = Arrays.asList("0:start:0", "1:start:2", "1:end:5", "0:end:6");
        System.out.println(Arrays.toString(solution.exclusiveTime(2, logs)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> exclusiveTime(int n, vector<string>& logs) {
    vector<int> result(n, 0);
    vector<pair<int,int>> running;                                                    // {function_id, start_timestamp} for every currently-active call
    for (const string& log : logs) {
        int c1 = log.find(':'), c2 = log.find(':', c1 + 1);
        int fid = stoi(log.substr(0, c1));
        string kind = log.substr(c1 + 1, c2 - c1 - 1);
        int ts = stoi(log.substr(c2 + 1));
        if (kind == "start") {
            running.push_back({fid, ts});
        } else {
            auto [startId, startTs] = running.back();
            running.pop_back();
            int duration = ts - startTs + 1;
            result[startId] += duration;
            if (!running.empty()) {                                                     // this duration was spent NESTED inside the caller: subtract it back out
                running.back().second += duration;
            }
        }
    }
    return result;
}

int main() {
    vector<string> logs = {"0:start:0", "1:start:2", "1:end:5", "0:end:6"};
    vector<int> result = exclusiveTime(2, logs);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Tracking each call's OWN start time (adjusted as nested children complete) directly computes exclusive duration via subtraction, without needing to track a separate global "previous timestamp."
- Adjusting the caller's start time forward by the child's duration is what "removes" the nested time from the caller's eventual total.

---

## 7. Analyze the Brute Force

Correctly computes exclusive time for every function, since each nested call's duration is explicitly subtracted from its caller's eventual total.

> **Time and Space Complexity**
> 
> **Time:** O(m), where m is the number of logs, each processed once.  
> **Space:** O(n), for the call stack (bounded by the maximum nesting depth).

This approach is already close to optimal; the main "optimization" available is simplifying the bookkeeping using a single shared "previous timestamp" variable instead of per-call adjusted start times, which is often considered the cleaner standard solution.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Rather than adjusting each caller's tracked start time as children complete, track a SINGLE shared "previous timestamp" variable globally. On a "start" event, credit the gap since prevTime to whoever is CURRENTLY on top of the stack (before pushing the new function), then update prevTime. On an "end" event, credit the gap since prevTime PLUS this tick itself to the function being popped, then set prevTime to one past this tick.

Maintain a stack of function IDs and a prevTime variable (starting at 0). For a "start" log: if the stack is non-empty, add (ts - prevTime) to the current top's result; push the new function ID; set prevTime = ts. For an "end" log: add (ts - prevTime + 1) to the popped function's result; set prevTime = ts + 1.

---

## 9. Optimized Solution

Track a single shared "previous timestamp," crediting the gap since it to whoever was running, on every log event.

### Dry run for n=2, logs = ["0:start:0","0:start:2","0:end:5","1:start:6","1:end:6","0:end:7"]

| Log | Action | result after |
|---|---|---|
| 0:start:0 | Stack empty: no credit; push 0; prevTime=0 | [0,0] |
| 0:start:2 | Credit (2-0)=2 to top (0); push 0 again; prevTime=2 | [2,0] |
| 0:end:5 | Credit (5-2+1)=4 to popped (0); prevTime=6 | [6,0] |
| 1:start:6 | Credit (6-6)=0 to top (0); push 1; prevTime=6 | [6,0] |
| 1:end:6 | Credit (6-6+1)=1 to popped (1); prevTime=7 | [6,1] |
| 0:end:7 | Credit (7-7+1)=1 to popped (0); prevTime=8 | [7,1] |

> **Final answer**
> 
> [7,1], matching the expected result.

**python**

```python
def exclusive_time(n, logs):
    result = [0] * n
    stack = []                                                              # the call stack: IDs of currently-active (nested) function calls
    prev_time = 0                                                           # the timestamp the LAST log event was processed at
    for log in logs:
        id_str, kind, ts_str = log.split(':')
        fid, ts = int(id_str), int(ts_str)
        if kind == 'start':
            if stack:
                result[stack[-1]] += ts - prev_time                        # credit the gap since the last event to whoever was RUNNING
            stack.append(fid)
            prev_time = ts
        else:
            result[stack.pop()] += ts - prev_time + 1                      # credit the gap PLUS this final inclusive tick to the function ending
            prev_time = ts + 1                                            # the NEXT function (if any) starts counting from right after this tick
    return result


if __name__ == "__main__":
    print(exclusive_time(2, ["0:start:0", "0:start:2", "0:end:5", "1:start:6", "1:end:6", "0:end:7"]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] exclusiveTime(int n, List<String> logs) {
        int[] result = new int[n];
        Deque<Integer> stack = new ArrayDeque<>();                                     // the call stack: IDs of currently-active (nested) function calls
        int prevTime = 0;                                                                // the timestamp the LAST log event was processed at
        for (String log : logs) {
            String[] parts = log.split(":");
            int fid = Integer.parseInt(parts[0]);
            int ts = Integer.parseInt(parts[2]);
            if (parts[1].equals("start")) {
                if (!stack.isEmpty()) result[stack.peek()] += ts - prevTime;                  // credit the gap since the last event to whoever was RUNNING
                stack.push(fid);
                prevTime = ts;
            } else {
                result[stack.pop()] += ts - prevTime + 1;                                     // credit the gap PLUS this final inclusive tick to the function ending
                prevTime = ts + 1;                                                            // the NEXT function (if any) starts counting from right after this tick
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        List<String> logs = Arrays.asList("0:start:0", "0:start:2", "0:end:5", "1:start:6", "1:end:6", "0:end:7");
        System.out.println(Arrays.toString(solution.exclusiveTime(2, logs)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> exclusiveTime(int n, vector<string>& logs) {
    vector<int> result(n, 0);
    vector<int> stack;                                                                       // the call stack: IDs of currently-active (nested) function calls
    int prevTime = 0;                                                                           // the timestamp the LAST log event was processed at
    for (const string& log : logs) {
        int c1 = log.find(':'), c2 = log.find(':', c1 + 1);
        int fid = stoi(log.substr(0, c1));
        string kind = log.substr(c1 + 1, c2 - c1 - 1);
        int ts = stoi(log.substr(c2 + 1));
        if (kind == "start") {
            if (!stack.empty()) result[stack.back()] += ts - prevTime;                             // credit the gap since the last event to whoever was RUNNING
            stack.push_back(fid);
            prevTime = ts;
        } else {
            result[stack.back()] += ts - prevTime + 1;                                             // credit the gap PLUS this final inclusive tick to the function ending
            stack.pop_back();
            prevTime = ts + 1;                                                                     // the NEXT function (if any) starts counting from right after this tick
        }
    }
    return result;
}

int main() {
    vector<string> logs = {"0:start:0", "0:start:2", "0:end:5", "1:start:6", "1:end:6", "0:end:7"};
    vector<int> result = exclusiveTime(2, logs);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(m), each log processed once.  
> **Space:** O(n), for the call stack.

### Why This Works

The single prevTime variable always represents "the timestamp up to which time has already been credited to SOMEONE." Every gap since prevTime is credited to exactly one function (whoever was actually executing during that gap), and prevTime is then advanced past whatever was just credited, ensuring no time is ever double-counted or missed. The "+1" on end events correctly accounts for timestamps being INCLUSIVE at both the start and end of a call.

| Case | What happens |
|---|---|
| "start" event, stack non-empty | The gap since prevTime is credited to the CURRENT top (about to be superseded by the new nested call) |
| "start" event, stack empty | No credit is given (nothing was running before this very first call) |
| "end" event | The gap since prevTime, PLUS this final inclusive tick, is credited to the function being popped |

### Code walkthrough

- Checking "stack is non-empty" before crediting on a start event correctly handles the very first function call, which has no prior running function to credit.
- The "+1" adjustment on end events (and the corresponding "ts + 1" for the next prevTime) precisely handles the inclusive timestamp convention this problem uses.
- Parsing each log line by splitting on ":" cleanly extracts the function ID, event type, and timestamp for processing.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (per-call adjusted start times) | O(m) | O(n) | Correct, but requires adjusting the caller's tracked start time on every nested completion |
| Optimized (single shared "previous timestamp") | O(m) | O(n) | Simpler bookkeeping using one shared variable instead of per-call adjustments |

---

## 11. Key Takeaways

When a problem literally describes a call stack, modeling it directly with an actual stack (of function IDs) and tracking the gap between consecutive events (crediting it to whoever was executing during that gap) is the natural and efficient approach to computing exclusive time.

### Common mistakes

- Forgetting the "+1" adjustment on end events, since timestamps are inclusive on BOTH the start and end of a function call.
- Crediting time to the function named in a "start" log line, rather than to whoever was ALREADY running before that new call began.
- Mishandling the very first log event (an empty stack), which should not credit any time, since nothing was running before it.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single function that never has any nested calls | Its exclusive time simply equals its total (end - start + 1) duration |
| A function calling itself recursively (same ID nested) | Handled correctly, since the stack can contain the SAME ID multiple times at different nesting levels |
| Back-to-back calls with zero gap between an end and the next start | Correctly contributes 0 additional credited time for that (empty) gap |

### Interview tips

- Explicitly stating "credit is based on WHO WAS RUNNING during a gap, not which function the current log line names" clarifies the trickiest conceptual point in this problem right away.

> **If The Interviewer Says This, Think This**
> 
> "A call stack with start/end events, needing EXCLUSIVE (not total) time per function" points toward tracking the gap between consecutive events, crediting it to whoever was on top of the stack during that gap.

### Interview Follow-up Questions

- How would you compute each function's TOTAL (inclusive of nested calls) time instead? Simply track (end - start + 1) directly per top-level call invocation, without needing to subtract out nested durations at all.
- How would this change if timestamps could be non-integer (fractional) values? The same core logic applies directly, just without the "+1" tick adjustment, which specifically exists to handle this problem's inclusive-integer-timestamp convention.
- What if logs were NOT guaranteed to be well-formed (mismatched start/end)? Additional validation would be needed, likely rejecting the input or defining explicit error-handling behavior, since the current algorithm assumes well-formed nesting.

### Pattern Connections

- A direct, literal application of the call-stack pattern that underlies real program execution, distinct from other stack problems in this category (like Valid Parentheses) in that it tracks accumulated TIME rather than just structural matching.

> **Complexity Summary**
> 
> Brute force: O(m) time, O(n) space.  
> Optimized (single shared previous-timestamp): O(m) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Call-stack simulation with gap-based time crediting
- **Core Idea:** Track a single "previous timestamp"; every log event credits the elapsed gap since it to whoever was actually running during that gap (the stack's top before a start, or the ending function itself, plus one inclusive tick)
- **Time:** O(m)
- **Space:** O(n)
- **Most Important Observation:** Time is always credited based on WHO WAS RUNNING during a gap, never based on which function the current log line happens to name
- **Interview Difficulty:** Medium
- **One-line memory trick:** "start": credit gap to current top, then push. "end": credit gap+1 to popped, prevTime=ts+1

---

# Practice in the code editor

## Problem

On a single-threaded CPU, we execute a program containing n functions. Each function has a unique ID between 0 and n - 1.

Function calls are stored in a call stack: when a function call starts, its ID is pushed onto the stack, and when a function call ends, its ID is popped off the stack. The function whose ID is at the top of the stack is the current function being executed. Each time a function starts or ends, we write a log with the ID, whether it started or ended, and the timestamp.

You are given a list logs, where logs[i] represents the i-th log message formatted as a string "{function_id}:{"start" | "end"}:{timestamp}". For example, "0:start:3" means a function call with function ID 0 started at the beginning of timestamp 3, and "1:end:2" means a function call with function ID 1 ended at the end of timestamp 2. Note that a function can be called multiple times, possibly recursively.

A function's exclusive time is the sum of execution times for all function calls in the program. For example, if a function is called twice, one call executing for 2 time units and another call executing for 1 time unit, the exclusive time is 2 + 1 = 3. Time spent inside a nested call counts only for the nested call, not for its caller.

Return the exclusive time of each function in an array, where the value at the i-th index represents the exclusive time for the function with ID i.

Input format: the first line has two integers n and m, where m is the number of logs. Each of the next m lines is one log in the format id:start:timestamp or id:end:timestamp, in the order they were written.

Output format: print n integers on one line separated by spaces, the exclusive times of functions 0 to n - 1.

## Examples

**Example 1**

```
Input:  n = 2, logs = ["0:start:0","1:start:2","1:end:5","0:end:6"]
Output: 3 4
```

Function 0 starts at the beginning of time 0 and runs for 2 units (times 0 and 1). Function 1 starts at the beginning of time 2, runs for 4 units and ends at the end of time 5. Function 0 resumes at time 6 and ends at the end of time 6, running 1 more unit. So function 0 runs 2 + 1 = 3 units and function 1 runs 4 units.
**Example 2**

```
Input:  n = 1, logs = ["0:start:0","0:start:2","0:end:5","0:start:6","0:end:6","0:end:7"]
Output: 8
```

The outer call runs at times 0 and 1, a recursive call runs from 2 to 5 (4 units), another recursive call runs at time 6 (1 unit) and the outer call finishes at time 7 (1 unit). Everything belongs to function 0: 2 + 4 + 1 + 1 = 8.
**Example 3**

```
Input:  n = 2, logs = ["0:start:0","0:start:2","0:end:5","1:start:6","1:end:6","0:end:7"]
Output: 7 1
```

Function 0 runs at times 0 and 1, recursively from 2 to 5, and again at time 7, for 2 + 4 + 1 = 7 units. Function 1 runs only at time 6, for 1 unit.

## Constraints

- `1 <= n <= 100`
- `1 <= logs.length <= 500`
- `0 <= function_id < n`
- `0 <= timestamp <= 10^9`
- `No two start events will happen at the same timestamp`
- `No two end events will happen at the same timestamp`
- `Each function has an "end" log for each "start" log`

## Hints

<details><summary>Hint 1</summary>

Maintain a call stack of function IDs and a single 'previous timestamp' variable.

</details>

<details><summary>Hint 2</summary>

On a 'start' log: if the stack is non-empty, credit (ts - prevTime) to the current top; then push the new function and update prevTime = ts.

</details>

<details><summary>Hint 3</summary>

On an 'end' log: credit (ts - prevTime + 1) to the popped function (timestamps are inclusive); set prevTime = ts + 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<string> logs(m);
    for (int i = 0; i < m; i++) cin >> logs[i];

    // Write your solution here.
    // Each log is "id:start_or_end:timestamp". Track a call stack of
    // function IDs and a single "previous timestamp": on "start",
    // credit the gap since prevTime to the current top (if any), push,
    // and update prevTime; on "end", credit the gap plus one inclusive
    // tick to the popped function, and set prevTime = ts + 1. Print
    // the n exclusive times, space-separated.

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
        int m = sc.nextInt();
        String[] logs = new String[m];
        for (int i = 0; i < m; i++) logs[i] = sc.next();

        // Write your solution here.
        // Each log is "id:start_or_end:timestamp". Track a call stack of
        // function IDs and a single "previous timestamp": on "start",
        // credit the gap since prevTime to the current top (if any), push,
        // and update prevTime; on "end", credit the gap plus one inclusive
        // tick to the popped function, and set prevTime = ts + 1. Print
        // the n exclusive times, space-separated.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    logs = [input().strip() for _ in range(m)]

    # Write your solution here.
    # Each log is "id:start_or_end:timestamp". Track a call stack of
    # function IDs and a single "previous timestamp": on "start",
    # credit the gap since prevTime to the current top (if any), push,
    # and update prevTime; on "end", credit the gap plus one inclusive
    # tick to the popped function, and set prevTime = ts + 1. Print
    # the n exclusive times, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = data[0].split(' ').map(Number);
const logs = data.slice(1, 1 + m);

// Write your solution here.
// Each log is "id:start_or_end:timestamp". Track a call stack of
// function IDs and a single "previous timestamp": on "start",
// credit the gap since prevTime to the current top (if any), push,
// and update prevTime; on "end", credit the gap plus one inclusive
// tick to the popped function, and set prevTime = ts + 1. Print
// the n exclusive times, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
2 4
0:start:0
1:start:2
1:end:5
0:end:6
```

Expected output:

```
3 4
```
**Test 2**

Input:

```
1 6
0:start:0
0:start:2
0:end:5
0:start:6
0:end:6
0:end:7
```

Expected output:

```
8
```
**Test 3**

Input:

```
2 6
0:start:0
0:start:2
0:end:5
1:start:6
1:end:6
0:end:7
```

Expected output:

```
7 1
```

