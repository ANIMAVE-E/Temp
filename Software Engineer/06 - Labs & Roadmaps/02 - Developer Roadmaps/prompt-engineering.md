# Prompt Engineering

*skill roadmap* · about 40 hours · Machine Learning, Absolute Beginners

> Step by step guide to learning prompt engineering in 2026

Source: https://roadmap.algorithmxlr8.io/prompt-engineering

Prompt engineering is the practice of writing clear instructions and context so a language model gives useful, reliable results. It is part writing, part testing and part understanding how models behave.
This roadmap works with any model or provider. You will learn how models work, how to write strong prompts, how to give examples and reasoning room, how to get structured output and how to test and improve prompts like a real engineer.

## 1. LLM Basics

### Overview *(rec)*

To prompt well you need a rough picture of what the model is. It predicts the next piece of text based on everything it has seen in the prompt.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/llm-apis-fundamentals/what-is-an-llm-api

- *article*: [Large language model](https://en.wikipedia.org/wiki/Large_language_model)
- *official*: [Prompt Engineering Guide](https://www.promptingguide.ai/)

### What is an LLM

A neural network trained on huge amounts of text to predict likely continuations. It has no hidden database of facts it can look up unless you give it tools.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/llm-apis-fundamentals/what-is-an-llm-api

### Tokens

Models read and write tokens, which are pieces of words. Cost, speed and length limits are all counted in tokens.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/tokens-and-tokenization

- *article*: [Tokenization](https://en.wikipedia.org/wiki/Lexical_analysis)

### Context window

The maximum amount of text the model can consider at once, including your prompt and its answer. Long prompts can dilute attention.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/context-windows

### Training and fine tuning

Pretraining teaches language and knowledge. Instruction tuning and preference training make models follow requests.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/openai-apis/fine-tuning-apis

### Knowledge cutoff

Models only know things up to a training date. Give fresh facts in the prompt or use search tools.

## 2. Prompting Basics

### Overview *(rec)*

A prompt is the full input you send to the model. Small changes in clarity can change quality a lot.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/what-is-prompt-engineering

- *article*: [Prompt engineering](https://en.wikipedia.org/wiki/Prompt_engineering)

### Be clear and specific

Say exactly what you want, who it is for and what a good answer looks like. Vague asks get vague answers.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompting-fundamentals/instruction-prompting

### Give context

Include the background the model cannot guess such as audience, constraints and source material.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/context

### Set the output format

Ask for a list, a table, a length or a tone. Showing the format beats describing it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/output-format

### Say what to do

Prefer positive instructions over long lists of things not to do.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompting-fundamentals/instruction-prompting

### Iterate

Treat the first prompt as a draft. Read failures closely and change one thing at a time.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/llmops-fundamentals/prompt-versioning

### Split big tasks

Break a large request into smaller steps rather than hoping one prompt handles it all.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/advanced-prompting-techniques/step-by-step-prompting

## 3. Prompt Anatomy

### Overview *(rec)*

Strong prompts are usually built from a few clear parts. Knowing the parts lets you debug them.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/prompt-anatomy

- *official*: [Prompting techniques guide](https://www.promptingguide.ai/techniques)

### Instruction

The task in one clear sentence, such as summarize, classify or rewrite.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/instruction

### Context and data

The documents, user message or facts the task works on. Mark where they start and end.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/context

### Persona and role

Describing a role can change tone and focus. It helps with style more than with real expertise.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompting-fundamentals/role-prompting

### Constraints

Length, language, banned topics and required fields.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/system-prompt-design/output-constraints

### Delimiters

Use headings, quotes or XML style tags to separate instructions from data and reduce confusion.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompting-fundamentals/delimiter-based-prompting

### Output indicator

Start the answer yourself or name the exact fields you expect.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/structured-outputs/schema-based-outputs

### More

#### checkpoint

Checkpoint: Clear prompter. You can turn a vague request into a prompt with a task, context, constraints and a format.

## 4. Core Techniques

### Overview *(rec)*

A handful of patterns solve most everyday tasks. Learn them and know when each fits.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompting-fundamentals/zero-shot-prompting

- *official*: [Prompting techniques](https://www.promptingguide.ai/techniques)

### Zero shot

Ask directly with no examples. Modern models do well on common tasks this way.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompting-fundamentals/zero-shot-prompting

### Few shot

Include two to five examples of input and output. Examples teach format and edge cases better than rules.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompting-fundamentals/few-shot-prompting

- *article*: [Few shot learning](https://en.wikipedia.org/wiki/Few-shot_learning)

### Chain of thought

Ask the model to work through steps before the final answer. It helps on math, logic and planning.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/prompt-engineering-for-rag/chain-of-thought

- *article*: [Chain of thought paper](https://arxiv.org/abs/2201.11903)

### Step by step decomposition

Chain several prompts where each output feeds the next.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/advanced-prompting-techniques/step-by-step-prompting

### Self consistency

Sample several answers and take the most common one when accuracy matters more than cost.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/advanced-prompting-techniques/self-consistency-prompting

### Tree of thought *(opt)*

Explore several reasoning paths and choose the best. Useful for puzzles and planning.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/advanced-prompting-techniques/tree-of-thoughts-tot

### Generated knowledge *(opt)*

Ask the model to list relevant facts first and then answer using them.

## 5. Reasoning Models

### Overview *(rec)*

Some models think before they answer. They need different prompting from standard chat models.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/prompt-engineering-for-rag/chain-of-thought

- *official*: [Reasoning guide](https://www.promptingguide.ai/)

### When to use them

Hard math, code, planning and multi step analysis. They cost more and respond slower.

### Keep prompts simple

Give the goal and constraints and let the model plan. Long step by step scripts can get in the way.

### Thinking budgets

Many providers let you set how much reasoning effort to use. Tune it for cost and latency.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/context-management/token-budgeting

### Verify the result

Visible or hidden reasoning is not proof of correctness. Check the final answer.

## 6. Structured Output

### Overview *(rec)*

Software needs predictable data, not free text.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/openai-apis/structured-outputs

- *official*: [JSON](https://en.wikipedia.org/wiki/JSON)

### Ask for JSON

Describe the fields and show one example. Parse and validate the result in code.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/structured-outputs/json-generation

### JSON schema

Many APIs can enforce a schema so the response always matches your types.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/structured-outputs/json-generation

- *official*: [JSON Schema](https://json-schema.org/)

### Enumerations

Limit answers to a fixed list of labels for classification.

### Validation and retries

Validate output with a schema library and retry with the error message on failure.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/structured-outputs/output-validation

### Markdown and tables

For human readers ask for headings, bullets or tables and keep them consistent.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/structured-outputs/markdown-generation

## 7. Context Engineering

### Overview *(rec)*

What you put in the context matters as much as how you phrase it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/context

- *article*: [Context engineering overview](https://www.promptingguide.ai/)

### Choose relevant context

Include only what the task needs. Extra material adds noise, cost and risk.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/context-management/context-ordering

### Order and placement

Put key instructions at the start or end and mark long documents clearly.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/context-management/context-ordering

### Memory and history

Summarize old turns so long chats stay on topic within the window.

Lesson: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/agent-fundamentals/memory

### Examples bank

Keep a library of good examples and pick the closest ones for each request.

### Prompt caching

Reuse stable prefixes to cut cost and latency where the provider supports it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-optimization/prompt-caching

### More

#### checkpoint

Checkpoint: Reliable output. You can get consistent structured results and manage what goes into the context.

## 8. Retrieval and RAG

### Overview *(rec)*

Retrieval augmented generation gives the model your own documents so answers stay grounded.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/rag-fundamentals/what-is-rag

- *article*: [Retrieval augmented generation](https://en.wikipedia.org/wiki/Retrieval-augmented_generation)

### Embeddings

Turn text into vectors so similar meanings are close together.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/google-gemini-apis/embeddings

- *article*: [Word embedding](https://en.wikipedia.org/wiki/Word_embedding)

### Vector search

Find the most relevant chunks for a question with a vector database or search index.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/vector-databases/what-is-a-vector-database

### Chunking

Split documents into sensible pieces with some overlap and useful titles.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/chunking/chunk-overlap

### Grounded prompts

Tell the model to answer only from the sources and say when it does not know.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/rag-prompting/grounding-techniques

### Citations

Ask for source references so people can verify claims.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/rag-prompting/citation-prompting

### Reranking *(opt)*

Reorder retrieved results with a second model for better precision.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/re-ranking/why-re-ranking

## 9. Tools and Agents

### Overview *(rec)*

Models can call functions, search the web and run code. Prompts describe when and how to use those tools.

Lesson: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/single-agent-patterns/tool-calling-agent

- *article*: [Intelligent agent](https://en.wikipedia.org/wiki/Intelligent_agent)

### Function calling

Describe tools with names, parameters and clear descriptions so the model can request them.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/structured-outputs/function-calling

### Tool descriptions

Write each tool description like documentation. Good descriptions are the biggest factor in correct use.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/anthropic-apis/tool-use

### ReAct pattern

Alternate between reasoning and acting with tools while observing results.

Lesson: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/single-agent-patterns/react-pattern

- *article*: [ReAct paper](https://arxiv.org/abs/2210.03629)

### Planning

Ask the model to write a plan, execute steps and check progress.

Lesson: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/agent-fundamentals/planning

### Guardrails for actions

Limit tools, confirm risky actions with a human and log every call.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/system-prompt-design/guardrails

### Model Context Protocol *(alt)*

An open standard for connecting models to tools and data sources.

Lesson: https://algorithmxlr8.io/ai/engineering/home/mcp/introduction-to-mcp/what-is-mcp

- *official*: [Model Context Protocol](https://modelcontextprotocol.io/)

## 10. Evaluation

### Overview *(rec)*

You cannot improve what you do not measure. Evaluation is what separates a demo from a product.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/llm-evaluation-fundamentals/evaluation-datasets

- *article*: [Evaluation overview](https://www.promptingguide.ai/)

### Build a test set

Collect real inputs and write what a good answer looks like. Include hard and unusual cases.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/llm-evaluation-fundamentals/evaluation-datasets

### Metrics

Use exact match, classification scores, rubric scores or human ratings depending on the task.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/rag-evaluation/retrieval-evaluation

### LLM as judge

Use a model to grade outputs against a rubric. Check it against human judgments first.

### Regression testing

Re run the full set after every prompt or model change.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-evaluation/regression-testing

### Version prompts

Store prompts in source control with notes on what changed and why.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/system-prompt-design/prompt-versioning

### A/B tests in production

Compare variants on real traffic and track user outcomes.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/evaluation/a-b-testing

## 11. Safety and Security

### Overview *(rec)*

Prompts can be attacked and models can be wrong. Plan for both.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/security-abuse-prevention/prompt-injection

- *official*: [OWASP Top 10 for LLM applications](https://owasp.org/www-project-top-10-for-large-language-model-applications/)

### Prompt injection

Hidden instructions in user text or documents can hijack the model. Separate trusted from untrusted content.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-security/prompt-injection

- *article*: [Prompt injection](https://en.wikipedia.org/wiki/Prompt_injection)

### Jailbreaks

Users try to bypass rules with role play and tricks. Layer defenses and do not rely on one prompt.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-security/jailbreak-attacks

### Data privacy

Never send secrets or personal data you are not allowed to share. Check provider data policies.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-security/data-leakage

### Hallucinations

Models may state false things with confidence. Ground answers, request sources and verify key facts.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/rag-fundamentals/hallucinations

- *article*: [Hallucination in AI](https://en.wikipedia.org/wiki/Hallucination_(artificial_intelligence))

### Bias and fairness

Test outputs across groups and topics, and keep a human in the loop for sensitive decisions.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/bias-fairness/bias-detection

### Output filtering

Check results for harmful content and leaked data before showing them.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-security/output-filtering

## 12. Working with APIs

### Overview *(rec)*

Move from a chat box to code.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/llm-apis-fundamentals/what-is-an-llm-api

- *article*: [Application programming interface](https://en.wikipedia.org/wiki/API)

### Message roles

System, user and assistant messages carry instructions, input and history.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/anthropic-apis/messages-api

### Sampling settings

Temperature and top p control randomness. Lower values give steadier output for extraction and classification.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/large-language-models-llms/temperature

### Streaming

Show text as it arrives to make apps feel fast.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/anthropic-apis/streaming

### Cost and latency

Count tokens, pick smaller models for easy tasks and cache repeated work.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/rag-evaluation/latency

### Rate limits and retries

Back off and retry on errors and keep timeouts sensible.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/llm-apis-fundamentals/rate-limiting

### Fine tuning *(opt)*

Train a model on your examples when prompting cannot reach the quality or cost you need.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/openai-apis/fine-tuning-apis

### Open weight models *(opt)*

Run models locally or on your own servers when privacy or cost demands it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/open-source-model-apis/hugging-face-inference-api

### More

#### checkpoint

Checkpoint: Prompt engineer. You can build, test and ship a prompt backed feature with evaluation and basic safety checks.

## FAQ

**Do I need to know how to code?**

Not for the first half of this roadmap. Writing good prompts needs clear thinking and good writing. Coding helps a lot once you want to call models from an API, parse structured output and run evaluations.

**Will prompt engineering become obsolete as models improve?**

The tricks will change but the skill will not. Models still need clear goals, relevant context and ways to check results. The job is shifting from clever wording to context design, tool use and evaluation.

**Do prompts that work on one model work on another?**

Often the core ideas transfer, but details such as format preferences, length and reasoning behavior differ. Always test your prompt on the exact model and version you plan to ship with.

**How do I know my prompt is actually good?**

Build a small test set of real inputs with expected outcomes, run every prompt change against it and compare. Judging by one or two lucky outputs is the most common mistake.

## Related roadmaps

- [ai-engineer](ai-engineer.md)
- [python](python.md)

