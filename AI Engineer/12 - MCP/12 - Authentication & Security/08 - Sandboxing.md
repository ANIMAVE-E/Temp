# Sandboxing in MCP

*AI Engineer › MCP › Authentication & Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/sandboxing

The previous lesson covered permission management controlling what access is allowed. This lesson covers sandboxing the practice of isolating what running code can actually do even if it is malicious or buggy.

![Untrusted code running inside an isolated sandbox while the rest of the system stays safe](../images/sandboxing/1785831225071-302175816.png)

*This is exactly what sandboxing does: it contains what a piece of code can touch so even unexpected or malicious behavior cannot reach the rest of the system.*

---

## 1. Introduction

### 1.1 What is it?

Sandboxing is the practice of running code inside an isolated environment that strictly limits what it can reach. A sandbox controls which files the code can see and whether it can use the network and how much CPU and memory and time it may use and which system calls it may make.

### 1.2 Why does it exist?

Permission checks decide whether a tool may run at all. They cannot control what the tool's code does once it runs. If that code has a bug or runs input crafted by an attacker it can read other files or call out to the internet. Sandboxing exists to limit that damage even when every check before it passed.

### 1.3 Why should you learn it?

MCP servers often run tools on untrusted input. Some run code that a language model wrote. Local MCP servers also run on your own laptop with your own files and keys. Sandboxing is the main defence in depth layer for both cases.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chemistry experiment is run inside a sealed fume hood not in the open lab so that even if something goes wrong the danger stays contained. Sandboxing gives running code this same kind of contained space.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A code execution tool runs Python that a model wrote from a user's request. A prompt injection in a document could make the model write code that reads ~/.ssh or sends environment variables to an outside server. A sandbox with no network and no access to the host's files and no inherited environment turns that attack into a harmless error.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Permission management covered in the previous lesson controls what an identity is allowed to request sandboxing adds a second layer that limits what running code can actually do even if a check is bypassed.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sandbox | An isolated environment with restricted access to files and network and system resources |
| Resource limit | A cap on CPU time or memory or file size or process count |
| Container | Process isolation using Linux namespaces and cgroups. Shares the host kernel |
| MicroVM | A very small virtual machine such as Firecracker with its own kernel. Stronger isolation than a container |
| Seccomp | A Linux feature that blocks chosen system calls for a process |
| Escape | A failure where sandboxed code breaks out and reaches the host |

### 3.2 Fundamental principles

Code running directly on the host has full access to system resources while code running inside a sandbox only reaches what the sandbox explicitly allows.

![Code running directly on the host compared with code running inside a sandbox](../images/sandboxing/1785831227201-688847062.png)

*This comparison is exactly why sandboxing matters: it removes the assumption that code will behave and instead limits what damage it can do even if it misbehaves.*

### 3.3 Important components

- The isolation boundary is what separates the code from the host. From weakest to strongest: a child process with limits then a container then a user space kernel such as gVisor then a microVM.
- Resource limits cap CPU and memory and disk writes and process count and wall clock time.
- The policy lists what is allowed: which folders are mounted and whether any network exists and which environment variables are passed in.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An MCP server receives a tool call that needs to run code or process an untrusted file.
> - It starts a fresh sandbox with no network and an empty environment and only a scratch folder.
> - The code runs under CPU and memory and time limits.
> - The server collects the output and destroys the sandbox. Nothing the code did survives.

### 4.2 Internal processing

A fresh sandbox per call matters. If sandboxes are reused one user's code can leave files or processes behind that the next user's code can read. Throwing the sandbox away after each call removes that risk.

![An MCP server receiving a tool call executing it inside a sandbox with only allowed resources reachable](../images/sandboxing/1785831228750-842206140.png)

*This flow is exactly the standard sandboxing pattern containing what a tool call can reach regardless of what the tool code itself attempts to do.*

### 4.3 Data flow

When sandboxed code attempts file or network access that attempt is allowed only if it falls within the sandbox policy and blocked otherwise.

![A sandboxed process attempting file or network access allowed within policy and blocked outside it](../images/sandboxing/1785831230431-635137292.png)

*This boundary is exactly what makes a sandbox useful: it turns a potentially dangerous action into a clearly allowed or clearly blocked one with no in-between.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client sends a tool call. The server hands the work to a sandbox runtime. Inside the sandbox only a limited CPU and memory budget and a scratch filesystem exist. The result comes back through the server.

![A client sending a tool call to a sandbox runtime with limited CPU memory and filesystem access](../images/sandboxing/1785831232062-718987918.png)

*This end-to-end view is exactly how sandboxing fits within the broader authentication and security architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers secure communication which protects data while it moves between client and server.
- Permission management from the previous lesson decides whether a tool may run. Sandboxing limits what it can do once it runs.
- Authentication and authorization covered earlier still apply. Sandboxing protects the system when one of those checks is bypassed or when allowed input turns out to be hostile.

### 5.3 Scalability considerations

Starting a container takes from a fraction of a second to a few seconds and a microVM can start in a few hundred milliseconds or less. At high call rates keep a pool of fresh ready sandboxes and give each one to only one call.

### 5.4 Where it fits in production

Production MCP servers sandbox every tool that runs model written code or user supplied files. Local MCP servers can themselves be run inside a container so a buggy or malicious server cannot touch the rest of the laptop.

---

## 6. Examples

### 6.1 Beginner example

The first steps are cheap. Run the snippet in a separate process with Python's isolated mode and an empty environment and a temporary working folder and a time limit. Notice that the parent's API key is not visible to the child.

```python
import os
import subprocess
import sys
import tempfile

os.environ["OPENAI_API_KEY"] = "sk-parent-process-secret"

def run_snippet(code, timeout_seconds=2):
    with tempfile.TemporaryDirectory() as workdir:
        try:
            done = subprocess.run(
                [sys.executable, "-I", "-c", code],
                cwd=workdir,
                env={},
                capture_output=True,
                text=True,
                timeout=timeout_seconds,
            )
        except subprocess.TimeoutExpired:
            return "killed: time limit"
        return done.stdout.strip() or done.stderr.strip().splitlines()[-1]

print(run_snippet("print(sum(range(1000)))"))
print(run_snippet("import os; print(os.environ.get('OPENAI_API_KEY', 'no key visible'))"))
print(run_snippet("while True: pass"))
print(run_snippet("1/0"))
```

```text
499500
no key visible
killed: time limit
ZeroDivisionError: division by zero
```

### 6.2 Intermediate example

Adding operating system resource limits with the resource module. The CPU limit stops a busy loop and the file size limit stops a snippet from filling the disk. This works on Linux and macOS.

```python
import resource
import signal
import subprocess
import sys
import tempfile

def apply_limits():
    resource.setrlimit(resource.RLIMIT_CPU, (1, 1))
    resource.setrlimit(resource.RLIMIT_FSIZE, (1_000_000, 1_000_000))

def run_limited(code):
    with tempfile.TemporaryDirectory() as workdir:
        done = subprocess.run(
            [sys.executable, "-I", "-c", code],
            cwd=workdir,
            env={},
            capture_output=True,
            text=True,
            timeout=10,
            preexec_fn=apply_limits,
        )
        if done.returncode < 0:
            return "killed by " + signal.Signals(-done.returncode).name
        if done.returncode > 0:
            return "failed: " + done.stderr.strip().splitlines()[-1]
        return "finished normally"

cpu_hog = "while True: pass"
disk_hog = "open('big.bin', 'wb').write(b'0' * 5_000_000)"
small_job = "open('ok.txt', 'w').write('fine')"

print("cpu hog:", run_limited(cpu_hog))
print("disk hog:", run_limited(disk_hog))
print("small job:", run_limited(small_job))
```

```text
cpu hog: killed by SIGXCPU
disk hog: failed: OSError: [Errno 27] File too large
small job: finished normally
```

These limits are not a full sandbox. The child can still read any file your user can read and can still open network connections. Containers or microVMs are needed to close those gaps.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production MCP server that runs model written Python starts a fresh container per call with no network and a read only root filesystem. All Linux capabilities are dropped and memory and CPU and process counts are capped. After a strict timeout the container is deleted. Teams that run fully untrusted code from the public often use microVMs such as Firecracker instead of plain containers.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is an MCP tool that runs Python snippets under limits. The limits are set inside the child process by a small bootstrap. This avoids preexec_fn which is unsafe when the server runs tools in worker threads as the MCP SDK does for normal functions.

```python
import asyncio
import subprocess
import sys
import tempfile

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from mcp.types import ToolAnnotations

BOOTSTRAP = """
import resource, sys
resource.setrlimit(resource.RLIMIT_CPU, (2, 2))
resource.setrlimit(resource.RLIMIT_FSIZE, (1_000_000, 1_000_000))
resource.setrlimit(resource.RLIMIT_NOFILE, (32, 32))
code = sys.argv[1]
del sys.argv[1]
exec(compile(code, "<snippet>", "exec"), {"__name__": "__main__"})
"""

MAX_CODE_CHARS = 5_000
MAX_OUTPUT_CHARS = 2_000

mcp = MCPServer("python-runner", log_level="WARNING")


@mcp.tool(annotations=ToolAnnotations(openWorldHint=False))
def run_python(code: str) -> str:
    """Run a short Python snippet in a restricted child process."""
    if len(code) > MAX_CODE_CHARS:
        raise ToolError("Snippet too long")
    with tempfile.TemporaryDirectory() as workdir:
        try:
            done = subprocess.run(
                [sys.executable, "-I", "-c", BOOTSTRAP, code],
                cwd=workdir,
                env={},
                capture_output=True,
                text=True,
                timeout=5,
            )
        except subprocess.TimeoutExpired:
            raise ToolError("Stopped: wall clock limit of 5 seconds")
    if done.returncode != 0:
        last_line = (done.stderr.strip().splitlines() or ["killed by a resource limit"])[-1]
        raise ToolError(f"Snippet failed: {last_line}")
    return done.stdout[:MAX_OUTPUT_CHARS]


async def main():
    snippets = {
        "normal": "print(sum(i * i for i in range(10)))",
        "cpu loop": "while True: pass",
        "sleeping": "import time; time.sleep(60)",
        "huge file": "open('x.bin', 'wb').write(b'0' * 5_000_000)",
        "raise limit": "import resource; resource.setrlimit(resource.RLIMIT_CPU, (100, 100))",
    }
    async with Client(mcp) as client:
        for label, code in snippets.items():
            result = await client.call_tool("run_python", {"code": code})
            print(f"{label:12}", result.content[0].text.strip())


if __name__ == "__main__":
    asyncio.run(main())
```

### 7.2 Code explanation

- BOOTSTRAP sets the soft and hard limits to the same value. An unprivileged process cannot raise a hard limit again so the snippet cannot undo them.
- -I runs Python in isolated mode which ignores PYTHON environment variables and the user site folder. env={} means no secrets are inherited.
- The subprocess timeout catches code that sleeps or waits since the CPU limit only counts busy time.
- Size caps on the code and the output stop a call from flooding the model's context.
- Running the file prints the following.

```text
normal       285
cpu loop     Error executing tool run_python: Snippet failed: killed by a resource limit
sleeping     Error executing tool run_python: Stopped: wall clock limit of 5 seconds
huge file    Error executing tool run_python: Snippet failed: OSError: [Errno 27] File too large
raise limit  Error executing tool run_python: Snippet failed: ValueError: not allowed to raise maximum limit
```

The same snippet can be moved into a locked down container for real isolation. These are standard docker run flags.

```bash
docker run --rm \
  --network none \
  --read-only --tmpfs /tmp:size=16m \
  --memory 256m --cpus 0.5 --pids-limit 64 \
  --cap-drop ALL --security-opt no-new-privileges \
  --user 65534:65534 \
  python:3.12-slim \
  timeout 5 python -I -c 'print(sum(i * i for i in range(10)))'
```

### 7.3 Best coding practices

- Set CPU and memory and time and output limits for every sandboxed run.
- Pass no environment variables and mount no host folders unless a tool truly needs them.
- Turn the network off by default and allow only named hosts when a tool must call out.
- Use an established container or microVM runtime in production rather than only process limits.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Docker and Podman for containers with limits and dropped capabilities.
- gVisor which gives containers a user space kernel so fewer host system calls are exposed.
- Firecracker and Kata Containers for microVM isolation.
- bubblewrap and nsjail on Linux and Seatbelt (sandbox-exec) on macOS for lightweight process sandboxes.

### 8.2 Frameworks

Hosted code execution services such as E2B and Modal sandboxes give each run its own isolated environment so you do not have to operate the isolation layer yourself. Serverless platforms such as AWS Lambda also isolate each function in its own Firecracker microVM.

### 8.3 Tools

Test the sandbox itself. Run snippets that try to read /etc/passwd or open a socket or fork many processes or write a huge file. Every one of them should fail. Keep these as automated tests so a config change cannot quietly weaken the sandbox.

### 8.4 When to use each

Use process limits for trusted internal scripts. Use a locked down container for model written code from your own users. Use gVisor or a microVM for code from the open internet or from many tenants.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A bug or exploit in tool code stays inside the sandbox.
- Resource limits stop one runaway call from slowing the whole server.
- No inherited environment means secrets on the host are not exposed to tool code.

### 9.2 Drawbacks

- Containers and microVMs add startup time and memory use per call.
- A strict sandbox can break tools that genuinely need a file or a network host until the policy allows it.

### 9.3 Trade-offs

Sandboxing trades some performance and flexibility for a strong defense-in-depth safety boundary.

### 9.4 Common mistakes

- Thinking permission checks are enough and running model written code directly on the host.
- Passing the whole host environment into the sandbox and with it every API key.
- Relying on a timeout in the same Python process. That stops slow code but isolates nothing.

---

## 10. Best Practices

### 10.1 Industry standards

Run untrusted or model written code in an isolated environment with no network and least privilege and resource limits. The MCP specification's security guidance also asks clients to get user consent before running tools and treats tools as arbitrary code execution.

### 10.2 Optimization techniques

Keep a pool of pre started sandboxes so calls do not wait for a cold start. Never return a used sandbox to the pool.

### 10.3 Performance recommendations

Set limits from real measurements. Run normal tool calls and note their peak memory and time. Then set limits a little above that so legitimate calls pass and runaway ones stop quickly.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- AWS Lambda and AWS Fargate run customer code in Firecracker microVMs which AWS open sourced in 2018.
- Google built gVisor to sandbox containers and uses it in services such as Cloud Run.
- Coding agents such as Claude Code and OpenAI Codex CLI sandbox the commands they run with OS features such as Seatbelt on macOS and Linux kernel features on Linux.
- Docker offers an MCP Catalog and Toolkit that runs MCP servers as containers so each server is isolated from the host.

### 11.2 Production architecture

A typical production system routes every code running tool to a sandbox service. Each call gets a fresh container or microVM with no network and a scratch filesystem and strict limits. The sandbox is destroyed when the call ends.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an MCP tool that runs Python snippets under limits and prove that the limits hold.

### 12.2 Step-by-step implementation

1. Write a run_python tool that starts a child process with -I and an empty environment and a temporary folder.
2. Set CPU and file size and open file limits inside the child and a wall clock timeout outside it.
3. Call it with a normal snippet and a busy loop and a sleeping snippet and a huge file write and a snippet that tries to raise its own limits.
4. Run the same snippets inside the docker run command shown above and compare what each layer blocks.

### 12.3 Production-ready approach

A production ready approach uses a container or microVM per call with network off and read only files and dropped capabilities and limits. It keeps automated escape tests and alerts on every limit hit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a sandbox that is more open than intended. Typical causes are a mounted home folder or a default network that was never turned off or the host environment passed through with all its keys.

### 13.2 Debugging techniques

When you suspect a sandbox is too open run a probe snippet inside it that lists environment variables and mounted folders and tries a network call. Compare what it can actually reach with what the policy says.

### 13.3 Monitoring

Track limit hits per tool such as timeouts and CPU kills and memory kills. A sudden rise can mean a buggy tool or someone testing the sandbox.

### 13.4 Logging

Log every blocked attempt with the tool name and the limit or rule that stopped it. Do not log full snippet output if it may contain user data.

### 13.5 Security

Treat sandboxing as one layer next to authentication and permissions and auditing. It does not replace them.

### 13.6 Cost optimization

Pre started pools and short lived sandboxes keep compute costs predictable. Tight memory and time limits also stop one bad call from running up a large bill.

---

## 14. Summary

### 14.1 Key takeaways

- Sandboxing limits what running code can reach even after it is allowed to run.
- A child process with limits is a start but containers and microVMs give real isolation.
- Use a fresh sandbox per call with no network and no inherited secrets.

### 14.2 Important points to remember

- Sandbox every tool that runs model written code or untrusted files.
- Test the sandbox with escape attempts as part of CI.
- The next lesson covers secure communication protecting data as it travels.

### 14.3 Quick revision

Sandboxing runs untrusted tool code inside an isolated environment with limits on CPU and memory and time and files and network. Process limits help but containers and microVMs give real isolation. Each call should get a fresh sandbox that is destroyed afterwards.

