# Ransom Note

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: hash-table, strings · Category: Hash Tables

> Brute force to optimized: searching and removing letters versus counting once and subtracting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/ransom-note  
Code editor: https://algorithmxlr8.io/solve-dsa/ransom-note

## 1. Problem Statement

Given two strings **ransomNote** and **magazine**, return true if ransomNote can be constructed entirely using letters cut out from magazine, where each letter in magazine can only be used once.

![](../images/ransom-note/1784884760550-69756769.png)

*Count magazine's letters once, then subtract while scanning ransomNote*

| Aspect | Detail |
|---|---|
| Input | ransomNote and magazine, two strings of lowercase English letters |
| Output | true if ransomNote can be built entirely from magazine's letters, each used at most once, false otherwise |
| Goal | Check this efficiently, without repeatedly searching through magazine's remaining letters |
| Constraints | 1 <= ransomNote.length, magazine.length <= 100000, both consist of lowercase English letters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Each letter in magazine can only be used once | Frequency counting: track how many of each letter are available, not just whether it exists |
| A fixed alphabet of lowercase English letters | A 26-element array works as well as, and slightly faster than, a hash map |
| Need to check availability while consuming letters | Count once, then decrement while scanning, failing immediately on a missing letter |

---

## 3. Understand the Problem

Given two strings **ransomNote** and **magazine**, return true if ransomNote can be constructed entirely using letters cut out from magazine, where each letter in magazine can only be used once.

> **Analogy: Cutting Letters Out of a Magazine to Spell a Message**
> 
> Like the classic ransom note trope of cutting individual letters out of a magazine to spell a message, where every letter used must physically come from somewhere in the magazine, and once a letter is cut out, it cannot be reused for a second spot.

![](../images/ransom-note/1784728137582-40681547.png)

*Every letter needed in the note must be available in the magazine, without reusing any letter twice*

---

## 4. Understand with Examples

### Example: ransomNote = "a", magazine = "b"

| Step | Result | Why |
|---|---|---|
| The magazine has no letter "a" at all | the note cannot be built | Every letter used in ransomNote must physically be available in magazine; "a" simply is not present |
| Answer | false | At least one required letter is completely unavailable |

### Example: ransomNote = "aa", magazine = "aab"

| Step | Result | Why |
|---|---|---|
| The magazine has exactly two "a" letters available | enough to build the note | ransomNote needs exactly two "a" letters, and magazine supplies exactly that many |
| Answer | true | Every letter ransomNote needs is available in sufficient quantity |

### Edge case: ransomNote = "aa", magazine = "ab"

The magazine only has one "a" available, but the note needs two, so the answer is **false**.

---

## 5. How Should We Think?

Before searching through magazine for each letter, notice that the real question being asked, over and over, is always the same shape: "is there still one more of this specific letter available", which is a counting question, not a searching question.

> 💡 **Building the Intuition**
> 
> Observation 1: Whether ransomNote can be built depends entirely on quantities, how many of each letter magazine offers versus how many of each letter ransomNote needs, never on the order the letters appear in.  
>   
> Observation 2: Searching through a live, shrinking copy of magazine for each character of ransomNote answers the right question, but does it the slow way, by scanning instead of by direct lookup.  
>   
> Observation 3: If the count of every letter in magazine is tallied once up front, then checking whether ransomNote can be built becomes simply subtracting 1 from the relevant count for every character of ransomNote and checking that no count would ever need to go below 0.  
>   
> Observation 4: Since only lowercase English letters are involved, a plain 26 element array indexed by letter is enough to hold every count, no hash map overhead required.  
>   
> Whenever a problem is really about "do I have enough of each item," count everything once up front, then consume from those counts directly, instead of repeatedly searching a shrinking collection.

This is one of the most common hash-table (or fixed-array) patterns in interviews: precompute frequencies once, then answer many consumption or comparison questions against those frequencies in constant time each.

---

## 6. Brute Force Solution

For every character needed in ransomNote, search through a working copy of the magazine's letters to find and remove one matching letter.

### Step by step algorithm

- Convert magazine into a mutable list of letters.
- For every character in ransomNote, search that list for a matching letter and remove it if found.
- If any character cannot be found, the note cannot be built.

**python**

```python
def can_construct(ransom_note, magazine):
    available = list(magazine)
    for ch in ransom_note:
        if ch in available:
            available.remove(ch)                                   # search and remove one matching letter
        else:
            return False
    return True


if __name__ == "__main__":
    print(can_construct("aa", "aab"))
```

**java**

```java
import java.util.*;

public class Main {
    boolean canConstruct(String ransomNote, String magazine) {
        List<Character> available = new ArrayList<>();
        for (char ch : magazine.toCharArray()) available.add(ch);
        for (char ch : ransomNote.toCharArray()) {
            if (available.contains(ch)) {
                available.remove((Character) ch);                          // search and remove one matching letter
            } else {
                return false;
            }
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.canConstruct("aa", "aab"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool canConstruct(string ransomNote, string magazine) {
    vector<char> available(magazine.begin(), magazine.end());
    for (char ch : ransomNote) {
        auto it = find(available.begin(), available.end(), ch);
        if (it != available.end()) {
            available.erase(it);                                          // search and remove one matching letter
        } else {
            return false;
        }
    }
    return true;
}

int main() {
    cout << (canConstruct("aa", "aab") ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- magazine is converted into a mutable list, ArrayList, or vector up front, since the original string type in each language does not support efficient in-place removal of a single matched character.
- available.remove(ch) removes only one matching occurrence, not every occurrence, since only one instance of a letter should be consumed per character of ransomNote.
- The function returns false immediately the moment any character of ransomNote cannot be found, rather than finishing the scan first, since no later successful match can undo an already-missing letter.

---

## 7. Analyze the Brute Force

Every letter needed by ransomNote is matched against an actually available letter in magazine, removed once used, so this correctly enforces the "used only once" rule.

> **Time and Space Complexity**
> 
> **Time:** O(n times m), searching and removing from the available list for every character of ransomNote.  
> **Space:** O(m), for the mutable copy of magazine's letters.

**Limitation:** searching linearly through the remaining letters for every single character of ransomNote is far slower than necessary, when the total count of each letter available could instead be tracked directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force's real cost is repeating the same kind of search, "find one instance of this letter among what remains", once per character of ransomNote, and each search scans through however many letters are still left in the shrinking magazine copy. But nothing about that search actually needs the letters' positions or order, only how many of each are left. Precomputing the total count of every letter in magazine once replaces every one of those repeated scans with a single array lookup and decrement. The only extra care needed is checking that a count does not go negative, which is exactly the moment a letter has been fully used up, matching the point where the brute force's search would have failed to find anything left.

Count how many times each letter appears in magazine using a fixed size array or hash map. Then, for every character needed in ransomNote, decrement its available count; if any count would go negative, the note cannot be built.

---

## 9. Optimized Solution

Count every letter in magazine once, then subtract counts while scanning ransomNote.

### Dry run for ransomNote = "aa", magazine = "aab"

| Step | Result | Why |
|---|---|---|
| Count magazine letters | a: 2, b: 1 | Tallying once up front captures exactly how many of each letter is available before any consumption happens |
| Subtract for the first "a" in ransomNote | a: 1 | One instance of "a" has now been used, leaving one fewer available for the rest of ransomNote |
| Subtract for the second "a" in ransomNote | a: 0, still valid | The count reaching exactly 0, not going negative, means this letter was used exactly as many times as it was available |
| Every character of ransomNote was covered without going negative | true | No letter was ever needed more times than it was available, so ransomNote can be fully constructed |

![](../images/ransom-note/1784728140445-845199110.png)

*Optimized: count magazine letters once, then subtract as ransomNote is scanned*

**python**

```python
def can_construct(ransom_note, magazine):
    counts = {}
    for ch in magazine:
        counts[ch] = counts.get(ch, 0) + 1                        # tally every letter available in magazine
    for ch in ransom_note:
        if counts.get(ch, 0) == 0:
            return False
        counts[ch] -= 1                                              # use up one instance of this letter
    return True


if __name__ == "__main__":
    print(can_construct("aa", "aab"))
```

**java**

```java
import java.util.*;

public class Main {
    boolean canConstruct(String ransomNote, String magazine) {
        int[] counts = new int[26];
        for (char ch : magazine.toCharArray()) counts[ch - 'a']++;         // tally every letter available in magazine
        for (char ch : ransomNote.toCharArray()) {
            if (counts[ch - 'a'] == 0) return false;
            counts[ch - 'a']--;                                              // use up one instance of this letter
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.canConstruct("aa", "aab"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool canConstruct(string ransomNote, string magazine) {
    int counts[26] = {0};
    for (char ch : magazine) counts[ch - 'a']++;                          // tally every letter available in magazine
    for (char ch : ransomNote) {
        if (counts[ch - 'a'] == 0) return false;
        counts[ch - 'a']--;                                                // use up one instance of this letter
    }
    return true;
}

int main() {
    cout << (canConstruct("aa", "aab") ? "true" : "false") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n plus m), one pass over each string.  
> **Space:** O(1), since the alphabet is fixed size.

### Why This Works

Counting every letter in magazine once captures the exact total supply of each letter, and decrementing that count once per matching character in ransomNote precisely simulates "using up" one physical letter, since each decrement corresponds to consuming exactly one occurrence. A count reaching exactly 0 exactly matches supply meeting demand exactly; a count that would go negative means ransomNote demanded one more of that letter than magazine could ever supply, which is exactly when the answer must be false.

| Situation for a given letter | Meaning |
|---|---|
| Count is greater than 0 when needed | Enough of this letter remains; consume one and continue |
| Count is already 0 when needed | This letter is fully exhausted; ransomNote cannot be built |

### Code walkthrough

- counts[ch - 'a'] (or the dict/hash-map equivalent) maps each lowercase letter directly to its own slot, since 'a' through 'z' map cleanly onto indices 0 through 25.
- The first loop tallies magazine's letters completely before the second loop begins, so every count reflects magazine's full, true supply before any of it is consumed.
- Checking whether a letter's count is already 0 happens before decrementing, so a letter's count is never allowed to go below 0.
- The second loop's decrement happens only after confirming availability, keeping the counts array an accurate "remaining supply" at every step.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (search and remove) | O(n times m) | O(m) | Every character of ransomNote triggers a linear search through the shrinking magazine copy |
| Optimized (count once, then subtract) | O(n plus m) | O(1) | One pass to tally magazine, one pass to consume from ransomNote, using a fixed 26-slot array |

---

## 11. Key Takeaways

This is another instance of the character frequency counting pattern: counting availability once and decrementing as it is consumed replaces repeated linear searches with constant time lookups.

### Common mistakes

- Removing a matched letter from a live copy of magazine using linear search, instead of just decrementing a count, which reintroduces the same inefficiency the optimized approach is meant to avoid.
- Forgetting that ransomNote could require more of a letter than magazine has available, and needing to fail correctly the moment that happens rather than only checking after fully scanning ransomNote.
- Using a general hash map when a fixed 26 element array would do, adding unnecessary hashing overhead for a problem that guarantees only lowercase English letters.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| An empty ransomNote | Trivially always constructible regardless of magazine, since there are no letters left to check |
| ransomNote longer than magazine | Can immediately be rejected, since there simply are not enough letters available in total no matter their arrangement |

### Interview tips

- Mention that a fixed size 26 element array is sufficient and slightly faster than a general hash map here, since the problem guarantees only lowercase English letters.

> **If The Interviewer Says This, Think This**
> 
> "Can string A be built from the characters of string B, each used at most once" points toward frequency counting: count B's characters once, then consume from those counts while scanning A, failing the moment a needed character runs out.

### Interview Follow-up Questions

- What if magazine could be reused across many different ransomNote checks? Precompute magazine's counts once outside the function, and only re-copy or reset counts per query, avoiding recounting magazine every single time.
- What if the alphabet included uppercase letters or digits too? A plain 26 element array no longer covers every character; either widen the array's size to cover the full relevant character set or fall back to a general hash map.
- How would you handle Unicode characters instead of a small fixed alphabet? A fixed size array indexed directly by character code is no longer practical; a hash map keyed by character remains the right structure regardless of alphabet size.

### Pattern Connections

- Same frequency counting pattern as Valid Anagram and Group Anagrams, just applied to a "does A fit within B's supply" question instead of an exact-match or grouping question.
- Same "count once, then consume and check for exhaustion" technique used in Word Pattern and Contains Duplicate style problems that also need frequency, not just presence, information.
- Same "a small fixed alphabet array beats a general hash map" efficiency insight seen throughout string and bit manipulation problems.

> **Complexity Summary**
> 
> Brute force: O(n times m) time, O(m) space.  
> Optimized: O(n plus m) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Frequency counting with consume-and-check-exhaustion
- **Core Idea:** Count every letter magazine supplies once, then subtract one per character ransomNote demands, failing the instant a letter's supply runs out
- **Time:** O(n plus m)
- **Space:** O(1), a fixed 26-element array regardless of input size
- **Most Important Observation:** A "do I have enough of each item" question is a counting problem, not a searching problem, once frequencies are precomputed
- **Interview Difficulty:** Easy
- **One-line memory trick:** Count the magazine once, spend from it like a budget

---

# Practice in the code editor

## Problem

Given two strings ransomNote and magazine, return true if ransomNote can be constructed by using the letters from magazine and false otherwise.

Each letter in magazine can only be used once in ransomNote.

In other words, for every letter c, the number of times c appears in ransomNote must be at most the number of times c appears in magazine. The order of the letters does not matter, and magazine may contain extra letters that are never used. Since both strings contain only lowercase English letters, counting each letter with an array of 26 counters is enough.

Input format: the first line contains the string ransomNote and the second line contains the string magazine.

Output format: print true if ransomNote can be constructed from magazine, otherwise print false (lowercase).

## Examples

**Example 1**

```
Input:  ransomNote = "a", magazine = "b"
Output: false
```

ransomNote needs one "a", but magazine has no "a".
**Example 2**

```
Input:  ransomNote = "aa", magazine = "ab"
Output: false
```

ransomNote needs two "a" letters, but magazine has only one, and each letter can be used once.
**Example 3**

```
Input:  ransomNote = "aa", magazine = "aab"
Output: true
```

magazine has two "a" letters, which is enough. The "b" is simply not used.

## Constraints

- `1 <= ransomNote.length, magazine.length <= 10^5`
- `ransomNote and magazine consist of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Count how many times each letter appears in magazine.

</details>

<details><summary>Hint 2</summary>

Walk through ransomNote, and for each letter, check whether magazine still has an unused copy of it available.

</details>

<details><summary>Hint 3</summary>

If any letter in ransomNote runs out of available copies in magazine, construction is impossible.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string ransomNote, magazine;
    cin >> ransomNote >> magazine;

    // Write your solution here.
    // Print "true" if ransomNote can be built using only letters available
    // in magazine (each letter of magazine usable at most once), else "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String ransomNote = sc.next();
        String magazine = sc.next();

        // Write your solution here.
        // Print "true" if ransomNote can be built using only letters available
        // in magazine (each letter of magazine usable at most once), else "false".
    }
}

```

**python**

```python
def main():
    ransom_note = input().strip()
    magazine = input().strip()

    # Write your solution here.
    # Print "true" if ransom_note can be built using only letters available
    # in magazine (each letter of magazine usable at most once), else "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const ransomNote = data[0];
const magazine = data[1];

// Write your solution here.
// Print "true" if ransomNote can be built using only letters available
// in magazine (each letter of magazine usable at most once), else "false".

```

## Sample test cases

**Test 1**

Input:

```
a
b
```

Expected output:

```
false
```
**Test 2**

Input:

```
aa
ab
```

Expected output:

```
false
```
**Test 3**

Input:

```
aa
aab
```

Expected output:

```
true
```

