# API Tells User Their Update Didn't Happen

*Level 4: Production Nightmare* · Tags: Distributed Systems, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/api-tells-user-their-update-didnt-happen

**The Replica That Doesn't Know**

🕒 *Thursday, 12:10 PM*

*The change is sitting right there in the database. The user was told it failed and to try again.*

Support is fielding confused users who retried an update after seeing a failure message, only to find out later their FIRST attempt actually worked. The write itself always succeeds. Somewhere between the write completing and the response reaching the user, something is deciding to report failure anyway, based on something that has nothing to do with whether the data is actually there.

### Contract

- updateAndConfirm(db, key, value, ...) must write the value and report UPDATE_SUCCEEDED whenever the write itself succeeds.
- How long replication to other nodes happens to take must never change whether the API reports success or failure to the caller, that's an internal operational detail, not a correctness signal.
- A user must never be told an update failed when the data they submitted is actually present and durable.

### Input

One line: "key value replicationTimeoutMs actualReplicationTimeMs".

### Output

Two lines: the result reported to the user (UPDATE_SUCCEEDED or UPDATE_FAILED), then what's actually in the database for that key.

### Sample

```json
{
  "stdin": "key1 val1 100 500\n",
  "expected": "UPDATE_SUCCEEDED\nval1"
}
```

### Sample explanation

Replication took 500ms against a 100ms internal timeout, slower than expected, but the write itself succeeded and the value is right there in the database, the user must be told it succeeded.

### Starter code: javascript

```javascript
// BUG: reports the update as FAILED to the user if replication to
// followers takes longer than an internal timeout, even though the
// write itself succeeded and is fully durable, replication speed is an
// internal operational detail, not a reason to tell the user their
// change didn't happen.
function updateAndConfirm(db, key, value, replicationTimeoutMs, actualReplicationTimeMs) {
  db[key] = value;
  if (actualReplicationTimeMs > replicationTimeoutMs) {
    return 'UPDATE_FAILED';
  }
  return 'UPDATE_SUCCEEDED';
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [key, value, timeout, actual] = lines[0].split(' ');
  const db = {};
  const result = updateAndConfirm(db, key, value, Number(timeout), Number(actual));
  console.log(result);
  console.log(db[key] === undefined ? '(null)' : db[key]);
}
main();

```

### Starter code: python

```python
import sys


def update_and_confirm(db, key, value, replication_timeout_ms, actual_replication_time_ms):
    db[key] = value
    if actual_replication_time_ms > replication_timeout_ms:
        return 'UPDATE_FAILED'
    return 'UPDATE_SUCCEEDED'


def main():
    line = sys.stdin.read().strip().split('\n')[0]
    key, value, timeout, actual = line.split(' ')
    db = {}
    result = update_and_confirm(db, key, value, int(timeout), int(actual))
    print(result)
    print('(null)' if key not in db else db[key])


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    String key = parts[0], value = parts[1];
    int timeout = Integer.parseInt(parts[2]);
    int actual = Integer.parseInt(parts[3]);
    Map<String, String> db = new HashMap<>();
    db.put(key, value);
    String result = actual > timeout ? "UPDATE_FAILED" : "UPDATE_SUCCEEDED";
    System.out.println(result);
    System.out.println(db.getOrDefault(key, "(null)"));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <map>

int main() {
    std::string key, value;
    int timeout, actual;
    std::cin >> key >> value >> timeout >> actual;
    std::map<std::string, std::string> db;
    db[key] = value;
    std::cout << (actual > timeout ? "UPDATE_FAILED" : "UPDATE_SUCCEEDED") << std::endl;
    std::cout << db[key] << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
orderStatus shipped 200 250

```

Expected:

```
UPDATE_SUCCEEDED
shipped
```

**Test 2**

Input:

```
user42 renamed 50 20

```

Expected:

```
UPDATE_SUCCEEDED
renamed
```
