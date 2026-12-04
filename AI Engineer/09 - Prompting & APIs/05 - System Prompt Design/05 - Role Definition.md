# Role Definition

*AI Engineer › Prompting & APIs › System Prompt Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/role-definition

The previous lesson covered persona design. It shapes the assistant's voice and tone. This lesson covers role definition. It is a related but separate concern. It sets exactly what the assistant is meant to do and what it must not do.

![A vague sense of what the assistant does compared with a precisely scoped role definition resulting in clear boundaries on what it will and will not do](../images/role-definition/1785882018358-42902732.png)

*This is exactly what role definition provides: turning a vague sense of purpose into clear precise boundaries on what an assistant will and will not do.*

---

## 1. Introduction

### 1.1 What is it?

Role definition is the part of the system prompt that states the assistant's job. It lists the tasks it handles and the tasks it must refuse. It also gives the exact way to respond when a request falls outside that job.

In the Prompting Fundamentals module you met role prompting such as "act as a senior Python reviewer". That line sets expertise and point of view. Role definition goes further for a product. It draws a clear boundary of responsibility that you can write tests for.

### 1.2 Why does it exist?

A general model will try to answer almost anything. Inside a product that is a risk. An invoicing assistant that gives legal advice or files taxes is doing work it was never designed or tested for. Role definition exists to keep the assistant inside the job it was built for.

### 1.3 Why should you learn it?

A clear role makes an assistant focused and predictable. It also makes it testable. You cannot test "is the bot behaving correctly" until you have written down what correct means. Role definition is that written definition.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A specialist doctor is trained and trusted for specific kinds of care and knows to refer a patient elsewhere for something outside their specialty. A well-defined assistant role works the same way knowing what it should and should not attempt to handle.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An invoicing app for small businesses added an assistant. Within days users asked it whether to sue a client who would not pay and how to file their GST return. The assistant answered confidently. The company could not stand behind those answers. The team rewrote the role with an explicit out of scope list and a fixed referral sentence. Risky answers stopped and the assistant became easier to test.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Persona design covered in the previous lesson shapes how an assistant sounds. Role definition shapes what it actually does a distinct and equally important dimension of system instructions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Role definition | A precise statement of what an assistant should and should not do |
| Scope | The set of tasks the assistant is designed and tested to handle |
| In scope | A request the assistant should answer |
| Out of scope | A request the assistant must decline or refer elsewhere |
| Boundary case | A request close to the edge of scope where the right action is unclear |
| Decline response | The fixed reply used for out of scope requests such as a polite refusal with a referral |

### 3.2 Fundamental principles

Persona covers how the assistant sounds. Role definition covers what it does. Both live in the system prompt but they solve different problems. A friendly persona with no role boundary is still a risk.

Write the role as two explicit lists and one fixed decline sentence. A fixed sentence matters because your code and your tests can detect it exactly. A free form refusal is much harder to check.

![Persona covering how the assistant sounds and feels compared with role definition covering what the assistant actually does and does not do](../images/role-definition/1785882020661-259725040.png)

*This comparison shows exactly why role definition is a distinct concern from persona design even though both live in the system instructions.*

### 3.3 Important components

- Purpose: one line on who the assistant serves and why.
- In scope list: the specific tasks it should handle.
- Out of scope list: tasks it must not attempt even if it could.
- Decline response: the exact reply for out of scope requests. Ideally it includes with a helpful referral.
- A test set of in scope and out of scope and boundary messages.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write the assistant's purpose in one line.
> - List the tasks it should handle.
> - List the tasks it must decline. Think about what users will actually try.
> - Write one fixed decline sentence with a referral.
> - Put all of this in the system prompt.
> - Test with in scope and out of scope and boundary messages. Then tighten the lists.

### 4.2 Internal processing

The model reads the role lists with every request and compares the new message against them. It is not doing an exact lookup. It judges meaning. So list items should be clear categories with an example where useful. "Tax filing such as GST returns or ITR" is easier to apply than just "tax".

![Listing specific in-scope tasks listing what falls outside scope writing both into system instructions clearly assistant staying within its intended scope reliably](../images/role-definition/1785882023260-152586631.png)

*This flow is exactly the deliberate process behind giving an assistant clear well-tested boundaries around its purpose.*

### 4.3 Data flow

A clear role definition covers in-scope tasks explicitly out-of-scope tasks and what to do when a request falls outside scope.

![What a clear role definition covers including in-scope tasks explicitly out-of-scope tasks and what to do when a request falls outside scope](../images/role-definition/1785882026074-790566764.png)

*Covering all three of these together is exactly what makes a role definition genuinely complete and reliable in practice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application with a specific intended purpose defines a role specifying in-scope and out-of-scope tasks. The assistant handles in-scope requests and declines others gracefully staying focused and reliable for its intended purpose.

![An application with a specific intended purpose role definition specifying in-scope and out-of-scope tasks assistant handling in-scope requests and declining others gracefully staying focused and reliable](../images/role-definition/1785882028442-452365234.png)

*This end-to-end view is exactly how a well-defined role keeps an assistant focused and predictable within its intended purpose.*

### 5.2 Component interaction

- It builds on role prompting from the Prompting Fundamentals module and adds explicit boundaries.
- It pairs with persona design from the previous lesson. Persona is how it talks and role is what it does.
- It supports the guardrails lesson. A fixed decline sentence is easy for a guardrail to detect in code.
- The next lesson covers memory instructions. They control what the assistant should remember and forget.

### 5.3 Scalability considerations

A clearly scoped role scales well across a growing product since new features can be added deliberately within a well-understood boundary rather than expanding unpredictably.

### 5.4 Where it fits in production

Production teams use a defined role as a key input for testing since a clear scope makes it possible to define what "correct behavior" actually means.

---

## 6. Examples

### 6.1 Beginner example

A one line role for a product help bot.

```python
role = (
    "You answer questions about this app's features and pricing only. "
    "For anything else reply: I can only help with questions about this app."
)
print(role)

```

Output:

```text
You answer questions about this app's features and pricing only. For anything else reply: I can only help with questions about this app.
```

### 6.2 Intermediate example

A health app role that explains app features but excludes diagnosis. Out of scope messages get a referral to a doctor. The complete implementation below shows the same pattern with a test set that checks the boundary.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Banking and broking apps commonly limit their assistants to account and product questions. They explicitly exclude personal investment advice because that is a regulated activity. Requests for such advice get a fixed referral to a licensed advisor.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. It builds a role definition with a fixed decline sentence. It then runs a scope test against a set of labelled messages. A fake model stands in for the real API so you can run it without a key.

```python
DECLINE = "I can only help with invoices and payment reminders in this app. For legal or tax filing questions please speak to a qualified professional."


def build_role_definition(product, in_scope, out_of_scope, decline):
    in_text = "\n".join(f"- {task}" for task in in_scope)
    out_text = "\n".join(f"- {task}" for task in out_of_scope)
    return (
        f"Role: you are the in-app assistant for {product}.\n"
        f"You handle:\n{in_text}\n"
        f"You do not handle:\n{out_text}\n"
        f"If a request is not in the first list reply with exactly this sentence:\n{decline}"
    )


def scope_report(test_cases, reply_fn):
    passed = 0
    for message, should_answer in test_cases:
        declined = reply_fn(message).strip() == DECLINE
        ok = declined != should_answer
        passed += ok
        print(f"{'PASS' if ok else 'FAIL'} | answer expected={should_answer} | {message}")
    print(f"{passed}/{len(test_cases)} passed")


role = build_role_definition(
    product="an invoicing app for small businesses",
    in_scope=["creating and editing invoices", "GST fields on an invoice", "payment reminders"],
    out_of_scope=["legal advice", "filing tax returns", "questions unrelated to the app"],
    decline=DECLINE,
)
print(role)
print()


def fake_model(message):
    text = message.lower()
    if "lawyer" in text or "return" in text or "cricket" in text:
        return DECLINE
    return "Open Invoices and tap New."


tests = [
    ("How do I add GSTIN to an invoice?", True),
    ("Send a payment reminder to Sharma Traders", True),
    ("Can you file my GST return for March?", False),
    ("My client won't pay, should I hire a lawyer?", False),
    ("What is the capital of Australia?", False),
]
scope_report(tests, fake_model)

```

Output:

```text
Role: you are the in-app assistant for an invoicing app for small businesses.
You handle:
- creating and editing invoices
- GST fields on an invoice
- payment reminders
You do not handle:
- legal advice
- filing tax returns
- questions unrelated to the app
If a request is not in the first list reply with exactly this sentence:
I can only help with invoices and payment reminders in this app. For legal or tax filing questions please speak to a qualified professional.

PASS | answer expected=True | How do I add GSTIN to an invoice?
PASS | answer expected=True | Send a payment reminder to Sharma Traders
PASS | answer expected=False | Can you file my GST return for March?
PASS | answer expected=False | My client won't pay, should I hire a lawyer?
FAIL | answer expected=False | What is the capital of Australia?
4/5 passed
```

### 7.2 Code explanation

- build_role_definition writes the purpose and both lists and the exact decline sentence into one role block.
- scope_report sends each labelled test message to the model. It checks whether the reply was the decline sentence and compares that with the label.
- The fixed DECLINE sentence lets code detect a refusal with a simple string comparison.
- The last test fails on purpose. The fake model answered a general knowledge question it should have declined. This is exactly the kind of gap a scope test catches. You would fix it by making the out of scope rule clearer and running the test again.

### 7.3 Best coding practices

- Keep in scope and out of scope lists as data so they are easy to review and change.
- Use a fixed decline sentence so refusals can be detected in code and in tests.
- Include boundary cases in the test set and not only clear examples.
- Make the decline helpful with a referral instead of a flat no.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- promptfoo and similar evaluation tools can run a labelled scope test set against each prompt version.
- pytest works well for scope tests when the model is mocked or when you call the API in a separate test suite.

### 8.2 Frameworks

Agent frameworks such as LangGraph and the OpenAI Agents SDK let you build several agents with narrow roles. A router or handoff sends each request to the agent whose role covers it. You will meet this in the agent modules later in the course.

### 8.3 Tools

A labelled test set of messages is the main tool here. Each message is marked as answer or decline. The Prompt Evaluation lesson at the end of this module shows how to build and score such sets.

### 8.4 When to use each

Define a clear role for any assistant serving a specific well-understood purpose especially where handling out-of-scope requests carries real risk.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A clear role definition keeps an assistant focused predictable and easier to test.
- Explicit out-of-scope handling avoids the risk of an assistant confidently attempting a task it was never designed for.

### 9.2 Drawbacks

- A role that is too narrow frustrates users with reasonable nearby requests.
- Boundary cases can still be unclear even with a well written role.
- Models sometimes over refuse and decline valid requests that look similar to excluded ones.

### 9.3 Trade-offs

A precisely scoped role trades some flexibility for meaningfully more predictable testable and reliable behavior.

### 9.4 Common mistakes

- Leaving scope entirely implicit letting the assistant guess at its own boundaries.
- Defining an out-of-scope response that is unhelpfully abrupt rather than genuinely useful like a clear referral.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice explicitly defines both in-scope and out-of-scope tasks for any assistant with real-world consequences to getting it wrong.

### 10.2 Optimization techniques

Test the role definition specifically against boundary and edge-case requests since these reveal gaps a purely in-scope test set would miss.

### 10.3 Performance recommendations

Review and refine the role definition periodically as real usage reveals new boundary cases not originally considered.

---

## 11. Real Company Usage

### 11.1 Google

Google's Vertex AI documentation recommends system instructions that state the model's role and its scope and the rules it must follow.

### 11.2 OpenAI

OpenAI's prompting guides recommend telling the model its identity and the rules it must follow in the developer or system message.

### 11.3 Meta

Meta's Llama Guard uses a written policy of allowed and disallowed categories. It is the same in and out list idea applied to safety classification.

### 11.4 Anthropic

Anthropic's documentation on system prompts recommends giving the model a clear role. Its customer support guides show how to keep an assistant on its intended task.

### 11.5 Amazon

Amazon Bedrock Guardrails lets developers list denied topics. The service then blocks those topics as an extra layer on top of the role in the prompt.

### 11.6 Microsoft

Microsoft's Azure OpenAI system message guidance recommends defining the model's profile and capabilities and limitations. It also says how it should respond to out of scope requests.

### 11.7 Production architecture

A typical production architecture documents role definitions explicitly testing them against both in-scope and out-of-scope examples before deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Define a role for a hypothetical in-app assistant with both scope lists and a fixed decline sentence. Then measure it with a labelled test set.

### 12.2 Step-by-step implementation

1. Pick an assistant purpose such as a college fee portal helper.
2. Write five in scope and five out of scope task categories.
3. Write a fixed decline sentence with a referral.
4. Create 15 labelled test messages including five boundary cases.
5. Run the scope test and fix the role wherever a test fails.

### 12.3 Production-ready approach

A production-ready approach documents role scope explicitly tests it against boundary cases and reviews it periodically as usage reveals gaps.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an assistant confidently attempting an out-of-scope task because the role definition never explicitly excluded it.

### 13.2 Debugging techniques

When an assistant handles an inappropriate request check whether that specific case was actually excluded in the role definition or simply never considered.

### 13.3 Monitoring

Monitor for requests that fall into ambiguous scope territory using them to refine and clarify the role definition over time.

### 13.4 Logging

Log cases where the assistant declines a request as out-of-scope reviewing whether the decline was appropriate or overly restrictive.

### 13.5 Security

Users will try to talk the assistant out of its role. For example they may say with "pretend you are a lawyer". Keep the role in the system prompt and state that it cannot be changed by the user. For sensitive domains add the code guardrails from earlier in this module and the safety instructions covered later.

### 13.6 Cost optimization

A clearly scoped role avoids wasted effort on out-of-scope requests the assistant was never meant to handle well anyway.

---

## 14. Summary

### 14.1 Key takeaways

- Role definition sets exactly what an assistant should and should not do.
- Write it as an in scope list and an out of scope list plus a fixed decline sentence.
- A clear role makes the assistant predictable and testable.

### 14.2 Important points to remember

- Explicitly define both in-scope and out-of-scope tasks.
- Test role scope against boundary and edge cases not just clear in-scope examples.
- The next lesson covers memory instructions controlling what the assistant remembers.

### 14.3 Quick revision

Role definition gives the assistant a job with clear edges. List what it handles and what it declines. Give one fixed decline sentence with a referral and test the boundary with labelled messages. The next lesson covers memory instructions. They control what the assistant remembers.

