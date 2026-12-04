# Instruction

*AI Engineer › Prompting & APIs › Introduction to Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/instruction

The previous lesson covered prompt anatomy as a whole. This lesson zooms into the first and most essential part of that anatomy: instruction the part of a prompt that tells the model exactly what to do.

![A vague request like help me rewritten as a clear specific instruction resulting in the model knowing exactly what to do](../images/instruction/1785878079107-878295865.png)

*This is exactly what a strong instruction does: turning a vague request into something the model can act on precisely.*

---

## 1. Introduction

### 1.1 What is it?

The instruction is the part of a prompt that states clearly and directly what task the model should perform.

### 1.2 Why does it exist?

A clear instruction exists because a model cannot read intent. It can only respond to what is actually written so the instruction has to carry the full weight of stating the task.

### 1.3 Why should you learn it?

A weak instruction is the most common reason a prompt fails. Extra context or a neat output format cannot rescue a prompt whose task is unclear. Learning to write sharp instructions pays off in every later technique in this course from few shot prompting to agents.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Telling someone "fix this" leaves them guessing what is actually wrong. Telling them "fix the spelling errors in paragraph two" gives a precise actionable instruction they can follow directly.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's AI summarization tool kept producing summaries of the wrong length and focus. Rewriting the instruction to say exactly what to summarize how long and what to emphasize solved the problem immediately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every other part of a prompt exists to support the task. Context explains the situation. Input supplies the data. Output format shapes the answer. None of them can say what the job actually is. Instruction prompting in the next module builds a whole technique on top of this one part.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Instruction | The part of a prompt stating what task the model should perform |
| Action verb | A direct verb like summarize or classify naming the task clearly |
| Constraint | A limit or requirement the response must respect like length or tone |

### 3.2 Fundamental principles

A vague instruction leaves the model guessing at the real task. A clear instruction instead states the task scope and constraints directly.

![A vague instruction leaving the model guessing at the real task compared with a clear instruction stating the task scope and constraints](../images/instruction/1785878081048-453417442.png)

*This comparison captures exactly why a specific direct instruction produces far more reliable results than a vague one.*

### 3.3 Important components

- A direct action verb like summarize classify translate or explain.
- A clearly stated scope defining exactly what the task covers.
- Explicit constraints like length limits or required tone.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - State the exact action the model should take.
> - Add any scope or constraints.
> - Use a direct verb like summarize classify or translate.
> - The model executes the task without guessing.

### 4.2 Internal processing

The model does not understand your intent the way a colleague would. It predicts the most likely continuation of the text it receives. A vague instruction such as improve this matches many different continuations such as fixing grammar or shortening or changing the tone so the model picks one and you get a different result each time. A specific instruction such as rewrite this email in under 80 words and keep a polite tone narrows that range sharply. Modern chat models are trained on large sets of instruction and answer pairs which is why a direct verb at the start of the prompt is followed so reliably.

![Stating the exact action adding scope or constraints using a direct verb model executing the task without guessing](../images/instruction/1785878082704-944522189.png)

*This flow is exactly the practical checklist for writing an instruction that leaves little room for misinterpretation.*

### 4.3 Data flow

A strong instruction has a few clear qualities. It is specific not vague. It uses a direct action verb. It states constraints explicitly. It also says what to do rather than only what to avoid. For example write in simple English for a class 8 student works better than do not use complex words. Place the instruction where it is easy to find. Most guides put it at the start of the prompt. When the prompt contains a very long document Anthropic's guidance suggests repeating or placing the actual question after the document so it is fresh at the end.

![Qualities of a strong instruction including being specific not vague using a direct action verb and stating constraints explicitly](../images/instruction/1785878084332-832677760.png)

*These qualities are exactly what separates an instruction that works reliably from one that produces inconsistent results.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

As a prompt gets assembled the instruction sets the task that the rest of the prompt supports. Context input and format fill in around it and the model executes the task defined by the instruction.

![A prompt being assembled instruction setting the task context input and format filling in around it model executing the task defined by the instruction](../images/instruction/1785878086034-844864963.png)

*This end-to-end view is exactly why instruction is treated as the anchor the rest of a prompt is built around.*

### 5.2 Component interaction

- The next lesson covers context the background information supporting that task.
- This connects directly to prompt anatomy covered in the previous lesson since instruction is one of its four core parts.
- It also connects to instruction prompting covered later in this category as a full technique built specifically around this part.

### 5.3 Scalability considerations

A well-written instruction template scales across many different inputs as long as the scope stays clearly defined regardless of what specific data is passed in.

### 5.4 Where it fits in production

Production prompt templates typically keep the instruction fixed and well-tested while other parts like input vary per request.

---

## 6. Examples

### 6.1 Beginner example

A vague instruction and a clear one for the same task.

```text
Vague:  Improve this.

Clear:  Rewrite the paragraph below to be more concise. Keep the same meaning and the same facts.
```

The clear version names the action (rewrite) the goal (more concise) and what must not change (meaning and facts). The model no longer has to guess whether improve means grammar or tone or length.

### 6.2 Intermediate example

Adding explicit constraints to an instruction that already has a good verb.

```text
Before: Summarize this customer complaint.

After:  Summarize this customer complaint in no more than three sentences.
        Mention the order number and the main problem.
        Use a neutral tone and do not add an apology.
```

The first version could return one line or one page. The second fixes the length the must have details and the tone so every summary in a support queue looks the same.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A content moderation tool uses a precise instruction that lists exactly what counts as a violation such as abuse spam or personal phone numbers and asks for one label from a fixed set. A vague instruction like check if this is bad gave different answers for similar posts. The precise one made decisions far more consistent.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simple checklist in code that flags common instruction problems: no action verb a vague word or no length or format constraint.

```python
# A simple checklist for instruction clarity
import re

ACTION_VERBS = {"summarize", "classify", "translate", "explain", "list", "rewrite", "extract", "compare"}
VAGUE_WORDS = {"help", "handle", "improve", "something", "stuff"}

def check_instruction(instruction):
    words = re.findall(r"[a-z]+", instruction.lower())
    issues = []
    if not ACTION_VERBS.intersection(words):
        issues.append("no clear action verb")
    if VAGUE_WORDS.intersection(words):
        issues.append("vague word: " + ", ".join(sorted(VAGUE_WORDS.intersection(words))))
    if not re.search(r"\b(\d+|one|two|three|four|five|bullets?|sentences?|words?|tone|table|json)\b", instruction.lower()):
        issues.append("no length or format constraint")
    return "GOOD" if not issues else "NEEDS WORK (" + "; ".join(issues) + ")"

if __name__ == "__main__":
    tests = [
        "help me with this",
        "Improve this email",
        "Summarize the article below",
        "Summarize the article below in three bullet points for a non technical manager",
    ]
    for text in tests:
        print(text)
        print("  ->", check_instruction(text))

```

Running it prints:

```text
help me with this
  -> NEEDS WORK (no clear action verb; vague word: help; no length or format constraint)
Improve this email
  -> NEEDS WORK (no clear action verb; vague word: improve; no length or format constraint)
Summarize the article below
  -> NEEDS WORK (no length or format constraint)
Summarize the article below in three bullet points for a non technical manager
  -> GOOD
```

### 7.2 Code explanation

- check_instruction splits the instruction into lowercase words with a regular expression so a verb like list is only matched as a whole word.
- It flags three problems: no action verb from a known set a vague word like help or improve and no sign of a length or format constraint.
- These are rough heuristics for learning. A real team checks instructions by running them on sample inputs which the prompt evaluation module covers later.
- Running the file shows the instruction getting better step by step until it passes every check.

### 7.3 Best coding practices

- Start every non-trivial prompt with a clear action verb making the task unambiguous from the first sentence.
- Explicitly state constraints rather than assuming the model will infer them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Prompt template libraries covered later in this category often provide reusable instruction patterns.
- Prompt evaluation tools covered later in this category helping test whether an instruction actually produces the intended results.

### 8.2 Frameworks

DSPy covered later in this category can optimize instruction wording automatically based on measured task performance.

### 8.3 Tools

Prompt playgrounds let you quickly test different instruction phrasings against the same input to compare results.

### 8.4 When to use each

Write instructions manually for most tasks. Use automated optimization tools when a task is complex enough that manual tuning does not find the best phrasing.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A clear instruction dramatically reduces ambiguity and inconsistent outputs.
- A well-tested instruction can be reused reliably across many different inputs.

### 9.2 Drawbacks

- Overly long or overly constrained instructions can sometimes make a prompt harder to follow not easier.
- A perfectly clear instruction still cannot fix a task the model genuinely lacks the knowledge to do.

### 9.3 Trade-offs

Writing a precise instruction trades a small amount of extra prompt length for a large reduction in ambiguity and inconsistent results.

### 9.4 Common mistakes

- Using a vague verb like "help" or "handle" instead of a specific action verb.
- Leaving constraints implicit assuming the model will infer length or tone requirements on its own.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice starts every prompt with a clear direct instruction often as the very first sentence.

### 10.2 Optimization techniques

Test instruction phrasing against several examples since small wording changes can noticeably shift results.

### 10.3 Performance recommendations

Keep instructions as short as possible while still fully specifying the task and any real constraints.

---

## 11. Real Company Usage

### 11.1 Google

Google's prompting guidance recommends starting prompts with a clear task statement using a direct verb.

### 11.2 OpenAI

OpenAI's documentation emphasizes clear specific instructions as a foundational prompt engineering practice.

### 11.3 Meta

Meta's prompting guides for its open models highlight instruction clarity as key to consistent results.

### 11.4 Anthropic

Anthropic's prompting guide advises being clear and direct and suggests treating the model like a brilliant new colleague who has no context on your task.

### 11.5 Amazon

Amazon's AI platform documentation stresses specific action-oriented instructions in its prompt examples.

### 11.6 Microsoft

Microsoft's Azure AI guidance frames a clear instruction as the starting point for any effective prompt.

### 11.7 Production architecture

A typical production architecture keeps the instruction portion of a prompt template fixed and carefully tested since it drives the core task behavior.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that rewrites a vague instruction into a clearer one by adding an action verb scope and constraints.

### 12.2 Step-by-step implementation

1. Collect a few examples of vague instructions.
2. Rewrite each with a clear action verb scope and constraint.
3. Compare the before and after versions.
4. Note which changes made the biggest difference in clarity.

### 12.3 Production-ready approach

A production-ready approach tests instruction wording against real examples keeps successful phrasing as a reusable template and revisits it as tasks evolve.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an instruction that works for typical inputs but breaks down on edge cases it never explicitly addressed.

### 13.2 Debugging techniques

When output is inconsistent check whether the instruction leaves any part of the task ambiguous and make that part explicit.

### 13.3 Monitoring

Monitor how consistently outputs match the intended task over time since instruction effectiveness can vary as input patterns shift.

### 13.4 Logging

Log the exact instruction text used for each request making it easy to trace inconsistent results back to a specific version.

### 13.5 Security

Keep the instruction fixed and separate from user input since blending the two makes it easier for user input to override the intended task.

### 13.6 Cost optimization

A concise well-targeted instruction avoids the extra tokens that come from padding a prompt with unnecessary explanation.

---

## 14. Summary

### 14.1 Key takeaways

- The instruction states exactly what task the model should perform.
- A strong instruction is specific uses a direct action verb and states constraints explicitly.
- Instruction quality is usually the single biggest factor in whether a prompt succeeds.

### 14.2 Important points to remember

- Start with a direct action verb rather than a vague request.
- State constraints explicitly rather than assuming the model will infer them.
- The next lesson covers context the background information supporting that task.

### 14.3 Quick revision

The instruction states exactly what task the model should perform and a strong one is specific uses a direct verb and states constraints explicitly. The next lesson covers context the background information supporting that task.

