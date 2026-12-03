# Encode and Decode TinyURL

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: design, hash-table, string, hashing · Category: Hash Tables

> Brute force to optimized: a list of pairs searched on every decode versus random fixed length codes stored in hash maps.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/encode-and-decode-tinyurl  
Code editor: https://algorithmxlr8.io/solve-dsa/encode-and-decode-tinyurl

## 1. Problem Statement

**Problem Summary:** Build a URL shortener: encode(longUrl) returns a short URL, and decode(shortUrl) must return exactly the long URL that produced it. Any encoding scheme is allowed as long as the round trip is exact.

| Aspect | Detail |
|---|---|
| Input | Long URLs passed to encode, and short URLs from the same object passed to decode |
| Output | A short URL from encode, the original long URL from decode |
| Key Insight | The short code is only a key; a hash map from code to long URL makes decode a single lookup |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "There is no restriction on how your encode/decode algorithm should work" | Any unique key per URL works if you store the mapping |
| Get the original back from a short key | Hash map from code to long URL |
| Short output of fixed length | Random or base 62 codes over [a-zA-Z0-9] |
| The same object encodes and decodes | The mapping can live inside the object |

---

## 3. Understand the Problem

A short URL cannot hold all the information of an arbitrary long one, so decode cannot compute the original from the code alone. Instead the object remembers what it handed out: when encode creates a short code, it stores code to long URL, and decode extracts the code and looks it up. The only requirements are that two different long URLs never share a code and that decode returns the stored URL exactly. Everything else, such as how the code looks or how long it is, is a design choice.

> **Analogy: A Coat Check**
> 
> At a coat check you hand over a big coat and get a small numbered ticket. The ticket does not describe the coat; it is only a key. When you return the ticket, the attendant looks up the hook and gives back exactly your coat. encode is handing in the coat, the short URL is the ticket, and decode is collecting the coat.

---

## 4. Understand with Examples

### Example: url = "https://leetcode.com/problems/design-tinyurl"

encode might draw the code 4e9iAk, store 4e9iAk to the long URL, and return "http://tinyurl.com/4e9iAk". decode("http://tinyurl.com/4e9iAk") removes the prefix, looks up 4e9iAk and returns "https://leetcode.com/problems/design-tinyurl".

### Example: The same URL encoded twice

With a second map from long URL to code, the second encode returns the same short URL. Without it, the URL gets a second code. Both are valid because every code still decodes to the right URL.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A code only needs to be unique among the codes this object has handed out.  
>   
> Observation 2: decode is a lookup, so its speed depends entirely on how the pairs are stored.  
>   
> Observation 3: A counter is unique but predictable and grows in length; a random code from 62 characters stays short and is hard to guess.  
>   
> Observation 4: With a large code space, random collisions are rare, and a collision is fixed by drawing again.

So the real design questions are what the code looks like and how quickly we can find the long URL from it.

---

## 6. Brute Force Solution

Keep a list of (short URL, long URL) pairs. encode builds the short URL from the current size of the list, appends the pair and returns the short URL. decode walks the list until it finds the pair with a matching short URL and returns its long URL.

**python**

```python
class Codec:
    def __init__(self):
        self.pairs = []

    def encode(self, longUrl):
        shortUrl = "http://tinyurl.com/" + str(len(self.pairs))
        self.pairs.append((shortUrl, longUrl))
        return shortUrl

    def decode(self, shortUrl):
        for s, l in self.pairs:
            if s == shortUrl:
                return l
        return ""
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

class Codec {
    private List<String[]> pairs = new ArrayList<>();

    public String encode(String longUrl) {
        String shortUrl = "http://tinyurl.com/" + pairs.size();
        pairs.add(new String[]{shortUrl, longUrl});
        return shortUrl;
    }

    public String decode(String shortUrl) {
        for (String[] p : pairs) {
            if (p[0].equals(shortUrl)) return p[1];
        }
        return "";
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    vector<pair<string, string>> pairs;
public:
    string encode(string longUrl) {
        string shortUrl = "http://tinyurl.com/" + to_string(pairs.size());
        pairs.push_back({shortUrl, longUrl});
        return shortUrl;
    }

    string decode(string shortUrl) {
        for (auto& p : pairs) {
            if (p.first == shortUrl) return p.second;
        }
        return "";
    }
};
```

### Why the code is written this way

- The size of the list is a new number on every call, so every short URL is unique.
- Storing both strings in one pair keeps the mapping that decode needs.
- decode compares against every stored short URL, which is correct but slow.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(1) amortised for encode and O(n) string comparisons for decode, where n is the number of URLs encoded so far.  
> **Space:** O(total length of all URLs).

**Limitation:** decode is a linear search, which does not scale to millions of links, and the codes are sequential numbers, so anyone can find other people's links by counting.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> First fix decode: store the pairs in a hash map keyed by the code, so decode becomes one lookup. Then fix the codes: instead of a counter, draw 6 random characters from the 62 characters a to z, A to Z and 0 to 9. That gives 62^6, about 56.8 billion, possible codes, so collisions are rare, and when a drawn code is already taken we simply draw again. A second hash map from long URL to code lets encode return the existing short URL when the same long URL arrives again, which saves space.

Two hash maps and random fixed length codes make encode and decode constant time apart from hashing the strings, with short links that are hard to guess.

---

## 9. Optimized Solution

### Dry run for encode the design-tinyurl URL, encode the problemset URL, encode the design-tinyurl URL again, then decode both short URLs (the random codes shown are examples)

| Call | Code | codeToUrl | Returns |
|---|---|---|---|
| encode("https://leetcode.com/problems/design-tinyurl") | draw 4e9iAk (free) | {4e9iAk: .../problems/design-tinyurl} | http://tinyurl.com/4e9iAk |
| encode("https://leetcode.com/problemset/") | draw Zk02Qp (free) | {4e9iAk: ..., Zk02Qp: .../problemset/} | http://tinyurl.com/Zk02Qp |
| encode("https://leetcode.com/problems/design-tinyurl") | found 4e9iAk in urlToCode | unchanged | http://tinyurl.com/4e9iAk |
| decode("http://tinyurl.com/4e9iAk") | strip prefix: 4e9iAk | unchanged | https://leetcode.com/problems/design-tinyurl |
| decode("http://tinyurl.com/Zk02Qp") | strip prefix: Zk02Qp | unchanged | https://leetcode.com/problemset/ |

**python**

```python
import random
import string


class Codec:
    ALPHABET = string.ascii_letters + string.digits
    PREFIX = "http://tinyurl.com/"

    def __init__(self):
        self.code_to_url = {}
        self.url_to_code = {}

    def random_code(self):
        return "".join(random.choice(self.ALPHABET) for _ in range(6))

    def encode(self, longUrl):
        if longUrl in self.url_to_code:
            return self.PREFIX + self.url_to_code[longUrl]
        code = self.random_code()
        while code in self.code_to_url:
            code = self.random_code()
        self.code_to_url[code] = longUrl
        self.url_to_code[longUrl] = code
        return self.PREFIX + code

    def decode(self, shortUrl):
        return self.code_to_url[shortUrl[len(self.PREFIX):]]
```

**java**

```java
import java.util.HashMap;
import java.util.Map;
import java.util.Random;

class Codec {
    private static final String ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    private static final String PREFIX = "http://tinyurl.com/";
    private Map<String, String> codeToUrl = new HashMap<>();
    private Map<String, String> urlToCode = new HashMap<>();
    private Random random = new Random();

    private String randomCode() {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < 6; i++) sb.append(ALPHABET.charAt(random.nextInt(ALPHABET.length())));
        return sb.toString();
    }

    public String encode(String longUrl) {
        if (urlToCode.containsKey(longUrl)) return PREFIX + urlToCode.get(longUrl);
        String code = randomCode();
        while (codeToUrl.containsKey(code)) code = randomCode();
        codeToUrl.put(code, longUrl);
        urlToCode.put(longUrl, code);
        return PREFIX + code;
    }

    public String decode(String shortUrl) {
        return codeToUrl.get(shortUrl.substring(PREFIX.length()));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    const string alphabet = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    const string prefix = "http://tinyurl.com/";
    unordered_map<string, string> codeToUrl, urlToCode;
    mt19937 rng{random_device{}()};

    string randomCode() {
        string code;
        for (int i = 0; i < 6; i++) code += alphabet[rng() % alphabet.size()];
        return code;
    }
public:
    string encode(string longUrl) {
        auto it = urlToCode.find(longUrl);
        if (it != urlToCode.end()) return prefix + it->second;
        string code = randomCode();
        while (codeToUrl.count(code)) code = randomCode();
        codeToUrl[code] = longUrl;
        urlToCode[longUrl] = code;
        return prefix + code;
    }

    string decode(string shortUrl) {
        return codeToUrl[shortUrl.substr(prefix.size())];
    }
};
```

### Why This Works

Every code stored in codeToUrl is unique, because a new code is redrawn while it is already taken, and each code maps to the long URL it was created for. decode removes the fixed prefix, so it looks up exactly the code that encode generated and returns the stored long URL unchanged. The reverse map only decides which code a repeated URL gets; it never affects correctness.

> **Time and Space Complexity**
> 
> **Time:** O(L) expected per encode and decode, where L is the URL length, because hashing reads the string once. While the code space is mostly empty, a drawn code is free with very high probability, so the expected number of draws is about 1.  
> **Space:** O(total length of the distinct URLs encoded).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| List of pairs with linear decode | O(1) encode, O(n) decode | O(total length) | Only as a starting point. |
| Counter with a hash map | O(L) per call | O(total length) | Works, but codes are predictable and grow. |
| Random 6 character code with two hash maps | O(L) expected per call | O(total length) | Recommended: short, fixed length and hard to guess. |

---

## 11. Key Takeaways

Whenever a short key must stand for a long value, the key is only an index into storage: generate unique keys and keep a hash map from key to value. The quality of the design is in the key: fixed length, hard to guess, and a plan for collisions.

### Common Mistakes

- Trying to compress the URL so it can be decoded without storage, which cannot work for arbitrary long URLs.
- Using the hash code of the URL as the code without handling two URLs that share a hash.
- Forgetting to strip the http://tinyurl.com/ prefix before the lookup.
- Using a sequential counter in a real system, which lets anyone enumerate every link.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The same URL encoded twice | The same short URL or a new one; both decode correctly. |
| A random code that is already taken | Draw again until the code is unused. |
| A very long URL (10^4 characters) | Stored as it is; only the code is short. |
| URLs with query strings and special characters | Returned exactly, because nothing is parsed or rewritten. |

### Interview Tips

Talk through the trade offs: a counter (simple but predictable), a hash of the URL (deterministic but needs collision handling) and random codes (short and hard to guess, with a retry on collision). Then pick random codes with two maps and estimate the code space: 62^6 is about 56.8 billion.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now make it work across many servers"**, think: a shared key value store for the mapping, and unique code generation through counter ranges handed out to each server or random codes checked for uniqueness in the store.

### Interview Follow-up Questions

- How long should the code be to hold 10 billion links, and why?
- How would you add custom aliases chosen by the user?
- How would you expire links after a time limit?
- How would you spread the mapping across many machines?

### Pattern Connections

- Design TinyURL (the system design version of this problem).
- Two Sum (a hash map from a value to what you need later).
- Group Anagrams (choosing a good key for a hash map).

> **Complexity Summary**
> 
> A list of pairs makes decode O(n); hash maps with random fixed length codes make both calls O(L) expected, with storage proportional to the URLs.

---

## 12. Final Summary

- **Pattern:** hash map from a short key to a long value.
- **Code:** 6 random characters from [a-zA-Z0-9], redrawn on collision.
- **Reverse map:** long URL to code, to reuse codes.
- **Decode:** strip the prefix and look up the code.
- **Time:** O(L) expected per call; **Space:** O(total length).

---

# Practice in the code editor

## Problem

Note: This is a companion problem to the System Design problem: Design TinyURL.

TinyURL is a URL shortening service where you enter a URL such as https://leetcode.com/problems/design-tinyurl and it returns a short URL such as http://tinyurl.com/4e9iAk. Design a class to encode a URL and decode a tiny URL.

There is no restriction on how your encode/decode algorithm should work. You just need to ensure that a URL can be encoded to a tiny URL and the tiny URL can be decoded to the original URL.

Implement the Solution class:

- Solution() Initializes the object of the system.
- String encode(String longUrl) Returns a tiny URL for the given longUrl.
- String decode(String shortUrl) Returns the original long URL for the given shortUrl. It is guaranteed that the given shortUrl was encoded by the same object.

On this website one object encodes every URL of the input, and the judge checks decode(encode(url)) for each one. The short code itself is implementation specific (a counter, a random code or a hash are all valid), so it is never printed. Only the decoded URL is printed, and it must be exactly the original URL.

Input format: the first line is n, the number of URLs. Each of the next n lines is one URL. All of them are encoded by the same object.

Output format: n lines. Line i is decode(encode(url_i)), which must be exactly url_i.

## Examples

**Example 1**

```
Input:  url = "https://leetcode.com/problems/design-tinyurl"
Output: "https://leetcode.com/problems/design-tinyurl"
```

Solution obj = new Solution(); string tiny = obj.encode(url) returns the encoded tiny url, and string ans = obj.decode(tiny) returns the original url after decoding it.
**Example 2**

```
Input:  urls = ["https://en.wikipedia.org/wiki/URL_shortening","https://leetcode.com/problemset/","https://en.wikipedia.org/wiki/URL_shortening"]
Output: ["https://en.wikipedia.org/wiki/URL_shortening","https://leetcode.com/problemset/","https://en.wikipedia.org/wiki/URL_shortening"]
```

All three URLs are encoded by the same object and then decoded. The repeated URL may get the same short URL again or a new one; either way it decodes back to the original.

## Constraints

- `1 <= url.length <= 10^4`
- `url is guaranteed to be a valid URL.`
- `On this website 1 <= n <= 100.`

## Hints

<details><summary>Hint 1</summary>

Any scheme works as long as decode can find the long URL from the short one, so the heart of the design is a hash map from short code to long URL.

</details>

<details><summary>Hint 2</summary>

A counter gives unique codes but makes them predictable and growing. A random code of 6 characters from [a-zA-Z0-9] has 62^6, about 5.7 * 10^10, possibilities.

</details>

<details><summary>Hint 3</summary>

If a random code is already taken, draw again. Keep a second map from long URL to code if the same URL should always get the same short URL.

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
1
https://leetcode.com/problems/design-tinyurl
```

Expected output:

```
https://leetcode.com/problems/design-tinyurl
```
**Test 2**

Input:

```
3
https://en.wikipedia.org/wiki/URL_shortening
https://leetcode.com/problemset/
https://en.wikipedia.org/wiki/URL_shortening
```

Expected output:

```
https://en.wikipedia.org/wiki/URL_shortening
https://leetcode.com/problemset/
https://en.wikipedia.org/wiki/URL_shortening
```

