# AI Engineer

*role roadmap* · about 420 hours · Machine Learning

> Step by step guide to building products on top of large language models

Source: https://roadmap.algorithmxlr8.io/ai-engineer

An AI engineer builds products on top of large language models and other foundation models. You do not train models from scratch. You pick the right model, give it the right context, connect it to tools and data, and make the whole system reliable, safe and affordable.
The work looks like backend engineering with a new kind of unpredictable component. Prompts, retrieval, agents and evaluation are your daily tools, and measuring quality is as important as getting a demo to work.

## 1. Programming Basics

### Overview

You need to be comfortable writing and reading real code before you build AI products. Python is the most common choice and TypeScript is a strong second.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

- *official*: [Python documentation](https://docs.python.org/3/)
- *official*: [TypeScript documentation](https://www.typescriptlang.org/docs/)

### Python

The default language for AI work thanks to its libraries and community. Learn functions, classes, typing, virtual environments and packaging.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

### TypeScript

Great for AI features inside web apps and for streaming interfaces. Types make structured model output easier to validate.

### Async and concurrency

Model calls are slow network requests. Async code lets you run many at once and stream results without blocking.

Lesson: https://algorithmxlr8.io/languages/python/module-23-concurrency/python-async-and-await-basics

### HTTP and REST APIs

Every provider is an HTTP API. Know methods, headers, auth keys, status codes, retries and rate limits.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/llm-apis-fundamentals/rest-apis

- *official*: [MDN: HTTP](https://developer.mozilla.org/en-US/docs/Web/HTTP)

### Git and the command line

Version your prompts, code and datasets. A comfortable terminal saves hours every week.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-version-control

- *book*: [Pro Git book](https://git-scm.com/book/en/v2)

## 2. How LLMs Work

### Overview *(rec)*

Knowing the basics of how a language model produces text explains most of its strengths and failures. You do not need the full math, just a solid mental model.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/how-llms-process-prompts

- *article*: [Large language model](https://en.wikipedia.org/wiki/Large_language_model)

### Tokens and tokenization

Models read tokens, not words. Token counts drive cost, context limits and some odd failures like miscounting letters.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/tokens-and-tokenization

### Transformers and attention

The architecture behind modern models. Attention lets every token look at the others to build meaning.

Lesson: https://algorithmxlr8.io/ai/engineering/home/pytorch/module-6-model-building/transformer-basics

- *article*: [Transformer (deep learning)](https://en.wikipedia.org/wiki/Transformer_(deep_learning_architecture))

### Pretraining and fine tuning

Models learn from huge text corpora, then are tuned to follow instructions and match human preferences.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/introduction-to-fine-tuning/pretraining-vs-fine-tuning

### Context windows

The maximum amount of text a model can consider at once. Quality can still drop on very long inputs, so test your own use case.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/context-windows

### Sampling parameters

Temperature, top p and max tokens shape how varied or deterministic the output is. Know what each really does.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/large-language-models-llms/temperature

### Hallucinations

Models can state false things confidently. Learn why it happens and the design patterns that reduce it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/rag-fundamentals/hallucinations

- *article*: [Hallucination (artificial intelligence)](https://en.wikipedia.org/wiki/Hallucination_(artificial_intelligence))

## 3. Model Landscape

### Overview *(rec)*

There are many model families and providers, and the best choice changes every few months. Learn how to compare them instead of memorising names.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/llm-apis-fundamentals/what-is-an-llm-api

### Closed hosted models

Frontier models from major labs reached through paid APIs. Usually the strongest for hard reasoning and tool use.

### Open weight models

Models whose weights you can download and run yourself. Good for privacy, customisation and cost control at scale.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/open-source-model-apis/hugging-face-inference-api

- *official*: [Hugging Face Hub](https://huggingface.co/models)

### Reasoning models

Models that spend extra tokens thinking before answering. They shine on math, code and planning but cost more and respond slower.

### Small and specialised models

Compact models can be cheaper and faster for narrow tasks like classification and extraction.

### Multimodal models

Models that understand images, audio, video and documents as well as text. Many real tasks start with a PDF or a screenshot.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/multimodal-deep-learning/vision-language-models

## 4. Using Model APIs

### Overview *(rec)*

Calling a model from code is the core skill of the job. Learn the raw API before adding any framework.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/llm-apis-fundamentals/what-is-an-llm-api

- *official*: [Anthropic API docs](https://docs.anthropic.com/)
- *official*: [OpenAI API docs](https://platform.openai.com/docs)
- *official*: [Google Gemini API docs](https://ai.google.dev/gemini-api/docs)

### Messages and roles

System, user and assistant messages structure a conversation. You send the full history on each call unless the provider manages state for you.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/anthropic-apis/messages-api

### Streaming responses

Stream tokens as they arrive so users see output immediately. It makes slow answers feel fast.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/openai-apis/streaming-responses

### Structured outputs

Ask for JSON that matches a schema and validate it in code. This turns free text into data your program can trust.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/openai-apis/structured-outputs

- *official*: [JSON Schema](https://json-schema.org/)

### Error handling and retries

Handle rate limits, timeouts and overloaded errors with backoff. Never assume a call succeeds.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/api-request-response/error-handling

### API keys and secrets

Keep keys on the server, rotate them and set spending limits. Leaked keys are a common and costly mistake.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/llm-apis-fundamentals/api-keys

### Batch and async APIs

Many providers offer cheaper batch processing for work that is not urgent, such as bulk classification.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/openai-apis/batch-apis

## 5. Prompt Engineering

### Overview *(rec)*

A prompt is the main interface to the model. Clear and tested prompts beat clever tricks.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/what-is-prompt-engineering

- *article*: [Prompt engineering](https://en.wikipedia.org/wiki/Prompt_engineering)
- *official*: [Anthropic prompt engineering guide](https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering/overview)

### Clear instructions

State the task, audience, format and constraints plainly. Give the reasons behind rules so the model can handle edge cases.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompting-fundamentals/instruction-prompting

### Few shot examples

Show two or three good input and output pairs to lock in format and tone. Pick diverse examples.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompting-fundamentals/few-shot-prompting

### Chain of thought and reasoning

Letting a model work step by step improves hard tasks. With reasoning models you often control effort rather than writing the steps.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/prompt-engineering-for-rag/chain-of-thought

### Prompt structure and templates

Separate instructions from data using clear delimiters or tags. Store prompts as versioned templates.

Lesson: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-prompts/prompt-templates

### Prompt injection basics

Untrusted text can contain instructions that hijack your prompt. Learn to treat all outside content as data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-security/prompt-injection

### More

#### checkpoint

Checkpoint: Model basics. You can call a model API with streaming and structured output and write prompts that you have tested on real examples.

## 6. Embeddings

### Overview *(rec)*

Embeddings turn text and other data into vectors so that similar meanings sit close together. They power search, clustering and retrieval.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/google-gemini-apis/embeddings

- *official*: [OpenAI: Embeddings guide](https://platform.openai.com/docs/guides/embeddings)
- *article*: [Word embedding](https://en.wikipedia.org/wiki/Word_embedding)

### What an embedding is

A list of numbers that captures meaning. Two texts about the same idea have vectors that point in similar directions.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/embeddings/what-are-embeddings

### Similarity metrics

Cosine similarity, dot product and Euclidean distance compare vectors. Match the metric to what your embedding model expects.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/embeddings/similarity-metrics

### Choosing an embedding model

Compare quality, dimensions, language support, max input length and price on your own data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/embeddings/embedding-models

### Chunking text

Split documents into pieces that carry complete ideas. Chunk size and overlap strongly affect retrieval quality.

Lesson: https://algorithmxlr8.io/ai/engineering/home/langgraph/rag-integration/chunking

## 7. Vector Databases

### Overview *(rec)*

Vector stores index embeddings for fast nearest neighbour search. Start simple and only add infrastructure when you need it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/vector-databases/what-is-a-vector-database

- *article*: [Vector database](https://en.wikipedia.org/wiki/Vector_database)

### pgvector *(rec)*

A Postgres extension that adds vector columns and indexes. A great default when you already run Postgres.

- *opensource*: [pgvector](https://github.com/pgvector/pgvector)

### Qdrant *(alt)*

An open source vector database with filtering and a managed cloud option.

### Pinecone *(alt)*

A fully managed vector database service that scales without server work.

### Weaviate *(alt)*

An open source vector database with built in hybrid search features.

### Chroma *(alt)*

A lightweight store that is easy to start with for prototypes and local work.

### Indexes and ANN search

HNSW and IVF indexes trade a little accuracy for large speed gains. Understand recall versus latency.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/ann-search-algorithms/hnsw

### Metadata filtering

Filter by tenant, date or document type before or during search. This is also how you enforce access control.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/vector-databases/metadata-filtering

## 8. Retrieval Augmented Generation

### Overview *(rec)*

RAG gives a model the right facts at question time by retrieving them from your own data. It is the most common pattern in business AI apps.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/rag-fundamentals/what-is-rag

- *article*: [Retrieval-augmented generation](https://en.wikipedia.org/wiki/Retrieval-augmented_generation)

### Ingestion pipeline

Parse files, clean text, chunk, embed and store with metadata. Plan for updates and deletions from day one.

### Document parsing

PDFs, tables and slides are messy. Good parsing often matters more than a fancier retriever.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/document-ingestion/pdf-parsing

### Retrieval and ranking

Fetch candidates by vector search then rerank with a stronger model to put the best passages first.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/fine-tuning-different-tasks/retrieval

### Fine tuning vs RAG *(opt)*

Use retrieval for facts that change and fine tuning for style, format or narrow skills. They can be combined.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/introduction-to-fine-tuning/fine-tuning-vs-rag

### Hybrid search

Combine keyword search such as BM25 with vectors. It catches exact names and codes that embeddings miss.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/retrieval/hybrid-search

### Query rewriting

Rewrite or expand the user question, or split it into sub questions, before searching.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/rag-prompting/query-rewriting

### Grounding and citations

Make the model answer from the supplied passages and point to sources. Let it say it does not know.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/rag-prompting/grounding-techniques

## 9. Tools and Function Calling

### Overview *(rec)*

Tool use lets a model request actions such as searching, querying a database or calling an API. Your code runs the tool and returns the result.

Lesson: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/tool-orchestration/tool-calling

- *official*: [Anthropic: Tool use](https://docs.anthropic.com/en/docs/build-with-claude/tool-use/overview)

### Defining tools

Give each tool a clear name, description and input schema. Good descriptions are the biggest factor in correct tool choice.

Lesson: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-tools/what-are-tools

### The tool call loop

The model asks, your code executes, you return the result and the model continues. Handle errors and limits in the loop.

Lesson: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/tool-orchestration/tool-calling

### Parallel tool calls

Models can request several independent calls at once. Run them concurrently to save time.

Lesson: https://algorithmxlr8.io/ai/engineering/home/langgraph/tool-calling/parallel-tool-calling

### Model Context Protocol

An open standard for exposing tools and data to AI apps through servers. It lets one tool work across many clients.

Lesson: https://algorithmxlr8.io/ai/engineering/home/mcp/introduction-to-mcp/what-is-mcp

- *official*: [Model Context Protocol](https://modelcontextprotocol.io/)

### Built in server tools

Providers offer hosted tools like web search and code execution. They save work but add less control.

Lesson: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-architecture/mcp-server-architecture

### Tool safety

Limit permissions, validate inputs and confirm risky actions with a human.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/ai-llm-security/tool-permission-sandboxing

## 10. AI Agents

### Overview *(rec)*

An agent lets the model decide the next step in a loop until a goal is met. Powerful but harder to control, so start with the simplest design that works.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/building-ai-applications-with-apis/ai-agents

- *article*: [Intelligent agent](https://en.wikipedia.org/wiki/Intelligent_agent)
- *article*: [Anthropic: Building effective agents](https://www.anthropic.com/engineering/building-effective-agents)

### Workflows vs agents

Fixed chains and routers are cheaper and more predictable than open loops. Use true agents only when the path cannot be known upfront.

Lesson: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/orchestration-fundamentals/workflow-vs-agent

### Planning and reasoning loops

Agents plan, act, observe and revise. Set step limits and clear stop conditions.

Lesson: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/agent-fundamentals/planning

### Memory and state

Keep short term context in the conversation and long term facts in storage. Summarise or trim to control growth.

Lesson: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/memory-patterns/long-term-memory

### Multi agent systems

Split work across specialised agents with an orchestrator. It helps with parallel research but adds cost and failure modes.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/building-ai-applications-with-apis/multi-agent-systems

### Coding and computer use agents

Agents that edit code, run commands or drive a browser. They need sandboxes and strong guardrails.

Lesson: https://algorithmxlr8.io/ai/engineering/home/langgraph/multi-agent-systems/coding-agent

### Human in the loop

Add approval steps for money, deletion and external messages. Trust grows with measured reliability.

Lesson: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/workflow-patterns/human-in-the-loop

### Agent frameworks *(alt)*

LangGraph, LlamaIndex, CrewAI and vendor SDKs speed up building. Learn what they hide before depending on them.

Lesson: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/popular-frameworks/langchain

- *official*: [LangChain documentation](https://python.langchain.com/docs/introduction/)

## 11. Evaluation

### Overview *(rec)*

You cannot improve what you do not measure. Evals are the test suite of AI engineering and the habit that separates demos from products.

Lesson: https://algorithmxlr8.io/ai/engineering/home/huggingface/module-5-training-models/evaluation

- *article*: [Anthropic: Define success criteria](https://docs.anthropic.com/en/docs/test-and-evaluate/develop-tests)

### Building a test set

Collect real inputs, edge cases and failures with expected outcomes. Start with 30 to 50 cases and keep growing it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/llm-evaluation-fundamentals/evaluation-datasets

### Automated metrics

Exact match, schema validity, retrieval recall and precision are cheap and reliable where they apply.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/rag-evaluation/retrieval-evaluation

### LLM as judge

Use a model to grade open ended answers against a rubric. Calibrate it against human labels before trusting it.

### RAG evaluation

Score retrieval and generation separately: did you fetch the right passages and did the answer stay faithful to them.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/rag-evaluation/end-to-end-rag-evaluation

### Agent evaluation

Check the final result and the steps taken. Track success rate, tool errors and number of steps.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/agent-prompting/agent-evaluation

### Regression testing

Run evals on every prompt, model or code change in CI. Catch silent quality drops early.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-evaluation/regression-testing

### More

#### checkpoint

Checkpoint: Working AI app. You can build a RAG or tool using app and prove with an eval set that it gets better when you change it.

## 12. Observability

### Overview *(rec)*

LLM apps fail in strange ways. Good traces and logs let you see exactly what the model saw and did.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/api-production-concepts/observability

### Tracing

Record every prompt, response, tool call and latency per request. This is your main debugging tool.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/monitoring-observability/tracing

- *official*: [OpenTelemetry](https://opentelemetry.io/docs/)

### Logging and privacy

Log enough to debug while masking personal data. Decide how long traces are kept.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/api-production-concepts/logging

### Monitoring quality

Sample live traffic for scoring and alert on drift, refusals and error spikes.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/model-deployment/monitoring

### Tracing platforms

Tools such as Langfuse and LangSmith give trace views, datasets and prompt management.

Lesson: https://algorithmxlr8.io/ai/engineering/home/langgraph/observability/langsmith-integration

- *opensource*: [Langfuse](https://github.com/langfuse/langfuse)

## 13. Safety and Guardrails

### Overview *(rec)*

AI products face new risks: manipulated prompts, leaked data and harmful output. Design defences in layers.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/system-prompt-design/guardrails

- *official*: [OWASP Top 10 for LLM Applications](https://genai.owasp.org/llm-top-10/)

### Prompt injection defence

Never let untrusted content trigger privileged actions. Separate data from instructions and limit tool access.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-security/prompt-injection

### Input and output filtering

Screen for abuse, personal data and policy violations using classifiers or rules before and after the model.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-security/output-filtering

### Data privacy

Know what each provider stores or trains on. Redact sensitive fields and use zero retention options when needed.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/security-abuse-prevention/pii-protection

### Moderation

Use moderation endpoints or custom classifiers to block unsafe content in user facing apps.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/harmful-content-safety/content-moderation

### Red teaming

Attack your own system with adversarial prompts and jailbreaks before users do.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-security/red-teaming

### Permissions and sandboxing

Give agents the least access needed and run code in isolated environments.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/ai-llm-security/tool-permission-sandboxing

- *article*: [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework)

## 14. Cost and Latency

### Overview *(rec)*

Good quality at a bad price or speed is still a bad product. Treat tokens and seconds as budgets.

Lesson: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/production-patterns/cost-optimization

### Token budgeting

Measure input and output tokens per request and set limits. Long prompts and long histories are the usual cost drivers.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/context-management/token-budgeting

### Prompt caching

Reuse a large stable prefix across calls to cut cost and time on repeated context.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-optimization/prompt-caching

- *official*: [Anthropic: Prompt caching](https://docs.anthropic.com/en/docs/build-with-claude/prompt-caching)

### Model routing

Send easy tasks to small cheap models and hard ones to strong models. A simple classifier can save most of the bill.

Lesson: https://algorithmxlr8.io/ai/engineering/home/langgraph/conditional-routing/llm-based-routing

### Latency tuning

Stream output, shorten prompts, run steps in parallel and choose faster models for interactive paths.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/rag-evaluation/latency

### Rate limits and quotas

Queue and throttle requests, and plan capacity for peak traffic.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/llm-apis-fundamentals/rate-limiting

## 15. Open Models and Hosting

### Overview *(rec)*

Running your own models gives control over data, cost and behaviour. It also brings real operational work.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/open-source-model-apis/hugging-face-inference-api

- *official*: [Hugging Face documentation](https://huggingface.co/docs)

### Running models locally

Tools like Ollama and llama.cpp run quantised models on a laptop. Perfect for prototyping and private data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/inference-serving/ollama

- *opensource*: [llama.cpp](https://github.com/ggml-org/llama.cpp)

### Serving engines

vLLM and similar engines batch requests and manage memory to serve many users per GPU.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/inference-serving/vllm

- *opensource*: [vLLM](https://github.com/vllm-project/vllm)

### Quantization

Lower precision weights shrink memory use with a small quality loss. Learn common formats and trade offs.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/inference-optimization/quantization

### Fine tuning with LoRA

Adapter methods tune a model on your data using modest hardware. Try prompting and RAG first.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/parameter-efficient-fine-tuning-peft/lora

### GPU basics

Memory size, bandwidth and batch size decide what you can serve. Rent cloud GPUs before buying any.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/training-infrastructure/gpu-fundamentals

### Licenses

Open weight does not always mean open source. Read the terms before commercial use.

## 16. Shipping AI Products

### Overview *(rec)*

A model call is a feature, not a product. Great AI products are designed around uncertainty.

### AI user experience

Show sources, allow edits and undo, set expectations and make it easy to give feedback.

### Backend architecture

Queues, background jobs, webhooks and streaming endpoints keep slow model work off the request path.

### Deployment and CI

Containerise, deploy with environment based keys and run evals before release.

Lesson: https://algorithmxlr8.io/ai/engineering/home/huggingface/module-9-deployment/model-serving

### Versioning and rollout

Pin model versions, roll out gradually and keep a rollback path as providers retire models.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/model-versioning

## 17. Beyond Text

### Overview *(opt)*

Voice, images and documents expand what you can build once the text basics are solid.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/google-gemini-apis/multimodal-inputs

### Speech to text and voice

Transcription and text to speech enable voice assistants. Latency is the hard part.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/multimodal-deep-learning/speech-models

### Image and video generation

Diffusion and related models create media. Learn prompting, moderation and licensing concerns.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/openai-apis/image-generation

### Document understanding

Extract fields from invoices, forms and scans with vision models and validation.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/building-ai-applications-with-apis/document-q-a

### More

#### checkpoint

Checkpoint: Production ready. You can ship an AI feature with evals, tracing, guardrails and a cost plan that you can explain to a team.

## FAQ

**Do I need a machine learning degree to become an AI engineer?**

No. Most AI engineering is software engineering plus a good understanding of how models behave. Strong Python or TypeScript, API skills and a habit of testing your work matter more than deep math. Learning the basics of how models work will still help you debug.

**Which model provider or framework should I learn first?**

Pick any one hosted provider and build with its raw API before using a framework. The concepts of messages, tokens, tools and structured output are the same everywhere. Frameworks come and go, so understand what they do for you first.

**Is RAG still needed now that context windows are huge?**

Yes in most cases. Long context helps, but retrieval keeps cost and latency down, lets you cite sources, respects access control and keeps knowledge fresh. Many production systems combine retrieval with long context and agent style search.

**How is this different from the data scientist or MLOps roles?**

Data scientists build and analyse models and MLOps engineers run training and serving infrastructure. An AI engineer mostly consumes existing models and focuses on the application layer: context, tools, evaluation and product quality. The roles overlap and many people grow between them.

## Related roadmaps

- [prompt-engineering](prompt-engineering.md)
- [python](python.md)
- [ai-data-scientist](ai-data-scientist.md)
- [mlops](mlops.md)

**isNew:** true

