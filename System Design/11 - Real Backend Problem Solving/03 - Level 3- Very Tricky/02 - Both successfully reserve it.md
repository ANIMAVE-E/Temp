# Both Successfully Reserve It

*Level 3: Very Tricky* · Tags: Concurrency, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/both-successfully-reserve-it

**The Double Booking Race**

🕒 *Saturday, 9:10 PM*

*A single-use promo code just got used more than once, in the same second.*

The flash-sale promo code was configured for exactly one redemption. Finance is now looking at two orders, both discounted, both redeemed within the same second during the traffic spike right after the code went live. The redemption check ran for both orders, and both passed.

### Contract

- Coupon is constructed with a starting number of uses remaining.
- redeem() must return REDEEMED and decrease uses remaining by one if uses remaining was greater than zero, or return EXPIRED and change nothing otherwise.
- When multiple redeem() calls run concurrently, the number that return REDEEMED must never exceed the coupon's uses remaining at the start.
- Uses remaining must never go negative.

### Input

Two lines: the coupon's starting uses remaining, then the number of concurrent redeem() requests to fire at it.

### Output

Two lines: uses remaining after all requests settle, then every request's result, in request order, comma-separated.

### Sample

```json
{
  "stdin": "1\n3\n",
  "expected": "0\nREDEEMED,EXPIRED,EXPIRED"
}
```

### Sample explanation

The coupon starts with 1 use and three requests race to redeem it concurrently, exactly one may succeed.

### Starter code: javascript

```javascript
class Coupon {
  constructor(usesRemaining) {
    this.usesRemaining = usesRemaining;
  }

  async getUsesRemaining() {
    return new Promise((resolve) => setTimeout(() => resolve(this.usesRemaining), 10));
  }

  // BUG: reads uses remaining, then does other work, then writes based on
  // the stale value it read, concurrent redemptions can all read a
  // positive count before any of them decrements it.
  async redeem() {
    const remaining = await this.getUsesRemaining();
    await new Promise((resolve) => setTimeout(resolve, 5));
    if (remaining > 0) {
      this.usesRemaining = remaining - 1;
      return 'REDEEMED';
    }
    return 'EXPIRED';
  }
}

async function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const startUses = parseInt(input[0], 10);
  const numRequests = parseInt(input[1], 10);
  const coupon = new Coupon(startUses);

  const results = await Promise.all(Array.from({ length: numRequests }, () => coupon.redeem()));

  console.log(coupon.usesRemaining);
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import asyncio
import sys


class Coupon:
    def __init__(self, uses_remaining):
        self.uses_remaining = uses_remaining

    async def get_uses_remaining(self):
        await asyncio.sleep(0.01)
        return self.uses_remaining

    async def redeem(self):
        remaining = await self.get_uses_remaining()
        await asyncio.sleep(0.005)
        if remaining > 0:
            self.uses_remaining = remaining - 1
            return 'REDEEMED'
        return 'EXPIRED'


async def main():
    data = sys.stdin.read().strip().split('\n')
    start_uses = int(data[0])
    num_requests = int(data[1])
    coupon = Coupon(start_uses)

    results = await asyncio.gather(*[coupon.redeem() for _ in range(num_requests)])

    print(coupon.uses_remaining)
    print(','.join(results))


asyncio.run(main())

```

### Starter code: java

```java
import java.util.*;
import java.io.*;
import java.util.concurrent.*;

public class Main {
  static int usesRemaining;
  static String[] results;
  static CyclicBarrier readBarrier;
  static Semaphore[] turn;

  static void redeem(int index) throws Exception {
    int remaining;
    synchronized (Main.class) {
      remaining = usesRemaining;
    }
    readBarrier.await();
    Thread.sleep(5);
    turn[index].acquire();
    if (remaining > 0) {
      usesRemaining = remaining - 1;
      results[index] = "REDEEMED";
    } else {
      results[index] = "EXPIRED";
    }
    if (index + 1 < turn.length) turn[index + 1].release();
  }

  public static void main(String[] args) throws Exception {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    usesRemaining = Integer.parseInt(br.readLine().trim());
    int n = Integer.parseInt(br.readLine().trim());
    results = new String[n];
    readBarrier = new CyclicBarrier(n);
    turn = new Semaphore[n];
    for (int i = 0; i < n; i++) turn[i] = new Semaphore(i == 0 ? 1 : 0);

    Thread[] threads = new Thread[n];
    for (int i = 0; i < n; i++) {
      final int idx = i;
      threads[i] = new Thread(() -> {
        try { redeem(idx); } catch (Exception e) { throw new RuntimeException(e); }
      });
    }
    for (Thread t : threads) t.start();
    for (Thread t : threads) t.join();

    System.out.println(usesRemaining);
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
    int usesRemaining, n;
    std::cin >> usesRemaining >> n;

    std::vector<int> staleReads(n);
    for (int i = 0; i < n; i++) staleReads[i] = usesRemaining;

    std::vector<std::string> results(n);
    for (int i = 0; i < n; i++) {
        if (staleReads[i] > 0) {
            usesRemaining = staleReads[i] - 1;
            results[i] = "REDEEMED";
        } else {
            results[i] = "EXPIRED";
        }
    }

    std::cout << usesRemaining << std::endl;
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
3
5

```

Expected:

```
0
REDEEMED,REDEEMED,REDEEMED,EXPIRED,EXPIRED
```

**Test 2**

Input:

```
0
2

```

Expected:

```
0
EXPIRED,EXPIRED
```
