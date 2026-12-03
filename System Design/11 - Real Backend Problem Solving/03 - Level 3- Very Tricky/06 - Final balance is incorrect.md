# Final Balance Is Incorrect

*Level 3: Very Tricky* · Tags: Concurrency, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/final-balance-is-incorrect

**The Wallet That Loses Money**

🕒 *Sunday, 1:45 AM*

*A deposit and a withdrawal, both logged as successful. The balance reflects neither.*

A customer's account shows a deposit confirmation and a withdrawal confirmation from the same minute, both marked successful in the logs. The balance on the account doesn't match what either operation, or both together, should have produced. One of the two updates simply vanished.

### Contract

- Wallet is constructed with a starting balance.
- deposit(amount) always succeeds and increases the balance by amount.
- withdraw(amount) succeeds and decreases the balance by amount if the balance is at least amount, otherwise it fails and changes nothing.
- When a deposit and a withdrawal (or any mix of either) run concurrently, the final balance must reflect every operation that reported success, deposits added and withdrawals subtracted, regardless of which type of operation ran alongside which.

### Input

Two lines: the starting balance, then a space-separated list of operations, each "D:amount" (deposit) or "W:amount" (withdraw), to run concurrently.

### Output

Two lines: the balance after all operations settle, then every operation's result, in request order, comma-separated.

### Sample

```json
{
  "stdin": "100\nD:50 W:30\n",
  "expected": "120\nDEPOSITED,SUCCESS"
}
```

### Sample explanation

Starting at 100, a deposit of 50 and a withdrawal of 30 run concurrently, both succeed, and the balance must reflect both: 100 + 50 - 30 = 120.

### Starter code: javascript

```javascript
class Wallet {
  constructor(balance) {
    this.balance = balance;
  }

  async getBalance() {
    return new Promise((resolve) => setTimeout(() => resolve(this.balance), 10));
  }

  // BUG: both deposit and withdraw read the balance, do other work, then
  // write back based on the stale value they read, so a deposit and a
  // withdrawal running concurrently can silently lose one of the two.
  async deposit(amount) {
    const bal = await this.getBalance();
    await new Promise((resolve) => setTimeout(resolve, 5));
    this.balance = bal + amount;
    return 'DEPOSITED';
  }

  async withdraw(amount) {
    const bal = await this.getBalance();
    await new Promise((resolve) => setTimeout(resolve, 5));
    if (bal >= amount) {
      this.balance = bal - amount;
      return 'SUCCESS';
    }
    return 'FAILED';
  }
}

async function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const startBalance = parseInt(lines[0], 10);
  const ops = lines[1].split(' ');
  const wallet = new Wallet(startBalance);

  const results = await Promise.all(ops.map((op) => {
    const [type, amountStr] = op.split(':');
    const amount = Number(amountStr);
    return type === 'D' ? wallet.deposit(amount) : wallet.withdraw(amount);
  }));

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

    async def deposit(self, amount):
        bal = await self.get_balance()
        await asyncio.sleep(0.005)
        self.balance = bal + amount
        return 'DEPOSITED'

    async def withdraw(self, amount):
        bal = await self.get_balance()
        await asyncio.sleep(0.005)
        if bal >= amount:
            self.balance = bal - amount
            return 'SUCCESS'
        return 'FAILED'


async def main():
    lines = sys.stdin.read().strip().split('\n')
    start_balance = int(lines[0])
    ops = lines[1].split(' ')
    wallet = Wallet(start_balance)

    coros = []
    for op in ops:
        kind, amount_str = op.split(':')
        amount = int(amount_str)
        coros.append(wallet.deposit(amount) if kind == 'D' else wallet.withdraw(amount))

    results = await asyncio.gather(*coros)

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

  static void doOp(int index, char type, int amount) throws Exception {
    int bal;
    synchronized (Main.class) {
      bal = balance;
    }
    readBarrier.await();
    Thread.sleep(5);
    turn[index].acquire();
    if (type == 'D') {
      balance = bal + amount;
      results[index] = "DEPOSITED";
    } else {
      if (bal >= amount) {
        balance = bal - amount;
        results[index] = "SUCCESS";
      } else {
        results[index] = "FAILED";
      }
    }
    if (index + 1 < turn.length) turn[index + 1].release();
  }

  public static void main(String[] args) throws Exception {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    balance = Integer.parseInt(br.readLine().trim());
    String[] parts = br.readLine().trim().split(" ");
    int n = parts.length;
    char[] types = new char[n];
    int[] amounts = new int[n];
    for (int i = 0; i < n; i++) {
      String[] kv = parts[i].split(":");
      types[i] = kv[0].charAt(0);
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
        try { doOp(idx, types[idx], amounts[idx]); } catch (Exception e) { throw new RuntimeException(e); }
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
#include <sstream>

int main() {
    int balance;
    std::cin >> balance;
    std::cin.ignore();
    std::string line;
    std::getline(std::cin, line);
    std::istringstream iss(line);
    std::vector<char> types;
    std::vector<int> amounts;
    std::string token;
    while (iss >> token) {
        types.push_back(token[0]);
        amounts.push_back(std::stoi(token.substr(2)));
    }
    int n = (int)types.size();

    std::vector<int> staleReads(n);
    for (int i = 0; i < n; i++) staleReads[i] = balance;

    std::vector<std::string> results(n);
    for (int i = 0; i < n; i++) {
        if (types[i] == 'D') {
            balance = staleReads[i] + amounts[i];
            results[i] = "DEPOSITED";
        } else {
            if (staleReads[i] >= amounts[i]) {
                balance = staleReads[i] - amounts[i];
                results[i] = "SUCCESS";
            } else {
                results[i] = "FAILED";
            }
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
200
D:100 W:50 D:20

```

Expected:

```
270
DEPOSITED,SUCCESS,DEPOSITED
```

**Test 2**

Input:

```
50
W:20 W:20 W:20

```

Expected:

```
10
SUCCESS,SUCCESS,FAILED
```
