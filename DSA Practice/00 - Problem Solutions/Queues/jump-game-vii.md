# Jump Game VII

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: Queue, Dynamic Programming, Sliding Window · Category: Queues

> Determine reachability in a binary string with a bounded jump range, using DP accelerated by an incrementally maintained sliding window count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/jump-game-vii  
Code editor: https://algorithmxlr8.io/solve-dsa/jump-game-vii

## 1. Problem Statement

Given a binary string s of length n, and integers minJump and maxJump, you start at index 0. From index i, you may move to index j if i + minJump <= j <= min(i + maxJump, n - 1) and s[j] == '0'. Return true if it is possible to reach index n - 1.

![](../images/jump-game-vii/1785059022875-744098817.png)

*A sliding window tracks how many reachable positions fall within the valid jump range for each index.*

| Field | Details |
|---|---|
| Input | s (binary string), minJump, maxJump |
| Start | Index 0 (guaranteed s[0] == '0') |
| Move rule | From i, land on any j with i+minJump <= j <= min(i+maxJump, n-1) where s[j] == '0' |
| Goal | Determine if index n - 1 is reachable |

---

## 2. Pattern Detection

Reachability with a bounded jump range is a DP problem where dp[i] depends on whether ANY position in a sliding window [i - maxJump, i - minJump] is itself reachable. Whenever a DP transition needs "does any true value exist in a sliding window," a running window count (incrementing as positions enter, decrementing as they leave) answers it in O(1) per step, avoiding a full rescan.

> 💡 **Connection**
> 
> Similar in spirit to Maximum Number of Robots Within Budget: both maintain a running aggregate over a sliding window instead of recomputing it from scratch at each step.

---

## 3. Understand the Problem

Picture a frog on a row of lily pads, some marked unsafe ('1') and some safe ('0'). The frog can only land on safe pads, and each hop must travel between minJump and maxJump pads forward. The question is whether the frog can reach the final pad.

![](../images/jump-game-vii/1785059024744-774580463.png)

*A moving window tracks which recently-reachable pads are still within jumping range.*

- dp[i] is true only if s[i] == '0' AND some dp[j] is true for j in the window [i - maxJump, i - minJump].
- As i increases by one, the window also shifts by one: a new index enters at i - minJump, and an old index leaves at i - maxJump - 1.
- Tracking a running count of true dp values currently in the window avoids rescanning the whole window at every step.

---

## 4. Understand with Examples

s = "011010", minJump = 2, maxJump = 3.

| i | s[i] | Window [i-maxJump, i-minJump] | Entered / left | windowCount | dp[i] |
|---|---|---|---|---|---|
| 1 | 1 | [-2, -1] | none | 0 | false |
| 2 | 1 | [-1, 0] | entered dp[0] | 1 | false (s[2]=1) |
| 3 | 0 | [0, 1] | none | 1 | true |
| 4 | 1 | [1, 2] | left dp[0] | 0 | false (s[4]=1) |
| 5 | 0 | [2, 3] | entered dp[3] | 1 | true |

> **Answer**
> 
> dp[5] is true, so index 5 (the last index) is reachable via 0 -> 3 -> 5, matching the expected output of true.

---

## 5. How Should We Think?

The direct DP checks, for each index i, every position in its window [i-maxJump, i-minJump] to see if any is reachable, stopping early on the first true. This is correct but can rescan overlapping windows across consecutive indices.

Since the window for index i and index i+1 overlap heavily (shifted by exactly one position), maintain a running windowCount: add dp[i - minJump] to the count when it enters the window (at the new right edge), and subtract dp[i - maxJump - 1] when it leaves (falls off the old left edge). dp[i] is then simply s[i] == '0' and windowCount > 0.

---

## 6. Brute Force Solution

For each index, scan its entire jump window directly to check if any position in it is reachable.

**python**

```python
def can_reach(s, min_jump, max_jump):
    n = len(s)
    dp = [False] * n
    dp[0] = True

    for i in range(1, n):
        if s[i] != '0':
            continue
        for j in range(max(0, i - max_jump), i - min_jump + 1):
            if dp[j]:
                dp[i] = True
                break

    return dp[n - 1]


if __name__ == "__main__":
    print(can_reach("011010", 2, 3))
    print(can_reach("01101110", 2, 3))
```

**java**

```java
import java.util.*;

public class Main {
    static boolean canReach(String s, int minJump, int maxJump) {
        int n = s.length();
        boolean[] dp = new boolean[n];
        dp[0] = true;

        for (int i = 1; i < n; i++) {
            if (s.charAt(i) != '0') continue;
            for (int j = Math.max(0, i - maxJump); j <= i - minJump; j++) {
                if (dp[j]) {
                    dp[i] = true;
                    break;
                }
            }
        }
        return dp[n - 1];
    }

    public static void main(String[] args) {
        System.out.println(canReach("011010", 2, 3));
        System.out.println(canReach("01101110", 2, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool canReach(string s, int minJump, int maxJump) {
    int n = s.size();
    vector<bool> dp(n, false);
    dp[0] = true;

    for (int i = 1; i < n; i++) {
        if (s[i] != '0') continue;
        for (int j = max(0, i - maxJump); j <= i - minJump; j++) {
            if (dp[j]) {
                dp[i] = true;
                break;
            }
        }
    }
    return dp[n - 1];
}

int main() {
    cout << boolalpha << canReach("011010", 2, 3) << endl;
    cout << boolalpha << canReach("01101110", 2, 3) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n * (maxJump - minJump)) | Each index scans up to maxJump - minJump + 1 window positions |
| Space | O(n) | The dp array |

> **Bottleneck**
> 
> When maxJump - minJump is large, rescanning heavily overlapping windows at every index wastes work that a running count avoids entirely.

---

## 8. Optimize the Solution

Maintain windowCount as a running total of true dp values within the current window. At each step, add the newly entered position's dp value and subtract the one that just left, then set dp[i] based on whether s[i] is '0' and windowCount is positive. This makes each step O(1), for O(n) total.

- A quick check first: if s[n-1] is not '0', the answer is immediately false.
- At each i, add dp[i - minJump] if it exists and is true (entering the window).
- Subtract dp[i - maxJump - 1] if it exists and is true (leaving the window), then set dp[i] from windowCount.

---

## 9. Optimized Solution

**python**

```python
def can_reach(s, min_jump, max_jump):
    n = len(s)
    if s[-1] != '0':
        return False

    dp = [False] * n
    dp[0] = True
    window_count = 0

    for i in range(1, n):
        if i - min_jump >= 0 and dp[i - min_jump]:
            window_count += 1
        if i - max_jump - 1 >= 0 and dp[i - max_jump - 1]:
            window_count -= 1
        if s[i] == '0' and window_count > 0:
            dp[i] = True

    return dp[n - 1]


if __name__ == "__main__":
    print(can_reach("011010", 2, 3))
    print(can_reach("01101110", 2, 3))
```

**java**

```java
import java.util.*;

public class Main {
    static boolean canReach(String s, int minJump, int maxJump) {
        int n = s.length();
        if (s.charAt(n - 1) != '0') return false;

        boolean[] dp = new boolean[n];
        dp[0] = true;
        int windowCount = 0;

        for (int i = 1; i < n; i++) {
            if (i - minJump >= 0 && dp[i - minJump]) windowCount++;
            if (i - maxJump - 1 >= 0 && dp[i - maxJump - 1]) windowCount--;
            if (s.charAt(i) == '0' && windowCount > 0) dp[i] = true;
        }
        return dp[n - 1];
    }

    public static void main(String[] args) {
        System.out.println(canReach("011010", 2, 3));
        System.out.println(canReach("01101110", 2, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool canReach(string s, int minJump, int maxJump) {
    int n = s.size();
    if (s[n - 1] != '0') return false;

    vector<bool> dp(n, false);
    dp[0] = true;
    int windowCount = 0;

    for (int i = 1; i < n; i++) {
        if (i - minJump >= 0 && dp[i - minJump]) windowCount++;
        if (i - maxJump - 1 >= 0 && dp[i - maxJump - 1]) windowCount--;
        if (s[i] == '0' && windowCount > 0) dp[i] = true;
    }
    return dp[n - 1];
}

int main() {
    cout << boolalpha << canReach("011010", 2, 3) << endl;
    cout << boolalpha << canReach("01101110", 2, 3) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, rescan window each index | O(n * (maxJump - minJump)) | O(n) |
| Optimized, running window count | O(n) | O(n) |

---

## 11. Key Takeaways

- A DP transition needing "does any true value exist in a sliding window" is answered in O(1) per step with a running add/remove count.
- The window for consecutive indices shifts by exactly one position, which is exactly what makes incremental maintenance possible instead of a full rescan.
- This add-on-entry, subtract-on-exit pattern reapplies to any sliding-window aggregate, whether a count, sum, or max (via a monotonic deque).

---

## 12. Final Summary

Jump Game VII is solved with dp[i] = true when s[i] is '0' and some reachable position exists in the sliding window [i-maxJump, i-minJump]. Maintaining that window's reachable count incrementally, adding entries and removing exits as the window shifts by one each step, turns an O(n * jumpRange) brute force into an O(n) sweep.

---

# Practice in the code editor

## Problem

You are given a 0-indexed binary string s and two integers minJump and maxJump. In the beginning, you are standing at index 0, which is equal to '0'. You can move from index i to index j if the following conditions are fulfilled:
- i + minJump <= j <= min(i + maxJump, s.length - 1), and
- s[j] == '0'.

Return true if you can reach index s.length - 1 in s, or false otherwise.

Notes:
- You can only land on characters equal to '0', so if the last character is '1' the answer is false.
- Every move goes forward by at least minJump and at most maxJump positions.

Input format: the first line contains the binary string s. The second line contains two integers minJump and maxJump.

Output format: print true if index s.length - 1 is reachable, otherwise print false.

## Examples

**Example 1**

```
Input:  s = "011010", minJump = 2, maxJump = 3
Output: true
```

In the first step, move from index 0 to index 3.
In the second step, move from index 3 to index 5.
**Example 2**

```
Input:  s = "01101110", minJump = 2, maxJump = 3
Output: false
```

From index 0 you can only land on index 2 or 3, and both are '1'. No move is possible, so the last index cannot be reached.

## Constraints

- `2 <= s.length <= 10^5`
- `s[i] is either '0' or '1'`
- `s[0] == '0'`
- `1 <= minJump <= maxJump < s.length`

## Hints

<details><summary>Hint 1</summary>

Define dp[i] as true if index i is reachable from index 0.

</details>

<details><summary>Hint 2</summary>

dp[i] requires s[i] == '0' and at least one true dp value in the window [i - maxJump, i - minJump].

</details>

<details><summary>Hint 3</summary>

Maintain that window's true-count incrementally as i increases: add the value entering at i - minJump, subtract the value leaving at i - maxJump - 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    int minJump, maxJump;
    cin >> s >> minJump >> maxJump;

    // Write your solution here.
    // dp[i] = true if s[i] == '0' and some dp[j] is true for j in
    // [i-maxJump, i-minJump]. Maintain a running windowCount: add
    // dp[i-minJump] as it enters, subtract dp[i-maxJump-1] as it
    // leaves. Print "true" or "false" for whether index n-1 is reachable.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();
        int minJump = sc.nextInt();
        int maxJump = sc.nextInt();

        // Write your solution here.
        // dp[i] = true if s[i] == '0' and some dp[j] is true for j in
        // [i-maxJump, i-minJump]. Maintain a running windowCount: add
        // dp[i-minJump] as it enters, subtract dp[i-maxJump-1] as it
        // leaves. Print "true" or "false" for whether index n-1 is reachable.
    }
}

```

**python**

```python
def main():
    s = input().strip()
    min_jump, max_jump = map(int, input().split())

    # Write your solution here.
    # dp[i] = True if s[i] == '0' and some dp[j] is True for j in
    # [i-max_jump, i-min_jump]. Maintain a running window_count: add
    # dp[i-min_jump] as it enters, subtract dp[i-max_jump-1] as it
    # leaves. Print "true" or "false" for whether index n-1 is reachable.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const [minJump, maxJump] = data[1].split(' ').map(Number);

// Write your solution here.
// dp[i] = true if s[i] == '0' and some dp[j] is true for j in
// [i-maxJump, i-minJump]. Maintain a running windowCount: add
// dp[i-minJump] as it enters, subtract dp[i-maxJump-1] as it
// leaves. Print "true" or "false" for whether index n-1 is reachable.

```

## Sample test cases

**Test 1**

Input:

```
011010
2 3
```

Expected output:

```
true
```
**Test 2**

Input:

```
01101110
2 3
```

Expected output:

```
false
```

