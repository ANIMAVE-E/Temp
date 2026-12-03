# Daily Temperatures

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: a forward scan per day versus a monotonic decreasing stack of indices that resolves every day's wait at once.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/daily-temperatures  
Code editor: https://algorithmxlr8.io/solve-dsa/daily-temperatures

## 1. Problem Statement

Given an array of integers temperatures representing daily temperatures, return an array answer such that answer[i] is the number of days you would have to wait after day i to see a STRICTLY WARMER temperature. If there is no future day with a warmer temperature, answer[i] should be 0.

![](../images/daily-temperatures/1785050944745-545791453.png)

*A monotonic decreasing stack of day-indices resolves every day's "wait for warmth" in a single linear pass*

| Aspect | Detail |
|---|---|
| Input | An array of daily temperatures |
| Output | An array where each entry is the number of days until a warmer temperature, or 0 if none exists |
| Goal | Find every day's "wait" in a single linear pass |
| Constraints | 1 <= temperatures.length <= 10^5; 30 <= temperatures[i] <= 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Number of days until the next WARMER (larger) value" for every position | The classic monotonic decreasing stack technique (structurally identical to Next Greater Element I) |
| The answer is a DAY COUNT (index difference), not the warmer temperature itself | Once the warmer day is found (via the stack), the answer is simply the current index MINUS the waiting day's index |

---

## 3. Understand the Problem

This is the "next greater element" pattern, but instead of returning the next larger VALUE, it asks for the number of days (the index gap) until that next larger value appears.

> **Analogy: Counting How Many Days Until the Weather Finally Warms Up**
> 
> Imagine tracking daily temperatures and, for each day, wanting to know exactly how many days pass before the FIRST warmer day arrives. Walking through the days while keeping track of which earlier days are still "waiting" for warmth: the moment a warmer day appears, it immediately resolves the wait for every earlier day it is warmer than, and that wait is simply the gap in day-numbers between them.

![](../images/daily-temperatures/1785050946883-800950701.png)

*The stack holds day-indices still waiting for warmth; a warmer day resolves the wait for every cooler day currently waiting on top*

---

## 4. Understand with Examples

### Example: temperatures = [73,74,75,71,69,72,76,73]

| Day (temp) | Wait | Why |
|---|---|---|
| Day 0 (73) | 1 | Day 1 (74) is warmer, just 1 day later |
| Day 1 (74) | 1 | Day 2 (75) is warmer, 1 day later |
| Day 2 (75) | 4 | Day 3 (71), 4 (69), 5 (72) are all cooler; day 6 (76) is the first warmer day, 4 days later |
| Day 3 (71) | 2 | Day 5 (72) is the first warmer day, 2 days later |
| Day 4 (69) | 1 | Day 5 (72) is warmer, 1 day later |
| Day 5 (72) | 1 | Day 6 (76) is warmer, 1 day later |
| Day 6 (76) | 0 | Nothing later is warmer than 76 |
| Day 7 (73, the last day) | 0 | Nothing exists after it |

---

## 5. How Should We Think?

Recognizing this as "next greater element," but tracking DAY INDICES on the stack (instead of just values) directly, since the final answer needs an index DIFFERENCE, not the warmer value itself.

> 💡 **Building the Intuition**
> 
> Observation 1: This is structurally identical to finding the "next greater element" for every position, just returning a different piece of information (the index gap) once found.  
>   
> Observation 2: Walking through the days left to right, maintaining a stack of DAY-INDICES still WAITING for a warmer day: whenever today's temperature is warmer than the temperature on the day at the stack's top index, that day's wait is resolved.  
>   
> Observation 3: The resolved wait is simply TODAY'S index minus the WAITING day's index, since that is exactly how many days passed between them.  
>   
> Observation 4: Repeating this pop-and-resolve while the stack's top day is still cooler correctly handles today resolving MULTIPLE waiting days at once.  
>   
> Observation 5: Days remaining on the stack after the full scan never found a warmer day, so their answer stays 0 (the default).

This is the monotonic decreasing stack technique for "next greater element," storing indices so the final answer (a day-gap) is directly computable once each match is found.

---

## 6. Brute Force Solution

For each day, scan forward through every later day until the first strictly warmer temperature is found, and record how many days that took.

### Step by step algorithm

- For each day i, scan every later day j > i in order.
- The first day j found with temps[j] > temps[i] gives the answer (j - i); if none is found, the answer stays 0.

**python**

```python
def daily_temperatures(temps):
    result = [0] * len(temps)
    for i in range(len(temps)):
        for j in range(i + 1, len(temps)):                                 # scan forward for the FIRST strictly warmer day
            if temps[j] > temps[i]:
                result[i] = j - i
                break
    return result


if __name__ == "__main__":
    print(daily_temperatures([73, 74, 75, 71, 69, 72, 76, 73]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] dailyTemperatures(int[] temps) {
        int[] result = new int[temps.length];
        for (int i = 0; i < temps.length; i++) {
            for (int j = i + 1; j < temps.length; j++) {                             // scan forward for the FIRST strictly warmer day
                if (temps[j] > temps[i]) {
                    result[i] = j - i;
                    break;
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] temps = {73, 74, 75, 71, 69, 72, 76, 73};
        System.out.println(Arrays.toString(solution.dailyTemperatures(temps)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> dailyTemperatures(vector<int>& temps) {
    vector<int> result(temps.size(), 0);
    for (int i = 0; i < (int)temps.size(); i++) {
        for (int j = i + 1; j < (int)temps.size(); j++) {                           // scan forward for the FIRST strictly warmer day
            if (temps[j] > temps[i]) {
                result[i] = j - i;
                break;
            }
        }
    }
    return result;
}

int main() {
    vector<int> temps = {73, 74, 75, 71, 69, 72, 76, 73};
    vector<int> result = dailyTemperatures(temps);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The inner loop directly implements the definition: the FIRST later day with a strictly warmer temperature.
- The result array defaults to all 0s, directly matching "no future warmer day" without needing a separate check.

---

## 7. Analyze the Brute Force

Correctly finds each day's wait, since it directly scans exactly as the definition requires.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case (for example, a strictly decreasing temperature sequence, where every scan reaches the very end).  
> **Space:** O(1) extra (excluding the output).

**Limitation:** repeating a forward scan for every day is wasteful; a single monotonic stack pass resolves ALL days' waits simultaneously.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans forward for every day independently. Instead, walk through temperatures ONCE, maintaining a monotonic decreasing stack of day-indices still waiting for warmth. Whenever today's temperature is warmer than the temperature at the stack's top index, pop and record today's index minus that index as the wait, repeating until the stack's top no longer qualifies.

Walk through temperatures with a stack of indices. For each index i: while the stack is non-empty and temps[stack top] < temps[i], pop that index and set its result to i minus that index. Push i. Indices remaining on the stack at the end keep their default answer of 0.

---

## 9. Optimized Solution

Use a monotonic decreasing stack of day-indices to resolve every day's wait in a single linear pass.

### Dry run for temps = [73,74,75,71,69,72,76,73] (partial)

| Index (temp) | Action | Stack after | Resolved this step |
|---|---|---|---|
| 0 (73) | Push | [0] | - |
| 1 (74) | temps[0]=73 < 74: pop 0, result[0]=1-0=1. Push 1 | [1] | day 0 -> wait 1 |
| 2 (75) | temps[1]=74 < 75: pop 1, result[1]=2-1=1. Push 2 | [2] | day 1 -> wait 1 |
| 3 (71) | temps[2]=75 not < 71: push | [2,3] | - |
| 4 (69) | temps[3]=71 not < 69: push | [2,3,4] | - |
| 5 (72) | temps[4]=69 < 72: pop 4, result[4]=5-4=1. temps[3]=71 < 72: pop 3, result[3]=5-3=2. temps[2]=75 not < 72: stop. Push 5 | [2,5] | day 4 -> wait 1, day 3 -> wait 2 |

> **Final answer**
> 
> Continuing this process through the rest of the array gives [1,1,4,2,1,1,0,0], matching the expected output.

**python**

```python
def daily_temperatures(temps):
    result = [0] * len(temps)
    stack = []                                                              # a monotonic DECREASING stack of day-indices still awaiting warmth
    for i, temp in enumerate(temps):
        while stack and temps[stack[-1]] < temp:                           # today is warmer than everything waiting on top
            idx = stack.pop()
            result[idx] = i - idx                                          # the WAIT is simply the gap in days (index difference)
        stack.append(i)
    return result                                                           # anything left on the stack never got warmer (stays 0)


if __name__ == "__main__":
    print(daily_temperatures([73, 74, 75, 71, 69, 72, 76, 73]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] dailyTemperatures(int[] temps) {
        int[] result = new int[temps.length];
        Deque<Integer> stack = new ArrayDeque<>();                                    // a monotonic DECREASING stack of day-indices still awaiting warmth
        for (int i = 0; i < temps.length; i++) {
            while (!stack.isEmpty() && temps[stack.peek()] < temps[i]) {                // today is warmer than everything waiting on top
                int idx = stack.pop();
                result[idx] = i - idx;                                                    // the WAIT is simply the gap in days (index difference)
            }
            stack.push(i);
        }
        return result;                                                                   // anything left on the stack never got warmer (stays 0)
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] temps = {73, 74, 75, 71, 69, 72, 76, 73};
        System.out.println(Arrays.toString(solution.dailyTemperatures(temps)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> dailyTemperatures(vector<int>& temps) {
    vector<int> result(temps.size(), 0);
    vector<int> stack;                                                                 // a monotonic DECREASING stack of day-indices still awaiting warmth
    for (int i = 0; i < (int)temps.size(); i++) {
        while (!stack.empty() && temps[stack.back()] < temps[i]) {                         // today is warmer than everything waiting on top
            int idx = stack.back();
            stack.pop_back();
            result[idx] = i - idx;                                                            // the WAIT is simply the gap in days (index difference)
        }
        stack.push_back(i);
    }
    return result;                                                                            // anything left on the stack never got warmer (stays 0)
}

int main() {
    vector<int> temps = {73, 74, 75, 71, 69, 72, 76, 73};
    vector<int> result = dailyTemperatures(temps);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), each index is pushed and popped at most once.  
> **Space:** O(n), for the stack in the worst case.

### Why This Works

Each index pushed onto the stack represents "a day still waiting to find a strictly warmer day further ahead." The moment such a day arrives, it is guaranteed to be the FIRST (nearest) warmer day for every cooler day currently sitting on top of the stack, since anything even warmer appearing earlier would have already resolved them. The resolved wait is simply the index difference, since that directly counts the number of days that passed.

| Case | What happens |
|---|---|
| Today is warmer than the temperature at the stack's top index | Pop and resolve (result = today's index - that index), possibly repeating for multiple cooler days below it |
| Today is not warmer than the top | Simply pushed, joining the "waiting" indices |
| Indices remain on the stack after the full scan | Those days never found a warmer day, keeping their default answer of 0 |

### Code walkthrough

- Storing INDICES (not temperatures) on the stack allows directly computing the day-gap (index difference) once a match is resolved.
- The while loop's strict < comparison correctly matches the "strictly warmer" requirement (equal temperatures do NOT count as warmer).
- The result array's default value of 0 directly matches the problem's specified default for "no future warmer day."

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (forward scan per day) | O(n^2) | O(1) extra | Repeats scanning work across every day |
| Optimized (monotonic decreasing stack) | O(n) | O(n) | Resolves every day's wait simultaneously in one pass |

---

## 11. Key Takeaways

"Days until the next warmer value" is the "next greater element" pattern in disguise; storing INDICES (rather than values) on the monotonic stack directly enables computing the requested day-gap once each match is resolved.

### Common mistakes

- Storing temperatures instead of indices on the stack, losing the ability to directly compute the day-gap once a match is found.
- Using a non-strict comparison (<=) instead of strict (<), which would incorrectly treat an EQUAL temperature as "warmer."
- Rescanning forward for each day individually, missing the opportunity to resolve all days in a single combined pass.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Strictly increasing temperatures | Every day (except the last) resolves immediately to a wait of 1 |
| Strictly decreasing temperatures | Every day's answer stays 0, since nothing warmer ever appears later |
| All temperatures equal | Every day's answer stays 0, since the strict inequality never triggers |

### Interview tips

- Explicitly connecting this problem to Next Greater Element I ("the SAME pattern, just returning a day-gap instead of a value") demonstrates strong pattern transfer and quickly clarifies the approach.

> **If The Interviewer Says This, Think This**
> 
> "Number of days/positions until the next LARGER value" points directly to a monotonic decreasing stack, storing INDICES so the gap is directly computable.

### Interview Follow-up Questions

- How would you find the number of days until the next COOLER temperature instead? Use a monotonic INCREASING stack instead, popping while the top is warmer than today.
- What is the amortized cost per element, and why? O(1) amortized, since each index is pushed exactly once and popped at most once across the entire algorithm.
- How does this problem connect to Next Greater Element I and Next Greater Node In Linked List elsewhere in this category? All three share the exact same monotonic decreasing stack core technique, differing only in what information is ultimately extracted once a match is resolved (a value, a day-gap, or a linked-list value).

### Pattern Connections

- A direct application of the monotonic decreasing stack "next greater element" pattern from Next Greater Element I and Next Greater Node In Linked List elsewhere in this category, here extracting an index-gap rather than a value.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(1) extra space.  
> Optimized (monotonic decreasing stack): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Monotonic decreasing stack for "next greater element" (indices, not values)
- **Core Idea:** Track day-INDICES still waiting for warmth on the stack; a warmer day resolves every waiting cooler day's answer as the simple index difference
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Storing indices (not values) is what lets the resolved answer be computed directly as a day-gap once each match is found
- **Interview Difficulty:** Medium
- **One-line memory trick:** Monotonic decreasing stack of indices; a warmer day resolves result[idx] = today - idx for everything cooler waiting on top

---

# Practice in the code editor

## Problem

Given an array of integers temperatures that represents the daily temperatures, return an array answer such that answer[i] is the number of days you have to wait after the ith day to get a warmer temperature. If there is no future day for which this is possible, keep answer[i] == 0 instead.

A warmer temperature means strictly higher: a later day with the same temperature does not count. If the first warmer day after day i is day j, then answer[i] = j - i. The last day always has answer 0.

Input format: the first line contains n, the number of days. The second line contains the n temperatures separated by spaces.

Output format: print the n values of answer on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  temperatures = [73,74,75,71,69,72,76,73]
Output: [1,1,4,2,1,1,0,0]
```

Day 0 (73) is followed by 74 on day 1, so 1. Day 1 (74) is followed by 75 on day 2, so 1. Day 2 (75) waits until 76 on day 6, so 4. Day 3 (71) waits until 72 on day 5, so 2. Day 4 (69) waits until day 5, so 1. Day 5 (72) waits until day 6, so 1. Days 6 (76) and 7 (73) never see a warmer day, so 0.
**Example 2**

```
Input:  temperatures = [30,40,50,60]
Output: [1,1,1,0]
```

The temperature rises every day, so each day waits exactly one day, except the last day which has no future day.

## Constraints

- `1 <= temperatures.length <= 10^5`
- `30 <= temperatures[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

This is the 'next greater element' pattern: use a monotonic decreasing stack of day-indices (not temperatures).

</details>

<details><summary>Hint 2</summary>

Whenever today's temperature is warmer than the temperature at the stack's top index, pop and set that day's answer to today's index minus that index.

</details>

<details><summary>Hint 3</summary>

Repeat while the stack's top keeps qualifying; days left on the stack at the end keep their default answer of 0.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> temps(n);
    for (int i = 0; i < n; i++) cin >> temps[i];

    // Write your solution here.
    // For each day, find the number of days until a strictly warmer
    // temperature (0 if none exists). A monotonic decreasing stack of
    // indices resolves all of them in one pass. Print the results
    // space-separated.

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
        int[] temps = new int[n];
        for (int i = 0; i < n; i++) temps[i] = sc.nextInt();

        // Write your solution here.
        // For each day, find the number of days until a strictly warmer
        // temperature (0 if none exists). A monotonic decreasing stack of
        // indices resolves all of them in one pass. Print the results
        // space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    temps = list(map(int, input().split()))

    # Write your solution here.
    # For each day, find the number of days until a strictly warmer
    # temperature (0 if none exists). A monotonic decreasing stack of
    # indices resolves all of them in one pass. Print the results
    # space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const temps = data[1].split(' ').map(Number);

// Write your solution here.
// For each day, find the number of days until a strictly warmer
// temperature (0 if none exists). A monotonic decreasing stack of
// indices resolves all of them in one pass. Print the results
// space-separated.

```

## Sample test cases

**Test 1**

Input:

```
8
73 74 75 71 69 72 76 73
```

Expected output:

```
1 1 4 2 1 1 0 0
```
**Test 2**

Input:

```
4
30 40 50 60
```

Expected output:

```
1 1 1 0
```

