# Consumer Processes An Outdated State

*Level 4: Production Nightmare* · Tags: Distributed Systems, Data Integrity · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/consumer-processes-an-outdated-state

**The Event That Was Never Lost**

🕒 *Tuesday, 11:15 AM*

*The newest update was applied correctly. Then it just reverted, for no reason anyone can find.*

A record's state updates correctly, right up until it doesn't, and rolls back to a value from minutes earlier with no corresponding action from any user. Message queues guarantee at-least-once delivery, never exactly-once, and one of the earlier, already-applied events got redelivered, arriving late, well after a newer one had already landed.

### Contract

- applyEvent(state, version, value) updates state to the given value only if version is newer than whatever was last applied.
- An event whose version is less than or equal to the current lastAppliedVersion must be ignored entirely, it must not change value or lastAppliedVersion.
- Events may arrive in any order, state must always end up reflecting whichever event has the HIGHEST version seen, regardless of arrival order.

### Input

First line: number of events, n. Next n lines: "version value", in the order they arrive (not necessarily sorted by version).

### Output

Two lines: the final value, then the final lastAppliedVersion.

### Sample

```json
{
  "stdin": "3\n1 A\n2 B\n1 A\n",
  "expected": "B\n2"
}
```

### Sample explanation

Version 1 (A) then version 2 (B) arrive in order, then version 1 (A) is redelivered late, it must be ignored since version 2 has already been applied.

### Starter code: javascript

```javascript
// BUG: blindly applies whatever event arrives, regardless of its version
// number, so a redelivered OLDER event that arrives after a NEWER event
// has already been applied overwrites the current state with stale data.
function applyEvent(state, version, value) {
  state.value = value;
  state.lastAppliedVersion = version;
  return state;
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const state = { value: null, lastAppliedVersion: 0 };
  for (let i = 0; i < n; i++) {
    const [version, value] = lines[1 + i].split(' ');
    applyEvent(state, Number(version), value);
  }
  console.log(state.value);
  console.log(state.lastAppliedVersion);
}
main();

```

### Starter code: python

```python
import sys


def apply_event(state, version, value):
    state['value'] = value
    state['lastAppliedVersion'] = version
    return state


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    state = {'value': None, 'lastAppliedVersion': 0}
    for i in range(n):
        version, value = lines[1 + i].split(' ')
        apply_event(state, int(version), value)
    print(state['value'])
    print(state['lastAppliedVersion'])


main()

```

### Starter code: java

```java
import java.io.*;

public class Main {
  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    String value = null;
    int lastAppliedVersion = 0;
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      int version = Integer.parseInt(parts[0]);
      value = parts[1];
      lastAppliedVersion = version;
    }
    System.out.println(value);
    System.out.println(lastAppliedVersion);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>

int main() {
    int n;
    std::cin >> n;
    std::string value;
    int lastAppliedVersion = 0;
    for (int i = 0; i < n; i++) {
        int version; std::string v;
        std::cin >> version >> v;
        value = v;
        lastAppliedVersion = version;
    }
    std::cout << value << std::endl;
    std::cout << lastAppliedVersion << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
4
1 A
3 C
4 D
2 B

```

Expected:

```
D
4
```

**Test 2**

Input:

```
2
5 X
5 X

```

Expected:

```
X
5
```
