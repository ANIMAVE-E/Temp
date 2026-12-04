# Prompt Parameters

*AI Engineer › MCP › MCP Prompts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/prompt-parameters

The previous lesson covered dynamic prompts. This lesson goes deeper into prompt parameters specifically examining how to design arguments a human user not an AI model reliably fills in correctly.

![A prompt argument made up of a clear name required or optional status and a helpful description](../images/prompt-parameters/1785827177067-428448527.png)

*These three properties are exactly what this lesson focuses on getting right for every single prompt argument.*

---

## 1. Introduction

### 1.1 What is it?

Prompt parameters (the MCP specification calls them arguments) are the named values a user fills in when running a prompt. In prompts/list each argument has only three fields. These are a name and a description and a required flag. Designing them well means choosing clear names and helpful descriptions and keeping the required ones to a minimum.

### 1.2 Why does it exist?

Good parameter design matters because a person fills these values in by hand in the host's interface. A model reading a tool schema will patiently fill ten fields. A person in a hurry will not.

### 1.3 Why should you learn it?

Poorly designed prompt arguments discourage users from actually using an otherwise valuable template making this a key factor in real-world prompt adoption.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-designed web form with clear field labels and sensible pre-filled defaults gets completed far more often than a confusing one with vague labels. Prompt parameters need this same kind of clarity for the human filling them in.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A code_review prompt requiring five confusingly named arguments will see far less adoption than one requiring just the code itself with everything else defaulted sensibly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Unlike tool parameters filled in automatically by an AI model prompt arguments are filled in by a human who has far less patience for ambiguity or unnecessary friction.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Prompt argument | A named value a human user provides when running a prompt |
| Required argument | One the user must always provide. A prompts/get call without it fails |
| Optional argument | One the server fills with a default when the user leaves it out |
| Argument completion | Suggestions a server returns through completion/complete while the user types a value |

### 3.2 Fundamental principles

Tool parameters are filled in by the AI model while prompt arguments are filled in by a human user. Tool parameters also carry a full JSON Schema with types. Prompt arguments carry no type information and every value arrives as a string so the server must check and convert values itself.

![Tool parameters filled by the model compared with prompt arguments filled by the user](../images/prompt-parameters/1785827178865-361066371.png)

*This distinction is exactly why prompt argument design needs a different lens than the tool parameter design covered back in Module 7.*

### 3.3 Important components

- The human filled nature of prompt arguments which is the key design consideration.
- Required versus optional arguments which shape how much the user must type.
- Defaults which live in the server code because the protocol has no field to advertise them.
- Argument completion which lets the host suggest valid values as the user types.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer identifies the minimum information the prompt needs from the user.
> - They give each argument a clear name and a description that says what to enter and which values are allowed.
> - They give a default in the code to anything with an obvious common case so it is not required.
> - The host reads the arguments from prompts/list and shows a form. The user fills in only what is needed.
> - The server checks the string values it receives on prompts/get and returns a clear error if one is invalid.

### 4.2 Internal processing

A host typically shows the arguments as a small form or as values typed after a slash command. It uses the description as the hint text and marks required fields. If the server supports completions the host can also show suggestions while the user types.

![A host UI showing an argument form to the user who fills in the values](../images/prompt-parameters/1785827180331-996817924.png)

*This UI surface is exactly what makes prompt argument design a genuinely human-facing concern distinct from the AI model-facing tool parameter design covered earlier.*

### 4.3 Data flow

An argument with no default is marked required so the host makes the user enter something. One with a default is optional. Because the default is not sent in prompts/list mention it in the description such as Defaults to medium.

![No default requiring the user to enter a value compared with a sensible default making it optional](../images/prompt-parameters/1785827181820-716957817.png)

*This choice made deliberately for every single argument is exactly what determines how much friction a user experiences when triggering a given prompt.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A user fills in prompt arguments. The client sends them as strings in prompts/get. The server checks them and fills the template and returns messages which the host adds to the conversation with the model.

![A user filling in prompt arguments the server generating a message sent to the AI model](../images/prompt-parameters/1785827183282-101203360.png)

*This end-to-end view is exactly the full path a prompt argument takes from a human's input all the way to the AI model's eventual context.*

### 5.2 Component interaction

- The next lesson covers prompt discovery which examines how a client learns what prompts and their arguments look like.
- This connects to tool parameters covered in Module 7. Those target the AI model and use typed JSON Schema while prompt arguments target a person and are plain strings.
- It also connects to prompt reusability later in this module since well designed arguments directly affect how reusable a prompt is.

### 5.3 Scalability considerations

Consistent argument naming conventions across many prompts help users transfer their understanding from one prompt to another more easily.

### 5.4 Where it fits in production

Every production prompt benefits from deliberate argument design since it directly affects how often users actually choose to use that prompt.

---

## 6. Examples

### 6.1 Beginner example

A prompt with one clearly named required argument such as text for a summarise prompt. The host shows one box and the user pastes the text.

### 6.2 Intermediate example

A code_review prompt where code is required and language is optional with a default of python. The server also offers completions for language so the user gets suggestions after typing a letter or two.

```python
import asyncio

from mcp import Client, types
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("Review Server")

LANGUAGES = ["c", "cpp", "csharp", "go", "java", "javascript", "python", "rust"]


@mcp.prompt()
def code_review(code: str, language: str = "python") -> str:
    """Review code for bugs and style"""
    return f"Review this {language} code for bugs and style issues:\n\n{code}"


@mcp.completion()
async def complete_argument(ref, argument, context):
    if isinstance(ref, types.PromptReference) and argument.name == "language":
        matches = [lang for lang in LANGUAGES if lang.startswith(argument.value.lower())]
        return types.Completion(values=matches)
    return None


async def main() -> None:
    async with Client(mcp) as client:
        ref = types.PromptReference(type="ref/prompt", name="code_review")
        for typed in ["c", "ja", "g"]:
            result = await client.complete(ref, {"name": "language", "value": typed})
            print(f"{typed!r} -> {result.completion.values}")


if __name__ == "__main__":
    asyncio.run(main())

```

Output:

```text
'c' -> ['c', 'cpp', 'csharp']
'ja' -> ['java', 'javascript']
'g' -> ['go']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A summarize_document prompt needs only the document text. Its length argument is optional with a default of medium. Most users never touch it and those who do get suggestions for short or medium or long.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable prompt with one required and one optional argument written with MCP Python SDK 2.x. pydantic Field adds a description to each argument. The prompt validates the string it receives and raises a clear error for a bad value.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.shared.exceptions import MCPError
from mcp.types import INVALID_PARAMS
from pydantic import Field

mcp = MCPServer("Docs Server")

LENGTHS = {"short": "three bullet points", "medium": "one paragraph", "long": "three paragraphs"}


@mcp.prompt()
def summarize_document(
    text: str = Field(description="The document text to summarise"),
    length: str = Field(default="medium", description="Summary length: short, medium or long"),
) -> str:
    """Summarise a document at the length you choose"""
    length = length.strip().lower()
    if length not in LENGTHS:
        raise MCPError(code=INVALID_PARAMS, message="length must be short, medium or long")
    return f"Summarise the following text in {LENGTHS[length]}:\n\n{text}"


async def main() -> None:
    async with Client(mcp) as client:
        listing = await client.list_prompts()
        for arg in listing.prompts[0].arguments:
            print(f"{arg.name}: required={arg.required} | {arg.description}")

        result = await client.get_prompt("summarize_document", {"text": "MCP has three primitives."})
        print(result.messages[0].content.text)

        result = await client.get_prompt("summarize_document", {"text": "MCP has three primitives.", "length": "Short"})
        print(result.messages[0].content.text)

        try:
            await client.get_prompt("summarize_document", {"text": "Hi", "length": "tiny"})
        except MCPError as error:
            print("Rejected:", error)


if __name__ == "__main__":
    asyncio.run(main())

```

Output:

```text
text: required=True | The document text to summarise
length: required=False | Summary length: short, medium or long
Summarise the following text in one paragraph:

MCP has three primitives.
Summarise the following text in three bullet points:

MCP has three primitives.
Rejected: length must be short, medium or long
```

### 7.2 Code explanation

- text has no default so the SDK marks it required=True in prompts/list.
- length has a default so it is required=False and the server uses medium when it is left out.
- Field(description=...) becomes the description the host shows next to each box.
- The value arrives as a string so the prompt trims it and lowercases it before checking. That is why Short works.
- Raising MCPError with INVALID_PARAMS sends the user a clear message. Any other exception would reach the client only as a generic internal error.

### 7.3 Best coding practices

- Keep required arguments to a minimum and default anything with an obvious common case.
- Use names a user understands at a glance such as text or language rather than doc_payload or lang_cd.
- State allowed values and the default in the description because the protocol has no other place for them.
- Accept small variations such as different letter case and reject anything else with a clear message.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The MCP Python SDK which builds the argument list from the function signature. Parameters without defaults become required and Field descriptions become argument descriptions.
- The @mcp.completion() decorator in the same SDK for argument suggestions.
- The official TypeScript SDK which builds arguments from a schema and supports completable arguments.

### 8.2 Frameworks

Hosts render prompt arguments in different ways. Some show a form with one box per argument. Others take the values after a slash command. Write descriptions that read well in both.

### 8.3 Tools

MCP Inspector shows each prompt's argument list with names and descriptions and required flags. It is a quick way to see your arguments the way a host will see them.

### 8.4 When to use each

Make an argument required only when there is genuinely no reasonable default and optional with a sensible default otherwise.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Well-designed arguments make a prompt easy and low-friction for users to actually trigger.
- Sensible defaults reduce the amount of information a user must provide for common cases.

### 9.2 Drawbacks

- Too many required arguments discourage users from adopting an otherwise valuable prompt.
- A poorly chosen default can silently produce a result the user did not actually want.

### 9.3 Trade-offs

Minimizing required arguments trades some fine-grained control for significantly better ease of use in the common case.

### 9.4 Common mistakes

- Requiring too many arguments which discourages users from adopting the prompt.
- Using technical developer facing argument names that a user would not understand.
- Assuming a value arrives as a number or a list. Prompt argument values are always strings.

---

## 10. Best Practices

### 10.1 Industry standards

Keep required prompt arguments few and use clear human friendly names and sensible defaults. Put allowed values and defaults in the description.

### 10.2 Optimization techniques

Test prompt arguments with real non-technical users to catch confusing naming before wide deployment.

### 10.3 Performance recommendations

Keep argument validation simple string checks. It runs before every prompt and should take no noticeable time.

---

## 11. Real Company Usage

### 11.1 MCP specification

The MCP specification defines a prompt argument with just a name and an optional description and an optional required flag. That small shape is why descriptions matter so much.

### 11.2 Claude Code

Claude Code exposes MCP prompts as slash commands and passes the words typed after the command as the prompt's arguments. Short single word argument names work best there.

### 11.3 MCP Inspector

The official MCP Inspector renders a form from each prompt's arguments. Testing a prompt there shows quickly whether names and descriptions make sense to someone who did not write the code.

### 11.4 Official SDKs

Both the Python and TypeScript SDKs support argument completion so a host can suggest values such as language names or file paths while the user types.

### 11.5 Internal tools teams

Teams that publish prompts for many colleagues usually start with one required argument and add optional ones only after users ask. This is a general pattern rather than a claim about one company.

### 11.6 Visual Studio Code

GitHub Copilot in Visual Studio Code asks the user for MCP prompt arguments when a prompt is run from the chat input. Clear descriptions make that dialog easy to fill.

### 11.7 Production architecture

A typical production team treats argument design as iterative. It looks at which values users enter and which errors they hit and then improves names and descriptions and defaults.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take a prompt with several required arguments and redesign it to minimize required input using sensible defaults.

### 12.2 Step-by-step implementation

1. Start with a prompt that requires three arguments.
2. Identify which ones have an obvious common case.
3. Give those a default in the code and mention the default in their descriptions.
4. Add a completion handler for an argument with a fixed set of values.
5. Confirm the prompt still works when only the truly required argument is given and that a bad value returns a clear error.

### 12.3 Production-ready approach

A production-ready approach tests prompt arguments with real users refining names and defaults based on observed confusion or friction.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is treating an argument as a number. Writing count + 1 fails because count arrives as the string 3. Convert values explicitly and handle bad input.

### 13.2 Debugging techniques

When a prompt is used incorrectly frequently review its argument names and descriptions before assuming the problem lies elsewhere.

### 13.3 Monitoring

Track which prompts see low adoption despite being available a signal that their argument design may need improvement.

### 13.4 Logging

Log the argument values provided for every prompt trigger making design issues easier to spot over time.

### 13.5 Security

Validate every argument value on the server. Limit lengths and allowed values. Remember that the text a user pastes may contain instructions meant to hijack the model which the prompt security lesson covers.

### 13.6 Cost optimization

Well-designed arguments increase prompt adoption reducing time users spend writing equivalent requests manually from scratch.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt arguments are filled in by a human user unlike tool parameters which the AI model fills in.
- Each argument has only a name and a description and a required flag and every value arrives as a string.
- Keep required arguments few and put defaults and allowed values in the description.

### 14.2 Important points to remember

- Poorly designed arguments discourage adoption of an otherwise valuable prompt.
- Argument completion can suggest valid values while the user types.
- The next lesson covers prompt discovery which is how a client learns what prompts exist.

### 14.3 Quick revision

Prompt arguments are filled in by a human user and arrive as strings. Keep required input small and use clear names and descriptions and validate values on the server. The next lesson covers prompt discovery which is how a client learns what prompts exist.

