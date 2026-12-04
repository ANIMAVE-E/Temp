# Sandboxed Code Execution

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-sandboxed-code-execution

Coding agents run code all the time. They run tests and scripts and snippets they just wrote. Some of that code will loop forever or fill a disk or read something it should not. **Sandboxed code execution** runs such code in a fenced space. Each run gets a fresh throwaway folder. The process has caps on processor use and file size and a real time limit. It sees a clean environment with no secrets. Bigger setups add containers with no network or separate machines. Whatever happens inside the sandbox stays there.

![Code to run gets a fresh throwaway folder. Limits on CPU and file size and time apply. A clean environment has no secrets. The result comes back and the folder is deleted](../images/aad-sandboxed-code-execution/overview.png)

*Run anything but keep it in a box.*

This lesson covers the risks of running code directly and the layers of a sandbox. A Python example then runs five snippets including an endless loop and a huge file. Each is stopped by the right limit.

---

## 1. Understanding Sandboxes

These words describe running code safely.

- **Sandbox:** A fenced space where code runs without reaching anything outside.
- **CPU limit:** The most processor time a run may use.
- **File size limit:** The largest file a run may write.
- **Wall clock timeout:** The longest a run may take in real time.
- **Isolated mode:** Python's -I flag that ignores user settings and paths.
- **Container:** A separate space with its own files and network rules.

> 💡 **Think of It Like This**
> 
> Think of a cooking contest at a college in Kasaragod. Each team cooks in its own stall with one gas cylinder and one hour on the clock. The stall has no door into the college kitchen.
> 
> When time is up the stall is cleaned for the next team. A team that sets its pan on fire burns only its own stall.
> 
> **The stall is the sandbox and the one cylinder is the CPU limit. The hour is the timeout and cleaning the stall is deleting the folder.**

---

## 2. A Real Story: The Contest That Stopped

Kasaragod in northern Kerala has several engineering colleges. They hold coding contests where students submit programs online.

### 2.1 The Setup

A college in Kasaragod ran its coding contest on its own judge app. Contest coordinator Fathima Beevi wanted results within seconds. Developer Arun Nambiar ran every submission directly on the main server. The same server held the contest database password in its environment.

### 2.2 What Went Wrong

During the final round one submission looped forever. Another wrote a huge file that filled the disk. The server stopped responding and the contest halted for two hours.

A student also noticed that a submission could print environment values. That included the database password.

![Submissions ran on the main server. One looped forever and one filled the disk. The server stopped responding and the contest halted for two hours](../images/aad-sandboxed-code-execution/exam-day.png)

*Untrusted code ran where trusted data lived.*

### 2.3 Running Code in a Box

Arun rebuilt the judge around a sandbox.

> 💡 **Step by Step**
> 
> - Each submission ran in its own throwaway folder.
> - Processor use and written bytes were capped for each run.
> - A clock cutoff stopped runs that slept or waited.
> - The environment held only a safe PATH and no passwords.
> - Submissions ran in containers with no network on a separate machine.

---

## 3. Risks of Running Code Directly

Every one of these happens in real projects.

| Risk | Example | Fence |
|---|---|---|
| Endless work | A loop that never ends | CPU limit |
| Waiting forever | A sleep or a network wait | Wall clock timeout |
| Filling the disk | Writing a huge file | File size limit |
| Eating all memory | Building a list of a billion items | Memory limit |
| Too many processes | A fork bomb that keeps starting copies of itself | Process count limit |
| Reading secrets | Printing environment values | Clean environment |
| Touching other files | Writing outside its folder | Container or separate user |
| Calling out | Sending data to the internet | No network in the container |

---

## 4. Layers of a Sandbox

Each layer stops a different kind of escape.

![Process limits on CPU and file size come first. A wall clock timeout comes next. A container with no network adds more. A separate machine is used for risky code](../images/aad-sandboxed-code-execution/layers.png)

*Stack the layers to match the risk.*

- **Process limits:** Cheap and quick and good for loops and big files.
- **Timeout:** Catches waits that use no CPU.
- **Clean environment:** Keeps secrets out of reach.
- **Container:** Gives the run its own files and turns the network off.
- **Separate machine:** For code from strangers such as contest entries.
- **Throwaway folders:** Delete everything after each run.

### 4.1 A Container Sandbox in Practice

Process limits are a good start but the child can still read any file the user can read and open network connections. A container closes those gaps. A typical Docker run for one untrusted job looks like this.

```bash
docker run --rm --network none \
  --memory 512m --cpus 1 --pids-limit 128 \
  --read-only --tmpfs /tmp \
  --user 1000:1000 --cap-drop ALL \
  --security-opt no-new-privileges \
  -v "$PWD/job:/work" -w /work \
  python:3.12-slim timeout 30 python main.py
```

- **--rm:** Deletes the container after the run.
- **--network none:** No network at all so nothing can be sent out.
- **--memory and --cpus and --pids-limit:** Cap memory and processor share and the number of processes. The last one stops fork bombs.
- **--read-only with --tmpfs /tmp:** The image cannot be changed. Only /tmp and the mounted job folder can be written.
- **--user and --cap-drop ALL and no-new-privileges:** The code runs as a normal user with no extra kernel powers.
- **timeout 30:** A wall clock limit inside the container.

A normal container shares the host's kernel. A bug in the kernel can let hostile code escape. So for code from strangers teams add a stronger wall. gVisor puts its own kernel layer between the code and the host. Firecracker runs each job in a tiny virtual machine. Hosted sandbox services for AI agents such as E2B are built on microVMs for this reason. For an agent running your own team's tests a locked down container is usually enough.

> **Golden Rule**
> 
> Never run generated or untrusted code on a machine that holds secrets. Give it a box with limits and throw the box away after.

---

## 5. Sandboxes for Coding Agents

A coding agent needs the same fences for its own work.

- **Tests run in the box:** The repository copy lives inside the sandbox.
- **New code is untrusted:** Treat generated code like a stranger's code.
- **Installs in the box:** Packages are installed only inside the sandbox.
- **Results come out:** Only output and the diff leave the box.
- **Allow listed network for installs:** If the agent must install packages give the box access only to the package index or an internal mirror. Turn the network off again before running the code.

---

## 6. Run Code in a Sandbox in Python

This example runs five snippets in a fenced child process. Each run gets its own temporary folder with caps on processor use and written bytes and a timeout. It sees a clean environment and uses isolated mode. The parent holds a password that no snippet can see.

### 6.1 The Full Code

The code needs Python 3.10 or newer on Linux or macOS. It uses only the standard library and takes about eight seconds. Real systems add containers on top.

```python
import os
import resource
import signal
import subprocess
import sys
import tempfile

SNIPPETS = {
    "normal answer": "print(sum(range(1, 101)))",
    "endless loop": "while True:\n    pass",
    "huge file": "open('big.txt', 'w').write('x' * 50_000_000)\nprint('written')",
    "reads a secret": "import os\nprint(os.environ.get('CONTEST_DB_PASSWORD', 'not visible'))",
    "slow sleep": "import time\ntime.sleep(30)",
}


def limits():
    resource.setrlimit(resource.RLIMIT_CPU, (2, 2))
    resource.setrlimit(resource.RLIMIT_FSIZE, (1_000_000, 1_000_000))


def run_sandboxed(code):
    with tempfile.TemporaryDirectory() as box:
        try:
            done = subprocess.run([sys.executable, "-I", "-c", code], cwd=box, capture_output=True, text=True,
                                  timeout=5, env={"PATH": "/usr/bin:/bin"}, preexec_fn=limits)
        except subprocess.TimeoutExpired:
            return "stopped by the 5 second wall clock limit"
        left = os.listdir(box)
    if done.returncode < 0:
        names = {signal.SIGXCPU: "CPU time limit", signal.SIGXFSZ: "file size limit", signal.SIGKILL: "kill"}
        signal_name = names.get(-done.returncode, "signal")
        return f"stopped by the {signal_name}"
    if done.returncode != 0:
        return f"failed: {done.stderr.strip().splitlines()[-1]}"
    return f"output {done.stdout.strip()!r}  files left inside the box {left}"


os.environ["CONTEST_DB_PASSWORD"] = "exam-db-pass"
for name, code in SNIPPETS.items():
    print(f"{name:<15} -> {run_sandboxed(code)}")
print("every box folder was deleted after its run")
```

### 6.2 What You Will See

Save the file as sandbox_run.py and run `python sandbox_run.py`.

```text
normal answer   -> output '5050'  files left inside the box []
endless loop    -> stopped by the CPU time limit
huge file       -> failed: OSError: [Errno 27] File too large
reads a secret  -> output 'not visible'  files left inside the box []
slow sleep      -> stopped by the 5 second wall clock limit
every box folder was deleted after its run
```

### 6.3 How the Code Works

1. **limits.** Sets a CPU limit of two seconds and a file size limit of one megabyte in the child.
2. **TemporaryDirectory.** Gives each run a fresh folder and deletes it afterwards.
3. **-I.** Runs Python in isolated mode.
4. **env.** Passes only a safe PATH so the password stays hidden.
5. **timeout.** Stops runs that take more than five seconds of real time.
6. **returncode.** A negative code means a signal stopped the run. The signal module names it so the code does not depend on signal numbers.

Look at each line. The normal snippet answered. The loop was stopped by the CPU limit and the huge file by the file size limit. The secret was not visible and the sleep was stopped by the timeout. None of them touched the parent.

### 6.4 Try These Changes Yourself

1. Raise the file size limit and see the huge file get written.
2. Pass the full environment and see the password appear.
3. Add a snippet that writes to the parent folder and think about which layer should stop it.

---

## 7. Common Mistakes

These mistakes let one bad run hurt every other run.

### 7.1 Mistakes Teams Make

- Running untrusted code on the main server.
- Using a timeout but no CPU or file limits.
- Passing the full environment.
- Reusing the same folder for every run.
- Leaving the network open for contest code.
- Installing packages outside the sandbox.

> **Golden Rule**
> 
> Give every run a fresh folder and delete it after. Leftover files from one run can confuse or attack the next.

---

## 8. Interview Questions

These questions check whether you can run code safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why limit CPU time? | To stop endless loops. |
| Why add a real time limit too? | To stop runs that wait without using CPU. |
| Why limit file size? | So a run cannot fill the disk. |
| How do you keep secrets away from code? | Pass a clean environment. |
| What does a container add? | Separate files and no network. |
| Why use throwaway folders? | So nothing from one run affects the next. |
| Why is a plain container not enough for code from strangers? | It shares the host kernel. Use gVisor or a microVM such as Firecracker. |
| How do you stop a fork bomb? | Limit the number of processes such as with --pids-limit. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Treat generated and outside code as untrusted.
- Cap processor use and disk writes and time.
- Pass a clean environment.
- Use throwaway folders and containers.
- Keep secrets off the machine that runs the code.

### 9.2 What Comes Next

Sandboxed and tested changes still need a final yes. The next lesson **Human Approval Before Merging** covers that gate.

