# Step-by-Step Prompting

*AI Engineer › Prompting & APIs › Advanced Prompting Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/step-by-step-prompting

The previous lesson covered plan and solve prompting a full planning phase before execution. This lesson covers step-by-step prompting a lighter-weight version of that same idea: simply asking for a response as a clear ordered sequence of steps.

![A task with an implied sequence given explicit numbered steps requested resulting in a response following a clear ordered sequence](../images/step-by-step-prompting/1785880115468-682965893.png)

*This is exactly what step-by-step prompting does: turning an implied sequence into an explicit clearly ordered set of steps in the response.*

---

## 1. Introduction

### 1.1 What is it?

Step-by-step prompting means asking a model to work through or present a task as a clear numbered sequence of steps. It does not need a separate planning phase like plan and solve. You either ask for the answer as ordered steps or you give the model the steps it should follow.

### 1.2 Why does it exist?

Step-by-step prompting exists because many tasks naturally have a sequence and explicitly requesting that sequence in the response makes it far easier to read follow and verify.

### 1.3 Why should you learn it?

This is a simple low-cost technique to apply to any task with a natural order making responses more usable without the extra overhead of a full plan and solve approach.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A numbered set of assembly instructions is far easier to follow correctly than the same instructions written as one dense paragraph. Step-by-step prompting brings that same clarity to a model's response.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's troubleshooting assistant gave advice as dense paragraphs that users found hard to follow. Simply requesting numbered steps made the same information far more usable.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Plan and solve prompting covered in the previous lesson is the heavier version of this same idea. Step-by-step prompting is the lightweight version useful when a full separate planning phase is not needed.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Step-by-step prompting | Requesting a response as an explicit ordered sequence of steps |
| Sequence | The natural or logical order in which steps of a task should occur |
| Numbered response | A response formatted as an explicitly ordered list of steps |

### 3.2 Fundamental principles

Plan and solve involves a separate planning phase before any execution. Step-by-step prompting is lighter weight simply requesting an ordered sequence.

![Plan and solve involving a separate planning phase before any execution compared with step-by-step being lighter weight and just requesting an ordered sequence](../images/step-by-step-prompting/1785880117563-420204400.png)

*This comparison shows exactly where step-by-step prompting sits: a simpler lower-overhead relative of the fuller plan and solve technique.*

### 3.3 Important components

- A request for numbered or ordered output stated explicitly in the prompt.
- A task with a genuine natural sequence since forcing steps onto a non-sequential task adds no value.
- Clear individually understandable steps each covering one part of the sequence.

### 3.4 Three ways "step by step" is used

The phrase "step by step" appears in three different prompting ideas and it helps to keep them apart.

| Use | What the prompt says | What you get |
|---|---|---|
| Reasoning trigger | Let's think step by step | Better reasoning before an answer. This is zero-shot chain of thought from the first lesson of this module |
| Output format | Answer as a numbered list of steps | An answer that a reader can follow in order such as setup instructions |
| Instruction steps | Step 1 read the email. Step 2 find the order number. Step 3 write a reply | A model that follows a procedure you defined in the order you defined |

This lesson focuses on the second and third uses. OpenAI's prompt engineering guide calls the third one "specify the steps required to complete a task" and it is one of the most reliable ways to make a model follow a business process.

```text
You will receive a customer email.
Step 1: Find the order number in the email. If there is none, reply only with ASK_FOR_ORDER_NUMBER.
Step 2: Decide if the customer wants a refund, a replacement or information.
Step 3: Write a reply of at most 80 words that confirms what will happen next.

Email: """{email}"""
```

Each step is a single action. The first step has a clear rule for the failure case. The last step carries the length constraint. Breaking the process down like this means the model is less likely to skip a check such as finding the order number.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify a task with a natural order.
> - Ask for the response as numbered steps.
> - The model produces each step in sequence.
> - The response is easy to follow and verify in order.

### 4.2 Internal processing

When you ask for numbered output the model writes "1." and then the first action. Each new number it writes acts as a small cue that a new separate action should follow. That is why numbered answers tend to be split into clean single actions while a paragraph answer often mixes two or three actions in one sentence. When you list the steps in the prompt yourself the model reads them as an ordered checklist and its output usually follows the same order.

![Identifying a task with a natural order asking for numbered steps model producing each step in sequence response easy to follow and verify in order](../images/step-by-step-prompting/1785880119279-121449930.png)

*This flow is exactly the simple direct process behind step-by-step prompting well suited to any task with a genuine sequence.*

### 4.3 Data flow

Step-by-step prompting helps most for instructions or procedures tutorials and how-to content and any task with a natural sequence. In an application the response often flows on to code. A parser turns the numbered lines into a list. The list is then shown as a checklist in the user interface or stored so a support agent can tick off each step.

![Tasks where step-by-step prompting helps most including instructions or procedures tutorials and how-to content and any task with a natural sequence](../images/step-by-step-prompting/1785880121451-34859358.png)

*Recognizing these situations is exactly what tells you when a simple ordered-steps request will meaningfully improve a response.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing an ordered followable response requests numbered sequential steps in the prompt. The model generates each step in logical order and a user or system follows the steps in sequence.

![An application needing an ordered followable response prompt requesting numbered sequential steps model generating each step in logical order user or system following the steps in sequence](../images/step-by-step-prompting/1785880123823-748205383.png)

*This end-to-end view is exactly how step-by-step prompting fits into a real request needing a genuinely followable ordered response.*

### 5.2 Component interaction

- The next lesson covers least-to-most prompting breaking a problem into easier sub-problems first.
- This connects directly to plan and solve prompting covered in the previous lesson as its simpler lighter-weight relative.
- It also connects to output format covered in an earlier module since requesting numbered steps is a specific kind of format request.

### 5.3 Scalability considerations

Step-by-step prompting adds only a small fixed amount of extra instruction text keeping its cost impact minimal even at high request volumes.

### 5.4 Where it fits in production

Production systems generating instructions tutorials or troubleshooting guidance commonly apply step-by-step prompting as a default for readability.

---

## 6. Examples

### 6.1 Beginner example

Asking "Explain how to reset a forgotten UPI PIN step by step" instead of "Explain how to reset a forgotten UPI PIN". The first prompt returns five short numbered actions a user can follow on their phone. The second often returns a paragraph that mixes the steps together.

### 6.2 Intermediate example

Giving a support model a three step procedure in the prompt as shown in section 3.4. The model finds the order number first and asks for it when it is missing instead of writing a reply with made up order details.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer-facing help assistant always requests numbered steps for troubleshooting guidance noticeably improving how easily customers can follow and complete the suggested fix.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below builds a prompt that asks for a strictly formatted numbered list. It then parses a sample response that mixes three numbering styles because real models sometimes do that. The parser still extracts every step and checks that the numbering runs 1 2 3 without gaps.

```python
import re

STEP_LINE = re.compile(r"^\s*(?:Step\s+)?(\d+)\s*[.):]\s*(.+)$", re.IGNORECASE)


def build_step_by_step_prompt(task, max_steps=6):
    return (
        f"{task}\n\n"
        f"Answer as a numbered list of at most {max_steps} steps.\n"
        "Write each step on its own line in the form '1. <one action>'.\n"
        "Do not add any text before or after the list."
    )


def parse_steps(response):
    steps = []
    for line in response.splitlines():
        match = STEP_LINE.match(line)
        if match:
            steps.append((int(match.group(1)), match.group(2).strip()))
    return steps


def check_numbering(steps):
    numbers = [n for n, _ in steps]
    expected = list(range(1, len(steps) + 1))
    return numbers == expected


if __name__ == "__main__":
    print(build_step_by_step_prompt("Explain how to reset a forgotten UPI PIN in a payments app."))
    print()

    response = """1. Open the payments app and go to your bank account settings.
2) Tap Forgot UPI PIN.
Step 3: Enter the last 6 digits of your debit card and its expiry date.
4. Enter the OTP sent to your registered mobile number.
5. Set and confirm a new UPI PIN."""

    steps = parse_steps(response)
    for number, text in steps:
        print(number, "->", text)
    print("Numbering in order:", check_numbering(steps))

```

Running it prints the following output.

```text
Explain how to reset a forgotten UPI PIN in a payments app.

Answer as a numbered list of at most 6 steps.
Write each step on its own line in the form '1. <one action>'.
Do not add any text before or after the list.

1 -> Open the payments app and go to your bank account settings.
2 -> Tap Forgot UPI PIN.
3 -> Enter the last 6 digits of your debit card and its expiry date.
4 -> Enter the OTP sent to your registered mobile number.
5 -> Set and confirm a new UPI PIN.
Numbering in order: True
```

### 7.2 Code explanation

- build_step_by_step_prompt asks for a numbered list with a maximum length a fixed line format and no extra text. A precise format request makes parsing far more reliable.
- STEP_LINE is a regular expression that accepts "1." "2)" and "Step 3:" so small format slips do not break the parser.
- parse_steps returns a list of (number, text) pairs and ignores any line that is not a step.
- check_numbering confirms the steps are numbered 1 to n with no gaps or repeats which catches a missing or duplicated step.

### 7.3 Best coding practices

- Only request steps for tasks with a genuine natural sequence since forcing it elsewhere adds no value.
- Parse numbered steps programmatically when the response needs to be processed rather than just displayed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Markdown renderers such as markdown-it or react-markdown for showing numbered steps cleanly in a web interface.
- Pydantic with structured outputs when you want steps returned as a JSON list of strings instead of parsing text. Structured outputs get their own lesson later in this category.

### 8.2 Frameworks

LangChain prompt templates let you store the step instructions once and fill in the task or email for each request.

### 8.3 Tools

Prompt playgrounds let you quickly compare a plain response against a step-by-step version for the same instructional task.

### 8.4 When to use each

Use step-by-step prompting for any task with a natural sequence. Use full plan and solve prompting when a separate verifiable planning phase genuinely adds value.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Step-by-step responses are far easier for a reader to follow and verify than a dense paragraph.
- This technique adds minimal extra cost compared to a full plan and solve approach.

### 9.2 Drawbacks

- Forcing steps onto a task with no genuine sequence can feel artificial and unhelpful.
- A model can still occasionally produce steps out of the correct logical order.

### 9.3 Trade-offs

Step-by-step prompting trades a small amount of extra formatting instruction for meaningfully better readability on genuinely sequential tasks.

### 9.4 Common mistakes

- Requesting numbered steps for a task that does not actually have a meaningful sequence.
- Not verifying that the generated steps are actually in the correct logical order for complex procedures.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice requests step-by-step output as a default for any instructional procedural or tutorial-style content.

### 10.2 Optimization techniques

Ask for concise individual steps avoiding steps that themselves become overly long or contain multiple sub-actions.

### 10.3 Performance recommendations

Test whether step-by-step formatting actually improves usability for your specific task and audience before applying it as a default.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini prompting guide recommends breaking complex tasks into simpler components and giving the model clear ordered instructions.

### 11.2 OpenAI

OpenAI's prompt engineering guide lists "specify the steps required to complete a task" as a tactic and shows a prompt where the model must follow Step 1 and Step 2 in order.

### 11.3 Meta

Meta's Llama prompting guide shows explicit step lists inside prompts as a way to make the model follow a procedure.

### 11.4 Anthropic

Anthropic's prompting documentation recommends giving Claude instructions as numbered lists or bullet points so that it follows them in the order and manner you want.

### 11.5 Amazon

Amazon Bedrock prompt engineering guidance recommends breaking complex instructions into clear sequential steps.

### 11.6 Microsoft

Microsoft's Azure OpenAI guidance recommends breaking a task down into steps when the model must follow a procedure.

### 11.7 Production architecture

A typical production architecture requests step-by-step output by default for any instructional or procedural content generation.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small instructional content generator that requests step-by-step output and parses the individual steps programmatically.

### 12.2 Step-by-step implementation

1. Pick an instructional task with a natural sequence.
2. Write a step-by-step prompt for it.
3. Simulate or generate a numbered response.
4. Write parsing logic extracting individual steps from the response.

### 12.3 Production-ready approach

A production-ready approach requests step-by-step output for sequential tasks parses steps reliably and verifies logical ordering where it matters.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is parsing logic breaking because a response occasionally uses a different numbering or formatting style than expected.

### 13.2 Debugging techniques

When parsing fails check whether the prompt clearly specifies the exact expected numbering or formatting style for steps.

### 13.3 Monitoring

Monitor how consistently responses actually come back in the requested step-by-step format over time.

### 13.4 Logging

Log both the raw response and the parsed steps making formatting issues easy to diagnose after the fact.

### 13.5 Security

Validate that step-by-step instructions generated for a sensitive procedure do not omit an important safety or verification step.

### 13.6 Cost optimization

Step-by-step formatting adds minimal extra tokens compared to the readability benefit it provides making it a cost-efficient default for sequential tasks.

---

## 14. Summary

### 14.1 Key takeaways

- Step-by-step prompting requests a response as a clear ordered sequence of steps.
- It is a lighter-weight relative of plan and solve prompting well suited to naturally sequential tasks.
- It meaningfully improves readability and followability at minimal extra cost.

### 14.2 Important points to remember

- Only apply step-by-step formatting to tasks with a genuine natural sequence.
- Verify logical ordering for complex or safety-relevant procedures.
- The next lesson covers least-to-most prompting breaking a problem into easier sub-problems first.

### 14.3 Quick revision

Step-by-step prompting requests a response as a clear ordered sequence of steps a lighter-weight way to improve readability on naturally sequential tasks. The next lesson covers least-to-most prompting breaking a problem into easier sub-problems first.

