# Switches and Lamps

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: Matrix, Counting, Simulation · Category: CF data Structures

> Decide whether one switch can be dropped while all lamps still turn on, using per lamp switch counts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-985b-switches-and-lamps  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-985b-switches-and-lamps

## 1. Problem Statement

There are n switches and m lamps. Switch i turns on some subset of the lamps, given as a binary matrix. Switches only ever turn lamps on, never off, so pressing all n switches turns on every lamp, guaranteed. We want to know if there is one switch we can leave unpressed and still have every lamp turn on using the remaining n minus 1 switches.

![Switches connected to lamps, some lamps shared by multiple switches](../images/cf-985b-switches-and-lamps/1786228950396-255136074.png)

*Switches connected to lamps, some lamps shared by multiple switches*

| Field | Detail |
|---|---|
| Problem Summary | Given an n by m binary matrix of switch to lamp connections, decide if some single switch can be dropped while still lighting every lamp. |
| Input | n and m, followed by n rows of m characters, each either 0 or 1. |
| Output | Print YES if such a switch exists, otherwise print NO. |
| Constraints | 1 <= n, m <= 2000, and pressing all switches is guaranteed to light every lamp. |
| Requirements | Only decide existence, no need to report which switch, so the check can stop as soon as one valid switch is found. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Frequency counting over columns of a matrix, then a lookup pass over rows. |
| Difficulty | Easy |
| Tags | Matrix, Counting, Simulation |
| Interview Focus | Recognizing that recomputing the whole matrix state for every candidate removal is wasteful, and that only a per-lamp count is actually needed. |

---

## 3. Understand the Problem

A lamp stays on as long as at least one of its connected switches was pressed. If a lamp is connected to only one switch in the whole set, that switch can never be skipped, since no other switch can pick up the slack for that lamp. A switch is safe to skip only if every lamp it controls is also controlled by at least one other switch.

> **A Simple Way to Picture This**
> 
> Picture a set of light switches at the back of a room, each wired to a subset of ceiling lamps. If a lamp has two wires going to two different switches, either switch alone is enough to light it. If a lamp only has one wire, that one switch is irreplaceable for that lamp.

![A lamp wired to only one switch is critical, a lamp wired to two or more is safe](../images/cf-985b-switches-and-lamps/1786228954620-667587957.png)

*A lamp wired to only one switch is critical, a lamp wired to two or more is safe*

---

## 4. Understand with Examples

### Example: switch row 10000 in a set where switch 1 also lights lamp 1

Switch 4 only lights lamp 1. Since switch 1 also lights lamp 1, lamp 1 stays lit even without switch 4. So switch 4 is a valid switch to skip, and the answer is YES.

![Switch 4 is redundant because lamp 1 has a backup switch](../images/cf-985b-switches-and-lamps/1786228957194-906246548.png)

*Switch 4 is redundant because lamp 1 has a backup switch*

### Example: switch row 10100 where lamp 3 has no other switch

Switch 1 lights lamp 1 and lamp 3. Lamp 3 is only ever lit by switch 1 in this input, no other switch reaches it. So skipping switch 1 would leave lamp 3 off, meaning switch 1 cannot be the one we drop.

![Switch 1 cannot be skipped because lamp 3 depends on it alone](../images/cf-985b-switches-and-lamps/1786228962290-860782910.png)

*Switch 1 cannot be skipped because lamp 3 depends on it alone*

---

## 5. How Should We Think?

The problem sounds like it needs testing every possible removal from scratch, but the lamp counts already tell us everything we need.

> 💡 **How Should We Think?**
> 
> Observation 1: A lamp lit by exactly one switch makes that switch mandatory, it can never be the one we drop.  
>   
> Observation 2: A lamp lit by two or more switches never blocks any of those switches from being dropped, because the others still cover it.  
>   
> Observation 3: So a switch is droppable exactly when none of the lamps it touches are lit by only that one switch.  
>   
> Observation 4: This means we only need, for every lamp, how many switches light it, not the full removal simulation.

![Count switches per lamp once, then scan each switch's row against those counts](../images/cf-985b-switches-and-lamps/1786228965819-856662233.png)

*Count switches per lamp once, then scan each switch's row against those counts*

This turns an expensive per switch simulation into two simple passes over the matrix.

---

## 6. Brute Force Solution

The direct way to check a candidate switch is to actually remove it and recompute which lamps are lit by the remaining switches, then check if all lamps are on. Doing this for every switch means rebuilding the lamp state from scratch each time.

### Step by step algorithm

- For each switch i from 1 to n, temporarily exclude it.
- OR together the rows of all other switches to get the combined lamp state.
- Check if every lamp in that combined state is on.
- If yes for any i, answer YES, otherwise after trying all switches answer NO.

![Recomputing the combined lamp state after removing each candidate switch](../images/cf-985b-switches-and-lamps/1786228974517-13543403.png)

*Recomputing the combined lamp state after removing each candidate switch*

**python**

```python
def solve_brute(n, m, grid):
    for skip in range(n):
        state = [0] * m
        for i in range(n):
            if i == skip:
                continue
            for j in range(m):
                if grid[i][j] == '1':
                    state[j] = 1
        if all(state):
            return "YES"
    return "NO"
```

**java**

```java
static String solveBrute(int n, int m, String[] grid) {
    for (int skip = 0; skip < n; skip++) {
        int[] state = new int[m];
        for (int i = 0; i < n; i++) {
            if (i == skip) continue;
            for (int j = 0; j < m; j++) {
                if (grid[i].charAt(j) == '1') state[j] = 1;
            }
        }
        boolean all = true;
        for (int v : state) if (v == 0) { all = false; break; }
        if (all) return "YES";
    }
    return "NO";
}
```

**cpp**

```cpp
string solveBrute(int n, int m, vector<string>& grid) {
    for (int skip = 0; skip < n; skip++) {
        vector<int> state(m, 0);
        for (int i = 0; i < n; i++) {
            if (i == skip) continue;
            for (int j = 0; j < m; j++) {
                if (grid[i][j] == '1') state[j] = 1;
            }
        }
        bool all = true;
        for (int v : state) if (!v) { all = false; break; }
        if (all) return "YES";
    }
    return "NO";
}
```

### Why the code is written this way

- Rebuilding the state for each candidate directly matches the problem statement, so it is easy to prove correct.
- It repeats the same OR work n times, redoing most of it from scratch every time.

---

## 7. Analyze the Brute Force

Each candidate removal costs O(n times m) to rebuild the lamp state, and there are n candidates to test.

> **Time and Space Complexity**
> 
> Time complexity is O(n^2 * m) in the worst case. Space complexity is O(m) for the temporary state array.

With n and m both up to 2000, O(n^2 * m) is around 8 times 10^9 operations, far too slow for the time limit.

---

## 8. Optimize the Solution

We never actually need to rebuild the whole lamp state per candidate. What matters for a lamp is only how many switches light it. If we count, for every lamp, how many switches turn it on, then a switch is safe to drop exactly when every lamp in its row has a count of two or more.

- Compute a column count array of size m, counting how many switches light each lamp, in one O(n times m) pass.
- For each switch's row, check whether every lamp it lights has a count of at least two.
- If any switch passes that check, answer YES.
- If no switch passes, answer NO.

---

## 9. Optimized Solution

### Dry run for the first sample

Rows are 10101, 01000, 00111, 10000. Column counts come out to lamp1=2, lamp2=1, lamp3=2, lamp4=1, lamp5=2. Row 4, which is 10000, only touches lamp1, whose count is 2. So switch 4 is safe to drop, and we can answer YES immediately without checking the remaining rows.

### Why This Works

Since dropping a switch only affects lamps that switch controls, and a lamp with count two or more always has a backup, checking each switch's row against the precomputed counts is exactly equivalent to actually removing that switch and checking the result.

![Count once per lamp, then check each switch against those counts](../images/cf-985b-switches-and-lamps/1786228981247-768992402.png)

*Count once per lamp, then check each switch against those counts*

### Code walkthrough

**python**

```python
def solve(n, m, grid):
    colcount = [0] * m
    for row in grid:
        for j, c in enumerate(row):
            if c == '1':
                colcount[j] += 1
    for row in grid:
        safe = True
        for j, c in enumerate(row):
            if c == '1' and colcount[j] == 1:
                safe = False
                break
        if safe:
            return "YES"
    return "NO"
```

**java**

```java
static String solve(int n, int m, String[] grid) {
    int[] colcount = new int[m];
    for (String row : grid)
        for (int j = 0; j < m; j++)
            if (row.charAt(j) == '1') colcount[j]++;
    for (String row : grid) {
        boolean safe = true;
        for (int j = 0; j < m; j++) {
            if (row.charAt(j) == '1' && colcount[j] == 1) { safe = false; break; }
        }
        if (safe) return "YES";
    }
    return "NO";
}
```

**cpp**

```cpp
string solve(int n, int m, vector<string>& grid) {
    vector<int> colcount(m, 0);
    for (auto& row : grid)
        for (int j = 0; j < m; j++)
            if (row[j] == '1') colcount[j]++;
    for (auto& row : grid) {
        bool safe = true;
        for (int j = 0; j < m; j++) {
            if (row[j] == '1' && colcount[j] == 1) { safe = false; break; }
        }
        if (safe) return "YES";
    }
    return "NO";
}
```

---

## 10. Further Optimization (If Possible)

The scan can stop the instant a safe switch is found, instead of checking all n rows, which helps the average case but does not change the worst case complexity. Storing each row as a bitset can also shrink the constant factor, but the O(n times m) complexity class stays the same either way.

> **Early Exit**
> 
> Returning YES as soon as one safe switch is found avoids scanning the rest of the rows, but the worst case, where no switch is safe, still needs the full O(n times m) scan.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute Force | O(n^2 * m) | O(m) | Avoid, quadratic in n makes it too slow here |
| Optimized (column counts) | O(n * m) | O(m) | Preferred, single pass counting is the expected interview answer |

---

## 12. Key Takeaways

This problem is a good example of replacing repeated recomputation with a single count array, a pattern that comes up whenever we ask what happens if we remove one item from a set of contributors.

### Common Mistakes

- Actually simulating the removal for every switch instead of using precomputed counts.
- Checking only whether a switch's row is empty rather than checking every lamp it touches against the count.
- Not stopping the row scan early once a lamp with count 1 is found for a candidate switch.

### Edge Cases

| Edge Case | What Happens |
|---|---|
| n = 1 | The single switch lights every lamp itself, so every lamp has count 1, and the answer is always NO. |
| A switch that lights no lamps at all | Its row is safe to drop automatically since there are no lamps to check. |
| Every lamp has count 2 or more | Every switch is safe to drop, and the answer is YES as soon as the first row is checked. |

### Interview Tips

Explain the count array idea before writing any code. It shows the interviewer you spotted that per lamp counts fully capture what removal simulation would compute anyway.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says a switch can be dropped only if it is not essential to any lamp, think about turning that into a per lamp count check instead of a removal simulation.

### Interview Follow up Questions

- How would you find every switch that is safe to drop, not just whether one exists?
- How would this change if switches could also turn lamps off?

### Pattern Connections

- Same idea as finding critical edges in a graph, an edge is critical if it is the only path providing some connectivity.
- Same idea as finding a single point of failure in a coverage problem.

> **Complexity Summary**
> 
> Brute force costs O(n^2 * m) time and O(m) space. The optimized column count solution costs O(n * m) time and O(m) space.

---

## 13. Final Summary

- Pattern: Frequency counting over matrix columns
- Core Idea: A switch is droppable only if none of its lamps depend on it alone
- Time: O(n * m)
- Space: O(m)
- Most Important Observation: A lamp lit by only one switch makes that switch mandatory
- Interview Difficulty: Easy
- Memory trick: count wires per lamp first, then check each switch against those counts

---

# Practice in the code editor

## Problem

You are given n switches and m lamps. The i-th switch turns on some subset of the lamps. This information is given as a matrix a with n rows and m columns, where a_(i,j) = 1 if the i-th switch turns on the j-th lamp and a_(i,j) = 0 if the i-th switch is not connected to the j-th lamp.

Initially all m lamps are turned off.

Switches change state only from off to on. It means that if you press two or more switches connected to the same lamp, then the lamp will be turned on after any of these switches is pressed and will stay on even if another switch connected to this lamp is pressed afterwards.

It is guaranteed that if you press all n switches then all m lamps will be turned on.

You think that you have too many switches and you would like to ignore one of them.

Your task is to say if there exists a switch such that if you ignore it (do not use it) but press all the other n - 1 switches, then all the m lamps will be turned on.

Notes:
- When n = 1, ignoring the only switch leaves every lamp off, so the answer is NO.

Input format:
The first line contains two integers n and m separated by a space. Each of the next n lines contains a string of m characters, each 0 or 1. The j-th character of the i-th string is a_(i,j).

Output format:
Print YES if there is a switch that can be ignored so that pressing the other n - 1 switches still turns on all m lamps, otherwise print NO.

## Examples

**Example 1**

```
Input:  n = 4, m = 5, a = ["10101","01000","00111","10000"]
Output: YES
```

If switch 4 is ignored, lamp 1 is still turned on by switch 1, lamp 2 by switch 2, lamps 3 and 5 by switches 1 and 3, and lamp 4 by switch 3. All lamps are on, so the answer is YES. Ignoring switch 1 also works.
**Example 2**

```
Input:  n = 4, m = 5, a = ["10100","01000","00110","00101"]
Output: NO
```

Lamp 1 is connected only to switch 1, lamp 2 only to switch 2, lamp 4 only to switch 3 and lamp 5 only to switch 4. Whichever switch is ignored, one of these lamps stays off.
**Example 3**

```
Input:  n = 1, m = 3, a = ["111"]
Output: NO
```

There is only one switch. Ignoring it means no switch is pressed, so all lamps stay off.

## Constraints

- `1 <= n, m <= 2000`
- `Each a_(i,j) is 0 or 1`
- `Pressing all n switches turns on all m lamps`

## Hints

<details><summary>Hint 1</summary>

Try counting how many switches light each lamp first.

</details>

<details><summary>Hint 2</summary>

A lamp with count 1 makes its one switch mandatory.

</details>

<details><summary>Hint 3</summary>

A switch is safe to drop if all its lamps have count 2 or more.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<string> grid(n);
    for (auto &row : grid) cin >> row;
    vector<int> colcount(m, 0);
    // TODO: count switches per lamp, then check each row against those counts
    cout << "NO" << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();
        String[] grid = new String[n];
        for (int i = 0; i < n; i++) grid[i] = sc.next();
        int[] colcount = new int[m];
        // TODO: count switches per lamp, then check each row against those counts
        System.out.println("NO");
    }
}
```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    n, m = int(data[0]), int(data[1])
    grid = data[2:2 + n]
    colcount = [0] * m
    # TODO: count switches per lamp, then check each row against those counts
    print("NO")

main()
```

**javascript**

```javascript
const data = require("fs").readFileSync(0, "utf8").split(/\s+/).filter(Boolean);
const n = Number(data[0]), m = Number(data[1]);
const grid = data.slice(2, 2 + n);
const colcount = new Array(m).fill(0);
// TODO: count switches per lamp, then check each row against those counts
console.log("NO");
```

## Sample test cases

**Test 1**

Input:

```
4 5
10101
01000
00111
10000
```

Expected output:

```
YES
```
**Test 2**

Input:

```
4 5
10100
01000
00110
00101
```

Expected output:

```
NO
```

