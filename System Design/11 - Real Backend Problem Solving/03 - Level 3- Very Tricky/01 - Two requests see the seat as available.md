# Two Requests See The Seat As Available

*Level 3: Very Tricky* · Tags: Concurrency, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/two-requests-see-the-seat-as-available

**The Double Booking Race**

🕒 *Saturday, 7:55 PM*

*One seat. Two tickets sold. Nobody touched the database twice on purpose.*

A concert seat that should only ever belong to one buyer just got sold to two different customers, seconds apart, during a ticket-drop surge. Both requests hit the reservation endpoint at nearly the same instant, and both walked away with a confirmation. The check that's supposed to stop this ran, correctly, every single time.

### Contract

- Seat is constructed with a starting availability.
- reserve() must return RESERVED and mark the seat unavailable if the seat was available, or return UNAVAILABLE and change nothing otherwise.
- When multiple reserve() calls run concurrently against the same available seat, exactly one of them may return RESERVED, every other one must return UNAVAILABLE.
- The seat must never end up reserved by more than one caller.

### Input

Two lines: "1" or "0" for the seat's starting availability, then the number of concurrent reserve() requests to fire at it.

### Output

Two lines: the seat's final availability (1 or 0) after all requests settle, then every request's result, in request order, comma-separated.

### Sample

```json
{
  "stdin": "1\n3\n",
  "expected": "0\nRESERVED,UNAVAILABLE,UNAVAILABLE"
}
```

### Sample explanation

The seat starts available and three requests race for it concurrently, exactly one may win.

### Starter code: javascript

```javascript
class Seat {
  constructor(available) {
    this.available = available;
  }

  // Reads current availability (simulates an async DB call).
  async isAvailable() {
    return new Promise((resolve) => setTimeout(() => resolve(this.available), 10));
  }

  // BUG: reads availability, then does other work, then writes based on
  // the stale value it read, two concurrent requests can both read true
  // before either one writes false.
  async reserve() {
    const avail = await this.isAvailable();
    await new Promise((resolve) => setTimeout(resolve, 5));
    if (avail) {
      this.available = false;
      return 'RESERVED';
    }
    return 'UNAVAILABLE';
  }
}

async function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const startAvailable = input[0] === '1';
  const numRequests = parseInt(input[1], 10);
  const seat = new Seat(startAvailable);

  const results = await Promise.all(Array.from({ length: numRequests }, () => seat.reserve()));

  console.log(seat.available ? '1' : '0');
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import asyncio
import sys


class Seat:
    def __init__(self, available):
        self.available = available

    async def is_available(self):
        await asyncio.sleep(0.01)
        return self.available

    # BUG: reads availability, then does other work, then writes based on
    # the stale value it read, two concurrent requests can both read true
    # before either one writes false.
    async def reserve(self):
        avail = await self.is_available()
        await asyncio.sleep(0.005)
        if avail:
            self.available = False
            return 'RESERVED'
        return 'UNAVAILABLE'


async def main():
    data = sys.stdin.read().strip().split('\n')
    start_available = data[0] == '1'
    num_requests = int(data[1])
    seat = Seat(start_available)

    results = await asyncio.gather(*[seat.reserve() for _ in range(num_requests)])

    print('1' if seat.available else '0')
    print(','.join(results))


asyncio.run(main())

```

### Starter code: java

```java
import java.util.*;
import java.io.*;
import java.util.concurrent.*;

public class Main {
  static boolean available;
  static String[] results;
  static CyclicBarrier readBarrier;
  static Semaphore[] turn;

  static void reserve(int index) throws Exception {
    boolean avail;
    synchronized (Main.class) {
      avail = available;
    }
    readBarrier.await();
    Thread.sleep(5);
    turn[index].acquire();
    if (avail) {
      available = false;
      results[index] = "RESERVED";
    } else {
      results[index] = "UNAVAILABLE";
    }
    if (index + 1 < turn.length) turn[index + 1].release();
  }

  public static void main(String[] args) throws Exception {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    available = br.readLine().trim().equals("1");
    int n = Integer.parseInt(br.readLine().trim());
    results = new String[n];
    readBarrier = new CyclicBarrier(n);
    turn = new Semaphore[n];
    for (int i = 0; i < n; i++) turn[i] = new Semaphore(i == 0 ? 1 : 0);

    Thread[] threads = new Thread[n];
    for (int i = 0; i < n; i++) {
      final int idx = i;
      threads[i] = new Thread(() -> {
        try { reserve(idx); } catch (Exception e) { throw new RuntimeException(e); }
      });
    }
    for (Thread t : threads) t.start();
    for (Thread t : threads) t.join();

    System.out.println(available ? "1" : "0");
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
    int startAvail;
    int n;
    std::cin >> startAvail >> n;
    bool available = startAvail == 1;

    // In production, requests arrive concurrently, every request reads
    // availability before any of them writes back, simulated here as two
    // phases: every read happens first, then every write, in request order.
    std::vector<bool> staleReads(n);
    for (int i = 0; i < n; i++) staleReads[i] = available;

    std::vector<std::string> results(n);
    for (int i = 0; i < n; i++) {
        if (staleReads[i]) {
            available = false;
            results[i] = "RESERVED";
        } else {
            results[i] = "UNAVAILABLE";
        }
    }

    std::cout << (available ? "1" : "0") << std::endl;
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
1
5

```

Expected:

```
0
RESERVED,UNAVAILABLE,UNAVAILABLE,UNAVAILABLE,UNAVAILABLE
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
UNAVAILABLE,UNAVAILABLE
```
