# AlgorithmXlr8.io: Full Site Map and Repo Finder

This file shows how [algorithmxlr8.io](https://algorithmxlr8.io/) arranges every course, menu and section, and where each one lives in this repo.

It was built on 2026-12-04 from the live site: every top menu in all 5 tracks, the home page, the footer and the site's own route list.

---

## Contents

1. [How to find anything in 10 seconds](#1-how-to-find-anything-in-10-seconds)
2. [Status legend](#2-status-legend)
3. [The big picture: 5 tracks](#3-the-big-picture-5-tracks)
4. [How every page on the site is laid out](#4-how-every-page-on-the-site-is-laid-out)
5. [Track 1: SDE (the default track)](#5-track-1-sde-the-default-track)
6. [Track 2: AI Engineer](#6-track-2-ai-engineer)
7. [Track 3: DevOps](#7-track-3-devops)
8. [Track 4: Blockchain](#8-track-4-blockchain)
9. [Track 5: Aptitude / Reasoning](#9-track-5-aptitude--reasoning)
10. [Home page sections, top to bottom](#10-home-page-sections-top-to-bottom)
11. [Footer links](#11-footer-links)
12. [Pages that are not in any top menu](#12-pages-that-are-not-in-any-top-menu)
13. [Repo folder tree](#13-repo-folder-tree)
14. [A to Z topic finder](#14-a-to-z-topic-finder)
15. [What is missing, and why](#15-what-is-missing-and-why)
16. [Site menu vs repo folder: differences](#16-site-menu-vs-repo-folder-differences)
17. [Rules this repo follows](#17-rules-this-repo-follows)
18. [Search tips](#18-search-tips)

---

## 1. How to find anything in 10 seconds

| You know... | Do this |
|---|---|
| The topic name (e.g. "Kafka", "Sliding Window") | Look in the [A to Z topic finder](#14-a-to-z-topic-finder) |
| Where it sits on the site menu | Find the track below, then the menu, then the column |
| Only a word from inside a lesson | Use GitHub search (see [Search tips](#18-search-tips)) |
| The site URL | Match the URL start in the tables below (e.g. `/hld` → System Design) |

Every course folder has a `README.md` that lists all of its lessons in the site's order, with links. Open the folder and the list shows up.

---

## 2. Status legend

| Mark | Meaning |
|---|---|
| ✅ | Fully in this repo |
| ⚠️ | In this repo, but some pages are empty on the site itself ("not written yet on the site") |
| ❌ | Not downloaded yet |
| 🔗 | Lives on another website (only a link) |

---

## 3. The big picture: 5 tracks

The site has a **track switch** button at the top right (next to the theme button). It shows `SDE` by default. Each track has its own home page and its own top menu.

| # | Track | Home URL | Top menus | In repo |
|---|---|---|---|---|
| 1 | **SDE** | [/](https://algorithmxlr8.io/) | System Design · Data Structures & Algorithms · Software Engineer Bucket · Engineering Newsletter | ✅ (except newsletter) |
| 2 | **AI Engineer** | [/ai/engineering/home](https://algorithmxlr8.io/ai/engineering/home) | AI Engineering · AI Agent Development · Engineering Newsletter | ❌ (only Python, which is shared) |
| 3 | **DevOps** | [/devops/engineering/home](https://algorithmxlr8.io/devops/engineering/home) | DevOps Engineering (Complete One) · DevOps Engineer Bucket · Engineering Newsletter | ✅ |
| 4 | **Blockchain** | [/blockchain/engineering/home](https://algorithmxlr8.io/blockchain/engineering/home) | Blockchain Fundamentals · Cryptography & Security · Engineering Newsletter | ❌ |
| 5 | **Aptitude / Reasoning** | [/aptitude-reasoning](https://algorithmxlr8.io/aptitude-reasoning) | Master Concepts · Practice Aptitude · Practice Reasoning · Practice Verbal | ❌ |

```
algorithmxlr8.io
├── SDE ────────────── System Design │ DSA │ Software Engineer Bucket │ Newsletter
├── AI Engineer ────── AI Engineering │ AI Agent Development │ Newsletter
├── DevOps ─────────── DevOps Engineering │ DevOps Engineer Bucket │ Newsletter
├── Blockchain ─────── Blockchain Fundamentals │ Cryptography & Security │ Newsletter
└── Aptitude/Reasoning Master Concepts │ Practice Aptitude │ Practice Reasoning │ Practice Verbal
```

---

## 4. How every page on the site is laid out

```
┌──────────────────────────────────────────────────────────────────────────────────────┐
│ Blue bar: "Master Your Software Engineering Interview In A Systematic Way ..."        │
├──────────────────────────────────────────────────────────────────────────────────────┤
│ [Logo AlgorithmXlr8.io]  Menu 1 ˅  Menu 2 ˅  Menu 3 ˅  Menu 4 ˅   [icons] [SDE ˅] [☾] [Planly] [G] │
├──────────────────────────────────────────────────────────────────────────────────────┤
│                         page content                                                 │
├──────────────────────────────────────────────────────────────────────────────────────┤
│ footer: course links, labs, Planly, socials, legal                                   │
└──────────────────────────────────────────────────────────────────────────────────────┘
```

| Part | What it is |
|---|---|
| Blue bar | One line of text. It changes per track ("Master AI Engineering ...", "Master DevOps & Cloud Engineering ..."). |
| Logo | "AlgorithmXlr8.io", "BUILT BY ENGINEER, FOR ENGINEERS". Goes to the track home. |
| Top menus | Each menu has a title and a small grey line under it. A `˅` means it opens a big panel on **hover**. No `˅` means a direct link. |
| Icon group | Mobile app (`/mobile-app`), GitHub, Medium, CodEyes.in (profile tracker), InterviewXlr8.io (AI mock interviews). |
| Track switch | `SDE` / `AI Engineer` / `DevOps` / `Blockchain` / `Aptitude / Reasoning`. |
| Theme button | Dark / light. |
| Planly | Builds a day-by-day study plan. |
| `G` | Your profile (signed in). |
| Search | On every home page: "Search ..." box, opened with **Ctrl K**. The hint text rotates (Kafka, Docker, Sliding Window, Rate Limiting, AI Agents...). |

A "NEW" red tag marks new courses in the menus. A blue "TOP QUESTIONS →" button under a course opens its interview question bank.

---

## 5. Track 1: SDE (the default track)

### 5.1 Menu "System Design" (subtitle: System Design (Complete One))

The panel has 4 columns.

| Column | Item (as on site) | Grey line on site | Site URL | Repo folder | Pages | Status |
|---|---|---|---|---|---|---|
| LOW LEVEL DESIGN | Master Low Level Design | Classes, Patterns & OOP Design | [/lld](https://algorithmxlr8.io/lld) | [System Design/01 - Master Low Level Design](<System Design/01 - Master Low Level Design>) | 143 | ✅ |
| LOW LEVEL DESIGN | Low Level Design Interview Approach & Practice | Problems of low level design, to know how to approach in an interview | [/lld-problems](https://algorithmxlr8.io/lld-problems) | [System Design/02 - Low Level Design Interview Practice](<System Design/02 - Low Level Design Interview Practice>) | 43 | ⚠️ 6 empty on site |
| HIGH LEVEL DESIGN | Master High Level Design | Scalability, Architecture & Tradeoffs | [/hld](https://algorithmxlr8.io/hld) | [System Design/03 - Master High Level Design](<System Design/03 - Master High Level Design>) | 330 | ✅ |
| HIGH LEVEL DESIGN | High Level Design Interview Approach & Practice | Curated HLD practice problems | [/hld-problems](https://algorithmxlr8.io/hld-problems) | [System Design/04 - High Level Design Interview Practice](<System Design/04 - High Level Design Interview Practice>) | 55 | ✅ |
| HIGH LEVEL DESIGN | System Design For Frontend Engineers `NEW` | Frontend Architecture, SSR vs CSR, State Management, Web Vitals & Micro Frontends | [/frontend-system-design](https://algorithmxlr8.io/frontend-system-design) | [System Design/05 - System Design For Frontend Engineers](<System Design/05 - System Design For Frontend Engineers>) | 258 | ✅ |
| HIGH LEVEL DESIGN | API Design | REST, GraphQL, gRPC, Versioning & Pagination | [/api-design](https://algorithmxlr8.io/api-design) | [System Design/06 - API Design](<System Design/06 - API Design>) | 96 | ✅ |
| HIGH LEVEL DESIGN | Database Design | Schemas, Indexing, Normalization & Sharding | [/database-design](https://algorithmxlr8.io/database-design) | [System Design/07 - Database Design](<System Design/07 - Database Design>) | 81 | ✅ |
| SYSTEM DESIGN EDGE CORE | System Design Scenarios | Last-Minute Interview Revision | [/system-design-scenario](https://algorithmxlr8.io/system-design-scenario) | [System Design/08 - System Design Scenarios](<System Design/08 - System Design Scenarios>) (sub-folders `HLD` 7, `LLD` 9) | 104 | ✅ |
| SYSTEM DESIGN EDGE CORE | System Design Patterns | Reusable In Production & Interview | [/system-design/interview-pattern](https://algorithmxlr8.io/system-design/interview-pattern) | [System Design/09 - System Design Patterns](<System Design/09 - System Design Patterns>) | 20 | ✅ |
| SYSTEM DESIGN EDGE CORE | Master Concurrent Interview `NEW` | Threads Locks & Race Conditions | [/concurrency/introduction-to-concurrency](https://algorithmxlr8.io/concurrency/introduction-to-concurrency) | [System Design/10 - Master Concurrent Interview](<System Design/10 - Master Concurrent Interview>) | 95 | ⚠️ modules 02 and 08 are empty on site |
| CODE COMPREHENSIVE PRACTICE | Real Backend Problem Solving | Debug a real backend bug, a production incident under time pressure | [/system-design/real-backend-problem-solving](https://algorithmxlr8.io/system-design/real-backend-problem-solving) | [System Design/11 - Real Backend Problem Solving](<System Design/11 - Real Backend Problem Solving>) (Level 1 to 4) | 64 | ✅ |
| CODE COMPREHENSIVE PRACTICE | Repository Based Problem Solving | A full multi-file project, fix bugs across files until every test passes | [/system-design/repository-based-problem-solving](https://algorithmxlr8.io/system-design/repository-based-problem-solving) | [System Design/12 - Repository Based Problem Solving](<System Design/12 - Repository Based Problem Solving>) (Featured + Level 1 to 4) | 70 | ✅ |

Overview of the whole System Design folder: [System Design/README.md](<System Design/README.md>).

### 5.2 Menu "Data Structures & Algorithms" (subtitle: Master DSA Patterns & Core Concepts)

The panel has 2 columns.

| Column | Item | Grey line on site | Site URL | Repo folder | Count | Status |
|---|---|---|---|---|---|---|
| MASTER DSA PATTERN | **Master DSA with Patterns** (blue, highlighted) | Master DSA Patterns & Core Concepts | [/dsa-patterns](https://algorithmxlr8.io/dsa-patterns) (first lesson [/dsa-topic/how-to-solve-dsa-problems](https://algorithmxlr8.io/dsa-topic/how-to-solve-dsa-problems)) | [dsa](<dsa>) | 35 topics, 152 lessons + videos (linked) | ✅ |
| INTERVIEW SHEETS FOR DSA | DSA-31 Sheet | Solve All Pattern Problems with Concept Maps | [/algorithmxlr8/dsa-sheet](https://algorithmxlr8.io/algorithmxlr8/dsa-sheet) | [DSA Practice/01 - DSA-31 Sheet](<DSA Practice/01 - DSA-31 Sheet>) | 743 problems | ✅ |
| INTERVIEW SHEETS FOR DSA | CF-18 Sheet | Solve Patterns Wise Competitive Problems | [/algorithmxlr8/cf-sheet](https://algorithmxlr8.io/algorithmxlr8/cf-sheet) | [DSA Practice/02 - CF-18 Sheet](<DSA Practice/02 - CF-18 Sheet>) | 420 problems | ✅ |
| INTERVIEW SHEETS FOR DSA | Quick Revision (Before Interview) | Last-Min Interview Problems (If Less Time Remaining) | [/dsa-quick-revision](https://algorithmxlr8.io/dsa-quick-revision) | [DSA Practice/03 - Quick Revision (Before Interview)](<DSA Practice/03 - Quick Revision (Before Interview)>) | 290 problems | ✅ |
| INTERVIEW SHEETS FOR DSA | Company-specific Problems | Most Asked Companies DSA Problems, Pattern wise | [/dsa-companies](https://algorithmxlr8.io/dsa-companies) | [DSA Practice/04 - Company-specific Problems](<DSA Practice/04 - Company-specific Problems>) (one file per company, e.g. `Amazon.md`) | 42 companies, 1,669 problems | ✅ |
| (opened from sheets) | Problem solution pages | Written solution + code per problem (`/solve-dsa/<slug>`) | [/practice](https://algorithmxlr8.io/practice) | [DSA Practice/00 - Problem Solutions](<DSA Practice/00 - Problem Solutions>) (sorted by topic) | 1,104 | ✅ |

Overview: [DSA Practice/README.md](<DSA Practice/README.md>) and [dsa/README.md](<dsa/README.md>).

The 35 pattern topics, in site order: Programming Fundamentals, Confusion With Language, DSA Introduction & Warm Up, Big O Notation, Arrays, Strings, Bit Manipulation, Hash Tables, Two Pointers, Prefix Sum, Sliding Window, Kadane's Algorithm, Matrix, Linked List, Stacks, Queues, Deque, Sorting, Recursion & Backtracking, Divide and Conquer, Binary Search, Binary Tree, BST - Ordered Set, Tries, Fenwick Tree (Binary Indexed Tree), Segment Tree, Sparse Table, Heaps, Intervals, Data Structure Design, Greedy, Graphs, Dynamic Programming, Maths - Geometry, Advanced Topics. Folders are `dsa/01 - ...` to `dsa/35 - ...` in the same order.

### 5.3 Menu "Software Engineer Bucket" (subtitle: Interview Preparation & Concepts)

The panel has 6 columns.

| Column | Item | Grey line on site | Site URL | Repo folder | Pages | Status |
|---|---|---|---|---|---|---|
| Programming Languages | C++ | Pointers, Memory Management & Systems Interviews | [/languages/cpp](https://algorithmxlr8.io/languages/cpp) | [C++](<C++>) (repo root) | 25 modules, 148 | ✅ |
| Programming Languages | Java | OOP, JVM Internals & Enterprise Interviews | [/languages/java](https://algorithmxlr8.io/languages/java) | [Java](<Java>) (repo root) | 25 modules, 204 | ✅ |
| Programming Languages | Python | Scripting, Data Structures & Backend Interviews | [/languages/python](https://algorithmxlr8.io/languages/python) | [Python](<Python>) (repo root) | 25 modules, 161 | ✅ |
| Programming Languages | JavaScript | Closures, Async & Frontend Interviews | [/languages/javascript](https://algorithmxlr8.io/languages/javascript) | [Software Engineer/01 - Programming Languages/01 - JavaScript](<Software Engineer/01 - Programming Languages/01 - JavaScript>) | 245 | ✅ |
| Programming Languages | Go `NEW` | Concurrency, Goroutines & Systems Interviews | [/languages/go](https://algorithmxlr8.io/languages/go) | [Software Engineer/01 - Programming Languages/02 - Go](<Software Engineer/01 - Programming Languages/02 - Go>) | 147 | ✅ |
| Programming Languages | C# `NEW` | .NET, LINQ, Async & Backend Interviews | [/languages/csharp](https://algorithmxlr8.io/languages/csharp) | [Software Engineer/01 - Programming Languages/03 - C#](<Software Engineer/01 - Programming Languages/03 - C%23>) | 147 | ✅ |
| CS Fundamentals | Operating System + TOP QUESTIONS → | Processes, Threads, Memory & Concurrency | [/software-engineer/cs-core/operating-system](https://algorithmxlr8.io/software-engineer/cs-core/operating-system) | [Software Engineer/02 - CS Fundamentals/01 - Operating System](<Software Engineer/02 - CS Fundamentals/01 - Operating System>) (top questions in `00 - Top Questions`) | 97 + 84 | ✅ |
| CS Fundamentals | Computer Networks + TOP QUESTIONS → | OSI, TCP/IP, DNS & Core Protocols | [/software-engineer/cs-core/computer-networking](https://algorithmxlr8.io/software-engineer/cs-core/computer-networking) | [Software Engineer/02 - CS Fundamentals/02 - Computer Networks](<Software Engineer/02 - CS Fundamentals/02 - Computer Networks>) | 57 + 52 | ✅ |
| CS Fundamentals | DBMS & SQL + TOP QUESTIONS → | Queries, Indexing, Transactions & Normalization | [/software-engineer/cs-core/dbms-sql](https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql) | [Software Engineer/02 - CS Fundamentals/03 - DBMS & SQL](<Software Engineer/02 - CS Fundamentals/03 - DBMS & SQL>) | 87 + 76 | ✅ |
| Engineering Tools | Git | Branching, Merging & Version Control | [/software-engineer/cs-core/git](https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-version-control) | [Software Engineer/03 - Engineering Tools/01 - Git](<Software Engineer/03 - Engineering Tools/01 - Git>) | 200 | ✅ |
| Engineering Tools | Linux | Shell, Permissions & Process Management | [/software-engineer/cs-core/linux](https://algorithmxlr8.io/software-engineer/cs-core/linux/what-is-linux) | [Software Engineer/03 - Engineering Tools/02 - Linux](<Software Engineer/03 - Engineering Tools/02 - Linux>) | 224 | ✅ |
| Engineering Tools | Bash | Scripting & Automation Basics | [/software-engineer/cs-core/bash](https://algorithmxlr8.io/software-engineer/cs-core/bash) | [Software Engineer/03 - Engineering Tools/03 - Bash](<Software Engineer/03 - Engineering Tools/03 - Bash>) | 74 | ✅ |
| Behavioural Interview | Behavioural Interview + TOP QUESTIONS → | STAR Stories, Leadership & HR Round Prep | [/software-engineer/cs-core/behavioral-interview](https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview) | [Software Engineer/04 - Behavioural Interview](<Software Engineer/04 - Behavioural Interview>) (top questions in `00 - Top Questions`) | 95 + 50 | ✅ |
| Backend Engineering | Spring Boot & Microservices A to Z | Spring Core to Production Microservices in 42 Modules | [/software-engineer/spring/start/spring-boot-microservices-a-to-z](https://algorithmxlr8.io/software-engineer/spring/start/spring-boot-microservices-a-to-z) | [Software Engineer/05 - Backend Engineering/01 - Spring Boot & Microservices](<Software Engineer/05 - Backend Engineering/01 - Spring Boot & Microservices>) | 959 | ⚠️ "Spring Basics" (14) empty on site |
| Backend Engineering | Kafka A to Z | Kafka Fundamentals to Production Event-Driven Systems in 29 Modules | [/software-engineer/kafka/start/kafka-a-to-z](https://algorithmxlr8.io/software-engineer/kafka/start/kafka-a-to-z) | [Software Engineer/05 - Backend Engineering/02 - Kafka A to Z](<Software Engineer/05 - Backend Engineering/02 - Kafka A to Z>) | 151 | ⚠️ 120 empty on site |
| Labs & Roadmaps | SQL Lab `NEW` | Interview SQL Problems by Topic and Level | [/software-engineer/sql-lab](https://algorithmxlr8.io/software-engineer/sql-lab) | [Software Engineer/06 - Labs & Roadmaps/01 - SQL Lab](<Software Engineer/06 - Labs & Roadmaps/01 - SQL Lab>) | 360 | ✅ |
| Labs & Roadmaps | Developer Roadmaps ↗ `NEW` | Step by Step Roadmaps Linked to AlgorithmXlr8 Lessons | [roadmap.algorithmxlr8.io](https://roadmap.algorithmxlr8.io) 🔗 | [Software Engineer/06 - Labs & Roadmaps/02 - Developer Roadmaps](<Software Engineer/06 - Labs & Roadmaps/02 - Developer Roadmaps>) | 39 | ⚠️ 21 empty on site |

Overview: [Software Engineer/README.md](<Software Engineer/README.md>).

### 5.4 Menu "Engineering Newsletter" (subtitle: System Design stories, every week)

This small menu is the same in every track except Aptitude.

| Item | Grey line on site | Site URL | Status |
|---|---|---|---|
| Engineering Newsletter | Real system design stories from production, every week | [/engineering-newsletter/read](https://algorithmxlr8.io/engineering-newsletter/read) (also [Substack](https://singour.substack.com/)) | ❌ |
| Research Paper `NEW` | Deep-dive breakdowns of real engineering decisions | [/software-engineer/company-research-papers](https://algorithmxlr8.io/software-engineer/company-research-papers) | ❌ |

---

## 6. Track 2: AI Engineer

Blue bar: "Master AI Engineering In A Systematic Way ...". The home page shows 3 steps: **Step 1 Know this before AI** → **Step 2 Start your AI learning** (needs basic Python) → **Step 3 Build real AI agents** (needs LLM basics, prompting and RAG).

### 6.1 Menu "AI Engineering" (subtitle: Your Complete AI Path)

The panel has 3 big blocks.

**Block A: AI Engineer ↗** ("Your complete AI path from Python to production")

| Group | Course | Grey line | Site URL | Status |
|---|---|---|---|---|
| FOUNDATIONS | Python for AI | Python Fundamentals Before You Start | [/languages/python](https://algorithmxlr8.io/languages/python) | ✅ same as [Python](<Python>) |
| FOUNDATIONS | Statistics & Probability | Linear Algebra, Calculus & Probability | [/ai/engineering/home/math-statistics](https://algorithmxlr8.io/ai/engineering/home/math-statistics) | ❌ |
| FOUNDATIONS | NumPy & Pandas for ML/AI Engineers | Arrays, DataFrames & Feature Engineering | [/ai/engineering/home/numpy-pandas-ml](https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml) | ❌ |
| FOUNDATIONS | Data Cleaning & Data Visualization | Cleaning, Matplotlib, Seaborn, Plotly & ML Plots | [/ai/engineering/home/data-visualization](https://algorithmxlr8.io/ai/engineering/home/data-visualization) | ❌ |
| FOUNDATIONS | FastAPI | Build Production APIs in Python | [/ai/engineering/home/fastapi](https://algorithmxlr8.io/ai/engineering/home/fastapi) | ❌ |
| MACHINE LEARNING | Machine Learning Fundamentals | Regression, Trees & Clustering | [/ai/engineering/home/classical-ml](https://algorithmxlr8.io/ai/engineering/home/classical-ml) | ❌ |
| MACHINE LEARNING | Deep Learning Fundamentals | Neural Nets, Transformers & Training | [/ai/engineering/home/deep-learning](https://algorithmxlr8.io/ai/engineering/home/deep-learning) | ❌ |
| MACHINE LEARNING | PyTorch | Tensors, Autograd, Training & Deployment | [/ai/engineering/home/pytorch](https://algorithmxlr8.io/ai/engineering/home/pytorch) | ❌ |
| LLM ENGINEERING | Prompting & APIs | Prompt Engineering & Model APIs | [/ai/engineering/home/prompting-apis](https://algorithmxlr8.io/ai/engineering/home/prompting-apis) | ❌ |
| LLM ENGINEERING | RAG & Vector Search | Embeddings, Chunking & Reranking | [/ai/engineering/home/rag-vector-search](https://algorithmxlr8.io/ai/engineering/home/rag-vector-search) | ❌ |
| LLM ENGINEERING | Fine-Tuning | LoRA, RLHF & Quantization | [/ai/engineering/home/fine-tuning](https://algorithmxlr8.io/ai/engineering/home/fine-tuning) | ❌ |
| LLM ENGINEERING | MCP | Standard Tool-Calling Interface | [/ai/engineering/home/mcp](https://algorithmxlr8.io/ai/engineering/home/mcp) | ❌ |
| LLM ENGINEERING | Hugging Face Ecosystem | Transformers, Datasets, PEFT & Deployment | [/ai/engineering/home/huggingface](https://algorithmxlr8.io/ai/engineering/home/huggingface) | ❌ |
| AI AGENTS | AI Agents & Tool Calling | Agent Loops, ReAct & Memory | [/ai/engineering/home/agent-patterns](https://algorithmxlr8.io/ai/engineering/home/agent-patterns) | ❌ |
| AI AGENTS | Orchestration Frameworks | LangChain, LangGraph & Workflows | [/ai/engineering/home/orchestration-frameworks](https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks) | ❌ |
| AI AGENTS | LangGraph | Stateful Graph-Based AI Agents | [/ai/engineering/home/langgraph](https://algorithmxlr8.io/ai/engineering/home/langgraph) | ❌ |
| DEPLOYMENT | Deployment & LLMOps | Serving, Scaling & Observability | [/ai/engineering/home/deployment-llmops](https://algorithmxlr8.io/ai/engineering/home/deployment-llmops) | ❌ |
| DEPLOYMENT | AI Safety & Evaluation | Eval Frameworks & Red Teaming | [/ai/engineering/home/evaluation-safety](https://algorithmxlr8.io/ai/engineering/home/evaluation-safety) | ❌ |
| DEPLOYMENT | Security | Privacy, Jailbreaks & Compliance | [/ai/engineering/home/security](https://algorithmxlr8.io/ai/engineering/home/security) | ❌ |

**Block B: AI Project to Understand ↗** ("Build your own AI systems step by step"). Group BUILD YOUR OWN: LLM Client, Embedding Engine, Vector Database, RAG System, AI Memory System, Prompt Engineering Framework, Structured Output Engine, Tool Calling Framework, MCP Server, MCP Client, Planner, Workflow Engine, then the link **All 26 projects** → [/ai/engineering/home/ai-project](https://algorithmxlr8.io/ai/engineering/home/ai-project). Status ❌.

**Block C: AI System Design ↗** ("132 lessons on LLM, RAG and agent systems"). Group LEARN TO DESIGN:

| Module | Grey line |
|---|---|
| Foundations of AI System Design ([link](https://algorithmxlr8.io/ai/engineering/home/ai-system-design/foundations)) | Building blocks of LLM and agent apps |
| LLM Serving and Inference | Fast and efficient model serving |
| Caching, Rate Limits and Resilience | Staying up when parts fail |
| Scaling, Latency and Cost | More users without a bigger bill |
| RAG System Design | Designing retrieval based assistants |
| Agent System Design | Runtimes, tools and memory for agents |
| Workflow and Orchestration Design | Pipelines that survive failures |
| MCP and Tool Platform Design | Tool servers shared by many agents |
| Observability and Evaluation in Production | Tracing, metrics and quality checks |
| MLOps and Training Platform Design | Data, training and release pipelines |
| Deployment and Security | Shipping AI services safely |

Status ❌.

### 6.2 Menu "AI Agent Development" (subtitle: Agents from Scratch to Production)

A direct link (no panel): [/ai/engineering/home/ai-agent-development](https://algorithmxlr8.io/ai/engineering/home/ai-agent-development). The route list also has `/ai/engineering/home/agent-projects`. Status ❌.

### 6.3 Menu "Engineering Newsletter"

Same as [5.4](#54-menu-engineering-newsletter-subtitle-system-design-stories-every-week).

---

## 7. Track 3: DevOps

Blue bar: "Master DevOps & Cloud Engineering In A Systematic Way ...". Repo overview: [DevOps/README.md](<DevOps/README.md>).

### 7.1 Menu "DevOps Engineering (Complete One)" (subtitle: Linux to Kubernetes to Cloud to Production, Step by Step)

The panel has 5 columns. Every course has a **TOP QUESTIONS →** button. In the repo the top questions are always in the course's `00 - Top Questions` folder.

| Column | Course | Grey line on site | Repo folder | Pages + top questions | Status |
|---|---|---|---|---|---|
| Foundations | Linux | Shell, Permissions & SSH | [DevOps/01 - Linux](<DevOps/01 - Linux>) | 132 + 129 | ✅ |
| Containers & Orchestration | Docker | Images, Volumes & Compose | [DevOps/02 - Docker](<DevOps/02 - Docker>) | 117 + 128 | ✅ |
| Containers & Orchestration | Kubernetes | Pods, Services & Scaling | [DevOps/03 - Kubernetes](<DevOps/03 - Kubernetes>) | 192 + 129 | ✅ |
| Containers & Orchestration | OpenShift | Projects, Routes & Operators | [DevOps/04 - OpenShift](<DevOps/04 - OpenShift>) | 597 + 0 | ✅ (the site shows a TOP QUESTIONS button, but it has no questions) |
| Automation & Delivery | Terraform | State, Modules & Workspaces | [DevOps/05 - Terraform](<DevOps/05 - Terraform>) | 147 + 122 | ✅ |
| Automation & Delivery | Ansible | Playbooks, Roles & Vault | [DevOps/06 - Ansible](<DevOps/06 - Ansible>) | 141 + 121 | ✅ |
| Automation & Delivery | CI/CD | Jenkins, Actions & GitOps | [DevOps/07 - CI-CD](<DevOps/07 - CI-CD>) | 144 + 118 | ✅ |
| Automation & Delivery | Scripting | Python, Boto3 & Bash | [DevOps/08 - Scripting](<DevOps/08 - Scripting>) | 77 + 130 | ✅ |
| Operations & Security | Monitoring & Logging | Prometheus, Grafana & ELK | [DevOps/09 - Monitoring & Logging](<DevOps/09 - Monitoring & Logging>) | 66 + 111 | ✅ |
| Operations & Security | Security (DevSecOps) | Secrets, Scanning & IAM | [DevOps/10 - Security (DevSecOps)](<DevOps/10 - Security (DevSecOps)>) | 68 + 112 | ✅ |
| Operations & Security | SRE | SLOs, Incidents & Chaos | [DevOps/11 - SRE](<DevOps/11 - SRE>) | 68 + 130 | ✅ |
| Cloud For Interview | AWS | IAM to Serverless to Production | [DevOps/12 - AWS](<DevOps/12 - AWS>) | 196 + 163 | ✅ |
| Cloud For Interview | Azure | Entra ID to AKS to Cosmos DB | [DevOps/13 - Azure](<DevOps/13 - Azure>) | 62 + 150 | ⚠️ 334 empty on site (modules 01 to 20 have no text yet) |
| Cloud For Interview | Google Cloud | IAM to GKE to BigQuery | [DevOps/14 - Google Cloud](<DevOps/14 - Google Cloud>) | 109 + 139 | ⚠️ 83 empty on site |

Site URLs follow the patterns `/devops/engineering/home/start/<course>` (lessons) and `/devops/engineering/home/interview-prep/<course>` (top questions). Start from [/devops/engineering/home](https://algorithmxlr8.io/devops/engineering/home) and use the menu.

### 7.2 Menu "DevOps Engineer Bucket" (subtitle: Hands-on Real-World Projects & Labs)

| Column | Item | Grey line | Site URL | Repo folder | Status |
|---|---|---|---|---|---|
| Projects | DevOps Engineering Projects | Build-it-yourself DevOps projects | [/devops/engineering/home/projects](https://algorithmxlr8.io/devops/engineering/home/projects) | [DevOps/15 - DevOps Engineering Projects](<DevOps/15 - DevOps Engineering Projects>) (`1 - Beginner`, `2 - Intermediate`) | ⚠️ 14 of 37 written on site |
| Labs | DevOps Lab `NEW` | Linux and shell tasks in a real terminal | [/devops/engineering/home/lab](https://algorithmxlr8.io/devops/engineering/home/lab) | [DevOps/16 - DevOps Lab](<DevOps/16 - DevOps Lab>) | ✅ 300 problems + runner + [BACKEND.md](<DevOps/16 - DevOps Lab/BACKEND.md>) + [INTERFACE.md](<DevOps/16 - DevOps Lab/INTERFACE.md>) |
| Your DevOps Plan | DevOps Planly | A day-by-day DevOps plan for your goal and time | (opens the Planly pop-up) | — | personal tool, nothing to save |

### 7.3 Menu "Engineering Newsletter"

Same as [5.4](#54-menu-engineering-newsletter-subtitle-system-design-stories-every-week).

---

## 8. Track 4: Blockchain

Home page: "Master Your Blockchain Engineering Interviews". The "Blockchain Engineering Curriculum" shows 3 steps: **1 Where it starts** → **2 Theory behind the code** (Operating Systems, Databases, Networking) → **3 How systems scale**.

| Menu | Subtitle | Site URL | Status |
|---|---|---|---|
| Blockchain Fundamentals | Bitcoin, Ethereum, Smart Contracts | [/blockchain](https://algorithmxlr8.io/blockchain) (lessons at `/blockchain/topic/<slug>`) | ❌ |
| Cryptography & Security | Hashing, Signatures, Keys & Ciphers | [/crypto](https://algorithmxlr8.io/crypto) (lessons at `/crypto/topic/<slug>`) | ❌ |
| Engineering Newsletter | System Design stories, every week | see [5.4](#54-menu-engineering-newsletter-subtitle-system-design-stories-every-week) | ❌ |

---

## 9. Track 5: Aptitude / Reasoning

Home page: "Aptitude, Reasoning & Verbal Ability (Systematic Way)". "Highly recommended for on campus and off campus placements."

| Menu | Subtitle | Inside | Site URL | Status |
|---|---|---|---|---|
| Master Concepts ˅ | Lessons that make it click | APTITUDE: Master Aptitude (Quantitative aptitude for every test) · REASONING: Master Reasoning (Logical and non-verbal reasoning) · VERBAL ABILITY: Master Verbal Ability (English for placement and exam rounds) | [/aptitude-reasoning/aptitude](https://algorithmxlr8.io/aptitude-reasoning/aptitude) · [/reasoning](https://algorithmxlr8.io/aptitude-reasoning/reasoning) · [/verbal](https://algorithmxlr8.io/aptitude-reasoning/verbal) | ❌ |
| Practice Aptitude | Solve quant MCQs on time | MCQ sets per topic, with a timed test | [/aptitude-reasoning/practice/aptitude/number-types](https://algorithmxlr8.io/aptitude-reasoning/practice/aptitude/number-types) | ❌ |
| Practice Reasoning | Logic MCQs that train speed | MCQ sets per topic | [/aptitude-reasoning/practice/reasoning/number-series](https://algorithmxlr8.io/aptitude-reasoning/practice/reasoning/number-series) | ❌ |
| Practice Verbal | Ace English MCQs fast | MCQ sets per topic | [/aptitude-reasoning/practice/verbal/vocabulary](https://algorithmxlr8.io/aptitude-reasoning/practice/verbal/vocabulary) | ❌ |

This track has no Newsletter menu.

---

## 10. Home page sections, top to bottom

SDE home ([/](https://algorithmxlr8.io/)):

| # | Section | What it holds | Goes to |
|---|---|---|---|
| 1 | Hero | "Master Your Software Engineering Interviews", "ONESTOP PLATFORM FOR ENGINEERS", search box (Ctrl K) | — |
| 2 | System Design & Architecture | 3 cards: Master High Level Design · Master Low Level Design · System Design Scenarios ("90% Interviews Touch This") | `/hld`, `/lld`, `/system-design-scenario` |
| 3 | Data Structures & Algorithms (Systematic Way) | Master DSA & Algorithm Patterns · DSA-31 Sheet · CF-18 DSA Sheet | `/dsa-patterns`, sheets |
| 4 | Beyond DSA: "DSA is Done? Solve Real Production Issues and Bug Fixes" | Real Backend Problem Solving ("Live Incident") · Repository Based Problem Solving ("Multi-File Project"), in Java, Python, Node.js or C++ | System Design 11 and 12 |
| 5 | Everything you need, in one place | 11 tabs: Master DSA Pattern In Systematic Way · System Design (Complete One) · System Design Scenarios · Software Engineer Sheet (DSA, 300 problems) · Competitive Programming (Structured Way) · System Design Interview Patterns · Engineering Newsletter · Master Behavioural Interview · Master CS Fundamentals (Interview) · Real Backend Problem Solving · Repository Based Problem Solving, each with an "Explore" button | same courses as the menus |
| 6 | Planly | 5 steps: Pick your tracks · Tell us your goal · Take a quick level check · See where you stand · Follow one plan. "Build your plan" (about 2 minutes) | Planly pop-up |
| 7 | Roadmaps | 4 steps: Pick a roadmap · Follow it in order · Open the full lesson · See what is coming. "Explore roadmaps" | roadmap.algorithmxlr8.io 🔗 |
| 8 | Practice MCQs | "Understand every topic, then test it": HLD and LLD MCQs with right/wrong colors and a tracker | `/hld/practice`, `/lld/practice` ❌ |
| 9 | Why us | 7 points: structured order, DSA pattern-first, real company architectures, newsletter, AI Engineering, DevOps Engineering, confidence | — |
| 10 | Reviews | "Real Results, Real Engineers", success stories, "Share your experience" | — |
| 11 | Call to action | "Building Engineer, Not Just Coders", Get Started Now, Buy me a Chai, Book a call | — |
| 12 | FAQ | 9 groups: Plans & Access, Course Content & Curriculum, Features & Functionality, Account Management, Course Access & Technical Support, Mentorship & Community Support, Career Guidance, Internships & Job Assistance, Payment & Refunds | — |
| 13 | Footer | see next section | — |

---

## 11. Footer links

| Group | Links (site URL) | In repo |
|---|---|---|
| Course | Course `New` (`/course`) | — |
| Learn | Data Structures & Algorithms Patterns (`/dsa-patterns`) · Low-Level Design (`/lld`) · High-Level Design (`/hld`) · AI Engineering (`/ai/engineering/home`) · DevOps Engineering (`/devops/engineering/home`) · Blockchain Engineering (`/blockchain/engineering/home`) · Cryptography (`/crypto`) · Interview Patterns (`/system-design/interview-pattern`) | DSA ✅ · LLD ✅ · HLD ✅ · AI ❌ · DevOps ✅ · Blockchain ❌ · Crypto ❌ · Patterns ✅ |
| Practice | DSA Problems (`/practice`) · LLD Problems (`/lld-problems`) · HLD Problems (`/hld-problems`) · DSA by Companies (`/dsa-companies`) · DSA Quick Revision (`/dsa-quick-revision`) | all ✅ |
| Planly | DSA Planly · System Design Planly · DevOps Planly · AI Engineer Planly | personal tool |
| CS Core | Operating System · Computer Networks · DBMS & SQL | ✅ |
| Languages | C++ · Java · Python · JavaScript · Go · C# | ✅ |
| Advanced | Low-Level Design Lab (`/lld-lab`) · High-Level Design Lab (`/hld-lab`) · Spring Boot & Microservices (A to Z) · Kafka (A to Z) · Research Papers | LLD Lab ❌ · HLD Lab ❌ · Spring ✅ · Kafka ✅ · Research ❌ |
| Labs | SQL Lab (`/software-engineer/sql-lab`) · DevOps Lab (`/devops/engineering/home/lab`) | ✅ |
| Other | Talk to me on a call 🔗 · CodEyes.in 🔗 · Roadmaps.io 🔗 · Bug Report (`/bug-report`) · Pricing · Buy me a chai (`/buy-me-a-chai`) | — |
| Social | Instagram · Twitter / X · LinkedIn · Medium · Substack | 🔗 |
| Legal | Privacy Policy (`/policy`) · Terms & Conditions (`/terms`) · Refund Policy (`/refund-policy`) · Cancellation Policy (`/cancellation-policy`) | — |

---

## 12. Pages that are not in any top menu

These come from the footer, from inside courses, or from the site's route list.

| Page | Site URL | What it is | In repo |
|---|---|---|---|
| HLD MCQ practice | [/hld/practice](https://algorithmxlr8.io/hld/practice) | MCQs per HLD topic | ❌ |
| LLD MCQ practice | [/lld/practice](https://algorithmxlr8.io/lld/practice) | MCQs per LLD topic | ❌ |
| HLD revision | [/hld/revision](https://algorithmxlr8.io/hld/revision) | Revision view of HLD | ❌ (the lessons are in HLD ✅) |
| LLD revision | [/lld/revision](https://algorithmxlr8.io/lld/revision) | Revision view of LLD | ❌ (the lessons are in LLD ✅) |
| DSA revision | [/dsa/revision](https://algorithmxlr8.io/dsa/revision) | Revision view of DSA | ❌ (the lessons are in `dsa` ✅) |
| LLD Lab | [/lld-lab](https://algorithmxlr8.io/lld-lab) | Hands-on LLD problems | ❌ |
| HLD Lab | [/hld-lab](https://algorithmxlr8.io/hld-lab) | Hands-on HLD problems | ❌ |
| Research Papers | [/software-engineer/company-research-papers](https://algorithmxlr8.io/software-engineer/company-research-papers) | Company paper breakdowns | ❌ |
| Newsletter articles | [/engineering-newsletter/read](https://algorithmxlr8.io/engineering-newsletter/read) | Weekly stories | ❌ |
| Articles | [/articles](https://algorithmxlr8.io/articles) | Article list | ❌ |
| Code editor | `/code-editor` | Online editor | tool |
| Consistency tracker | `/consistency-tracker` | Streak tracking | personal tool |
| Interview planner | `/interview-planner` | Planner | personal tool |
| Dashboard | `/dashboard` | Your progress | personal tool |

---

## 13. Repo folder tree

```
ANIMAVE-E/Temp (main)
├── README.md                     ← start page, links here
├── SITE-MAP.md                   ← this file
├── dsa/                          35 DSA pattern topics (01 … 35)
├── DSA Practice/
│   ├── 00 - Problem Solutions/   1,104 solutions, sorted by topic
│   ├── 01 - DSA-31 Sheet/
│   ├── 02 - CF-18 Sheet/
│   ├── 03 - Quick Revision (Before Interview)/
│   └── 04 - Company-specific Problems/   one .md per company
├── Java/  C++/  Python/          25 modules each (01 … 25)
├── Software Engineer/
│   ├── 01 - Programming Languages/   JavaScript, Go, C#
│   ├── 02 - CS Fundamentals/         Operating System, Computer Networks, DBMS & SQL
│   ├── 03 - Engineering Tools/       Git, Linux, Bash
│   ├── 04 - Behavioural Interview/
│   ├── 05 - Backend Engineering/     Spring Boot & Microservices, Kafka A to Z
│   └── 06 - Labs & Roadmaps/         SQL Lab, Developer Roadmaps
├── System Design/
│   ├── 01 - Master Low Level Design/
│   ├── 02 - Low Level Design Interview Practice/
│   ├── 03 - Master High Level Design/
│   ├── 04 - High Level Design Interview Practice/
│   ├── 05 - System Design For Frontend Engineers/
│   ├── 06 - API Design/
│   ├── 07 - Database Design/
│   ├── 08 - System Design Scenarios/   HLD/, LLD/
│   ├── 09 - System Design Patterns/
│   ├── 10 - Master Concurrent Interview/
│   ├── 11 - Real Backend Problem Solving/
│   └── 12 - Repository Based Problem Solving/
└── DevOps/
    ├── 01 - Linux/ … 14 - Google Cloud/   each with 00 - Top Questions/
    ├── 15 - DevOps Engineering Projects/
    └── 16 - DevOps Lab/
```

Inside every course folder:

```
<NN - Course>/
├── README.md               ← all lessons in site order, with links
├── 00 - Top Questions/     ← only when the site has a TOP QUESTIONS button
├── 01 - <Module>/
│   ├── 01 - <Lesson>.md
│   └── 02 - <Lesson>.md
└── images/                 ← pictures used by the lessons
```

---

## 14. A to Z topic finder

| Topic | Folder |
|---|---|
| Accessibility and i18n (frontend) | [System Design/05 - System Design For Frontend Engineers](<System Design/05 - System Design For Frontend Engineers>) |
| Ansible | [DevOps/06 - Ansible](<DevOps/06 - Ansible>) |
| API Design, REST, GraphQL, gRPC | [System Design/06 - API Design](<System Design/06 - API Design>) |
| Arrays | [dsa/05 - Arrays](<dsa/05 - Arrays>) |
| AWS | [DevOps/12 - AWS](<DevOps/12 - AWS>) |
| Azure | [DevOps/13 - Azure](<DevOps/13 - Azure>) |
| Bash (software engineer) | [Software Engineer/03 - Engineering Tools/03 - Bash](<Software Engineer/03 - Engineering Tools/03 - Bash>) |
| Bash / shell scripting (DevOps) | [DevOps/08 - Scripting](<DevOps/08 - Scripting>) |
| Behavioural interview, STAR | [Software Engineer/04 - Behavioural Interview](<Software Engineer/04 - Behavioural Interview>) |
| Big O | [dsa/04 - Big O Notation](<dsa/04 - Big O Notation>) |
| Binary Search | [dsa/21 - Binary Search](<dsa/21 - Binary Search>) |
| Binary Tree | [dsa/22 - Binary Tree](<dsa/22 - Binary Tree>) |
| Bit Manipulation | [dsa/07 - Bit Manipulation](<dsa/07 - Bit Manipulation>) |
| BST / Ordered Set | [dsa/23 - BST - Ordered Set](<dsa/23 - BST - Ordered Set>) |
| C# | [Software Engineer/01 - Programming Languages/03 - C#](<Software Engineer/01 - Programming Languages/03 - C%23>) |
| C++ | [C++](<C++>) |
| Caching (HLD) | [System Design/03 - Master High Level Design](<System Design/03 - Master High Level Design>) → 12 - Caching |
| CF-18 Codeforces sheet | [DSA Practice/02 - CF-18 Sheet](<DSA Practice/02 - CF-18 Sheet>) |
| CI/CD, Jenkins, GitHub Actions | [DevOps/07 - CI-CD](<DevOps/07 - CI-CD>) |
| Company-wise DSA questions | [DSA Practice/04 - Company-specific Problems](<DSA Practice/04 - Company-specific Problems>) |
| Computer Networks | [Software Engineer/02 - CS Fundamentals/02 - Computer Networks](<Software Engineer/02 - CS Fundamentals/02 - Computer Networks>) |
| Concurrency, threads, locks | [System Design/10 - Master Concurrent Interview](<System Design/10 - Master Concurrent Interview>) |
| Database Design, normalization | [System Design/07 - Database Design](<System Design/07 - Database Design>) |
| DBMS & SQL theory | [Software Engineer/02 - CS Fundamentals/03 - DBMS & SQL](<Software Engineer/02 - CS Fundamentals/03 - DBMS & SQL>) |
| Debugging real backend bugs | [System Design/11 - Real Backend Problem Solving](<System Design/11 - Real Backend Problem Solving>) |
| Deque | [dsa/17 - Deque](<dsa/17 - Deque>) |
| Design Patterns (GoF) | [System Design/01 - Master Low Level Design](<System Design/01 - Master Low Level Design>) → 07 to 10 |
| DevOps hands-on lab | [DevOps/16 - DevOps Lab](<DevOps/16 - DevOps Lab>) |
| DevOps projects | [DevOps/15 - DevOps Engineering Projects](<DevOps/15 - DevOps Engineering Projects>) |
| Docker | [DevOps/02 - Docker](<DevOps/02 - Docker>) |
| DSA-31 sheet | [DSA Practice/01 - DSA-31 Sheet](<DSA Practice/01 - DSA-31 Sheet>) |
| DSA solutions (code) | [DSA Practice/00 - Problem Solutions](<DSA Practice/00 - Problem Solutions>) |
| Dynamic Programming | [dsa/33 - Dynamic Programming](<dsa/33 - Dynamic Programming>) |
| Fenwick Tree | [dsa/25 - Fenwick Tree (Binary Indexed Tree)](<dsa/25 - Fenwick Tree (Binary Indexed Tree)>) |
| Frontend system design | [System Design/05 - System Design For Frontend Engineers](<System Design/05 - System Design For Frontend Engineers>) |
| Git | [Software Engineer/03 - Engineering Tools/01 - Git](<Software Engineer/03 - Engineering Tools/01 - Git>) |
| Go | [Software Engineer/01 - Programming Languages/02 - Go](<Software Engineer/01 - Programming Languages/02 - Go>) |
| Google Cloud (GCP) | [DevOps/14 - Google Cloud](<DevOps/14 - Google Cloud>) |
| Graphs | [dsa/32 - Graphs](<dsa/32 - Graphs>) |
| Greedy | [dsa/31 - Greedy](<dsa/31 - Greedy>) |
| Hash Tables | [dsa/08 - Hash Tables](<dsa/08 - Hash Tables>) |
| Heaps | [dsa/28 - Heaps](<dsa/28 - Heaps>) |
| HLD (concepts) | [System Design/03 - Master High Level Design](<System Design/03 - Master High Level Design>) |
| HLD interview problems | [System Design/04 - High Level Design Interview Practice](<System Design/04 - High Level Design Interview Practice>) |
| Intervals | [dsa/29 - Intervals](<dsa/29 - Intervals>) |
| Java | [Java](<Java>) |
| JavaScript | [Software Engineer/01 - Programming Languages/01 - JavaScript](<Software Engineer/01 - Programming Languages/01 - JavaScript>) |
| Kadane's Algorithm | [dsa/12 - Kadane's Algorithm](<dsa/12 - Kadane's Algorithm>) |
| Kafka | [Software Engineer/05 - Backend Engineering/02 - Kafka A to Z](<Software Engineer/05 - Backend Engineering/02 - Kafka A to Z>) |
| Kubernetes | [DevOps/03 - Kubernetes](<DevOps/03 - Kubernetes>) |
| Linked List | [dsa/14 - Linked List](<dsa/14 - Linked List>) |
| Linux (DevOps) | [DevOps/01 - Linux](<DevOps/01 - Linux>) |
| Linux (software engineer) | [Software Engineer/03 - Engineering Tools/02 - Linux](<Software Engineer/03 - Engineering Tools/02 - Linux>) |
| LLD (concepts, SOLID, UML) | [System Design/01 - Master Low Level Design](<System Design/01 - Master Low Level Design>) |
| LLD interview problems, machine coding | [System Design/02 - Low Level Design Interview Practice](<System Design/02 - Low Level Design Interview Practice>) |
| Load Balancing | [System Design/03 - Master High Level Design](<System Design/03 - Master High Level Design>) → 04 - Load Balancing |
| Maths / Geometry | [dsa/34 - Maths - Geometry](<dsa/34 - Maths - Geometry>) |
| Matrix | [dsa/13 - Matrix](<dsa/13 - Matrix>) |
| Microservices (Spring) | [Software Engineer/05 - Backend Engineering/01 - Spring Boot & Microservices](<Software Engineer/05 - Backend Engineering/01 - Spring Boot & Microservices>) |
| Monitoring, Prometheus, Grafana | [DevOps/09 - Monitoring & Logging](<DevOps/09 - Monitoring & Logging>) |
| OpenShift | [DevOps/04 - OpenShift](<DevOps/04 - OpenShift>) |
| Operating System | [Software Engineer/02 - CS Fundamentals/01 - Operating System](<Software Engineer/02 - CS Fundamentals/01 - Operating System>) |
| Prefix Sum | [dsa/10 - Prefix Sum](<dsa/10 - Prefix Sum>) |
| Python | [Python](<Python>) |
| Queues | [dsa/16 - Queues](<dsa/16 - Queues>) |
| Quick revision before interview | [DSA Practice/03 - Quick Revision (Before Interview)](<DSA Practice/03 - Quick Revision (Before Interview)>) |
| Rate Limiting | [System Design/03 - Master High Level Design](<System Design/03 - Master High Level Design>) → 08 |
| Recursion & Backtracking | [dsa/19 - Recursion & Backtracking](<dsa/19 - Recursion & Backtracking>) |
| Repository / multi-file bug fixing | [System Design/12 - Repository Based Problem Solving](<System Design/12 - Repository Based Problem Solving>) |
| Roadmaps | [Software Engineer/06 - Labs & Roadmaps/02 - Developer Roadmaps](<Software Engineer/06 - Labs & Roadmaps/02 - Developer Roadmaps>) |
| Scenarios (cross questions) | [System Design/08 - System Design Scenarios](<System Design/08 - System Design Scenarios>) |
| Security (DevSecOps) | [DevOps/10 - Security (DevSecOps)](<DevOps/10 - Security (DevSecOps)>) |
| Segment Tree | [dsa/26 - Segment Tree](<dsa/26 - Segment Tree>) |
| Sliding Window | [dsa/11 - Sliding Window](<dsa/11 - Sliding Window>) |
| Sorting | [dsa/18 - Sorting](<dsa/18 - Sorting>) |
| Sparse Table | [dsa/27 - Sparse Table](<dsa/27 - Sparse Table>) |
| Spring Boot | [Software Engineer/05 - Backend Engineering/01 - Spring Boot & Microservices](<Software Engineer/05 - Backend Engineering/01 - Spring Boot & Microservices>) |
| SQL practice problems | [Software Engineer/06 - Labs & Roadmaps/01 - SQL Lab](<Software Engineer/06 - Labs & Roadmaps/01 - SQL Lab>) |
| SRE, SLOs | [DevOps/11 - SRE](<DevOps/11 - SRE>) |
| Stacks | [dsa/15 - Stacks](<dsa/15 - Stacks>) |
| Strings | [dsa/06 - Strings](<dsa/06 - Strings>) |
| System Design Patterns | [System Design/09 - System Design Patterns](<System Design/09 - System Design Patterns>) |
| Terraform | [DevOps/05 - Terraform](<DevOps/05 - Terraform>) |
| Tries | [dsa/24 - Tries](<dsa/24 - Tries>) |
| Two Pointers | [dsa/09 - Two Pointers](<dsa/09 - Two Pointers>) |

---

## 15. What is missing, and why

### 15.1 Empty on the site itself (nothing to download yet)

| Course | Empty pages | Shown in repo as |
|---|---|---|
| Azure | 334 | listed in its README with "*(not written yet on the site)*" |
| Google Cloud | 83 | same |
| DevOps Engineering Projects | 23 of 37 | same |
| Kafka A to Z | 120 | same |
| Spring Basics | 14 | same |
| Developer Roadmaps | 21 | same |
| LLD Interview Practice | 6 | same |
| Master Concurrent Interview | modules 02 and 08 | empty headings in its README |

### 15.2 On the site but not downloaded yet

| Track | Part | Site URL |
|---|---|---|
| AI Engineer | AI Engineer path (18 courses besides Python) | [/ai/engineering/home](https://algorithmxlr8.io/ai/engineering/home) |
| AI Engineer | AI Project to Understand (26 projects) | [/ai/engineering/home/ai-project](https://algorithmxlr8.io/ai/engineering/home/ai-project) |
| AI Engineer | AI System Design (132 lessons, 11 modules) | [/ai/engineering/home/ai-system-design/foundations](https://algorithmxlr8.io/ai/engineering/home/ai-system-design/foundations) |
| AI Engineer | AI Agent Development | [/ai/engineering/home/ai-agent-development](https://algorithmxlr8.io/ai/engineering/home/ai-agent-development) |
| Blockchain | Blockchain Fundamentals | [/blockchain](https://algorithmxlr8.io/blockchain) |
| Blockchain | Cryptography & Security | [/crypto](https://algorithmxlr8.io/crypto) |
| Aptitude | Master Aptitude, Reasoning, Verbal + 3 practice sets | [/aptitude-reasoning](https://algorithmxlr8.io/aptitude-reasoning) |
| All | Engineering Newsletter, Research Papers, Articles | see [section 12](#12-pages-that-are-not-in-any-top-menu) |
| SDE | HLD / LLD MCQ practice, revision views, LLD Lab, HLD Lab | see [section 12](#12-pages-that-are-not-in-any-top-menu) |
| DSA | 152 lesson videos (1,560 MB) | linked inside each lesson, not saved as files |

---

## 16. Site menu vs repo folder: differences

| On the site | In the repo | Why |
|---|---|---|
| C++, Java, Python sit in **Software Engineer Bucket → Programming Languages** | They sit at the **repo root** (`C++/`, `Java/`, `Python/`) | They were downloaded first, before the bucket. JavaScript, Go and C# are inside `Software Engineer/01 - Programming Languages/`. |
| "Master DSA with Patterns" sits in the **DSA menu** next to the sheets | Patterns are in `dsa/`, sheets in `DSA Practice/` | Downloaded at different times. `DSA Practice/README.md` links to `dsa/`. |
| "Python for AI" in the AI menu | Same as `Python/` | The site reuses the Python course. |
| Linux appears twice (SDE → Engineering Tools, and DevOps → Foundations) | Two folders: `Software Engineer/03 - Engineering Tools/02 - Linux` (224 pages) and `DevOps/01 - Linux` (132 + 129) | They are two different courses on the site. |
| Bash appears in SDE → Engineering Tools, and "Scripting" in DevOps | `Software Engineer/03 - Engineering Tools/03 - Bash` and `DevOps/08 - Scripting` | Two different courses. |
| Top questions are a button under a course | Always a `00 - Top Questions` folder in that course | Keeps them first in the list. |
| CI/CD | `07 - CI-CD` | `/` is not allowed in folder names. |

---

## 17. Rules this repo follows

1. Every folder starts with a 2-digit number in site order: `01 - `, `02 - `. Lessons do the same.
2. `00 - Top Questions` always comes first in a course.
3. A `More pages` (or `99 - More pages`) folder holds pages the site has but does not list in its menu.
4. Every course folder has a `README.md` with every lesson, in site order, with links.
5. Pictures live in an `images/` folder next to the lessons that use them.
6. Characters not allowed in file names are swapped: `/` → `-`, `?` → `-`, `:` → `-`.
7. A page that is empty on the site is listed with "*(not written yet on the site)*", not saved as a blank file.
8. Each top folder is named after the site's course or menu.

---

## 18. Search tips

| Where | How |
|---|---|
| GitHub, by file name | Open the repo and press `t`, then type part of the name (e.g. `sliding`) |
| GitHub, by words inside lessons | Press `/` and search `repo:ANIMAVE-E/Temp "consistent hashing"` |
| GitHub, inside one course | Add a path: `repo:ANIMAVE-E/Temp path:"DevOps/03 - Kubernetes" "liveness probe"` |
| Your PC (PowerShell), by file name | `Get-ChildItem -Recurse -Filter "*kafka*" -Path "$HOME\Desktop"` |
| Your PC (PowerShell), by words | `Select-String -Path "$HOME\Desktop\System Design\*\*.md" -Pattern "rate limit" -List` |
| VS Code | Open the repo folder, press `Ctrl+P` for file names, `Ctrl+Shift+F` for words |
