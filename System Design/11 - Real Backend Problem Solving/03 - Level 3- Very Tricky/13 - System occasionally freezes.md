# System Occasionally Freezes

*Level 3: Very Tricky* · Tags: Concurrency, Deadlock · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/system-occasionally-freezes

**The Deadlock That Happens Once a Day**

🕒 *Monday, 9:45 AM*

*The two-operation deadlock check is clean. The system still freezes, just not every day.*

The straightforward case, two operations directly blocking each other, was checked and ruled out weeks ago. But every so often, maybe once a day, a batch of jobs locks up completely and has to be killed manually. Nobody's found the smoking gun because nobody's looking past pairs, and this one runs through three operations, not two.

### Contract

- Each operation holds exactly one resource and may be waiting for exactly one other resource (or none).
- hasDeadlock(holdsOf, waitsFor) must detect a deadlock: following the chain from any operation, through whoever holds the resource it's waiting for, and so on, ever leads back to the operation it started from.
- This must hold for a cycle of any length, two operations, three, or more, not only the direct two-way case.
- If no such cycle exists anywhere in the chain, it must report no deadlock.

### Input

First line: the number of operations, n. Next n lines: "opId holdsResource waitsForResourceOrNONE".

### Output

One line: DEADLOCK or SAFE.

### Sample

```json
{
  "stdin": "3\nopA R1 R2\nopB R2 R3\nopC R3 R1\n",
  "expected": "DEADLOCK"
}
```

### Sample explanation

opA holds R1 and waits for R2 (held by opB), opB waits for R3 (held by opC), opC waits for R1 (held by opA), a three-way cycle.

### Starter code: javascript

```javascript
// Each operation holds one resource and may be waiting for another
// (already held by a different operation). A deadlock exists if following
// the chain of "who's waiting for what I'm holding" ever loops back to
// where it started.
// BUG: only checks a direct two-way wait (A waits for B, B waits for A),
// it never follows the chain further, so a longer cycle running through
// three or more operations goes undetected.
function hasDeadlock(holdsOf, waitsFor) {
  for (const op of Object.keys(waitsFor)) {
    const wanted = waitsFor[op];
    if (!wanted) continue;
    const blocker = holdsOf[wanted];
    if (!blocker) continue;
    const blockerWants = waitsFor[blocker];
    const blockerBlockedBy = blockerWants ? holdsOf[blockerWants] : null;
    if (blockerBlockedBy === op) return true;
  }
  return false;
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const holdsOf = {};
  const waitsFor = {};
  for (let i = 0; i < n; i++) {
    const parts = lines[1 + i].split(' ');
    const op = parts[0];
    const holds = parts[1];
    const waits = parts[2] === 'NONE' ? null : parts[2];
    holdsOf[holds] = op;
    waitsFor[op] = waits;
  }
  console.log(hasDeadlock(holdsOf, waitsFor) ? 'DEADLOCK' : 'SAFE');
}
main();

```

### Starter code: python

```python
import sys


def has_deadlock(holds_of, waits_for):
    for op in waits_for:
        wanted = waits_for[op]
        if not wanted:
            continue
        blocker = holds_of.get(wanted)
        if not blocker:
            continue
        blocker_wants = waits_for.get(blocker)
        blocker_blocked_by = holds_of.get(blocker_wants) if blocker_wants else None
        if blocker_blocked_by == op:
            return True
    return False


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    holds_of = {}
    waits_for = {}
    for i in range(n):
        parts = lines[1 + i].split(' ')
        op, holds, waits = parts[0], parts[1], parts[2]
        holds_of[holds] = op
        waits_for[op] = None if waits == 'NONE' else waits
    print('DEADLOCK' if has_deadlock(holds_of, waits_for) else 'SAFE')


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static boolean hasDeadlock(Map<String, String> holdsOf, Map<String, String> waitsFor) {
    for (String op : waitsFor.keySet()) {
      String wanted = waitsFor.get(op);
      if (wanted == null) continue;
      String blocker = holdsOf.get(wanted);
      if (blocker == null) continue;
      String blockerWants = waitsFor.get(blocker);
      String blockerBlockedBy = blockerWants != null ? holdsOf.get(blockerWants) : null;
      if (op.equals(blockerBlockedBy)) return true;
    }
    return false;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    Map<String, String> holdsOf = new HashMap<>();
    Map<String, String> waitsFor = new LinkedHashMap<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      String op = parts[0], holds = parts[1], waits = parts[2];
      holdsOf.put(holds, op);
      waitsFor.put(op, waits.equals("NONE") ? null : waits);
    }
    System.out.println(hasDeadlock(holdsOf, waitsFor) ? "DEADLOCK" : "SAFE");
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <map>
#include <vector>

int main() {
    int n;
    std::cin >> n;
    std::map<std::string, std::string> holdsOf;
    std::map<std::string, std::string> waitsFor;
    std::vector<std::string> opOrder;
    for (int i = 0; i < n; i++) {
        std::string op, holds, waits;
        std::cin >> op >> holds >> waits;
        holdsOf[holds] = op;
        waitsFor[op] = (waits == "NONE") ? "" : waits;
        opOrder.push_back(op);
    }
    bool deadlock = false;
    for (auto& op : opOrder) {
        std::string wanted = waitsFor[op];
        if (wanted.empty()) continue;
        if (!holdsOf.count(wanted)) continue;
        std::string blocker = holdsOf[wanted];
        std::string blockerWants = waitsFor[blocker];
        std::string blockerBlockedBy = (!blockerWants.empty() && holdsOf.count(blockerWants)) ? holdsOf[blockerWants] : "";
        if (blockerBlockedBy == op) { deadlock = true; break; }
    }
    std::cout << (deadlock ? "DEADLOCK" : "SAFE") << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
2
opA R1 R2
opB R2 R1

```

Expected:

```
DEADLOCK
```

**Test 2**

Input:

```
2
opA R1 R2
opB R2 NONE

```

Expected:

```
SAFE
```
