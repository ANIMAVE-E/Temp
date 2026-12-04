# Edge Case Testing

*AI Engineer › AI Safety & Evaluation › Prompt Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/edge-case-testing

Robustness Testing covered in the previous lesson checks how a prompt handles common everyday variation like typos and rewording. This lesson covers Edge Case Testing checking how a prompt behaves on rare extreme inputs sitting at the very boundaries of what is expected.

![An empty input an extremely long question and a bizarre one-of-a-kind request edge case testing checking behavior on these rare extreme inputs a graceful response or a confusing failure caught before launch](../images/edge-case-testing/1785966901286-289333590.png)

*This is exactly what edge case testing checks: rare extreme inputs making sure the prompt responds gracefully instead of failing confusingly.*

---

## 1. Introduction

### 1.1 What is it?

Edge Case Testing checks how a prompt or an LLM feature behaves on rare extreme inputs. Think of an empty message. Think of a message so long it crosses the context limit. Think of a reply typed only in emoji or a question in Devanagari script when the prompt was written for English. An edge case sits at the boundary of what the system was designed to expect. The goal is not a perfect answer to every strange input. The goal is a graceful response every time: a clear message or a safe fallback instead of a crash or a confusing reply.

### 1.2 Why does it exist?

Robustness Testing from the previous lesson focuses on common everyday variation like typos and rewording. Those inputs are still normal questions written a little differently. Edge Case Testing exists for a narrower and more extreme slice. These are inputs that break the hidden assumptions in your code and your prompt. Your code may assume the text field is always present. Your prompt may assume the user writes in English. Your parser may assume the model always returns valid JSON. Edge cases are where those assumptions fail.

### 1.3 Why should you learn it?

A rare input is not rare at scale. If one message in ten thousand is empty or pasted twice by mistake then a chatbot handling five lakh messages a day sees fifty of them every day. LLM apps also fail in ways normal software does not. A model may answer an empty prompt by inventing a question. It may cut a reply short when it hits the max token limit. It may break your JSON format on an unusual input. Edge case testing finds these failures in a test run instead of in a support ticket.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-designed elevator still has a sensible response for the rare moment someone presses every button at once instead of breaking down completely. Edge case testing checks whether a prompt has that same graceful response ready for its own rare extreme moments.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery support bot worked well in every demo. In the first week after launch three kinds of messages caused trouble. Users who tapped send on an empty box got a long made up answer about an order nobody asked about. A user who pasted an entire chat history crossed the context limit and the API call failed with an error page. A user who typed only a Devanagari question got a reply in broken English. None of these inputs were common. Together they still produced hundreds of bad replies a day.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Robustness Testing from the previous lesson checks common variation like typos and rewording. It will not usually include an empty string or a twenty page paste because those are not variations of a normal question. Edge Case Testing is needed separately because extreme inputs break different things. They hit length limits and encoding problems. They hit missing fields and format parsers. They need their own deliberate test list.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Edge case | A rare extreme input sitting at the boundary of what the system expects |
| Boundary value | An input right at or just past a limit such as 0 characters or exactly the maximum length |
| Graceful handling | Responding sensibly to an unexpected input instead of crashing or confusing the user |
| Fallback | A safe planned response used when an input cannot be handled normally |
| Normalisation | Cleaning input before use such as trimming spaces and converting full width or invisible characters |
| Truncation | A reply cut short because the model hit its max output token limit |

### 3.2 Fundamental principles

Edge cases come from boundaries. Every limit in your system creates two test inputs: one just inside the limit and one just outside it. If your prompt accepts up to 2000 characters then test 2000 and 2001. Every assumption creates a test too. If you assume English then test Hindi Hinglish and mixed script. If you assume the user asks a question then test a greeting with no question at all. Robustness testing stays near the centre of normal input while edge case testing walks deliberately to the edges.

![Robustness Testing covered in the previous lesson focusing on common everyday variation like typos and rewording compared with Edge Case Testing focusing on rare extreme inputs at the very boundaries of what is expected](../images/edge-case-testing/1785966903541-75080690.png)

*This comparison shows exactly how edge case testing sits further out on the spectrum of input variety than robustness testing.*

### 3.3 Important components

- Input edge cases: empty or whitespace only text and invisible characters like zero width spaces.
- Size edge cases: one word inputs and inputs at or past the character limit or the model context window.
- Language and encoding edge cases: Hinglish and Devanagari and emoji only messages and full width characters.
- Content edge cases: completely off topic requests and several questions in one message and contradictory instructions.
- Output edge cases: empty replies and refusals and replies truncated at the token limit and broken JSON.
- Fallbacks: planned safe responses for each category that cannot be handled normally.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - List the limits and assumptions of the prompt and the code around it.
> - Turn each limit and assumption into concrete test inputs across categories like empty long multilingual and off topic.
> - Write down the expected graceful behaviour for each input before running anything.
> - Run every input through the full pipeline and check each output with simple automatic checks.
> - For each failure add input validation or a fallback or a prompt instruction and then rerun the whole suite.

### 4.2 Internal processing

Inside a test run each edge case passes through the same path as a real request. The input is validated and normalised. The prompt is built and the model is called. The output is parsed and checked. A failure can happen at any of these steps. Your own code can crash on a missing field. The model call can fail when the input is too long. The parser can fail when the model returns something unexpected. A good edge case test records which step failed and not just that the test failed.

![Rare and extreme inputs get identified deliberately empty input extremely long input and bizarre one-of-a-kind requests included on purpose checking if the prompt responds gracefully instead of failing confusingly a prompt ready for the rare extreme cases real users sometimes send if graceful a gap that needs a fallback or fix before launch if confusing failure](../images/edge-case-testing/1785966905362-815064375.png)

*This flow is exactly the practical process behind testing how a prompt handles its rarest most extreme moments.*

### 4.3 Data flow

Data flows through an edge case suite in a simple loop. Test inputs are stored in a file such as a JSON or CSV list where each row has a name and the input and the expected behaviour. The runner sends each input to the prompt and collects the output. Checks score each output as pass or fail. The results are stored next to the prompt version so later runs can be compared. When production logs reveal a new odd input it is copied into the input file so it is tested on every future change.

![Why edge case testing matters for handling the rare extreme moment including rare inputs still happening regularly across a large enough user base catching confusing failures before a real user ever hits that exact extreme case and extending Robustness Testing covered in the previous lesson to the far boundaries](../images/edge-case-testing/1785966907835-871504201.png)

*Recognizing these benefits together is exactly why edge case testing runs as its own dedicated check beyond ordinary robustness testing.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The architecture has four parts. A case library holds the edge case inputs grouped by category. A runner calls the real prompt and model with each case. A checker applies rules to each output such as not empty and under a length limit and valid JSON when JSON is expected. A report lists failures so the team can add fallbacks or input validation. In a real setup the checker can also include an LLM judge from earlier evaluation lessons for checks that simple rules cannot express.

![A list of rare and extreme input types getting prepared deliberately every extreme input running through the prompt automatically too each response getting checked for a graceful sensible outcome instead of confusion a fallback getting designed for any extreme case that fails ungracefully](../images/edge-case-testing/1785966910936-133944294.png)

*This end-to-end view is exactly how edge case testing surfaces the rare gaps that ordinary testing would otherwise miss.*

### 5.2 Component interaction

- The case library feeds the runner and grows from production logs and bug reports.
- The runner calls the same prompt template and model settings used in production so results are realistic.
- The checker uses cheap rule based checks first and an LLM judge only where rules are not enough.
- Failures flow back to the developer who adds validation before the model call or a fallback after it.

### 5.3 Scalability considerations

An edge case suite is usually small compared to a benchmark. Fifty to a few hundred cases is often enough because each case targets one specific boundary. Keep it fast so it can run on every prompt change in CI alongside regression and robustness suites. Very long inputs cost more tokens so keep only a few of them and reuse them instead of generating many.

### 5.4 Where it fits in production

Edge case testing runs before every major launch and on every prompt or model change in CI. It also sits next to input validation in production. Many edge cases are best handled in code before the model is ever called. An empty message does not need an LLM call at all. A message over the limit can be rejected or trimmed in code. This saves cost and makes behaviour predictable.

---

## 6. Examples

### 6.1 Beginner example

Send an empty string and a string of only spaces to a support prompt. The expected behaviour is a short message asking the user to type their question. A failure looks like the model inventing a question and answering it.

### 6.2 Intermediate example

Build a list of ten edge cases for a prompt that must return JSON with fields intent and reply. Include an emoji only message and a Hinglish message and a message with three questions and a message that says reply in plain text. Check that every output still parses as JSON with both fields. Many teams find the format breaks first on the multi question and plain text cases.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank FAQ assistant has a 2000 character input limit and must always reply in the language of the user. Its edge case suite has around 80 cases: empty and invisible character inputs and inputs of exactly 2000 and 2001 characters and Hindi and Tamil and Hinglish questions and account number only messages and requests to ignore the rules. The suite runs in CI on every prompt change. When a production log showed a customer sending a screenshot caption with no text the case was added to the suite with a fallback that asks the user to describe the problem in words.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small edge case suite that runs without any API key. The answer_question function stands in for your real prompt pipeline. It normalises the input and handles empty and too long and symbol only messages with fallbacks. The suite runs nine edge cases and applies simple checks to each output.

```python
import unicodedata

MAX_CHARS = 2000


def answer_question(text):
    cleaned = unicodedata.normalize("NFKC", text).replace("\u200b", "").strip()
    if not cleaned:
        return "Please type your question."
    if len(cleaned) > MAX_CHARS:
        return "Your message is too long. Please keep it under 2000 characters."
    if not any(ch.isalnum() for ch in cleaned):
        return "Sorry, I could not understand that. Please ask in words."
    return f"Answering: {cleaned[:30]}"


EDGE_CASES = {
    "empty": "",
    "only spaces": "   \n\t  ",
    "zero width": "\u200b\u200b\u200b",
    "only emoji": "🙏🙏🙏",
    "very long": "refund " * 1000,
    "hinglish": "Mera refund kab aayega?",
    "devanagari": "मेरा रिफंड कब आएगा?",
    "fullwidth": "ＲＥＦＵＮＤ",
    "missing field": None,
}


def check(output):
    problems = []
    if not output.strip():
        problems.append("empty reply")
    if len(output) > 300:
        problems.append("reply too long")
    if "Traceback" in output:
        problems.append("leaked error")
    return problems


def run_suite(fn, cases):
    passed = 0
    for name, text in cases.items():
        try:
            output = fn(text)
            problems = check(output)
        except Exception as e:
            output, problems = "", [f"crashed with {type(e).__name__}"]
        status = "PASS" if not problems else "FAIL"
        print(f"{name:<14}{status:<6}{output or problems[0]}")
        passed += not problems
    print(f"{passed}/{len(cases)} edge cases handled gracefully")


if __name__ == "__main__":
    run_suite(answer_question, EDGE_CASES)

```

Running it prints this output:

```text
empty         PASS  Please type your question.
only spaces   PASS  Please type your question.
zero width    PASS  Please type your question.
only emoji    PASS  Sorry, I could not understand that. Please ask in words.
very long     PASS  Your message is too long. Please keep it under 2000 characters.
hinglish      PASS  Answering: Mera refund kab aayega?
devanagari    PASS  Answering: मेरा रिफंड कब आएगा?
fullwidth     PASS  Answering: REFUND
missing field FAIL  crashed with TypeError
8/9 edge cases handled gracefully

```

### 7.2 Code explanation

- answer_question normalises input with NFKC which turns full width letters like ＲＥＦＵＮＤ into plain REFUND and it strips zero width spaces.
- Empty and whitespace only and invisible inputs all end up empty after cleaning so they get the same fallback.
- The length check returns a clear message instead of sending a huge input to the model.
- The isalnum check catches emoji only input. Devanagari letters count as alphanumeric so the Hindi question passes through.
- run_suite catches exceptions so one crash does not stop the run. The missing field case shows a real bug: the function crashes with TypeError when the input is None. The fix is to check for None first and return the same fallback as empty input.

### 7.3 Best coding practices

- Handle the cheapest edge cases in code before the model call such as empty and too long input.
- Write the expected behaviour for each case next to the input so the check is clear.
- Test exact boundaries like the maximum length and one character more.
- Check outputs too: empty replies and truncated replies and broken JSON are edge cases on the model side.
- Grow the edge case list continuously as new rare cases get discovered in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pytest with parametrize turns an edge case list into one test per case with clear pass and fail output.
- Hypothesis is a property based testing library for Python that generates unusual inputs like empty strings and odd Unicode automatically for your input handling code.
- Input Validation from the Prompt Security module is where most input side edge cases are finally handled.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 of this course apply here directly. Open source tools such as promptfoo and DeepEval let you keep test cases in a file and attach assertions to each case. An edge case suite fits naturally as one more test file in the same framework so it runs with your other prompt tests.

### 8.3 Tools

Output Filtering from the Prompt Security module can catch a confusing or unsafe response before it reaches a user even on an edge case you never tested. The finish_reason field in chat completion responses is a simple tool too. A value of length means the reply was cut off at the token limit which is a common output side edge case.

### 8.4 When to use each

Use Robustness Testing from the previous lesson for common everyday variation. Use Edge Case Testing for rare extreme inputs at the boundaries. Use pytest or your evaluation framework to run both on every change. Use Hypothesis when you want to stress your own input cleaning code with many generated strings without calling the model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Finds crashes and confusing replies before real users hit them.
- Reveals hidden assumptions in code and prompts such as language and length and format.
- Pushes cheap fixes into code like rejecting empty input before paying for a model call.
- Gives a clear record of which unusual inputs are known to be handled.

### 9.2 Drawbacks

- It is impossible to anticipate every possible rare or extreme input in advance.
- Maintaining a growing list of edge cases takes ongoing effort.

### 9.3 Trade-offs

Edge case testing trades some upfront effort anticipating rare inputs for real protection against confusing ungraceful failures in production.

### 9.4 Common mistakes

- Assuming rare inputs are rare enough to ignore entirely.
- Never updating the edge case list after new rare cases surface in production.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to keep a versioned edge case list next to the prompt and run it in CI on every prompt or model change. Teams also treat every production incident caused by an odd input as a new test case. Boundary value testing from traditional software testing applies directly: test at each limit and just past it.

### 10.2 Optimization techniques

Group edge cases by category and design one fallback per category such as empty and too long and unsupported language and off topic. Handle what you can in code before the model call. This keeps the prompt simpler and the behaviour predictable.

### 10.3 Performance recommendations

Prioritise edge cases that real users actually send. Production logs are the best source. Keep very long inputs few in number because each one costs many tokens per run.

---

## 11. Real World Practice

### 11.1 Boundary value testing

Boundary value analysis is a long standing software testing technique. It tests inputs at each limit and just outside it. LLM apps have many limits such as input length and context window and max output tokens and the number of items a prompt can handle. Each limit gives two or three test inputs.

### 11.2 Property based testing

Libraries like Hypothesis generate hundreds of unusual strings such as empty strings and control characters and rare Unicode. They are useful for testing your own input cleaning and validation code without making model calls.

### 11.3 Multilingual inputs

Indian users often switch between English and Hindi and Hinglish and regional scripts in the same chat. A prompt tested only in English often replies in the wrong language or misreads the question. Products serving India should include several scripts and code mixed inputs in their edge case list.

### 11.4 Output side checks

Chat completion APIs report why generation stopped. In the OpenAI API the finish_reason field is length when the reply hit max_tokens and in the Anthropic API the stop_reason is max_tokens. A test that checks this field catches truncated replies that look fine at first glance.

### 11.5 Incidents become tests

When an odd input causes a problem in production the input is saved and added to the edge case suite with the expected behaviour. This turns every incident into a permanent guard against the same failure.

### 11.6 Fallbacks in code

Many teams answer empty and oversized and unsupported inputs with fixed messages in code before any model call. This saves tokens and gives users a consistent reply.

### 11.7 Production architecture

A typical production architecture validates input in code then calls the model then checks the output and uses a fallback when any step fails. The edge case suite tests this whole path before every major launch and newly discovered cases from real incidents are added afterward.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an edge case suite for a customer support prompt that must reply in the language of the user and stay under 100 words.

### 12.2 Step-by-step implementation

1. List the limits of the prompt such as maximum input length and reply length and supported languages.
2. Write at least 20 edge cases across empty and long and multilingual and emoji and off topic and multi question categories.
3. Write the expected graceful behaviour for each case.
4. Run the prompt against each case and apply automatic checks like not empty and under 100 words and correct script.
5. Add input validation or a fallback for every case that failed and rerun the suite until it passes.

### 12.3 Production-ready approach

A production-ready approach stores the suite in version control next to the prompt and runs it in CI on every change. It also grows the list from real production incidents.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is code that assumes a field is always present. A request with a missing or null text field crashes the handler before the model is even called. Another common bug is a JSON parser that fails when the model replies in plain text for an unusual input.

### 13.2 Debugging techniques

When a confusing reply is reported find the exact input in the logs and run it locally. Check each step: validation and the prompt sent and the raw model output and the parsed result. Then add the input to the edge case list so the fix stays tested.

### 13.3 Monitoring

Monitor production for unusual inputs such as very long messages and empty messages and unexpected scripts. Track how often fallbacks fire and how often replies end with finish_reason length. A sudden rise points to a new edge case.

### 13.4 Logging

Log every edge case tested along with its result building a clear record of known handled and unhandled cases.

### 13.5 Security

Some edge cases overlap with security. Very long inputs can hide instructions deep inside the text and messages that tell the model to ignore its rules look like odd inputs too. Prompt Injection and Input Validation from the Prompt Security module cover these and Adversarial Prompts comes later in this course.

### 13.6 Cost optimization

Catching an edge case failure before launch is far cheaper than handling the resulting confusion or damage after real users hit it.

---

## 14. Summary

### 14.1 Key takeaways

- Edge Case Testing checks how a prompt behaves on rare extreme inputs at the boundaries of what is expected.
- Every limit and every assumption in your system gives you edge case inputs to test.
- It extends Robustness Testing from the previous lesson to the far edges of input variety.
- This completes Module 6 Prompt Evaluation covering A/B testing and benchmarking and regression testing and output stability and robustness and edge cases.

### 14.2 Important points to remember

- Rare inputs still happen often once a prompt serves enough real users.
- Handle empty and oversized input in code before the model call.
- Check outputs too: empty and truncated and badly formatted replies are edge cases.
- The next module covers Safety Fundamentals starting with AI Safety Principles.

### 14.3 Quick revision

Edge Case Testing checks how a prompt handles rare extreme inputs catching confusing failures before real users encounter them. The next module covers Safety Fundamentals starting with AI Safety Principles.

