# Thousands Of Requests Hit The Database

*Level 4: Production Nightmare* · Tags: Caching, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/thousands-of-requests-hit-the-database

**The Cache Stampede**

🕒 *Wednesday, 1:30 PM*

*Fixing the stampede didn't fix the database load. Something else is bypassing the cache entirely.*

Single-flight fetching is in place now, but the database still sees far more traffic than the request volume should produce. Digging into the query log, the exact same logical request, same endpoint, same filters, is showing up under a dozen different cache keys, because the query parameters arrive in a different order depending on which client built the request.

### Contract

- buildCacheKey(params) must produce the IDENTICAL key for two parameter sets that contain the same key-value pairs, regardless of what order those pairs were provided in.
- getValue(cache, params) must reuse a cached result for any request that is logically the same as a previous one, even if the parameters were listed differently.
- A database fetch must only happen for a genuinely new combination of parameters, not a reordering of one already seen.

### Input

First line: number of requests, n. Next n lines: space-separated "key=value" pairs for that request.

### Output

One line: the total number of database fetches that happened.

### Sample

```json
{
  "stdin": "2\na=1 b=2\nb=2 a=1\n",
  "expected": "1"
}
```

### Sample explanation

Both requests have the same parameters (a=1, b=2), just listed in a different order, they are the same logical request and must share one cache entry.

### Starter code: javascript

```javascript
// A cache-aside layer sits in front of the database. When a request
// misses the cache, it should fetch from the DB and populate the cache
// so the NEXT request for that key is fast.
// BUG: computes a "cache key" from the request's raw query parameters
// without normalizing them, so two logically-identical requests whose
// parameters happen to be in a different order (or have different casing)
// produce DIFFERENT cache keys and never share a cache entry, each
// variant independently misses and hits the database every time.
function buildCacheKey(params) {
  return Object.keys(params).map((k) => `${k}=${params[k]}`).join('&');
}

function getValue(cache, dbQueryLog, params) {
  const cacheKey = buildCacheKey(params);
  if (cache[cacheKey] !== undefined) return cache[cacheKey];
  dbQueryLog.push(cacheKey);
  const value = `result(${cacheKey})`;
  cache[cacheKey] = value;
  return value;
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const cache = {};
  const dbQueryLog = [];
  for (let i = 0; i < n; i++) {
    const pairs = lines[1 + i].split(' ');
    const params = {};
    for (const pair of pairs) {
      const [k, v] = pair.split('=');
      params[k] = v;
    }
    getValue(cache, dbQueryLog, params);
  }
  console.log(dbQueryLog.length);
}
main();

```

### Starter code: python

```python
import sys


def build_cache_key(params):
    return '&'.join(f'{k}={v}' for k, v in params.items())


def get_value(cache, db_query_log, params):
    cache_key = build_cache_key(params)
    if cache_key in cache:
        return cache[cache_key]
    db_query_log.append(cache_key)
    value = f'result({cache_key})'
    cache[cache_key] = value
    return value


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    cache = {}
    db_query_log = []
    for i in range(n):
        pairs = lines[1 + i].split(' ')
        params = {}
        for pair in pairs:
            k, v = pair.split('=')
            params[k] = v
        get_value(cache, db_query_log, params)
    print(len(db_query_log))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static String buildCacheKey(LinkedHashMap<String, String> params) {
    List<String> parts = new ArrayList<>();
    for (Map.Entry<String, String> e : params.entrySet()) parts.add(e.getKey() + "=" + e.getValue());
    return String.join("&", parts);
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    Set<String> cache = new HashSet<>();
    int dbQueries = 0;
    for (int i = 0; i < n; i++) {
      String[] pairs = br.readLine().trim().split(" ");
      LinkedHashMap<String, String> params = new LinkedHashMap<>();
      for (String pair : pairs) {
        String[] kv = pair.split("=");
        params.put(kv[0], kv[1]);
      }
      String key = buildCacheKey(params);
      if (!cache.contains(key)) {
        cache.add(key);
        dbQueries++;
      }
    }
    System.out.println(dbQueries);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <set>
#include <map>
#include <sstream>

std::string buildCacheKey(std::vector<std::pair<std::string,std::string>>& params) {
    std::string result;
    for (size_t i = 0; i < params.size(); i++) {
        if (i > 0) result += "&";
        result += params[i].first + "=" + params[i].second;
    }
    return result;
}

int main() {
    int n;
    std::cin >> n;
    std::cin.ignore();
    std::set<std::string> cache;
    int dbQueries = 0;
    for (int i = 0; i < n; i++) {
        std::string line;
        std::getline(std::cin, line);
        std::istringstream iss(line);
        std::string tok;
        std::vector<std::pair<std::string,std::string>> params;
        while (iss >> tok) {
            size_t eq = tok.find('=');
            params.push_back({tok.substr(0, eq), tok.substr(eq + 1)});
        }
        std::string key = buildCacheKey(params);
        if (!cache.count(key)) {
            cache.insert(key);
            dbQueries++;
        }
    }
    std::cout << dbQueries << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
4
a=1 b=2
b=2 a=1
c=3
c=3

```

Expected:

```
2
```

**Test 2**

Input:

```
3
x=1
y=1
z=1

```

Expected:

```
3
```
