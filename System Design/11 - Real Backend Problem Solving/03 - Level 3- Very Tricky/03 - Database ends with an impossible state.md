# Database Ends With An Impossible State

*Level 3: Very Tricky* · Tags: Concurrency, Data Integrity · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/database-ends-with-an-impossible-state

**The Double Booking Race**

🕒 *Saturday, 10:30 PM*

*The order log says 8 units sold. The stock table says 3 are left, out of a starting 5.*

Someone's trying to reconcile tonight's flash sale and the numbers don't make sense in any direction. Every logged order says PURCHASED, three of them, adding up to more units than the item ever had in stock, and the number left over doesn't match subtracting any subset of those orders from the starting count either. There's no version of reality where this state is reachable through valid operations.

### Contract

- Inventory is constructed with a starting quantity.
- purchase(amount) must return PURCHASED and reduce quantity by amount if quantity was at least amount, or return OUT_OF_STOCK and change nothing otherwise.
- When multiple purchase() calls run concurrently, the total amount successfully purchased must never exceed the starting quantity.
- quantity must never go negative, and its final value must be explainable as starting quantity minus the sum of amounts from calls that actually returned PURCHASED.

### Input

Two lines: the starting quantity, then a space-separated list of purchase amounts to request concurrently.

### Output

Two lines: quantity after all requests settle, then every request's result, in request order, comma-separated.

### Sample

```json
{
  "stdin": "5\n3 3 2\n",
  "expected": "0\nPURCHASED,OUT_OF_STOCK,PURCHASED"
}
```

### Sample explanation

Stock starts at 5. Three concurrent requests want 3, 3, and 2 units respectively, total demand of 8 exceeds supply, so at most requests totaling 5 units may succeed, here the first (3) and third (2) fit exactly, the second does not.

### Starter code: javascript

```javascript
class Inventory {
  constructor(quantity) {
    this.quantity = quantity;
  }

  async getQuantity() {
    return new Promise((resolve) => setTimeout(() => resolve(this.quantity), 10));
  }

  // BUG: reads quantity, then does other work, then writes based on the
  // stale value it read, concurrent purchases can all see enough stock
  // before any of them decrements it, letting quantity go negative.
  async purchase(amount) {
    const qty = await this.getQuantity();
    await new Promise((resolve) => setTimeout(resolve, 5));
    if (qty >= amount) {
      this.quantity = qty - amount;
      return 'PURCHASED';
    }
    return 'OUT_OF_STOCK';
  }
}

async function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const startQty = parseInt(lines[0], 10);
  const amounts = lines[1].split(' ').map(Number);
  const inventory = new Inventory(startQty);

  const results = await Promise.all(amounts.map((amount) => inventory.purchase(amount)));

  console.log(inventory.quantity);
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import asyncio
import sys


class Inventory:
    def __init__(self, quantity):
        self.quantity = quantity

    async def get_quantity(self):
        await asyncio.sleep(0.01)
        return self.quantity

    async def purchase(self, amount):
        qty = await self.get_quantity()
        await asyncio.sleep(0.005)
        if qty >= amount:
            self.quantity = qty - amount
            return 'PURCHASED'
        return 'OUT_OF_STOCK'


async def main():
    lines = sys.stdin.read().strip().split('\n')
    start_qty = int(lines[0])
    amounts = [int(x) for x in lines[1].split(' ')]
    inventory = Inventory(start_qty)

    results = await asyncio.gather(*[inventory.purchase(a) for a in amounts])

    print(inventory.quantity)
    print(','.join(results))


asyncio.run(main())

```

### Starter code: java

```java
import java.util.*;
import java.io.*;
import java.util.concurrent.*;

public class Main {
  static int quantity;
  static String[] results;
  static CyclicBarrier readBarrier;
  static Semaphore[] turn;

  static void purchase(int index, int amount) throws Exception {
    int qty;
    synchronized (Main.class) {
      qty = quantity;
    }
    readBarrier.await();
    Thread.sleep(5);
    turn[index].acquire();
    if (qty >= amount) {
      quantity = qty - amount;
      results[index] = "PURCHASED";
    } else {
      results[index] = "OUT_OF_STOCK";
    }
    if (index + 1 < turn.length) turn[index + 1].release();
  }

  public static void main(String[] args) throws Exception {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    quantity = Integer.parseInt(br.readLine().trim());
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
        try { purchase(idx, amounts[idx]); } catch (Exception e) { throw new RuntimeException(e); }
      });
    }
    for (Thread t : threads) t.start();
    for (Thread t : threads) t.join();

    System.out.println(quantity);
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
    int quantity;
    std::cin >> quantity;
    std::vector<int> amounts;
    int amt;
    while (std::cin >> amt) amounts.push_back(amt);
    int n = (int)amounts.size();

    std::vector<int> staleReads(n);
    for (int i = 0; i < n; i++) staleReads[i] = quantity;

    std::vector<std::string> results(n);
    for (int i = 0; i < n; i++) {
        if (staleReads[i] >= amounts[i]) {
            quantity = staleReads[i] - amounts[i];
            results[i] = "PURCHASED";
        } else {
            results[i] = "OUT_OF_STOCK";
        }
    }

    std::cout << quantity << std::endl;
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
8
3 4 3

```

Expected:

```
1
PURCHASED,PURCHASED,OUT_OF_STOCK
```

**Test 2**

Input:

```
10
2 2 2

```

Expected:

```
4
PURCHASED,PURCHASED,PURCHASED
```
