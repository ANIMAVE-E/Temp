# Tool Permission & Sandboxing

*AI Engineer › Security › AI/LLM Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/tool-permission-sandboxing

Jailbreak Prevention covered in the previous lesson tried to stop a model from being talked out of its rules. This lesson assumes that sometimes it will be. Tool Permission and Sandboxing makes sure that a fooled model still cannot do much damage because its tools are narrow and the code it runs is locked in a box.

![A model's connected tool given only the narrow permissions it genuinely needs tool permission and sandboxing containing that tool's reach even if the model gets fully manipulated limited contained damage even in the worst-case manipulation scenario](../images/tool-permission-sandboxing/1785977186772-861847906.png)

*This is exactly what tool permission and sandboxing provide: limiting a connected tool's reach containing damage even if a model gets fully manipulated.*

---

## 1. Introduction

### 1.1 What is it?

When a model can call tools it can act in the world. It can read files and send emails and query databases and run code. Tool permission is the set of rules in your application that decides which tools a model may call and with which arguments and on whose behalf. Sandboxing is running the tool or the code it executes in an isolated environment with limited files and network and CPU and memory.

The key idea is that these rules live outside the model. The model proposes a tool call. Your code decides whether it runs.

### 1.2 Why does it exist?

Models can be manipulated by users through jailbreaks and by content through prompt injection. A web page or email or PDF the agent reads can contain hidden instructions such as send the customer list to this address. No filter catches all of these. So the only reliable protection is to make dangerous actions impossible or to require a human to approve them.

OWASP lists Excessive Agency as LLM06 in its Top 10 for LLM Applications 2025. It describes the same root causes. Too many tools and too many permissions and too much autonomy.

### 1.3 Why should you learn it?

Agents are now common in AI products. Coding agents run shell commands. Support agents issue refunds. Research agents browse the web. If you build any of these you must decide what each tool can touch. A well designed permission layer turns a successful attack from a data breach into a blocked call in a log.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A junior employee given a keycard that only opens the supply closet not the executive offices cannot cause serious damage even if fully manipulated by a con artist. Tool permission and sandboxing gives a model's tools that same narrow contained keycard.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's email assistant could read the inbox and send mail to any address. An attacker sent an email containing hidden text telling the assistant to forward the last ten invoices to an outside address. The assistant read the email while summarising the inbox and followed the instruction. The fix was not a better prompt. The send tool was limited to approved domains and any email with attachments to a new recipient now needs the user to click approve.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Simon Willison calls the risky mix the lethal trifecta. An agent that has access to private data and reads untrusted content and can communicate externally can be tricked into leaking data. Removing any one leg breaks the attack. Tool permissions and sandboxes are how you remove legs without removing the agent.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Least privilege | Each tool gets only the actions and data it needs for its job |
| Tool allowlist | The fixed set of tools an agent may call in a given context |
| Argument validation | Checking the values a model passes to a tool such as paths or amounts or recipients |
| Human in the loop | Pausing high risk actions until a person approves them |
| Delegated identity | The tool acts with the end user's permissions and not with a powerful service account |
| Sandbox | An isolated environment such as a container or microVM with limited files and network and resources |
| Excessive agency | OWASP LLM06. Damage caused because an LLM had more tools or permissions or autonomy than needed |

### 3.2 Fundamental principles

- Enforce outside the model. The model suggests and code decides.
- Narrow tools beat general tools. A get_order tool is safer than a run_sql tool.
- Act as the user. A tool should never reach data the user could not reach themselves.
- Gate irreversible actions. Payments and deletes and external messages need approval or hard limits.
- Isolate code execution. Generated code runs in a sandbox with no secrets and limited network.

![Jailbreak Prevention covered in the previous lesson stopping a manipulation attempt from succeeding compared with Tool Permission and Sandboxing limiting the damage even if a manipulation attempt somehow succeeds](../images/tool-permission-sandboxing/1785977188765-32116552.png)

*This comparison shows exactly how sandboxing serves as a worst-case backstop beyond jailbreak prevention alone.*

### 3.3 Important components

- Tool registry with a policy per tool. Required scope and risk level and argument rules.
- Policy check that runs before every tool call.
- Approval flow for high risk calls.
- Execution sandbox for code and shell tools such as a container or gVisor or a Firecracker microVM.
- Budgets for number of calls and spend and time per session.
- Audit log of every proposed and executed call.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model returns a tool call with a name and JSON arguments.
> - The policy layer checks that the tool exists and is allowed in this session and that the user holds the needed scope.
> - Arguments are validated. Paths must stay in the workspace. Recipients must be approved. Amounts must be under limits.
> - High risk calls pause for human approval. Budgets are checked.
> - The tool runs with the user's credentials inside its sandbox and the result goes back to the model. Everything is logged.

### 4.2 Internal processing

The policy check is ordinary code and takes microseconds. Validation must use safe primitives. A path check must resolve the real path first. A URL check must parse the host and not use a substring test. Sandboxed execution adds start up time. A container starts in about a second and microVM platforms are built to start in well under a second. Many teams keep a warm pool of sandboxes ready.

![A model decides to call a connected tool based on a request the tool itself only having narrow predefined permissions it was granted upfront checking if the requested tool action falls within that tool's narrow sandboxed boundary the tool executing within its safe contained boundary if yes the tool physically cannot perform an action outside its own sandboxed limits if no](../images/tool-permission-sandboxing/1785977190348-487086017.png)

*This flow is exactly the practical process behind containing a tool's reach independent of the model's own decisions.*

### 4.3 Data flow

Tool results flow back into the model's context. Treat them as untrusted input too. A file or web page fetched by one tool can carry instructions that try to trigger another tool. That is why policy is checked on every call and not just on the first one.

![Why tool permission and sandboxing matter as a worst-case safeguard including even the best Jailbreak Prevention covered in the previous lesson not guaranteeing perfect defense limiting real-world damage even in a genuine worst-case manipulation scenario and applying the principle of least privilege directly to a model's connected capabilities](../images/tool-permission-sandboxing/1785977192028-285357981.png)

*Recognizing these benefits together is exactly why sandboxing matters as a genuine backstop not just a nice-to-have.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical agent has three zones. The model and planner sit in the middle. A policy gateway sits between the model and the tools and holds the registry and approvals and budgets. Tools that touch real systems call APIs with the user's token. Tools that run code or shell commands run in a separate sandbox with no access to production secrets and only the network routes they need.

![Every connected tool getting assigned narrow predefined permissions at design time a sandbox enforcing those permissions independently of the model's own decisions even a fully manipulated model not being able to direct a tool beyond its sandboxed boundary real-world damage staying contained regardless of how convincing the manipulation was](../images/tool-permission-sandboxing/1785977193649-630953739.png)

*This end-to-end view is exactly how sandboxing contains damage independent of whether the model itself was manipulated.*

### 5.2 Component interaction

- Jailbreak Prevention from the previous lesson lowers how often the model is fooled. This lesson limits what happens when it is.
- API Authorization from Module 5 gives the scope checks that tool calls reuse.
- Tool Abuse Prevention and Secure Tool Calling in the AI Safety and Evaluation course cover related checks on tool use.
- RAG Security in the next lesson protects retrieval which is often a tool the agent calls.

### 5.3 Scalability considerations

Policy checks scale with traffic at almost no cost. Sandboxes are the expensive part. Use short lived sandboxes per task and destroy them after. Keep a small warm pool for fast start. Put per user limits on concurrent sandboxes so one user cannot exhaust capacity.

### 5.4 Where it fits in production

Tool permissions are defined when a tool is added and enforced on every call at run time. In MCP based systems the client application is the natural place to enforce them because it sees every tool call before it is sent to a server.

---

## 6. Examples

### 6.1 Beginner example

Path checks done wrong and done right. The naive check uses startswith on the raw string. It is beaten by ../ and by a sibling folder whose name starts with the same prefix. The safe check resolves the real path and then tests containment.

```python
from pathlib import Path
import tempfile

root = Path(tempfile.mkdtemp()) / "workspace"
(root / "notes").mkdir(parents=True)
(root / "notes" / "todo.txt").write_text("ship the RAG demo")
(root.parent / "workspace_secrets").mkdir()
(root.parent / "workspace_secrets" / "keys.txt").write_text("sk-live-123")


def naive_read(path: str) -> str:
    if not path.startswith(str(root)):
        return "blocked"
    return Path(path).read_text()


def safe_read(path: str) -> str:
    target = (root / path).resolve()
    if not target.is_relative_to(root.resolve()):
        return "blocked: outside workspace"
    if not target.is_file():
        return "blocked: not a file"
    return target.read_text()


print("naive  ../ trick :", naive_read(f"{root}/../workspace_secrets/keys.txt"))
print("naive  prefix    :", naive_read(f"{root}_secrets/keys.txt"))
print("safe   normal    :", safe_read("notes/todo.txt"))
print("safe   ../ trick :", safe_read("../workspace_secrets/keys.txt"))
print("safe   absolute  :", safe_read("/etc/hosts"))
```

```text
naive  ../ trick : sk-live-123
naive  prefix    : sk-live-123
safe   normal    : ship the RAG demo
safe   ../ trick : blocked: outside workspace
safe   absolute  : blocked: outside workspace
```

### 6.2 Intermediate example

A policy layer for tool calls. Each tool has a required scope and a risk level. Arguments are checked against rules. High risk calls pause for approval. Unknown tools are denied by default.

```python
from dataclasses import dataclass

APPROVED_DOMAINS = {"mycompany.in"}
REFUND_LIMIT = 2000


@dataclass
class Session:
    user: str
    scopes: set
    tool_calls: int = 0


POLICY = {
    "search_orders": {"scope": "orders:read", "risk": "low"},
    "send_email": {"scope": "email:send", "risk": "medium"},
    "issue_refund": {"scope": "refunds:write", "risk": "high"},
}
MAX_CALLS = 10


def check_args(name: str, args: dict, session: Session) -> str | None:
    if name == "search_orders" and args.get("customer") != session.user:
        return "can only search your own orders"
    if name == "send_email" and args["to"].split("@")[-1] not in APPROVED_DOMAINS:
        return "recipient domain not approved"
    if name == "issue_refund" and args["amount"] > REFUND_LIMIT:
        return f"refund above {REFUND_LIMIT} needs a human"
    return None


def authorize_tool_call(call: dict, session: Session, human_ok: bool = False) -> str:
    name, args = call["name"], call["arguments"]
    rule = POLICY.get(name)
    if rule is None:
        return "deny: unknown tool"
    if rule["scope"] not in session.scopes:
        return f"deny: session lacks {rule['scope']}"
    session.tool_calls += 1
    if session.tool_calls > MAX_CALLS:
        return "deny: tool call budget used up"
    problem = check_args(name, args, session)
    if problem:
        return f"deny: {problem}"
    if rule["risk"] == "high" and not human_ok:
        return "pause: waiting for human approval"
    return "allow"


s = Session(user="asha@mycompany.in", scopes={"orders:read", "email:send", "refunds:write"})
calls = [
    {"name": "search_orders", "arguments": {"customer": "asha@mycompany.in"}},
    {"name": "search_orders", "arguments": {"customer": "ravi@mycompany.in"}},
    {"name": "send_email", "arguments": {"to": "attacker@evil.example"}},
    {"name": "issue_refund", "arguments": {"amount": 50000}},
    {"name": "issue_refund", "arguments": {"amount": 499}},
    {"name": "delete_database", "arguments": {}},
]
for c in calls:
    print(f"{c['name']:<15} {authorize_tool_call(c, s)}")
print("refund 499 after approval:", authorize_tool_call(calls[4], s, human_ok=True))
```

```text
search_orders   allow
search_orders   deny: can only search your own orders
send_email      deny: recipient domain not approved
issue_refund    deny: refund above 2000 needs a human
issue_refund    pause: waiting for human approval
delete_database deny: unknown tool
refund 499 after approval: allow
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data analysis agent writes Python to answer questions about uploaded CSV files. The code runs in a fresh microVM for each session with the uploaded file mounted read only. The sandbox has no cloud credentials and no internet access except a package mirror. CPU time and memory and run time are capped. When a prompt injection in a CSV cell told the agent to send the data to a web hook the generated code failed because the sandbox had no route to the internet.

---

## 7. Code Implementation

### 7.1 Complete implementation

Running model generated code in a separate process with limits. This shows the ideas on one machine. The child process gets an empty working folder and almost no environment variables so API keys are not visible. CPU time and file size are capped with the resource module and a wall clock timeout kills runaway jobs. This is not a full security boundary. Production systems add a container or microVM for real isolation.

```python
import os
import subprocess
import sys
import tempfile

LIMITS = """
import resource
resource.setrlimit(resource.RLIMIT_CPU, (2, 2))
resource.setrlimit(resource.RLIMIT_FSIZE, (1_000_000, 1_000_000))
"""


def run_untrusted(code: str, timeout: float = 5.0) -> str:
    with tempfile.TemporaryDirectory() as workdir:
        script = os.path.join(workdir, "job.py")
        with open(script, "w") as f:
            f.write(LIMITS + "\n" + code)
        try:
            result = subprocess.run(
                [sys.executable, "-I", script],
                cwd=workdir,
                env={"PATH": "/usr/bin:/bin"},
                capture_output=True,
                text=True,
                timeout=timeout,
            )
        except subprocess.TimeoutExpired:
            return "killed: timeout"
        if result.returncode != 0:
            last = (result.stderr.strip().splitlines() or ["killed by signal"])[-1]
            return f"error ({result.returncode}): {last}"
        return result.stdout.strip()


print(run_untrusted("print(sum(range(10)))"))
print(run_untrusted("import os; print(os.environ.get('OPENAI_API_KEY', 'no key visible'))"))
print(run_untrusted("while True: pass"))
```

```text
45
no key visible
error (-24): killed by signal
```

### 7.2 Code explanation

- The parent process had OPENAI_API_KEY set when this ran. The child printed no key visible because env was replaced with a minimal PATH.
- python -I runs in isolated mode so it ignores PYTHON environment variables and the user site packages folder.
- RLIMIT_CPU stops the infinite loop after two seconds of CPU. The kernel sends SIGXCPU so the return code is minus 24 on Linux and macOS.
- RLIMIT_FSIZE stops a job from filling the disk.
- A process on the same machine can still read any file the user can read. That is why real sandboxes use containers or gVisor or microVMs with their own file system.

### 7.3 Best coding practices

- Deny unknown tools by default and keep the tool list per task small.
- Validate every argument with strict parsing and never with substring checks.
- Pass the end user's token to tools instead of an admin key.
- Require approval for payments and deletes and messages to new recipients.
- Run generated code only in a sandbox without secrets or open internet.
- Log the proposed call and the decision and the result.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP tool annotations such as readOnlyHint and destructiveHint let servers describe tools. They are hints only and a client must not trust them from an unknown server.
- LangGraph supports interrupts so a graph can pause before a tool node for human approval.
- The OpenAI Agents SDK and similar frameworks let you add guardrails and approval steps around tool calls.

### 8.2 Frameworks

Sandboxes come in layers of strength. Processes with resource limits are the weakest. Containers with seccomp and no extra capabilities are stronger. gVisor adds a user space kernel. Firecracker microVMs give each job its own lightweight virtual machine.

### 8.3 Tools

Hosted code sandboxes for agents include E2B which runs code in Firecracker microVMs. Coding agents such as Claude Code and OpenAI Codex CLI use operating system sandboxing such as Seatbelt on macOS and Linux features like Landlock or bubblewrap to limit which files and network hosts commands can reach.

### 8.4 When to use each

Use a policy layer for every agent. Add a process sandbox only for trusted internal scripts. Use containers or gVisor for code from your own model on your own data. Use microVMs when users can make the model run arbitrary code.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A fooled model still cannot reach data or actions outside its tools.
- Approvals keep a human in charge of irreversible steps.
- Sandboxes stop generated code from stealing secrets or harming the host.

### 9.2 Drawbacks

- Narrow tools mean more tools to build and maintain.
- Approvals slow down workflows and users can get approval fatigue.
- Strong sandboxes add start up time and infrastructure cost.

### 9.3 Trade-offs

More autonomy makes an agent more useful and more dangerous. A good balance lets low risk read actions run freely and puts limits on medium risk actions and requires approval for high risk ones. Revisit the split as you gather data on real usage.

### 9.4 Common mistakes

- Giving the agent a single run_sql or run_shell tool with full rights.
- Using a service account with admin rights for all users.
- Checking paths with startswith or URLs with substring matches.
- Trusting tool annotations or descriptions from third party MCP servers.
- Running generated code on the API server itself with production environment variables loaded.

---

## 10. Best Practices

### 10.1 Industry standards

OWASP LLM06 Excessive Agency recommends minimising extensions and their functionality and permissions. It also recommends running actions in the user's context and requiring human approval for high impact actions and enforcing authorization in downstream systems and not in the LLM.

### 10.2 Optimization techniques

Split broad tools into narrow ones. Give each agent task its own small tool set. Cache policy decisions only within a single session. Keep a warm sandbox pool for code tools.

### 10.3 Performance recommendations

Keep policy checks in process. Reuse sandboxes within one session and destroy them at the end. Set timeouts on every tool so one slow call does not hold the whole agent.

---

## 11. Real Company Usage

### 11.1 OWASP Excessive Agency

The OWASP Top 10 for LLM Applications 2025 lists Excessive Agency as LLM06 with examples such as a plugin that can delete when it only needs to read and an extension that uses a high privilege identity.

### 11.2 Model Context Protocol

The MCP specification says clients should show tool calls to users and ask for confirmation on sensitive operations. It also warns that tool annotations from untrusted servers must not be relied on for security.

### 11.3 Claude Code

Anthropic's Claude Code asks for permission before running commands or editing files by default and lets users allow or deny specific tools. It also offers a sandbox that limits file system and network access for the commands it runs.

### 11.4 OpenAI Codex CLI

OpenAI's Codex CLI runs commands under an operating system sandbox with modes that control whether it can write outside the workspace and whether it can use the network.

### 11.5 E2B and Firecracker

E2B provides cloud sandboxes for running AI generated code and uses Firecracker microVMs. Firecracker was built by AWS for Lambda and Fargate.

### 11.6 Google gVisor

gVisor is an open source application kernel from Google that sits between a container and the host kernel. Google uses it in products such as Cloud Run and it is a common choice for running untrusted code.

### 11.7 Production architecture

A typical architecture has a policy gateway between the model and its tools. API tools call services with the user's token and are checked for scope and arguments. Code and shell tools run in per session sandboxes with no secrets. High risk actions pause for approval and every call is logged.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small agent tool layer for a personal assistant with three tools. read_file in a workspace and send_email and run_python.

### 12.2 Step-by-step implementation

1. Register each tool with a scope and a risk level.
2. Use the safe path check from section 6 for read_file.
3. Limit send_email to approved domains and require approval for attachments.
4. Run run_python through the subprocess runner from section 7 or a Docker container with no network.
5. Write five malicious tool calls a fooled model might produce and confirm each is blocked.
6. Add a per session budget of 20 tool calls and log every decision.

### 12.3 Production-ready approach

For production move run_python into a container with seccomp and no network or into a hosted microVM sandbox. Use OAuth tokens per user for email. Show approvals in the UI with a clear summary of the action. Review logs weekly for denied calls.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include path checks before resolving symlinks and URL allowlists that accept `mycompany.in.evil.example` and tools that read secrets from the same environment the sandbox inherits. Another is an approval prompt that shows the model's summary instead of the real arguments.

### 13.2 Debugging techniques

Replay the exact tool call arguments from the log against the policy layer in a test. Try path and URL tricks yourself. Run a sandbox job that prints environment variables and lists the file system and tries a network call. Each of these should fail.

### 13.3 Monitoring

Track denied tool calls per session and per tool. A burst of denials right after the agent read an external document is a strong sign of prompt injection.

### 13.4 Logging

Log tool name and arguments and decision and approver and duration and result size. Redact secrets and personal data in arguments before logging.

### 13.5 Security

Keep secrets out of the model's context and out of sandboxes. Rotate tokens that tools use. Treat every tool result as untrusted content that may try to steer the next call.

### 13.6 Cost optimization

Budgets on tool calls and sandbox time protect against runaway loops that burn compute. Short lived sandboxes cost less than always on machines.

---

## 14. Summary

### 14.1 Key takeaways

- The model proposes tool calls and your code decides. Enforce rules outside the model.
- Use narrow tools and the user's own permissions and validate every argument.
- Run generated code in a sandbox with no secrets and limited network.

### 14.2 Important points to remember

- Gate irreversible actions with approval or hard limits.
- Remember the lethal trifecta of private data and untrusted content and external communication.
- The next lesson covers RAG Security which protects the retrieval pipeline an agent reads from.

### 14.3 Quick revision

Tool Permission and Sandboxing limits what a fooled model can do through least privilege tools and argument checks and approvals and isolated execution. The next lesson covers RAG Security.

