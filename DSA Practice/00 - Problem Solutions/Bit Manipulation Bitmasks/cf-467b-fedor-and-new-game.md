# Fedor and New Game

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: bitmasks · Category: Bit Manipulation Bitmasks

> Count how many players could become Fedor's friend, using the exclusive or and popcount trick to measure how many soldier types two armies differ in.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-467b-fedor-and-new-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-467b-fedor-and-new-game

## Problem Statement

There are m plus 1 players and n types of soldiers, numbered 0 through n minus 1. Each player's army is described by a non-negative integer, where the j-th bit being set means the army includes soldiers of type j. Fedor is the last of the m plus 1 players. Two players can become friends if their armies differ in at most k soldier types, meaning the binary representations of their two numbers differ in at most k bit positions. Count how many of the first m players can become Fedor's friend.

![Two armies are compatible friends if their binary representations differ in at most k bit positions.](../images/cf-467b-fedor-and-new-game/1786260975739-571592113.png)

*Two armies are compatible friends if their binary representations differ in at most k bit positions.*

| Field | Detail |
|---|---|
| Problem Summary | Count how many of the first m players have an army whose binary representation differs from Fedor's in at most k bit positions. |
| Input | Three integers n, m, k, followed by m plus 1 integers describing each player's army, Fedor's being the last one. |
| Output | The number of players who could become Fedor's friend. |
| Constraints | n is up to 20, m is up to 1000, and k is between 1 and n. |
| Requirements | None beyond counting bit differences between each player and Fedor. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Hamming distance via XOR and popcount. |
| Difficulty | Beginner |
| Tags | Bitmasks |
| Interview Focus | Recognizing that the number of differing bit positions between two numbers is exactly the number of set bits in their exclusive or, a direct application of the exclusive or difference trick. |

---

## Understand the Problem

The number of soldier types where two armies differ is exactly the number of bit positions where the two binary representations disagree. Exclusive oring two numbers together produces a result with a 1 bit in exactly the positions where the two original numbers differed, and a 0 bit everywhere they agreed. Counting the 1 bits in that exclusive or result therefore directly counts how many types the two armies differ in.

> **A Simple Way to Picture This**
> 
> Picture two rows of light switches, one row for each player's army, one switch per soldier type. A switch is on if that soldier type is present. Comparing the two rows switch by switch and counting how many pairs disagree tells you exactly how different the two armies are, and exclusive oring the two numbers together is precisely this switch by switch disagreement check, done all at once.

---

## Understand with Examples

### Example: Fedor has army 17, comparing against army 8

Written in binary, 17 is 10001 and 8 is 01000. Exclusive oring these together gives 11001, which has 3 set bits. Since 3 exceeds the allowed difference of 1 in this test case, these two players cannot be friends.

![Exclusive oring the two army values reveals exactly which soldier types they disagree on.](../images/cf-467b-fedor-and-new-game/1786260977792-748857611.png)

*Exclusive oring the two army values reveals exactly which soldier types they disagree on.*

### Example: Fedor has army 4, comparing against army 3

Written in binary, 4 is 100 and 3 is 011. Exclusive oring these together gives 111, which has 3 set bits. Since the allowed difference in this test case is also 3, these two players can become friends, since 3 is not more than 3.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the number of soldier types two armies differ in is exactly the number of bit positions where their binary representations disagree.  
>   
> Observation 2: exclusive oring two numbers together produces exactly a 1 bit in every position where they disagree, and a 0 bit everywhere they agree.  
>   
> Observation 3: counting the 1 bits in this exclusive or result, a value known as its popcount, directly gives the number of differing soldier types between the two armies.  
>   
> Observation 4: checking every one of the first m players against Fedor this way, and counting how many have a popcount of at most k, answers the whole question.

![Counting the set bits in the exclusive or of two army values gives their exact difference count.](../images/cf-467b-fedor-and-new-game/1786260979365-893973045.png)

*Counting the set bits in the exclusive or of two army values gives their exact difference count.*

This turns the whole problem into computing one exclusive or and one bit count per player, comparing each against the allowed threshold k.

---

## Brute Force Solution

A direct way to solve this is to compare each player's army against Fedor's bit by bit, counting how many of the n positions disagree, without using exclusive or at all.

### Step by step algorithm

- For each of the first m players, compare their army against Fedor's army one bit position at a time.
- Count how many of the n bit positions have different values between the two armies.
- If this count is at most k, count this player as a potential friend.
- Report the total count of potential friends after checking every player.

![Comparing every bit position directly between two armies counts their differences just as correctly, but more slowly.](../images/cf-467b-fedor-and-new-game/1786260980973-564844904.png)

*Comparing every bit position directly between two armies counts their differences just as correctly, but more slowly.*

**python**

```python
def brute_force(n, xs, k):
    fedor = xs[-1]
    count = 0
    for x in xs[:-1]:
        diff = 0
        for bit in range(n):
            if ((x >> bit) & 1) != ((fedor >> bit) & 1):
                diff += 1
        if diff <= k:
            count += 1
    return count
```

**java**

```java
static int bruteForce(int n, int[] xs, int k) {
    int fedor = xs[xs.length - 1];
    int count = 0;
    for (int i = 0; i < xs.length - 1; i++) {
        int diff = 0;
        for (int bit = 0; bit < n; bit++) {
            if (((xs[i] >> bit) & 1) != ((fedor >> bit) & 1)) diff++;
        }
        if (diff <= k) count++;
    }
    return count;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<int>& xs, int k) {
    int fedor = xs.back();
    int count = 0;
    for (size_t i = 0; i + 1 < xs.size(); i++) {
        int diff = 0;
        for (int bit = 0; bit < n; bit++) {
            if (((xs[i] >> bit) & 1) != ((fedor >> bit) & 1)) diff++;
        }
        if (diff <= k) count++;
    }
    return count;
}
```

### Why the code is written this way

- Every one of the n bit positions is checked individually, mirroring the problem's own definition of differing soldier types directly.
- A running count tracks how many positions disagree for the current player being checked.
- A player is only counted as a potential friend once their full difference count is known and compared against k.

---

## Analyze the Brute Force

This method is correct, since it checks every bit position directly against the problem's own definition. It is also already quite fast, since n is at most 20 and m is at most 1000, giving a small, bounded total amount of work regardless of the specific input.

> **Time and Space Complexity**
> 
> Time: O(m times n), already fast given the small constraints.  
> Space: O(1) extra beyond the input values.

Even though this brute force is already fast enough, manually looping over every bit position is more work than necessary, since a single exclusive or operation combined with a built in bit counting function accomplishes the exact same comparison in one step.

---

## Optimize the Solution

For each player, exclusive or their army with Fedor's army, then count the set bits in the result directly, comparing that count against k.

- Read Fedor's army value, the last of the m plus 1 given values.
- For each of the first m players, exclusive or their army value with Fedor's army value.
- Count the number of set bits in this exclusive or result.
- If this count is at most k, count this player as a potential friend, and report the total after checking every player.

---

## Optimized Solution

### Dry run for n = 3, m = 3, k = 3, armies 1, 2, 3, 4

Fedor's army is 4. Exclusive oring 1 with 4 gives 5, which has 2 set bits, at most 3, so this player is a friend. Exclusive oring 2 with 4 gives 6, which has 2 set bits, also a friend. Exclusive oring 3 with 4 gives 7, which has 3 set bits, exactly at the limit, so also a friend. All 3 players qualify, matching the expected answer of 3.

### Why This Works

Exclusive or is defined so that each output bit is 1 exactly when the corresponding input bits differ, which is precisely the condition for a soldier type being present in one army but not the other. Counting these 1 bits, using a direct popcount operation, therefore gives the exact number of differing soldier types in a single step, without ever needing to inspect individual bit positions by hand.

![A single exclusive or plus a popcount replaces the entire bit by bit comparison loop.](../images/cf-467b-fedor-and-new-game/1786260982540-934502457.png)

*A single exclusive or plus a popcount replaces the entire bit by bit comparison loop.*

### Code walkthrough

**python**

```python
def solve(n, xs, k):
    fedor = xs[-1]
    count = 0
    for x in xs[:-1]:
        if bin(x ^ fedor).count("1") <= k:
            count += 1
    return count
```

**java**

```java
static int solve(int n, int[] xs, int k) {
    int fedor = xs[xs.length - 1];
    int count = 0;
    for (int i = 0; i < xs.length - 1; i++) {
        if (Integer.bitCount(xs[i] ^ fedor) <= k) count++;
    }
    return count;
}
```

**cpp**

```cpp
int solve(int n, vector<int>& xs, int k) {
    int fedor = xs.back();
    int count = 0;
    for (size_t i = 0; i + 1 < xs.size(); i++) {
        if (__builtin_popcount(xs[i] ^ fedor) <= k) count++;
    }
    return count;
}
```

---

## Further Optimization (If Possible)

Computing the exclusive or and counting its set bits already takes constant time per player, using hardware supported bit counting operations available in most languages. Checking all m players therefore already takes time proportional only to m, which is already the fastest possible approach, since every player must be checked at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the exclusive or and popcount trick is recognized, the entire comparison for each player collapses into two built in operations. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (compare bit by bit) | O(m times n) | O(1) extra | Correct and already fast, but more manual than necessary. |
| Optimized (XOR plus popcount) | O(m) using built in bit counting | O(1) extra | The expected answer, using hardware supported bit operations directly. |

---

## Key Takeaways

The core idea is that the number of differing bit positions between two numbers, known as their Hamming distance, is exactly the popcount of their exclusive or, turning a bit by bit comparison into two simple operations.

### Common Mistakes

- Manually looping over bit positions instead of using the direct exclusive or and popcount combination.
- Forgetting that Fedor is specifically the last of the m plus 1 given values, not the first.
- Using strictly less than instead of at most when comparing the difference count against k.
- Confusing the roles of m and n, mixing up the number of players with the number of soldier types.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals n | Every player qualifies as a potential friend, since no difference count can ever exceed n. |
| Fedor's army matches another player's army exactly | Their exclusive or is 0, with 0 set bits, always within any k. |
| Every player's army is completely different from Fedor's | Their popcount could reach as high as n, only qualifying if k is large enough. |
| m equals 1 | Only a single comparison against Fedor is needed. |

### Interview Tips

This problem is a clean, direct application of the Hamming distance via exclusive or and popcount trick, a pattern that appears throughout many bitmask problems. Recognizing this immediately, rather than manually comparing bit positions, shows fluency with one of the most commonly reused bitwise techniques.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if n were much larger, in the thousands or more, think about how popcount would still work efficiently using built in hardware instructions or precomputed bit count tables.  
>   
> If they say can you find the player with the smallest difference from Fedor, not just count those within k, think about tracking the minimum popcount seen while scanning through the players.  
>   
> If they say what if Fedor's own army could also change, think about how the comparisons would need to be recomputed for every different choice of Fedor's army.

### Interview Follow up Questions

- How would you find the single player with the smallest difference from Fedor, not just count all within k?
- What changes if n were much larger, requiring a more scalable popcount approach?
- Can you adapt this to find pairs of players, not just pairs involving Fedor specifically, that could be friends?
- How would you solve this if you needed to answer many different queries, each with a different k?

### Pattern Connections

- Hamming distance problems, where exclusive or combined with popcount directly counts differing bit positions.
- Bitmask comparison problems, where set membership per position is naturally represented and compared using single integers.
- Any problem involving comparing two fixed size binary representations for similarity or difference.

> **Complexity Summary**
> 
> The optimized method runs in O(m) time using built in bit counting operations, and O(1) extra space.

---

## Final Summary

- Pattern: Hamming distance via XOR and popcount.
- Core Idea: the number of differing soldier types between two armies equals the number of set bits in their exclusive or.
- Time: O(m) for the optimized method using built in popcount. O(m times n) for the brute force.
- Space: O(1) extra for both methods.
- Most Important Observation: exclusive or produces a 1 bit exactly where two numbers disagree, turning bit comparison into a single operation.
- Interview Difficulty: easy, a textbook example of the XOR plus popcount Hamming distance trick.
- One line memory trick: XOR the two armies, count the 1 bits, compare against k.

---

# Practice in the code editor

## Problem

Fedor plays the game "Call of Soldiers 3". The game has m + 1 players, numbered from 1 to m + 1, and n types of soldiers, numbered from 0 to n - 1.

Each player has an army, described by a non negative integer x_i. In the binary representation of x_i, if bit j equals 1, then the army of the i-th player contains soldiers of type j.

Fedor is the (m + 1)-th player. He thinks that two players can become friends if their armies differ in at most k types of soldiers, in other words, if the binary representations of their numbers differ in at most k bits. This is the number of set bits in x_i XOR x_(m+1).

Count how many of the other m players can become Fedor's friends.

Input format: the first line contains three integers n, m and k. Each of the next m + 1 lines contains one integer x_i, the army of the i-th player. The last of these numbers is Fedor's army.

Output format: print one integer, the number of Fedor's potential friends.

## Examples

**Example 1**

```
Input:  n = 7, m = 3, k = 1, armies = [8,5,111,17]
Output: 0
```

Fedor's army is 17 = 0010001 in binary. Compared with it, 8 = 0001000 differs in 3 bits, 5 = 0000101 in 2 bits and 111 = 1101111 in 6 bits. All differ in more than k = 1 bit, so the answer is 0.
**Example 2**

```
Input:  n = 3, m = 3, k = 3, armies = [1,2,3,4]
Output: 3
```

With n = 3 bits, two armies can differ in at most 3 bits, which is within k = 3. So all 3 other players can be Fedor's friends.

## Constraints

- `1 <= k <= n <= 20`
- `1 <= m <= 1000`
- `1 <= x_i <= 2^n - 1`

## Hints

<details><summary>Hint 1</summary>

The number of differing soldier types between two armies equals the number of differing bit positions between their values.

</details>

<details><summary>Hint 2</summary>

Exclusive or-ing two values produces a 1 bit exactly where they differ.

</details>

<details><summary>Hint 3</summary>

Count the set bits in that exclusive or result, and compare against k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m, k;
    cin >> n >> m >> k;
    vector<int> xs(m + 1);
    for (auto &x : xs) cin >> x;

    // Write your solution here.
    // XOR each of the first m players with Fedor's army, count set bits, compare to k.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt(), k = sc.nextInt();
        int[] xs = new int[m + 1];
        for (int i = 0; i <= m; i++) xs[i] = sc.nextInt();

        // Write your solution here.
        // XOR each of the first m players with Fedor's army, count set bits, compare to k.
    }
}

```

**python**

```python
def main():
    n, m, k = map(int, input().split())
    xs = [int(input()) for _ in range(m + 1)]

    # Write your solution here.
    # XOR each of the first m players with Fedor's army, count set bits, compare to k.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m, k] = lines[idx++].split(' ').map(Number);
const xs = [];
for (let i = 0; i <= m; i++) xs.push(parseInt(lines[idx++]));

// Write your solution here.
// XOR each of the first m players with Fedor's army, count set bits, compare to k.

```

## Sample test cases

**Test 1**

Input:

```
7 3 1
8
5
111
17
```

Expected output:

```
0
```
**Test 2**

Input:

```
3 3 3
1
2
3
4
```

Expected output:

```
3
```

