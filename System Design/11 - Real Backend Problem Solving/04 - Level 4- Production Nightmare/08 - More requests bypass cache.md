# More Requests Bypass Cache

*Level 4: Production Nightmare* · Tags: Caching, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/more-requests-bypass-cache

**The Cache Stampede**

🕒 *Wednesday, 2:45 PM*

*A burst of legitimate cache misses. Now the cache never returns a hit again.*

During the mass-expiry event, a handful of requests genuinely missed the cache in a row, which is expected and fine. But something latched, some kind of overly aggressive protective behavior, and now every request, even ones for keys that are sitting right there in the cache, is being treated as a miss and sent straight to the database.

### Contract

- CacheLayer.get(cache, key) must check the cache and return HIT if the key is present, MISS otherwise.
- A recent run of misses must never cause the cache to stop being checked for later requests.
- Every individual lookup must be judged only on whether ITS OWN key is currently in the cache, independent of how many misses happened before it.

### Input

First line: space-separated keys currently present in the cache. Second line: number of lookup requests, n. Next n lines: the key being looked up.

### Output

One line: the result of every lookup (HIT or MISS), in order, comma-separated.

### Sample

```json
{
  "stdin": "key1\n4\nmiss1\nmiss2\nmiss3\nkey1\n",
  "expected": "MISS,MISS,MISS,HIT"
}
```

### Sample explanation

Three misses in a row for keys that genuinely aren't cached, then a lookup for key1, which IS cached, must still return HIT regardless of the preceding miss streak.

### Starter code: javascript

```javascript
// BUG: once enough misses happen in a row, permanently flips into
// "bypass" mode and stops checking the cache entirely for every request
// from then on, even for keys that ARE present, instead of just letting
// each lookup independently hit or miss on its own merits.
class CacheLayer {
  constructor() {
    this.bypassMode = false;
    this.missStreak = 0;
  }

  get(cache, key) {
    if (this.bypassMode) return 'MISS';
    if (cache[key] !== undefined) {
      this.missStreak = 0;
      return 'HIT';
    }
    this.missStreak++;
    if (this.missStreak >= 3) this.bypassMode = true;
    return 'MISS';
  }
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const cacheKeys = lines[0].split(' ');
  const cache = {};
  for (const k of cacheKeys) cache[k] = true;
  const n = parseInt(lines[1], 10);
  const layer = new CacheLayer();
  const results = [];
  for (let i = 0; i < n; i++) {
    results.push(layer.get(cache, lines[2 + i].trim()));
  }
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import sys


class CacheLayer:
    def __init__(self):
        self.bypass_mode = False
        self.miss_streak = 0

    def get(self, cache, key):
        if self.bypass_mode:
            return 'MISS'
        if key in cache:
            self.miss_streak = 0
            return 'HIT'
        self.miss_streak += 1
        if self.miss_streak >= 3:
            self.bypass_mode = True
        return 'MISS'


def main():
    lines = sys.stdin.read().strip().split('\n')
    cache_keys = lines[0].split(' ')
    cache = {k: True for k in cache_keys}
    n = int(lines[1])
    layer = CacheLayer()
    results = [layer.get(cache, lines[2 + i].strip()) for i in range(n)]
    print(','.join(results))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static boolean bypassMode = false;
  static int missStreak = 0;

  static String get(Set<String> cache, String key) {
    if (bypassMode) return "MISS";
    if (cache.contains(key)) {
      missStreak = 0;
      return "HIT";
    }
    missStreak++;
    if (missStreak >= 3) bypassMode = true;
    return "MISS";
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    Set<String> cache = new HashSet<>(Arrays.asList(br.readLine().trim().split(" ")));
    int n = Integer.parseInt(br.readLine().trim());
    List<String> results = new ArrayList<>();
    for (int i = 0; i < n; i++) results.add(get(cache, br.readLine().trim()));
    System.out.println(String.join(",", results));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <set>
#include <sstream>

int main() {
    std::string line;
    std::getline(std::cin, line);
    std::set<std::string> cache;
    std::istringstream iss(line);
    std::string tok;
    while (iss >> tok) cache.insert(tok);

    int n;
    std::cin >> n;
    std::cin.ignore();

    bool bypassMode = false;
    int missStreak = 0;
    std::vector<std::string> results;
    for (int i = 0; i < n; i++) {
        std::string key;
        std::getline(std::cin, key);
        if (bypassMode) {
            results.push_back("MISS");
            continue;
        }
        if (cache.count(key)) {
            missStreak = 0;
            results.push_back("HIT");
        } else {
            missStreak++;
            if (missStreak >= 3) bypassMode = true;
            results.push_back("MISS");
        }
    }
    for (size_t i = 0; i < results.size(); i++) {
        std::cout << results[i];
        if (i + 1 < results.size()) std::cout << ",";
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
a b
5
a
x
y
z
b

```

Expected:

```
HIT,MISS,MISS,MISS,HIT
```

**Test 2**

Input:

```
only
1
only

```

Expected:

```
HIT
```
