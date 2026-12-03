# Introduction to Strings

> Understand what strings are, how characters are stored, and basic string operations

Source: https://algorithmxlr8.io/dsa-topic/strings-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/strings-introduction-1894a0c28004a82f969e.mp4)

[![Video lesson](images/strings-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/strings-introduction-1894a0c28004a82f969e.mp4)

## Introduction

A **string** is a sequence of characters stored one after another in memory. A word, a sentence and a whole file of text are all strings. A **character** is one letter, digit, space or symbol.

Think of a row of numbered lockers with one letter in each. To get the fourth letter you walk straight to locker 3 (numbering starts at 0). You do not open the lockers before it.

Almost every program works with strings, from user names to web addresses. In interviews they are among the most common question types. Most string questions reuse array ideas such as two pointers, sliding window, hash maps and stacks.

By the end you will know what each string operation really costs and which pattern fits a string question.

![The string hello stored as five cells: h at index 0, e at 1, l at 2, l at 3 and o at 4, length 5](images/strings-introduction/01-overview-da0e1b6d.png)

*The string hello: five characters at indexes 0 to 4.*

## 1. The Problem It Solves

Programs need to keep text and answer questions about it quickly. Take the word `hello`. What is its fourth letter? How many vowels does it have? Does it read the same backwards?

A computer can only store numbers. So we need two things. One is a rule that turns every character into a number. The other is a layout that keeps the characters in order.

### The Naive Way

One simple layout is a chain, like a linked list. Every letter keeps a link to the next letter. To reach the letter at index 3 you start at h and follow the links to e, l and then l.

![A chain of letters from h to null. The second l at index 3 is reached after 3 hops from h.](images/strings-introduction/02-naive-chain-e25f94c2.png)

*In a chain, reaching index 3 takes 3 hops from the start.*

### Why the Naive Way Is Slow

Reaching index i costs i hops, so reading one letter is O(n) for a text of n letters. Checking whether a word reads the same backwards means jumping between both ends. In a chain that reads n letters at O(n) each, which is O(n²) work.

Every link also needs extra memory. We want a layout where any letter is one step away.

## 2. The Core Idea

A string is an **array of characters**. The characters sit side by side in one unbroken block of memory, in the same order as in the text. Memory like this is called **contiguous** memory.

Each character is stored as a number called its **character code**. In `hello`, h is 104, e is 101, l is 108 and o is 111.

![The five characters of hello with their codes 104, 101, 108, 108 and 111 below them](images/strings-introduction/03-char-codes-ae62b09d.png)

*Each character is a number, and the numbers sit side by side.*

Why does this make reading fast? Every character slot has the same size, so the computer finds `s[i]` with one calculation: start address + i × size of one slot. There is nothing to walk through, so reading any character is **O(1)**.

> 💡 **A string is an array of character codes.** Everything you know about arrays works on strings: indexes, O(1) reads, loops and two pointers.

The one big difference from arrays is that in most languages a string cannot be changed after it is made. Section 4 shows why that matters for speed.

## 3. How Strings Are Stored

The positions in a string are called **indexes**. They start at 0, so a string of **length** n (n characters) has indexes 0 to n − 1.

Take `word = "python"`. Its length is 6. `word[0]` is p, `word[3]` is h, and the last character `word[5]` is n.

![The string python with word0 pointing to p, word3 to h and wordn − 1 to n at index 5](images/strings-introduction/04-index-access-4caeee8c.png)

*Any index is read directly. The last one is n − 1 = 5.*

Python can also count from the end with `word[-1]`, and C# with `word[^1]`. The form that works in every language is `word[n − 1]`.

### Character Codes

The basic code table for English letters, digits and symbols is **ASCII**. It gives each of 128 characters a number from 0 to 127.

| Characters | Codes |
|---|---|
| 'A' to 'Z' | 65 to 90 |
| 'a' to 'z' | 97 to 122 |
| '0' to '9' | 48 to 57 |
| space | 32 |

The letters are in order, so `ch − 'a'` turns a lowercase letter into a number from 0 to 25. For example 'c' − 'a' = 99 − 97 = 2. Many string problems use this trick to index a count array of 26 slots.

**Unicode** extends ASCII to the characters of every language, plus emoji. Its first 128 codes are the same as ASCII.

> **Note:** In C++ and Go, `s[i]` is one byte, not one letter. Text is usually stored as UTF-8. There a letter like é takes 2 bytes, so `len("café")` is 5 in Go. Java and C# index 2 byte units. Python indexes whole Unicode characters. For plain English letters all five behave the same.

## 4. Mutable vs Immutable Strings

A **mutable** string can be changed in place. An **immutable** string can never change after it is created, so every change builds a new string.

| Language | String type | Mutable | Mutable helper |
|---|---|---|---|
| C++ | std::string | yes | not needed |
| Java | String | no | StringBuilder |
| Python | str | no | list of characters, then join |
| C# | string | no | StringBuilder |
| Go | string | no | []byte or strings.Builder |

So with `s = "cat"`, writing `s[0] = 'b'` raises an error in Python and does not compile in Java, C# or Go. To get bat you build a new string, for example `"b" + s[1:]` in Python.

![Writing s0 = 'b' on the string cat gives an error in Python, Java, C# and Go. Building a new string gives bat in new memory.](images/strings-introduction/05-immutable-c9269acd.png)

*An immutable string is never edited. A new string is built instead.*

Why make strings immutable? Many variables can safely share one string because nobody can change it. A string used as a hash map key also stays valid, since its hash never changes.

### The Cost of Building With Plus

Because an immutable string cannot grow, `result = result + ch` copies all the old characters into a new string every time. Build dsa one letter at a time and the copies add up.

![Building dsa with plus: d copies 1 character, ds copies 2, dsa copies 3](images/strings-introduction/06-concat-loop-3919b328.png)

*Each + copies the whole string so far: 1 + 2 + 3 = 6 copies.*

| Step | Adds | New string | Characters copied |
|---|---|---|---|
| 1 | d | d | 1 |
| 2 | s | ds | 2 |
| 3 | a | dsa | 3 |
| Total |  |  | 6 |

For n characters that is 1 + 2 + ... + n = n(n + 1) / 2 copies, which is **O(n²)**. For 100,000 characters that is about 5 billion copies.

> 💡 **Never build a long string with + in a loop** in Java, Python, C# or Go. Collect the pieces in a builder (StringBuilder, a list with join, strings.Builder) and make the string once at the end. That is O(n).

> **Note:** C++ `std::string` is mutable, so `result += ch` appends in place there and costs O(1) on average. Writing `result = result + ch` still makes a copy, even in C++.

## 5. Common String Operations

These five operations appear in almost every string solution. Knowing the cost of each one lets you judge the speed of any solution.

### Accessing a Character

Reading `s[i]` is O(1), as the core idea showed. Java writes it as `s.charAt(i)`. The other four languages write `s[i]`.

### Traversal

**Traversal** means visiting every character once, from left to right. You use it to count, search or transform text. It costs O(n).

For example, `countVowels("hello world")` checks all 11 characters. It finds three vowels (e, o and o) and returns 3.

### Slicing

A **substring** is a block of neighbouring characters inside a string. Taking one out is called **slicing**. In `abcdefgh`, the substring from index 2 to index 5 is cdef.

![The string abcdefgh with indexes 2 to 5 (c, d, e, f) highlighted as the slice, making the new string cdef](images/strings-introduction/07-slicing-00039825.png)

*The slice from index 2 to 5 copies 4 characters into a new string.*

Slicing copies the k characters it takes, so it costs O(k). In the worst case that is O(n). Go is the exception: `s[2:6]` shares the same bytes and costs O(1).

Watch the arguments. C++ `substr(2, 4)` and C# `Substring(2, 4)` mean start 2, length 4. Java `substring(2, 6)` and `s[2:6]` in Python and Go mean start 2 and end 6. The end index itself is left out. All five give cdef.

### Concatenation

**Concatenation** joins two strings into one. Joining strings of length m and n copies both into new memory, so it costs O(m + n).

Inside a loop, use a builder as section 4 showed. `buildString` below turns the letters d, s and a into dsa in O(n).

### Searching

To check whether a pattern appears in a string, the simple method tries every start position and compares character by character. For a string of length n and a pattern of length m that is O(n × m) in the worst case.

The built in methods (`find`, `indexOf`, `in`, `Contains`, `strings.Index`) return the first index where the pattern starts, or a not found value. In `the quick brown fox`, quick starts at index 4 and cat is not found. Some libraries use faster algorithms inside, but plan for O(n × m) unless the docs promise more.

`stringBasics` runs all five operations on the examples above. `countVowels` is the traversal and `buildString` uses a builder. Python uses snake_case names and C# uses PascalCase.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

using namespace std;

int countVowels(const string& s) {
    int vowels = 0;
    for (char ch : s) {
        if (ch == 'a' || ch == 'e' || ch == 'i' || ch == 'o' || ch == 'u') {
            vowels++;
        }
    }
    return vowels;
}

string buildString(const vector<char>& chars) {
    string result;
    for (char ch : chars) {
        result += ch;
    }
    return result;
}

void stringBasics() {
    string word = "python";
    cout << word[0] << endl;
    cout << word[3] << endl;
    cout << word[word.length() - 1] << endl;

    cout << "Vowels found: " << countVowels("hello world") << endl;

    string s = "abcdefgh";
    cout << s.substr(2, 4) << endl;
    cout << s.substr(0, 3) << endl;
    cout << s.substr(5) << endl;

    cout << buildString({'d', 's', 'a'}) << endl;

    string text = "the quick brown fox";
    cout << boolalpha << (text.find("fox") != string::npos) << endl;
    cout << text.find("quick") << endl;
    size_t pos = text.find("cat");
    cout << (pos == string::npos ? -1 : (int)pos) << endl;
}

int main() {
    stringBasics();
    return 0;
}

```

**java**

```java
public class Main {
    static int countVowels(String s) {
        int vowels = 0;
        for (char ch : s.toCharArray()) {
            if (ch == 'a' || ch == 'e' || ch == 'i' || ch == 'o' || ch == 'u') {
                vowels++;
            }
        }
        return vowels;
    }

    static String buildString(char[] chars) {
        StringBuilder result = new StringBuilder();
        for (char ch : chars) {
            result.append(ch);
        }
        return result.toString();
    }

    static void stringBasics() {
        String word = "python";
        System.out.println(word.charAt(0));
        System.out.println(word.charAt(3));
        System.out.println(word.charAt(word.length() - 1));

        System.out.println("Vowels found: " + countVowels("hello world"));

        String s = "abcdefgh";
        System.out.println(s.substring(2, 6));
        System.out.println(s.substring(0, 3));
        System.out.println(s.substring(5));

        System.out.println(buildString(new char[] {'d', 's', 'a'}));

        String text = "the quick brown fox";
        System.out.println(text.contains("fox"));
        System.out.println(text.indexOf("quick"));
        System.out.println(text.indexOf("cat"));
    }

    public static void main(String[] args) {
        stringBasics();
    }
}

```

**python**

```python
def count_vowels(s):
    vowels = 0
    for ch in s:
        if ch in "aeiou":
            vowels += 1
    return vowels


def build_string(chars):
    result = []
    for ch in chars:
        result.append(ch)
    return "".join(result)


def string_basics():
    word = "python"
    print(word[0])
    print(word[3])
    print(word[len(word) - 1])

    print(f"Vowels found: {count_vowels('hello world')}")

    s = "abcdefgh"
    print(s[2:6])
    print(s[0:3])
    print(s[5:])

    print(build_string(["d", "s", "a"]))

    text = "the quick brown fox"
    print("fox" in text)
    print(text.find("quick"))
    print(text.find("cat"))


if __name__ == "__main__":
    string_basics()

```

**csharp**

```csharp
using System;
using System.Text;

class Program
{
    static int CountVowels(string s)
    {
        int vowels = 0;
        foreach (char ch in s)
        {
            if (ch == 'a' || ch == 'e' || ch == 'i' || ch == 'o' || ch == 'u')
            {
                vowels++;
            }
        }
        return vowels;
    }

    static string BuildString(char[] chars)
    {
        StringBuilder result = new StringBuilder();
        foreach (char ch in chars)
        {
            result.Append(ch);
        }
        return result.ToString();
    }

    static void StringBasics()
    {
        string word = "python";
        Console.WriteLine(word[0]);
        Console.WriteLine(word[3]);
        Console.WriteLine(word[word.Length - 1]);

        Console.WriteLine("Vowels found: " + CountVowels("hello world"));

        string s = "abcdefgh";
        Console.WriteLine(s.Substring(2, 4));
        Console.WriteLine(s.Substring(0, 3));
        Console.WriteLine(s.Substring(5));

        Console.WriteLine(BuildString(new char[] { 'd', 's', 'a' }));

        string text = "the quick brown fox";
        Console.WriteLine(text.Contains("fox"));
        Console.WriteLine(text.IndexOf("quick", StringComparison.Ordinal));
        Console.WriteLine(text.IndexOf("cat", StringComparison.Ordinal));
    }

    static void Main()
    {
        StringBasics();
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func countVowels(s string) int {
	vowels := 0
	for _, ch := range s {
		if ch == 'a' || ch == 'e' || ch == 'i' || ch == 'o' || ch == 'u' {
			vowels++
		}
	}
	return vowels
}

func buildString(chars []byte) string {
	var result strings.Builder
	for _, ch := range chars {
		result.WriteByte(ch)
	}
	return result.String()
}

func stringBasics() {
	word := "python"
	fmt.Println(string(word[0]))
	fmt.Println(string(word[3]))
	fmt.Println(string(word[len(word)-1]))

	fmt.Println("Vowels found:", countVowels("hello world"))

	s := "abcdefgh"
	fmt.Println(s[2:6])
	fmt.Println(s[0:3])
	fmt.Println(s[5:])

	fmt.Println(buildString([]byte{'d', 's', 'a'}))

	text := "the quick brown fox"
	fmt.Println(strings.Contains(text, "fox"))
	fmt.Println(strings.Index(text, "quick"))
	fmt.Println(strings.Index(text, "cat"))
}

func main() {
	stringBasics()
}

```

- It prints p, h and n for the three reads. Then it prints Vowels found: 3 and the slices cdef, abc and fgh. Last come dsa and the search results true, 4 and -1.
- C++ `find` returns `string::npos` when nothing is found, so the code turns it into -1 to match the others. Python and C# print True with a capital T.
- `buildString` uses `+=` on a C++ string because it is mutable. The other four languages use a builder, which in Python is a list with `join`.

## 6. Common Interview Patterns

Most string questions are solved with one of four patterns. You already know them from arrays. Here is how each one looks on text.

### Two Pointers

Put one pointer at each end and move them towards each other. It fits palindrome checks and reversing a string. A **palindrome** reads the same forwards and backwards, like level or racecar.

Each step compares `s[left]` with `s[right]`. A mismatch means it is not a palindrome. A match moves both pointers inward. Section 7 walks through racecar step by step. It takes O(n) time and O(1) extra space.

### Sliding Window

A **window** is the substring between two indexes, `left` and `right`. You grow it on the right and shrink it on the left when a rule breaks. It answers longest or shortest substring questions.

Example: the longest substring without a repeated character in `abcabcbb`. The window grows over a, b and c to abc, length 3.

![The string abcabcbb with the window over indexes 0 to 2 holding abc, all unique, best 3](images/strings-introduction/08-window-abc-eaf36152.png)

*The window abc has no repeats, so best = 3.*

Then the a at index 3 enters, but an a is already inside. So we shrink from the left. The a at index 0 leaves and the window becomes bca, which is still of length 3.

![The a at index 0 leaves and the a at index 3 enters, giving the window bca over indexes 1 to 3](images/strings-introduction/09-window-bca-627ec640.png)

*A repeat enters, so the window shrinks from the left to bca.*

If you keep going the same way, no window ever grows past 3 characters. So the answer is 3. The sliding window docs cover this pattern in full.

### Hash Map or Count Array

A **hash map** stores key and value pairs with O(1) average lookup. With characters as keys and counts as values, you can count every letter in one pass.

Two strings are **anagrams** if they use the same letters the same number of times, like listen and silent. Add 1 for each letter of the first string, subtract 1 for each letter of the second, and check that every count is back to 0.

| Letter | Count after listen | Count after silent |
|---|---|---|
| l | 1 | 0 |
| i | 1 | 0 |
| s | 1 | 0 |
| t | 1 | 0 |
| e | 1 | 0 |
| n | 1 | 0 |

For hello and world the counts end as h 1, e 1, l 1, o 0, w −1, r −1 and d −1, so they are not anagrams. When the input is only lowercase English letters, an array of 26 counts indexed by `ch − 'a'` does the same job.

### Stack

A **stack** is a pile where the last item in is the first one out. You push onto the top and you pop from the top. It fits problems where a new character can cancel the one before it, such as removing adjacent duplicates or matching brackets.

To remove adjacent duplicates, look at each character in turn. If it equals the top of the stack, pop. Otherwise push it. Section 7 runs this on abbaca.

> 💡 **Strings are arrays of characters**, so the array patterns carry over directly. Spot the pattern first, then write the loop.

## 7. Step by Step Example

We will dry run two functions from the code: `isPalindrome("racecar")` with two pointers, and `removeAdjacentDuplicates("abbaca")` with a stack.

### Palindrome Check on Racecar

racecar has 7 characters at indexes 0 to 6. Start with `left = 0` and `right = 6`. The loop runs while `left < right`.

### Compare the Ends

`s[0]` is r and `s[6]` is r. They match, so `left` becomes 1 and `right` becomes 5.

![racecar with left at index 0 and right at index 6, both r, a match](images/strings-introduction/10-palindrome-step-1-e42ed2c9.png)

*The first pair, r and r, match. Both pointers move inward.*

### Move Inward

`s[1]` is a and `s[5]` is a. They match, so `left` becomes 2 and `right` becomes 4.

![racecar with indexes 0 and 6 matched, left at index 1 and right at index 5, both a](images/strings-introduction/11-palindrome-step-2-5e0aa551.png)

*The next pair, a and a, match. The pointers move again.*

### The Last Pair

`s[2]` is c and `s[4]` is c. They match, so `left` and `right` both become 3. Now `left < right` is false. The loop stops and the function returns **true**. The middle e has no partner, so it is never compared.

![racecar with left at index 2 and right at index 4, both c, the middle e at index 3, result palindrome](images/strings-introduction/12-palindrome-end-8ab1a774.png)

*The last pair, c and c, match and the pointers meet at index 3. So racecar is a palindrome.*

| Step | left | right | Compare | Result |
|---|---|---|---|---|
| 1 | 0 | 6 | r and r | match |
| 2 | 1 | 5 | a and a | match |
| 3 | 2 | 4 | c and c | match |
| end | 3 | 3 | none | loop stops, true |

That is 3 comparisons for 7 characters, about n / 2. For hello the first comparison is h and o. They do not match, so the function returns false at once.

### Removing Adjacent Duplicates in Abbaca

Go through abbaca from left to right. If the character equals the top of the stack, pop it. Otherwise push the character.

| Step | Character | Top of stack | Action | Stack after |
|---|---|---|---|---|
| 1 | a | empty | push | a |
| 2 | b | a | push | ab |
| 3 | b | b | pop | a |
| 4 | a | a | pop | empty |
| 5 | c | empty | push | c |
| 6 | a | c | push | ca |

The stack ends as ca, so the answer is **ca**. Look at step 4. Once bb was removed, the two a's became neighbours and cancelled too. The stack handles that chain reaction automatically.

The same rule turns azxxzy into ay. First xx cancels and then zz cancels. Only a and y are left.

## 8. Code Implementation

`isPalindrome` returns true when the string reads the same both ways. `isAnagram` returns true when two strings have the same letter counts. `removeAdjacentDuplicates` returns what is left after equal neighbours cancel.

C# uses PascalCase names and Python uses snake_case names. The stack is a string in C++, a StringBuilder in Java and C#, a list in Python and a byte slice in Go.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>

using namespace std;

bool isPalindrome(const string& s) {
    int left = 0;
    int right = (int)s.length() - 1;
    while (left < right) {
        if (s[left] != s[right]) {
            return false;
        }
        left++;
        right--;
    }
    return true;
}

bool isAnagram(const string& s, const string& t) {
    if (s.length() != t.length()) {
        return false;
    }
    unordered_map<char, int> count;
    for (char ch : s) {
        count[ch]++;
    }
    for (char ch : t) {
        count[ch]--;
    }
    for (auto& p : count) {
        if (p.second != 0) {
            return false;
        }
    }
    return true;
}

string removeAdjacentDuplicates(const string& s) {
    string stack;
    for (char ch : s) {
        if (!stack.empty() && stack.back() == ch) {
            stack.pop_back();
        } else {
            stack.push_back(ch);
        }
    }
    return stack;
}

int main() {
    cout << boolalpha;
    cout << isPalindrome("racecar") << endl;
    cout << isPalindrome("hello") << endl;
    cout << isAnagram("listen", "silent") << endl;
    cout << isAnagram("hello", "world") << endl;
    cout << removeAdjacentDuplicates("abbaca") << endl;
    cout << removeAdjacentDuplicates("azxxzy") << endl;
    return 0;
}

```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    static boolean isPalindrome(String s) {
        int left = 0;
        int right = s.length() - 1;
        while (left < right) {
            if (s.charAt(left) != s.charAt(right)) {
                return false;
            }
            left++;
            right--;
        }
        return true;
    }

    static boolean isAnagram(String s, String t) {
        if (s.length() != t.length()) {
            return false;
        }
        Map<Character, Integer> count = new HashMap<>();
        for (char ch : s.toCharArray()) {
            count.merge(ch, 1, Integer::sum);
        }
        for (char ch : t.toCharArray()) {
            count.merge(ch, -1, Integer::sum);
        }
        for (int v : count.values()) {
            if (v != 0) {
                return false;
            }
        }
        return true;
    }

    static String removeAdjacentDuplicates(String s) {
        StringBuilder stack = new StringBuilder();
        for (char ch : s.toCharArray()) {
            if (stack.length() > 0 && stack.charAt(stack.length() - 1) == ch) {
                stack.deleteCharAt(stack.length() - 1);
            } else {
                stack.append(ch);
            }
        }
        return stack.toString();
    }

    public static void main(String[] args) {
        System.out.println(isPalindrome("racecar"));
        System.out.println(isPalindrome("hello"));
        System.out.println(isAnagram("listen", "silent"));
        System.out.println(isAnagram("hello", "world"));
        System.out.println(removeAdjacentDuplicates("abbaca"));
        System.out.println(removeAdjacentDuplicates("azxxzy"));
    }
}

```

**python**

```python
def is_palindrome(s):
    left = 0
    right = len(s) - 1
    while left < right:
        if s[left] != s[right]:
            return False
        left += 1
        right -= 1
    return True


def is_anagram(s, t):
    if len(s) != len(t):
        return False
    count = {}
    for ch in s:
        count[ch] = count.get(ch, 0) + 1
    for ch in t:
        count[ch] = count.get(ch, 0) - 1
    for v in count.values():
        if v != 0:
            return False
    return True


def remove_adjacent_duplicates(s):
    stack = []
    for ch in s:
        if stack and stack[-1] == ch:
            stack.pop()
        else:
            stack.append(ch)
    return "".join(stack)


if __name__ == "__main__":
    print(is_palindrome("racecar"))
    print(is_palindrome("hello"))
    print(is_anagram("listen", "silent"))
    print(is_anagram("hello", "world"))
    print(remove_adjacent_duplicates("abbaca"))
    print(remove_adjacent_duplicates("azxxzy"))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

class Program
{
    static bool IsPalindrome(string s)
    {
        int left = 0;
        int right = s.Length - 1;
        while (left < right)
        {
            if (s[left] != s[right])
            {
                return false;
            }
            left++;
            right--;
        }
        return true;
    }

    static bool IsAnagram(string s, string t)
    {
        if (s.Length != t.Length)
        {
            return false;
        }
        Dictionary<char, int> count = new Dictionary<char, int>();
        foreach (char ch in s)
        {
            count.TryGetValue(ch, out int current);
            count[ch] = current + 1;
        }
        foreach (char ch in t)
        {
            count.TryGetValue(ch, out int current);
            count[ch] = current - 1;
        }
        foreach (int v in count.Values)
        {
            if (v != 0)
            {
                return false;
            }
        }
        return true;
    }

    static string RemoveAdjacentDuplicates(string s)
    {
        StringBuilder stack = new StringBuilder();
        foreach (char ch in s)
        {
            if (stack.Length > 0 && stack[stack.Length - 1] == ch)
            {
                stack.Remove(stack.Length - 1, 1);
            }
            else
            {
                stack.Append(ch);
            }
        }
        return stack.ToString();
    }

    static void Main()
    {
        Console.WriteLine(IsPalindrome("racecar"));
        Console.WriteLine(IsPalindrome("hello"));
        Console.WriteLine(IsAnagram("listen", "silent"));
        Console.WriteLine(IsAnagram("hello", "world"));
        Console.WriteLine(RemoveAdjacentDuplicates("abbaca"));
        Console.WriteLine(RemoveAdjacentDuplicates("azxxzy"));
    }
}

```

**go**

```go
package main

import "fmt"

func isPalindrome(s string) bool {
	left := 0
	right := len(s) - 1
	for left < right {
		if s[left] != s[right] {
			return false
		}
		left++
		right--
	}
	return true
}

func isAnagram(s string, t string) bool {
	if len(s) != len(t) {
		return false
	}
	count := map[rune]int{}
	for _, ch := range s {
		count[ch]++
	}
	for _, ch := range t {
		count[ch]--
	}
	for _, v := range count {
		if v != 0 {
			return false
		}
	}
	return true
}

func removeAdjacentDuplicates(s string) string {
	stack := []byte{}
	for i := 0; i < len(s); i++ {
		ch := s[i]
		if len(stack) > 0 && stack[len(stack)-1] == ch {
			stack = stack[:len(stack)-1]
		} else {
			stack = append(stack, ch)
		}
	}
	return string(stack)
}

func main() {
	fmt.Println(isPalindrome("racecar"))
	fmt.Println(isPalindrome("hello"))
	fmt.Println(isAnagram("listen", "silent"))
	fmt.Println(isAnagram("hello", "world"))
	fmt.Println(removeAdjacentDuplicates("abbaca"))
	fmt.Println(removeAdjacentDuplicates("azxxzy"))
}

```

- `right` starts at the last index, length − 1. The loop stops when the pointers meet or cross, so the middle character of an odd length string is never compared with itself. In C++ the length is cast to int first, so an empty string gives −1 instead of a huge unsigned number.
- `isAnagram` compares the lengths first. Strings of different lengths can never be anagrams, and the check skips the counting work.
- The first loop adds 1 for each character of `s`, the second subtracts 1 for each character of `t`, and the last loop checks that every count is 0. Go ranges over runes (whole Unicode characters), so its map uses rune keys.
- In `removeAdjacentDuplicates` the top of the stack is its last character. The empty check comes first, so the code never reads the top of an empty stack.
- `isPalindrome("racecar")` returns true and `isPalindrome("hello")` false. `isAnagram("listen", "silent")` returns true and `isAnagram("hello", "world")` false. `removeAdjacentDuplicates` gives ca for abbaca and ay for azxxzy, the same as the dry runs. Python and C# print True and False with a capital letter.

## 9. Time and Space Complexity

Here n is the length of the string, m the length of a second string or pattern, and k the length of a slice.

| Operation | Time | Space | Why |
|---|---|---|---|
| Read s[i] | O(1) | O(1) | start + i × slot size |
| Length | O(1) | O(1) | stored with the string |
| Traversal | O(n) | O(1) | each character once |
| Slice of k characters | O(k) | O(k) | copies k characters |
| Concatenate two strings | O(n + m) | O(n + m) | copies both |
| Build with + in a loop | O(n²) | O(n) | copies 1 + 2 + ... + n |
| Build with a builder | O(n) | O(n) | each character added once |
| Simple search | O(n × m) | O(1) | up to m checks per start |
| Compare two strings | O(n) | O(1) | character by character |
| isPalindrome | O(n) | O(1) | n / 2 comparisons |
| isAnagram | O(n) | O(d) | d distinct characters |
| removeAdjacentDuplicates | O(n) | O(n) | push once, pop at most once |

Length is O(1) in all five languages because each string keeps its length next to the characters. Go slices are the one exception in the slice row: they share memory and cost O(1).

For `isAnagram`, d is the number of distinct characters in the map. With lowercase English letters d ≤ 26, so the space is O(1).

`removeAdjacentDuplicates` pops inside the loop. Each character is pushed once and popped at most once. So the total work is O(n). In the worst case, such as abcdef, nothing cancels and the stack holds all n characters.

## 10. Common Mistakes

These are the bugs beginners hit most often with strings.

- **Building a string with + in a loop.** In Java, Python, C# and Go every + copies the whole string. The total is O(n²). Fix: use StringBuilder, a list with join, or strings.Builder.
- **Trying to change a character of an immutable string.** `s[0] = 'b'` fails in Python, Java, C# and Go. Fix: convert to a character array (`toCharArray`, `list(s)`, `ToCharArray`, `[]byte(s)`), change it, then convert back.
- **Reading one past the end.** The last index is n − 1, so `s[n]` is out of range. Fix: loop while `i < n` and remember that slice ends are left out.
- **Mixing up substring arguments.** C++ `substr(2, 4)` takes a length, Java `substring(2, 6)` takes an end. Fix: check which one your language uses. Both give cdef from abcdefgh.
- **Comparing strings with == in Java.** In Java, == checks whether two variables point to the same object. It does not check whether the text is equal. Fix: use `a.equals(b)`. C++, Python, C# and Go compare the text with ==.
- **Assuming one character is one byte.** In C++ and Go, `s[i]` is a byte and é takes 2 bytes in UTF-8. Fix: for non English text, loop over runes in Go and use a Unicode aware type or library in C++.

## 11. When To Use It

Any problem with text input is a string problem. These signals tell you which tool to reach for.

- You must read, count or compare characters of a word or sentence: index and traverse it like an array.
- The question says palindrome, reverse, or compare from both ends: **two pointers**.
- It asks for the **longest** or **shortest substring** that follows a rule: **sliding window**.
- It talks about anagrams, frequency, or the first unique character: **hash map** or a count array of 26.
- Neighbours cancel, brackets must match, or the last character can be undone: **stack**.
- You must build a long output string: use a **builder**, never + in a loop.

![Decision chart that picks sliding window, two pointers, a hash map or a stack for a string question](images/strings-introduction/13-when-to-use-74dc0d44.png)

*Ask these four questions in order to pick a string pattern.*

### Classic Problems

- Valid Palindrome, LeetCode 125 (two pointers)
- Valid Anagram, LeetCode 242 (hash map or count array)
- Longest Substring Without Repeating Characters, LeetCode 3 (sliding window, the abcabcbb example)
- Remove All Adjacent Duplicates In String, LeetCode 1047 (stack, the abbaca example)
- Valid Parentheses, LeetCode 20 (stack)

## 12. Key Takeaways

- A string is an array of character codes stored side by side, so `s[i]` is O(1) and indexes run from 0 to n − 1.
- Characters are numbers: in ASCII 'a' is 97, and `ch − 'a'` maps lowercase letters to 0 to 25.
- Strings are immutable in Java, Python, C# and Go. In C++ they are mutable. Changing an immutable string means building a new one.
- Building a string with + in a loop is O(n²). A builder or join makes it O(n).
- Slicing k characters costs O(k), simple search O(n × m) and comparing two strings O(n).
- Most string problems use four array patterns: two pointers, sliding window, hash map counts and a stack.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Is Subsequence](https://leetcode.com/problems/is-subsequence/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/is-subsequence.md) |
| 2 | [Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dsa%20Foundation/valid-palindrome.md) |
| 3 | [Longest Common Prefix](https://leetcode.com/problems/longest-common-prefix/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/longest-common-prefix.md) |
| 4 | [Zigzag Conversion](https://leetcode.com/problems/zigzag-conversion/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dsa%20Foundation/zigzag-conversion.md) |
| 5 | [Reverse Words in a String](https://leetcode.com/problems/reverse-words-in-a-string/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/reverse-words-in-a-string.md) |
| 6 | [Guess the Word](https://leetcode.com/problems/guess-the-word/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/guess-the-word.md) |
