# GitHub Server

*AI Engineer › MCP › Real-World MCP Use Cases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/github-server

The previous lesson covered the database server which lets an agent run scoped validated queries against a database. This lesson covers the GitHub server: an MCP server that wraps the GitHub API so an agent can read repositories search code and work with issues and pull requests.

![An AI agent calling a GitHub MCP server that lists issues creates pull requests and searches code through the GitHub API](../images/github-server/1785840032360-57760964.png)

*A GitHub MCP server sits between the agent and the GitHub API exposing repository issue and pull request operations as named tools.*

---

## 1. Introduction

### 1.1 What is it?

A GitHub MCP server is an MCP server that wraps the GitHub API and exposes operations like listing issues opening a pull request searching code and reading a file as tools an AI agent can call. The agent never talks to the GitHub API directly. It calls a named tool and the server makes the actual API request using a scoped credential.

### 1.2 Why does it exist?

Software teams live inside GitHub: issues pull requests and code review all happen there. An agent that helps with development work needs to reach into that world but the GitHub API is large and a mistake such as opening the wrong pull request or closing the wrong issue is visible and disruptive. The GitHub server exists to give an agent exactly the operations it needs under a scope the team controls.

### 1.3 Why should you learn it?

The GitHub server is one of the most common real world MCP servers used by coding assistants release automation and triage bots alike. Understanding how it scopes access by repository and action similar to the sandboxing seen in the file system server prepares you to safely connect an agent to any external API not just GitHub.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A team wants an assistant that reads a bug report searches the codebase for the relevant function and opens a draft pull request with a proposed fix. Without a GitHub server this means manually cloning the repo and using the GitHub website. With a GitHub server the assistant calls search_code to find the function get_file to read it and create_pr to open the draft all through tool calls.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Engineering teams want AI assistance woven into their existing GitHub workflow not a separate tool that duplicates issues and pull requests elsewhere. A GitHub server solves this by letting an agent work directly inside GitHub using the same issues and pull requests the team already tracks without giving it an unscoped personal access token.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a structured GitHub server teams either avoid GitHub automation for agents entirely or hand out classic personal access tokens that can touch every repository a user can access. A standard MCP GitHub server combined with a fine grained token or a GitHub App means access can be scoped to specific repositories and specific actions (read only or also create issues and pull requests) consistently across every agent that connects.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| list_issues | Tool that returns open or closed issues for a repository |
| create_pr | Tool that opens a new pull request with a title description and branch |
| search_code | Tool that searches file contents across a repository or organization |
| get_file | Tool that reads the contents of a file at a given path and branch |
| Scoped token | A fine grained personal access token or GitHub App installation token limited to specific repositories and permissions |
| Rate limit | The maximum number of API calls GitHub allows in a time window. Authenticated REST calls with a user token are typically capped at 5,000 per hour |

These are generic teaching names. GitHub’s own official server uses names such as list_issues create_pull_request search_code and get_file_contents and groups its tools into toolsets such as repos issues and pull_requests that you can switch on or off.

### 3.2 Fundamental principles

The core principle is scoping by repository and by action mirroring the sandboxing idea from the file system server. A GitHub server should use a token limited to the repositories the agent actually needs and should separate read operations listing and searching from write operations creating issues or pull requests so a read only deployment cannot accidentally make changes.

![A server using a full scope personal access token risking unwanted changes across every repo compared with a server using a token scoped to named repositories and actions](../images/github-server/1785840034617-363460675.png)

*Scoping the GitHub token to specific repositories and actions is what keeps a GitHub server safe to expose to an agent.*

### 3.3 Important components

- Tool registry typically list_issues create_pr search_code and get_file.
- Auth and scope guard checking the requested repository and action against what the token allows.
- Rate limit tracker keeping the server aware of remaining GitHub API quota.
- Response formatter turning GitHub API JSON into a clean tool result for the agent.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent calls a tool for example create_pr with arguments like repository branch title and description.
> - The server checks the requested repository and action are within the configured scope.
> - The server calls the GitHub API using its scoped credential.
> - The server checks the rate limit and handles any GitHub API error such as a missing branch.
> - The server returns the created pull request details or an error back to the agent.

### 4.2 Internal processing

Internally the server translates each tool call into one or more GitHub REST or GraphQL API calls then reshapes the response into a simpler structure for the agent. It also reads the X-RateLimit-Remaining response header because GitHub caps how many API calls a token can make per hour. One detail catches many people: the REST issues endpoint returns pull requests as well since GitHub treats every pull request as an issue. A list_issues tool must filter out items that carry a pull_request field.

### 4.3 Data flow

A request flows from the agent through the scope guard to the GitHub API and back as structured data or an error. If the scope check fails the flow stops immediately and the GitHub API is never called that also helps avoid wasting rate limit on requests that were never going to be allowed.

![A tool call flowing through a repo and action scope check before reaching the GitHub API with rejected requests returning an error immediately](../images/github-server/1785840036541-778326223.png)

*The scope guard sits directly in the request path so an out of scope repository or action never reaches the GitHub API.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A GitHub server typically has a tool registry an auth and scope guard a rate limit tracker and the underlying GitHub REST and GraphQL API it calls on the agent’s behalf.

![A GitHub MCP server built from an auth and scope guard a tool registry and a rate limit tracker calling the GitHub REST and GraphQL API](../images/github-server/1785840038817-308359484.png)

*Every tool call passes through the auth and scope guard before reaching the GitHub API.*

### 5.2 Component interaction

- The MCP host sends a tool call for example list_issues with a repository name to the server.
- The auth and scope guard checks the repository and action are allowed for the configured token.
- The rate limit tracker confirms there is quota remaining before making the API call.
- The tool registry formats the GitHub API response into the MCP tool result.

### 5.3 Scalability considerations

GitHub API rate limits are the main constraint so the server should cache frequently requested data like repository metadata and batch related calls where GitHub GraphQL allows it. For organizations with many repositories scoping the token to only the repositories actually in use keeps both security and quota usage tighter.

### 5.4 Where it fits in production

In production a GitHub server usually runs with a dedicated GitHub App or scoped token tied to specific repositories separate from any individual developer account. It sits alongside other agent tools often used by coding assistants release bots and triage assistants that all need controlled GitHub access.

---

## 6. Examples

### 6.1 Beginner example

A beginner example is a read only server scoped to one repository exposing list_issues and get_file. An agent can read open issues and look at file contents but cannot open or change anything.

### 6.2 Intermediate example

An intermediate example adds create_pr and search_code still scoped to one repository. An agent can search for where a bug lives then open a pull request with a proposed fix on a new branch.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A triage assistant is connected to a GitHub server scoped to a company support repository. When a new issue comes in the assistant calls search_code to find related code list_issues to check for duplicates and if none are found leaves a comment summarizing likely root cause all through GitHub server tool calls rather than the raw API.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example below implements a small GitHub MCP server in Python on the MCP Python SDK version 2 (MCPServer). It is scoped to one repository read from the GITHUB_REPO environment variable and authenticates with a token from GITHUB_TOKEN. It exposes list_issues and create_pr through the GitHub REST API and opens pull requests as drafts so a human must still review them.

```python
import os
import sys

import requests
from mcp.server import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

# Scope this server to exactly one repository.
REPO = os.environ.get("GITHUB_REPO", "my-org/my-repo")
# Read the token from the environment, never hard code it.
TOKEN = os.environ.get("GITHUB_TOKEN", "")
API_BASE = "https://api.github.com"

mcp = MCPServer("github-scoped")


def _headers() -> dict:
    return {
        "Authorization": f"Bearer {TOKEN}",
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
    }


def _check(response: requests.Response) -> None:
    # Turn GitHub errors into messages the agent can act on.
    if response.status_code >= 400:
        message = response.json().get("message", response.text)
        raise ToolError(f"GitHub API {response.status_code}: {message}")
    remaining = response.headers.get("X-RateLimit-Remaining")
    if remaining is not None and int(remaining) < 50:
        # Log to stderr because stdout carries MCP messages on stdio.
        print(f"Warning: only {remaining} GitHub API calls left", file=sys.stderr)


@mcp.tool()
def list_issues(state: str = "open", limit: int = 20) -> list[dict]:
    """List issues (not pull requests) in the scoped repository."""
    response = requests.get(
        f"{API_BASE}/repos/{REPO}/issues",
        headers=_headers(),
        params={"state": state, "per_page": min(limit, 100)},
        timeout=10,
    )
    _check(response)
    # The issues endpoint also returns pull requests, so filter them out.
    return [
        {"number": i["number"], "title": i["title"]}
        for i in response.json()
        if "pull_request" not in i
    ]


@mcp.tool()
def create_pr(branch: str, title: str, body: str, base: str = "main") -> dict:
    """Open a draft pull request from an existing branch in the scoped repository."""
    response = requests.post(
        f"{API_BASE}/repos/{REPO}/pulls",
        headers=_headers(),
        json={"head": branch, "base": base, "title": title, "body": body, "draft": True},
        timeout=10,
    )
    _check(response)
    pr = response.json()
    return {"number": pr["number"], "url": pr["html_url"]}


if __name__ == "__main__":
    mcp.run()

```

This code needs a real token and network access so it is not run here. To try it create a fine grained token limited to one test repository with Issues read and Pull requests read and write permissions then export GITHUB_REPO and GITHUB_TOKEN and start the server from an MCP host. With a mocked GitHub response containing one issue and one pull request list_issues returns only [{'number': 1, 'title': 'Bug'}] which confirms the pull request filter works.

### 7.2 Code explanation

- REPO and TOKEN come from environment variables so the credential never sits in source control and the server is pinned to one repository.
- list_issues drops items with a pull_request field because the issues endpoint returns both issues and pull requests.
- create_pr sets draft to true so the agent can propose a change but a person decides when it is ready.
- _check turns GitHub error responses into ToolError messages the agent can read and logs a warning to stderr when the rate limit runs low. stdout is never used for logs because it carries MCP messages on the stdio transport.
- The docstrings and type hints become the tool descriptions and input schemas the agent sees.

### 7.3 Best coding practices

- Scope the token to specific repositories with a fine grained personal access token or a GitHub App never a classic token with access to every repo you can reach.
- Handle GitHub API errors explicitly distinguishing auth failures from missing branches or repos.
- Track rate limit headers in every response and back off before hitting the limit.
- Log every write operation issue creation pull request creation or comment for audit.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- github/github-mcp-server is GitHub’s official MCP server written in Go. It runs locally with a token or as a remote server at api.githubcopilot.com/mcp with OAuth and supports a read only mode and toolsets. The older reference server from the MCP project has been archived in its favour.
- PyGithub in Python and Octokit in JavaScript are common wrappers around the GitHub REST and GraphQL APIs.
- requests or httpx in Python are often used directly for small focused GitHub server implementations like the one in section 7.

### 8.2 Frameworks

The MCP Python SDK and MCP TypeScript SDK covered in the previous module handle the protocol side while the GitHub specific logic usually sits on top of Octokit PyGithub or plain HTTP calls for authenticated API access.

### 8.3 Tools

GitHub Apps provide fine grained repository scoped permissions and are generally preferred over personal access tokens for a production GitHub server since they can be scoped and revoked independently of any individual account.

### 8.4 When to use each

Use a fine grained personal access token limited to one test repository for local development. Use a GitHub App with narrowly scoped permissions for any production deployment especially one that can create issues or pull requests on behalf of a team. Use GitHub’s official server when you want broad coverage of the API and write your own small server when you want only two or three tightly controlled tools.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets an agent work directly inside the same issues and pull requests a team already uses.
- Scoped tokens and action separation keep agent activity contained to approved repositories and operations.
- Every action shows up in GitHub normal history making agent activity easy to review.

### 9.2 Drawbacks

- GitHub API rate limits can constrain how much an agent can do in a short period.
- A misconfigured scope can still allow an agent to open pull requests or issues a team did not intend.
- GitHub API responses can be large and nested requiring careful reshaping before returning to the agent.

### 9.3 Trade-offs

Read only access is safe but limited to searching and reading. Write access creating issues and pull requests is far more useful but requires clear scoping and often a human review step before anything merges. Most teams start read only and add scoped write actions like opening draft pull requests once trust is established.

### 9.4 Common mistakes

- Using a classic personal access token with access to every repository the developer can reach.
- Not checking rate limit headers leading to failed requests during busy periods.
- Letting an agent merge pull requests directly instead of only opening them for human review.
- Treating the issues endpoint as issues only and showing pull requests to the agent as if they were bug reports.

---

## 10. Best Practices

### 10.1 Industry standards

The common standard is a GitHub App scoped to specific repositories and specific permissions issues and pull requests but not administration with write actions like merging left to a human.

### 10.2 Optimization techniques

Use GraphQL for requests that need several related pieces of data like an issue with its comments in a single call instead of several REST calls reducing rate limit usage.

### 10.3 Performance recommendations

Cache repository metadata and file contents that change infrequently and always check the rate limit response headers so the server can pace requests instead of failing abruptly.

---

## 11. Real Company Usage

### 11.1 GitHub

GitHub maintains the official GitHub MCP server as an open source project. It offers toolsets for repositories issues pull requests actions and security alerts plus a read only flag so teams can expose only what an agent needs.

### 11.2 GitHub Copilot coding agent

GitHub’s Copilot coding agent can be assigned an issue and works in its own branch then opens a pull request for review. It cannot merge its own work which is the same human review boundary this lesson recommends.

### 11.3 OpenAI Codex

OpenAI’s Codex connects to a user’s GitHub repositories runs tasks in a cloud sandbox and can open pull requests with the proposed changes for a developer to review.

### 11.4 Google Jules

Google’s Jules is an asynchronous coding agent that clones a GitHub repository into a cloud VM works on a task and presents a pull request for the developer to accept.

### 11.5 Anthropic Claude Code GitHub Actions

Anthropic publishes a GitHub Action that runs Claude Code inside a workflow. Mentioning it in an issue or pull request comment lets it answer questions or push changes with permissions defined by the workflow and its GitHub App.

### 11.6 Dependabot

Long before AI agents GitHub’s Dependabot showed the same pattern: an automated bot with narrow permissions opens pull requests for dependency updates and humans review and merge them.

### 11.7 Production architecture

Across these products the shared pattern is scoped auditable repository access: an agent can read code and propose changes through pull requests but merging and administration stay behind a human review step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small GitHub MCP server scoped to one test repository exposing list_issues search_code and create_pr then connect it to an agent and ask it to find and fix a small deliberately introduced bug.

### 12.2 Step-by-step implementation

1. Create a test repository with a small bug in one function and generate a fine grained personal access token for that repository only.
2. Implement list_issues search_code and create_pr following the code implementation section above.
3. Register the tools on an MCPServer from the MCP Python SDK covered in the previous module and start the server.
4. Connect an agent host to the server and ask it to find and fix the bug opening a draft pull request with the change.
5. Review the created pull request manually before merging keeping a human in the loop for the final step.

### 12.3 Production-ready approach

For production switch from a personal access token to a GitHub App scoped to specific repositories and permissions log every write action and require human review before any pull request is merged.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is not handling GitHub API pagination which silently returns only the first page of issues or search results (30 items by default). Another is forgetting that the issues endpoint also returns pull requests. A third is trying to open a pull request from a branch that does not exist yet or has no commits ahead of the base branch which GitHub rejects with a 422 error.

### 13.2 Debugging techniques

Log the exact GitHub API request and response status code for every call during development so an unexpected result can be traced back to a specific endpoint and payload.

### 13.3 Monitoring

Monitor remaining rate limit continuously and alert before it runs low since a rate limited server will start failing every request until the window resets.

### 13.4 Logging

Log every issue and pull request created along with the calling agent identity so any unexpected repository activity can be traced back to its source.

### 13.5 Security

Use GitHub Apps with narrow permissions instead of broad personal tokens rotate credentials periodically and never let an agent have permission to change repository settings or delete branches unless that is specifically required.

### 13.6 Cost optimization

Cache repository metadata and file contents that do not change often to reduce API calls and prefer GraphQL for batching related requests since GitHub rate limits are the main constraint not raw compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- A GitHub server exposes issues pull requests code search and file reads as MCP tools backed by a scoped token.
- Scoping by repository and separating read from write actions is what keeps it safe for an agent to use.
- The next lesson covers the Google Drive server exposing listing and reading documents as MCP tools.

### 14.2 Important points to remember

- Always scope GitHub access to specific repositories and actions never a broad personal token.
- Keep merging and administration actions behind human review even when an agent can open pull requests.
- The next lesson covers the Google Drive server applying the same scoped access idea to documents instead of code.

### 14.3 Quick revision

The GitHub server gives an agent scoped access to issues pull requests code search and file reads backed by a repository and action scoped credential. The next lesson covers the Google Drive server exposing document listing and reading as MCP tools.

![A stadium shape for this lesson on the GitHub server pointing to a circle for the next lesson on the Google Drive server](../images/github-server/1785840043509-793894850.png)

*This lesson covered the GitHub server. The next lesson moves to the Google Drive server covering document listing and reading.*

