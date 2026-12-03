# Koko Eating Bananas

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: binary-search, array · Category: Binary Search

> Brute force to optimized: sequential speed testing versus binary search on the eating speed, using total hours needed as a monotonic feasibility check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/koko-eating-bananas  
Code editor: https://algorithmxlr8.io/solve-dsa/koko-eating-bananas

## 1. Problem Statement

**Problem Summary:** Koko has piles of bananas, piles[i] being the number of bananas in the i-th pile. She eats at a constant speed of k bananas per hour: from a pile, she eats k bananas that hour, or if the pile has fewer than k, she finishes it and stops for that hour. Given h total hours available, return the MINIMUM integer speed k such that she can eat all bananas within h hours.

![](../images/koko-eating-bananas/1785419578538-117425356.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | piles (array of pile sizes), h (total hours available) |
| Output | The minimum eating speed k allowing all piles to finish within h hours |
| Goal | Find the minimum feasible speed efficiently, exploiting the monotonic relationship between speed and hours needed |
| Constraints | 1 <= piles.length <= 10^4, piles.length <= h <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimum rate/speed to finish within a time limit" | Binary search on the answer: faster speed always needs fewer or equal hours (monotonic) |
| A feasibility check function (hours needed at a given speed) that is easy to compute directly | Binary search the speed, using that feasibility check at each candidate |

---

## 3. Understand the Problem

As the eating speed k increases, the total hours needed to finish all piles can only decrease or stay the same, never increase. This monotonic relationship between speed and total time is exactly the structure that makes "binary search on the answer" applicable, searching directly over candidate speeds.

> **Analogy: Finding the Slowest Acceptable Reading Pace**
> 
> Picture needing to finish several books within a deadline, where reading faster (more pages per hour) always finishes each book in fewer or equal hours. You want the SLOWEST acceptable pace that still meets the deadline, since reading unnecessarily fast is undesirable. Binary searching over candidate paces, checking if each meets the deadline, finds this efficiently.

![](../images/koko-eating-bananas/1785419580601-126823109.png)

*A faster eating speed always needs fewer or equal total hours, a monotonic relationship enabling binary search*

---

## 4. Understand with Examples

### Example: piles = [3, 6, 7, 11], h = 8

Result: 4. At speed 4: ceil(3/4)+ceil(6/4)+ceil(7/4)+ceil(11/4) = 1+2+2+3 = 8 hours, exactly fitting within h=8.

---

## 5. How Should We Think?

Before testing speeds sequentially from 1 upward, notice that the total hours needed is a monotonically NON-INCREASING function of speed, which is exactly the signal for binary searching directly on the candidate speed, checking feasibility (hours needed <= h) at each step.

> 💡 **Building the Intuition**
> 
> Observation 1: At a given speed k, the hours needed for a single pile of size p is ceil(p / k), since any remainder still requires one more hour to finish that pile.  
>   
> Observation 2: Summing ceil(p/k) across all piles gives the TOTAL hours needed at speed k, a function that is easy to compute directly in O(number of piles).  
>   
> Observation 3: As k increases, ceil(p/k) for each pile can only decrease or stay the same, so the total hours needed is monotonically non-increasing in k.  
>   
> Observation 4: This monotonicity means binary search can directly find the smallest k for which the total hours needed is <= h, narrowing the search range based on whether the current candidate speed is fast enough.

This leads to binary searching over candidate speeds k in [1, max(piles)], computing the total hours needed at each candidate (an O(number of piles) computation), and narrowing toward the smallest feasible speed.

---

## 6. Brute Force Solution

Try speeds 1, 2, 3, ... in increasing order, computing the total hours needed at each, stopping at the first speed where the total is within h hours.

### Step by step algorithm

- Starting from speed 1, compute the total hours needed (sum of ceil(pile/speed) over all piles).
- If this total is at most h, return this speed.
- Otherwise, increment the speed and repeat.

**python**

```python
import math

def min_eating_speed_brute(piles, h):
    speed = 1
    while True:
        hours = sum(math.ceil(p / speed) for p in piles)   # check every speed in order
        if hours <= h:
            return speed
        speed += 1
```

**java**

```java
public class Main {
    static int minEatingSpeedBrute(int[] piles, int h) {
        int speed = 1;
        while (true) {
            long hours = 0;
            for (int p : piles) hours += (p + speed - 1) / speed;    // check every speed in order
            if (hours <= h) return speed;
            speed++;
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minEatingSpeedBrute(vector<int>& piles, int h) {
    int speed = 1;
    while (true) {
        long long hours = 0;
        for (int p : piles) hours += (p + speed - 1) / speed;         // check every speed in order
        if (hours <= h) return speed;
        speed++;
    }
}
```

### Why the code is written this way

- Trying every speed in order directly finds the smallest feasible one, guaranteed correct.
- This could require up to max(piles) iterations, potentially very slow given piles can be as large as 10^9.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(max(piles) times number of piles), checking every speed sequentially.  
> **Space:** O(1).

**Limitation:** since the total hours needed is monotonic in speed, binary search finds the minimum feasible speed in O(number of piles times log(max(piles))) instead of a full linear scan over speeds.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why sequential speed testing is slow: with piles up to 10^9 in size, testing every speed from 1 upward could take up to a billion iterations.  
>   
> The binary search insight: since increasing speed can only decrease (or keep the same) the total hours needed, this is a classic monotonic feasibility function, exactly the structure binary search on the answer exploits.  
>   
> Defining the feasibility check: for a candidate speed k, compute sum of ceil(pile/k) over all piles; if this total is <= h, speed k is feasible (search for a possibly smaller feasible speed); otherwise it is infeasible (search for a larger speed).  
>   
> The core idea: binary search directly on the candidate speed, using the monotonic total-hours-needed function as the feasibility check.

Binary search speed k in [1, max(piles)]. At each step, compute the total hours needed at speed k; if <= h, move hi to k (searching for a possibly smaller feasible speed); otherwise move lo to k+1.

---

## 9. Optimized Solution

### Dry run for piles = [3, 6, 7, 11], h = 8

| lo | hi | k (mid) | Hours needed at speed k | Action |
|---|---|---|---|---|
| 1 | 11 | 6 | 1+1+2+2=6, 6<=8 | hi = 6 (feasible, search smaller) |
| 1 | 6 | 3 | 1+2+3+4=10, 10>8 | lo = 4 (infeasible, search larger) |
| 4 | 6 | 5 | 1+2+2+3=8, 8<=8 | hi = 5 |
| 4 | 5 | 4 | 1+2+2+3=8, 8<=8 | hi = 4 |
| 4 | 4 | - | - | lo == hi, return 4 |

![](../images/koko-eating-bananas/1785419583946-342782424.png)

*Binary search on speed, using the monotonic total-hours-needed function as the feasibility check*

**python**

```python
import math

def min_eating_speed(piles, h):
    def hours_needed(k):
        return sum(math.ceil(p / k) for p in piles)

    lo, hi = 1, max(piles)
    while lo < hi:
        mid = lo + (hi - lo) // 2
        if hours_needed(mid) <= h:
            hi = mid                     # feasible, search for a smaller speed
        else:
            lo = mid + 1                  # infeasible, need a faster speed
    return lo
```

**java**

```java
public class Main {
    static long hoursNeeded(int[] piles, long k) {
        long hours = 0;
        for (int p : piles) hours += (p + k - 1) / k;
        return hours;
    }

    static int minEatingSpeed(int[] piles, int h) {
        long lo = 1, hi = 0;
        for (int p : piles) hi = Math.max(hi, p);
        while (lo < hi) {
            long mid = lo + (hi - lo) / 2;
            if (hoursNeeded(piles, mid) <= h) hi = mid;      // feasible, search smaller
            else lo = mid + 1;                                  // infeasible, need faster
        }
        return (int) lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long hoursNeeded(vector<int>& piles, long long k) {
    long long hours = 0;
    for (int p : piles) hours += (p + k - 1) / k;
    return hours;
}

int minEatingSpeed(vector<int>& piles, int h) {
    long long lo = 1, hi = *max_element(piles.begin(), piles.end());
    while (lo < hi) {
        long long mid = lo + (hi - lo) / 2;
        if (hoursNeeded(piles, mid) <= h) hi = mid;             // feasible, search smaller
        else lo = mid + 1;                                         // infeasible, need faster
    }
    return (int) lo;
}
```

### Why This Works

Since the total hours needed is a monotonically non-increasing function of speed, the binary search invariant holds: if a candidate speed is feasible (hours needed <= h), a smaller speed might still be feasible, so the search continues in the lower half (inclusive); if infeasible, every smaller speed is also infeasible, so the search must move to a larger speed. This converges exactly on the minimum feasible speed.

> **Time and Space Complexity**
> 
> **Time:** O(number of piles times log(max(piles))).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Sequential speed testing | O(max(piles) times number of piles) | O(1) | Correct, but far too slow for piles up to 10^9. |
| Binary search on speed | O(number of piles times log(max(piles))) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Koko Eating Bananas is a canonical "binary search on the answer" problem, recognizing that a rate/speed parameter has a monotonic relationship with a feasibility outcome (total time needed).

### Common Mistakes

- Using floor division instead of ceiling when computing hours needed per pile, undercounting the hours for piles that do not divide evenly by the speed.
- Searching speed starting from 0 instead of 1, since a speed of 0 would never finish any pile.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| h exactly equals the number of piles | Forces the maximum possible speed (finish every pile in exactly 1 hour each). |
| A single very large pile with ample hours available | The minimum speed can be quite small, computed correctly by the binary search. |

### Interview Tips

Explicitly stating "faster speed always uses fewer or equal hours, a monotonic relationship enabling binary search on the speed itself" demonstrates the key insight clearly before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimum rate/speed to finish within a time limit"**, think: binary search on the rate, using a monotonic feasibility check (time needed at that rate).

### Interview Follow-up Questions

- How would you adapt this if Koko could eat from multiple piles within the same hour?
- How would you solve Capacity to Ship Packages Within D Days using this exact same technique?

### Pattern Connections

- Capacity to Ship Packages Within D Days and Divide Chocolate, near-identical applications of the same "binary search on a rate/capacity" technique.
- Any "minimum rate satisfying a time/capacity constraint" problem, solvable via binary search on the answer.

> **Complexity Summary**
> 
> Sequential speed testing costs O(max(piles) times number of piles) time; binary search on speed costs O(number of piles times log(max(piles))) time, both using O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search on the answer (speed), using a monotonic feasibility check (total hours needed).
- **Core Idea:** binary search speed k; compute total hours needed (sum of ceil(pile/k)); narrow toward the smallest k with hours needed <= h.
- **Time:** O(max(piles) times number of piles) for sequential testing, O(number of piles times log(max(piles))) for binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** speed and time-needed have a monotonic (inverse) relationship, enabling binary search directly on the speed.
- **Interview Difficulty:** a very well-known and frequently reused "binary search on the answer" template problem.
- **One line memory trick:** binary search the speed; sum ceil(pile/speed) as the feasibility check.

---

# Practice in the code editor

## Problem

Koko loves to eat bananas. There are n piles of bananas, and the ith pile has piles[i] bananas. The guards have gone and will come back in h hours.

Koko can decide her eating speed of k bananas per hour. Each hour, she chooses some pile of bananas and eats k bananas from that pile. If the pile has fewer than k bananas, she eats all of them instead and will not eat any more bananas during this hour.

So with speed k, a pile with p bananas takes ceil(p / k) hours, and the total time is the sum of ceil(piles[i] / k) over all piles.

Koko likes to eat slowly but still wants to finish eating all the bananas before the guards return. Return the minimum integer k such that she can eat all the bananas within h hours. Since h >= n, the speed k = max(piles) always works, so an answer always exists.

Input format: The first line contains two integers n and h, where n is the number of piles. The second line contains the n integers of piles separated by spaces.

Output format: Print a single integer, the minimum eating speed k.

## Examples

**Example 1**

```
Input:  piles = [3,6,7,11], h = 8
Output: 4
```

At speed 4 the piles take 1, 2, 2 and 3 hours, 8 hours in total, which fits. At speed 3 they take 1 + 2 + 3 + 4 = 10 hours, which is more than 8. So the minimum speed is 4.
**Example 2**

```
Input:  piles = [30,11,23,4,20], h = 5
Output: 30
```

There are 5 piles and only 5 hours, so every pile must be finished in a single hour. The speed must be at least the largest pile, 30.

## Constraints

- `1 <= piles.length <= 10^4`
- `piles.length <= h <= 10^9`
- `1 <= piles[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Binary search the speed k in [1, max(piles)].

</details>

<details><summary>Hint 2</summary>

At speed k, hours needed = sum of ceil(pile/k) over all piles.

</details>

<details><summary>Hint 3</summary>

If hours needed <= h, k is feasible; search for a possibly smaller speed.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long h;
    cin >> n >> h;
    vector<int> piles(n);
    for (int i = 0; i < n; i++) cin >> piles[i];

    // Write your solution here.
    // Print the minimum speed.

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
        long h = sc.nextLong();
        int[] piles = new int[n];
        for (int i = 0; i < n; i++) piles[i] = sc.nextInt();

        // Write your solution here.
        // Print the minimum speed.
    }
}

```

**python**

```python
def main():
    n, h = map(int, input().split())
    piles = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum speed.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, h] = data[0].split(' ').map(Number);
const piles = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimum speed.

```

## Sample test cases

**Test 1**

Input:

```
4 8
3 6 7 11
```

Expected output:

```
4
```

