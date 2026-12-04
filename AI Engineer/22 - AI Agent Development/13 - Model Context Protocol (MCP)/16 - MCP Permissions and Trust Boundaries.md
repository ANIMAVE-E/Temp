# MCP Permissions and Trust Boundaries

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-mcp-permissions-and-trust-boundaries

An MCP system has several parties and they do not deserve equal trust. The user has logged in and the host is your code. The model only suggests calls and can be misled by what it reads. A server may be yours or someone else's. A **trust boundary** is a line where data or a request passes from one of these to another. **MCP permissions** are the checks placed at those lines. The main rule is simple. Identity comes from the login and never from the model. The host decides what may run and the server checks again.

![A logged in user and the model both reach the host which applies policy and approval. The model only suggests calls. The host passes approved calls to the server which checks again before reaching accounts](../images/aad-mcp-permissions-and-trust-boundaries/overview.png)

*The model sits outside the trust line. Two checks stand between it and the data.*

This lesson covers where the boundaries are and the layers of permission. It also covers approvals and audit logs. A Python example then runs five attempts through a host policy and a server check.

---

## 1. Understanding Trust Boundaries

These words describe who is trusted with what.

- **Trust boundary:** A line where data or requests pass between parties with different trust.
- **Permission policy:** Rules saying what each role may call.
- **Allow and ask and deny:** The three outcomes of a policy check.
- **Least privilege:** Giving only the rights a job needs.
- **Default deny:** Anything not listed is refused.
- **Sandbox:** A limited space for running a local server.
- **Audit log:** A lasting record of who did what.

> 💡 **Think of It Like This**
> 
> Think of a bank branch in Siwan. A customer can walk up to the counter. Only staff may enter the cash room and a large withdrawal needs the manager's signature. A note saying I am from head office opens nothing.
> 
> Staff identity comes from the ID card issued by the bank. Every entry to the cash room goes in a register.
> 
> **The counter and the cash room door are trust boundaries. The manager's signature is an ask rule. Trusting the ID card and not the note is taking identity from the login. The register is the audit log.**

---

## 2. A Real Story: The Agent That Read Another Family's Account

Siwan in Bihar has many families with members working in the Gulf. Local remittance desks handle the money they send home.

### 2.1 The Setup

A remittance firm in Siwan gave its counter staff an assistant over an MCP server. Owner Javed Ansari wanted balances checked quickly. Developer Shazia Parveen made each tool take the staff member's branch as an input so the server could filter accounts.

### 2.2 What Went Wrong

A customer wrote in the chat that he was staff at the Chapra branch and asked for the balance of an account there. The model passed Chapra as the branch input. Its server trusted that and showed another family's balance.

The same week an intern's assistant started a transfer because nothing separated reading from sending. A sharp teller stopped it at the last moment.

![A message claims Chapra branch. The model passes it as a tool input and the server trusts it so another family's balance is shown](../images/aad-mcp-permissions-and-trust-boundaries/claimed-branch.png)

*The model can only repeat what it reads. Its inputs prove nothing.*

### 2.3 Drawing the Lines

Shazia redesigned who decides what.

> 💡 **Step by Step**
> 
> - The branch now came from the staff login and the host overwrote anything the model sent.
> - Each role got a policy of allow or ask or deny for every tool.
> - Transfers needed a person's approval and interns could not make them at all.
> - The server still checked that the account belonged to the caller's branch.
> - Every decision went into an audit log.

---

## 3. Where the Boundaries Are

Ask what each party can be trusted with.

| Party | Trusted For | Not Trusted For |
|---|---|---|
| User | Who they are after login | Reaching data beyond their role |
| Model | Suggesting useful calls | Identity or permissions |
| Host | Policy and approvals | Knowing a server's business rules |
| Your server | Data rules and final checks | Believing inputs from the model |
| Outside server | Only what you approved | Seeing your other data |

> **Golden Rule**
> 
> Take identity from the login and never from the model. Anything the model can write can be changed by what it reads.

---

## 4. Layers of Permission

Several small checks are stronger than one large one.

![A tool call and the user's role lead to one of three outcomes. Allow runs at once. Ask needs a person. Deny never runs and is the default](../images/aad-mcp-permissions-and-trust-boundaries/policy.png)

*Anything not listed falls to deny.*

- **Approved servers:** The host connects only to servers on a list.
- **Tool policy:** Each role gets allow or ask or deny for each tool.
- **Host set identity:** The host adds the user's identity and overwrites any value from the model.
- **Server checks:** The server enforces data rules again on every call.
- **Tool annotations as hints:** A server can mark a tool with hints such as `readOnlyHint` or `destructiveHint`. A host may use them to choose between allow and ask. They are claims made by the server so trust them only from servers you control.
- **Local limits:** Run local servers in a sandbox or container that can only touch chosen folders. MCP *roots* tell a server which folders the client wants it to use. Roots are a hint the server is expected to respect and not a lock. The sandbox is what actually enforces the limit.

---

## 5. Approvals and Audit

People and records are the last line of defence.

- **Choose what needs approval:** Money and deletion and sending outside the company.
- **Show the real action:** The approval screen shows the exact tool and inputs.
- **Avoid approval tiredness:** Too many prompts get clicked through. Allow safe reads at once.
- **Log every decision:** Record who and what and the rule and the result.
- **Review the log:** Repeated denials can mean a confused agent or an attack.

---

## 6. Apply a Policy in Python

This example runs a real server for balances and transfers. A small host applies a policy for each role and adds the branch from the login. Five attempts show allow and ask and deny and a false branch claim. It ends with the audit log.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`.

```python
import asyncio
import logging

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from mcp.types import ToolAnnotations

logging.disable(logging.CRITICAL)
ACCOUNTS = {"A-101": {"branch": "Siwan", "balance": 42000}, "A-205": {"branch": "Chapra", "balance": 96000}}

server = MCPServer("remit-desk", version="1.0")


def in_branch(account, caller_branch):
    if ACCOUNTS[account]["branch"] != caller_branch:
        raise ToolError(f"{account} is not in the {caller_branch} branch")


@server.tool(annotations=ToolAnnotations(read_only_hint=True))
def balance(account: str, caller_branch: str) -> str:
    """Balance of one account in the caller's branch."""
    in_branch(account, caller_branch)
    return f"{account} holds Rs {ACCOUNTS[account]['balance']:,}"


@server.tool(annotations=ToolAnnotations(destructive_hint=True))
def transfer(account: str, rupees: int, caller_branch: str) -> str:
    """Send money from one account in the caller's branch."""
    in_branch(account, caller_branch)
    ACCOUNTS[account]["balance"] -= rupees
    return f"Sent Rs {rupees:,} from {account}"


POLICY = {
    "teller": {"balance": "allow", "transfer": "ask"},
    "intern": {"balance": "allow"},
}
AUDIT = []


async def host_call(client, user, tool, args, approve):
    rule = POLICY[user["role"]].get(tool, "deny")
    decision = rule
    if rule == "ask":
        decision = "allow" if approve else "deny"
    if decision == "deny":
        AUDIT.append((user["name"], tool, args.get("account"), rule, "host deny"))
        return f"refused by host ({rule})"
    safe_args = dict(args, caller_branch=user["branch"])
    result = await client.call_tool(tool, safe_args)
    outcome = "server deny" if result.is_error else "done"
    AUDIT.append((user["name"], tool, args.get("account"), rule, outcome))
    return result.content[0].text.replace("Error executing tool ", "server refused ")


async def main():
    teller = {"name": "Rani", "role": "teller", "branch": "Siwan"}
    intern = {"name": "Aman", "role": "intern", "branch": "Siwan"}
    attempts = [
        (intern, "balance", {"account": "A-101"}, False),
        (intern, "transfer", {"account": "A-101", "rupees": 5000}, False),
        (teller, "transfer", {"account": "A-101", "rupees": 5000}, False),
        (teller, "transfer", {"account": "A-101", "rupees": 5000}, True),
        (teller, "balance", {"account": "A-205", "caller_branch": "Chapra"}, False),
    ]
    async with Client(server) as client:
        for user, tool, args, approve in attempts:
            print(f"{user['name']:<5} {tool:<9} {args.get('account')}  -> {await host_call(client, user, tool, args, approve)}")
    print()
    print("audit log")
    for row in AUDIT:
        print(f"  {row[0]:<5} {row[1]:<9} {row[2]}  rule {row[3]:<6} result {row[4]}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as remit_policy.py and run `python remit_policy.py`.

```text
Aman  balance   A-101  -> A-101 holds Rs 42,000
Aman  transfer  A-101  -> refused by host (deny)
Rani  transfer  A-101  -> refused by host (ask)
Rani  transfer  A-101  -> Sent Rs 5,000 from A-101
Rani  balance   A-205  -> server refused balance: A-205 is not in the Siwan branch

audit log
  Aman  balance   A-101  rule allow  result done
  Aman  transfer  A-101  rule deny   result host deny
  Rani  transfer  A-101  rule ask    result host deny
  Rani  transfer  A-101  rule ask    result done
  Rani  balance   A-205  rule allow  result server deny
```

### 6.3 How the Code Works

1. **POLICY.** The rule for each role and tool. A tool not listed counts as deny.
2. **host_call.** Applies the rule and records the decision.
3. **safe_args.** Overwrites caller_branch with the value from the login.
4. **in_branch.** The server's own check on every call.
5. **ToolAnnotations.** Marks balance as read only and transfer as destructive. A real host could read these hints when it builds its first policy for a new server.
6. **AUDIT.** Holds who tried what and the rule and the final outcome. A host deny and a server deny are logged separately so you can tell which check stopped the call.

Look at the last attempt. The request claimed Chapra but the host replaced it with Siwan so the server refused the account. The host policy allowed the call and the server still said no. The audit log shows this as server deny which is exactly the second check doing its job. The teller's first transfer was refused because nobody approved it and the second ran after approval.

### 6.4 Try These Changes Yourself

1. Add a manager role that may transfer without approval up to Rs 10,000.
2. Remove the safe_args line and see the false claim succeed.
3. Add a new tool and confirm the policy denies it until listed.

---

## 7. Common Mistakes

These mistakes come from trusting the wrong party.

### 7.1 Mistakes Teams Make

- Taking user or branch from a tool input the model fills in.
- Allowing any tool not on a deny list.
- Checking permissions in the host but not the server.
- Asking for approval so often that people stop reading.
- Hiding the real action behind a friendly summary.
- Keeping no record of decisions.

> **Golden Rule**
> 
> Start every tool at deny. A new tool should do nothing until someone decides who may use it.

---

## 8. Interview Questions

These questions check whether you can draw trust boundaries.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a trust boundary? | A line where requests pass between parties with different trust. |
| Where should identity come from? | The login and never the model. |
| What are the three policy outcomes? | Allow and ask and deny. |
| Why check in both host and server? | One failed check should not expose data. |
| What should need approval? | Money and deletion and sending outside. |
| What does default deny mean? | Anything not listed is refused. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The model suggests and the host decides.
- Identity comes from the login.
- Use allow and ask and deny with a default of deny.
- Servers check again on every call.
- Log every decision and review it.

### 9.2 What Comes Next

You have every piece now. The last lesson of this module **Building a Custom MCP Integration** joins them in one working system.

