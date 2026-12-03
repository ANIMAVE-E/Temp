# Moving Average from Data Stream

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: queues · Category: Queues

> Brute force to optimized: rescanning the window every call versus a queue with a running sum updated incrementally.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/moving-average-from-data-stream  
Code editor: https://algorithmxlr8.io/solve-dsa/moving-average-from-data-stream

## 1. Problem Statement

Given a stream of integers and a window size, calculate the moving average of all integers in the sliding window. Implement the MovingAverage class: MovingAverage(int size) initializes the object with the window size; double next(int val) adds val to the stream and returns the moving average of the LAST size values (or fewer, if fewer than size values have arrived so far).

![](../images/moving-average-from-data-stream/1785054698637-554706023.png)

*A queue holding exactly the last "size" values, alongside a running sum, directly computes each moving average in O(1)*

| Aspect | Detail |
|---|---|
| Input | A window size, and a sequence of calls to next(val) |
| Output | For each call, the average of the last (up to) size values seen |
| Goal | Answer each call in O(1), rather than recomputing the average from scratch each time |
| Constraints | 1 <= size <= 1000; -10^5 <= val <= 10^5; at most 10^4 calls to next |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A FIXED-SIZE sliding window of the MOST RECENT values | A queue directly models this: new values enqueue at the back, and the oldest value is evicted from the front once the window exceeds its size |
| The average changes incrementally with each new value | Maintaining a running SUM (updated by simple addition/subtraction) avoids ever needing to rescan the window to recompute it |

---

## 3. Understand the Problem

At any point, only the LAST "size" values (or fewer, if the stream is still shorter than the window) matter for the average; as new values arrive, the OLDEST value in the current window must be dropped once the window would otherwise grow beyond its fixed size.

> **Analogy: A Rolling GPA Calculated From Only Your Most Recent Courses**
> 
> Imagine calculating a rolling grade-point-average using only your most recent N courses: as a new grade comes in, it joins the average, and if you now have more than N grades on record, the OLDEST one drops off entirely, no longer counted. A queue directly tracks exactly this "most recent N" set, and keeping a running total (rather than re-adding every grade each time) makes updating the average instant.

![](../images/moving-average-from-data-stream/1785054700497-319022301.png)

*Each new value enqueues and adds to the running sum; once the queue exceeds the window size, the oldest value is dequeued and subtracted back out*

---

## 4. Understand with Examples

### Example: size = 3; next(1), next(10), next(3), next(5)

| Call | Queue after | Running sum | Average |
|---|---|---|---|
| next(1) | [1] | 1 | 1/1 = 1 |
| next(10) | [1,10] | 11 | 11/2 = 5.5 |
| next(3) | [1,10,3] | 14 | 14/3 = 4.66667 |
| next(5) | [10,3,5] (1 evicted, size exceeded 3) | 18 (14+5-1) | 18/3 = 6 |

---

## 5. How Should We Think?

Before recomputing the sum of the current window from scratch on every single call (rescanning up to "size" values each time), notice that maintaining a running sum, updated incrementally as values enter and leave the window, makes each call O(1).

> 💡 **Building the Intuition**
> 
> Observation 1: A queue directly and naturally maintains "the most recent size values," since new values always enqueue at the back, and the window's size constraint means the OLDEST value (at the front) is exactly what must be evicted once the window overflows.  
>   
> Observation 2: Rather than summing the entire queue's contents on every call, a running sum can be maintained incrementally: adding the newly enqueued value, and subtracting any value that gets evicted.  
>   
> Observation 3: The average itself is then simply the running sum divided by the CURRENT queue size (which may be smaller than "size" during the initial ramp-up period, before the window has fully filled).  
>   
> Observation 4: This combination (a queue for tracking membership, a running sum for the total) achieves O(1) per call, regardless of the window size.

This is the sliding-window-with-running-aggregate technique: a queue tracks exactly which values are currently "in the window," while a running sum (updated incrementally) avoids ever needing to rescan.

---

## 6. Brute Force Solution

Store every value seen so far in a list, trimming from the front if the window size is exceeded, and recompute the sum by rescanning the entire current window on every single call.

### Step by step algorithm

- Append the new value to the list; if the list now exceeds the window size, remove the oldest (front) value.
- Sum every value currently in the list, and divide by the list's length, to compute the average.

**python**

```python
class MovingAverage:
    def __init__(self, size):
        self.size = size
        self.values = []

    def next(self, val):
        self.values.append(val)
        if len(self.values) > self.size:
            self.values.pop(0)                                            # O(n) shift to drop the oldest value
        return sum(self.values) / len(self.values)                        # O(n) rescan every single call


if __name__ == "__main__":
    ma = MovingAverage(3)
    print(ma.next(1))
    print(ma.next(10))
    print(ma.next(3))
    print(ma.next(5))
```

**java**

```java
import java.util.*;

public class Main {
    class MovingAverage {
        int size;
        List<Integer> values = new ArrayList<>();

        MovingAverage(int size) { this.size = size; }

        double next(int val) {
            values.add(val);
            if (values.size() > size) {
                values.remove(0);                                                     // O(n) shift to drop the oldest value
            }
            double sum = 0;
            for (int v : values) sum += v;                                              // O(n) rescan every single call
            return sum / values.size();
        }
    }

    public static void main(String[] args) {
        MovingAverage ma = new MovingAverage(3);
        System.out.println(ma.next(1));
        System.out.println(ma.next(10));
        System.out.println(ma.next(3));
        System.out.println(ma.next(5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MovingAverage {
public:
    int size;
    vector<int> values;

    MovingAverage(int size) : size(size) {}

    double next(int val) {
        values.push_back(val);
        if ((int)values.size() > size) {
            values.erase(values.begin());                                             // O(n) shift to drop the oldest value
        }
        double sum = 0;
        for (int v : values) sum += v;                                                  // O(n) rescan every single call
        return sum / values.size();
    }
};

int main() {
    MovingAverage ma(3);
    cout << ma.next(1) << endl;
    cout << ma.next(10) << endl;
    cout << ma.next(3) << endl;
    cout << ma.next(5) << endl;
    return 0;
}
```

### Why the code is written this way

- Trimming from the front directly maintains the "last size values" window, though at O(n) cost per removal on a plain list.
- Rescanning the entire window to compute the sum is the most direct interpretation of "average," but repeats the same summation work every single call.

---

## 7. Analyze the Brute Force

Correctly computes the moving average, since it directly sums the current window's exact contents each time.

> **Time and Space Complexity**
> 
> **Time:** O(size) per call, for both the front removal and the resummation.  
> **Space:** O(size), for the stored window.

**Limitation:** resumming the entire window on every call is unnecessary; maintaining a running sum incrementally achieves the same result in O(1) per call.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force resums the window from scratch every call. Instead, maintain a queue (for tracking which values are in the window) alongside a running sum (updated incrementally): on each next(val), enqueue val and add it to the running sum; if the queue now exceeds the window size, dequeue the oldest value and subtract it from the running sum. The average is simply runningSum divided by the queue's current size.

Maintain a deque and a runningSum variable (starting at 0). On next(val): enqueue val, add val to runningSum; if the queue's size exceeds "size," dequeue the front value and subtract it from runningSum. Return runningSum divided by the queue's current size.

---

## 9. Optimized Solution

Maintain a queue and a running sum, updated incrementally on every call, avoiding any need to rescan the window.

### Dry run for size = 3, next(1), next(10), next(3), next(5)

| Call | Queue after | runningSum after | Returned average |
|---|---|---|---|
| next(1) | [1] | 1 | 1 / 1 = 1 |
| next(10) | [1,10] | 11 | 11 / 2 = 5.5 |
| next(3) | [1,10,3] | 14 | 14 / 3 = 4.66667 |
| next(5) | [10,3,5] | 14+5-1=18 | 18 / 3 = 6 |

> **Final answer**
> 
> The sequence of averages is 1, 5.5, 4.66667, 6, matching the expected results.

**python**

```python
from collections import deque

class MovingAverage:
    def __init__(self, size):
        self.size = size
        self.queue = deque()                                                # holds only the last 'size' values
        self.running_sum = 0                                                # kept in sync incrementally, never recomputed from scratch

    def next(self, val):
        self.queue.append(val)
        self.running_sum += val
        if len(self.queue) > self.size:
            self.running_sum -= self.queue.popleft()                       # evict the oldest value, adjusting the sum in O(1)
        return self.running_sum / len(self.queue)


if __name__ == "__main__":
    ma = MovingAverage(3)
    print(ma.next(1))
    print(ma.next(10))
    print(ma.next(3))
    print(ma.next(5))
```

**java**

```java
import java.util.*;

public class Main {
    class MovingAverage {
        int size;
        Deque<Integer> queue = new ArrayDeque<>();                                    // holds only the last 'size' values
        double runningSum = 0;                                                          // kept in sync incrementally, never recomputed from scratch

        MovingAverage(int size) { this.size = size; }

        double next(int val) {
            queue.addLast(val);
            runningSum += val;
            if (queue.size() > size) {
                runningSum -= queue.pollFirst();                                            // evict the oldest value, adjusting the sum in O(1)
            }
            return runningSum / queue.size();
        }
    }

    public static void main(String[] args) {
        MovingAverage ma = new MovingAverage(3);
        System.out.println(ma.next(1));
        System.out.println(ma.next(10));
        System.out.println(ma.next(3));
        System.out.println(ma.next(5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MovingAverage {
public:
    int size;
    deque<int> q;                                                                          // holds only the last 'size' values
    double runningSum = 0;                                                                    // kept in sync incrementally, never recomputed from scratch

    MovingAverage(int size) : size(size) {}

    double next(int val) {
        q.push_back(val);
        runningSum += val;
        if ((int)q.size() > size) {
            runningSum -= q.front();
            q.pop_front();                                                                       // evict the oldest value, adjusting the sum in O(1)
        }
        return runningSum / q.size();
    }
};

int main() {
    MovingAverage ma(3);
    cout << ma.next(1) << endl;
    cout << ma.next(10) << endl;
    cout << ma.next(3) << endl;
    cout << ma.next(5) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) per call, for both the queue operations and the running sum updates.  
> **Space:** O(size), for the queue holding the current window.

### Why This Works

Since the running sum is updated by exactly the SAME amount that the actual window's total changes by (adding the new value, subtracting any evicted value), it always stays perfectly synchronized with the sum of whatever is currently in the queue, without ever needing to be recomputed from scratch. Dividing by the queue's CURRENT size (not always the fixed window size) correctly handles the initial ramp-up period, before the window has fully filled.

| Case | What happens |
|---|---|
| The window has not yet filled to its full size | The queue's current (smaller) size is used as the divisor, correctly averaging over however many values have arrived so far |
| The window is full and a new value arrives | The oldest value is evicted and subtracted from the running sum, keeping the window at exactly "size" values |
| Every call | O(1) work: one enqueue, one sum addition, and (conditionally) one dequeue and sum subtraction |

### Code walkthrough

- The running sum is updated in the SAME step as each enqueue/dequeue, never as a separate rescanning pass.
- The eviction check (queue size exceeds the window size) correctly triggers only once the window would otherwise grow too large, never prematurely.
- Dividing by the queue's actual current length (not a hardcoded "size") correctly handles the early calls, before the window has fully filled up.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rescan and resum the window every call) | O(size) per call | O(size) | Correct, but repeats the same summation work unnecessarily |
| Optimized (queue + running sum) | O(1) per call | O(size) | Updates the sum incrementally, never rescanning the window |

---

## 11. Key Takeaways

A fixed-size sliding window over a stream is a natural fit for a queue (tracking membership) paired with a running AGGREGATE (like a sum), updated incrementally as values enter and leave the window, avoiding any need to ever rescan.

### Common mistakes

- Recomputing the sum by rescanning the queue on every call, missing the O(1) incremental-update opportunity entirely.
- Dividing by a fixed "size" instead of the queue's CURRENT size, which would be incorrect during the initial ramp-up period before the window fills.
- Forgetting to subtract the evicted value from the running sum, leaving it silently incorrect after the first eviction.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Window size of 1 | Every call's average is simply the most recent value itself |
| Fewer values have arrived than the window size | The average is correctly computed over whatever HAS arrived so far, using the queue's current (smaller) size |
| A very large number of calls (near the constraint limit) | The O(1)-per-call technique scales linearly overall, unlike the brute force's O(size) per call |

### Interview tips

- Explicitly stating "maintain a running sum incrementally, never recompute it" demonstrates the key optimization insight clearly and directly.

> **If The Interviewer Says This, Think This**
> 
> "Fixed-size sliding window over a STREAM, needing an aggregate like sum/average" points toward a queue for membership tracking, paired with a running aggregate updated incrementally.

### Interview Follow-up Questions

- How would you extend this to also support a moving MAXIMUM or MINIMUM (not just average)? A running sum works for sums, but max/min require a different structure (a monotonic deque), since removing an arbitrary element from a running max/min is not simply "subtract it back out" the way sums allow.
- How would you handle a window defined by TIME (not a fixed count of values), similar to Number of Recent Calls? The exact same queue-based eviction technique applies, just checking timestamps against a time threshold instead of a fixed count.
- What if new values could also be REMOVED from the middle of the stream after being added? A queue alone would no longer suffice; a different structure (like an indexed balanced tree) would be needed to support arbitrary removal efficiently.

### Pattern Connections

- A direct application of the sliding-window queue pattern shared with Number of Recent Calls elsewhere in this category, here additionally maintaining a running SUM rather than just a count.

> **Complexity Summary**
> 
> Brute force: O(size) per call; O(size) space.  
> Optimized (queue + running sum): O(1) per call; O(size) space.

---

## 12. Final Summary

- **Pattern:** Sliding-window queue with a running aggregate (sum)
- **Core Idea:** A queue tracks exactly the current window's membership; a running sum, updated incrementally on every enqueue/dequeue, avoids ever needing to rescan the window
- **Time:** O(1) per call
- **Space:** O(size)
- **Most Important Observation:** Dividing by the queue's CURRENT size (not the fixed window size) correctly handles the initial ramp-up period before the window fully fills
- **Interview Difficulty:** Easy
- **One-line memory trick:** Enqueue + add to sum; if oversized, dequeue + subtract from sum; average = sum / queue size

---

# Practice in the code editor

## Problem

Given a stream of integers and a window size, calculate the moving average of all integers in the sliding window.

Implement the MovingAverage class:
- MovingAverage(int size) Initializes the object with the size of the window size.
- double next(int val) Returns the moving average of the last size values of the stream.

When fewer than size values have arrived so far, the average is taken over all the values seen so far. Once the window is full, each new value pushes the oldest value out of the window, so the average always covers the most recent size values. The average is a real number and is not rounded down.

On this site the whole stream is given at once: create a MovingAverage with the given size, then call next once for every value in stream order and print each returned average.

Input format: The first line contains two integers size and n, the window size and the number of values in the stream. The second line contains n space-separated integers, the values passed to next in order.

Output format: Print n lines. The ith line is the value returned by the ith call to next, printed with exactly 5 digits after the decimal point (rounded, as printf with %.5f does).

## Examples

**Example 1**

```
Input:  size = 3, stream = [1,10,3,5]
Output: [1.00000,5.50000,4.66667,6.00000]
```

next(1) = 1 / 1 = 1.0. next(10) = (1 + 10) / 2 = 5.5. next(3) = (1 + 10 + 3) / 3 = 4.66667. next(5) = (10 + 3 + 5) / 3 = 6.0, because the window holds only the last 3 values and 1 has left it.
**Example 2**

```
Input:  size = 2, stream = [4,8,6,2]
Output: [4.00000,6.00000,7.00000,4.00000]
```

next(4) = 4 / 1 = 4.0. next(8) = (4 + 8) / 2 = 6.0. next(6) = (8 + 6) / 2 = 7.0. next(2) = (6 + 2) / 2 = 4.0.

## Constraints

- `1 <= size <= 1000`
- `-10^5 <= val <= 10^5`
- `At most 10^4 calls will be made to next`

## Hints

<details><summary>Hint 1</summary>

Use a queue to hold exactly the current window's values (the last 'size' values seen).

</details>

<details><summary>Hint 2</summary>

Maintain a running sum, updated incrementally: add the new value; if the window now exceeds 'size', dequeue the oldest value and subtract it.

</details>

<details><summary>Hint 3</summary>

The average is the running sum divided by the queue's CURRENT size (which may be less than 'size' during the initial ramp-up).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int size, n;
    cin >> size >> n;
    vector<int> values(n);
    for (int i = 0; i < n; i++) cin >> values[i];

    // Write your solution here.
    // For each value (in order), return the moving average of the last
    // "size" values (or fewer, during the initial ramp-up). Use a
    // queue holding the current window, plus a running sum updated
    // incrementally on every enqueue/dequeue. Print each average on
    // its own line, formatted to exactly 5 decimal places.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int size = sc.nextInt();
        int n = sc.nextInt();
        int[] values = new int[n];
        for (int i = 0; i < n; i++) values[i] = sc.nextInt();

        // Write your solution here.
        // For each value (in order), return the moving average of the last
        // "size" values (or fewer, during the initial ramp-up). Use a
        // queue holding the current window, plus a running sum updated
        // incrementally on every enqueue/dequeue. Print each average on
        // its own line, formatted to exactly 5 decimal places.
    }
}

```

**python**

```python
def main():
    size, n = map(int, input().split())
    values = list(map(int, input().split()))

    # Write your solution here.
    # For each value (in order), return the moving average of the last
    # "size" values (or fewer, during the initial ramp-up). Use a
    # queue holding the current window, plus a running sum updated
    # incrementally on every enqueue/dequeue. Print each average on
    # its own line, formatted to exactly 5 decimal places.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [size, n] = data[0].split(' ').map(Number);
const values = data[1].split(' ').map(Number);

// Write your solution here.
// For each value (in order), return the moving average of the last
// "size" values (or fewer, during the initial ramp-up). Use a
// queue holding the current window, plus a running sum updated
// incrementally on every enqueue/dequeue. Print each average on
// its own line, formatted to exactly 5 decimal places.

```

## Sample test cases

**Test 1**

Input:

```
3 4
1 10 3 5
```

Expected output:

```
1.00000
5.50000
4.66667
6.00000
```
**Test 2**

Input:

```
2 4
4 8 6 2
```

Expected output:

```
4.00000
6.00000
7.00000
4.00000
```

