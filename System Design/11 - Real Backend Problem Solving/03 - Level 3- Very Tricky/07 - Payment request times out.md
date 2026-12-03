# Payment Request Times Out

*Level 3: Very Tricky* · Tags: Concurrency, Idempotency · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/payment-request-times-out

**The Payment That Happens Twice**

🕒 *Sunday, 3:00 AM*

*The client gave up waiting and retried. The server was still working on the first one.*

A checkout request took a little longer than usual to reach the payment gateway. The client's timeout fired, and it did what it's supposed to do: retried with the same idempotency key. The first request hadn't finished yet when the retry landed, and the idempotency check found nothing to object to.

### Contract

- PaymentProcessor starts with no keys charged.
- charge(key, amount) must return CHARGED and add amount to the total exactly once per distinct key, the first time that key is charged.
- Any later charge(key, ...) call for a key that was already charged must return DUPLICATE and leave the total unchanged.
- This must hold even when two calls for the same key arrive close enough together that the first hasn't finished being recorded yet.

### Input

One line: a space-separated list of "key:amount" charge requests, run concurrently.

### Output

Two lines: the total amount charged after all requests settle, then every request's result, in request order, comma-separated.

### Sample

```json
{
  "stdin": "k1:50 k1:50\n",
  "expected": "50\nCHARGED,DUPLICATE"
}
```

### Sample explanation

Both requests use the same idempotency key, arriving concurrently, only the first should actually charge.

### Starter code: javascript

```javascript
class PaymentProcessor {
  constructor() {
    this.chargedKeys = {};
    this.totalCharged = 0;
  }

  async hasCharged(key) {
    return new Promise((resolve) => setTimeout(() => resolve(key in this.chargedKeys), 10));
  }

  // BUG: checks whether this key was already charged, then does the slow
  // work of actually talking to the payment gateway, then records the
  // charge, so a client retry that arrives while the first charge is
  // still in flight sees no record yet and charges again.
  async charge(key, amount) {
    const already = await this.hasCharged(key);
    if (already) return 'DUPLICATE';
    await new Promise((resolve) => setTimeout(resolve, 5));
    this.chargedKeys[key] = true;
    this.totalCharged += amount;
    return 'CHARGED';
  }
}

async function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const requests = lines[0].split(' ');
  const processor = new PaymentProcessor();

  const results = await Promise.all(requests.map((req) => {
    const [key, amountStr] = req.split(':');
    return processor.charge(key, Number(amountStr));
  }));

  console.log(processor.totalCharged);
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import asyncio
import sys


class PaymentProcessor:
    def __init__(self):
        self.charged_keys = {}
        self.total_charged = 0

    async def has_charged(self, key):
        await asyncio.sleep(0.01)
        return key in self.charged_keys

    async def charge(self, key, amount):
        already = await self.has_charged(key)
        if already:
            return 'DUPLICATE'
        await asyncio.sleep(0.005)
        self.charged_keys[key] = True
        self.total_charged += amount
        return 'CHARGED'


async def main():
    lines = sys.stdin.read().strip().split('\n')
    requests = lines[0].split(' ')
    processor = PaymentProcessor()

    coros = []
    for req in requests:
        key, amount_str = req.split(':')
        coros.append(processor.charge(key, int(amount_str)))

    results = await asyncio.gather(*coros)

    print(processor.total_charged)
    print(','.join(results))


asyncio.run(main())

```

### Starter code: java

```java
import java.util.*;
import java.io.*;
import java.util.concurrent.*;

public class Main {
  static Set<String> chargedKeys = new HashSet<>();
  static int totalCharged;
  static String[] results;
  static CyclicBarrier readBarrier;
  static Semaphore[] turn;

  static void charge(int index, String key, int amount) throws Exception {
    boolean already;
    synchronized (Main.class) {
      already = chargedKeys.contains(key);
    }
    readBarrier.await();
    if (already) {
      results[index] = "DUPLICATE";
      turn[index].acquire();
      if (index + 1 < turn.length) turn[index + 1].release();
      return;
    }
    Thread.sleep(5);
    turn[index].acquire();
    chargedKeys.add(key);
    totalCharged += amount;
    results[index] = "CHARGED";
    if (index + 1 < turn.length) turn[index + 1].release();
  }

  public static void main(String[] args) throws Exception {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    int n = parts.length;
    String[] keys = new String[n];
    int[] amounts = new int[n];
    for (int i = 0; i < n; i++) {
      String[] kv = parts[i].split(":");
      keys[i] = kv[0];
      amounts[i] = Integer.parseInt(kv[1]);
    }
    results = new String[n];
    readBarrier = new CyclicBarrier(n);
    turn = new Semaphore[n];
    for (int i = 0; i < n; i++) turn[i] = new Semaphore(i == 0 ? 1 : 0);

    Thread[] threads = new Thread[n];
    for (int i = 0; i < n; i++) {
      final int idx = i;
      threads[i] = new Thread(() -> {
        try { charge(idx, keys[idx], amounts[idx]); } catch (Exception e) { throw new RuntimeException(e); }
      });
    }
    for (Thread t : threads) t.start();
    for (Thread t : threads) t.join();

    System.out.println(totalCharged);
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
    std::istringstream iss(line);
    std::vector<std::string> keys;
    std::vector<int> amounts;
    std::string token;
    while (iss >> token) {
        size_t pos = token.find(':');
        keys.push_back(token.substr(0, pos));
        amounts.push_back(std::stoi(token.substr(pos + 1)));
    }
    int n = (int)keys.size();

    std::vector<bool> staleReads(n);
    std::set<std::string> chargedSoFar;
    for (int i = 0; i < n; i++) staleReads[i] = chargedSoFar.count(keys[i]) > 0;
    // all reads see the SAME initial (empty) state since none have written yet

    std::set<std::string> chargedKeys;
    int totalCharged = 0;
    std::vector<std::string> results(n);
    for (int i = 0; i < n; i++) {
        if (staleReads[i]) {
            results[i] = "DUPLICATE";
        } else {
            chargedKeys.insert(keys[i]);
            totalCharged += amounts[i];
            results[i] = "CHARGED";
        }
    }

    std::cout << totalCharged << std::endl;
    for (int i = 0; i < n; i++) {
        std::cout << results[i];
        if (i + 1 < n) std::cout << ",";
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
k1:50 k2:30 k1:50 k2:30

```

Expected:

```
80
CHARGED,CHARGED,DUPLICATE,DUPLICATE
```

**Test 2**

Input:

```
a:10 b:20 c:30

```

Expected:

```
60
CHARGED,CHARGED,CHARGED
```
