# Graceful Shutdown

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-graceful-shutdown

Copies of an agent are stopped all the time. Deploys replace them and autoscaling removes them and the platform moves them to other machines. The platform first sends a polite stop signal called SIGTERM. After a grace period it sends SIGKILL which ends the process at once. An agent that ignores SIGTERM is killed in the middle of whatever it was doing. A message may be half sent or a database write half done or a chat cut off. **Graceful shutdown** means reacting to SIGTERM properly. The agent stops taking new work and leaves the load balancer. It finishes runs in hand or saves a checkpoint so another copy can pick up the rest. It flushes logs and closes connections and exits before the grace period ends.

![SIGTERM arrives. The agent fails readiness and takes no new work. It finishes or checkpoints runs in hand. It flushes logs and closes connections. It exits before the grace ends](../images/aad-graceful-shutdown/overview.png)

*Stop politely and leave nothing half done.*

This lesson covers the shutdown signals and the steps of a clean stop. It also covers grace periods and long runs. A Python example then sends SIGTERM to two real worker processes and compares what each leaves behind.

---

## 1. Understanding Shutdown

These words describe how processes are stopped.

- **SIGTERM:** A signal asking a process to stop soon.
- **SIGKILL:** A signal that ends a process at once and cannot be caught.
- **Grace period:** The time between SIGTERM and SIGKILL.
- **In flight work:** Requests and jobs a copy is handling at that moment.
- **Pre stop delay:** A short pause so the load balancer stops sending traffic first.
- **Exit code:** The number a process returns when it ends with zero meaning success.

> 💡 **Think of It Like This**
> 
> Think of a lab technician at a diagnostic centre in Kanhangad at the end of her shift. The manager tells her the shift ends in half an hour. She stops taking new samples and finishes the report on her desk.
> 
> She writes on the board which report is next for the night staff. Then she logs out and leaves. If she had walked out the moment she was told one report would be half typed and nobody would know where to start.
> 
> **The manager's notice is SIGTERM. The half hour is the grace period. The note on the board is a checkpoint.**

---

## 2. A Real Story: Half Sent Reports

Kanhangad is a town in Kasaragod district in the north of Kerala. People from nearby villages come to its hospitals and labs.

### 2.1 The Setup

A diagnostic centre in Kanhangad used an agent worker to send lab reports to patients with a short note in plain words. Director Dr Raghavan Nambiar wanted reports delivered within an hour of testing. Developer Anjali Krishnan deployed the worker on a container platform with rolling deploys.

### 2.2 What Went Wrong

The worker had no handler for SIGTERM. Every deploy killed it after the default grace period while it was sending reports. Some patients got a note without the report file. Others got nothing because the report was marked as started but never finished. The API copies also kept taking new chats for a few seconds after shutdown began and those chats failed.

Patients called the centre asking where their reports were after every release.

![A deploy stopped old copies. The agent ignored the stop signal. It was killed while sending lab reports. Patients got half reports or none](../images/aad-graceful-shutdown/killed.png)

*A stop signal ignored becomes a hard kill.*

### 2.3 Stopping Cleanly

Anjali added a shutdown routine.

> 💡 **Step by Step**
> 
> - A SIGTERM handler set a stopping flag.
> - The API failed its readiness check so the balancer stopped sending traffic.
> - Workers took no new reports once the flag was on.
> - The report in hand was finished and the next one was saved as a checkpoint.
> - Logs and traces were flushed and database connections closed.
> - The grace period was raised to sixty seconds to fit the longest report.

---

## 3. Shutdown Timeline

Plan the grace period as a timeline.

![At 0 seconds SIGTERM arrives. From 0 to 5 seconds the copy leaves the balancer. From 5 to 50 seconds runs finish. From 50 to 55 seconds state is saved and logs flushed. At 60 seconds SIGKILL comes if the copy is still up](../images/aad-graceful-shutdown/timeline.png)

*Each step has a slot inside the grace period.*

| Platform | Setting for Grace Period | Default |
|---|---|---|
| Kubernetes | terminationGracePeriodSeconds | 30 seconds |
| Amazon ECS | stopTimeout on the container | 30 seconds |
| Docker | docker stop with the -t or --time option | 10 seconds |
| Docker Compose | stop_grace_period | 10 seconds |
| Cloud Run | Not configurable | 10 seconds after SIGTERM |

> **Golden Rule**
> 
> Set the grace period longer than your normal run and checkpoint anything longer. Runs that cannot finish in time must save their place for another copy.

---

## 4. Steps of a Clean Stop

The order matters.

1. Catch SIGTERM and set a stopping flag.
2. Fail readiness and stop pulling from queues.
3. Finish requests and jobs that are in hand.
4. Checkpoint long runs and return their jobs to the queue.
5. Flush logs and traces and metrics.
6. Close database and queue connections and exit with code zero.

Two pieces of setup outside the code decide whether these steps ever run. First the signal must reach Python. In a Dockerfile use the exec form of `CMD` with square brackets so Python runs as the main process of the container.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["python", "-m", "app.report_worker"]
```

The shell form `CMD python -m app.report_worker` starts a shell first and Python may run as its child. A shell as the main process may not pass SIGTERM on. If you need a start script end it with `exec python -m app.report_worker` or run the container with a small init such as tini. Second the load balancer needs a moment to stop sending traffic. On Kubernetes a short preStop hook gives it that time. The hook runs before SIGTERM is sent and its time counts inside the grace period.

```yaml
spec:
  terminationGracePeriodSeconds: 60
  containers:
    - name: report-worker
      image: lab-reports:3.1.0
      lifecycle:
        preStop:
          exec:
            command: ["sleep", "5"]
```

For the API copies most Python servers already do part of this work. Uvicorn stops accepting new connections on SIGTERM and waits for open requests. Its `--timeout-graceful-shutdown` option sets how long it waits. Your own code still has to finish or checkpoint agent runs and flush logs.

---

## 5. Long Runs and Streams

Agents often hold work longer than any grace period.

- **Checkpoint and requeue:** Save the step reached and let another worker resume.
- **Tell streaming clients:** Send a final event so the client reconnects.
- **Avoid new long steps:** Do not start a tool call that cannot finish in time.
- **Use idempotency:** A resumed run must not repeat a finished side effect.

---

## 6. Graceful Shutdown in Python

This example starts a real worker process that sends six reports taking 0.3 seconds each. The parent sends SIGTERM after 0.45 seconds while report two is being sent. The first worker has no handler so it is killed at once. The second sets a flag and finishes report two. It then saves a checkpoint naming report three and exits cleanly.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. It runs on Linux and macOS where SIGTERM can be sent to a child process.

```python
import json
import os
import signal
import subprocess
import sys
import tempfile
import time

WORKER = r'''
import json
import signal
import sys
import time

mode, state_file = sys.argv[1], sys.argv[2]
stopping = False


def on_term(signum, frame):
    global stopping
    stopping = True
    print("  SIGTERM received  stop taking new reports", flush=True)


if mode == "graceful":
    signal.signal(signal.SIGTERM, on_term)

reports = [f"R-{n}" for n in range(1, 7)]
for report in reports:
    if stopping:
        with open(state_file, "w") as f:
            json.dump({"next": report}, f)
        print(f"  saved checkpoint  next report {report}", flush=True)
        break
    print(f"  {report} started", flush=True)
    time.sleep(0.3)
    print(f"  {report} sent to patient", flush=True)
else:
    print("  all reports sent", flush=True)
print("  logs flushed and connections closed  exit 0", flush=True)
'''


def run(mode):
    with tempfile.TemporaryDirectory() as tmp:
        state = os.path.join(tmp, "state.json")
        proc = subprocess.Popen(
            [sys.executable, "-c", WORKER, mode, state],
            stdout=subprocess.PIPE,
            text=True,
        )
        time.sleep(0.45)
        proc.send_signal(signal.SIGTERM)
        try:
            out, _ = proc.communicate(timeout=3)
        except subprocess.TimeoutExpired:
            proc.kill()
            out, _ = proc.communicate()
        print(out, end="")
        code = proc.returncode
        print(f"  exit code {code}" + ("  killed mid report" if code < 0 else ""))
        if os.path.exists(state):
            with open(state) as f:
                print("  checkpoint on disk", json.load(f))
        else:
            print("  no checkpoint on disk")


def main():
    print("Deploy sends SIGTERM at 0.45 s while reports take 0.3 s each")
    print()
    print("Worker that ignores shutdown")
    run("naive")
    print()
    print("Worker with graceful shutdown")
    run("graceful")


main()
```

### 6.2 What You Will See

Save the file as graceful_shutdown.py and run `python graceful_shutdown.py`.

```text
Deploy sends SIGTERM at 0.45 s while reports take 0.3 s each

Worker that ignores shutdown
  R-1 started
  R-1 sent to patient
  R-2 started
  exit code -15  killed mid report
  no checkpoint on disk

Worker with graceful shutdown
  R-1 started
  R-1 sent to patient
  R-2 started
  SIGTERM received  stop taking new reports
  R-2 sent to patient
  saved checkpoint  next report R-3
  logs flushed and connections closed  exit 0
  exit code 0
  checkpoint on disk {'next': 'R-3'}
```

### 6.3 How the Code Works

1. **WORKER.** The worker program run as a child process.
2. **on_term.** Sets the stopping flag when SIGTERM arrives.
3. **report loop.** Checks the flag before each report and saves a checkpoint once it is on.
4. **run.** Starts the worker and sends SIGTERM and prints what happened.
5. **returncode.** A negative code means the process was killed by a signal.

Look at the first worker. It ended with exit code minus 15 while report two was half sent and left no checkpoint. The second worker finished report two and saved report three as the next one. It exited with code zero so a new copy can pick up exactly where it stopped.

### 6.4 Try These Changes Yourself

1. Send SIGTERM after 1 second and see which report is saved.
2. Make each report take 5 seconds and add a time limit for the handler.
3. Print the time spent between SIGTERM and exit.

---

## 7. Common Mistakes

These mistakes turn every deploy into small damage.

### 7.1 Mistakes Teams Make

- No SIGTERM handler.
- Taking new work after the stop signal.
- A grace period shorter than normal runs.
- No checkpoint for long runs.
- Logs lost because they were never flushed.
- A shell script as the main process that never passes the signal on.

> **Golden Rule**
> 
> Make the agent process the one that receives signals in the container. A wrapper shell that does not forward SIGTERM means the agent is always killed hard.

---

## 8. Interview Questions

These questions check whether you understand graceful shutdown.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is SIGTERM? | A signal asking a process to stop soon. |
| What happens after the grace period? | SIGKILL ends the process at once. |
| What is the first step on SIGTERM? | Stop taking new work and fail readiness. |
| What about runs longer than the grace period? | Checkpoint them and return them to the queue. |
| Why flush logs on shutdown? | So the last events are not lost. |
| Why can a wrapper shell cause trouble? | It may not forward SIGTERM to the agent. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Handle SIGTERM in the agent process.
- Stop new work and leave the balancer.
- Finish or checkpoint work in hand.
- Flush and close and exit with zero.
- Size the grace period to real runs.

### 9.2 What Comes Next

Clean stops make safe releases possible. The next lesson **Deployment Strategies** covers rolling and blue green and canary releases.

