# Dota2 Senate

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: queues · Category: Queues

> Brute force to optimized: repeatedly rescanning and rebuilding the string versus a two-queue round-robin simulation with a "+n" re-queue offset.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/dota2-senate  
Code editor: https://algorithmxlr8.io/solve-dsa/dota2-senate

## 1. Problem Statement

The Dota2 senate consists of senators from two parties: Radiant ('R') and Dire ('D'). Senators act in order (looping back to the start when reaching the end); each senator can either BAN one still-active opposing senator (removing them permanently), or, if all remaining active senators belong to their own party, ANNOUNCE VICTORY. Given a string senate representing each senator's party, predict which party ultimately wins, assuming everyone plays OPTIMALLY (always banning an opponent if possible).

![](../images/dota2-senate/1785057054335-795595707.png)

*Two queues of senator indices; whichever senator comes FIRST in the current round always bans the opposing senator who comes next, then re-queues for a future round*

| Aspect | Detail |
|---|---|
| Input | A string senate of 'R' and 'D' characters |
| Output | "Radiant" or "Dire", whichever party ultimately wins |
| Goal | Simulate optimal play efficiently, avoiding an O(n^2) or worse repeated-rescan approach |
| Constraints | n == senate.length; 1 <= n <= 10^4; senate[i] is either 'R' or 'D' |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Senators act in a REPEATING, ROUND-ROBIN order | A queue naturally models "whoever's turn comes next," with re-queuing representing getting another turn in a LATER round |
| Optimal play means always banning the NEAREST upcoming opponent | Comparing the FRONT of two separate queues (one per party) directly determines who acts first and who they should ban |

---

## 3. Understand the Problem

Since senators act in their original relative order (looping around), and optimal play always means banning an opponent (never wasting a turn), the entire process can be simulated by tracking each party's ACTIVE senators in a queue, ordered by when they get to act next.

> **Analogy: Two Teams Taking Turns Eliminating Each Other in Order**
> 
> Imagine two teams of players, standing in a single combined line in a fixed (repeating) order, where each player, when it's their turn, eliminates the NEXT upcoming player from the OTHER team (since that is always the optimal move: remove a future threat before it can act). Whichever player's turn comes first between the two teams' next available players gets to eliminate the other; the surviving player then gets back in line for a FUTURE turn.

![](../images/dota2-senate/1785057056175-887797486.png)

*Two queues (one per party) hold each party's active senators' original positions; the smaller front index always bans the other, then re-queues at position+n for a future round*

---

## 4. Understand with Examples

### Example: senate = "RDD"

| Round | radiant queue | dire queue | Action |
|---|---|---|---|
| Start | [0] | [1,2] | R at index 0, D at index 1, D at index 2 |
| 1 | [0] vs [1]: 0<1, R bans D(1) | [2] | radiant=[3] (0 re-queues at 0+3=3), dire=[2] |
| 2 | [3] vs [2]: 2<3, D bans R(3) | - | radiant=[] (empty), dire=[5] (2 re-queues at 2+3=5) |

> **Answer**
> 
> Radiant's queue is now empty, so Dire wins, matching the expected result

---

## 5. How Should We Think?

Before literally simulating each round by scanning and rebuilding the string (potentially many times), notice that tracking each party's ACTIVE senators in a queue (by original index) directly and efficiently models the entire round-robin banning process.

> 💡 **Building the Intuition**
> 
> Observation 1: Since optimal play always means banning an opponent (there is never a reason to "waste" a turn when an opponent is still active), the process is fully deterministic once positions are known.  
>   
> Observation 2: Two separate queues, one per party, holding each party's active senators' positions IN ORDER, directly track "who acts next" within each party.  
>   
> Observation 3: Comparing the FRONT of both queues reveals which party's next senator acts FIRST (the smaller index acts first, since senators act in position order); that senator bans the other party's next senator (the one at the OTHER queue's front).  
>   
> Observation 4: The SURVIVING senator (the one who just acted) gets to act again in a FUTURE round; re-queuing them at position+n (n = the total senate length) correctly represents "this senator's NEXT turn, one full round later," while preserving the correct relative ordering against senators from the OTHER queue who might also act again later.  
>   
> Observation 5: The process continues until one queue is completely empty, at which point the OTHER (non-empty) party has eliminated every opponent and wins.

This is a two-queue round-robin simulation: comparing the front indices of both queues determines who acts first and bans the other, with the survivor re-queued at position+n for a future round.

---

## 6. Brute Force Solution

Simulate each round by scanning through the current senate string, having each senator ban the NEXT upcoming opposing senator, building a new (shorter) string each round, repeating until only one party remains.

### Step by step algorithm

- For each round, scan through the current senate string, tracking a "pending ban" for whichever party is due to be banned by the most recently seen senator of the other party.
- Build the new senate string for the next round by including only senators who were not banned this round; repeat until only one party remains in the string.

**python**

```python
def predict_party_victory(senate):
    senate = list(senate)                                                  # a mutable list, simulating rounds by literally removing banned senators
    while 'R' in senate and 'D' in senate:
        i = 0
        banned_next_r = False                                              # tracks whether the NEXT R (or D) encountered should be banned
        banned_next_d = False
        result = []
        pending_ban = None
        for c in senate:
            if c == 'R':
                if pending_ban == 'R':
                    pending_ban = None                                     # this R was banned earlier in the same pass: skip it
                    continue
                pending_ban = 'D'                                          # this R survives, and bans the NEXT D encountered
                result.append(c)
            else:
                if pending_ban == 'D':
                    pending_ban = None
                    continue
                pending_ban = 'R'
                result.append(c)
        senate = result
    return 'Radiant' if 'R' in senate else 'Dire'


if __name__ == "__main__":
    print(predict_party_victory("RD"))
    print(predict_party_victory("RDD"))
```

**java**

```java
import java.util.*;

public class Main {
    String predictPartyVictory(String senateStr) {
        List<Character> senate = new ArrayList<>();
        for (char c : senateStr.toCharArray()) senate.add(c);
        while (senate.contains('R') && senate.contains('D')) {                          // a mutable list, simulating rounds by literally removing banned senators
            List<Character> result = new ArrayList<>();
            Character pendingBan = null;
            for (char c : senate) {
                if (pendingBan != null && pendingBan == c) {
                    pendingBan = null;                                                        // this senator was banned earlier in the same pass: skip it
                    continue;
                }
                pendingBan = (c == 'R') ? 'D' : 'R';                                          // this senator survives, and bans the NEXT opposing one encountered
                result.add(c);
            }
            senate = result;
        }
        return senate.contains('R') ? "Radiant" : "Dire";
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.predictPartyVictory("RD"));
        System.out.println(solution.predictPartyVictory("RDD"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string predictPartyVictory(string senate) {
    while (senate.find('R') != string::npos && senate.find('D') != string::npos) {          // simulating rounds by literally removing banned senators
        string result;
        char pendingBan = 0;
        for (char c : senate) {
            if (pendingBan == c) {
                pendingBan = 0;                                                                // this senator was banned earlier in the same pass: skip it
                continue;
            }
            pendingBan = (c == 'R') ? 'D' : 'R';                                               // this senator survives, and bans the NEXT opposing one encountered
            result += c;
        }
        senate = result;
    }
    return senate.find('R') != string::npos ? "Radiant" : "Dire";
}

int main() {
    cout << predictPartyVictory("RD") << endl;
    cout << predictPartyVictory("RDD") << endl;
    return 0;
}
```

### Why the code is written this way

- Rebuilding the string each round directly simulates "removing banned senators," correctly reflecting how the senate shrinks over successive rounds.
- The "pending ban" tracking correctly handles the WRAP-AROUND nature of banning (a ban decided late in one pass might apply to a senator encountered earlier in the SAME pass, requiring careful bookkeeping).

---

## 7. Analyze the Brute Force

Correctly simulates optimal play, since it directly tracks which senators survive each round based on who bans whom.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case, since the string can shrink by potentially just one character per full O(n) rescan.  
> **Space:** O(n), for the string being rebuilt each round.

**Limitation:** repeatedly rescanning and rebuilding the string is inefficient; a two-queue simulation directly and efficiently models the SAME round-robin banning process in O(n) total.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans the shrinking string every round. Instead, maintain two queues of ORIGINAL indices, one per party. Repeatedly compare both queues' fronts: the smaller index acts first, banning the other party's front senator (which is simply discarded from that queue); the acting senator then re-queues at index+n, representing their NEXT turn one full round later. Continue until one queue empties.

Initialize radiant and dire queues with each party's original indices, in order. While both queues are non-empty: pop both fronts; if the radiant index is smaller, the dire senator is banned (simply not re-queued), and the radiant senator re-queues at index+n; otherwise, the reverse happens. Once one queue empties, the other party has won.

---

## 9. Optimized Solution

Use two queues of original indices, comparing fronts each round to determine who bans whom, with the survivor re-queued for a future round.

### Dry run for senate = "RD"

| Step | radiant | dire | Action |
|---|---|---|---|
| Start | [0] | [1] | R at index 0, D at index 1 |
| Round 1 | 0 < 1: R bans D | radiant=[2] (0+2=2), dire=[] | Dire's queue is now empty |

> **Final answer**
> 
> Dire's queue is empty, so Radiant wins, matching the expected result.

**python**

```python
from collections import deque

def predict_party_victory(senate):
    n = len(senate)
    radiant = deque(i for i, c in enumerate(senate) if c == 'R')           # indices of R senators, in original order
    dire = deque(i for i, c in enumerate(senate) if c == 'D')              # indices of D senators, in original order

    while radiant and dire:
        r_idx = radiant.popleft()
        d_idx = dire.popleft()
        if r_idx < d_idx:
            radiant.append(r_idx + n)                                      # R comes first: R bans D, then R re-queues for the NEXT round
        else:
            dire.append(d_idx + n)                                         # D comes first: D bans R, then D re-queues for the NEXT round

    return 'Radiant' if radiant else 'Dire'


if __name__ == "__main__":
    print(predict_party_victory("RD"))
    print(predict_party_victory("RDD"))
```

**java**

```java
import java.util.*;

public class Main {
    String predictPartyVictory(String senate) {
        int n = senate.length();
        Deque<Integer> radiant = new ArrayDeque<>();                                     // indices of R senators, in original order
        Deque<Integer> dire = new ArrayDeque<>();                                        // indices of D senators, in original order
        for (int i = 0; i < n; i++) {
            if (senate.charAt(i) == 'R') radiant.addLast(i);
            else dire.addLast(i);
        }

        while (!radiant.isEmpty() && !dire.isEmpty()) {
            int rIdx = radiant.pollFirst();
            int dIdx = dire.pollFirst();
            if (rIdx < dIdx) {
                radiant.addLast(rIdx + n);                                                    // R comes first: R bans D, then R re-queues for the NEXT round
            } else {
                dire.addLast(dIdx + n);                                                        // D comes first: D bans R, then D re-queues for the NEXT round
            }
        }

        return radiant.isEmpty() ? "Dire" : "Radiant";
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.predictPartyVictory("RD"));
        System.out.println(solution.predictPartyVictory("RDD"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string predictPartyVictory(string senate) {
    int n = senate.size();
    queue<int> radiant, dire;                                                                 // indices of R/D senators, in original order
    for (int i = 0; i < n; i++) {
        if (senate[i] == 'R') radiant.push(i);
        else dire.push(i);
    }

    while (!radiant.empty() && !dire.empty()) {
        int rIdx = radiant.front(); radiant.pop();
        int dIdx = dire.front(); dire.pop();
        if (rIdx < dIdx) {
            radiant.push(rIdx + n);                                                               // R comes first: R bans D, then R re-queues for the NEXT round
        } else {
            dire.push(dIdx + n);                                                                   // D comes first: D bans R, then D re-queues for the NEXT round
        }
    }

    return radiant.empty() ? "Dire" : "Radiant";
}

int main() {
    cout << predictPartyVictory("RD") << endl;
    cout << predictPartyVictory("RDD") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n): each senator is added to a queue exactly twice (once for their original position, at most once more for their re-queued position), so the total work is bounded.  
> **Space:** O(n), for the two queues.

### Why This Works

Since senators act in their ORIGINAL relative order (looping around), the senator with the smaller CURRENT index always acts first. Comparing the two queues' fronts directly identifies this. The optimal move (banning an opponent) is always taken, so the losing senator in each comparison is simply discarded. Re-queuing the survivor at index+n correctly represents them getting another turn exactly one full "round" (n positions) later, correctly maintaining their relative order against future senators from the OTHER party who might also survive and re-queue.

| Case | What happens |
|---|---|
| radiant's front index is smaller | Radiant acts first, banning dire's front (discarded); radiant re-queues at index+n |
| dire's front index is smaller (or equal, per the tie-break) | Dire acts first, banning radiant's front (discarded); dire re-queues at index+n |
| One queue becomes empty | The OTHER (non-empty) party has eliminated every opponent and wins |

### Code walkthrough

- The "+n" re-queuing offset is the key trick: it correctly represents "this senator's next turn is one full round later," without needing to explicitly track rounds as a separate concept.
- Since a senator is either banned (never re-queued) or survives (re-queued exactly once per round they act in), each original senator contributes a BOUNDED number of total queue operations, keeping the overall algorithm linear.
- The final check (which queue is non-empty) directly and simply determines the winning party.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rescan and rebuild the string each round) | O(n^2) | O(n) | Correct, but repeatedly rescans an increasingly small remaining senate |
| Optimized (two-queue round-robin simulation) | O(n) | O(n) | Directly models the banning process using index comparisons and re-queuing |

---

## 11. Key Takeaways

A round-robin elimination process, where participants act in a fixed repeating order and the "winner" of each head-to-head comparison gets another turn later, is a natural fit for TWO queues (one per competing group), comparing fronts and re-queuing survivors at an offset representing "one round later."

### Common mistakes

- Forgetting the "+n" offset when re-queuing a surviving senator, which would incorrectly compare their NEXT turn against the WRONG reference point relative to the other party's senators.
- Rescanning the string each round (the brute force approach) instead of recognizing the more efficient two-queue technique.
- Mishandling the tie case (equal indices), though this specific problem's indices are always guaranteed distinct, since each position holds exactly one senator.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| All senators from one party (e.g., "RRRR") | That party trivially and immediately wins, since the OTHER queue starts empty |
| Alternating parties (e.g., "RDRD") | The simulation correctly proceeds round by round, converging to whichever party has a slight positional advantage |
| A single senator from each party (e.g., "RD" or "DR") | Resolved in exactly one comparison, based on which index is smaller |

### Interview tips

- Explicitly explaining the "+n re-queue" trick and WHY it correctly represents "one round later" demonstrates a clear understanding of the technique's core insight, not just a memorized pattern.

> **If The Interviewer Says This, Think This**
> 
> "Two groups alternately eliminate each other in a fixed, repeating turn order" points toward a two-queue simulation, comparing fronts and re-queuing survivors at a "+n" offset.

### Interview Follow-up Questions

- How would you extend this to THREE or more competing parties? A similar multi-queue technique could work, though determining "who acts first" and "who gets banned" among more than two options requires additional tie-breaking logic beyond a simple two-way comparison.
- Why is "+n" specifically the correct re-queue offset, rather than some other value? Because there are exactly n total senators (across both parties combined) acting per full round, so adding n to a survivor's current position correctly represents exactly one full round later, keeping their relative order consistent.
- How would you determine the EXACT round in which the game ends, not just the winning party? Track the largest re-queued index value reached; dividing it by n (with appropriate rounding) gives the round number in which the game concluded.

### Pattern Connections

- A two-queue round-robin simulation, conceptually related to Time Needed to Buy Tickets elsewhere in this category, both involving repeating turn-based processes, though this problem specifically needs BOTH queues compared against each other, rather than a single queue's self-contained simulation.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(n) space.  
> Optimized (two-queue round-robin simulation): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Two-queue round-robin simulation
- **Core Idea:** Two queues (one per party) hold active senators' positions; comparing fronts determines who acts first and bans the other, with the survivor re-queued at position+n for a future round
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Re-queuing a survivor at position+n correctly represents "their next turn, one full round later," keeping their relative order consistent against the other party's survivors
- **Interview Difficulty:** Medium
- **One-line memory trick:** Two queues; smaller front index bans the other's front, then re-queues at index+n; last non-empty queue wins

---

# Practice in the code editor

## Problem

In the world of Dota2, there are two parties: the Radiant and the Dire.

The Dota2 senate consists of senators coming from two parties. Now the Senate wants to decide on a change in the Dota2 game. The voting for this change is a round-based procedure. In each round, each senator can exercise one of the two rights:
- Ban one senator's right: a senator can make another senator lose all his rights in this and all the following rounds.
- Announce the victory: if this senator found the senators who still have rights to vote are all from the same party, he can announce the victory and decide on the change in the game.

Given a string senate representing each senator's party belonging. The character 'R' and 'D' represent the Radiant party and the Dire party. Then if there are n senators, the size of the given string will be n.

The round-based procedure starts from the first senator to the last senator in the given order. This procedure will last until the end of voting. All the senators who have lost their rights will be skipped during the procedure.

Suppose every senator is smart enough and will play the best strategy for his own party. Predict which party will finally announce the victory and change the Dota2 game.

Input format: a single line with the string senate.

Output format: print Radiant if the Radiant party wins, otherwise print Dire.

## Examples

**Example 1**

```
Input:  senate = "RD"
Output: Radiant
```

The first senator comes from Radiant and bans the next senator's right. Then the second senator is skipped because his right has been banned. In round 2, the first senator can announce the victory since he is the only one in the senate who can vote.
**Example 2**

```
Input:  senate = "RDD"
Output: Dire
```

The first senator (Radiant) bans the second senator. The second senator is skipped. The third senator (Dire) bans the first senator. In round 2 only the third senator still has rights, so Dire announces the victory.

## Constraints

- `n == senate.length`
- `1 <= n <= 10^4`
- `senate[i] is either 'R' or 'D'`

## Hints

<details><summary>Hint 1</summary>

Use two queues of original indices, one per party.

</details>

<details><summary>Hint 2</summary>

Compare both queues' fronts: the smaller index acts first, banning (discarding) the other party's front.

</details>

<details><summary>Hint 3</summary>

The surviving senator re-queues at index + n (n = senate length), representing their next turn one full round later. The last non-empty queue's party wins.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string senate;
    cin >> senate;

    // Write your solution here.
    // Senators act in order (looping), each optimally banning the next
    // upcoming opponent. Use two queues of original indices (one per
    // party); the smaller front index bans the other's front (which
    // is discarded), and the survivor re-queues at index+n for a
    // future round. Print "Radiant" or "Dire".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String senate = sc.next();

        // Write your solution here.
        // Senators act in order (looping), each optimally banning the next
        // upcoming opponent. Use two queues of original indices (one per
        // party); the smaller front index bans the other's front (which
        // is discarded), and the survivor re-queues at index+n for a
        // future round. Print "Radiant" or "Dire".
    }
}

```

**python**

```python
def main():
    senate = input().strip()

    # Write your solution here.
    # Senators act in order (looping), each optimally banning the next
    # upcoming opponent. Use two queues of original indices (one per
    # party); the smaller front index bans the other's front (which
    # is discarded), and the survivor re-queues at index+n for a
    # future round. Print "Radiant" or "Dire".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const senate = data[0];

// Write your solution here.
// Senators act in order (looping), each optimally banning the next
// upcoming opponent. Use two queues of original indices (one per
// party); the smaller front index bans the other's front (which
// is discarded), and the survivor re-queues at index+n for a
// future round. Print "Radiant" or "Dire".

```

## Sample test cases

**Test 1**

Input:

```
RD
```

Expected output:

```
Radiant
```
**Test 2**

Input:

```
RDD
```

Expected output:

```
Dire
```

