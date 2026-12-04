# AI System Design

*Design LLM, RAG and Agent Systems*

Every AI system design lesson from across the AI course in one place: serving and inference, caching and resilience, scaling and cost, RAG and agent and workflow design, MCP platforms, observability, MLOps and secure deployment.

Source: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/foundations

**132 lessons in 11 modules.** The site builds this list from lessons that belong to other AI courses. So each link below opens the lesson inside the course folder that owns it. Nothing is copied twice.

## 01. Foundations of AI System Design

*Building blocks of LLM and agent apps* · 10 lessons · site: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/foundations

| # | Lesson | Lives in |
|---|---|---|
| 1 | [RAG Architecture](<../10 - RAG & Vector Search/01 - RAG Fundamentals/06 - RAG Architecture.md>) | 10 - RAG & Vector Search |
| 2 | [RAG Workflow](<../10 - RAG & Vector Search/01 - RAG Fundamentals/07 - RAG Workflow.md>) | 10 - RAG & Vector Search |
| 3 | [API Architecture](<../09 - Prompting & APIs/11 - LLM APIs Fundamentals/02 - API Architecture.md>) | 09 - Prompting & APIs |
| 4 | [Streaming APIs](<../09 - Prompting & APIs/11 - LLM APIs Fundamentals/09 - Streaming APIs.md>) | 09 - Prompting & APIs |
| 5 | [Fine-Tuning vs RAG](<../11 - Fine-Tuning/01 - Introduction to Fine-Tuning/05 - Fine-Tuning vs RAG.md>) | 11 - Fine-Tuning |
| 6 | [Anatomy of a Production AI Agent](<../22 - AI Agent Development/01 - Introduction to AI Agents/12 - Anatomy of a Production AI Agent.md>) | 22 - AI Agent Development |
| 7 | [Core Architecture of an AI Agent](<../22 - AI Agent Development/02 - AI Agent Architecture/01 - Core Architecture of an AI Agent.md>) | 22 - AI Agent Development |
| 8 | [Stateless vs Stateful Agents](<../22 - AI Agent Development/02 - AI Agent Architecture/10 - Stateless vs Stateful Agents.md>) | 22 - AI Agent Development |
| 9 | [Deterministic vs Probabilistic Execution](<../22 - AI Agent Development/02 - AI Agent Architecture/11 - Deterministic vs Probabilistic Execution.md>) | 22 - AI Agent Development |
| 10 | [Designing an Agent Architecture from Scratch](<../22 - AI Agent Development/02 - AI Agent Architecture/12 - Designing an Agent Architecture from Scratch.md>) | 22 - AI Agent Development |

## 02. LLM Serving and Inference

*Fast and efficient model serving* · 14 lessons · site: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/llm-serving-inference

| # | Lesson | Lives in |
|---|---|---|
| 1 | [Real-Time Inference](<../07 - Deep Learning Fundamentals/28 - Production Deep Learning/09 - Real-Time Inference.md>) | 07 - Deep Learning Fundamentals |
| 2 | [Streaming Inference](<../11 - Fine-Tuning/19 - Inference & Serving/09 - Streaming Inference.md>) | 11 - Fine-Tuning |
| 3 | [Batch Inference](<../07 - Deep Learning Fundamentals/28 - Production Deep Learning/08 - Batch Inference.md>) | 07 - Deep Learning Fundamentals |
| 4 | [API Serving](<../18 - Deployment & LLMOps/01 - Model Serving/04 - API Serving.md>) | 18 - Deployment & LLMOps |
| 5 | [Model Endpoints](<../18 - Deployment & LLMOps/01 - Model Serving/05 - Model Endpoints.md>) | 18 - Deployment & LLMOps |
| 6 | [Quantization](<../02 - Statistics & Probability/10 - ANN Search Mathematics/05 - Quantization.md>) | 02 - Statistics & Probability |
| 7 | [Batching](<../12 - MCP/04 - MCP Communication Protocol/07 - Batching.md>) | 12 - MCP |
| 8 | [Model Parallelism](<../11 - Fine-Tuning/12 - Distributed Training Techniques/02 - Model Parallelism.md>) | 11 - Fine-Tuning |
| 9 | [Request Batching](<../09 - Prompting & APIs/19 - API Production Concepts/01 - Request Batching.md>) | 09 - Prompting & APIs |
| 10 | [Async Processing](<../09 - Prompting & APIs/19 - API Production Concepts/03 - Async Processing.md>) | 09 - Prompting & APIs |
| 11 | [vLLM](<../09 - Prompting & APIs/16 - Open Source Model APIs/02 - vLLM.md>) | 09 - Prompting & APIs |
| 12 | [TGI](<../11 - Fine-Tuning/19 - Inference & Serving/07 - TGI.md>) | 11 - Fine-Tuning |
| 13 | [TensorRT-LLM](<../11 - Fine-Tuning/19 - Inference & Serving/06 - TensorRT-LLM.md>) | 11 - Fine-Tuning |
| 14 | [Ollama](<../09 - Prompting & APIs/16 - Open Source Model APIs/01 - Ollama.md>) | 09 - Prompting & APIs |

## 03. Caching, Rate Limits and Resilience

*Staying up when parts fail* · 11 lessons · site: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/caching-resilience

| # | Lesson | Lives in |
|---|---|---|
| 1 | [Caching](<../09 - Prompting & APIs/19 - API Production Concepts/04 - Caching.md>) | 09 - Prompting & APIs |
| 2 | [Embedding Cache](<../10 - RAG & Vector Search/15 - Production RAG/02 - Embedding Cache.md>) | 10 - RAG & Vector Search |
| 3 | [Response Cache](<../10 - RAG & Vector Search/15 - Production RAG/03 - Response Cache.md>) | 10 - RAG & Vector Search |
| 4 | [Rate Limiting](<../09 - Prompting & APIs/11 - LLM APIs Fundamentals/05 - Rate Limiting.md>) | 09 - Prompting & APIs |
| 5 | [Quotas](<../09 - Prompting & APIs/11 - LLM APIs Fundamentals/06 - Quotas.md>) | 09 - Prompting & APIs |
| 6 | [Load Balancing](<../09 - Prompting & APIs/19 - API Production Concepts/05 - Load Balancing.md>) | 09 - Prompting & APIs |
| 7 | [Retry Policies](<../09 - Prompting & APIs/19 - API Production Concepts/06 - Retry Policies.md>) | 09 - Prompting & APIs |
| 8 | [Circuit Breakers](<../09 - Prompting & APIs/19 - API Production Concepts/07 - Circuit Breakers.md>) | 09 - Prompting & APIs |
| 9 | [Fallback Pattern](<../14 - AI Agents & Tool Calling/09 - Reliability Patterns/04 - Fallback Pattern.md>) | 14 - AI Agents & Tool Calling |
| 10 | [Timeouts](<../12 - MCP/05 - Transport Mechanisms/09 - Timeouts.md>) | 12 - MCP |
| 11 | [Idempotency in Tool Execution](<../22 - AI Agent Development/04 - Tool Calling and Function Execution/14 - Idempotency in Tool Execution.md>) | 22 - AI Agent Development |

## 04. Scaling, Latency and Cost

*More users without a bigger bill* · 11 lessons · site: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/scaling-latency-cost

| # | Lesson | Lives in |
|---|---|---|
| 1 | [Scaling Strategies](<../10 - RAG & Vector Search/15 - Production RAG/16 - Scaling Strategies.md>) | 10 - RAG & Vector Search |
| 2 | [Latency Optimization](<../09 - Prompting & APIs/06 - Prompt Optimization/08 - Latency Optimization.md>) | 09 - Prompting & APIs |
| 3 | [Cost Optimization](<../09 - Prompting & APIs/06 - Prompt Optimization/07 - Cost Optimization.md>) | 09 - Prompting & APIs |
| 4 | [Scaling](<../18 - Deployment & LLMOps/08 - Production Systems/01 - Scaling.md>) | 18 - Deployment & LLMOps |
| 5 | [Autoscaling](<../18 - Deployment & LLMOps/08 - Production Systems/03 - Autoscaling.md>) | 18 - Deployment & LLMOps |
| 6 | [High Availability](<../12 - MCP/15 - Production MCP/11 - High Availability.md>) | 12 - MCP |
| 7 | [Disaster Recovery](<../12 - MCP/15 - Production MCP/12 - Disaster Recovery.md>) | 12 - MCP |
| 8 | [Multi-Tenancy](<../10 - RAG & Vector Search/15 - Production RAG/12 - Multi-Tenancy.md>) | 10 - RAG & Vector Search |
| 9 | [Horizontal Scaling](<../12 - MCP/15 - Production MCP/04 - Horizontal Scaling.md>) | 12 - MCP |
| 10 | [Scalability](<../15 - Orchestration Frameworks/07 - Production Orchestration/01 - Scalability.md>) | 15 - Orchestration Frameworks |
| 11 | [Context Window Management](<../22 - AI Agent Development/07 - Agent Memory and State Management/11 - Context Window Management.md>) | 22 - AI Agent Development |

## 05. RAG System Design

*Designing retrieval based assistants* · 14 lessons · site: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/rag-system-design

| # | Lesson | Lives in |
|---|---|---|
| 1 | [Real-Time Updates](<../10 - RAG & Vector Search/15 - Production RAG/07 - Real-Time Updates.md>) | 10 - RAG & Vector Search |
| 2 | [Incremental Indexing](<../10 - RAG & Vector Search/15 - Production RAG/08 - Incremental Indexing.md>) | 10 - RAG & Vector Search |
| 3 | [Versioning](<../10 - RAG & Vector Search/15 - Production RAG/09 - Versioning.md>) | 10 - RAG & Vector Search |
| 4 | [Access Control](<../10 - RAG & Vector Search/15 - Production RAG/11 - Access Control.md>) | 10 - RAG & Vector Search |
| 5 | [Chat with PDFs](<../10 - RAG & Vector Search/16 - RAG System Design/01 - Chat with PDFs.md>) | 10 - RAG & Vector Search |
| 6 | [Enterprise Search](<../10 - RAG & Vector Search/16 - RAG System Design/02 - Enterprise Search.md>) | 10 - RAG & Vector Search |
| 7 | [Customer Support Bot](<../10 - RAG & Vector Search/16 - RAG System Design/03 - Customer Support Bot.md>) | 10 - RAG & Vector Search |
| 8 | [Code Assistant](<../10 - RAG & Vector Search/16 - RAG System Design/04 - Code Assistant.md>) | 10 - RAG & Vector Search |
| 9 | [Research Assistant](<../10 - RAG & Vector Search/16 - RAG System Design/05 - Research Assistant.md>) | 10 - RAG & Vector Search |
| 10 | [Legal Assistant](<../10 - RAG & Vector Search/16 - RAG System Design/06 - Legal Assistant.md>) | 10 - RAG & Vector Search |
| 11 | [Healthcare Assistant](<../10 - RAG & Vector Search/16 - RAG System Design/07 - Healthcare Assistant.md>) | 10 - RAG & Vector Search |
| 12 | [Real-Time News Assistant](<../10 - RAG & Vector Search/16 - RAG System Design/08 - Real-Time News Assistant.md>) | 10 - RAG & Vector Search |
| 13 | [Multi-Agent RAG System](<../10 - RAG & Vector Search/16 - RAG System Design/09 - Multi-Agent RAG System.md>) | 10 - RAG & Vector Search |
| 14 | [Large-Scale Enterprise RAG](<../10 - RAG & Vector Search/16 - RAG System Design/10 - Large-Scale Enterprise RAG.md>) | 10 - RAG & Vector Search |

## 06. Agent System Design

*Runtimes, tools and memory for agents* · 13 lessons · site: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/agent-system-design

| # | Lesson | Lives in |
|---|---|---|
| 1 | [Designing an Agent Runtime](<../22 - AI Agent Development/03 - Building AI Agents from Scratch/02 - Designing an Agent Runtime.md>) | 22 - AI Agent Development |
| 2 | [Building a Reusable Agent Engine](<../22 - AI Agent Development/03 - Building AI Agents from Scratch/13 - Building a Reusable Agent Engine.md>) | 22 - AI Agent Development |
| 3 | [Tool Registry Architecture](<../22 - AI Agent Development/04 - Tool Calling and Function Execution/07 - Tool Registry Architecture.md>) | 22 - AI Agent Development |
| 4 | [Plan-and-Execute Architecture](<../22 - AI Agent Development/05 - Agent Planning and Task Decomposition/05 - Plan-and-Execute Architecture.md>) | 22 - AI Agent Development |
| 5 | [Designing a Memory Architecture](<../22 - AI Agent Development/07 - Agent Memory and State Management/17 - Designing a Memory Architecture.md>) | 22 - AI Agent Development |
| 6 | [Persistent Agent State](<../22 - AI Agent Development/07 - Agent Memory and State Management/10 - Persistent Agent State.md>) | 22 - AI Agent Development |
| 7 | [Memory Isolation Between Users](<../22 - AI Agent Development/07 - Agent Memory and State Management/15 - Memory Isolation Between Users.md>) | 22 - AI Agent Development |
| 8 | [Shared Memory in Multi-Agent Systems](<../22 - AI Agent Development/07 - Agent Memory and State Management/16 - Shared Memory in Multi-Agent Systems.md>) | 22 - AI Agent Development |
| 9 | [Framework Selection Criteria](<../22 - AI Agent Development/08 - Agent Frameworks/13 - Framework Selection Criteria.md>) | 22 - AI Agent Development |
| 10 | [Multi-Agent Systems](<../09 - Prompting & APIs/20 - Building AI Applications with APIs/07 - Multi-Agent Systems.md>) | 09 - Prompting & APIs |
| 11 | [Distributed Agents](<../14 - AI Agents & Tool Calling/10 - Production Patterns/02 - Distributed Agents.md>) | 14 - AI Agents & Tool Calling |
| 12 | [Stateful Agents](<../14 - AI Agents & Tool Calling/10 - Production Patterns/03 - Stateful Agents.md>) | 14 - AI Agents & Tool Calling |
| 13 | [Event-Driven Agents](<../14 - AI Agents & Tool Calling/10 - Production Patterns/04 - Event-Driven Agents.md>) | 14 - AI Agents & Tool Calling |

## 07. Workflow and Orchestration Design

*Pipelines that survive failures* · 10 lessons · site: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/workflow-orchestration-design

| # | Lesson | Lives in |
|---|---|---|
| 1 | [Workflows vs Autonomous Agents](<../22 - AI Agent Development/09 - Agentic Workflows and Orchestration/02 - Workflows vs Autonomous Agents.md>) | 22 - AI Agent Development |
| 2 | [Orchestrator-Worker Pattern](<../22 - AI Agent Development/09 - Agentic Workflows and Orchestration/07 - Orchestrator-Worker Pattern.md>) | 22 - AI Agent Development |
| 3 | [Graph-Based Orchestration](<../22 - AI Agent Development/09 - Agentic Workflows and Orchestration/11 - Graph-Based Orchestration.md>) | 22 - AI Agent Development |
| 4 | [Event-Driven Agent Workflows](<../22 - AI Agent Development/09 - Agentic Workflows and Orchestration/12 - Event-Driven Agent Workflows.md>) | 22 - AI Agent Development |
| 5 | [Workflow State Persistence](<../22 - AI Agent Development/09 - Agentic Workflows and Orchestration/13 - Workflow State Persistence.md>) | 22 - AI Agent Development |
| 6 | [Workflow Retries and Recovery](<../22 - AI Agent Development/09 - Agentic Workflows and Orchestration/14 - Workflow Retries and Recovery.md>) | 22 - AI Agent Development |
| 7 | [Workflow Scheduling](<../22 - AI Agent Development/09 - Agentic Workflows and Orchestration/15 - Workflow Scheduling.md>) | 22 - AI Agent Development |
| 8 | [Designing Complex Agent Pipelines](<../22 - AI Agent Development/09 - Agentic Workflows and Orchestration/16 - Designing Complex Agent Pipelines.md>) | 22 - AI Agent Development |
| 9 | [Distributed Execution](<../15 - Orchestration Frameworks/07 - Production Orchestration/02 - Distributed Execution.md>) | 15 - Orchestration Frameworks |
| 10 | [Queue-Based Workflows](<../15 - Orchestration Frameworks/07 - Production Orchestration/03 - Queue-Based Workflows.md>) | 15 - Orchestration Frameworks |

## 08. MCP and Tool Platform Design

*Tool servers shared by many agents* · 10 lessons · site: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/mcp-tool-platform-design

| # | Lesson | Lives in |
|---|---|---|
| 1 | [MCP Host Architecture](<../12 - MCP/03 - MCP Architecture/01 - MCP Host Architecture.md>) | 12 - MCP |
| 2 | [MCP Server Architecture](<../12 - MCP/03 - MCP Architecture/02 - MCP Server Architecture.md>) | 12 - MCP |
| 3 | [Multi-Server Architecture](<../12 - MCP/03 - MCP Architecture/08 - Multi-Server Architecture.md>) | 12 - MCP |
| 4 | [Session Management](<../12 - MCP/03 - MCP Architecture/05 - Session Management.md>) | 12 - MCP |
| 5 | [Design an MCP Server](<../12 - MCP/18 - System Design & Interview Topics/01 - Design an MCP Server.md>) | 12 - MCP |
| 6 | [Design a Multi-Tool AI Agent using MCP](<../12 - MCP/18 - System Design & Interview Topics/02 - Design a Multi-Tool AI Agent using MCP.md>) | 12 - MCP |
| 7 | [How to Scale MCP Servers](<../12 - MCP/18 - System Design & Interview Topics/06 - How to Scale MCP Servers.md>) | 12 - MCP |
| 8 | [Multi-Tenant MCP Systems](<../12 - MCP/18 - System Design & Interview Topics/08 - Multi-Tenant MCP Systems.md>) | 12 - MCP |
| 9 | [Enterprise MCP Architecture](<../12 - MCP/18 - System Design & Interview Topics/09 - Enterprise MCP Architecture.md>) | 12 - MCP |
| 10 | [Security Challenges in MCP](<../12 - MCP/18 - System Design & Interview Topics/07 - Security Challenges in MCP.md>) | 12 - MCP |

## 09. Observability and Evaluation in Production

*Tracing, metrics and quality checks* · 13 lessons · site: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/observability-evaluation

| # | Lesson | Lives in |
|---|---|---|
| 1 | [Logging](<../09 - Prompting & APIs/19 - API Production Concepts/10 - Logging.md>) | 09 - Prompting & APIs |
| 2 | [Metrics](<../18 - Deployment & LLMOps/05 - Monitoring & Observability/02 - Metrics.md>) | 18 - Deployment & LLMOps |
| 3 | [Tracing](<../15 - Orchestration Frameworks/06 - Reliability & Observability/02 - Tracing.md>) | 15 - Orchestration Frameworks |
| 4 | [Latency Monitoring](<../18 - Deployment & LLMOps/05 - Monitoring & Observability/04 - Latency Monitoring.md>) | 18 - Deployment & LLMOps |
| 5 | [Cost Monitoring](<../18 - Deployment & LLMOps/05 - Monitoring & Observability/05 - Cost Monitoring.md>) | 18 - Deployment & LLMOps |
| 6 | [Error Monitoring](<../18 - Deployment & LLMOps/05 - Monitoring & Observability/06 - Error Monitoring.md>) | 18 - Deployment & LLMOps |
| 7 | [Continuous Evaluation](<../18 - Deployment & LLMOps/06 - Evaluation & Reliability/01 - Continuous Evaluation.md>) | 18 - Deployment & LLMOps |
| 8 | [A/B Testing](<../06 - Machine Learning Fundamentals/24 - Production Machine Learning/06 - A-B Testing.md>) | 06 - Machine Learning Fundamentals |
| 9 | [Drift Detection](<../06 - Machine Learning Fundamentals/23 - Model Deployment/08 - Drift Detection.md>) | 06 - Machine Learning Fundamentals |
| 10 | [Feedback Loops](<../18 - Deployment & LLMOps/06 - Evaluation & Reliability/04 - Feedback Loops.md>) | 18 - Deployment & LLMOps |
| 11 | [Rollbacks](<../18 - Deployment & LLMOps/06 - Evaluation & Reliability/05 - Rollbacks.md>) | 18 - Deployment & LLMOps |
| 12 | [Guardrails](<../09 - Prompting & APIs/05 - System Prompt Design/02 - Guardrails.md>) | 09 - Prompting & APIs |
| 13 | [Human Approval](<../14 - AI Agents & Tool Calling/09 - Reliability Patterns/06 - Human Approval.md>) | 14 - AI Agents & Tool Calling |

## 10. MLOps and Training Platform Design

*Data, training and release pipelines* · 15 lessons · site: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/mlops-training-platform

| # | Lesson | Lives in |
|---|---|---|
| 1 | [ML Pipelines](<../06 - Machine Learning Fundamentals/24 - Production Machine Learning/01 - ML Pipelines.md>) | 06 - Machine Learning Fundamentals |
| 2 | [Data Pipelines](<../06 - Machine Learning Fundamentals/24 - Production Machine Learning/02 - Data Pipelines.md>) | 06 - Machine Learning Fundamentals |
| 3 | [Feature Stores](<../06 - Machine Learning Fundamentals/24 - Production Machine Learning/03 - Feature Stores.md>) | 06 - Machine Learning Fundamentals |
| 4 | [Model Registry](<../06 - Machine Learning Fundamentals/24 - Production Machine Learning/05 - Model Registry.md>) | 06 - Machine Learning Fundamentals |
| 5 | [CI/CD for ML](<../06 - Machine Learning Fundamentals/24 - Production Machine Learning/07 - CI-CD for ML.md>) | 06 - Machine Learning Fundamentals |
| 6 | [Prompt Versioning](<../09 - Prompting & APIs/05 - System Prompt Design/09 - Prompt Versioning.md>) | 09 - Prompting & APIs |
| 7 | [Model Versioning](<../06 - Machine Learning Fundamentals/24 - Production Machine Learning/09 - Model Versioning.md>) | 06 - Machine Learning Fundamentals |
| 8 | [Distributed Training](<../07 - Deep Learning Fundamentals/29 - MLOps for Deep Learning/06 - Distributed Training.md>) | 07 - Deep Learning Fundamentals |
| 9 | [Multi-GPU Training](<../07 - Deep Learning Fundamentals/29 - MLOps for Deep Learning/08 - Multi-GPU Training.md>) | 07 - Deep Learning Fundamentals |
| 10 | [Retraining Pipelines](<../11 - Fine-Tuning/20 - Production Fine-Tuning/08 - Retraining Pipelines.md>) | 11 - Fine-Tuning |
| 11 | [Deployment Strategies](<../11 - Fine-Tuning/20 - Production Fine-Tuning/10 - Deployment Strategies.md>) | 11 - Fine-Tuning |
| 12 | [How Much GPU is Needed?](<../11 - Fine-Tuning/22 - Interview & System Design Topics/05 - How Much GPU is Needed-.md>) | 11 - Fine-Tuning |
| 13 | [How to Fine-Tune a 70B Model?](<../11 - Fine-Tuning/22 - Interview & System Design Topics/06 - How to Fine-Tune a 70B Model-.md>) | 11 - Fine-Tuning |
| 14 | [How to Deploy Fine-Tuned Models?](<../11 - Fine-Tuning/22 - Interview & System Design Topics/09 - How to Deploy Fine-Tuned Models-.md>) | 11 - Fine-Tuning |
| 15 | [How to Build an Enterprise Fine-Tuning Pipeline?](<../11 - Fine-Tuning/22 - Interview & System Design Topics/10 - How to Build an Enterprise Fine-Tuning Pipeline-.md>) | 11 - Fine-Tuning |

## 11. Deployment and Security

*Shipping AI services safely* · 11 lessons · site: https://algorithmxlr8.io/ai/engineering/home/ai-system-design/deployment-security

| # | Lesson | Lives in |
|---|---|---|
| 1 | [Docker](<../18 - Deployment & LLMOps/02 - Deployment/01 - Docker.md>) | 18 - Deployment & LLMOps |
| 2 | [Kubernetes](<../18 - Deployment & LLMOps/02 - Deployment/02 - Kubernetes.md>) | 18 - Deployment & LLMOps |
| 3 | [Serverless Deployment](<../18 - Deployment & LLMOps/02 - Deployment/03 - Serverless Deployment.md>) | 18 - Deployment & LLMOps |
| 4 | [GPU Deployment](<../18 - Deployment & LLMOps/02 - Deployment/04 - GPU Deployment.md>) | 18 - Deployment & LLMOps |
| 5 | [CI/CD for LLMs](<../18 - Deployment & LLMOps/02 - Deployment/05 - CI-CD for LLMs.md>) | 18 - Deployment & LLMOps |
| 6 | [Authentication](<../09 - Prompting & APIs/11 - LLM APIs Fundamentals/03 - Authentication.md>) | 09 - Prompting & APIs |
| 7 | [Authorization](<../12 - MCP/12 - Authentication & Security/02 - Authorization.md>) | 12 - MCP |
| 8 | [Secrets Management](<../12 - MCP/12 - Authentication & Security/06 - Secrets Management.md>) | 12 - MCP |
| 9 | [Audit Trails](<../18 - Deployment & LLMOps/07 - Security & Governance/05 - Audit Trails.md>) | 18 - Deployment & LLMOps |
| 10 | [Multi-Tenant Security](<../20 - Security/08 - Monitoring & Governance/05 - Multi-Tenant Security.md>) | 20 - Security |
| 11 | [Supply Chain Security](<../20 - Security/07 - Infrastructure Security/05 - Supply Chain Security.md>) | 20 - Security |
