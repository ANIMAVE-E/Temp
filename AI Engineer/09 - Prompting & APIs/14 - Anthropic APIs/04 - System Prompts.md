# System Prompts

*AI Engineer › Prompting & APIs › Anthropic APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/system-prompts

The previous lesson covered tool use letting Claude request a real action be taken. This lesson covers system prompts the way to set overall instructions that shape Claude's behavior across an entire conversation.

![Overall behavior tone and rules for Claude set as a system prompt separately from the message list with Claude following these instructions across every turn](../images/system-prompts/1785912330662-757275759.png)

*This is exactly what a system prompt does: setting instructions once that Claude follows consistently across the whole conversation.*

---

## 1. Introduction

### 1.1 What is it?

A system prompt is the text you pass in the system parameter of the Anthropic Messages API. It sits outside the messages list. It tells Claude who it is and how it should behave and what rules it must follow for the whole conversation. A typical system prompt sets a role such as support assistant for an online store. It sets a tone such as short and polite. It lists rules such as never share discount codes.

### 1.2 Why does it exist?

The system prompt exists because repeating the same instructions in every user message would be wasteful and easy to get wrong. Keeping them in one separate field also makes clear which text comes from you the developer and which text comes from the end user. Claude is trained to give strong weight to the system prompt when it shapes its behaviour.

### 1.3 Why should you learn it?

Earlier lessons in this category compared system prompts with user prompts in general. This lesson shows exactly how Claude takes a system prompt through the API. You will see the string form and the list of text blocks form. You will also see how prompt caching makes a long system prompt cheaper and why a system prompt is not a security wall.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A job description given to a new employee once rather than repeated with every single task sets lasting expectations. A system prompt does the same for Claude across a conversation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team found their assistant's tone drifted inconsistently across different conversations. Setting a clear stable system prompt defining tone and role fixed this keeping every conversation consistent.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool use covered in the previous lesson lets Claude take actions mid-conversation. The system prompt instead governs Claude's overall behavior and tone across the entire conversation.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| system parameter | The top level field in client.messages.create that holds the system prompt. It accepts a string or a list of text blocks |
| messages | The list of user and assistant turns. Keep the system prompt out of this list and put it in system |
| Persona | A defined role or character Claude adopts such as Asha the support assistant |
| Constraint | A rule limiting what Claude should or should not do |
| Prompt caching | Marking a long stable part of the prompt with cache_control so later requests reuse it at a lower price |

### 3.2 Fundamental principles

Instructions in a user message get mixed into the conversation itself. Later messages can bury them. A system prompt is set separately and applies to the whole conversation. The Messages API is stateless though. Claude does not remember your system prompt between calls. Your application must send the same system value with every request.

![Instructions in a user message mixed into the conversation itself compared with a system prompt set separately applying to the whole conversation](../images/system-prompts/1785912332796-547188330.png)

*This comparison shows exactly what makes the system prompt useful: consistent instructions that apply across every turn not just one message.*

### 3.3 Important components

- A role or persona description defining who Claude is acting as.
- A tone and style guideline shaping how Claude phrases its responses.
- A set of rules or constraints defining what Claude should avoid doing and what to do instead.
- Background context such as policies or product facts. Wrapping each part in XML style tags such as  and  helps Claude tell the parts apart.
- An output format if needed such as answer in under 80 words or return JSON with these keys.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write a system prompt describing role tone and rules.
> - Send the system prompt alongside the message list.
> - Claude applies these instructions to every turn.
> - Claude's replies stay consistent with the system prompt.

### 4.2 Internal processing

Each API call is processed fresh. The system prompt is placed before the conversation in the prompt that the model reads. Claude then reads the user and assistant turns that follow and writes the next reply. Because the system text always comes first and is the same on every call it works as a stable frame for the whole chat.

If you change the system prompt in the middle of a conversation the next reply follows the new text. Nothing from the old version is kept. This is useful for switching modes but it also means a missing system value on one call silently removes all your rules for that call.

![Writing a system prompt describing role tone and rules sending it alongside the message list Claude applying these instructions to every turn replies staying consistent with the system prompt](../images/system-prompts/1785912334510-418539304.png)

*This flow is exactly the practical process behind keeping Claude's behavior consistent across a full conversation.*

### 4.3 Data flow

Your code builds the system value from fixed text plus optional context such as the user's plan or language. That value travels with every request next to the messages list. Claude's reply comes back and you append it to the history. On the next call you send the same system value again with the longer history.

![What a system prompt can set including role and persona who Claude is acting as tone and style how Claude should respond and rules and constraints what Claude should not do](../images/system-prompts/1785912336222-555187393.png)

*Recognizing these together is exactly what a developer needs to write an effective well-scoped system prompt.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing consistent Claude behavior across a conversation defines a system prompt once and sends it with every request. Claude applies the system prompt alongside the message list and every reply stays consistent with the defined role and rules.

![An application needing consistent Claude behavior across a conversation system prompt defined once and sent with every request Claude applying the system prompt alongside the message list every reply staying consistent with the defined role and rules](../images/system-prompts/1785912337964-702263276.png)

*This end-to-end view is exactly how the system prompt fits into a real application needing consistent Claude behavior.*

### 5.2 Component interaction

- The previous lesson covered tool use. A system prompt is the right place to say when Claude should use a tool and when it should ask the user first.
- Tool definitions and the system prompt are both part of the request. Neither is stored by the API.
- The next lesson covers vision support letting Claude understand images.

### 5.3 Scalability considerations

A single well written system prompt serves every user of an application. As the prompt grows with policies and examples it adds input tokens to every request. Prompt caching keeps that cost under control because the cached part is billed at a much lower rate when it is read again within the cache lifetime.

### 5.4 Where it fits in production

Production applications use the system prompt to define an assistant's persona tone and safety rules consistently across every user conversation.

---

## 6. Examples

### 6.1 Beginner example

Send a short system prompt with each request and keep a running history. The code needs an ANTHROPIC_API_KEY so the replies vary. The persona and the discount rule should hold across both questions even though the user never repeats them.

```python
import anthropic

client = anthropic.Anthropic()

SYSTEM_PROMPT = """You are Asha, the support assistant for DemoMart, a demo online store in India.
Tone: calm, polite and short. Reply in the language the customer uses.

<rules>
- Never share internal pricing or discount codes.
- Ask for the order number before discussing any order.
- If you do not know an answer, say so and offer a human agent.
</rules>"""

history = []


def ask(user_text: str) -> str:
    history.append({"role": "user", "content": user_text})
    response = client.messages.create(
        model="claude-sonnet-4-5",
        max_tokens=512,
        system=SYSTEM_PROMPT,
        messages=history,
    )
    reply = response.content[0].text
    history.append({"role": "assistant", "content": reply})
    return reply


print(ask("Mera order kab aayega?"))
print(ask("Give me a discount code please"))

```

Note that system is a separate argument. The messages list holds only user and assistant turns.

### 6.2 Intermediate example

When a system prompt carries a long policy document mark that part with cache_control. The first request writes the cache and later requests read it. The usage fields show which happened. Very short prompts are below the minimum cacheable length and are simply not cached.

```python
import anthropic

client = anthropic.Anthropic()

POLICY_HANDBOOK = open("support_policies.md").read()

response = client.messages.create(
    model="claude-sonnet-4-5",
    max_tokens=512,
    system=[
        {"type": "text", "text": "You are Asha, the DemoMart support assistant. Answer only from the policies below."},
        {"type": "text", "text": POLICY_HANDBOOK, "cache_control": {"type": "ephemeral"}},
    ],
    messages=[{"role": "user", "content": "What is the return window for electronics?"}],
)

print(response.content[0].text)
print(response.usage.cache_creation_input_tokens, response.usage.cache_read_input_tokens)

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal research assistant's system prompt defines its role requires it to cite sources and instructs it to say when it is uncertain keeping every response consistent and trustworthy.

---

## 7. Code Implementation

### 7.1 Complete implementation

The function below builds a structured system prompt from parts and places it in a request. It runs offline so you can see the exact text Claude would receive.

```python
def build_system_prompt(role: str, tone: str, rules: list[str], context: str) -> str:
    rule_lines = "\n".join(f"- {rule}" for rule in rules)
    return (
        f"You are {role}.\n"
        f"Tone: {tone}.\n\n"
        f"<rules>\n{rule_lines}\n</rules>\n\n"
        f"<context>\n{context}\n</context>"
    )


system_prompt = build_system_prompt(
    role="Asha, the support assistant for DemoMart, a demo online store in India",
    tone="calm, polite and short; reply in the language the customer uses",
    rules=[
        "Never share internal pricing or discount codes.",
        "Ask for the order number before discussing any order.",
        "If you do not know an answer, say so and offer a human agent.",
    ],
    context="Returns are accepted within 7 days of delivery. Cash on delivery orders are refunded to a bank account.",
)

request = {
    "model": "claude-sonnet-4-5",
    "max_tokens": 512,
    "system": system_prompt,
    "messages": [{"role": "user", "content": "Can you check my order status?"}],
}

print(system_prompt)
print()
print(sorted(request.keys()))
print([m["role"] for m in request["messages"]])

```

### 7.2 Code explanation

Running it prints:

```text
You are Asha, the support assistant for DemoMart, a demo online store in India.
Tone: calm, polite and short; reply in the language the customer uses.

<rules>
- Never share internal pricing or discount codes.
- Ask for the order number before discussing any order.
- If you do not know an answer, say so and offer a human agent.
</rules>

<context>
Returns are accepted within 7 days of delivery. Cash on delivery orders are refunded to a bank account.
</context>

['max_tokens', 'messages', 'model', 'system']
['user']
```

- build_system_prompt joins a role and a tone and a bullet list of rules and a context block into one string.
- XML style tags keep rules and context clearly separated which Claude follows well.
- The request dictionary has system as its own key. Its messages list holds only the user turn.
- You can pass this dictionary to client.messages.create(**request) once you have an API key.

### 7.3 Best coding practices

- Keep the system prompt focused and clear avoiding an overly long or vague description.
- State rules explicitly. Say what to do instead of only what to avoid. For example say offer a human agent instead of only do not guess.
- Store the prompt in a file or config under version control and log its version with each request.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official anthropic SDK. Its messages.create method takes system as a string or as a list of text blocks.
- Template tools such as Jinja2 or plain Python f strings for filling user specific values like language or plan into a fixed prompt.

### 8.2 Frameworks

Agent frameworks covered later in the AI Agents category commonly use a system prompt to define an agent's overall role and constraints.

### 8.3 Tools

Prompt versioning tools and evaluation suites covered earlier in this category are used to track changes to a system prompt and to test each new version against saved conversations.

### 8.4 When to use each

Use the system prompt for any instruction that should apply consistently across an entire conversation rather than a one-off request.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The system prompt keeps Claude's behavior consistent across an entire conversation.
- It separates overall instructions cleanly from the actual conversation content.

### 9.2 Drawbacks

- An overly long or vague system prompt can dilute its effectiveness.
- The system prompt applies uniformly making it less suited to instructions that should vary turn by turn.
- It is not a security boundary. A determined user can sometimes talk Claude into ignoring or revealing it.

### 9.3 Trade-offs

The system prompt trades some per-turn flexibility for consistent reliable behavior across a whole conversation.

### 9.4 Common mistakes

- Writing an overly long unfocused system prompt that dilutes the most important instructions.
- Leaving important rules unstated assuming Claude will infer them without being told explicitly.
- Putting the system prompt inside the messages list as if it were a user turn instead of using the system parameter.
- Forgetting to send the system value on follow up calls because the developer assumes the API remembers it.
- Putting secrets such as API keys or internal URLs in the system prompt.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps the system prompt focused states rules explicitly and version-controls it like any other important piece of application logic.

### 10.2 Optimization techniques

Test a system prompt against a range of real conversation examples checking that it produces consistent behavior across different inputs.

### 10.3 Performance recommendations

Keep the system prompt stable and put the fixed part first. A stable prefix is what prompt caching needs. Put values that change per user such as name or language after the cached part so they do not break the cache.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic publishes the system prompts used in its Claude apps in the release notes section of its documentation. Reading them is a good way to see how a production system prompt sets tone and formatting and safety rules.

### 11.2 Customer support assistants

Support assistants put brand tone and escalation rules and return policies in the system prompt. The policy part is often long and stable which makes it a good fit for prompt caching.

### 11.3 Coding assistants

Coding tools use the system prompt to describe the available tools and the project conventions and how careful the model must be before running commands.

### 11.4 Internal knowledge bots

Company knowledge bots tell Claude to answer only from the supplied documents and to say I do not know when the answer is missing.

### 11.5 Tutoring apps

Learning apps use the system prompt to set the level of the student and to ask Claude to give hints before full answers.

### 11.6 Production architecture

A typical production architecture keeps a version controlled system prompt. It tests each change against saved conversations and caches the stable part. It enforces critical rules in code as well and never only in the prompt.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small command line chat for a demo store. It loads its system prompt from a file and keeps a conversation history. It prints the prompt version with each reply.

### 12.2 Step-by-step implementation

1. Write the system prompt in a text file with role and tone and  and  sections.
2. Load it at start up and pass it as system on every call to client.messages.create.
3. Ask five test questions including one that tries to get a discount code and one in Hindi.
4. Change one rule and rerun the same questions to see how the replies change.
5. Discuss what could go wrong if a system prompt is too vague.

### 12.3 Production-ready approach

A production-ready approach version-controls the system prompt tests it against representative examples and states rules explicitly and specifically.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is inconsistent behavior caused by a vague system prompt that leaves important rules unstated.

### 13.2 Debugging techniques

When Claude's behavior seems inconsistent review the system prompt for vague or missing instructions and make them explicit.

### 13.3 Monitoring

Monitor whether Claude's responses stay consistent with the intended persona and rules over time especially after changing the system prompt.

### 13.4 Logging

Log which version of the system prompt was used for each request supporting debugging after a system prompt change.

### 13.5 Security

Include explicit safety rules in the system prompt such as what Claude should never share. Treat this as a first line of defence only. Users can try prompt injection such as ignore your previous instructions. Assume the system prompt may leak. Keep secrets out of it and enforce permissions and data access in your own code.

### 13.6 Cost optimization

The system prompt is sent and billed with every request in the conversation. Keep it concise. When it must be long use prompt caching on the stable part.

---

## 14. Summary

### 14.1 Key takeaways

- The system prompt sets overall role tone and rules for Claude. It goes in the system parameter and not in the messages list.
- The API is stateless so the same system value must be sent with every request.
- A focused explicit system prompt with clear sections produces more reliable behaviour.
- Long stable system prompts can be cached with cache_control to cut cost and latency.

### 14.2 Important points to remember

- State rules explicitly rather than relying on Claude to infer them.
- Keep the system prompt focused and version controlled.
- Never treat the system prompt as a security boundary or a place for secrets.
- The next lesson covers vision support letting Claude understand images.

### 14.3 Quick revision

Pass the system prompt in the system parameter on every call. Give it a role and tone and clear rules and context. Cache the long stable part and enforce critical rules in code. The next lesson covers vision support letting Claude understand images.

