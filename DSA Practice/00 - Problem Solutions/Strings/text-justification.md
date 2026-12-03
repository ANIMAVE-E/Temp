# Text Justification

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: strings · Category: Strings

> Brute force to optimized: distributing extra spaces one at a time versus computing the exact base spacing and remainder directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/text-justification  
Code editor: https://algorithmxlr8.io/solve-dsa/text-justification

## 1. Problem Statement

**Problem Summary:** Given an array of words and a target width maxWidth, format the text so that each line has exactly maxWidth characters, packing as many words as possible per line and distributing extra spaces as evenly as possible between words. The last line is left justified with only single spaces, padded with trailing spaces on the right.

![](../images/text-justification/1784803115959-676875251.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Format words into lines of exactly maxWidth characters, evenly spaced except for the left-justified, padded last line. |
| Input | words, an array of n strings, and maxWidth, the exact target character width of every line. |
| Output | A list of strings, each exactly maxWidth characters long. |
| Constraints | 1 <= words.length <= 300, 1 <= maxWidth <= 100, every individual word's length is at most maxWidth. |
| Requirements | Every line except the last must be fully justified (stretched to fill maxWidth exactly); the last line, and any line with only one word, is left justified and padded on the right instead. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy line packing followed by direct arithmetic (integer division and remainder) to distribute spaces evenly. |
| Difficulty | Advanced |
| Tags | Strings |
| Interview Focus | Correctly separating and handling three genuinely distinct cases: a normal fully justified line, a single word line, and the last line, since conflating any of them is the real source of bugs here. |

---

## 3. Understand the Problem

Given an array of words and a target width **maxWidth**, format the text so that each line has exactly maxWidth characters, packing as many words as possible per line and distributing extra spaces as evenly as possible between words. The last line is left justified with only single spaces, padded with trailing spaces on the right.

> **Analogy: Justifying a Newspaper Column**
> 
> Like a printed newspaper column where every line, except the very last one, is stretched so both its left and right edges line up perfectly, achieved by spreading extra gaps as evenly as possible between the words.

![](../images/text-justification/1784709477809-935374751.png)

*Pack as many words as fit, then stretch the line to exactly the target width*

---

## 4. Understand with Examples

### Example: words = ["This", "is", "an", "example", "of", "text", "justification."], maxWidth = 16

| Line | Result | Why |
|---|---|---|
| Line 1 | "This    is    an" (8 total spaces split evenly, 4 per gap) | 3 words fit exactly, and 8 available spaces split perfectly evenly across the 2 gaps |
| Line 2 | "example  of text" (3 total spaces across 2 gaps, split 2 and 1 since 3 does not divide evenly) | the leftmost gap gets the extra space when the total does not divide evenly |
| Line 3 (last line) | "justification.  " (left justified, padded on the right) | the last line always uses simple single spacing, never full justification |

### Example: words = ["What", "must", "be", "acknowledgment", "shall", "be"], maxWidth = 16

| Step | Result | Why |
|---|---|---|
| A line with only one word must still stretch to the full width | padded entirely on the right with spaces, since there is no gap to distribute into | "acknowledgment" alone is too long to share a line with the next word, and has no gap of its own |

### Edge case: a single very long word that alone fills an entire line

If a single word exactly fills a line with no room for another word, that line simply contains that one word, left justified with no interior gaps to stretch, since **there is nowhere to distribute extra spaces**.

---

## 5. How Should We Think?

It helps to ask whether distributing extra spaces really requires placing them one at a time, and which cases genuinely need to be treated differently from each other.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force correctly packs words greedily onto each line, but then distributes the needed extra spaces by literally placing them one at a time in a round robin loop across the gaps.  
>   
> Observation 2: Distributing a fixed total number of spaces as evenly as possible across a fixed number of gaps, with any leftover going to the leftmost gaps, is exactly what integer division and its remainder already compute directly, with no need to place spaces one at a time.  
>   
> Observation 3: The genuine complexity in this problem is not algorithmic at all, it is correctly separating three distinct cases: a normal fully justified line (needing the even space distribution), a line with only a single word (left justified, padded on the right, since there is no gap at all to stretch), and the very last line (always simple single spacing, left justified, padded on the right, regardless of word count).  
>   
> Observation 4: Tracing the words "This", "is", "an" against maxWidth equal to 16 confirms the direct arithmetic approach, 8 total letters, 8 spaces needed across 2 gaps, base 4 with 0 remainder, producing "This" plus 4 spaces plus "is" plus 4 spaces plus "an", exactly matching the greedy loop's result but computed directly instead of space by space.

Recognizing that even space distribution is a single division and remainder calculation, and that the real challenge is correctly separating the normal, single word, and last line cases, is what turns a tedious simulation into a clean, direct implementation.

---

## 6. Brute Force Solution

Greedily pack as many words as fit onto each line first, then distribute the needed extra spaces between the words one single space at a time, round robin, cycling through the gaps repeatedly until every needed space has been placed.

### Step by step algorithm

- Greedily add words to the current line until the next word would not fit within maxWidth.
- Compute how many total extra spaces need to be added beyond the single spaces already between words.
- Add those extra spaces one at a time, cycling through each gap in turn, until none remain.

**python**

```python
def full_justify(words, max_width):
    lines = []
    i = 0
    n = len(words)
    while i < n:
        line_words = [words[i]]
        length = len(words[i])
        i += 1
        while i < n and length + 1 + len(words[i]) <= max_width:
            line_words.append(words[i])
            length += 1 + len(words[i])
            i += 1
        if i == n or len(line_words) == 1:
            line = ' '.join(line_words)
            line += ' ' * (max_width - len(line))
        else:
            gaps = len(line_words) - 1
            gap_spaces = [1] * gaps                                 # start with the single mandatory space per gap
            remaining = max_width - sum(len(w) for w in line_words) - gaps
            gap_index = 0
            while remaining > 0:                                     # add one more space at a time, cycling through gaps
                gap_spaces[gap_index] += 1
                remaining -= 1
                gap_index = (gap_index + 1) % gaps
            line = line_words[0]
            for idx in range(gaps):
                line += ' ' * gap_spaces[idx] + line_words[idx + 1]
        lines.append(line)
    return lines


if __name__ == "__main__":
    words = ["This", "is", "an", "example", "of", "text", "justification."]
    max_width = 16
    for line in full_justify(words, max_width):
        print(repr(line))
```

**java**

```java
import java.util.*;

public class Main {
    List<String> fullJustify(String[] words, int maxWidth) {
        List<String> lines = new ArrayList<>();
        int i = 0, n = words.length;
        while (i < n) {
            List<String> lineWords = new ArrayList<>();
            int length = 0;
            while (i < n && length + lineWords.size() + words[i].length() <= maxWidth) {
                lineWords.add(words[i]);
                length += words[i].length();
                i++;
            }
            StringBuilder line = new StringBuilder();
            if (i == n || lineWords.size() == 1) {
                line.append(String.join(" ", lineWords));
                while (line.length() < maxWidth) line.append(' ');
            } else {
                int gaps = lineWords.size() - 1;
                int[] gapSpaces = new int[gaps];
                Arrays.fill(gapSpaces, 1);                                  // start with the single mandatory space
                int remaining = maxWidth - length - gaps;
                int gapIndex = 0;
                while (remaining > 0) {                                       // add one more space, cycling through gaps
                    gapSpaces[gapIndex]++;
                    remaining--;
                    gapIndex = (gapIndex + 1) % gaps;
                }
                line.append(lineWords.get(0));
                for (int idx = 0; idx < gaps; idx++) {
                    for (int s = 0; s < gapSpaces[idx]; s++) line.append(' ');
                    line.append(lineWords.get(idx + 1));
                }
            }
            lines.add(line.toString());
        }
        return lines;
    }

    public static void main(String[] args) {
        String[] words = {"This", "is", "an", "example", "of", "text", "justification."};
        int maxWidth = 16;
        Main solution = new Main();
        for (String line : solution.fullJustify(words, maxWidth)) {
            System.out.println("\"" + line + "\"");
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> fullJustify(vector<string>& words, int maxWidth) {
    vector<string> lines;
    int i = 0, n = (int)words.size();
    while (i < n) {
        vector<string> lineWords;
        int length = 0;
        while (i < n && length + (int)lineWords.size() + (int)words[i].size() <= maxWidth) {
            lineWords.push_back(words[i]);
            length += (int)words[i].size();
            i++;
        }
        string line;
        if (i == n || lineWords.size() == 1) {
            for (int w = 0; w < (int)lineWords.size(); w++) {
                if (w > 0) line += ' ';
                line += lineWords[w];
            }
            while ((int)line.size() < maxWidth) line += ' ';
        } else {
            int gaps = (int)lineWords.size() - 1;
            vector<int> gapSpaces(gaps, 1);                                // start with the single mandatory space
            int remaining = maxWidth - length - gaps;
            int gapIndex = 0;
            while (remaining > 0) {                                          // add one more space, cycling through gaps
                gapSpaces[gapIndex]++;
                remaining--;
                gapIndex = (gapIndex + 1) % gaps;
            }
            line += lineWords[0];
            for (int idx = 0; idx < gaps; idx++) {
                line += string(gapSpaces[idx], ' ');
                line += lineWords[idx + 1];
            }
        }
        lines.push_back(line);
    }
    return lines;
}

int main() {
    vector<string> words = {"This", "is", "an", "example", "of", "text", "justification."};
    int maxWidth = 16;
    vector<string> result = fullJustify(words, maxWidth);
    for (auto& line : result) cout << "\"" << line << "\"" << endl;
    return 0;
}
```

### Why the code is written this way

- Words are added to the current line greedily as long as the next word, plus its separating space, still fits within maxWidth.
- Starting every gap with its single mandatory space before adding extras ensures a valid minimum layout exists before any distribution begins.
- Cycling through gaps one extra space at a time guarantees the extras land as evenly as possible, with earlier gaps receiving any leftover first.

---

## 7. Analyze the Brute Force

Packing words greedily and distributing extra spaces evenly, with any remainder going to the leftmost gaps first, correctly produces a fully justified line.

> **Time and Space Complexity**
> 
> **Time:** O(n plus total characters), since every character of every word and every space is written exactly once.  
> **Space:** O(total characters), for the resulting lines.

**Limitation:** computing the exact space distribution using a step by step loop that places spaces one at a time is more operations than necessary, when the exact base count and remainder can be computed directly with a single division and modulo operation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: placing extra spaces one at a time and cycling through gaps repeats a small computation many more times than necessary to reach a result that is fully determined up front.  
>   
> What direct arithmetic fixes: the total spaces needed and the number of gaps are both known the instant a line's words are chosen, so integer division gives the base spaces per gap immediately.  
>   
> What the remainder handles: whatever total spaces do not divide evenly are exactly the leftover count, and giving one extra space each to that many leftmost gaps distributes them as evenly as the problem requires.  
>   
> The core idea: compute the base and remainder directly with division and modulo, then build the line in a single pass, no space by space placement needed.

Once the words for a line are chosen, compute the total number of spaces needed and the number of gaps between words directly. Divide the total spaces evenly across the gaps using integer division to get a base amount per gap, and use the remainder to determine exactly how many of the leftmost gaps get one additional extra space. This computes the exact space count for every gap in constant time, rather than placing spaces one at a time in a loop.

---

## 9. Optimized Solution

Compute the base spacing and the remainder directly with division and modulo, then build each line in one pass.

### Dry run for line words ["This", "is", "an"], maxWidth = 16

| Step | Result |
|---|---|
| Total letters in the 3 words | 4 + 2 + 2 = 8 |
| Total spaces needed: 16 minus 8 | 8 |
| Gaps between the 3 words | 2 |
| Base spaces per gap: 8 divided by 2 | 4, with 0 remainder |
| Final line | "This" + 4 spaces + "is" + 4 spaces + "an" |

![](../images/text-justification/1784709481122-949445746.png)

*Optimized: compute the exact base spacing and remainder directly, no space-by-space loop needed*

**python**

```python
def full_justify(words, max_width):
    lines = []
    i = 0
    n = len(words)
    while i < n:
        line_words = [words[i]]
        length = len(words[i])
        i += 1
        while i < n and length + 1 + len(words[i]) <= max_width:
            line_words.append(words[i])
            length += 1 + len(words[i])
            i += 1

        if i == n or len(line_words) == 1:
            line = ' '.join(line_words)
            line += ' ' * (max_width - len(line))
        else:
            total_letters = sum(len(w) for w in line_words)
            total_spaces = max_width - total_letters
            gaps = len(line_words) - 1
            base, extra = divmod(total_spaces, gaps)                # exact spacing computed directly
            parts = []
            for idx, word in enumerate(line_words[:-1]):
                spaces = base + (1 if idx < extra else 0)              # leftmost gaps get the extra space first
                parts.append(word + ' ' * spaces)
            parts.append(line_words[-1])
            line = ''.join(parts)
        lines.append(line)
    return lines


if __name__ == "__main__":
    words = ["This", "is", "an", "example", "of", "text", "justification."]
    max_width = 16
    for line in full_justify(words, max_width):
        print(repr(line))
```

**java**

```java
import java.util.*;

public class Main {
    List<String> fullJustify(String[] words, int maxWidth) {
        List<String> lines = new ArrayList<>();
        int i = 0, n = words.length;
        while (i < n) {
            List<String> lineWords = new ArrayList<>();
            int length = 0;
            while (i < n && length + lineWords.size() + words[i].length() <= maxWidth) {
                lineWords.add(words[i]);
                length += words[i].length();
                i++;
            }
            StringBuilder line = new StringBuilder();
            if (i == n || lineWords.size() == 1) {
                line.append(String.join(" ", lineWords));
                while (line.length() < maxWidth) line.append(' ');
            } else {
                int totalSpaces = maxWidth - length;
                int gaps = lineWords.size() - 1;
                int base = totalSpaces / gaps, extra = totalSpaces % gaps;   // exact spacing computed directly
                for (int w = 0; w < lineWords.size(); w++) {
                    line.append(lineWords.get(w));
                    if (w < gaps) {
                        int spaces = base + (w < extra ? 1 : 0);                // leftmost gaps get the extra space first
                        for (int s = 0; s < spaces; s++) line.append(' ');
                    }
                }
            }
            lines.add(line.toString());
        }
        return lines;
    }

    public static void main(String[] args) {
        String[] words = {"This", "is", "an", "example", "of", "text", "justification."};
        int maxWidth = 16;
        Main solution = new Main();
        for (String line : solution.fullJustify(words, maxWidth)) {
            System.out.println("\"" + line + "\"");
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> fullJustify(vector<string>& words, int maxWidth) {
    vector<string> lines;
    int i = 0, n = (int)words.size();
    while (i < n) {
        vector<string> lineWords;
        int length = 0;
        while (i < n && length + (int)lineWords.size() + (int)words[i].size() <= maxWidth) {
            lineWords.push_back(words[i]);
            length += (int)words[i].size();
            i++;
        }
        string line;
        if (i == n || lineWords.size() == 1) {
            for (int w = 0; w < (int)lineWords.size(); w++) {
                if (w > 0) line += ' ';
                line += lineWords[w];
            }
            while ((int)line.size() < maxWidth) line += ' ';
        } else {
            int totalSpaces = maxWidth - length;
            int gaps = (int)lineWords.size() - 1;
            int base = totalSpaces / gaps, extra = totalSpaces % gaps;      // exact spacing computed directly
            for (int w = 0; w < (int)lineWords.size(); w++) {
                line += lineWords[w];
                if (w < gaps) {
                    int spaces = base + (w < extra ? 1 : 0);                    // leftmost gaps get the extra space first
                    line += string(spaces, ' ');
                }
            }
        }
        lines.push_back(line);
    }
    return lines;
}

int main() {
    vector<string> words = {"This", "is", "an", "example", "of", "text", "justification."};
    int maxWidth = 16;
    vector<string> result = fullJustify(words, maxWidth);
    for (auto& line : result) cout << "\"" << line << "\"" << endl;
    return 0;
}
```

### Why This Works

This works because integer division of the total needed spaces by the number of gaps gives the largest amount every gap can receive equally, and the remainder is exactly how many gaps must receive one additional space to account for the total precisely, so assigning that remainder to the leftmost gaps first reproduces the same distribution the space by space loop would have produced, just computed directly.

| Case | What Happens | Result |
|---|---|---|
| The total spaces needed divides evenly by the number of gaps | Every gap receives exactly the same base number of spaces | The line is perfectly evenly justified with no remainder to place |
| The total spaces needed does not divide evenly | The leftmost remainder gaps each receive one extra space beyond the base | The line still sums to exactly maxWidth, with the extra visually concentrated toward the left |

> **Time and Space Complexity**
> 
> **Time:** O(n plus total characters), unchanged asymptotically, but with direct arithmetic instead of a per-space loop for the distribution step.  
> **Space:** O(total characters), for the resulting lines.

---

## 10. Complexity Comparison

| Solution | Time | Space | Space Distribution Method | Interview Recommendation |
|---|---|---|---|---|
| Brute force (place spaces one at a time) | O(n plus total characters) | O(total characters) | A round robin loop cycling through gaps | Correct, but does more work than the arithmetic requires. |
| Optimized (direct division and modulo) | O(n plus total characters) | O(total characters) | Base and remainder computed directly | The expected answer, the same asymptotic cost with simpler, more direct logic. |

---

## 11. Key Takeaways

This problem is mostly a careful simulation exercise, and the main skill it tests is correctly handling the three distinct cases (a normal full line, the last line, and a line with only a single word) rather than any deep algorithmic trick.

### Common Mistakes

- Forgetting the special case of a line with only one word, which should be left justified and padded on the right, since there is no gap between words to stretch.
- Forgetting that the last line is always left justified with single spaces and padded on the right, never fully justified like the other lines.
- Miscounting the total line length by forgetting to include the single mandatory space between each pair of words when deciding whether the next word still fits.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single word longer than or equal to maxWidth | Occupies its own line by itself. |
| The very last line | Always uses simple single spacing and right padding regardless of how many words it contains. |

### Interview Tips

Work through the three cases (multi word line, single word line, last line) explicitly and separately before writing any code, since conflating them is the most common source of bugs in this problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid placing spaces one at a time"**, think: compute the base spacing and remainder directly with integer division and modulo.  
> If the interviewer says **"what about a line with only one word"**, think: left justify it and pad on the right, since there is no gap at all to stretch.  
> If the interviewer says **"what about the very last line"**, think: always simple single spacing, left justified, padded on the right, regardless of word count.

### Interview Follow-up Questions

- Why does giving the remainder of spaces to the leftmost gaps first correctly reproduce the same result as placing spaces one at a time?
- Why must the last line be treated differently from every other line, even if it happens to have multiple words?
- How would you adapt this approach to center justify each line instead of fully justifying it?
- How would this approach change if words could contain punctuation that should never be separated from the word before it?
- How would you compute the total number of lines produced without actually constructing every line's text?

### Pattern Connections

- Reverse Words in a String, whose careful handling of multiple distinct spacing cases (leading, trailing, and interior spaces) is a related discipline of not conflating different formatting rules.
- Palindrome Partitioning and other problems requiring several genuinely different cases to be handled explicitly, where the real difficulty lies in correct case separation rather than a single unifying trick.
- Any problem asking to distribute a fixed total evenly across a fixed number of positions, where integer division and its remainder directly compute the answer without an iterative distribution loop.

> **Complexity Summary**
> 
> Brute force: O(n plus total characters) time, O(total characters) space. Optimized: O(n plus total characters) time, O(total characters) space, with direct arithmetic instead of per-space iteration for distributing gaps.

---

## 12. Final Summary

- **Pattern:** greedy line packing followed by direct arithmetic (integer division and remainder) to distribute spaces evenly.
- **Core Idea:** even space distribution across gaps is a single division and remainder calculation, and the real difficulty in this problem is correctly separating the normal, single word, and last line cases rather than any algorithmic trick.
- **Time:** O(n plus total characters) for both approaches.
- **Space:** O(total characters) for both approaches.
- **Most Important Observation:** a problem that looks like careful simulation usually is exactly that, so correctness comes from clean case separation, not from finding a hidden algorithmic shortcut.
- **Interview Difficulty:** the greedy packing is straightforward; correctly and separately handling the last line and single word line cases is where most implementations go wrong.
- **One line memory trick:** divide the spaces evenly with divmod, give the leftmost gaps the remainder, and never forget the last line is different.

---

# Practice in the code editor

## Problem

Given an array of strings words and a width maxWidth, format the text such that each line has exactly maxWidth characters and is fully (left and right) justified.

You should pack your words in a greedy approach; that is, pack as many words as you can in each line. Pad extra spaces ' ' when necessary so that each line has exactly maxWidth characters. Words on the same line must be separated by at least one space.

Extra spaces between words should be distributed as evenly as possible. If the number of spaces on a line does not divide evenly between words, the empty slots on the left will be assigned more spaces than the slots on the right.

For the last line of text, it should be left-justified, and no extra space is inserted between words: the words are separated by single spaces and the line is padded with trailing spaces up to maxWidth. A line other than the last that holds only one word is also left-justified and padded on the right.

Note:
- A word is defined as a character sequence consisting of non-space characters only.
- Each word's length is guaranteed to be greater than 0 and not exceed maxWidth.
- The input array words contains at least one word.

Input format: The first line contains two integers n and maxWidth, where n is the number of words. The second line contains the n words separated by single spaces.

Output format: Print the justified lines, one per line, each exactly maxWidth characters long including its spaces.

## Examples

**Example 1**

```
Input:  words = ["This","is","an","example","of","text","justification."], maxWidth = 16
Output: ["This    is    an","example  of text","justification.  "]
```

The first line holds This, is, an (8 letters), leaving 8 spaces for 2 gaps, so 4 each. The second line holds example, of, text (13 letters), leaving 3 spaces for 2 gaps, so the left gap gets 2 and the right gap 1. The last line is left-justified and padded with trailing spaces.
**Example 2**

```
Input:  words = ["What","must","be","acknowledged","shall","be"], maxWidth = 16
Output: ["What   must   be","acknowledged    ","shall be        "]
```

Note that the last line is "shall be        " instead of "shall     be", because the last line must be left-justified instead of fully-justified. Note that the second line is also left-justified because it contains only one word.

## Constraints

- `1 <= words.length <= 300`
- `1 <= words[i].length <= 20`
- `words[i] consists of only English letters and symbols`
- `1 <= maxWidth <= 100`
- `words[i].length <= maxWidth`

## Hints

<details><summary>Hint 1</summary>

Greedily pack words onto the current line for as long as they still fit (accounting for at least one space between each pair of words); once the next word would overflow, that line is finished.

</details>

<details><summary>Hint 2</summary>

For a finished line with more than one word, the total extra space beyond the words themselves must be distributed across the gaps between words as evenly as possible, with any leftover space going to the leftmost gaps first.

</details>

<details><summary>Hint 3</summary>

Two lines are special cases that skip the even-distribution rule entirely: a line with only a single word, and the very last line of the whole output; both are simply left-justified with all extra space pushed to the end.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, maxWidth;
    cin >> n >> maxWidth;
    vector<string> words(n);
    for (int i = 0; i < n; i++) cin >> words[i];

    // Write your solution here.
    // Print each fully justified line, one per line. Every line, including
    // the last, must be exactly maxWidth characters wide.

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
        int maxWidth = sc.nextInt();
        String[] words = new String[n];
        for (int i = 0; i < n; i++) words[i] = sc.next();

        // Write your solution here.
        // Print each fully justified line, one per line. Every line, including
        // the last, must be exactly maxWidth characters wide.
    }
}

```

**python**

```python
def main():
    n, max_width = map(int, input().split())
    words = input().split()

    # Write your solution here.
    # Print each fully justified line, one per line. Every line, including
    # the last, must be exactly max_width characters wide.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, maxWidth] = data[0].split(/\s+/).map(Number);
const words = data[1].split(/\s+/);

// Write your solution here.
// Print each fully justified line, one per line. Every line, including
// the last, must be exactly maxWidth characters wide.

```

## Sample test cases

**Test 1**

Input:

```
7 16
This is an example of text justification.
```

Expected output:

```
This    is    an
example  of text
justification.
```
**Test 2**

Input:

```
6 16
What must be acknowledged shall be
```

Expected output:

```
What   must   be
acknowledged    
shall be
```

