# Encode and Decode Strings

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: strings, design · Category: Strings

> A comma separated join versus the safe length prefixed encoding used by real network protocols.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/encode-and-decode-strings  
Code editor: https://algorithmxlr8.io/solve-dsa/encode-and-decode-strings

## 1. Problem Statement

**Problem Summary:** Design an algorithm to encode a list of strings into a single string, and a matching algorithm to decode that single string back into the exact original list of strings. The strings can contain any character at all, including characters that might normally be used as a separator.

![](../images/encode-and-decode-strings/1786173465703-929130229.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input for encode | A list of strings, each of which may contain letters, digits, spaces, or any other character. |
| Output for encode | A single string that represents the whole list. |
| Input for decode | The single string produced by encode. |
| Output for decode | The original list of strings, in the same order, exactly as it was before encoding. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Length prefixed encoding, writing the length of each piece before the piece itself, so decoding never has to guess where a piece ends. |
| Difficulty | Intermediate |
| Tags | Strings, Design |
| Interview Focus | Realising that any single separator character can appear inside one of the strings themselves, which breaks a naive join and split approach. |

---

## 3. Understand the Problem

At first this looks like a simple join and split problem. The real difficulty appears once we remember that the strings being encoded can contain absolutely any character, including whatever separator we might choose to use.

> **Imagine packing several parcels into one big box for shipping. If we just placed them side by side with no marker, we would not know where one parcel ends and the next begins. Writing the size of each parcel on a label before placing it solves this completely, no matter what is actually inside the parcel.**
> 
> Analogy: Packing Parcels With A Label Showing Their Size

![](../images/encode-and-decode-strings/1786173466450-590412375.png)

*A plain separator character breaks if it appears inside a string*

---

## 4. Understand with Examples

### Example: list containing we, are, happy

| Step | Result |
|---|---|
| Encode each string with its length and a marker first | 2 hash we 3 hash are 5 hash happy |
| Decode by reading a length, then a marker, then that many characters | we, are, happy |

### Example: list containing a single string that itself has a comma inside it, such as hello comma world

| Step | Result |
|---|---|
| A plain comma separated join would wrongly split this into two pieces | incorrect result |
| Length prefixed encoding reads the exact character count instead | correctly decodes as one single string |

### Edge case: an empty list

Encoding an empty list simply produces an empty encoded string, and decoding that empty string correctly produces an empty list back.

---

## 5. How Should We Think?

The core question to ask is, how can the decoder know exactly where one string ends and the next one begins, no matter what characters are inside them.

> 💡 **How Should We Think?**
> 
> Observation 1: A single fixed separator character, such as a comma, is not safe, because the string being encoded might contain that exact character.  
>   
> Observation 2: What is always safe to rely on is a number, since the length of a string is a fact about that string, not something that could accidentally appear inside it in a confusing way.  
>   
> Observation 3: If we write the length of a string first, followed by a fixed marker character, followed by the string itself, the decoder can always read the length, skip the marker, then read exactly that many characters, no matter what those characters are.  
>   
> Observation 4: This length prefix approach works for absolutely any input, since it never depends on a character being missing from the data.

![](../images/encode-and-decode-strings/1786173467168-469743730.png)

*Length prefixed encoding, length then marker then the raw string*

Once the length of each string is treated as a reliable, unambiguous signal, the whole design becomes straightforward.

---

## 6. Brute Force Solution

Join all the strings together using a chosen separator character, and split on that same character while decoding.

### Step by step algorithm

- Pick a separator character, such as a comma.
- Join every string in the list using that separator.
- To decode, split the encoded string back on the same separator character.

![](../images/encode-and-decode-strings/1786173467836-940591112.png)

*Brute force, join and split using a plain separator*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string encode(vector<string>& strs) {
    string result;
    for (int i = 0; i < (int)strs.size(); i++) {
        if (i > 0) result += ",";     // unsafe if a string itself contains a comma
        result += strs[i];
    }
    return result;
}

vector<string> decode(string s) {
    vector<string> result;
    stringstream ss(s);
    string piece;
    while (getline(ss, piece, ',')) {
        result.push_back(piece);
    }
    return result;
}

int main() {
    vector<string> strs = {"we", "are", "happy"};
    string encoded = encode(strs);
    vector<string> decoded = decode(encoded);
    for (auto& s : decoded) cout << s << " ";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    String encode(List<String> strs) {
        return String.join(",", strs);        // unsafe if a string itself contains a comma
    }

    List<String> decode(String s) {
        return Arrays.asList(s.split(",", -1));
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String encoded = solution.encode(Arrays.asList("we", "are", "happy"));
        System.out.println(solution.decode(encoded));
    }
}
```

**python**

```python
def encode(strs):
    return ",".join(strs)          # unsafe if a string itself contains a comma


def decode(s):
    return s.split(",")


if __name__ == "__main__":
    encoded = encode(["we", "are", "happy"])
    print(decode(encoded))
```

### Why the code is written this way

- Joining and splitting on the same character keeps the code short, which is exactly why it feels like the obvious first answer.
- This works correctly only as long as none of the input strings happen to contain the chosen separator character.

---

## 7. Analyze the Brute Force

This works correctly for the common case where none of the strings contain the separator character.

> **Note**
> 
> **Time:** O(n), where n is the total number of characters across all strings.  
> **Space:** O(n), for the encoded string and the resulting list.

**Limitation:** if even one string in the list contains the separator character, decoding produces the wrong list, silently splitting a string that should have stayed whole into extra pieces.

---

## 8. Optimize the Solution

> 💡 **Why Length Prefixing Solves This Completely**
> 
> Why a fixed separator character is not safe: the problem allows any character at all inside each string, so no single character can be guaranteed to never appear.  
>   
> What changes: write the length of each string as a number before the string itself, followed by one fixed marker character that separates the length from the content. Since the decoder always knows how many characters to read, the actual content of the string never needs to be searched for a separator.

For encoding, write the length of each string, then a marker character such as a hash symbol, then the string itself, and repeat this for every string in the list. For decoding, read digits until the marker is found to get the length, skip the marker, then read exactly that many characters as one complete string, and repeat until the whole encoded string is consumed.

---

## 9. Optimized Solution

Decoding never needs to search for where a string ends, because the length told upfront already says exactly how many characters to read.

### Dry run for the list we, are, happy

| String | Length | Encoded Piece |
|---|---|---|
| we | 2 | 2 hash w e |
| are | 3 | 3 hash a r e |
| happy | 5 | 5 hash h a p p y |

![](../images/encode-and-decode-strings/1786173468819-713513761.png)

*Decoding reads a length first, so it always knows exactly where each string ends*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string encode(vector<string>& strs) {
    string result;
    for (auto& s : strs) {
        result += to_string(s.size()) + "#" + s;   // length, marker, then the raw string
    }
    return result;
}

vector<string> decode(string s) {
    vector<string> result;
    int i = 0;
    while (i < (int)s.size()) {
        int j = i;
        while (s[j] != '#') j++;              // read digits up to the marker
        int length = stoi(s.substr(i, j - i));
        string piece = s.substr(j + 1, length);
        result.push_back(piece);
        i = j + 1 + length;                   // move past this piece to the next one
    }
    return result;
}

int main() {
    vector<string> strs = {"we", "are", "happy"};
    string encoded = encode(strs);
    vector<string> decoded = decode(encoded);
    for (auto& s : decoded) cout << s << " ";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    String encode(List<String> strs) {
        StringBuilder sb = new StringBuilder();
        for (String s : strs) {
            sb.append(s.length()).append("#").append(s);   // length, marker, then the raw string
        }
        return sb.toString();
    }

    List<String> decode(String s) {
        List<String> result = new ArrayList<>();
        int i = 0;
        while (i < s.length()) {
            int j = i;
            while (s.charAt(j) != '#') j++;         // read digits up to the marker
            int length = Integer.parseInt(s.substring(i, j));
            String piece = s.substring(j + 1, j + 1 + length);
            result.add(piece);
            i = j + 1 + length;                     // move past this piece to the next one
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String encoded = solution.encode(Arrays.asList("we", "are", "happy"));
        System.out.println(solution.decode(encoded));
    }
}
```

**python**

```python
def encode(strs):
    result = ""
    for s in strs:
        result += str(len(s)) + "#" + s          # length, marker, then the raw string
    return result


def decode(s):
    result = []
    i = 0
    while i < len(s):
        j = i
        while s[j] != "#":                       # read digits up to the marker
            j += 1
        length = int(s[i:j])
        piece = s[j + 1:j + 1 + length]
        result.append(piece)
        i = j + 1 + length                       # move past this piece to the next one
    return result


if __name__ == "__main__":
    encoded = encode(["we", "are", "happy"])
    print(decode(encoded))
```

### Why This Works

The decoder never has to guess where a string ends, because the exact character count is written right before it. Reading digits up to the marker gives the length, and reading that many characters afterward gives back the exact original string, no matter what characters it contains, including digits, hash symbols, or commas.

> **Note**
> 
> **Time:** O(n), where n is the total number of characters across all strings, for both encoding and decoding.  
> **Space:** O(n), for the encoded string and the decoded list.

---

## 10. Complexity Comparison

![](../images/encode-and-decode-strings/1786173469551-364971770.png)

*Length prefixing has no unsafe character to worry about*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Comma join and split | O(n) | O(n) | Simple but breaks whenever a string contains the separator character. |
| Length prefixed encoding | O(n) | O(n) | This is the expected solution, safe for every possible input. |

---

## 11. Key Takeaways

This problem is a classic example of designing a format that is self describing, meaning it carries enough information within itself to always be read back correctly, without depending on any assumption about the data.

### Common Mistakes

- Choosing a separator character and assuming input strings will never contain it.
- Forgetting to also add a marker character between the length and the string, which would make it hard to tell where the digits of the length end.
- Off by one mistakes when calculating where the next piece starts after reading the current one.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty list | Encodes to an empty string, decodes back to an empty list. |
| List containing empty strings | A length of 0 is written, followed immediately by the marker and no characters. |
| Strings containing digits or the marker character itself | Still decoded correctly, since the length always tells exactly how many characters belong to that piece. |

### Interview Tips

Point out early why a naive separator based join is unsafe, since this is exactly the insight interviewers want to see. Mentioning length prefixing as the standard trick used in real network protocols also shows a broader understanding of the idea.

> **Note**
> 
> If the interviewer asks **"what if the marker character itself could appear inside a string"**, think: it still does not matter, because the decoder only looks for the marker while it is still reading digits for the length, and stops that search the moment the length is fully read.

### Interview Follow-up Questions

- How is this idea used in real network protocols that send messages over a connection?
- How would you adapt this to encode a list of integers instead of strings?
- What happens if the encoded string gets corrupted partway through, can decoding detect that?

### Pattern Connections

- Serialize and Deserialize Binary Tree, which uses a very similar self describing format idea for tree structures.
- Any design problem that asks to convert a structured object into a single string and back, where length prefixing is almost always the safest general technique.

> **Note**
> 
> Brute force: O(n) time, O(n) space, but unsafe for arbitrary input. Optimized: O(n) time, O(n) space, safe for any input.

---

## 12. Final Summary

- **Pattern:** length prefixed encoding, a self describing format that never depends on a specific character being absent from the data.
- **Core Idea:** writing the length of each string before the string itself lets the decoder always know exactly how many characters to read.
- **Time:** O(n) for both the brute force and the optimized version, where n is the total character count.
- **Space:** O(n) for both solutions.
- **Most Important Observation:** a fixed separator character can never be guaranteed safe, but a length number always is.
- **Interview Difficulty:** medium, the insight about unsafe separators is the main thing being tested, the implementation itself is straightforward once that insight is clear.
- **One line memory trick:** write the length, then a marker, then the string, and read them back in exactly that order.

---

# Practice in the code editor

## Problem

Design an algorithm to encode a list of strings to a single string. The encoded string is then sent over the network and is decoded back to the original list of strings.

Implement two methods:
- encode(strs): takes a list of strings and returns one string.
- decode(s): takes the encoded string and returns the original list of strings.

The strings can contain any character, including characters you might want to use as a separator such as '#' or digits, so simply joining on a separator does not work. The decoded list must be exactly equal to the original list, with the same strings in the same order.

Here each string is given on its own line, so in this version the strings are non-empty and contain no line breaks; they may contain spaces, digits, '#' and other symbols.

Input format: the first line is n, the number of strings. Each of the next n lines is one string.

Output format: run decode(encode(strs)) and print the resulting strings, one per line, in order.

Follow up: could you write a generalised algorithm that works on any possible set of characters?

## Examples

**Example 1**

```
Input:  strs = ["lint","code"]
Output: ["lint","code"]
```

One possible encoding writes the length, a '#', then the string: "4#lint4#code". Decoding reads the number up to '#', then exactly that many characters, so the list ["lint","code"] comes back.
**Example 2**

```
Input:  strs = ["we","say","#:","12#ab"]
Output: ["we","say","#:","12#ab"]
```

With length prefixes the encoding is "2#we3#say2##:5#12#ab". Because the decoder always jumps exactly the stated number of characters, the '#' and digits inside "#:" and "12#ab" are never confused with separators.
**Example 3**

```
Input:  strs = ["hello world"]
Output: ["hello world"]
```

A single string that contains a space is encoded and decoded unchanged.

## Constraints

- `1 <= strs.length <= 200`
- `1 <= strs[i].length <= 200`
- `strs[i] contains any of the 256 valid ASCII characters except line breaks`

## Hints

<details><summary>Hint 1</summary>

A plain separator breaks when a string contains it.

</details>

<details><summary>Hint 2</summary>

Prefix every string with its length and a marker, like "5#hello".

</details>

<details><summary>Hint 3</summary>

When decoding, read the length first, then take exactly that many characters.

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
2
lint
code
```

Expected output:

```
lint
code
```

