# Two Withdrawals Run Simultaneously

*Level 3: Very Tricky* · Tags: Concurrency, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/two-withdrawals-run-simultaneously

**The Wallet That Loses Money**

🕒 *Sunday, 12:20 AM*

*The daily withdrawal limit is $100. The account moved $120 today.*

Risk flagged an account that withdrew more than its configured daily limit allows, twice in one night, both transactions minutes apart during a burst of activity. The limit check ran before every single withdrawal and every single check passed. On paper, it should have been impossible.

### Contract

- Wallet is constructed with a daily withdrawal limit and starts having withdrawn nothing today.
- withdraw(amount) must return ALLOWED and add amount to today's withdrawn total if the total would not exceed the daily limit, or return LIMIT_EXCEEDED and change nothing otherwise.
- When multiple withdraw() calls run concurrently, the sum of amounts from calls that return ALLOWED must never exceed the daily limit.
- The tracked withdrawn-today total must always equal the sum of amounts from calls that actually returned ALLOWED.

### Input

Two lines: the daily limit, then a space-separated list of withdrawal amounts to request concurrently.

### Output

Two lines: total withdrawn today after all requests settle, then every request's result, in request order, comma-separated.

### Sample

```json
{
  "stdin": "100\n60 60\n",
  "expected": "60\nALLOWED,LIMIT_EXCEEDED"
}
```

### Sample explanation

The limit is 100. Two concurrent withdrawals of 60 each would total 120, over the limit, so only one may be allowed.

### Starter code: javascript

```javascript
class Wallet {
  constructor(dailyLimit) {
    this.dailyLimit = dailyLimit;
    this.withdrawnToday = 0;
  }

  async getWithdrawnToday() {
    return new Promise((resolve) => setTimeout(() => resolve(this.withdrawnToday), 10));
  }

  // BUG: reads today's withdrawn total, then does other work, then writes
  // based on the stale value it read, concurrent withdrawals can all see
  // room under the limit before any of them records their own withdrawal.
  async withdraw(amount) {
    const withdrawnSoFar = await this.getWithdrawnToday();
    await new Promise((resolve) => setTimeout(resolve, 5));
    if (withdrawnSoFar + amount <= this.dailyLimit) {
      this.withdrawnToday = withdrawnSoFar + amount;
      return 'ALLOWED';
    }
    return 'LIMIT_EXCEEDED';
  }
}

async function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const dailyLimit = parseInt(lines[0], 10);
  const amounts = lines[1].split(' ').map(Number);
  const wallet = new Wallet(dailyLimit);

  const results = await Promise.all(amounts.map((amount) => wallet.withdraw(amount)));

  console.log(wallet.withdrawnToday);
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import asyncio
import sys


class Wallet:
    def __init__(self, daily_limit):
        self.daily_limit = daily_limit
        self.withdrawn_today = 0

    async def get_withdrawn_today(self):
        await asyncio.sleep(0.01)
        return self.withdrawn_today

    async def withdraw(self, amount):
        withdrawn_so_far = await self.get_withdrawn_today()
        await asyncio.sleep(0.005)
        if withdrawn_so_far + amount <= self.daily_limit:
            self.withdrawn_today = withdrawn_so_far + amount
            return 'ALLOWED'
        return 'LIMIT_EXCEEDED'


async def main():
    lines = sys.stdin.read().strip().split('\n')
    daily_limit = int(lines[0])
    amounts = [int(x) for x in lines[1].split(' ')]
    wallet = Wallet(daily_limit)

    results = await asyncio.gather(*[wallet.withdraw(a) for a in amounts])

    print(wallet.withdrawn_today)
    print(','.join(results))


asyncio.run(main())

```

### Starter code: java

```java
import java.util.*;
import java.io.*;
import java.util.concurrent.*;

public class Main {
  static int dailyLimit;
  static int withdrawnToday;
  static String[] results;
  static CyclicBarrier readBarrier;
  static Semaphore[] turn;

  static void withdraw(int index, int amount) throws Exception {
    int withdrawnSoFar;
    synchronized (Main.class) {
      withdrawnSoFar = withdrawnToday;
    }
    readBarrier.await();
    Thread.sleep(5);
    turn[index].acquire();
    if (withdrawnSoFar + amount <= dailyLimit) {
      withdrawnToday = withdrawnSoFar + amount;
      results[index] = "ALLOWED";
    } else {
      results[index] = "LIMIT_EXCEEDED";
    }
    if (index + 1 < turn.length) turn[index + 1].release();
  }

  public static void main(String[] args) throws Exception {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    dailyLimit = Integer.parseInt(br.readLine().trim());
    String[] parts = br.readLine().trim().split(" ");
    int n = parts.length;
    int[] amounts = new int[n];
    for (int i = 0; i < n; i++) amounts[i] = Integer.parseInt(parts[i]);
    results = new String[n];
    readBarrier = new CyclicBarrier(n);
    turn = new Semaphore[n];
    for (int i = 0; i < n; i++) turn[i] = new Semaphore(i == 0 ? 1 : 0);

    Thread[] threads = new Thread[n];
    for (int i = 0; i < n; i++) {
      final int idx = i;
      threads[i] = new Thread(() -> {
        try { withdraw(idx, amounts[idx]); } catch (Exception e) { throw new RuntimeException(e); }
      });
    }
    for (Thread t : threads) t.start();
    for (Thread t : threads) t.join();

    System.out.println(withdrawnToday);
    System.out.println(String.join(",", results));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <vector>
#include <string>

int main() {
    int dailyLimit;
    std::cin >> dailyLimit;
    std::vector<int> amounts;
    int amt;
    while (std::cin >> amt) amounts.push_back(amt);
    int n = (int)amounts.size();
    int withdrawnToday = 0;

    std::vector<int> staleReads(n);
    for (int i = 0; i < n; i++) staleReads[i] = withdrawnToday;

    std::vector<std::string> results(n);
    for (int i = 0; i < n; i++) {
        if (staleReads[i] + amounts[i] <= dailyLimit) {
            withdrawnToday = staleReads[i] + amounts[i];
            results[i] = "ALLOWED";
        } else {
            results[i] = "LIMIT_EXCEEDED";
        }
    }

    std::cout << withdrawnToday << std::endl;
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
200
80 80 80

```

Expected:

```
160
ALLOWED,ALLOWED,LIMIT_EXCEEDED
```

**Test 2**

Input:

```
50
10 10 10

```

Expected:

```
30
ALLOWED,ALLOWED,ALLOWED
```
