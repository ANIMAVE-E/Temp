# Concurrent Wallet Debit

*Level 3: Very Tricky* · Tags: Concurrency, Production Incident · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/wallet-debit-race

**The Wallet That Loses Money**

> Concurrent debits can overdraw a wallet, find and close the race.

🕒 *3:47 AM*

*Your phone will not stop buzzing.*

You are a senior backend engineer at a fintech startup, and your phone has been going off on the
        nightstand for two straight minutes. You already know who it is before you pick up. "We have a problem,"
        your manager says, sounding like he has not slept either. "Wallet balances are going negative in
        production. People are spending money they do not have, and support is drowning in tickets." You sit up,
        laptop already open, coffee nowhere in sight. Something in the wallet service lets two debits both go
        through when only one of them should have. Find it before finance wakes up and finds the hole in the
        books.

### Contract

- debit(amount) either succeeds and reduces the balance by amount, or fails and leaves the balance unchanged.
- A debit succeeds only if the balance at its turn, in the order the debits are given, is enough to cover it.
- Debits are applied as if processed strictly one at a time, in the order given, even though they physically run concurrently.
- The final balance and the SUCCESS/FAILED result for every debit must match what pure sequential processing, in that order, would have produced.

### Input

Line 1: the initial balance.
Line 2: space-separated debit amounts, in the order they should be applied.

### Output

Line 1: the final balance.
Line 2: comma-separated SUCCESS/FAILED for each debit, same order as the input.

### Sample

```json
{
  "stdin": "100\n30 50 40 10\n",
  "expected": "10\nSUCCESS,SUCCESS,FAILED,SUCCESS"
}
```

### Sample explanation

100 − 30 = 70 (ok) → 70 − 50 = 20 (ok) → 20 − 40 fails, balance stays 20 → 20 − 10 = 10 (ok).

### Starter code: javascript

```javascript
class Wallet {
  constructor(balance) {
    this.balance = balance;
  }

  // Reads the current balance (simulates an async DB call).
  async getBalance() {
    return new Promise((resolve) => setTimeout(() => resolve(this.balance), 10));
  }

  async debit(amount) {
    const bal = await this.getBalance();
    // Simulates the time a real request spends doing other work (fraud
    // checks, logging, etc.) before writing back the result.
    await new Promise((resolve) => setTimeout(resolve, 5));
    if (bal >= amount) {
      this.balance = bal - amount;
      return 'SUCCESS';
    }
    return 'FAILED';
  }
}

async function main() {
  const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const initialBalance = parseInt(input[0], 10);
  const debits = input[1].split(' ').map(Number);

  const wallet = new Wallet(initialBalance);

  // In production, debits arrive concurrently, multiple requests can hit
  // the wallet service at the same time. Simulate that here.
  const results = await Promise.all(debits.map((amount) => wallet.debit(amount)));

  console.log(wallet.balance);
  console.log(results.join(','));
}

main();

```

### Starter code: python

```python
import asyncio
import sys


class Wallet:
    def __init__(self, balance):
        self.balance = balance

    async def get_balance(self):
        await asyncio.sleep(0.01)
        return self.balance

    async def debit(self, amount):
        bal = await self.get_balance()
        await asyncio.sleep(0.005)
        if bal >= amount:
            self.balance = bal - amount
            return 'SUCCESS'
        return 'FAILED'


async def main():
    data = sys.stdin.read().strip().split('\n')
    initial_balance = int(data[0])
    debits = [int(x) for x in data[1].split(' ')]
    wallet = Wallet(initial_balance)
    results = await asyncio.gather(*[wallet.debit(amount) for amount in debits])
    print(wallet.balance)
    print(','.join(results))


asyncio.run(main())

```

### Starter code: java

```java
import java.util.*;
import java.io.*;
import java.util.concurrent.*;

public class Main {
  static int balance;
  static String[] results;
  static CyclicBarrier readBarrier;
  static Semaphore[] turn;

  static void debit(int index, int amount) throws Exception {
    int bal;
    synchronized (Main.class) {
      bal = balance;
    }
    readBarrier.await();
    Thread.sleep(5);
    turn[index].acquire();
    if (bal >= amount) {
      balance = bal - amount;
      results[index] = "SUCCESS";
    } else {
      results[index] = "FAILED";
    }
    if (index + 1 < turn.length) turn[index + 1].release();
  }

  public static void main(String[] args) throws Exception {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    balance = Integer.parseInt(br.readLine().trim());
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
        try { debit(idx, amounts[idx]); } catch (Exception e) { throw new RuntimeException(e); }
      });
    }
    for (Thread t : threads) t.start();
    for (Thread t : threads) t.join();

    System.out.println(balance);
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
    int balance;
    std::cin >> balance;
    std::vector<int> amounts;
    int amt;
    while (std::cin >> amt) amounts.push_back(amt);
    int n = (int)amounts.size();

    // In production, debits arrive concurrently. Every debit reads the
    // balance before any of them writes back, simulated here as two
    // separate phases: every read happens first, then every write, in the
    // order the debits were given.
    std::vector<int> staleReads(n);
    for (int i = 0; i < n; i++) staleReads[i] = balance;

    std::vector<std::string> results(n);
    for (int i = 0; i < n; i++) {
        if (staleReads[i] >= amounts[i]) {
            balance = staleReads[i] - amounts[i];
            results[i] = "SUCCESS";
        } else {
            results[i] = "FAILED";
        }
    }

    std::cout << balance << std::endl;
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
50
20 10 15 5

```

Expected:

```
0
SUCCESS,SUCCESS,SUCCESS,SUCCESS
```

**Test 2**

Input:

```
0
5 1

```

Expected:

```
0
FAILED,FAILED
```
