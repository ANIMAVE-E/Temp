# Requests Start Timing Out

*Level 3: Very Tricky* · Tags: Timeouts, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/requests-start-timing-out

**The Retry That Makes Everything Worse**

🕒 *Monday, 2:30 PM*

*The client's timeout is 100ms. The chain of calls it triggers can run for 300ms without anything actually being wrong.*

A single incoming request fans out into a chain of internal service calls, each one individually fast. The client gave up on this request a while ago, its timeout was 100ms. But nothing downstream knows that, every hop in the chain thinks it has the full 100ms to work with, no matter how much of that time already got spent.

### Contract

- runChain(latencies, totalBudgetMs) simulates a request passing through a chain of hops, each taking latencies[i] time.
- Each hop must only be given whatever time remains of totalBudgetMs after all previous hops, not a fresh copy of the original budget.
- A hop that would exceed the remaining budget must be marked TIMEOUT and consume exactly the remaining budget, not its full requested latency.
- Once the budget is fully consumed, every remaining hop must be marked TIMEOUT immediately, consuming no additional time.
- Total elapsed time across the whole chain must never exceed totalBudgetMs.

### Input

Two lines: the total budget in ms, then a space-separated list of each hop's latency.

### Output

Two lines: total elapsed time, then every hop's result (SUCCESS or TIMEOUT), comma-separated.

### Sample

```json
{
  "stdin": "100\n60 60 60\n",
  "expected": "100\nSUCCESS,TIMEOUT,TIMEOUT"
}
```

### Sample explanation

The first hop uses 60 of the 100ms budget, leaving 40. The second hop needs 60 but only 40 remains, so it times out using up the rest, leaving nothing for the third hop.

### Starter code: javascript

```javascript
// A request travels through a chain of downstream service calls. The
// caller sets an overall deadline for the WHOLE chain, each hop should
// only get whatever time is left of that deadline, not a fresh copy.
// BUG: passes the ORIGINAL total budget to every hop instead of the
// remaining budget, so a chain of several slow-but-individually-fine
// services can each burn the full budget, and the total elapsed time
// ends up far past what the caller was ever willing to wait.
function runChain(latencies, totalBudgetMs) {
  let elapsed = 0;
  const results = [];
  for (const latency of latencies) {
    if (totalBudgetMs <= 0) {
      results.push('TIMEOUT');
      continue;
    }
    if (latency <= totalBudgetMs) {
      elapsed += latency;
      results.push('SUCCESS');
    } else {
      elapsed += totalBudgetMs;
      results.push('TIMEOUT');
    }
  }
  return { elapsed, results };
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const budget = parseInt(lines[0], 10);
  const latencies = lines[1].split(' ').map(Number);
  const { elapsed, results } = runChain(latencies, budget);
  console.log(elapsed);
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import sys


def run_chain(latencies, total_budget_ms):
    elapsed = 0
    results = []
    for latency in latencies:
        if total_budget_ms <= 0:
            results.append('TIMEOUT')
            continue
        if latency <= total_budget_ms:
            elapsed += latency
            results.append('SUCCESS')
        else:
            elapsed += total_budget_ms
            results.append('TIMEOUT')
    return elapsed, results


def main():
    lines = sys.stdin.read().strip().split('\n')
    budget = int(lines[0])
    latencies = [int(x) for x in lines[1].split(' ')]
    elapsed, results = run_chain(latencies, budget)
    print(elapsed)
    print(','.join(results))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int budget = Integer.parseInt(br.readLine().trim());
    String[] parts = br.readLine().trim().split(" ");
    int n = parts.length;
    int[] latencies = new int[n];
    for (int i = 0; i < n; i++) latencies[i] = Integer.parseInt(parts[i]);

    int elapsed = 0;
    List<String> results = new ArrayList<>();
    for (int latency : latencies) {
      if (budget <= 0) {
        results.add("TIMEOUT");
        continue;
      }
      if (latency <= budget) {
        elapsed += latency;
        results.add("SUCCESS");
      } else {
        elapsed += budget;
        results.add("TIMEOUT");
      }
    }
    System.out.println(elapsed);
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
    int budget;
    std::cin >> budget;
    std::vector<int> latencies;
    int x;
    while (std::cin >> x) latencies.push_back(x);

    int elapsed = 0;
    std::vector<std::string> results;
    for (int latency : latencies) {
        if (budget <= 0) {
            results.push_back("TIMEOUT");
            continue;
        }
        if (latency <= budget) {
            elapsed += latency;
            results.push_back("SUCCESS");
        } else {
            elapsed += budget;
            results.push_back("TIMEOUT");
        }
    }
    std::cout << elapsed << std::endl;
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
50
20 20 20

```

Expected:

```
50
SUCCESS,SUCCESS,TIMEOUT
```

**Test 2**

Input:

```
50
10 15 20

```

Expected:

```
45
SUCCESS,SUCCESS,SUCCESS
```
