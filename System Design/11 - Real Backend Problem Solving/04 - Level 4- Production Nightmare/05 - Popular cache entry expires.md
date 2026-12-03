# Popular Cache Entry Expires

*Level 4: Production Nightmare* · Tags: Caching, Concurrency · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/popular-cache-entry-expires

**The Cache Stampede**

🕒 *Wednesday, 12:05 PM*

*One cache key expired. The database saw dozens of identical queries land in the same instant.*

The homepage's most-requested item has its cache entry expire every few minutes, completely normal. But every time it does, a burst of near-simultaneous requests for that same item all miss the cache together and every single one of them goes and asks the database for the exact same thing, at the exact same time.

### Contract

- getValue(cache, key) returns the cached value if present.
- On a cache miss, exactly ONE database fetch must happen for that key, no matter how many concurrent requests are asking for it at once.
- Every concurrent request for a key that's currently being fetched must wait for and receive the result of that SAME in-flight fetch, not trigger a new one of its own.
- Once the fetch completes, the value must be cached so future requests hit the cache instead of the database.

### Input

One line: "key concurrentRequests", the number of requests to fire at that key simultaneously, all missing an empty cache.

### Output

One line: the total number of database fetches that happened.

### Sample

```json
{
  "stdin": "popular_item 20\n",
  "expected": "1"
}
```

### Sample explanation

20 requests miss the cache for the same key at the same moment. Only one of them should actually reach the database, the other 19 should reuse its result.

### Starter code: javascript

```javascript
// A popular cache entry expires, and many concurrent requests all miss
// the cache at once.
// BUG: every request that misses the cache independently queries the
// database and writes the result back, instead of having only ONE of
// them do the actual work while the rest wait for and reuse that
// result, so a single cache expiry turns into a stampede of duplicate
// database queries.
function getValue(cache, dbQueryLog, key) {
  if (cache[key] !== undefined) return Promise.resolve(cache[key]);
  return new Promise((resolve) => {
    setTimeout(() => {
      dbQueryLog.push(key);
      const value = `computed(${key})`;
      cache[key] = value;
      resolve(value);
    }, 10);
  });
}

async function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [key, concurrentRequestsStr] = lines[0].split(' ');
  const concurrentRequests = Number(concurrentRequestsStr);
  const cache = {};
  const dbQueryLog = [];
  await Promise.all(Array.from({ length: concurrentRequests }, () => getValue(cache, dbQueryLog, key)));
  console.log(dbQueryLog.length);
}
main();

```

### Starter code: python

```python
import asyncio
import sys


async def get_value(cache, db_query_log, key):
    if key in cache:
        return cache[key]
    await asyncio.sleep(0.01)
    db_query_log.append(key)
    value = f'computed({key})'
    cache[key] = value
    return value


async def main():
    line = sys.stdin.read().strip().split('\n')[0]
    key, concurrent_requests = line.split(' ')
    concurrent_requests = int(concurrent_requests)
    cache = {}
    db_query_log = []
    await asyncio.gather(*[get_value(cache, db_query_log, key) for _ in range(concurrent_requests)])
    print(len(db_query_log))


asyncio.run(main())

```

### Starter code: java

```java
import java.util.*;
import java.io.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

public class Main {
  static Map<String, String> cache = new ConcurrentHashMap<>();
  static AtomicInteger dbQueryCount = new AtomicInteger(0);
  static CyclicBarrier readBarrier;
  static Semaphore[] turn;

  static void getValue(int index, String key) throws Exception {
    if (cache.containsKey(key)) {
      readBarrier.await();
      turn[index].acquire();
      if (index + 1 < turn.length) turn[index + 1].release();
      return;
    }
    readBarrier.await();
    Thread.sleep(5);
    turn[index].acquire();
    dbQueryCount.incrementAndGet();
    cache.put(key, "computed(" + key + ")");
    if (index + 1 < turn.length) turn[index + 1].release();
  }

  public static void main(String[] args) throws Exception {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    String key = parts[0];
    int n = Integer.parseInt(parts[1]);
    readBarrier = new CyclicBarrier(n);
    turn = new Semaphore[n];
    for (int i = 0; i < n; i++) turn[i] = new Semaphore(i == 0 ? 1 : 0);

    Thread[] threads = new Thread[n];
    for (int i = 0; i < n; i++) {
      final int idx = i;
      threads[i] = new Thread(() -> {
        try { getValue(idx, key); } catch (Exception e) { throw new RuntimeException(e); }
      });
    }
    for (Thread t : threads) t.start();
    for (Thread t : threads) t.join();

    System.out.println(dbQueryCount.get());
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <map>

int main() {
    std::string key;
    int n;
    std::cin >> key >> n;

    std::map<std::string, std::string> cache;
    int dbQueryCount = 0;

    // All N concurrent requests check the cache before any of them writes
    // back (the async DB round trip happens for every miss simultaneously).
    bool wasMiss = cache.find(key) == cache.end();
    for (int i = 0; i < n; i++) {
        if (wasMiss) {
            dbQueryCount++;
            cache[key] = "computed(" + key + ")";
        }
    }

    std::cout << dbQueryCount << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
item_x 5

```

Expected:

```
1
```

**Test 2**

Input:

```
solo_key 1

```

Expected:

```
1
```
