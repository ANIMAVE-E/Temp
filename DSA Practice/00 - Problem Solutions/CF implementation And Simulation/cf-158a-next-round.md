# Next Round

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: implementation, sorting · Category: CF implementation And Simulation

> Reading a threshold directly from sorted input, instead of searching for it, plus a small exception for zero scores.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-158a-next-round  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-158a-next-round

## 1. Problem Statement

There are n participants in a contest, and their scores are given from highest to lowest. Normally, the top k participants advance to the next round. But if someone tied with the k-th place participant's score, they advance too, since it would be unfair to cut them out on a tie. There is one more rule, a participant with a score of zero never advances, no matter what. We need to count how many participants actually advance.

![Everyone whose score is at least the k-th place score advances, as long as their score is above zero.](../images/cf-158a-next-round/1786229261450-920851813.png)

*Everyone whose score is at least the k-th place score advances, as long as their score is above zero.*

| Field | Detail |
|---|---|
| Problem Summary | Given n scores sorted from highest to lowest, and a number k, count how many scores are at least the k-th score and greater than zero. |
| Input | Two integers n and k, then n scores on the next line, already sorted from highest to lowest. |
| Output | One integer, the number of participants who advance. |
| Constraints | n is between 1 and 50. k is between 1 and n. Each score is between 0 and 100. |
| Requirements | The scores are guaranteed to already be sorted from highest to lowest, no sorting is needed. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Threshold counting on an already sorted list. |
| Difficulty | Beginner |
| Tags | Implementation, Sorting |
| Interview Focus | Reading a threshold directly from a sorted position instead of searching for it, and remembering the extra zero score rule. |

---

## 3. Understand the Problem

Since the scores are already sorted from highest to lowest, the score in position k, counting from 1, tells us exactly the cutoff for advancing. Anyone with a score equal to or higher than that cutoff advances, as long as their score is not zero. Because the list is sorted, everyone tied with the k-th place score sits right next to each other in the list, so counting them is straightforward.

> **A Simple Way to Picture This**
> 
> Picture a leaderboard already sorted from first place down. Draw a line right at the k-th name. Everyone at or above that line advances, and anyone tied with the name right at the line also gets pulled in, unless the line happens to sit on a score of zero, in which case nobody there advances at all.

---

## 4. Understand with Examples

### Example: scores 10 9 8 7 7 7 5 5, k = 5

The 5th score, counting from 1, is 7. Every score that is 7 or higher advances: 10, 9, 8, and all three 7s. That is 6 participants in total.

![The threshold is the 5th score, 7, and 6 participants meet or beat it.](../images/cf-158a-next-round/1786229265164-149583752.png)

*The threshold is the 5th score, 7, and 6 participants meet or beat it.*

### Example: scores 0 0 0 0, k = 2

The 2nd score is 0. Even though every score is at least 0, none of them are greater than 0, so nobody advances at all. The answer is 0.

![When the threshold itself is zero, nobody advances, since a score of zero never counts.](../images/cf-158a-next-round/1786229268569-141592997.png)

*When the threshold itself is zero, nobody advances, since a score of zero never counts.*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Because the scores are already sorted from highest to lowest, the k-th score directly tells us the cutoff, no searching is needed to find it.  
>   
> Observation 2: Anyone tied with that cutoff score is automatically included just by comparing every score to the cutoff, we do not need to search for ties separately.  
>   
> Observation 3: A score of exactly zero is a special case that always fails, even if the cutoff itself happens to be zero.  
>   
> Observation 4: So the whole task is reading one value from the sorted list, then counting how many scores meet or beat it while also being positive.

![Read the threshold directly from position k, then count scores meeting or beating it while also being positive.](../images/cf-158a-next-round/1786229273053-477178573.png)

*Read the threshold directly from position k, then count scores meeting or beating it while also being positive.*

This means we never need to search for the cutoff, the sorted order already hands it to us directly.

---

## 6. Brute Force Solution

A more roundabout way to find the cutoff score is to try every possible score value from the highest possible down to the lowest, and check how many participants would qualify at each one, stopping once we find a value that at least k participants meet.

### Step by step algorithm

- Try every possible score value from 100 down to 1.
- For each candidate value, count how many participants have a score at or above it.
- The first candidate where that count reaches k or more is the true threshold.
- Once the threshold is found, count how many scores are at or above it and also greater than zero.

![Every possible score value is tried until one is found where at least k participants qualify.](../images/cf-158a-next-round/1786229276257-420506628.png)

*Every possible score value is tried until one is found where at least k participants qualify.*

**python**

```python
def main():
    n, k = map(int, input().split())
    scores = list(map(int, input().split()))

    # search for the threshold by trying every possible score value,
    # from the highest possible down to the lowest
    threshold = 0
    for candidate in range(100, 0, -1):
        count_at_or_above = 0
        for s in scores:
            if s >= candidate:
                count_at_or_above += 1
        if count_at_or_above >= k:
            threshold = candidate
            break

    count = 0
    for s in scores:
        if s >= threshold and s > 0:
            count += 1
    print(count)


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
        int k = sc.nextInt();
        int[] scores = new int[n];
        for (int i = 0; i < n; i++) scores[i] = sc.nextInt();

        int threshold = 0;
        for (int candidate = 100; candidate >= 1; candidate--) {
            int countAtOrAbove = 0;
            for (int s : scores) {
                if (s >= candidate) countAtOrAbove++;
            }
            if (countAtOrAbove >= k) {
                threshold = candidate;
                break;
            }
        }

        int count = 0;
        for (int s : scores) {
            if (s >= threshold && s > 0) count++;
        }
        System.out.println(count);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> scores(n);
    for (int i = 0; i < n; i++) cin >> scores[i];

    int threshold = 0;
    for (int candidate = 100; candidate >= 1; candidate--) {
        int countAtOrAbove = 0;
        for (int s : scores) {
            if (s >= candidate) countAtOrAbove++;
        }
        if (countAtOrAbove >= k) {
            threshold = candidate;
            break;
        }
    }

    int count = 0;
    for (int s : scores) {
        if (s >= threshold && s > 0) count++;
    }
    cout << count << "\n";
    return 0;
}
```

### Why the code is written this way

- Trying candidates from the highest score downward guarantees the very first one that qualifies is the true, highest possible threshold.
- Recomputing the count for every candidate is repeated work, since the scores are already sorted and do not need to be rescanned this many times.
- The final counting step still needs to check for a positive score even after the threshold is found.

---

## 7. Analyze the Brute Force

This method is correct, since it tries every possible cutoff value and stops as soon as one actually satisfies the at least k participants requirement.

> **Time and Space Complexity**
> 
> Time: O(100 times n), since every one of up to 100 candidate score values triggers a full scan of the scores.  
> Space: O(1) extra, beyond the score list itself.

This is still fast given the small constraints here, but it repeats work that the sorted order of the input already makes unnecessary, since the answer is sitting directly at position k.

---

## 8. Optimize the Solution

Since the scores are already sorted from highest to lowest, the score at position k, counting from 1, is exactly the threshold we were searching for. No candidate values need to be tried at all.

- Read the score sitting at position k in the sorted list, that is the threshold.
- Count every score that is at least the threshold and also greater than zero.
- Print that count.

---

## 9. Optimized Solution

### Dry run for scores 10 9 8 7 7 7 5 5, k = 5

Position 5 in the sorted list holds the value 7, so the threshold is 7 directly, no searching needed. Counting scores at or above 7 that are also positive gives 10, 9, 8, 7, 7, 7, which is 6, matching what we found by hand.

### Why This Works

Because the input is guaranteed to already be sorted from highest to lowest, the k-th position in that order is by definition the k-th highest score, exactly the cutoff the problem describes. There is no need to search for it, the sorted order already places it exactly where we need it.

![The threshold is read directly from position k in the already sorted list.](../images/cf-158a-next-round/1786229279867-372723504.png)

*The threshold is read directly from position k in the already sorted list.*

### Code walkthrough

**python**

```python
def main():
    n, k = map(int, input().split())
    scores = list(map(int, input().split()))

    threshold = scores[k - 1]
    count = 0
    for s in scores:
        if s >= threshold and s > 0:
            count += 1
    print(count)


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
        int k = sc.nextInt();
        int[] scores = new int[n];
        for (int i = 0; i < n; i++) scores[i] = sc.nextInt();

        int threshold = scores[k - 1];
        int count = 0;
        for (int s : scores) {
            if (s >= threshold && s > 0) count++;
        }
        System.out.println(count);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> scores(n);
    for (int i = 0; i < n; i++) cin >> scores[i];

    int threshold = scores[k - 1];
    int count = 0;
    for (int s : scores) {
        if (s >= threshold && s > 0) count++;
    }
    cout << count << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already reads the threshold in a single step and counts in a single pass, so there is no algorithm work left to remove. Since n is at most 50, both methods run essentially instantly, but only the optimized version actually takes advantage of the input already being sorted.

> **Why There Is Only One Real Rule Here**
> 
> This problem has exactly one threshold and one extra positivity condition. There is nothing left to combine or simplify further, once the threshold is read directly instead of searched for.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search for the threshold) | O(100 times n) | O(1) | Correct, but ignores that the sorted input already reveals the threshold directly. |
| Optimized (read threshold at position k) | O(n) | O(1) | The expected answer, taking direct advantage of the sorted input. |

---

## 12. Key Takeaways

The core idea is noticing that sorted input often hands you an answer directly, without needing to search for it, here the threshold is simply the score at position k.

### Common Mistakes

- Forgetting the extra rule that a score of zero never advances, even if it happens to equal the threshold.
- Using an off by one index when reading position k from a zero indexed list.
- Re-sorting the scores unnecessarily, when the problem already guarantees they are sorted from highest to lowest.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k = n, everyone qualifies by rank | The threshold becomes the lowest score in the list, still filtered by the positive score rule. |
| All scores are zero | No one advances, regardless of k, since zero scores never count. |
| No ties at the threshold | Exactly k participants advance, no extras. |
| Several participants tied at the threshold | All of them advance, more than k participants in total. |

### Interview Tips

This problem rewards noticing that sorted input can often be read directly instead of searched. Mentioning the positive score exception up front, before writing any code, shows careful reading of the full rule, not just the headline version of it.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid searching for the threshold, think about reading it directly from the sorted position k.  
> If they say what if the input were not already sorted, think about sorting it first, which adds an O(n log n) step before the same logic applies.  
> If they say what if the zero score rule did not exist, think about how the solution simplifies to just the threshold comparison alone.

### Interview Follow up Questions

- What would you need to change if the input scores were not guaranteed to be sorted?
- How would the answer change if ties at the threshold were not allowed to advance?
- Can you solve this without ever explicitly finding the threshold value?

### Pattern Connections

- Any cutoff or ranking problem where sorted input reveals the answer at a fixed position, without needing a search.
- Threshold counting problems in general, comparing every element in a list to a single reference value.
- Problems with one main rule plus a small exception, which needs to be checked alongside the main condition, not instead of it.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, a single pass once the threshold is read directly from the sorted input.

---

## 13. Final Summary

- Pattern: threshold counting using a value read directly from sorted input.
- Core Idea: the score at position k in the sorted list is the cutoff, count every score meeting or beating it while also being positive.
- Time: O(n) for the optimized method. O(100 times n) for the brute force search over candidate thresholds.
- Space: O(1) extra for both methods.
- Most Important Observation: a score of exactly zero never advances, even if it happens to be the threshold itself.
- Interview Difficulty: easy, a clean example of using sorted input directly instead of searching unnecessarily.
- One line memory trick: read the k-th score as the cutoff, count everyone at or above it who also scored above zero.

---

# Practice in the code editor

## Problem

Contestant who earns a score equal to or greater than the k-th place finisher's score will advance to the next round, as long as the contestant earns a positive score... (an excerpt from the contest rules).

A total of n participants took part in the contest (n >= k), and you already know their scores, listed from the highest to the lowest. Calculate how many participants will advance to the next round.

A participant advances if and only if both conditions hold:
- their score is greater than or equal to the score of the participant in k-th place;
- their score is positive (strictly greater than 0).

Because ties with the k-th place score also advance, the number of advancing participants can be larger than k. Because a zero score never advances, it can also be smaller than k.

Input format: The first line contains two integers n and k. The second line contains n integers a_1, a_2, ..., a_n, where a_i is the score of the participant in i-th place, given in non-increasing order.

Output format: Print one integer, the number of participants who advance to the next round.

## Examples

**Example 1**

```
Input:  n = 8, k = 5, scores = [10,9,8,7,7,7,5,5]
Output: 6
```

The 5th place score is 7. The participants with scores 10, 9, 8, 7, 7 and 7 have at least 7 and a positive score, so 6 advance.
**Example 2**

```
Input:  n = 4, k = 2, scores = [0,0,0,0]
Output: 0
```

Everyone scored 0, and a participant with a score of zero never advances, so the answer is 0.
**Example 3**

```
Input:  n = 5, k = 5, scores = [5,4,3,2,1]
Output: 5
```

The 5th place score is 1, so all five participants have a score of at least 1, and all are positive. All 5 advance.

## Constraints

- `1 <= k <= n <= 50`
- `0 <= a_i <= 100`
- `a_1 >= a_2 >= ... >= a_n`

## Hints

<details><summary>Hint 1</summary>

Since the scores are already sorted, the score at position k directly gives you the cutoff.

</details>

<details><summary>Hint 2</summary>

Count every score that is at least the cutoff.

</details>

<details><summary>Hint 3</summary>

Remember the extra rule: a score of exactly zero never advances, even if the cutoff itself is zero.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> scores(n);
    for (int i = 0; i < n; i++) cin >> scores[i];

    // Write your solution here.
    // Count how many scores are at least scores[k-1] and also greater than 0.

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
        int k = sc.nextInt();
        int[] scores = new int[n];
        for (int i = 0; i < n; i++) scores[i] = sc.nextInt();

        // Write your solution here.
        // Count how many scores are at least scores[k-1] and also greater than 0.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    scores = list(map(int, input().split()))

    # Write your solution here.
    # Count how many scores are at least scores[k-1] and also greater than 0.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = lines[0].split(' ').map(Number);
const scores = lines[1].split(' ').map(Number);

// Write your solution here.
// Count how many scores are at least scores[k-1] and also greater than 0.

```

## Sample test cases

**Test 1**

Input:

```
8 5
10 9 8 7 7 7 5 5
```

Expected output:

```
6
```
**Test 2**

Input:

```
4 2
0 0 0 0
```

Expected output:

```
0
```

