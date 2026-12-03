# Length of Last Word

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: strings · Category: Strings

> Splitting the string versus a two stage backward scan that skips trailing spaces then counts letters.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/length-of-last-word  
Code editor: https://algorithmxlr8.io/solve-dsa/length-of-last-word

## 1. Problem Statement

**Problem Summary:** Given a string s made of words and spaces, return the length of the last word in s. A word is a maximal group of non space characters.

![](../images/length-of-last-word/1786173450166-891616493.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | s, a string that may contain leading spaces, trailing spaces, or several spaces between words. |
| Output | An integer, the number of characters in the last word. |
| Constraint | s is guaranteed to contain at least one non space character. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Backward scanning with two simple stages, first skip spaces, then count letters. |
| Difficulty | Beginner |
| Tags | Strings |
| Interview Focus | Handling messy spacing, meaning leading, trailing, and multiple spaces between words, without relying on a built in split function. |

---

## 3. Understand the Problem

The tricky part of this problem is not finding a word, it is dealing with the spaces around it. The string can end with one or more trailing spaces, so simply looking at the very last character is not safe.

> **Imagine reading a sentence out loud starting from its very end. The first thing done naturally is to ignore the trailing silence, that is the extra spaces, and only then start reading letters until the next pause, which is the previous space.**
> 
> Analogy: Reading The Last Word Of A Sentence Aloud

![](../images/length-of-last-word/1786173450886-745242750.png)

*The last word is moon, trailing spaces after it do not count*

---

## 4. Understand with Examples

### Example: s equal to Hello World

| Step | Result |
|---|---|
| Last word | World |
| Answer | 5 |

### Example: s with extra spaces, fly me to the moon

| Step | Result |
|---|---|
| Skip trailing spaces after moon | reach the letter n |
| Count backward through moon | 4 letters |
| Answer | 4 |

### Edge case: s equal to just the letter a

A single character with no spaces at all is itself the last word, so the answer is simply 1.

---

## 5. How Should We Think?

This problem becomes simple the moment we decide to scan from the end of the string instead of the beginning.

> 💡 **How Should We Think?**
> 
> Observation 1: The last word is always the group of letters closest to the end of the string, once trailing spaces are ignored.  
>   
> Observation 2: Scanning from the back means we can stop the moment we hit a space right after we have started counting letters, since that marks the start of the last word.  
>   
> Observation 3: There is no need to know anything about the rest of the string once the last word has been fully counted.

![](../images/length-of-last-word/1786173451651-629477141.png)

*Scan backwards, skip spaces first, then count*

Thinking backward instead of forward removes the need to track every word in the sentence, only the last one matters.

---

## 6. Brute Force Solution

Split the string on spaces, then walk backward through the resulting pieces to find the first one that is not empty.

### Step by step algorithm

- Split s on the space character.
- This may produce empty pieces where multiple spaces appeared together, so skip over those.
- Return the length of the last non empty piece.

![](../images/length-of-last-word/1786173452317-443224005.png)

*Brute force, split then clean up empty pieces*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int lengthOfLastWord(string s) {
    stringstream ss(s);
    string word, lastWord;
    while (ss >> word) {          // stringstream skips spaces automatically
        lastWord = word;
    }
    return (int)lastWord.size();
}

int main() {
    cout << lengthOfLastWord("   fly me   to   the moon  ") << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int lengthOfLastWord(String s) {
        String trimmed = s.trim();
        String[] parts = trimmed.split(" +");   // split on one or more spaces
        String lastWord = parts[parts.length - 1];
        return lastWord.length();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.lengthOfLastWord("   fly me   to   the moon  "));
    }
}
```

**python**

```python
def length_of_last_word(s):
    parts = s.split()          # split() with no argument already ignores extra spaces
    return len(parts[-1])


if __name__ == "__main__":
    print(length_of_last_word("   fly me   to   the moon  "))
```

### Why the code is written this way

- Using a split that already understands repeated spaces avoids the need to manually filter out empty pieces.
- Only the very last piece is needed, so nothing else from the split result is used.

---

## 7. Analyze the Brute Force

This always returns the correct last word, since the built in split handles messy spacing correctly.

> **Note**
> 
> **Time:** O(n), to scan through the string once while splitting.  
> **Space:** O(n), for the list of split pieces.

**Limitation:** building a full list of every word is unnecessary work, since only the last word is actually needed.

---

## 8. Optimize the Solution

> 💡 **Why We Can Skip Splitting Entirely**
> 
> Why splitting the whole string is not needed: only the last word matters, so there is no reason to compute or store any of the earlier words.  
>   
> What changes: scan the string from the end. First skip any trailing spaces, then count letters until either a space or the start of the string is reached.

Start a pointer at the last index of the string. Move it left while it points at a space. Then move a second pointer left from there while it points at a non space character, counting each step, until a space or the start of the string is reached.

---

## 9. Optimized Solution

Two short backward passes are enough, one to skip trailing spaces, one to count the letters of the last word.

### Dry run for the string with trailing spaces after moon

| Step | What Happens | Result So Far |
|---|---|---|
| Skip trailing spaces | move left past two spaces | pointer lands on the letter n of moon |
| Count backward through moon | n, o, o, m | length becomes 4 |
| Hit the space before moon | stop counting | answer is 4 |

![](../images/length-of-last-word/1786173452953-748901062.png)

*Walking backward from the end, counting only moon*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int lengthOfLastWord(string s) {
    int i = (int)s.size() - 1;
    while (i >= 0 && s[i] == ' ') i--;      // skip trailing spaces
    int length = 0;
    while (i >= 0 && s[i] != ' ') {         // count letters of the last word
        length++;
        i--;
    }
    return length;
}

int main() {
    cout << lengthOfLastWord("   fly me   to   the moon  ") << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int lengthOfLastWord(String s) {
        int i = s.length() - 1;
        while (i >= 0 && s.charAt(i) == ' ') i--;   // skip trailing spaces
        int length = 0;
        while (i >= 0 && s.charAt(i) != ' ') {      // count letters of the last word
            length++;
            i--;
        }
        return length;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.lengthOfLastWord("   fly me   to   the moon  "));
    }
}
```

**python**

```python
def length_of_last_word(s):
    i = len(s) - 1
    while i >= 0 and s[i] == ' ':      # skip trailing spaces
        i -= 1
    length = 0
    while i >= 0 and s[i] != ' ':      # count letters of the last word
        length += 1
        i -= 1
    return length


if __name__ == "__main__":
    print(length_of_last_word("   fly me   to   the moon  "))
```

### Why This Works

Skipping trailing spaces first guarantees the pointer lands on the final letter of the last word before any counting begins. Counting then stops naturally the instant a space or the start of the string is reached, which is exactly the boundary of the last word.

> **Note**
> 
> **Time:** O(n) in the worst case, though usually much faster since only the tail of the string is visited.  
> **Space:** O(1), only a couple of counters are used.

---

## 10. Complexity Comparison

![](../images/length-of-last-word/1786173453672-738547737.png)

*Backward scan avoids building any extra list of words*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Split based | O(n) | O(n) | Simple to write, acceptable as a first answer. |
| Backward scan | O(n) worst case | O(1) | Preferred, shows string handling without relying on library functions. |

---

## 11. Key Takeaways

This problem is a good exercise in careful boundary handling with strings, especially spaces at the edges, which show up again and again in string parsing questions.

### Common Mistakes

- Looking only at the very last character without first skipping trailing spaces.
- Forgetting that multiple spaces can appear between words, not just a single space.
- Using split without handling the empty strings it can produce from repeated spaces.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single word with no spaces | The whole string is the last word. |
| Trailing spaces after the last word | They are skipped, not counted. |
| Leading spaces before the first word | They never matter for this problem, only the last word does. |

### Interview Tips

Mention early that scanning from the back avoids extra memory entirely, and that skipping spaces first is what makes the counting step simple and correct.

> **Note**
> 
> If the interviewer asks **"can you avoid using split"**, think: scan backward with two simple while loops, one for spaces, one for letters.

### Interview Follow-up Questions

- How would you find the length of the first word instead?
- How would this change if the string could contain other whitespace characters like tabs?
- Can you return the last word itself instead of just its length, using the same approach?

### Pattern Connections

- Reverse Words in a String, which uses the same idea of scanning from the back to identify word boundaries.
- Any string problem where trailing or leading whitespace needs careful handling before the real logic begins.

> **Note**
> 
> Brute force: O(n) time, O(n) space. Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** backward scanning of a string, first skip separators, then count the target segment.
- **Core Idea:** the last word is found by ignoring trailing spaces first, then counting letters until the next space or the start of the string.
- **Time:** O(n) for both the split based and the backward scan solution.
- **Space:** O(n) for the split based solution, O(1) for the backward scan.
- **Most Important Observation:** only the tail of the string actually matters for this problem.
- **Interview Difficulty:** easy overall, the spacing edge cases are what separate a correct solution from a fragile one.
- **One line memory trick:** from the end, skip spaces first, then count letters until the next space.

---

# Practice in the code editor

## Problem

Given a string s consisting of words and spaces, return the length of the last word in the string.

A word is a maximal substring consisting of non-space characters only.

The string can have leading spaces, trailing spaces and several spaces between two words, so the last word is not always at the very end of the line. Trailing spaces must be skipped before counting. The string always contains at least one word.

Input format: One line containing the string s. The line may start or end with spaces, so read the whole line.

Output format: Print a single integer, the length of the last word.

## Examples

**Example 1**

```
Input:  s = "Hello World"
Output: 5
```

The last word is "World" with length 5.
**Example 2**

```
Input:  s = "   fly me   to   the moon  "
Output: 4
```

The trailing spaces are skipped. The last word is "moon" with length 4.
**Example 3**

```
Input:  s = "luffy is still joyboy"
Output: 6
```

The last word is "joyboy" with length 6.

## Constraints

- `1 <= s.length <= 10^4`
- `s consists of only English letters and spaces ' '`
- `There will be at least one word in s`

## Hints

<details><summary>Hint 1</summary>

Spaces at the end don't count.

</details>

<details><summary>Hint 2</summary>

Walk from the end: skip trailing spaces first.

</details>

<details><summary>Hint 3</summary>

Then count letters until the next space or the start.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
Hello World
```

Expected output:

```
5
```

