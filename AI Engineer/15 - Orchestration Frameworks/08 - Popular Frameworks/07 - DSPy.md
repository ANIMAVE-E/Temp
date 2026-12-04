# DSPy

*AI Engineer › Orchestration Frameworks › Popular Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/dspy

The previous topic covered LlamaIndex that handles loading and retrieving data for an LLM to use. That still leaves a hard question: how do you write the actual prompt that gets the LLM to use that data well. Most teams hand tune prompts by trial and error. DSPy takes a different approach it treats a prompt as something you optimize programmatically the same way you would tune parameters in a machine learning model.

![A DSPy signature and training examples feed into an optimizer that tunes a module into a compiled prompt](../images/dspy/1785915298275-888388704.png)

*DSPy treats prompt engineering as an optimization problem instead of manual trial and error*

---

## 1. Introduction

### 1.1 What is it?

DSPy is an open source framework from Stanford NLP for programming language models instead of hand writing prompts. You declare a task as a signature with typed input and output fields. You pick a module such as Predict or ChainOfThought that decides how the model is called. Then given a few examples and a metric an optimizer searches for the instructions and few shot examples that score best. The result is a compiled program you can save load and run like normal Python.

### 1.2 Why does it exist?

Prompt engineering by hand is slow and fragile. You tweak wording rerun a few examples tweak again and the result rarely transfers cleanly to a new model or a slightly different dataset. DSPy exists to replace that manual loop with a systematic one: define a metric for what a good answer looks like and let an optimizer search for the prompt that maximizes it similar to how you would train weights in a neural network.

### 1.3 Why should you learn it?

You learned prompt optimization and prompt evaluation by hand in earlier modules of this course. DSPy automates that loop. It is most useful when the same LLM step runs thousands of times and quality must be measured such as classification extraction and RAG answers. Even if you never use DSPy in production its habit of starting from a metric and a labelled dataset is how serious teams improve prompts.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **A prompt that worked great until the model upgraded**
> 
> A team spent weeks perfecting a prompt for a ticket classification task. When they moved to a newer cheaper model accuracy dropped and nobody knew which part of the carefully worded prompt was now hurting. With DSPy they already had a signature 200 labelled tickets and a metric. They pointed the program at the new model ran the optimizer again and compared the scores before switching. The work took an afternoon instead of weeks.

### 2.2 Business problem

> 💡 **Prompt maintenance does not scale by hand**
> 
> As companies added more LLM powered features each with its own hand-tuned prompt keeping quality consistent across model upgrades and edge cases became a full-time job. A programmatic optimization approach meant prompt quality could be measured and improved automatically instead of relying on one engineer's intuition.

### 2.3 Why this concept is needed

> 💡 **Optimization beats intuition at scale**
> 
> A skilled prompt engineer can get good results on a handful of examples but that does not guarantee good results across a large varied dataset. DSPy's optimizers systematically search across possible prompts and few-shot examples using your actual metric that tends to outperform manual tuning once the dataset is large enough to matter.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Signature | A declaration of a task's input and output fields for example review -> sentiment without the exact prompt wording |
| Module | A strategy for calling the model with a signature such as Predict ChainOfThought or ReAct |
| Adapter | Turns a signature and inputs into actual prompt messages and parses the reply back into fields |
| Example | One labelled data point. with_inputs marks which fields are inputs |
| Metric | A Python function that scores a prediction against an example |
| Optimizer | Called a teleprompter in older versions. It searches for better instructions and few shot demos for example BootstrapFewShot MIPROv2 or GEPA |
| Compile | Running an optimizer on a program and a trainset to produce an improved program |
| Trainset and devset | Examples used by the optimizer and separate examples used to measure the result |

### 3.2 Fundamental principles

DSPy separates what a task needs from how the prompt is worded. A signature just says a task takes a question and produces an answer it does not hardcode any specific phrasing. A module wraps that signature with a reasoning strategy like asking the model to think step by step first. An optimizer then compiles the module by searching over prompt phrasings and example selections scored against a metric you define until it finds a version that performs well. This turns prompt engineering into a measurable repeatable process instead of manual guesswork.

![Hand-written prompting relies on manual trial and error while DSPy uses a metric driven optimizer to compile a prompt](../images/dspy/1785915300208-805558672.png)

*Hand-written prompting versus DSPy's optimizer driven approach*

### 3.3 Important components

- Signatures written as strings like "question -> answer" or as classes with typed fields
- Modules such as Predict ChainOfThought and ReAct that you combine inside your own dspy.Module classes
- dspy.LM which connects to OpenAI Anthropic Gemini local models and others through LiteLLM
- Optimizers such as BootstrapFewShot MIPROv2 and GEPA that tune demos and instructions
- dspy.Evaluate for scoring a program on a devset with your metric
- save and load for storing compiled programs as JSON

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How DSPy compiles a program**
> 
> - You define a signature describing the task's input and output fields.
> - You wrap the signature in a module that picks a reasoning strategy.
> - You provide a small set of labeled training examples.
> - You write a metric function that scores how good a given output is.
> - You choose an optimizer and run it that tries different prompt phrasings and example combinations.
> - The optimizer evaluates each candidate against the metric on the training examples.
> - The best performing version becomes your compiled program ready to run in production.

### 4.2 Internal processing

Internally an adapter renders the signature into chat messages. It lists the input and output fields adds the instructions from the signature's docstring and includes any few shot demos. Then it calls the LM and parses the reply back into typed fields. BootstrapFewShot runs your program on training examples keeps the runs that pass your metric and uses those input and output pairs as demos. Optimizers like MIPROv2 also propose new instruction wordings and search over combinations. GEPA reflects on failed runs to rewrite instructions. The chosen demos and instructions are stored in the program and saved to JSON.

![A signature and training examples feed into an optimizer loop that scores candidates against a metric until a compiled program is produced](../images/dspy/1785915302063-468660516.png)

*Step by step flow of compiling a DSPy program*

### 4.3 Data flow

Data flows through three core pieces. Signatures define the shape of the task. Modules implement how the model reasons through it. Optimizers use training data and a metric to search for the best performing combination of prompt wording and examples for that module.

![DSPy core splits into signatures modules and optimizers](../images/dspy/1785915303744-6179180.png)

*The three core building blocks of DSPy*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

In production you compile offline. A job loads labelled data runs the optimizer evaluates the compiled program on a devset and saves it as a versioned JSON file. The API service loads that file at startup and runs it for each request. At runtime it is just normal LLM calls with the tuned prompt. A program can also call retrieval inside its forward method for example a LlamaIndex retriever or a vector database query.

![A client calls a compiled DSPy program that makes tuned LLM calls and can invoke a LlamaIndex retriever as one of its steps](../images/dspy/1785915305347-99548392.png)

*End to end architecture of a compiled DSPy program in production*

### 5.2 Component interaction

- Next lesson CrewAI focuses on coordinating teams of role based agents rather than optimising one pipeline
- Any retriever including a LlamaIndex retriever from two lessons back can be called inside a DSPy module's forward method
- DSPy automates the manual work from the Prompt Optimization and Prompt Evaluation modules earlier in the Prompting and APIs track

### 5.3 Scalability considerations

Compiling is the expensive part. An optimizer can make hundreds or thousands of LLM calls depending on the optimizer the dataset size and its settings. Use a smaller budget first and turn on DSPy's built in caching so repeated calls are free. Once compiled the program costs the same as any other prompt. Few shot demos do add input tokens to every call so keep the number of demos small.

### 5.4 Where it fits in production

DSPy typically sits at the prompt engineering layer replacing hand-tuned prompt strings inside a larger application. The compiled program produced by DSPy can be called directly or wrapped inside an orchestration layer like LangChain or LangGraph for more complex workflows.

---

## 6. Examples

### 6.1 Beginner example

The smallest DSPy program. dspy.LM uses provider/model names through LiteLLM. A string signature defines the task and inspect_history prints the actual prompt DSPy sent. It needs an OPENAI_API_KEY.

```python
import dspy

lm = dspy.LM("openai/gpt-5-mini")
dspy.configure(lm=lm)

qa = dspy.Predict("question -> answer")
result = qa(question="What is the capital of Karnataka?")
print(result.answer)

dspy.inspect_history(n=1)
```

Reading the output of inspect_history once is the best way to demystify DSPy. You will see that the prompt is built from the field names and the signature so good field names already act as instructions.

### 6.2 Intermediate example

A ticket triage program with ChainOfThought a metric evaluation before and after and BootstrapFewShot. With a real model the optimizer picks demos that improve the dev score.

```python
import dspy

dspy.configure(lm=dspy.LM("openai/gpt-5-mini"))


class TicketTriage(dspy.Signature):
    """Pick the team that should handle a support ticket."""

    ticket: str = dspy.InputField()
    team: str = dspy.OutputField(desc="one of billing, delivery, technical")


triage = dspy.ChainOfThought(TicketTriage)

trainset = [
    dspy.Example(ticket="I was charged twice for one order", team="billing").with_inputs("ticket"),
    dspy.Example(ticket="App crashes when I open my cart", team="technical").with_inputs("ticket"),
    dspy.Example(ticket="Parcel shows delivered but I did not get it", team="delivery").with_inputs("ticket"),
    dspy.Example(ticket="UPI payment failed but money was debited", team="billing").with_inputs("ticket"),
    dspy.Example(ticket="Cannot log in after the latest update", team="technical").with_inputs("ticket"),
    dspy.Example(ticket="Delivery boy asked for extra cash", team="delivery").with_inputs("ticket"),
]
devset = [
    dspy.Example(ticket="Refund not credited to my card", team="billing").with_inputs("ticket"),
    dspy.Example(ticket="OTP screen keeps loading", team="technical").with_inputs("ticket"),
]


def team_match(example, prediction, trace=None):
    return example.team == prediction.team.strip().lower()


evaluate = dspy.Evaluate(devset=devset, metric=team_match, display_progress=True)
print("before:", evaluate(triage).score)

optimizer = dspy.BootstrapFewShot(metric=team_match, max_bootstrapped_demos=4)
compiled = optimizer.compile(triage, trainset=trainset)
print("after:", evaluate(compiled).score)

prediction = compiled(ticket="My order is stuck at the courier hub for a week")
print(prediction.reasoning)
print(prediction.team)
compiled.save("triage_v1.json")
```

ChainOfThought adds a reasoning output before the team field so prediction.reasoning shows the model's short plan. In practice use at least 20 to 50 training examples and a devset that the optimizer never sees. Six examples are shown here only to keep the code short.

### 6.3 Real-world production example

> 💡 **A classification pipeline tuned automatically per model**
> 
> A production support ticket classifier is a DSPy program saved as triage_v7.json. Every month a job compiles a new version on fresh labelled tickets and runs the devset. It also runs the program on a cheaper model. The new version is deployed only if it beats the current one on the devset. The team now compares models with a number instead of an opinion.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable DSPy program. DummyLM is DSPy's test model that returns scripted replies so the code runs without an API key. It is scripted to misread one Hinglish review so the evaluation shows a real failure.

```python
from typing import Literal

import dspy
from dspy.utils import DummyLM


class ReviewSentiment(dspy.Signature):
    """Classify the sentiment of a customer review."""

    review: str = dspy.InputField()
    sentiment: Literal["positive", "negative", "neutral"] = dspy.OutputField()


replies = {
    "Delivery was quick and the kurta fits well": {"sentiment": "positive"},
    "The phone stopped charging in two days": {"sentiment": "negative"},
    "Package arrived on the expected date": {"sentiment": "neutral"},
    "Great sound quality for the price": {"sentiment": "positive"},
    "Paisa vasool product, totally worth it": {"sentiment": "negative"},
    "Refund still not received after a month": {"sentiment": "negative"},
}
dspy.configure(lm=DummyLM(replies))

trainset = [
    dspy.Example(review="Delivery was quick and the kurta fits well", sentiment="positive").with_inputs("review"),
    dspy.Example(review="The phone stopped charging in two days", sentiment="negative").with_inputs("review"),
    dspy.Example(review="Package arrived on the expected date", sentiment="neutral").with_inputs("review"),
]
devset = [
    dspy.Example(review="Great sound quality for the price", sentiment="positive").with_inputs("review"),
    dspy.Example(review="Paisa vasool product, totally worth it", sentiment="positive").with_inputs("review"),
    dspy.Example(review="Refund still not received after a month", sentiment="negative").with_inputs("review"),
]


def exact_match(example, prediction, trace=None):
    return example.sentiment == prediction.sentiment


classify = dspy.Predict(ReviewSentiment)
print("single prediction:", classify(review="Great sound quality for the price").sentiment)

evaluate = dspy.Evaluate(devset=devset, metric=exact_match, display_progress=False)
print("dev score:", evaluate(classify).score)

optimizer = dspy.BootstrapFewShot(metric=exact_match, max_bootstrapped_demos=3)
compiled = optimizer.compile(classify, trainset=trainset)
print("demos picked by the optimizer:", len(compiled.demos))
for demo in compiled.demos:
    print(" ", demo.review, "->", demo.sentiment)

compiled.save("sentiment_program.json")
print("saved compiled program")
```

Running it prints the lines below. DSPy also writes progress and log lines to the console.

```text
single prediction: positive
dev score: 66.67
demos picked by the optimizer: 3
  Delivery was quick and the kurta fits well -> positive
  The phone stopped charging in two days -> negative
  Package arrived on the expected date -> neutral
saved compiled program
```

### 7.2 Code explanation

- ReviewSentiment is a class based signature. The docstring becomes the instruction and the Literal type limits the output to three labels.
- DummyLM maps each review to a scripted reply. It wrongly labels the positive Paisa vasool review as negative like a weak model might.
- exact_match is the metric. It receives the example and the prediction and returns True or False.
- dspy.Evaluate runs the program on the devset. The score is 66.67 because one of three reviews is wrong.
- BootstrapFewShot runs the program on the trainset and keeps the runs that pass the metric as demos. Those three demos are now part of every future prompt.
- save writes the compiled program including its demos to JSON so production code can load it with load.

### 7.3 Best coding practices

- Write a metric that reflects what you care about not just exact string match. An LLM judge can be a metric for open ended answers
- Keep a devset separate from the trainset used during optimization
- Start with BootstrapFewShot and move to MIPROv2 or GEPA only if you need more
- Version compiled programs as JSON files so you can roll back
- Re-run optimization and evaluation whenever you change the underlying model

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- dspy: signatures modules adapters optimizers and evaluation
- LiteLLM used inside dspy.LM to reach OpenAI Anthropic Gemini Ollama and other providers

### 8.2 Frameworks

- DSPy itself for programmatic prompt and pipeline optimization
- Often paired with LlamaIndex or a vector database for retrieval and with FastAPI or LangGraph around a compiled program

### 8.3 Tools

- dspy.inspect_history for seeing the exact prompts and replies
- MLflow which has DSPy integration for tracking compiled programs and their scores
- Tracing tools such as Langfuse or Arize Phoenix to inspect what an optimizer tried

### 8.4 When to use each

Use DSPy when you have a measurable metric and enough labeled examples to make optimization worthwhile. For a one-off script with no clear metric hand writing a prompt is faster. For a production pipeline that needs to hold up across model changes and scale DSPy's programmatic approach pays for itself.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Systematic metric driven prompt optimization instead of manual guesswork
- Prompts can be recompiled quickly when switching models
- Encourages defining clear success metrics for LLM tasks
- Reduces the maintenance burden of hand-tuned prompt strings

### 9.2 Drawbacks

- Requires labelled examples and a well defined metric to be effective
- Compilation adds an offline step and LLM cost before a program is ready to deploy
- The generated prompts are less obvious to read than a hand written one until you inspect them
- Smaller ecosystem of integrations than LangChain or LlamaIndex

### 9.3 Trade-offs

DSPy trades the immediacy of hand-writing a prompt for the rigor of optimizing against real examples. For quick experiments this upfront cost is not worth it. For tasks running at scale where consistent quality matters the investment in defining a metric and trainset tends to pay off.

### 9.4 Common mistakes

- Using a metric that does not actually capture what a good answer looks like
- Optimizing on too few examples leading to a compiled program that overfits
- Skipping a held out evaluation set and only checking performance on the training data
- Forgetting to recompile after switching the underlying LLM provider or model version

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically keep training and evaluation sets separate track metric scores across compiled versions like they would track model accuracy and recompile programs whenever the underlying model changes.

### 10.2 Optimization techniques

- Start with a simple optimizer and only move to more expensive search strategies if needed
- Use a diverse training set that covers edge cases not just the easy majority of inputs
- Cache intermediate optimizer results to avoid repeating expensive evaluation calls

### 10.3 Performance recommendations

- Limit the number of few-shot examples included in a compiled prompt to control token cost
- Batch evaluation calls during compilation to speed up the optimization loop
- Profile the compiled program's latency in production not just its offline metric score

---

## 11. Real Company Usage

### 11.1 Databricks

Databricks supports DSPy on its platform and has published guides and customer examples on optimising LLM pipelines with it.

### 11.2 JetBlue

Databricks published a blog post on how JetBlue used DSPy on Databricks to build and optimise its LLM applications.

### 11.3 Replit

Replit has written about using DSPy in building its LLM based code repair work.

### 11.4 Moody's

Moody's is listed among organisations using DSPy on the use cases page of the DSPy documentation.

### 11.5 VMware

VMware is listed in the DSPy documentation for work on optimising retrieval augmented generation prompts with DSPy.

### 11.6 Zoro UK

Zoro UK is listed in the DSPy documentation for using DSPy to normalise product attributes in its e commerce catalogue.

### 11.7 Production architecture

Across these examples the common pattern is a clear metric tied to business outcomes a labelled dataset and a compiled DSPy program that is re-optimised and re-evaluated whenever the data or the model changes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a sentiment classification pipeline that takes a customer review and outputs positive negative or neutral optimized automatically against a labeled dataset instead of a hand-written prompt.

### 12.2 Step-by-step implementation

1. Collect about 50 labelled reviews including Hinglish ones and split them into a trainset and a devset
2. Define a class based signature with a Literal sentiment output
3. Write an exact match metric and score a plain Predict program with dspy.Evaluate
4. Compile with BootstrapFewShot and evaluate again on the devset
5. Try ChainOfThought and MIPROv2 and keep whichever scores best
6. Save the best program to JSON and load it in a small FastAPI endpoint

### 12.3 Production-ready approach

For production track the metric score of every compiled version over time keep a rollback path to the previous compiled program and set up a recurring evaluation job that flags when live performance drifts from what was measured during compilation.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- A metric that technically scores high but does not reflect real answer quality
- Training data that does not represent the distribution of real production inputs
- Compiled programs that regress silently after a model provider updates their model

### 13.2 Debugging techniques

- Manually inspect a sample of predictions the metric scored as correct to sanity check it
- Compare compiled program outputs against the previous version on the same inputs
- Break down metric scores by input category to find where the program underperforms

### 13.3 Monitoring

Track the metric score on a rolling sample of live traffic not just the offline training set and alert when it drifts meaningfully from the score measured at compile time.

### 13.4 Logging

Log the exact compiled prompt version in use the input and the output for every call so a quality regression can be traced back to a specific compiled version and rolled back quickly.

### 13.5 Security

Treat training and evaluation examples as sensitive data if they contain real customer information and make sure compiled prompts do not leak example data that should not appear in production responses.

### 13.6 Cost optimization

Limit optimizer search budget during compilation reuse compiled programs across similar tasks where possible and monitor the token cost of the few-shot examples a compiled prompt ended up including.

---

## 14. Summary

### 14.1 Key takeaways

- DSPy treats prompt engineering as a measurable optimization problem not manual trial and error
- Signatures modules and optimizers separate what a task needs from how it gets prompted
- Compiled programs can be regenerated quickly when models or requirements change

### 14.2 Important points to remember

- A good metric is the foundation optimization is only as good as what you measure
- Keep training and evaluation data separate to avoid overfitting a compiled prompt
- Next up is CrewAI that coordinates multiple specialized agents working together on a task

### 14.3 Quick revision

DSPy replaces manual prompt tuning with programmatic optimization using signatures modules and optimizers to compile prompts that score well against a metric you define. It shines once you have real training data and a clear definition of a good answer. Next we move to CrewAI that focuses on coordinating teams of specialized agents rather than optimizing a single pipeline.

![This lesson was DSPy the next lesson is CrewAI](../images/dspy/1785915307187-58769118.png)

*Continue to the next lesson CrewAI*

