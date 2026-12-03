# Anna and the Valentine's Day Gift

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: games, greedy, sortings, strings · Category: CF game Theory

> Determining the winner of a reversal versus concatenation game by recognizing it reduces to a turn order race over trailing zero counts, solved by sorting and alternately claiming entries.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1931e-anna-and-the-valentines-day-gift  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1931e-anna-and-the-valentines-day-gift

## 1. Problem Statement

Anna and Sasha play a game with a list of n integers, with Anna always moving first. On her turn, Anna picks any number in the list and reverses its digits, dropping any leading zeros that appear. On his turn, Sasha picks two different numbers, removes them, and inserts back their concatenation in either order, which shrinks the list by one. The game ends once only one number remains. Sasha wins if that final number is at least 10 raised to the power m, and Anna wins otherwise. We need to determine the winner under optimal play from both sides.

![Anna reverses numbers to strip trailing zeros, Sasha glues numbers together, and the final single number decides the winner.](../images/cf-1931e-anna-and-the-valentines-day-gift/1786228764515-361337428.png)

*Anna reverses numbers to strip trailing zeros, Sasha glues numbers together, and the final single number decides the winner.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the winner of a game where Anna reverses numbers and Sasha concatenates them, based on whether the final single number reaches a given digit threshold. |
| Input | First line has t. Each test case has n and m on one line, followed by the n list values on the next line. |
| Output | For each test case, print Sasha or Anna, whoever wins with optimal play. |
| Constraints | 1 <= t <= 10^4, 1 <= n <= 2 times 10^5, 0 <= m <= 2 times 10^6, 1 <= a_i <= 10^9, and the sum of n across all test cases is bounded by 2 times 10^5. |
| Requirements | Anna always moves first, and the game continues until exactly one number remains in the list. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Reduce the entire game to a race over which player secures which trailing zero counts first. |
| Difficulty | Advanced |
| Tags | Games, Greedy, Sortings, Strings |
| Interview Focus | Recognizing that the total digit count of the final number only ever decreases when trailing zeros get stripped by a reversal, and that this turns the entire game into a race to claim the largest trailing zero counts first. |

---

## 3. Understand the Problem

Concatenating two numbers never changes how many digits they contribute in total, it only merges them together. The only way the total digit count can ever shrink is if Anna reverses a number that currently ends in one or more zeros, since those zeros become leading digits after reversal and get silently dropped. This means the entire outcome of the game boils down to a race, Anna wants to strip as many trailing zeros as possible before they disappear from view, while Sasha wants to glue a zero ending number onto the front of another number as early as possible, burying those zeros safely in the middle where reversal can never reach them again.

> **A Simple Way to Picture This**
> 
> Picture several tickets, each with some number of gold stars on their trailing edge. Every round, one player gets to either collect all the gold stars off a ticket's edge, permanently removing them from the game, or glue two tickets together in a way that tucks one ticket's star studded edge safely into the middle of the combined ticket, where it can never be collected again. Since one player always gets to act first every single round, they get first pick of whichever ticket currently has the most stars still up for grabs.

---

## 4. Understand with Examples

### Example: stripping a valuable target

With the number 800 in the list, it has exactly two trailing zeros. If Anna reverses it before anyone glues it to anything, it becomes 8, permanently losing 2 digits worth of length. If instead Sasha glues 800 onto the front of another number first, those two zeros become buried in the middle of the resulting combined number, safe from ever being stripped away.

![Reversing a number strips its trailing zeros away entirely, while gluing it onto the front of another number buries those zeros permanently.](../images/cf-1931e-anna-and-the-valentines-day-gift/1786228778725-307591595.png)

*Reversing a number strips its trailing zeros away entirely, while gluing it onto the front of another number buries those zeros permanently.*

### Example: a race decided by turn order

Since Anna always moves before Sasha within the same round, she always gets first pick of whichever remaining number currently has the most trailing zeros still exposed. Sasha, moving right after her, can only protect the next most valuable target that round, since Anna has already claimed the best one for herself.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the total digit count of the eventual final number only ever decreases through Anna stripping trailing zeros, never through Sasha's concatenations, which always preserve total digit count.  
>   
> Observation 2: Sasha can permanently protect a number's trailing zeros by gluing it onto the front of another number, burying those zeros in the middle where they become internal digits forever.  
>   
> Observation 3: since Anna always moves first within every round, she always gets to claim whichever remaining number currently has the largest trailing zero count before Sasha has a chance to protect it that same round.  
>   
> Observation 4: sorting every number by its trailing zero count from largest to smallest, Anna ends up securing the 1st, 3rd, 5th, and so on largest counts, while Sasha successfully protects the rest, since they alternate claims starting with Anna.

![Sorting by trailing zero count and alternating claims, starting with Anna, exactly determines who secures which zeros.](../images/cf-1931e-anna-and-the-valentines-day-gift/1786228796927-570083785.png)

*Sorting by trailing zero count and alternating claims, starting with Anna, exactly determines who secures which zeros.*

This turns a problem that looks like it needs simulating an intricate sequence of reversals and concatenations into simply sorting a list of trailing zero counts and summing every other one.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to recursively simulate every possible sequence of reversals by Anna and every possible pair and gluing order chosen by Sasha, checking the final resulting number against the winning threshold at the very end.

### Step by step algorithm

- On Anna's turn, try reversing every possible remaining number in the list, one at a time.
- On Sasha's turn, try every possible pair of remaining numbers, and both possible orders of gluing them together.
- Recursively explore every resulting position until only one number remains in the list.
- Compare that final number against the winning threshold to determine the winner, and propagate this result back up through every possible choice made by both players.

![Recursively exploring every possible sequence of reversals and gluings eventually determines the true winner, but the number of reachable states explodes combinatorially.](../images/cf-1931e-anna-and-the-valentines-day-gift/1786228808312-573294846.png)

*Recursively exploring every possible sequence of reversals and gluings eventually determines the true winner, but the number of reachable states explodes combinatorially.*

**python**

```python
def trailing_zeros(x):
    s = str(x)
    count = 0
    for ch in reversed(s):
        if ch == '0':
            count += 1
        else:
            break
    return count


def reversed_value(x):
    return int(str(x)[::-1])


def exact_result(m, values):
    # trying every possible reversal, then every possible glued pair
    # and gluing order, at every single step, is correct but explodes
    # far too quickly to ever finish for more than a handful of numbers
    memo = {}

    def rec(state, anna_turn):
        state = tuple(sorted(state))
        if len(state) == 1:
            return state[0] >= 10 ** m
        key = (state, anna_turn)
        if key in memo:
            return memo[key]

        if anna_turn:
            outcomes = []
            for i in range(len(state)):
                new_state = list(state)
                new_state[i] = reversed_value(new_state[i])
                outcomes.append(rec(tuple(new_state), False))
            # Anna wants to avoid a Sasha win, so she succeeds if any
            # choice leads to an outcome where Sasha does NOT win
            result = any(not o for o in outcomes)
        else:
            outcomes = []
            n = len(state)
            for i in range(n):
                for j in range(n):
                    if i == j:
                        continue
                    rest = [state[k] for k in range(n) if k != i and k != j]
                    glued1 = int(str(state[i]) + str(state[j]))
                    glued2 = int(str(state[j]) + str(state[i]))
                    outcomes.append(rec(tuple(rest + [glued1]), True))
                    outcomes.append(rec(tuple(rest + [glued2]), True))
            result = any(outcomes)

        memo[key] = result
        return result

    return rec(tuple(values), True)


def main():
    n, m = map(int, input().split())
    values = list(map(int, input().split()))
    print("Sasha" if exact_result(m, values) else "Anna")


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively trying every possible reversal and every possible glued
// pair and gluing order, at every single step, is only shown
// conceptually here, since the number of reachable list states
// explodes combinatorially even for small n.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively explore every possible
        // sequence of Anna's reversals and Sasha's gluings, checking
        // the final number against the winning threshold.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Recursively trying every possible reversal and every possible glued
// pair and gluing order, at every single step, is only shown
// conceptually here, since the number of reachable list states
// explodes combinatorially even for small n.
int main() {
    // A real brute force would recursively explore every possible
    // sequence of Anna's reversals and Sasha's gluings, checking
    // the final number against the winning threshold.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every possible reversal and every possible gluing choice directly matches the actual rules of the game, making correctness obvious.
- The number of distinct reachable list states grows extremely quickly, since Sasha alone has many possible pairs and orderings to choose from at every one of his turns.
- This makes the recursive search completely impractical for anything beyond a tiny handful of numbers.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence of reversals and gluings from both players and determines the true optimal winner through exhaustive search.

> **Time and Space Complexity**
> 
> Time: astronomically large, since every one of Sasha's turns branches into every possible pair and ordering, compounding across every round.  
> Space: equally enormous, to store every distinct reachable list state's computed result.

With n allowed up to 200000, this combinatorial search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of lists.

---

## 8. Optimize the Solution

Instead of simulating the game at all, we compute the total digit count of every number, sort the numbers by their trailing zero count from largest to smallest, and let Anna and Sasha alternately claim entries from that sorted order, starting with Anna.

- Compute the total digit count across every number in the list, which represents the maximum possible final digit count before any stripping occurs.
- Compute the trailing zero count for every number, and sort these counts from largest to smallest.
- Sum every other value in this sorted list, starting from the very first, largest entry, representing the trailing zeros Anna successfully secures and strips away.
- Subtract this secured amount from the total digit count, and compare the result against m plus 1 to determine the winner.

---

## 9. Optimized Solution

### Dry run on the fourth sample

With the numbers 5000, 123, 30, and 4, and m equal to 5, the total digit count is 4 plus 3 plus 2 plus 1, which is 10. The trailing zero counts are 3, 0, 1, and 0, sorted from largest to smallest as 3, 1, 0, 0. Anna secures the 1st and 3rd entries in this sorted order, which are 3 and 0, summing to 3. Subtracting this from the total digit count gives 10 minus 3, which is 7, and since 7 is at least m plus 1, which is 6, Sasha wins, matching the known correct answer exactly.

### Why This Works

Since Anna always moves before Sasha within every single round, she always gets the very first opportunity to claim whichever remaining number currently offers the largest trailing zero count, permanently stripping it before Sasha can act. Sasha, moving right after her each round, can then only protect the next best remaining target by gluing it safely into the middle of another number. This alternating claiming pattern, always starting with Anna taking the current best option, is exactly captured by sorting every trailing zero count once and summing every other entry starting from the largest, giving the true optimal outcome for both players without ever needing to simulate the actual sequence of moves.

![Sorting trailing zero counts and alternately claiming them, starting with Anna, directly computes the true optimal final digit count.](../images/cf-1931e-anna-and-the-valentines-day-gift/1786228821751-419286689.png)

*Sorting trailing zero counts and alternately claiming them, starting with Anna, directly computes the true optimal final digit count.*

### Code walkthrough

**python**

```python
def trailing_zeros(x):
    s = str(x)
    count = 0
    for ch in reversed(s):
        if ch == '0':
            count += 1
        else:
            break
    return count


def main():
    t = int(input())
    for _ in range(t):
        n, m = map(int, input().split())
        a = list(map(int, input().split()))

        digit_total = sum(len(str(x)) for x in a)
        zero_counts = sorted((trailing_zeros(x) for x in a), reverse=True)

        # Anna secures the 1st, 3rd, 5th, ... largest zero counts,
        # since she always moves first within each round and can
        # always strip the biggest remaining threat before Sasha
        # gets a chance to bury it inside a bigger number
        secured_by_anna = sum(zero_counts[i] for i in range(0, n, 2))

        final_digits = digit_total - secured_by_anna
        print("Sasha" if final_digits >= m + 1 else "Anna")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static int trailingZeros(int x) {
        String s = Integer.toString(x);
        int count = 0;
        for (int i = s.length() - 1; i >= 0; i--) {
            if (s.charAt(i) == '0') count++;
            else break;
        }
        return count;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            long m = sc.nextLong();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            long digitTotal = 0;
            Integer[] zeroCounts = new Integer[n];
            for (int i = 0; i < n; i++) {
                digitTotal += Integer.toString(a[i]).length();
                zeroCounts[i] = trailingZeros(a[i]);
            }
            Arrays.sort(zeroCounts, Collections.reverseOrder());

            long securedByAnna = 0;
            for (int i = 0; i < n; i += 2) securedByAnna += zeroCounts[i];

            long finalDigits = digitTotal - securedByAnna;
            sb.append(finalDigits >= m + 1 ? "Sasha" : "Anna").append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int trailingZeros(int x) {
    string s = to_string(x);
    int count = 0;
    for (int i = (int)s.size() - 1; i >= 0; i--) {
        if (s[i] == '0') count++;
        else break;
    }
    return count;
}

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        long long m;
        cin >> n >> m;
        vector<int> a(n);
        for (auto& x : a) cin >> x;

        long long digitTotal = 0;
        vector<int> zeroCounts(n);
        for (int i = 0; i < n; i++) {
            digitTotal += to_string(a[i]).size();
            zeroCounts[i] = trailingZeros(a[i]);
        }
        sort(zeroCounts.rbegin(), zeroCounts.rend());

        long long securedByAnna = 0;
        for (int i = 0; i < n; i += 2) securedByAnna += zeroCounts[i];

        long long finalDigits = digitTotal - securedByAnna;
        cout << (finalDigits >= m + 1 ? "Sasha" : "Anna") << "\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since computing digit counts and trailing zero counts only requires a single pass through the numbers, and sorting the trailing zero counts is the only step with any real cost, this approach already runs in close to the minimum possible time relative to the size of the input.

> **Why There Is Nothing Left to Improve**
> 
> Every number must be read at least once to compute its digit count and trailing zero count, and sorting those trailing zero counts is already about as fast as any comparison based approach can achieve.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively simulate every reversal and gluing) | Astronomically large | Astronomically large | Only useful for confirming correctness on tiny lists, utterly infeasible otherwise. |
| Optimized (sort trailing zero counts, alternate claims) | O(n log n) | O(n) | The expected answer, dominated entirely by sorting the trailing zero counts. |

---

## 12. Key Takeaways

The core idea is that a complicated looking game involving reversals and concatenations can sometimes collapse entirely into a simple race over a single easily computed quantity, once the only real source of change, here trailing zeros, is correctly identified.

### Common Mistakes

- Forgetting that concatenation never actually changes the total digit count, and mistakenly trying to reason about digit changes from gluing itself.
- Overlooking that the winning threshold compares against a digit count of m plus 1, not m itself, since 10 raised to the power m has exactly m plus 1 digits.
- Assuming Sasha has no way to protect trailing zeros, instead of recognizing that gluing a zero ending number onto the front of another buries those zeros permanently.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single number in the list | Anna reverses it once, but since no concatenation is possible, only that number's own trailing zeros matter. |
| No number in the list has any trailing zeros | The total digit count never changes at all, and the winner is decided purely by comparing the original total against the threshold. |
| Every number ends in a large number of zeros | Anna secures roughly half of these large zero counts through the alternating claiming pattern. |
| A threshold m of zero | Sasha wins as long as the final number has at least one digit, which is always true for any positive integer. |

### Interview Tips

This problem is an excellent test of isolating the single true source of change in an otherwise complicated looking process, here recognizing that only trailing zero stripping ever alters the outcome. Explaining clearly why turn order alone determines who secures which trailing zero counts, and how this reduces to a simple sorted alternating claim, shows strong analytical reduction skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says does gluing numbers together ever change the total digit count, think carefully about what concatenation actually does to the digits involved.  
> If they say why does moving first matter so much here, think about what advantage always claiming the current best option first actually provides over a full game.  
> If they say what if Sasha could also reverse numbers, think about whether the clean separation between stripping and protecting zeros would still hold.

### Interview Follow up Questions

- How would you formally prove that Anna can always secure exactly the odd ranked trailing zero counts in the sorted order?
- How would the approach change if Sasha moved first instead of Anna?
- What would happen if leading zeros were also possible in the original numbers, instead of only ever appearing after a reversal?

### Pattern Connections

- Any game where the only real source of change reduces to a single easily quantified property, turning a complex process into a simple race.
- Alternating claim problems where sorting once and summing every other entry captures the optimal outcome for two competing players.
- Problems where one operation permanently locks in a value while another can undo it, creating a race decided purely by turn order.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting the trailing zero counts, with O(n) space to store the digit and trailing zero counts.

---

## 13. Final Summary

- Pattern: reduce the entire game to a race over which player secures which trailing zero counts first.
- Core Idea: the total digit count only ever shrinks through Anna stripping trailing zeros, and since she always moves first each round, sorting trailing zero counts and alternately claiming them, starting with Anna, gives the true optimal final digit count.
- Time: O(n log n) for the optimized method, astronomically large for the brute force method.
- Space: O(n) for the optimized method, astronomically large for the brute force method.
- Most Important Observation: concatenation never changes total digit count, so the entire game reduces to a turn order race over trailing zero counts alone.
- Interview Difficulty: advanced, a strong example of isolating the single true source of change in a seemingly complex adversarial process.
- One line memory trick: sort the trailing zero counts, and Anna keeps the odd ranked ones while Sasha protects the rest.

---

# Practice in the code editor

## Problem

Sasha gave Anna a list a of n integers for Valentine's Day. Anna does not need this list, so she suggests destroying it by playing a game. The players take turns, and Sasha lets Anna make the first move.

- On her turn Anna must choose one element a_i of the list and reverse the order of its digits. For example, 42 becomes 24 and 1580 becomes 851; leading zeros are removed. The number of elements in the list does not change.
- On his turn Sasha must take two different elements a_i and a_j out of the list, concatenate them in either order, and put the result back. For example, from 2007 and 19 he can make 200719 or 192007. The list becomes one element shorter.

Players cannot skip turns. The game ends when Sasha cannot make a move, that is, when after Anna's move exactly one number is left in the list. If that final number is at least 10^m, Sasha wins; otherwise Anna wins. In other words Sasha wins exactly when the final number has at least m + 1 digits.

Both players play optimally. Determine the winner.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains two integers n and m. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one line containing Sasha if Sasha wins and Anna if Anna wins, written exactly like that.

## Examples

**Example 1**

```
Input:  t = 9
n = 2, m = 2, a = [14, 2]
n = 3, m = 5, a = [9, 56, 1]
n = 4, m = 10, a = [1, 2007, 800, 1580]
n = 4, m = 5, a = [5000, 123, 30, 4]
n = 10, m = 10, a = [6, 4, 6, 2, 3, 1, 10, 9, 10, 7]
n = 1, m = 1, a = [6]
n = 1, m = 1, a = [10]
n = 8, m = 9, a = [1, 2, 9, 10, 10, 2, 10, 2]
n = 4, m = 5, a = [10, 10, 10, 10]
Output: Sasha
Anna
Anna
Sasha
Sasha
Anna
Anna
Anna
Sasha
```

Test 1: whatever Anna reverses (14 becomes 41, or 2 stays 2), the list still holds 3 digits in total and no number loses a digit, so Sasha concatenates the two numbers into a 3 digit number such as 412 or 241, which is at least 10^2 = 100. Sasha wins.
Test 6: the list is [6]. Anna reverses 6 into 6, Sasha has no move, and 6 < 10^1, so Anna wins.
Test 7: Anna reverses 10 into 1, which is less than 10, so Anna wins.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `0 <= m <= 2 * 10^6`
- `1 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Concatenation never changes total digit count; only Anna reversing a trailing-zero number strips those zeros permanently.

</details>

<details><summary>Hint 2</summary>

Sasha can protect a number's trailing zeros forever by gluing it onto the FRONT of another number, burying the zeros as internal digits.

</details>

<details><summary>Hint 3</summary>

Since Anna always moves first each round, sort trailing-zero counts descending; Anna secures indices 0,2,4,... (0-indexed). Subtract that sum from total digits and compare to m+1.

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
        long long m;
        cin >> n >> m;
        vector<int> a(n);
        for (auto& x : a) cin >> x;

        // Write your solution here.
        // Sort trailing-zero counts descending, sum every other one starting from index 0 (Anna's secured amount).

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
            long m = sc.nextLong();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
            // Sort trailing-zero counts descending, sum every other one starting from index 0 (Anna's secured amount).
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, m = map(int, input().split())
        a = list(map(int, input().split()))

        # Write your solution here.
        # Sort trailing-zero counts descending, sum every other one starting from index 0 (Anna's secured amount).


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
  const [n, m] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Sort trailing-zero counts descending, sum every other one starting from index 0 (Anna's secured amount).
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
9
2 2
14 2
3 5
9 56 1
4 10
1 2007 800 1580
4 5
5000 123 30 4
10 10
6 4 6 2 3 1 10 9 10 7
1 1
6
1 1
10
8 9
1 2 9 10 10 2 10 2
4 5
10 10 10 10
```

Expected output:

```
Sasha
Anna
Anna
Sasha
Sasha
Anna
Anna
Anna
Sasha
```

