# Retry Mechanism Creates More Requests

*Level 3: Very Tricky* · Tags: Retries, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/retry-mechanism-creates-more-requests

**The Retry That Makes Everything Worse**

🕒 *Monday, 3:15 PM*

*The queue never drains. Every task that fails just comes back around, forever.*

A background worker processes a job queue, requeuing anything that fails. Most jobs succeed within a couple of tries. But the queue depth graph only ever goes up, never down to zero, even during quiet hours. Something about a retried job makes it look, to the rest of the system, exactly like it's never been tried before.

### Contract

- processQueue(queue, maxSteps) processes tasks one at a time, requeuing any that haven't yet succeeded.
- Each task tracks how many times it has already been attempted.
- A requeued task must carry forward its attempt count, incremented by one, not start over.
- A task whose willSucceedOnAttempt has been reached by its current attempt count must be counted as processed and must not be requeued.

### Input

First line: number of tasks, n. Second line: maxSteps, a safety cap on how many dequeue operations to simulate. Next n lines: willSucceedOnAttempt for that task (the attempt number on which it will finally succeed).

### Output

Two lines: the number of tasks successfully processed, then the number still remaining in the queue after maxSteps.

### Sample

```json
{
  "stdin": "2\n20\n1\n3\n",
  "expected": "2\n0"
}
```

### Sample explanation

One task succeeds on its first attempt, the other needs three attempts. Both must eventually be counted as processed, leaving nothing in the queue.

### Starter code: javascript

```javascript
// A background job processes a queue of tasks. When a task fails, it gets
// requeued for retry.
// BUG: a retried task is re-enqueued as a brand-new task (a fresh attempt
// counter starting at 1), instead of preserving how many times it has
// already been retried, so a task that only succeeds on, say, its third
// attempt keeps resetting back to "attempt 1" forever and never actually
// gets there, the queue never shrinks for it.
function processQueue(queue, maxSteps) {
  let nextTaskId = queue.length;
  let processed = 0;
  let steps = 0;
  const q = queue.map((t) => ({ ...t }));
  while (q.length > 0 && steps < maxSteps) {
    steps++;
    const task = q.shift();
    if (task.willSucceedOnAttempt <= task.attempt) {
      processed++;
    } else {
      q.push({ id: nextTaskId++, attempt: 1, willSucceedOnAttempt: task.willSucceedOnAttempt });
    }
  }
  return { processed, remaining: q.length };
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const maxSteps = parseInt(lines[1], 10);
  const queue = [];
  for (let i = 0; i < n; i++) {
    const willSucceedOnAttempt = parseInt(lines[2 + i], 10);
    queue.push({ id: i, attempt: 1, willSucceedOnAttempt });
  }
  const { processed, remaining } = processQueue(queue, maxSteps);
  console.log(processed);
  console.log(remaining);
}
main();

```

### Starter code: python

```python
import sys
from collections import deque


def process_queue(queue, max_steps):
    next_task_id = len(queue)
    processed = 0
    steps = 0
    q = deque(dict(t) for t in queue)
    while q and steps < max_steps:
        steps += 1
        task = q.popleft()
        if task['willSucceedOnAttempt'] <= task['attempt']:
            processed += 1
        else:
            q.append({'id': next_task_id, 'attempt': 1, 'willSucceedOnAttempt': task['willSucceedOnAttempt']})
            next_task_id += 1
    return processed, len(q)


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    max_steps = int(lines[1])
    queue = []
    for i in range(n):
        will_succeed = int(lines[2 + i])
        queue.append({'id': i, 'attempt': 1, 'willSucceedOnAttempt': will_succeed})
    processed, remaining = process_queue(queue, max_steps)
    print(processed)
    print(remaining)


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class Task { int attempt; int willSucceedOnAttempt; Task(int a, int w) { attempt=a; willSucceedOnAttempt=w; } }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    int maxSteps = Integer.parseInt(br.readLine().trim());
    Deque<Task> q = new ArrayDeque<>();
    for (int i = 0; i < n; i++) {
      int willSucceed = Integer.parseInt(br.readLine().trim());
      q.add(new Task(1, willSucceed));
    }
    int processed = 0;
    int steps = 0;
    while (!q.isEmpty() && steps < maxSteps) {
      steps++;
      Task task = q.poll();
      if (task.willSucceedOnAttempt <= task.attempt) {
        processed++;
      } else {
        q.add(new Task(1, task.willSucceedOnAttempt));
      }
    }
    System.out.println(processed);
    System.out.println(q.size());
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <deque>

struct Task { int attempt; int willSucceedOnAttempt; };

int main() {
    int n, maxSteps;
    std::cin >> n >> maxSteps;
    std::deque<Task> q;
    for (int i = 0; i < n; i++) {
        int willSucceed;
        std::cin >> willSucceed;
        q.push_back(Task{1, willSucceed});
    }
    int processed = 0, steps = 0;
    while (!q.empty() && steps < maxSteps) {
        steps++;
        Task task = q.front();
        q.pop_front();
        if (task.willSucceedOnAttempt <= task.attempt) {
            processed++;
        } else {
            q.push_back(Task{1, task.willSucceedOnAttempt});
        }
    }
    std::cout << processed << std::endl;
    std::cout << q.size() << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
3
50
1
2
4

```

Expected:

```
3
0
```

**Test 2**

Input:

```
1
5
1

```

Expected:

```
1
0
```
