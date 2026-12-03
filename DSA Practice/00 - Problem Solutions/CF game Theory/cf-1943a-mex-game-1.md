# MEX Game 1

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: games, data-structures · Category: CF game Theory

> Finding the optimal final MEX of a collect versus delete game, by separating always-safe repeated values from singly occurring values that form a clean alternating claim race between Alice and Bob.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1943a-mex-game-1  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1943a-mex-game-1

## 1. Problem Statement

Alice and Bob play a game on an array a of size n, with Alice starting with an empty array c. They alternate turns, Alice moving first. On Alice's turn, she picks an element from a, appends it to c, and removes it from a. On Bob's turn, he picks an element from a and simply removes it, without adding anything to c. The game ends once a is empty, and the final score is the MEX of c, the smallest non negative integer not present in c. Alice wants to maximize this score, Bob wants to minimize it. We need to find the final score under optimal play from both sides.

![Alice collects values into c each turn while Bob only deletes, and the final score is the MEX of everything Alice managed to collect.](../images/cf-1943a-mex-game-1/1786228913885-558879291.png)

*Alice collects values into c each turn while Bob only deletes, and the final score is the MEX of everything Alice managed to collect.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the optimal final MEX of the values Alice collects, given Bob tries to delete values away before she can grab them. |
| Input | First line has t. Each test case has n on one line, followed by the n array values on the next line. |
| Output | For each test case, the final score of the game under optimal play. |
| Constraints | 1 <= t <= 2 times 10^4, 1 <= n <= 2 times 10^5, 0 <= a_i less than n, and the sum of n across all test cases is bounded by 2 times 10^5. |
| Requirements | Alice always moves first, and the game continues alternating turns until the array is completely empty. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Separate values into safe ones that are always secured and contested ones that form their own alternating sub-race. |
| Difficulty | Advanced |
| Tags | Games, Data Structures |
| Interview Focus | Recognizing that a value appearing 2 or more times is always eventually securable by Alice regardless of timing, while a value appearing exactly once becomes a genuinely contested resource that both players actively race for. |

---

## 3. Understand the Problem

Whenever a specific value appears 2 or more times in the array, Alice can always eventually secure at least one copy of it, no matter what Bob does, since Bob can only remove one copy at a time and Alice will always get her turn again with at least one copy still remaining. This means such values are effectively risk free and can be picked up whenever convenient, without ever needing urgent attention. Values that appear exactly once are completely different, since Bob can permanently deny one of these the instant he gets a turn where it is still available, making them the only genuinely contested resources in the entire game.

> **A Simple Way to Picture This**
> 
> Picture a shelf where some items have several backup copies stashed elsewhere, so you can always eventually grab one no matter how many your rival tosses out first. Other items exist as only a single, irreplaceable copy each. You and your rival both know instinctively to ignore the backed up items entirely and instead focus every bit of attention on racing for those single, irreplaceable ones, taking turns reaching for whichever one is next in line.

---

## 4. Understand with Examples

### Example: a single contested value

With the array 0, 0, 1, 1, both value 0 and value 1 appear twice, meaning both are completely safe and Alice will secure each of them eventually no matter what Bob attempts. Since there is no genuinely single occurring value getting in the way, and no larger value exists at all, the final MEX reaches 2, matching the known correct answer.

![A value with 2 or more copies is always eventually secured by Alice, while a value with exactly 1 copy becomes a genuine contested target.](../images/cf-1943a-mex-game-1/1786228920506-777021357.png)

*A value with 2 or more copies is always eventually secured by Alice, while a value with exactly 1 copy becomes a genuine contested target.*

### Example: a chain of single occurrences

With the array 1, 1, meaning value 0 never appears at all, the MEX is capped at 0 immediately, since Alice can never collect a value that simply is not present anywhere in the array, regardless of how the rest of the game unfolds.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any value appearing 2 or more times is always eventually secured by Alice, since Bob removing one copy still always leaves at least one behind for her.  
>   
> Observation 2: values appearing exactly once are the only real battleground, since Bob can permanently deny one the instant he gets a chance while it is still available.  
>   
> Observation 3: lining up only these singly occurring values in increasing order forms a completely separate sub-race, where Alice, moving first overall, claims the first such value, Bob denies the second, Alice claims the third, and so on alternating.  
>   
> Observation 4: the final score is capped at the very first value that either never appears in the array at all, or is the first singly occurring value that lands on one of Bob's turns in this alternating sub-race.

![Lining up only the singly occurring values and alternating claims between Alice and Bob, starting with Alice, reveals exactly where the score gets capped.](../images/cf-1943a-mex-game-1/1786228926182-664122285.png)

*Lining up only the singly occurring values and alternating claims between Alice and Bob, starting with Alice, reveals exactly where the score gets capped.*

This turns a problem that looks like it needs simulating a long, intertwined sequence of picks and deletions into walking through the values once and tracking a simple alternating pattern among only the contested ones.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to recursively simulate every possible sequence of picks by Alice and deletions by Bob, computing the MEX of Alice's collected values only once the array becomes completely empty.

### Step by step algorithm

- On Alice's turn, try picking every possible remaining element, adding it to her collected set, and recursively determine the best achievable score from the resulting position.
- On Bob's turn, try deleting every possible remaining element, and recursively determine the best achievable score from the resulting position.
- Once the array becomes empty, compute the MEX of whatever values Alice managed to collect along the way.
- Propagate these results back up, with Alice always maximizing and Bob always minimizing the eventual score at every step.

![Recursively exploring every possible sequence of picks and deletions eventually finds the true optimal score, but the number of reachable states explodes very quickly.](../images/cf-1943a-mex-game-1/1786228930539-558446453.png)

*Recursively exploring every possible sequence of picks and deletions eventually finds the true optimal score, but the number of reachable states explodes very quickly.*

**python**

```python
def mex(collected):
    v = 0
    s = set(collected)
    while v in s:
        v += 1
    return v


def exact_score(a):
    memo = {}

    def rec(remaining, collected, alice_turn):
        key = (remaining, collected, alice_turn)
        if key in memo:
            return memo[key]
        if not remaining:
            return mex(collected)

        # trying every possible element to act on, for both players,
        # is correct but explodes far too quickly to ever finish
        if alice_turn:
            best = None
            for i in range(len(remaining)):
                v = remaining[i]
                rest = remaining[:i] + remaining[i + 1:]
                val = rec(rest, collected | frozenset([v]), False)
                if best is None or val > best:
                    best = val
        else:
            best = None
            for i in range(len(remaining)):
                rest = remaining[:i] + remaining[i + 1:]
                val = rec(rest, collected, True)
                if best is None or val < best:
                    best = val

        memo[key] = best
        return best

    return rec(tuple(sorted(a)), frozenset(), True)


def main():
    n = int(input())
    a = list(map(int, input().split()))
    print(exact_score(a))


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively trying every possible element for both Alice and Bob to
// act on, at every single turn, is only shown conceptually here, since
// the number of reachable collected sets and remaining arrays explodes
// far too quickly for realistic array sizes.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively explore every possible
        // sequence of picks by Alice and deletions by Bob, computing
        // the MEX of Alice's collected values only once the array
        // becomes empty.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Recursively trying every possible element for both Alice and Bob to
// act on, at every single turn, is only shown conceptually here, since
// the number of reachable collected sets and remaining arrays explodes
// far too quickly for realistic array sizes.
int main() {
    // A real brute force would recursively explore every possible
    // sequence of picks by Alice and deletions by Bob, computing
    // the MEX of Alice's collected values only once the array
    // becomes empty.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every possible pick and deletion directly matches the actual rules of the game, making correctness obvious.
- The number of distinct reachable combinations of remaining array contents and collected sets grows extremely quickly as n increases.
- This makes the recursive search completely impractical for anything beyond a tiny handful of elements.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence of picks and deletions from both players and determines the true optimal final MEX through exhaustive search.

> **Time and Space Complexity**
> 
> Time: exponential in n, since every distinct reachable combination of remaining elements and collected values could be explored.  
> Space: equally exponential, to store every distinct state's computed result.

With n allowed up to 200000, this exponential search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of arrays.

---

## 8. Optimize the Solution

Instead of simulating the game at all, we count how many times each value appears, and walk through values 0, 1, 2, and so on, skipping every value that is safe, while tracking how many singly occurring values have been encountered so far to determine who claims each one.

- Count how many times every value from 0 to n minus 1 appears in the array.
- Walk through the values in increasing order, keeping a running count of how many singly occurring values, meaning those appearing exactly once, have been seen so far.
- If a value never appears at all, the final score is capped there immediately.
- If a value appears exactly once, and it is the 2nd, 4th, 6th, or any even numbered singly occurring value encountered, the final score is capped there instead, since this is the point where Bob successfully denies it.

---

## 9. Optimized Solution

### Dry run on the second sample

With the array 0, 1, 2, 3, every single value from 0 to 3 appears exactly once. Walking through them, value 0 is the 1st singly occurring value, claimed by Alice. Value 1 is the 2nd singly occurring value, and since 2 is even, Bob denies it here, capping the final score at exactly 1, matching the known correct answer.

### Why This Works

Since values appearing 2 or more times are always eventually secured by Alice regardless of when she gets to them, they can be safely skipped entirely when determining where the score gets capped. The values appearing exactly once form their own clean, separate alternating sub-race, since both players will always prioritize addressing the smallest still-relevant singly occurring value on their turn, with Alice naturally claiming the first, third, fifth, and so on, while Bob claims the second, fourth, sixth, and so on, purely based on their position within this reduced sub-sequence.

![Tracking only the singly occurring values and alternating claims between the two players directly reveals where the final score gets capped.](../images/cf-1943a-mex-game-1/1786228936901-181512881.png)

*Tracking only the singly occurring values and alternating claims between the two players directly reveals where the final score gets capped.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    count = [0] * (n + 1)
    for x in a:
        count[x] += 1

    critical_seen = 0
    answer = n
    for v in range(n):
        if count[v] == 0:
            answer = v
            break
        elif count[v] == 1:
            critical_seen += 1
            if critical_seen % 2 == 0:
                answer = v
                break
        # a count of 2 or more is always safe, Alice secures it
        # eventually regardless of timing, so it never blocks anything

    print(answer)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            int[] count = new int[n + 1];
            for (int i = 0; i < n; i++) { a[i] = sc.nextInt(); count[a[i]]++; }

            int criticalSeen = 0;
            int answer = n;
            for (int v = 0; v < n; v++) {
                if (count[v] == 0) { answer = v; break; }
                else if (count[v] == 1) {
                    criticalSeen++;
                    if (criticalSeen % 2 == 0) { answer = v; break; }
                }
            }
            sb.append(answer).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<int> a(n), count(n + 1, 0);
        for (auto& x : a) { cin >> x; count[x]++; }

        int criticalSeen = 0;
        int answer = n;
        for (int v = 0; v < n; v++) {
            if (count[v] == 0) { answer = v; break; }
            else if (count[v] == 1) {
                criticalSeen++;
                if (criticalSeen % 2 == 0) { answer = v; break; }
            }
        }
        cout << answer << "\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since counting the values and walking through them once to track the alternating pattern only requires a single pass through the array, this approach already runs in the minimum possible time relative to the size of the input.

> **Why There Is Nothing Left to Improve**
> 
> Every element of the array must be read at least once to build the counts, and the subsequent walk through the values only ever processes each one a constant number of times, which already matches the minimum possible work relative to the size of the input.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively simulate every pick and deletion) | Exponential in n | Exponential in n | Only useful for confirming correctness on tiny arrays, utterly infeasible otherwise. |
| Optimized (track singly occurring values only) | O(n) | O(n) | The expected answer, requiring no simulation at all. |

---

## 12. Key Takeaways

The core idea is that separating values into a risk free category, always eventually secured regardless of timing, and a genuinely contested category, subject to a clean alternating race, dramatically simplifies an otherwise intricate turn based game.

### Common Mistakes

- Forgetting that values appearing 2 or more times never actually block the score, and mistakenly trying to factor them into the contested alternating count.
- Miscounting the position of a singly occurring value within the reduced sub-sequence, especially after skipping over several safe values in a row.
- Assuming the score is simply the smallest value with a count of zero, without accounting for the possibility that Bob denies an earlier singly occurring value first.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Value 0 never appearing in the array | The score is immediately capped at 0, regardless of anything else in the array. |
| Every value appearing exactly once | The score is capped at the very first even numbered position in this fully singly occurring sequence. |
| Every value appearing 2 or more times | The score reaches the full range of distinct values present, since nothing is ever genuinely contested. |
| A single singly occurring value with no others before it | Alice always secures it, since it lands in the first, odd numbered position of the contested sub-sequence. |

### Interview Tips

This problem is an excellent test of recognizing when a resource in a game is genuinely contested versus effectively risk free, and reducing the entire problem down to just the contested subset. Explaining clearly why values appearing 2 or more times can be safely ignored, and why the remaining singly occurring values form a clean alternating race, shows strong game theory reduction skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do values with multiple copies ever actually matter for the final score, think about what happens no matter how many of those copies Bob manages to remove first.  
> If they say why do the singly occurring values alternate cleanly between the two players, think about why both players would always prioritize the smallest still-relevant one of these over anything else available.  
> If they say what if Bob could delete two elements per turn instead of one, think about how the alternating pattern among singly occurring values would need to change.

### Interview Follow up Questions

- How would you formally prove that values appearing 2 or more times are always eventually secured regardless of play order?
- How would the approach change if Alice could also delete elements without collecting them on some turns?
- What would happen if Bob moved first instead of Alice?

### Pattern Connections

- Any game where resources split cleanly into a risk free category and a genuinely contested category, letting the risk free ones be ignored entirely.
- Problems involving MEX where the smallest missing or successfully denied value determines the entire final answer.
- Turn based alternating claim problems where only a filtered sub-sequence of the original input actually matters for determining the outcome.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time, counting the values and walking through them once while tracking the alternating pattern among singly occurring ones, using O(n) space for the counts.

---

## 13. Final Summary

- Pattern: separate values into safe ones that are always secured and contested ones that form their own alternating sub-race.
- Core Idea: values with 2 or more copies are always eventually secured by Alice, so only the singly occurring values matter, forming a clean sub-sequence where Alice claims the odd positions and Bob denies the even ones.
- Time: O(n) for the optimized method, exponential for the brute force method.
- Space: O(n) for the optimized method, exponential for the brute force method.
- Most Important Observation: the final score is capped either at the first missing value, or at the first singly occurring value that lands on one of Bob's turns within the reduced contested sub-sequence.
- Interview Difficulty: advanced, a strong example of filtering out risk free resources to reveal a clean underlying alternating structure.
- One line memory trick: ignore the doubles, line up the singles, and Alice gets the odd ones while Bob steals the even ones.

---

# Practice in the code editor

## Problem

Alice and Bob play a game on an array a of size n. Alice starts with an empty array c. The players take turns, and Alice moves first.

- On Alice's turn she picks one element of a, appends it to c, and then deletes it from a.
- On Bob's turn he picks one element of a and deletes it from a.

The game ends when the array a is empty. The score of the game is the MEX of c. Alice wants to maximize the score and Bob wants to minimize it. Find the final score if both players play optimally.

The MEX (minimum excludant) of an array of integers is the smallest non-negative integer that does not occur in the array. For example, MEX([2, 2, 1]) = 0 because 0 is missing, MEX([3, 1, 0, 1]) = 2 and MEX([0, 3, 1, 2]) = 4.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the size of the array. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one line with a single integer, the final score of the game.

## Examples

**Example 1**

```
Input:  t = 3
n = 4, a = [0, 0, 1, 1]
n = 4, a = [0, 1, 2, 3]
n = 2, a = [1, 1]
Output: 2
1
0
```

Test 1: a = [0, 0, 1, 1]. Alice takes a 0, so c = [0]. Bob deletes one element, but at least one 1 is still left, and Alice takes it on her next turn. Then c contains 0 and 1, and Bob cannot stop this, so the score is 2.
Test 2: every value occurs once. Alice can secure only one of 0 and 1 before Bob deletes the other, so the best she can get is MEX = 1 (take 0 first).
Test 3: there is no 0 in the array, so the MEX of c is 0.

## Constraints

- `1 <= t <= 2 * 10^4`
- `1 <= n <= 2 * 10^5`
- `0 <= a_i < n`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

A value appearing 2+ times is always eventually secured by Alice, regardless of timing -- Bob can never fully deny it.

</details>

<details><summary>Hint 2</summary>

Only values appearing exactly once are genuinely contested; line them up in increasing order.

</details>

<details><summary>Hint 3</summary>

In that reduced sequence of singly-occurring values, Alice claims positions 1,3,5,... and Bob denies positions 2,4,6,...; the answer is the smallest value that's either missing entirely or the first Bob-denied one.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<int> a(n), count(n + 1, 0);
        for (auto& x : a) { cin >> x; count[x]++; }

        // Write your solution here.
        // Walk v=0..n-1: if count[v]==0 stop here; if count[v]==1, track how many
        // singly-occurring values seen so far, stop at the 2nd/4th/6th/... one.
    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            int[] count = new int[n + 1];
            for (int i = 0; i < n; i++) { a[i] = sc.nextInt(); count[a[i]]++; }

            // Write your solution here.
            // Walk v=0..n-1: if count[v]==0 stop here; if count[v]==1, track how many
            // singly-occurring values seen so far, stop at the 2nd/4th/6th/... one.
        }
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.
    # Walk v=0..n-1: if count[v]==0 stop here; if count[v]==1, track how many
    # singly-occurring values seen so far, stop at the 2nd/4th/6th/... one.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
const output = [];
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Walk v=0..n-1: if count[v]==0 stop here; if count[v]==1, track how many
  // singly-occurring values seen so far, stop at the 2nd/4th/6th/... one.
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
3
4
0 0 1 1
4
0 1 2 3
2
1 1
```

Expected output:

```
2
1
0
```

