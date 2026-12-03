# Database Slows Down

*Level 4: Production Nightmare* · Tags: Caching, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/database-slows-down

**The Cache Stampede**

🕒 *Wednesday, 2:15 PM*

*Cache entries set minutes apart are expiring at the exact same second.*

The cache holds thousands of entries, all with a healthy-looking 5 minute TTL, set at all different times throughout the day. And yet, on the dot, every few minutes, a huge wave of them expires simultaneously and the database takes a real hit all at once, instead of the steady trickle of expirations a TTL cache should produce.

### Contract

- setCache(cache, key, value, setAtTime, ttl) must compute this entry's expiry as setAtTime + ttl, based on when THIS entry was actually cached.
- Two entries cached at different times with the same ttl must expire at different times, offset by however far apart they were originally set.
- isExpired(entry, now) must return true only once now has reached that entry's own individually computed expiry.

### Input

First line: number of entries, n. Next n lines: "key setAtTime ttl". Last line: the time to check expiry at.

### Output

One line: every key's status (FRESH or EXPIRED) at the check time, comma-separated, in input order.

### Sample

```json
{
  "stdin": "2\nkey1 0 100\nkey2 50 100\n100\n",
  "expected": "key1:EXPIRED,key2:FRESH"
}
```

### Sample explanation

key1 was set at time 0 with a 100-unit TTL, so it expires at 100. key2 was set later, at time 50, with the same TTL, so it doesn't expire until 150, it must still be fresh at time 100.

### Starter code: javascript

```javascript
const PROCESS_START_TIME = 0;

// BUG: computes each entry's expiry from a shared baseline time (like
// process start) instead of from when THAT entry was actually cached, so
// entries cached at completely different moments all expire at the same
// moment anyway, a synchronized mass-expiry instead of a staggered one.
function setCache(cache, key, value, setAtTime, ttl) {
  cache[key] = { value, expiresAt: PROCESS_START_TIME + ttl };
}

function isExpired(entry, now) {
  return now >= entry.expiresAt;
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const cache = {};
  for (let i = 0; i < n; i++) {
    const [key, setAtTime, ttl] = lines[1 + i].split(' ');
    setCache(cache, key, `v(${key})`, Number(setAtTime), Number(ttl));
  }
  const checkTime = Number(lines[1 + n]);
  const results = [];
  for (const key of Object.keys(cache)) {
    results.push(`${key}:${isExpired(cache[key], checkTime) ? 'EXPIRED' : 'FRESH'}`);
  }
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import sys

PROCESS_START_TIME = 0


def set_cache(cache, key, value, set_at_time, ttl):
    cache[key] = {'value': value, 'expiresAt': PROCESS_START_TIME + ttl}


def is_expired(entry, now):
    return now >= entry['expiresAt']


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    cache = {}
    order = []
    for i in range(n):
        key, set_at_time, ttl = lines[1 + i].split(' ')
        order.append(key)
        set_cache(cache, key, f'v({key})', int(set_at_time), int(ttl))
    check_time = int(lines[1 + n])
    results = []
    for key in order:
        results.append(f"{key}:{'EXPIRED' if is_expired(cache[key], check_time) else 'FRESH'}")
    print(','.join(results))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static final int PROCESS_START_TIME = 0;

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    Map<String, Integer> expiresAt = new LinkedHashMap<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      String key = parts[0];
      int ttl = Integer.parseInt(parts[2]);
      expiresAt.put(key, PROCESS_START_TIME + ttl);
    }
    int checkTime = Integer.parseInt(br.readLine().trim());
    List<String> results = new ArrayList<>();
    for (Map.Entry<String, Integer> e : expiresAt.entrySet()) {
      results.add(e.getKey() + ":" + (checkTime >= e.getValue() ? "EXPIRED" : "FRESH"));
    }
    System.out.println(String.join(",", results));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>

const int PROCESS_START_TIME = 0;

int main() {
    int n;
    std::cin >> n;
    std::vector<std::string> order;
    std::map<std::string, int> expiresAt;
    for (int i = 0; i < n; i++) {
        std::string key; int setAtTime, ttl;
        std::cin >> key >> setAtTime >> ttl;
        order.push_back(key);
        expiresAt[key] = PROCESS_START_TIME + ttl;
    }
    int checkTime;
    std::cin >> checkTime;
    std::vector<std::string> results;
    for (auto& key : order) {
        results.push_back(key + ":" + (checkTime >= expiresAt[key] ? "EXPIRED" : "FRESH"));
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
3
a 0 50
b 10 50
c 40 50
55

```

Expected:

```
a:EXPIRED,b:FRESH,c:FRESH
```

**Test 2**

Input:

```
1
solo 20 30
40

```

Expected:

```
solo:FRESH
```
