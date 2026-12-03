# Vasya and Socks

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: simulation, implementation, math · Category: CF implementation And Simulation

> A direct day-by-day simulation, and why small constraints make it the right choice here.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-469a-vasya-and-socks  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-469a-vasya-and-socks

## 1. Problem Statement

Vasya has n pairs of socks. Every morning, he wears one pair and it is used up for that day. On some special days, day m, day 2m, day 3m, and so on, his mother buys him one extra pair that evening, which he can wear on a later day. We need to find the last day on which Vasya still has a pair of socks to wear.

![Vasya uses one sock a day, and gains a new one every m-th day, until he runs out.](../images/cf-469a-vasya-and-socks/1786229137525-831718814.png)

*Vasya uses one sock a day, and gains a new one every m-th day, until he runs out.*

| Field | Detail |
|---|---|
| Problem Summary | Given a starting count of socks n and a purchase interval m, find how many days Vasya can keep wearing a sock before he has none left. |
| Input | Two integers, n and m, on one line. |
| Output | One integer, the number of days Vasya successfully wears a sock. |
| Constraints | n is between 1 and 100. m is between 2 and 100. |
| Requirements | A new sock only arrives on a day that is an exact multiple of m, and only after that day's sock has already been worn. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct day by day simulation of a small, bounded process. |
| Difficulty | Beginner |
| Tags | Simulation, Implementation, Math |
| Interview Focus | Recognizing that only a count is needed, not the identity of each sock, and keeping the simulation's state as small as possible. |

---

## 3. Understand the Problem

Each day follows the same two steps. First, Vasya wears a sock, so his sock count goes down by one. Second, if that day happens to be a multiple of m, his mother adds one sock that evening, so his count goes up by one. We keep doing this, day after day, until the day arrives where he has zero socks and cannot wear one. The answer is the last day he successfully wore a sock, which is the same as counting how many successful days happened before that point.

> **A Simple Way to Picture This**
> 
> Picture a small basket that starts with n socks. Every day you take one sock out of the basket. On certain marked days, right after taking one out, someone drops one more sock back into the basket. You keep going until the day the basket is already empty and there is nothing left to take out.

---

## 4. Understand with Examples

### Example: n = 2, m = 2

Day 1, Vasya wears a sock, 1 left. Day 1 is not a multiple of 2, so no new sock. Day 2, he wears a sock, 0 left. Day 2 is a multiple of 2, so he gets a new sock, back to 1. Day 3, he wears that sock, 0 left. Day 3 is not a multiple of 2. Day 4, he has no sock to wear, so he stops. He successfully wore socks on days 1, 2, and 3, so the answer is 3.

![For n = 2 and m = 2, Vasya successfully wears socks on days 1, 2, and 3, then runs out on day 4.](../images/cf-469a-vasya-and-socks/1786229139493-730309356.png)

*For n = 2 and m = 2, Vasya successfully wears socks on days 1, 2, and 3, then runs out on day 4.*

### Example: n = 9, m = 3

Following the same day by day process, Vasya keeps wearing socks and receiving a new one every third day, successfully making it through 13 days before finally running out.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The sock count only ever changes by exactly 1 in either direction on any given day, down for wearing, up on a resupply day.  
>   
> Observation 2: Whether Vasya can wear a sock on a given day only depends on the sock count going into that day, nothing else about the future matters yet.  
>   
> Observation 3: We never actually need to know which specific sock is worn on which day, only how many socks remain.  
>   
> Observation 4: Because n and m are both small, at most 100, the whole process can only last a limited number of days before the socks run out for good.

![Each day updates the sock count by wearing one and possibly gaining one back, until the count reaches zero.](../images/cf-469a-vasya-and-socks/1786229141327-129843298.png)

*Each day updates the sock count by wearing one and possibly gaining one back, until the count reaches zero.*

This means we can solve the problem exactly as it is described, one day at a time, and the brute force version below is a good place to start before trimming away unnecessary detail.

---

## 6. Brute Force Solution

A very literal way to simulate this is to keep track of the actual individual socks, not just how many there are, using a real list. Each day removes one sock from the list, and a resupply day adds a brand new one to it.

### Step by step algorithm

- Start with a list holding n socks.
- Each day, remove one sock from the list, and move the day count forward by 1.
- Check if the new day number is a multiple of m. If it is, add one new sock to the list.
- Repeat until the list is empty.
- Print the day count, which is the number of days Vasya successfully wore a sock.

![The brute force method tracks every individual sock in a real list, not just a count.](../images/cf-469a-vasya-and-socks/1786229143197-856738181.png)

*The brute force method tracks every individual sock in a real list, not just a count.*

**python**

```python
def main():
    n, m = map(int, input().split())
    # keep an actual list of individual socks, not just a count
    socks = list(range(n))
    day = 0
    next_sock_id = n
    while socks:
        socks.pop()
        day += 1
        if day % m == 0:
            socks.append(next_sock_id)
            next_sock_id += 1
    print(day)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int m = sc.nextInt();
        // keep an actual list of individual socks, not just a count
        List<Integer> socks = new ArrayList<>();
        for (int i = 0; i < n; i++) socks.add(i);
        int day = 0;
        int nextSockId = n;
        while (!socks.isEmpty()) {
            socks.remove(socks.size() - 1);
            day++;
            if (day % m == 0) {
                socks.add(nextSockId++);
            }
        }
        System.out.println(day);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    // keep an actual list of individual socks, not just a count
    vector<int> socks(n);
    for (int i = 0; i < n; i++) socks[i] = i;
    int day = 0;
    int nextSockId = n;
    while (!socks.empty()) {
        socks.pop_back();
        day++;
        if (day % m == 0) {
            socks.push_back(nextSockId++);
        }
    }
    cout << day << "\n";
    return 0;
}
```

### Why the code is written this way

- Each sock is given an id purely so the list has something concrete to store, even though the ids themselves are never actually used for anything.
- The sock is removed before checking the resupply condition, since the new sock arrives that evening, after the day's sock has already been used.
- The loop keeps running until the list has no socks left, which is exactly when Vasya would be unable to wear one.

---

## 7. Analyze the Brute Force

This method is correct, since it tracks every sock individually and follows the problem's description exactly, one day at a time.

> **Time and Space Complexity**
> 
> Time: O(days), where the number of days stays small given the constraints.  
> Space: O(n), since the list holds up to around n individual sock entries at once.

The extra space here is unnecessary, since nothing in the problem ever asks which specific sock was worn on which day, only how many are left. Carrying around a full list of sock identities is more memory than the problem actually needs.

---

## 8. Optimize the Solution

Since individual sock identities never matter, we can replace the whole list with a single number, the count of socks Vasya currently has. Wearing a sock becomes subtracting 1, and a resupply becomes adding 1, with no list required at all.

- Start with a sock count equal to n, and a day count at 0.
- Each day, subtract 1 from the sock count, and add 1 to the day count.
- If the new day count is a multiple of m, add 1 back to the sock count.
- Repeat until the sock count reaches 0.

---

## 9. Optimized Solution

### Dry run for n = 2, m = 2

socks starts at 2. Day 1, socks becomes 1. Day 2, socks becomes 0, then day 2 is a multiple of 2, so socks becomes 1 again. Day 3, socks becomes 0. Day 4, socks is already 0, so the loop stops. The day count is 3, matching what we found using the full sock list.

### Why This Works

A list of individual socks and a single count behave identically for this problem, since removing an item from the list and subtracting 1 from a count always keep the same size in sync. Because nothing about a sock's identity is ever used, the count alone carries all the information the simulation needs.

![Tracking just a count instead of a list gives the same answer using far less memory.](../images/cf-469a-vasya-and-socks/1786229144730-45245278.png)

*Tracking just a count instead of a list gives the same answer using far less memory.*

### Code walkthrough

**python**

```python
def main():
    n, m = map(int, input().split())
    socks = n
    day = 0
    while socks > 0:
        socks -= 1
        day += 1
        if day % m == 0:
            socks += 1
    print(day)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int m = sc.nextInt();
        int socks = n;
        int day = 0;
        while (socks > 0) {
            socks--;
            day++;
            if (day % m == 0) {
                socks++;
            }
        }
        System.out.println(day);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    int socks = n;
    int day = 0;
    while (socks > 0) {
        socks--;
        day++;
        if (day % m == 0) {
            socks++;
        }
    }
    cout << day << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

With n and m both at most 100, this counter based simulation already runs in well under a thousand steps, so there is no meaningful speed to gain from optimizing further for this problem's actual constraints.

![With n and m both at most 100, the whole process finishes in at most a few hundred simulated days.](../images/cf-469a-vasya-and-socks/1786229146413-989896484.png)

*With n and m both at most 100, the whole process finishes in at most a few hundred simulated days.*

> **Why Simulation Is The Right Choice Here**
> 
> For much larger values of n and m than this problem allows, a closed form calculation based on how often resupplies happen could replace the loop entirely. But that formula is more intricate and easier to get subtly wrong, while the counter based simulation here is already fast enough and much easier to reason about correctly.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (track a real list of socks) | O(days) | O(n) | Correct, but stores unnecessary detail that the problem never asks for. |
| Optimized (track just a count) | O(days) | O(1) | The expected answer, same speed, far less memory. |

---

## 12. Key Takeaways

The core idea is following the problem's process literally, one day at a time, while noticing that only a count is needed, not a full record of every individual sock.

### Common Mistakes

- Adding the new sock before wearing that day's sock, instead of after, which changes the count at the wrong moment.
- Checking the resupply condition against the wrong day number, for example checking before incrementing the day counter.
- Storing unnecessary detail, like a full list of sock identities, when only their count ever matters.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1, m at its largest, 100 | Vasya wears his one sock on day 1 and never reaches a resupply day, answer is 1. |
| m = 2, the smallest allowed | Resupply happens as often as possible, extending the answer the most relative to n. |
| n at its largest, m at its largest | The simulation still finishes quickly, since the day count stays modest even at maximum constraints. |

### Interview Tips

This problem is a good check for whether you simulate a described process faithfully, and then notice that tracking individual item identities was never necessary, only a running count. Trimming state down to only what is actually used is a habit interviewers like to see.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do you really need a list there, think about whether a single counter carries the same information.  
> If they say what if n and m were much larger, think about a closed form calculation based on how many resupply days occur.  
> If they say what if socks were bought in pairs of more than one, think about updating the resupply step to add more than one sock at a time.

### Interview Follow up Questions

- How would you solve this efficiently if n and m could be as large as 10 to the power of 9?
- Can you compute the answer using a formula instead of a loop, given the current small constraints?
- What if socks could also be lost occasionally, not just worn?

### Pattern Connections

- Any resource depletion and replenishment simulation, where an amount decreases regularly and increases on a periodic schedule.
- Problems where a full data structure is used at first, then replaced by a single counter once you notice individual identities never mattered.
- Problems where small, explicitly bounded constraints are a strong hint that direct simulation is the intended and correct approach.

> **Complexity Summary**
> 
> The optimized method runs in O(days) time and O(1) space, where the number of days stays small given n and m are each at most 100.

---

## 13. Final Summary

- Pattern: day by day simulation of a small, bounded process, trimmed down to only the state that actually matters.
- Core Idea: wear one sock each day, and add one back on every day that is a multiple of m, stopping the moment no sock remains, tracking only a count.
- Time: O(days) for both the brute force and optimized methods, staying small given n and m are each at most 100.
- Space: O(n) for the brute force list, O(1) for the optimized counter.
- Most Important Observation: individual sock identities never matter, only how many socks remain at any moment.
- Interview Difficulty: easy, a clean example of simulating a process exactly as described, then trimming unnecessary state.
- One line memory trick: wear first, then check for a new sock, and stop the day the count hits zero.

---

# Practice in the code editor

## Problem

Vasya has n pairs of socks. Every morning he puts on a pair of socks before going to school. When he comes home in the evening, he takes off the used socks and throws them away.

Every m-th day (on the days numbered m, 2m, 3m, ...) his mom buys him one new pair of socks. She does it late in the evening, so Vasya cannot put on the new pair before the next day.

How many consecutive days pass until Vasya runs out of socks? In other words, find the number of days on which Vasya has a pair of socks to wear, counting from day 1, before the first morning when no pair is left.

This is Codeforces problem 460A. A direct simulation day by day is fast enough: each day uses one pair, and on every day whose number is divisible by m one pair is added in the evening.

Input format: a single line with two integers n and m.

Output format: print one integer, the number of days Vasya can wear socks.

## Examples

**Example 1**

```
Input:  n = 2, m = 2
Output: 3
```

On days 1 and 2 Vasya uses his two pairs. In the evening of day 2 his mom buys one pair, which he wears on day 3. On day 4 there are no socks, so the answer is 3.
**Example 2**

```
Input:  n = 9, m = 3
Output: 13
```

The 9 pairs last for days 1 to 9, and on the evenings of days 3, 6 and 9 three more pairs arrive, which last for days 10 to 12. On the evening of day 12 another pair arrives, used on day 13. No pair is bought on day 13, so the answer is 13.
**Example 3**

```
Input:  n = 100, m = 100
Output: 101
```

The 100 pairs last until day 100. In the evening of day 100 one more pair is bought and worn on day 101.

## Constraints

- `1 <= n <= 100`
- `2 <= m <= 100`

## Hints

<details><summary>Hint 1</summary>

Simulate the process one day at a time: wear a sock, then check if a new one arrives.

</details>

<details><summary>Hint 2</summary>

A new sock only arrives on a day that is an exact multiple of m, and only after that day's sock has been worn.

</details>

<details><summary>Hint 3</summary>

Stop as soon as there are no socks left to wear at the start of a day, and print how many days succeeded before that.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;

    // Write your solution here.
    // Simulate wearing one sock per day, gaining one more every m-th day.
    // Print the number of days Vasya successfully wears a sock.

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

        // Write your solution here.
        // Simulate wearing one sock per day, gaining one more every m-th day.
        // Print the number of days Vasya successfully wears a sock.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())

    # Write your solution here.
    # Simulate wearing one sock per day, gaining one more every m-th day.
    # Print the number of days Vasya successfully wears a sock.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [n, m] = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/).map(Number);

// Write your solution here.
// Simulate wearing one sock per day, gaining one more every m-th day.
// Print the number of days Vasya successfully wears a sock.

```

## Sample test cases

**Test 1**

Input:

```
2 2
```

Expected output:

```
3
```
**Test 2**

Input:

```
9 3
```

Expected output:

```
13
```

