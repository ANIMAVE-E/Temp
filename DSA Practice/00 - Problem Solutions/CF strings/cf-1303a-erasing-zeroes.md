# Erasing Zeroes

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: strings, implementation · Category: CF strings

> Finding the minimum number of zeros to erase so all ones in a binary string form one connected block.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1303a-erasing-zeroes  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1303a-erasing-zeroes

## Problem Statement

You are given a binary string made only of the characters 0 and 1. You want every 1 in the string to sit together as one connected block, with no 0 breaking it apart. You are allowed to erase 0 characters from the string, and you want to know the smallest number of 0's you need to erase to make all the 1's connected.

![Find the first and last 1, then erase every 0 that sits between them.](../images/cf-1303a-erasing-zeroes/1786229046411-379762929.png)

*Find the first and last 1, then erase every 0 that sits between them.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of 0's to erase so all remaining 1's form one connected block. |
| Input | An integer t, then t binary strings, one per line. |
| Output | For each string, print the minimum number of 0's to erase. |
| Constraints | t is between 1 and 100. Each string has length between 1 and 100. |
| Requirements | Only 0's can be erased, 1's are never removed. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Two pointer boundary scan to find the span that must become one block. |
| Difficulty | Beginner |
| Tags | Strings, Implementation |
| Interview Focus | Recognizing that only the 0's between the outermost 1's actually matter. |

---

## Understand the Problem

Since 1's can never be erased, the leftmost 1 and the rightmost 1 in the string are fixed in place forever. Every 1 in the string already lies somewhere between these two positions. So the only 0's that stand in the way of forming one connected block are the 0's that sit strictly between the first and the last 1. Zeros before the first 1 or after the last 1 do not break up the block of 1's, so they never need to be touched.

> **A Simple Way to Picture This**
> 
> Picture the 1's as pearls on a string, with 0's as gaps in between. The leftmost and rightmost pearls mark the two ends of the necklace you are building. Any gap between two pearls has to be closed, but the loose thread hanging off each end can stay exactly as it is.

---

## Understand with Examples

### Example: 010011

The first 1 is at index 1 and the last 1 is at index 4. Between these two positions the characters are 0, 0, 1, and among these there are two 0's. Erasing those two 0's turns the string into 0111, where all the 1's sit together. The answer is 2.

![The first and last 1 mark the block boundary, and the 0's between them must be erased.](../images/cf-1303a-erasing-zeroes/1786229049230-263558113.png)

*The first and last 1 mark the block boundary, and the 0's between them must be erased.*

### Example: 1111000

The first 1 is at index 0 and the last 1 is at index 3. Between these two positions there are no 0's at all, only 1's. The trailing 000 sits entirely after the last 1, so none of it needs to be erased. The answer is 0.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A string with no 1's at all needs zero erasures, since there is nothing to connect.  
>   
> Observation 2: The leftmost and rightmost 1 positions never move, since we only ever erase 0's.  
>   
> Observation 3: Only the 0's strictly between the leftmost and rightmost 1 stand in the way of one connected block.  
>   
> Observation 4: Every 0 outside that range can be left alone completely, erasing it would waste a move for nothing.

![Only the 0's strictly between the first and last 1 need to be erased.](../images/cf-1303a-erasing-zeroes/1786229052031-60403110.png)

*Only the 0's strictly between the first and last 1 need to be erased.*

This means the whole answer reduces to a simple count of 0's inside one fixed range.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible pair of boundary positions for where the final block of 1's could sit, and for each pair check that it actually contains every 1 in the string, then count how many 0's would need erasing inside that range.

### Step by step algorithm

- Try every pair of positions i and j, with i at or before j, as candidate block boundaries.
- Check that every 1 in the string lies within positions i through j.
- If it does, count how many 0's lie inside that same range.
- Keep the smallest such count across every valid pair of boundaries.

![Every possible pair of boundaries is tried, keeping the smallest zero count among the valid ones.](../images/cf-1303a-erasing-zeroes/1786229054164-137861145.png)

*Every possible pair of boundaries is tried, keeping the smallest zero count among the valid ones.*

**python**

```python
def solve_brute(s):
    n = len(s)
    ones = [i for i, c in enumerate(s) if c == "1"]
    if not ones:
        return 0
    best = n
    for i in range(n):
        for j in range(i, n):
            if all(i <= idx <= j for idx in ones):
                zeros_inside = sum(1 for k in range(i, j + 1) if s[k] == "0")
                best = min(best, zeros_inside)
    return best


def main():
    t = int(input())
    for _ in range(t):
        s = input().strip()
        print(solve_brute(s))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static int solve(String s) {
        int n = s.length();
        List<Integer> ones = new ArrayList<>();
        for (int i = 0; i < n; i++) if (s.charAt(i) == '1') ones.add(i);
        if (ones.isEmpty()) return 0;
        int best = n;
        for (int i = 0; i < n; i++) {
            for (int j = i; j < n; j++) {
                boolean allInside = true;
                for (int idx : ones) if (idx < i || idx > j) allInside = false;
                if (allInside) {
                    int zeros = 0;
                    for (int k = i; k <= j; k++) if (s.charAt(k) == '0') zeros++;
                    best = Math.min(best, zeros);
                }
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = Integer.parseInt(sc.nextLine().trim());
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            String s = sc.nextLine().trim();
            sb.append(solve(s)).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int solve(string& s) {
    int n = s.size();
    vector<int> ones;
    for (int i = 0; i < n; i++) if (s[i] == '1') ones.push_back(i);
    if (ones.empty()) return 0;
    int best = n;
    for (int i = 0; i < n; i++) {
        for (int j = i; j < n; j++) {
            bool allInside = true;
            for (int idx : ones) if (idx < i || idx > j) allInside = false;
            if (allInside) {
                int zeros = 0;
                for (int k = i; k <= j; k++) if (s[k] == '0') zeros++;
                best = min(best, zeros);
            }
        }
    }
    return best;
}

int main() {
    int t; cin >> t;
    while (t--) {
        string s; cin >> s;
        cout << solve(s) << "\n";
    }
    return 0;
}
```

### Why the code is written this way

- Trying every pair of boundaries directly mirrors the idea of choosing where the final block should live.
- Checking that all 1's fall inside a boundary pair before counting zeros avoids picking an invalid block.
- This repeats a huge amount of work, since almost every valid boundary pair contains the same fixed set of 1's.

---

## Analyze the Brute Force

This method is correct because it checks every possible placement of the block boundaries and always keeps the best valid one found.

> **Time and Space Complexity**
> 
> Time: O(n cubed) per string in the worst case, from O(n squared) boundary pairs each needing an O(n) validity and counting pass.  
> Space: O(n) for storing the positions of the 1's.

This comfortably fits the small constraints here, but it never needed to search at all, since the leftmost and rightmost 1 already fix the only boundary that matters.

---

## Optimize the Solution

The valid block boundaries are not really a search problem at all. Since 1's can never move, the smallest possible block is exactly the range from the first 1 to the last 1, and any wider range would only include more 0's to erase for no benefit.

- If the string has no 1's, the answer is 0.
- Otherwise find the index of the first 1 and the index of the last 1.
- Count how many 0's lie strictly between these two positions.
- That count is the final answer.

---

## Optimized Solution

### Dry run for 010011

The first 1 is at index 1, the last 1 is at index 4. Looking at the characters between these positions, index 2 and index 3, we find two 0's. So the answer is 2, matching the walkthrough above.

### Why This Works

Since the leftmost and rightmost 1 are fixed forever, the smallest possible connected block that could ever contain all the 1's is exactly the range between them. Any 0 in that range has to go, since it sits between two 1's that must eventually touch. Any 0 outside that range never gets in the way of connecting the 1's, so leaving it alone is always at least as good as erasing it.

![Locate the first and last 1 in one scan each, then count the 0's strictly between them.](../images/cf-1303a-erasing-zeroes/1786229056390-631692824.png)

*Locate the first and last 1 in one scan each, then count the 0's strictly between them.*

### Code walkthrough

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        s = input().strip()
        if "1" not in s:
            print(0)
            continue
        first = s.index("1")
        last = len(s) - 1 - s[::-1].index("1")
        print(s[first:last + 1].count("0"))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = Integer.parseInt(sc.nextLine().trim());
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            String s = sc.nextLine().trim();
            int first = s.indexOf('1');
            if (first == -1) {
                sb.append(0).append("\n");
                continue;
            }
            int last = s.lastIndexOf('1');
            int zeros = 0;
            for (int k = first; k <= last; k++) if (s.charAt(k) == '0') zeros++;
            sb.append(zeros).append("\n");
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
    int t; cin >> t;
    while (t--) {
        string s; cin >> s;
        int first = s.find('1');
        if (first == (int)string::npos) {
            cout << 0 << "\n";
            continue;
        }
        int last = s.rfind('1');
        int zeros = 0;
        for (int k = first; k <= last; k++) if (s[k] == '0') zeros++;
        cout << zeros << "\n";
    }
    return 0;
}
```

---

## Further Optimization (If Possible)

The optimized solution already does two single scans to find the first and last 1, then one more scan to count the zeros between them, all proportional to the string length. There is no way to answer this without at least looking at the characters between the two boundary 1's, so this is already the minimum work needed.

> **Why There Is Nothing Left to Squeeze**
> 
> Every character strictly between the first and last 1 has to be examined at least once to know whether it is a 0 that needs erasing, so a single linear pass is both necessary and sufficient.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search every boundary pair) | O(n cubed) | O(n) | Correct, but searches for a boundary that is already fixed by the first and last 1. |
| Optimized (first and last 1 directly) | O(n) | O(1) | The expected answer, uses the fact that 1 positions never move. |

---

## Key Takeaways

The core idea is realizing that positions you can never change, here the 1's, already pin down the exact boundaries of the answer, so no search over boundaries is needed.

### Common Mistakes

- Forgetting to handle a string with no 1's at all, which needs an answer of 0.
- Counting 0's across the whole string instead of only the range between the first and last 1.
- Mixing up index of the first occurrence and the last occurrence when the string has only one 1.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No 1's in the string | Answer is 0, there is nothing to connect. |
| Exactly one 1 in the string | Answer is 0, a single 1 is already connected to itself. |
| All characters are 1 | Answer is 0, they are already one block. |
| 1's already forming one block with 0's only outside it | Answer is 0, no erasing is needed. |

### Interview Tips

Say out loud early that erased characters are always 0's and 1's never move, that observation is what unlocks the fixed boundary idea. It shows you are reading the constraints carefully instead of jumping straight to a search.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid searching over boundaries, think about which positions in the string are actually fixed and cannot be erased.  
> If they say what if you could also erase some 1's, think about how the problem changes into choosing which 1's to keep.  
> If they say what about multiple test cases, think about making sure each string resets its own first and last index.

### Interview Follow up Questions

- How would the answer change if you were also allowed to erase a limited number of 1's?
- Can you solve this without ever building a substring, using only index arithmetic?
- What if the string contained a third character that also needed to be grouped separately?

### Pattern Connections

- Any problem where fixed anchor positions determine the true boundaries of a valid range.
- Counting characters inside a range problems, which often reduce to a single linear scan.
- Two pointer style problems that locate the first and last occurrence of a target value.

> **Complexity Summary**
> 
> The optimized solution runs in O(n) time and O(1) extra space per string, using two scans to find boundaries and one scan to count zeros.

---

## Final Summary

- Pattern: fixed boundary counting using positions that can never change.
- Core Idea: the first and last 1 fix the block boundaries, count 0's strictly between them.
- Time: O(n) for the optimized method. O(n cubed) for the brute force boundary search.
- Space: O(1) extra for the optimized method, O(n) for the brute force.
- Most Important Observation: 1's are never erased, so their leftmost and rightmost positions never move.
- Interview Difficulty: easy, a good example of spotting a fixed boundary instead of searching for one.
- One line memory trick: find the first and last 1, count the 0's trapped between them.

---

# Practice in the code editor

## Problem

You are given a string s. Each character is either 0 or 1.

You want all 1s in the string to form a contiguous subsegment. For example, if the string is 0, 1, 00111 or 01111100, then all 1s already form a contiguous subsegment, and if the string is 0101, 100001 or 11111111111101, this condition is not met.

You may erase some (possibly none) 0s from the string. You may not erase any 1s. What is the minimum number of 0s you have to erase?

If the string contains no 1 at all, or only one block of 1s, the answer is 0. Otherwise every 0 that lies between the first and the last 1 must be erased, and no other 0 needs to be.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each of the next t lines contains one string s made of the characters 0 and 1.

Output format: for each test case print one line with a single integer, the minimum number of 0s that have to be erased.

## Examples

**Example 1**

```
Input:  t = 3, s = ["010011","0","1111000"]
Output: [2,0,0]
```

Case 1: the 0s between the first 1 (position 2) and the last 1 (position 6) are at positions 3 and 4, so 2 zeros are erased and the string becomes 0111. Case 2: there are no 1s. Case 3: the 1s already form one block.
**Example 2**

```
Input:  t = 1, s = ["10001"]
Output: 3
```

All three 0s between the two 1s must be erased, giving 11.
**Example 3**

```
Input:  t = 2, s = ["1001001","000"]
Output: [4,0]
```

Case 1: four 0s lie between the first and the last 1. Case 2: there are no 1s, so nothing is erased.

## Constraints

- `1 <= t <= 100`
- `1 <= |s| <= 100`
- `Each character of s is 0 or 1`

## Hints

<details><summary>Hint 1</summary>

1's are never erased, so the leftmost and rightmost 1 never move.

</details>

<details><summary>Hint 2</summary>

Only the 0's strictly between the first and last 1 need to be removed.

</details>

<details><summary>Hint 3</summary>

A string with no 1's at all needs zero erasures.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t; cin >> t;
    while (t--) {
        string s; cin >> s;
        // Write your solution here.
        // Find the first and last '1', count '0's between them.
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
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            String s = sc.nextLine().trim();
            // Write your solution here.
            // Find the first and last '1', count '0's between them.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        s = input().strip()
        # Write your solution here.
        # Find the first and last '1', count '0's between them.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
for (let i = 1; i <= t; i++) {
  const s = lines[i];
  // Write your solution here.
  // Find the first and last '1', count '0's between them.
}

```

## Sample test cases

**Test 1**

Input:

```
3
010011
0
1111000
```

Expected output:

```
2
0
0
```

