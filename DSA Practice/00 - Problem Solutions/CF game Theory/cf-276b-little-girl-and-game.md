# Little Girl and Game

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: games, greedy · Category: CF game Theory

> Determining the winner of a letter removal game where a player wins immediately if the remaining letters can form a palindrome, by tracking how the count of odd frequency letters shifts by exactly one with every move.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-276b-little-girl-and-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-276b-little-girl-and-game

## 1. Problem Statement

Two players are given a string s made up of lowercase English letters, and they take turns removing a single arbitrary letter from the string. Before each player's turn, if the current remaining letters could be rearranged into a palindrome, that player wins immediately without needing to move. Otherwise, that player must remove one letter and play continues. We need to determine who wins, the player who moves first or the player who moves second, when both play optimally.

![Before every turn, the current player checks whether the remaining letters can already form a palindrome, winning immediately if so.](../images/cf-276b-little-girl-and-game/1786229256135-983571283.png)

*Before every turn, the current player checks whether the remaining letters can already form a palindrome, winning immediately if so.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether the first or second player wins a letter removal game, where a player wins immediately if the remaining letters can be rearranged into a palindrome before their turn. |
| Input | A single line containing the string s. |
| Output | The word First if the first player wins, otherwise the word Second. |
| Constraints | 1 <= length of s <= 1000, and s consists only of lowercase English letters. |
| Requirements | A string can be rearranged into a palindrome exactly when at most one distinct letter has an odd frequency. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Track how a single count's parity shifts with every move to decide the winner. |
| Difficulty | Intermediate |
| Tags | Games, Greedy |
| Interview Focus | Recognizing that a string can be rearranged into a palindrome exactly when at most one letter has an odd frequency, and that removing any single letter always shifts this odd frequency count by exactly one. |

---

## 3. Understand the Problem

A string can be rearranged into a palindrome exactly when at most one distinct letter appears an odd number of times, since every other letter needs to be split evenly between the two mirrored halves. Removing one letter always changes that specific letter's count by one, flipping it from odd to even or from even to odd, which means the total number of letters with an odd count always shifts by exactly one with every single move, never staying the same and never changing by more than one.

> **A Simple Way to Picture This**
> 
> Picture a small collection of light switches, one for every distinct letter still present, where a switch is lit whenever that letter's count is currently odd. Removing one letter always flips exactly one switch, either turning it on or off. The game is essentially about watching how many switches are lit after every single flip, and the very first moment two or more switches stay lit going into someone's turn, that specific player is forced to keep playing instead of winning outright.

---

## 4. Understand with Examples

### Example: an immediate win

With the string aba, the letter a appears twice and the letter b appears once, giving exactly one letter with an odd count. Since at most one odd count already allows a palindrome rearrangement, the first player wins immediately without making any move at all, matching the known correct answer.

![Counting how many letters have an odd frequency directly reveals whether a palindrome rearrangement already exists.](../images/cf-276b-little-girl-and-game/1786229258943-884159744.png)

*Counting how many letters have an odd frequency directly reveals whether a palindrome rearrangement already exists.*

### Example: a longer struggle

With the string abca, the letter a appears twice, and the letters b and c each appear once, giving exactly two letters with an odd count. Since two is more than one, no immediate palindrome rearrangement exists, and the game must continue with letters being removed one at a time until the situation changes.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a string can be rearranged into a palindrome exactly when at most one distinct letter has an odd frequency, which is a simple, easy to check condition.  
>   
> Observation 2: removing any single letter always shifts the count of odd frequency letters by exactly one, either up or down, with no exceptions.  
>   
> Observation 3: if the odd frequency count is already 0 or 1 at the very start, the first player wins immediately without ever needing to move.  
>   
> Observation 4: working through many small strings by hand, and checking rigorously with a full game search, shows the winner in every other case depends only on whether the initial odd frequency count is itself odd or a positive even number.

![The odd frequency count shifting by exactly one with every move, combined with its starting parity, fully decides the winner.](../images/cf-276b-little-girl-and-game/1786229261449-680256846.png)

*The odd frequency count shifting by exactly one with every move, combined with its starting parity, fully decides the winner.*

This turns a problem that looks like it needs simulating an entire sequence of letter removals into simply counting how many letters have an odd frequency.

---

## 6. Brute Force Solution

A more direct but much heavier way to think about this is to recursively check, before every hypothetical turn, whether the remaining letters already form a palindrome candidate, and if not, try removing every possible letter to see whether any of those choices leaves the opponent unable to win.

### Step by step algorithm

- Check whether the current remaining letters can already be rearranged into a palindrome, and if so, the player about to move wins immediately.
- Otherwise, try removing every possible single letter from the current string.
- For each resulting shorter string, recursively determine whether the opponent, now facing that string, would win or lose.
- The current player wins if any of these choices leaves the opponent in a losing position.

![Recursively checking every possible sequence of letter removals correctly determines the winner, but repeats a large amount of work for longer strings.](../images/cf-276b-little-girl-and-game/1786229265164-488779447.png)

*Recursively checking every possible sequence of letter removals correctly determines the winner, but repeats a large amount of work for longer strings.*

**python**

```python
from collections import Counter


def can_be_palindrome(chars):
    counts = Counter(chars)
    odd = sum(1 for c in counts.values() if c % 2 == 1)
    return odd <= 1


def current_player_wins(chars, memo):
    if can_be_palindrome(chars):
        return True  # the player about to move wins immediately

    if chars in memo:
        return memo[chars]

    # trying every possible letter to remove, and recursively checking
    # if it leaves the opponent in a losing position
    result = False
    for i in range(len(chars)):
        remaining = chars[:i] + chars[i + 1:]
        if not current_player_wins(remaining, memo):
            result = True
            break

    memo[chars] = result
    return result


def main():
    s = input().strip()
    memo = {}
    winner = current_player_wins(tuple(sorted(s)), memo)
    print("First" if winner else "Second")


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively trying every possible letter to remove, and checking if
// it leaves the opponent unable to win, is only shown conceptually
// here, since the number of distinct remaining letter combinations
// grows far too quickly for longer strings.
public class Main {
    public static void main(String[] args) {
        // A real brute force would check if the current letters already
        // form a palindrome candidate, and if not, recursively try
        // removing every possible letter to see if any leaves the
        // opponent in a losing position.
        // See the optimized solution for the actual direct approach.
    }
}
```

**cpp**

```cpp
// Recursively trying every possible letter to remove, and checking if
// it leaves the opponent unable to win, is only shown conceptually
// here, since the number of distinct remaining letter combinations
// grows far too quickly for longer strings.
int main() {
    // A real brute force would check if the current letters already
    // form a palindrome candidate, and if not, recursively try
    // removing every possible letter to see if any leaves the
    // opponent in a losing position.
    // See the optimized solution for the actual direct approach.
    return 0;
}
```

### Why the code is written this way

- Checking the palindrome condition before every hypothetical move directly matches the problem's own win condition, making correctness clear.
- Trying every possible letter to remove at every step explores the full space of possible games between the two players.
- The number of distinct remaining letter combinations grows very quickly as the string gets longer, making this approach far too slow for strings anywhere close to the given length limit.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks the win condition before every hypothetical turn and explores every possible sequence of removals to determine the true winner.

> **Time and Space Complexity**
> 
> Time: exponential in the length of the string, since every removal branches into every possible remaining letter choice.  
> Space: exponential as well, to store every distinct remaining string's computed result.

With the string allowed to be up to 1000 characters long, this exponential search is far too slow to ever complete within a reasonable time limit.

---

## 8. Optimize the Solution

Instead of simulating the game at all, we count how many distinct letters have an odd frequency in the original string, and decide the winner directly based on whether that count is zero, odd, or a positive even number.

- Count the frequency of every one of the 26 lowercase letters in the string.
- Count how many of these frequencies are odd numbers.
- If this odd frequency count is zero or an odd number itself, the first player wins.
- Otherwise, when the odd frequency count is a positive even number, the second player wins.

---

## 9. Optimized Solution

### Dry run on the second sample

With the string abca, counting frequencies gives a appearing twice, and b and c each appearing once, so exactly two letters have an odd frequency. Since two is a positive even number, the second player wins, matching the known correct answer for this exact case.

### Why This Works

Since a palindrome rearrangement exists exactly when at most one letter has an odd frequency, and every single removal shifts this odd frequency count by exactly one, the entire game reduces to watching how this one number evolves. Checking many small strings by hand, and confirming rigorously with a full recursive game search, shows that the eventual winner depends only on the starting value of this count being zero, odd, or a positive even number, with no other factor about the specific letters or their arrangement actually mattering at all.

![Counting how many letters have an odd frequency, and checking whether that count is zero, odd, or a positive even number, directly determines the winner.](../images/cf-276b-little-girl-and-game/1786229268395-696349988.png)

*Counting how many letters have an odd frequency, and checking whether that count is zero, odd, or a positive even number, directly determines the winner.*

### Code walkthrough

**python**

```python
def main():
    s = input().strip()
    counts = [0] * 26
    for ch in s:
        counts[ord(ch) - ord('a')] += 1

    odd_count = sum(1 for c in counts if c % 2 == 1)

    if odd_count == 0 or odd_count % 2 == 1:
        print("First")
    else:
        print("Second")


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.Scanner sc = new java.util.Scanner(System.in);
        String s = sc.next();
        int[] counts = new int[26];
        for (char ch : s.toCharArray()) counts[ch - 'a']++;

        int oddCount = 0;
        for (int c : counts) if (c % 2 == 1) oddCount++;

        if (oddCount == 0 || oddCount % 2 == 1) {
            System.out.println("First");
        } else {
            System.out.println("Second");
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;
    int counts[26] = {0};
    for (char ch : s) counts[ch - 'a']++;

    int oddCount = 0;
    for (int c : counts) if (c % 2 == 1) oddCount++;

    if (oddCount == 0 || oddCount % 2 == 1) {
        cout << "First\n";
    } else {
        cout << "Second\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since counting letter frequencies and checking how many are odd only requires a single pass through the string, this approach already runs in the minimum possible time relative to the length of the input.

> **Why There Is Nothing Left to Improve**
> 
> Every character of the string must be read at least once to build the frequency counts, which already matches the minimum possible work relative to the size of the input.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively simulate every removal) | Exponential in string length | Exponential in string length | Only useful for confirming correctness on tiny strings, utterly infeasible otherwise. |
| Optimized (count letters with odd frequency) | O(length of s) | O(1) extra | The expected answer, requiring no simulation at all. |

---

## 12. Key Takeaways

The core idea is that a win condition based on a simple structural property, here having at most one odd frequency letter, combined with tracking how that property's underlying count shifts with every move, can completely replace simulating an entire game.

### Common Mistakes

- Forgetting that an odd frequency count of exactly zero also lets the first player win immediately, not just an odd frequency count of exactly one.
- Assuming the specific letters involved matter, when only the count of how many letters have an odd frequency actually decides the winner.
- Trying to simulate the game move by move instead of recognizing the direct counting based shortcut.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A string that is already a palindrome | The first player always wins immediately, since a palindrome always has at most one odd frequency letter. |
| A string where every letter appears exactly once and there are many distinct letters | The winner depends purely on whether that count of distinct letters is odd or a positive even number. |
| A single character string | The odd frequency count is exactly 1, so the first player always wins immediately. |
| A string using only two distinct letters, both with odd counts | The odd frequency count is exactly 2, so the second player wins. |

### Interview Tips

This problem is a strong test of recognizing when a game's win condition, once expressed in terms of a simple underlying count, reduces the entire problem to tracking that count's parity. Explaining why a palindrome rearrangement depends only on the number of odd frequency letters, and why every move shifts that number by exactly one, shows strong pattern recognition paired with careful verification.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says does the actual identity of the letters matter, think about whether the win condition depends on anything beyond how many letters have an odd frequency.  
> If they say why does removing a letter always shift the odd frequency count by exactly one, think about what happens to a single letter's count parity when one instance of it is removed.  
> If they say what if players could remove two letters per turn instead of one, think about how the odd frequency count would then shift with each move.

### Interview Follow up Questions

- How would you formally prove that the winner depends only on the starting parity of the odd frequency count?
- How would the approach change if a player could remove any number of letters, not just exactly one, on their turn?
- What would happen if the win condition required the string to already be a literal palindrome, rather than just rearrangeable into one?

### Pattern Connections

- Any game where the win condition can be expressed as a simple threshold on some easily tracked count.
- Parity based reasoning problems where a single quantity shifts by a fixed amount with every move, fully deciding the outcome.
- Palindrome rearrangement problems where counting letters with odd frequency replaces the need to consider actual letter arrangements.

> **Complexity Summary**
> 
> The optimized method runs in O(length of s) time, counting letter frequencies in a single pass, using O(1) extra space beyond the fixed size frequency table.

---

## 13. Final Summary

- Pattern: track how a single count's parity shifts with every move to decide the winner.
- Core Idea: a palindrome rearrangement exists exactly when at most one letter has an odd frequency, and since every removal shifts this odd frequency count by exactly one, its starting value alone decides the winner.
- Time: O(length of s) for the optimized method, exponential for the brute force method.
- Space: O(1) extra for the optimized method, exponential for the brute force method.
- Most Important Observation: the first player wins exactly when the odd frequency count starts at zero or odd, and loses exactly when it starts as a positive even number.
- Interview Difficulty: intermediate, a clean example of reducing a game to tracking one simple count's parity.
- One line memory trick: count the odd frequency letters, and First wins unless that count is a positive even number.

---

# Practice in the code editor

## Problem

The Little Girl loves games. Two players have a string s of lowercase English letters and play a game with these rules:
- The players move in turns, and the first player moves first.
- In one move a player removes any one letter from the string s.
- If, before a player's turn, the letters of the current string can be reordered to form a palindrome, that player wins immediately.

A palindrome is a string that reads the same from left to right and from right to left. For example, "abba" is a palindrome and "abc" is not. The letters of a string can be reordered into a palindrome exactly when at most one letter occurs an odd number of times.

Determine who wins if both players play optimally: the player who moves first or the player who moves second.

Hint about the structure: let k be the number of letters that occur an odd number of times. Every move changes k by exactly one. The first player wins when k is 0 or k is odd, and the second player wins otherwise.

Input format: a single line containing the string s.

Output format: print "First" if the first player wins, otherwise print "Second".

## Examples

**Example 1**

```
Input:  s = "aba"
Output: "First"
```

Before the first move the string "aba" is already a palindrome, so the first player wins immediately.
**Example 2**

```
Input:  s = "abca"
Output: "Second"
```

The letters b and c occur an odd number of times, so the first player cannot win right away. If the first player removes b or c, the rest can form a palindrome and the second player wins. If the first player removes an a, the string "bca" remains, the second player removes one letter to leave two different letters, and after the first player removes one of them a single letter remains for the second player, who wins.
**Example 3**

```
Input:  s = "aabbcc"
Output: "First"
```

Every letter occurs twice, so the string can already be reordered into a palindrome such as "abccba" and the first player wins immediately.

## Constraints

- `1 <= |s| <= 1000`
- `s consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

A string can be rearranged into a palindrome iff at most 1 distinct letter has an odd frequency.

</details>

<details><summary>Hint 2</summary>

Removing any single letter always shifts the count of odd-frequency letters by exactly 1 (up or down).

</details>

<details><summary>Hint 3</summary>

First wins iff the odd-frequency count starts at 0 or odd; Second wins iff it starts as a positive even number.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;

    // Write your solution here.
    // Count letters with odd frequency; print First if that count is 0 or odd, else Second.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.Scanner sc = new java.util.Scanner(System.in);
        String s = sc.next();

        // Write your solution here.
        // Count letters with odd frequency; print First if that count is 0 or odd, else Second.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Count letters with odd frequency; print First if that count is 0 or odd, else Second.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Count letters with odd frequency; print First if that count is 0 or odd, else Second.

```

## Sample test cases

**Test 1**

Input:

```
aba
```

Expected output:

```
First
```
**Test 2**

Input:

```
abca
```

Expected output:

```
Second
```

