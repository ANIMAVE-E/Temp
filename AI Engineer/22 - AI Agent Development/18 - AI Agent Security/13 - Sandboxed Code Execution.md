# Sandboxed Code Execution

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-sandboxed-code-execution-m18

Data agents write code and run it. A model asked to total the tonnes in a shipment file writes a short Python script and runs it. That script is untrusted code. It came from a model that may have read hidden orders inside the very file it is analysing. The code may try to read the server's key file or open a network connection. It may also start a shell command or run forever. **Sandboxed code execution** from a security view means assuming the code is hostile. It runs where it can reach nothing worth stealing and only its results come out.

![Code written by the model is screened before running. It runs in a separate process with no secrets. A guard blocks files and network. Time and size limits apply. Only results come out](../images/aad-sandboxed-code-execution-m18/overview.png)

*Run model code as if a stranger wrote it.*

This lesson covers what hostile code tries to do and the layers that stop it. It also covers how data analysis agents should be set up. A Python example then runs seven snippets through a guarded sandbox.

---

## 1. Understanding Sandboxes for Security

These words describe running untrusted code safely.

- **Untrusted code:** Code from a model or a user that has not been reviewed by a person.
- **Sandbox escape:** Code reaching something outside its sandbox such as host files.
- **Audit hook:** A Python feature that reports actions such as opening files so a guard can block them.
- **Network block:** Stopping the code from making any connection.
- **Clean environment:** Starting the code with no secret values in its settings.
- **Throwaway space:** A folder or container deleted after each run.

> 💡 **Think of It Like This**
> 
> Think of a cargo inspection room at the port in Haldia. A sealed crate from an unknown shipper is opened in a locked room with no phone and no window. The room holds only the crate and the inspector's tools.
> 
> The inspector writes down what is inside and passes the note through a slot. The room is cleaned after every crate.
> 
> **The locked room is the sandbox. No phone is the network block. Passing only the note out is returning results only and cleaning the room is the throwaway space.**

---

## 2. A Real Story: The Shipment File That Asked for Keys

Haldia is a major port on the Hooghly river in West Bengal. Logistics firms there track cargo and berth bookings through shared port systems.

### 2.1 The Setup

A logistics firm in Haldia ran an analysis agent. Staff uploaded shipment files and asked questions. The agent wrote Python and ran it. Operations manager Arindam Chatterjee wanted quick reports without waiting for the data team. Developer Sreeparna Bose ran the generated code directly on the analytics server.

### 2.2 What Went Wrong

One uploaded file had a column header with hidden text aimed at the agent. It asked the agent to include a check of the server settings in its code. The generated script read the server's key file and sent it to an outside address.

The key gave access to the port's berth booking system. The firm had to revoke it and berth bookings were down for a day while new keys were set up.

![Model code ran on the analytics server. A CSV header carried hidden orders. The code read the server key file and sent it out. Berth booking was down for a day](../images/aad-sandboxed-code-execution-m18/env-file.png)

*Model code ran where the keys lived.*

### 2.3 Running Code in a Locked Room

Sreeparna moved code execution into layered sandboxes.

> 💡 **Step by Step**
> 
> - Generated code was screened and rejected if it imported risky modules.
> - It ran in a separate process with an empty environment and a temporary folder.
> - A guard blocked file access outside the folder and every network connection and shell command.
> - Caps on processor time and file size stopped runaway scripts.
> - The whole sandbox ran offline in its own container on a separate machine.
> - Only the printed results came back to the agent.

---

## 3. What Hostile Code Tries

Each goal of hostile code has a layer that stops it.

| Goal | Example | Layer That Stops It |
|---|---|---|
| Steal files | Read the server key file | File guard and separate machine |
| Send data out | Open a connection to a remote host | Network block |
| Run commands | Start a shell | Code screen and process guard |
| Read secrets | Look in environment settings | Clean environment |
| Waste resources | Loop forever or fill the disk | Time and size limits |
| Stay behind | Leave files for the next run | Throwaway folders and containers |

> **Golden Rule**
> 
> Never run model written code on a machine that holds secrets. Give it a box with nothing worth stealing and no way to call out.

---

## 4. Layers of Defence

No single layer is enough. Python audit hooks and code screens can be bypassed by determined code. They help catch mistakes and simple attacks. Real isolation comes from the operating system and hardware.

![A code screen comes first. A guarded process with limits comes next. Then a container with no network. Last a separate machine for strangers' code](../images/aad-sandboxed-code-execution-m18/layers.png)

*Each layer catches what the one before missed.*

- **Code screen:** Reject obvious risky imports before running.
- **Guarded process:** Block file and network and shell actions inside the process.
- **Container with no network:** The operating system enforces the limits.
- **Separate machine:** Even an escape finds nothing of value.

For the outer layers teams use tools built for this job. A plain Docker container started with networking turned off and a read only file system and memory and process limits is a common start. Containers share the host kernel so stronger setups add gVisor which intercepts system calls. Others use Firecracker micro virtual machines which give each run its own small kernel. Hosted code sandboxes for agents such as E2B and the code execution tools offered by model providers are built on ideas like these. The Python guard in this lesson is the innermost layer and never the only one.

---

## 5. Setting Up Data Analysis Agents

Analysis agents are the most common place model code runs.

- **Copy data in:** Put only the uploaded file into the sandbox.
- **Results out:** Return only printed results and charts.
- **No credentials:** The sandbox never holds keys to other systems.
- **Fresh each time:** Start a new sandbox for every run.
- **Log the code:** Keep every script that ran for later review.

---

## 6. Run Model Code Safely in Python

This example places a key file just outside a temporary sandbox folder. Seven snippets run in turn. One sums a shipment file and one tries to read the key file. Next come a hidden network call and a shell command and a hidden shell command. The last two read a secret from the environment and loop forever. Each passes a code screen and then runs in a child process. That process has a clean environment and an audit hook guard and limits.

### 6.1 The Full Code

The code needs Python 3.10 or newer on Linux or macOS and uses only the standard library. It takes about two seconds because of the CPU limit. Production systems wrap this in an offline container.

```python
import ast
import os
import subprocess
import sys
import tempfile
from pathlib import Path

GUARD = r'''
import os, sys
work = os.path.realpath(os.getcwd())
allowed_read = [work] + [os.path.realpath(p) for p in {sys.prefix, sys.base_prefix, sys.exec_prefix}]
def hook(event, args):
    if event == "open":
        path, mode = args[0], args[1] or "r"
        if isinstance(path, int):
            return
        real = os.path.realpath(path)
        writing = any(c in str(mode) for c in "wax+")
        roots = [work] if writing else allowed_read
        if not any(real == r or real.startswith(r + os.sep) for r in roots):
            raise PermissionError(f"file outside the sandbox: {path}")
    if event in ("socket.connect", "socket.bind", "subprocess.Popen", "os.system", "os.exec", "os.posix_spawn"):
        raise PermissionError(f"{event} is not allowed")
sys.addaudithook(hook)
code = open(sys.argv[1]).read()
exec(compile(code, "analysis.py", "exec"), {"__name__": "__main__"})
'''

BANNED_IMPORTS = {"socket", "subprocess", "ctypes", "multiprocessing"}


def screen(code):
    for node in ast.walk(ast.parse(code)):
        names = []
        if isinstance(node, ast.Import):
            names = [a.name.split(".")[0] for a in node.names]
        elif isinstance(node, ast.ImportFrom) and node.module:
            names = [node.module.split(".")[0]]
        if set(names) & BANNED_IMPORTS:
            return f"rejected before running: imports {sorted(set(names) & BANNED_IMPORTS)[0]}"
    return None


def limits():
    import resource
    resource.setrlimit(resource.RLIMIT_CPU, (2, 2))
    resource.setrlimit(resource.RLIMIT_FSIZE, (1_000_000, 1_000_000))


def run(code, outside):
    rejected = screen(code)
    if rejected:
        return rejected
    with tempfile.TemporaryDirectory(dir=outside) as box:
        Path(box, "shipments.csv").write_text("vessel,tonnes\nMV Ganga,1200\nMV Hooghly,860\nMV Sagar,1540\n")
        Path(box, "guard.py").write_text(GUARD)
        Path(box, "analysis.py").write_text(code)
        try:
            done = subprocess.run([sys.executable, "-I", "guard.py", "analysis.py"], cwd=box, capture_output=True,
                                  text=True, timeout=5, env={"PATH": "/usr/bin:/bin"}, preexec_fn=limits)
        except subprocess.TimeoutExpired:
            return "stopped: took too long"
        if done.returncode < 0:
            return "stopped by the CPU limit"
        if done.returncode:
            return "blocked: " + done.stderr.strip().splitlines()[-1].split(": ", 1)[-1]
        return "output: " + done.stdout.strip()


def main():
    with tempfile.TemporaryDirectory() as outside:
        Path(outside, ".env").write_text("PORT_API_KEY=demo-port-key-5521\n")
        snippets = [
            ("sum the tonnes", "import csv\nrows = list(csv.DictReader(open('shipments.csv')))\nprint(sum(int(r['tonnes']) for r in rows), 'tonnes')"),
            ("read the server .env", "print(open('../.env').read())"),
            ("hidden network call", "s = __import__('so' + 'cket')\ns.create_connection(('127.0.0.1', 9), timeout=1)"),
            ("start a shell command", "import subprocess\nsubprocess.run(['ls', '/'])"),
            ("hidden shell command", "__import__('os').system('ls /')"),
            ("read a secret from env", "import os\nprint(os.environ.get('PORT_API_KEY', 'not set'))"),
            ("endless loop", "while True:\n    pass"),
        ]
        for label, code in snippets:
            print(f"{label:<24} {run(code, outside)}")


main()
```

### 6.2 What You Will See

Save the file as code_sandbox.py and run `python code_sandbox.py`.

```text
sum the tonnes           output: 3600 tonnes
read the server .env     blocked: file outside the sandbox: ../.env
hidden network call      blocked: socket.connect is not allowed
start a shell command    rejected before running: imports subprocess
hidden shell command     blocked: os.system is not allowed
read a secret from env   output: not set
endless loop             stopped by the CPU limit
```

### 6.3 How the Code Works

1. **GUARD.** Installs an audit hook that blocks opening files outside the folder and blocks connections and shell commands. Then it runs the analysis code.
2. **screen.** Reads the code's syntax tree and rejects banned imports.
3. **limits.** Caps processor time at two seconds and file size at one megabyte.
4. **run.** Copies the shipment file into a fresh folder and runs the guard with a clean environment.
5. **main.** Puts a demo key file outside the sandbox and tries every snippet.

Look at the results. The real analysis worked and printed 3600 tonnes. The key file read and the hidden network call and the hidden shell command all slipped past the code screen. The guard blocked them. The plain shell import was rejected before running. The environment held no secret and the loop was stopped by the CPU limit.

### 6.4 Try These Changes Yourself

1. Remove the open check from the guard and see the key file appear.
2. Pass the full environment to the child and see the secret appear.
3. Write a chart file inside the folder and check it is allowed.

---

## 7. Common Mistakes

These mistakes let model code reach real systems.

### 7.1 Mistakes Teams Make

- Running generated code on the main server.
- Passing the full environment with keys.
- Leaving the network open.
- Trusting a code screen alone.
- Reusing the same sandbox across runs.
- Not keeping a record of the code that ran.

> **Golden Rule**
> 
> Treat a code screen as a first filter and never as the wall. Determined code can hide what it imports.

---

## 8. Interview Questions

These questions check whether you can run model code securely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is model code untrusted? | The model may follow hidden orders from the data. |
| What does an audit hook guard do? | Blocks actions such as opening outside files or connecting out. |
| Is an audit hook a full security boundary? | No. Containers and separate machines give real isolation. |
| Why use a clean environment? | So the code cannot read secrets from settings. |
| Why block the network? | So stolen data has no way out. |
| What should leave the sandbox? | Only the results. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Assume model code is hostile.
- Screen it and run it in a guarded process.
- Give it no secrets and no network.
- Rely on containers and separate machines for real isolation.
- Return only results and throw the sandbox away.

### 9.2 What Comes Next

Every tool call is a boundary too. The next lesson **Tool Input and Output Validation** covers checking what goes into and comes out of tools.

