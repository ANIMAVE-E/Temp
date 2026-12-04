# MCP Resources

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-mcp-resources

Tools let a model act. **MCP resources** let an application read. A resource is a piece of data on a server with its own address called a URI. It could be a file or a timetable or a database record. The important difference is who decides. A tool is chosen by the model during its work. A resource is chosen by the application or the user and then placed into the conversation. This keeps prompts small because only the data a question needs gets loaded.

![The host application sends resources/list and resources/read to the exam cell server. One timetable is added to the prompt](../images/aad-mcp-resources/overview.png)

*The application asks for exactly what the question needs.*

This lesson compares resources with tools and shows how to find and read them. It also covers templates and keeping data fresh. A Python example then builds an exam cell server with fixed resources and a template.

---

## 1. Understanding Resources

These words describe data offered by a server.

- **Resource:** A piece of data a client can read by its address.
- **URI:** The address of a resource such as exam://rules.
- **MIME type:** A label for the kind of data such as text/plain.
- **Resource template:** A URI pattern with slots such as {branch}.
- **Application controlled:** The host or user picks what to load and not the model.
- **Subscription:** A request to be told when a resource changes.

> 💡 **Think of It Like This**
> 
> Think of the reference section of a college library in Bhimavaram. Every book has a call number. The librarian fetches the one you ask for and puts it on your table.
> 
> Nobody brings the whole shelf to you. Shelf labels follow a pattern so anyone can work out the number for a branch and a semester.
> 
> **The call number is the URI and the pattern on the shelf is a resource template. Asking the librarian for one book is a read. Bringing the whole shelf is what happens with no resources at all.**

---

## 2. A Real Story: The Whole Handbook in Every Prompt

Bhimavaram in Andhra Pradesh has many engineering colleges. Students there ask the exam cell the same questions every semester.

### 2.1 The Setup

An engineering college in Bhimavaram built a student assistant. Controller of examinations Satyanarayana Raju wanted students to get dates and rules without queueing. Developer Lakshmi Prasanna offered one tool that returned the whole exam handbook of 180 pages.

### 2.2 What Went Wrong

Every question pulled the full handbook into the prompt. Replies were slow and costly. An ECE student asked for her exam date and the model read a line from the CSE table. She was told 12 December when her exam began on 13 December.

Other students got old rules because the handbook held pages from past years.

![A student asks the exam date. The whole 180 page handbook goes in the prompt. The model mixes two branches and the student is told the wrong date](../images/aad-mcp-resources/handbook.png)

*More data in the prompt made the answer worse.*

### 2.3 Offering Small Resources

Lakshmi split the handbook into addressed pieces.

> 💡 **Step by Step**
> 
> - General exam rules became one small resource.
> - Each branch and semester got a timetable through a resource template.
> - The student app knew the student's branch and read only that timetable.
> - A missing timetable returned a clear error instead of a guess.
> - Prompts shrank from hundreds of pages to a few lines.

---

## 3. Resources and Tools Compared

Both can return data. They differ in who decides and what happens.

| Aspect | Tool | Resource |
|---|---|---|
| Chosen by | The model | The application or user |
| Purpose | Do something or look something up | Provide data for context |
| Side effects | May change things | Should change nothing |
| Addressed by | Name and arguments | URI |

A useful test is to ask who should decide. If the model needs to choose during its work use a tool. If the application already knows what is needed use a resource. Some hosts show resources to users to attach by hand. In Claude Code for example you type @ and pick a resource from a connected server. The host then reads it and adds it to the conversation.

---

## 4. Finding and Reading Resources

A client finds resources in two ways and reads them by URI.

![A template exam://timetable/{branch}/{semester} produces URIs for cse semester 5 and ece semester 5 and mech semester 3](../images/aad-mcp-resources/template.png)

*One pattern covers every timetable.*

- **resources/list:** Returns fixed resources with names and descriptions.
- **Templates:** Describe families of resources the client can fill in.
- **resources/read:** Returns the content as text or as binary data.
- **Missing resources:** A read for something absent returns a protocol error.
- **Size:** Keep each resource small enough to fit in a prompt.

> **Golden Rule**
> 
> Offer data as small addressed resources. Let the application load only what the question needs.

---

## 5. Fresh and Safe Resources

Data changes and not everyone may see all of it.

- **List changes:** A server can tell clients that its list of resources changed.
- **Content changes:** A client can subscribe to one resource. The newest revision does this through a subscriptions/listen request.
- **Access:** Check that the user may read the resource before returning it.
- **Unsafe addresses:** Refuse template values that try to climb out of a folder. The Python SDK does this on its own.

---

## 6. Build Resources in Python

This example builds an exam cell server with one fixed resource and one template. A client lists them and reads two that exist and one that does not.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`.

```python
import asyncio
import logging

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ResourceNotFoundError
from mcp.shared.exceptions import MCPError

logging.disable(logging.CRITICAL)
server = MCPServer("college-exam-cell", version="1.0")

TIMETABLES = {
    ("cse", "5"): "CSE semester 5 exams start on 12 December. Operating Systems is on 12 December at 10 AM.",
    ("ece", "5"): "ECE semester 5 exams start on 13 December. Signals is on 13 December at 10 AM.",
}


@server.resource("exam://rules", mime_type="text/plain")
def exam_rules() -> str:
    """Rules for students during exams."""
    return "Bring the hall ticket. Phones are not allowed. Entry closes 15 minutes after the start."


@server.resource("exam://timetable/{branch}/{semester}", mime_type="text/plain")
def timetable(branch: str, semester: str) -> str:
    """Exam timetable for one branch and semester."""
    if (branch, semester) not in TIMETABLES:
        raise ResourceNotFoundError(f"No timetable for {branch} semester {semester}")
    return TIMETABLES[(branch, semester)]


async def main():
    async with Client(server) as client:
        print("fixed resources")
        for r in (await client.list_resources()).resources:
            print(f"  {r.uri}  {r.mime_type}  {r.description}")
        print("resource templates")
        for t in (await client.list_resource_templates()).resource_templates:
            print(f"  {t.uri_template}  {t.description}")
        print()
        for uri in ["exam://rules", "exam://timetable/cse/5", "exam://timetable/mech/5"]:
            try:
                got = await client.read_resource(uri)
                print(f"read {uri}\n  {got.contents[0].text}")
            except MCPError as e:
                print(f"read {uri}\n  protocol error {e.code}: {e.message}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as exam_resources.py and run `python exam_resources.py`.

```text
fixed resources
  exam://rules  text/plain  Rules for students during exams.
resource templates
  exam://timetable/{branch}/{semester}  Exam timetable for one branch and semester.

read exam://rules
  Bring the hall ticket. Phones are not allowed. Entry closes 15 minutes after the start.
read exam://timetable/cse/5
  CSE semester 5 exams start on 12 December. Operating Systems is on 12 December at 10 AM.
read exam://timetable/mech/5
  protocol error -32602: No timetable for mech semester 5
```

### 6.3 How the Code Works

1. **@server.resource with a fixed URI.** Offers one resource that shows up in the list.
2. **@server.resource with slots.** Offers a template. The slots become function arguments.
3. **ResourceNotFoundError.** Tells the client the resource does not exist.
4. **list_resource_templates.** Shows the patterns a client can fill in.
5. **mime_type.** Tells the host what kind of content it is getting so it can show or parse it correctly.

Look at the last read. Asking for a timetable that does not exist gave protocol error -32602 with a clear message. Older revisions of the spec used code -32002 for a missing resource so a client should treat both as not found. Tool failures come back as results while resource failures come back as protocol errors.

### 6.4 Try These Changes Yourself

1. Add a template for syllabus by branch.
2. Add a tool that lists branches so a model can find valid values.
3. Try reading a URI with two dots in a slot and see the SDK refuse it.

---

## 7. Common Mistakes

Resource mistakes usually make prompts too big.

### 7.1 Mistakes Teams Make

- Returning a whole handbook from one tool.
- Using tools for data the application could simply load.
- Making one huge resource instead of many small ones.
- Giving resources vague names and no descriptions.
- Skipping access checks because a read feels harmless.
- Leaving old versions of documents in the list.

> **Golden Rule**
> 
> Check access on every read. Reading data can leak as much as changing it can harm.

---

## 8. Interview Questions

These questions check whether you understand resources.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an MCP resource? | Data on a server that a client reads by URI. |
| Who chooses a resource? | The application or the user. |
| What is a resource template? | A URI pattern with slots to fill in. |
| When should you use a tool instead? | When the model must decide during its work. |
| What happens when a resource is missing? | The read returns a protocol error. |
| Why keep resources small? | So prompts stay short and focused. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Resources are addressed data for reading.
- The application chooses them and not the model.
- Templates cover families of resources.
- Keep them small and check access.
- Servers can announce changes.

### 9.2 What Comes Next

Tools suit models and resources suit applications. The next lesson **MCP Prompts** covers what a server offers to users.

